// NOUS1 Publisher — Supabase browser client (v2)
// Modul ini adalah fondasi koneksi. Halaman lama belum menggunakannya secara otomatis.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const config = window.NOUS1_SUPABASE_CONFIG || {};
let client = null;

export function isConfigured() {
  return Boolean(config.url && config.publishableKey);
}

export function getClient() {
  if (!isConfigured()) {
    throw new Error("Koneksi Supabase belum diatur. Isi URL proyek dan publishable key terlebih dahulu.");
  }
  if (!client) {
    client = createClient(config.url, config.publishableKey, {
      auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
    });
  }
  return client;
}

export async function signIn(email, password) {
  const { data, error } = await getClient().auth.signInWithPassword({ email, password });
  if (error) throw error;
  return data;
}

export async function signOut() {
  const { error } = await getClient().auth.signOut();
  if (error) throw error;
}

export async function getCurrentAdmin() {
  const supabase = getClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!user) return null;

  const { data, error } = await supabase
    .from("admin_users")
    .select("user_id")
    .eq("user_id", user.id)
    .maybeSingle();
  if (error) throw error;
  return data ? user : null;
}

export async function listPublishedNews(limit = 50) {
  const { data, error } = await getClient()
    .from("news")
    .select("id,title,category,region,author,editor,tags,body,image_url,supporting_images,published_at")
    .eq("status", "Terbit")
    .order("published_at", { ascending: false })
    .limit(Math.min(Math.max(Number(limit) || 50, 1), 100));
  if (error) throw error;
  return data || [];
}

export async function saveNews(article) {
  const admin = await getCurrentAdmin();
  if (!admin) throw new Error("Akses ditolak. Akun ini belum terdaftar sebagai administrator NOUS1.");
  const { data, error } = await getClient()
    .from("news")
    .upsert(article, { onConflict: "id" })
    .select()
    .single();
  if (error) throw error;
  return data;
}

export async function uploadNewsImage(file, folder = "articles") {
  const admin = await getCurrentAdmin();
  if (!admin) throw new Error("Hanya administrator terdaftar yang dapat mengunggah foto.");
  if (!(file instanceof File)) throw new Error("Berkas foto tidak valid.");
  const allowed = ["image/jpeg", "image/png", "image/webp"];
  if (!allowed.includes(file.type)) throw new Error("Format foto harus JPG, PNG, atau WebP.");
  if (file.size > 8 * 1024 * 1024) throw new Error("Ukuran foto maksimal 8 MB.");

  const safeName = file.name.toLowerCase().replace(/[^a-z0-9._-]+/g, "-");
  const path = folder.replace(/[^a-z0-9/_-]/gi, "") + "/" + crypto.randomUUID() + "-" + safeName;
  const { error } = await getClient().storage.from("news-media").upload(path, file, {
    cacheControl: "3600",
    upsert: false,
    contentType: file.type
  });
  if (error) throw error;
  const { data } = getClient().storage.from("news-media").getPublicUrl(path);
  return data.publicUrl;
}
