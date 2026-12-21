# NOUS1 Publisher

**BERPIKIR TAJAM, MENGUNGKAP KEBENARAN.**

NOUS1 Publisher adalah fondasi platform penerbitan digital dengan divisi berita, iklan digital, video/konten, jaringan mitra media, statistik, dan profil redaksi.

## Status saat ini

Repository ini memiliki antarmuka admin (index.html) dan halaman pembaca (reader.html). Namun, versi yang sedang tayang masih **prototipe front-end**:
- Data berita masih tersimpan di penyimpanan browser (localStorage), bukan database bersama.
- Berita berstatus “Terbit” belum otomatis tersedia untuk pengunjung dari perangkat lain.
- Belum ada login administrator yang aktif.
- Foto masih disimpan di browser, belum diunggah ke penyimpanan media online.
- Menu iklan, video, mitra, dan statistik masih berupa pencatatan lokal, bukan layanan terintegrasi.

Jangan gunakan prototipe ini untuk menyimpan data redaksi penting atau data pribadi yang sensitif.

## Layanan backend yang direncanakan

Backend awal direncanakan menggunakan Supabase (paket gratis memiliki batas penggunaan dan ketentuan layanan). File supabase-setup.sql menyiapkan tabel berita, daftar izin administrator, profil media, susunan redaksi, bucket foto berita, dan pemeriksaan admin yang menghindari kebijakan RLS rekursif.

SQL tersebut **belum dijalankan** pada proyek Supabase mana pun. Karena itu, database dan autentikasi online belum aktif.

## Langkah satu kali yang memerlukan pemilik akun

1. Buat proyek di https://supabase.com/dashboard dan pilih paket yang sesuai.
2. Di Authentication, buat akun administrator secara manual. Nonaktifkan pendaftaran publik setelah akun admin dibuat.
3. Jalankan seluruh isi supabase-setup.sql melalui SQL Editor.
4. Salin UUID pengguna admin dari Supabase Authentication > Users, lalu jalankan di SQL Editor: INSERT INTO public.admin_users (user_id) VALUES ('UUID-ADMIN');
5. Ambil Project URL dan publishable key dari pengaturan API proyek. Publishable key boleh digunakan pada aplikasi browser dengan RLS yang benar. **Jangan pernah memasukkan secret/service-role key ke file situs atau GitHub.**
6. Integrasi aplikasi dengan proyek tersebut harus diselesaikan dan diuji sebelum penerbitan publik digunakan.

Jangan mengirim kata sandi kepada pengembang atau menaruhnya di GitHub. Gunakan akun administrator yang hanya diketahui pemilik media.

## Menjalankan versi statis

Situs: https://pilkajayanti-jpg.github.io/Publisher-/

Halaman admin: index.html
Halaman pembaca: reader.html

## Tahap pengembangan berikutnya

- Integrasi Supabase Auth dan pembatasan admin.
- Sinkronisasi berita, profil redaksi, dan tim redaksi ke database.
- Upload foto unggulan dan foto pendukung ke Storage.
- Halaman pembaca mengambil berita terbit dari database.
- Pengujian di Android, browser berbeda, dan perangkat pengunjung.
- SEO per artikel, sitemap dinamis, pencadangan, audit keamanan, serta pengujian performa.

## Catatan tentang jangkauan

Platform yang dapat diakses secara global tidak otomatis menjadi media dengan pembaca global. Jangkauan membutuhkan kualitas jurnalistik, verifikasi, konsistensi penerbitan, distribusi, kepercayaan pembaca, dan pengembangan teknis berkelanjutan.


## Berkas koneksi backend (fondasi integrasi)

- `supabase-config.js`: tempat URL proyek dan publishable key. Nilainya sengaja kosong sampai proyek Supabase pemilik dibuat.
- `supabase-client.js`: fungsi dasar autentikasi email, pemeriksaan daftar admin, membaca berita terbit, menyimpan berita, dan mengunggah foto.
- Kedua berkas ini **belum dihubungkan ke antarmuka index.html/reader.html**. Jangan menganggap login atau sinkronisasi sudah aktif sebelum integrasi antarmuka dan pengujian selesai.
- Jangan pernah memasukkan password admin, secret key, atau service_role key ke repository publik.
