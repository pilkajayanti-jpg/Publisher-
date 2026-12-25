# NOUS1 Publisher

**BERPIKIR TAJAM, MENGUNGKAP KEBENARAN.**

## Status implementasi
- Halaman admin: login Supabase, pengelolaan berita, unggah foto utama dan foto pendukung, profil media, serta Box Redaksi.
- Halaman publik: daftar berita terbit, halaman artikel, profil media, Box Redaksi, pedoman media siber, kontak, dan tautan berbagi WhatsApp/Facebook/X.
- Database dan penyimpanan foto menggunakan Supabase; akses tulis dibatasi untuk akun yang terdaftar di `public.admin_users` melalui RLS.
- Deployment menggunakan GitHub Pages.

## Tautan
- Situs pembaca: https://pilkajayanti-jpg.github.io/Publisher-/reader.html
- Halaman admin: https://pilkajayanti-jpg.github.io/Publisher-/
- Repository: https://github.com/pilkajayanti-jpg/Publisher-

## Pengaturan Supabase yang harus tetap dijaga
1. Jalankan `supabase-setup.sql` pada SQL Editor proyek Supabase.
2. Jalankan `supabase-upgrade-article-views.sql` untuk penghitung pembaca.
3. Jalankan `supabase-upgrade-viewer-audit.sql` untuk koreksi statistik viewer yang tercatat.
4. Jalankan `supabase-upgrade-ads-settings.sql` untuk pengaturan logo, identitas situs, dan manajemen iklan.
5. Buat akun admin di Authentication > Users.
6. Masukkan UUID akun tersebut ke `public.admin_users`.
7. Gunakan hanya Project URL dan publishable key pada `supabase-config.js`.
8. Jangan pernah memasukkan password, secret key, atau service_role key ke GitHub.
9. Nonaktifkan pendaftaran publik jika hanya admin yang boleh memiliki akses.

## Batasan dan tahap lanjutan
Versi ini adalah fondasi penerbitan berita, belum seluruh sistem media besar yang pernah direncanakan. Modul iklan digital, video, jaringan mitra/publisher, statistik, peran redaksi bertingkat, workflow persetujuan, pencadangan, sitemap artikel dinamis, metadata SEO per artikel, serta integrasi distribusi otomatis masih perlu dibangun dan diuji. Berbagi sosial saat ini menggunakan tautan berbagi, bukan autoposting ke akun sosial.

Akses global tidak menjamin otomatis memperoleh pembaca global. Jangkauan memerlukan kualitas jurnalistik, verifikasi, konsistensi, distribusi, dan pengembangan berkelanjutan.

## Pengujian sebelum dipakai untuk berita sungguhan
- Uji login admin dari perangkat/browser.
- Buat berita Draft dan pastikan tidak muncul ke publik.
- Uji Terbit dan pastikan tampil di halaman pembaca.
- Uji foto utama dan beberapa foto pendukung.
- Uji edit/hapus berita, profil media, dan Box Redaksi.
- Uji halaman publik tanpa login.


## Perbaikan stabilisasi (cabang pengujian)
- Daftar berita admin kini menampilkan jumlah viewer dan menyediakan tombol koreksi viewer yang tercatat melalui fungsi audit.
- Penyimpanan berita mencegah klik ganda dan mempertahankan tanggal publikasi asli saat artikel terbit diedit.
- Warna identitas situs dan teks footer dari Pengaturan Situs kini diterapkan pada halaman publik; slot iklan Footer juga ditampilkan di beranda.
- Perubahan ini berada pada cabang `nous1/stabilization-2026-12-25` untuk ditinjau sebelum digabung ke `main`.

**Penting:** kode website saja tidak dapat menjalankan migrasi database. Jika migrasi SQL di atas belum dijalankan, fitur terkait dapat menampilkan error seperti kolom atau tabel tidak ditemukan. Jalankan tiap file SQL satu kali sesuai urutan sebelum menguji semua modul.


## NOUS1 Multi Publisher (WordPress)
- Halaman distribusi: `distribution.html`, dapat dibuka dari tombol **Distribusi Media** di admin.
- Koneksi mitra: WordPress REST API melalui Application Password khusus integrasi.
- Jalankan `supabase-multi-publisher.sql` satu kali setelah skema utama.
- Deploy `supabase/functions/nous1-publisher/index.ts` sebagai Supabase Edge Function bernama `nous1-publisher`.
- Edge Function memvalidasi sesi admin dan menyimpan kredensial pada tabel privat yang tidak dapat dibaca dari browser.
- Di setiap situs WordPress mitra, buat Application Password untuk akun editor/administrator khusus integrasi; masukkan alamat HTTPS, username, dan Application Password pada halaman Distribusi Media.
- Uji koneksi dahulu. Setelah itu pilih artikel berstatus Terbit, centang beberapa media, lalu pilih **Terbit langsung** atau **Simpan sebagai draft**.
- Riwayat distribusi menyimpan status dan tautan artikel pada media tujuan. Mengirim ulang artikel yang sama akan memperbarui post WordPress yang sebelumnya dibuat oleh NOUS1.
- Versi pertama hanya mendukung WordPress. Situs non-WordPress membutuhkan API atau plugin integrasi resmi dari pengelolanya.
- Belum ada pengujian terhadap situs mitra nyata. Jangan gunakan kredensial utama akun WordPress; buat Application Password khusus dan cabut jika tidak lagi digunakan.
