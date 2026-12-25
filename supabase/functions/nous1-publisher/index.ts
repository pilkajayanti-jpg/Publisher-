import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (data: unknown, status = 200) =>
  new Response(JSON.stringify(data), { status, headers: { ...cors, "Content-Type": "application/json" } });

function safeSiteUrl(raw: string) {
  const u = new URL(raw);
  if (u.protocol !== "https:" || u.username || u.password || u.port && u.port !== "443")
    throw new Error("Alamat media wajib HTTPS dan tidak boleh memuat kredensial atau port khusus.");
  const host = u.hostname.toLowerCase();
  if (host === "localhost" || host.endsWith(".localhost") || host.endsWith(".local") ||
      /^127\./.test(host) || /^10\./.test(host) || /^192\.168\./.test(host) ||
      /^172\.(1[6-9]|2\d|3[01])\./.test(host))
    throw new Error("Alamat jaringan lokal tidak diizinkan.");
  return u.origin;
}
function wpAuth(user: string, pass: string) {
  return "Basic " + btoa(user + ":" + pass.replace(/\s/g, ""));
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Gunakan POST." }, 405);
  try {
    const url = Deno.env.get("SUPABASE_URL")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const authHeader = req.headers.get("Authorization") || "";
    const token = authHeader.replace(/^Bearer\s+/i, "");
    if (!token) return json({ error: "Sesi login tidak ditemukan." }, 401);
    const admin = createClient(url, serviceKey);
    const { data: auth, error: authErr } = await admin.auth.getUser(token);
    if (authErr || !auth.user) return json({ error: "Sesi login tidak valid." }, 401);
    const { data: member } = await admin.from("admin_users").select("user_id").eq("user_id", auth.user.id).maybeSingle();
    if (!member) return json({ error: "Hanya administrator NOUS1 yang boleh mengelola distribusi." }, 403);

    const body = await req.json();
    const action = String(body.action || "");
    if (action === "list") {
      const [{ data: partners, error: pErr }, { data: deliveries, error: dErr }] = await Promise.all([
        admin.from("publisher_partners").select("id,name,site_url,cms,active,created_at").order("created_at", { ascending: false }),
        admin.from("publisher_deliveries").select("id,article_id,partner_id,external_url,status,message,updated_at").order("updated_at", { ascending: false }).limit(100),
      ]);
      if (pErr || dErr) throw pErr || dErr;
      return json({ partners, deliveries });
    }
    if (action === "save") {
      const name = String(body.name || "").trim();
      const site_url = safeSiteUrl(String(body.site_url || "").trim());
      const wp_username = String(body.wp_username || "").trim();
      const wp_app_password = String(body.wp_app_password || "").trim();
      if (!name || !wp_username || !wp_app_password) throw new Error("Nama media, username WordPress, dan Application Password wajib diisi.");
      const rec = { name, site_url, cms: "wordpress", wp_username, wp_app_password, active: true, updated_at: new Date().toISOString() };
      const { data, error } = await admin.from("publisher_partners").insert(rec).select("id,name,site_url,cms,active").single();
      if (error) throw error;
      return json({ partner: data, message: "Media berhasil disimpan. Kredensial tidak dikirim kembali ke browser." });
    }
    if (action === "delete") {
      const { error } = await admin.from("publisher_partners").delete().eq("id", body.partner_id);
      if (error) throw error;
      return json({ message: "Koneksi media dihapus." });
    }
    if (action === "test" || action === "publish") {
      const { data: partner, error: pErr } = await admin.from("publisher_partners").select("*").eq("id", body.partner_id).eq("active", true).single();
      if (pErr || !partner) throw new Error("Media tujuan tidak ditemukan atau nonaktif.");
      const base = safeSiteUrl(partner.site_url);
      const headers = { Authorization: wpAuth(partner.wp_username, partner.wp_app_password), "Content-Type": "application/json" };
      if (action === "test") {
        const resp = await fetch(base + "/wp-json/wp/v2/users/me?context=edit", { headers });
        if (!resp.ok) throw new Error("Uji koneksi gagal (HTTP " + resp.status + "). Periksa Application Password dan REST API WordPress.");
        const who = await resp.json();
        return json({ message: "Koneksi berhasil. Terautentikasi sebagai " + (who.name || who.slug || partner.wp_username) + "." });
      }
      const articleId = String(body.article_id || "");
      const { data: article, error: aErr } = await admin.from("news").select("id,title,body,category,author,image_url,published_at,status").eq("id", articleId).single();
      if (aErr || !article || article.status !== "Terbit") throw new Error("Artikel tidak ditemukan atau belum berstatus Terbit di NOUS1.");
      const { data: previous } = await admin.from("publisher_deliveries").select("external_post_id").eq("article_id", articleId).eq("partner_id", partner.id).maybeSingle();
      const source = "Sumber: NOUS1";
      const image = article.image_url ? '<p><img src="' + article.image_url.replace(/&/g, "&amp;").replace(/"/g, "&quot;") + '" alt=""></p>' : "";
      const content = image + String(article.body || "").replace(/\n/g, "<br>") +
        '<p><em>' + source + ' — <a href="https://pilkajayanti-jpg.github.io/Publisher-/reader.html?id=' + encodeURIComponent(article.id) + '">Baca sumber asli</a></em></p>';
      const payload = { title: article.title, content, status: body.publish_status === "draft" ? "draft" : "publish", excerpt: article.category ? "Kategori: " + article.category : "" };
      const endpoint = base + "/wp-json/wp/v2/posts" + (previous?.external_post_id ? "/" + encodeURIComponent(previous.external_post_id) : "");
      const resp = await fetch(endpoint, { method: previous?.external_post_id ? "PUT" : "POST", headers, body: JSON.stringify(payload) });
      const result = await resp.json().catch(() => ({}));
      if (!resp.ok) {
        await admin.from("publisher_deliveries").upsert({ article_id: articleId, partner_id: partner.id, status: "failed", message: "WordPress HTTP " + resp.status + ": " + (result.message || "Gagal menerbitkan"), updated_at: new Date().toISOString() }, { onConflict: "article_id,partner_id" });
        throw new Error("Gagal mengirim ke " + partner.name + " (HTTP " + resp.status + "): " + (result.message || "Periksa izin akun WordPress."));
      }
      const { error: logErr } = await admin.from("publisher_deliveries").upsert({
        article_id: articleId, partner_id: partner.id, external_post_id: String(result.id),
        external_url: result.link || "", status: "success", message: body.publish_status === "draft" ? "Tersimpan sebagai draft." : "Berhasil diterbitkan.",
        updated_at: new Date().toISOString(),
      }, { onConflict: "article_id,partner_id" });
      if (logErr) throw logErr;
      return json({ message: "Berhasil dikirim ke " + partner.name + ".", url: result.link || "" });
    }
    return json({ error: "Aksi tidak dikenal." }, 400);
  } catch (e) {
    return json({ error: e?.message || "Terjadi kesalahan." }, 400);
  }
});
