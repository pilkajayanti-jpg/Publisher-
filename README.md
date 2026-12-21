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
2. Buat akun admin di Authentication > Users.
3. Masukkan UUID akun tersebut ke `public.admin_users`.
4. Gunakan hanya Project URL dan publishable key pada `supabase-config.js`.
5. Jangan pernah memasukkan password, secret key, atau service_role key ke GitHub.
6. Nonaktifkan pendaftaran publik jika hanya admin yang boleh memiliki akses.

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
