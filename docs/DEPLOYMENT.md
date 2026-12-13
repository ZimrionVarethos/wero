# Deployment ke proyek Vercel yang sudah ada

## Mempertahankan environment variable
Nama folder lokal tidak menentukan koneksi Vercel. Jika repo GitHub baru dibuat, buka proyek Vercel lama ? Settings ? Git, disconnect repo lama, lalu connect repo baru. Tetap gunakan proyek Vercel yang sama agar konfigurasi environment dan domain tersimpan di proyek tersebut. Pastikan Root Directory = web dan Production Branch sesuai branch repo baru.

Config dapat dibaca/ditarik sesuai izin. Secret tidak dapat dipulihkan sebagai plaintext. Tidak perlu mengekspor Secret untuk memakai ulang proyek yang sama. Jangan membuat endpoint untuk mengeluarkan environment variable ke browser.

Referensi:
- https://vercel.com/docs/project-configuration/git-settings
- https://vercel.com/docs/environment-variables/sensitive-environment-variables

## Sebelum deployment
1. Simpan backup database dan uji tiga migrasi 20261211 serta `20261213000100_family_privacy.sql` di database uji. Tinjau RLS, pengiriman ulang, dan penugasan bersamaan.
2. Hapus/rotasi kredensial database yang pernah ditulis dalam kode lama jika masih aktif. Menghapus Git lokal tidak mencabut kredensial.
3. Tambahkan MAGMA_APP_ID dan MAGMA_SECRET_KEY ke environment server Vercel; alias App_ID dan Secret_Key tetap didukung.
4. Jika memiliki token sah, impor MAGMA_ACCESS_TOKEN dan MAGMA_TOKEN_EXPIRES_AT untuk menghindari login baru. Jangan mengganti kredensial panitia atau login berulang.
5. Tetapkan CRON_SECRET. Samakan GitHub secret WERO_CRON_SECRET. Set WERO_BACKEND_URL ke URL deployment yang benar; worker lama tidak lagi diarahkan ke host lama secara hardcoded.
6. Pastikan DATABASE_URL, URL Supabase, dan public anon/publishable key tersedia. CA publik Supabase disertakan agar verifikasi TLS tetap aktif. DATABASE_SSL_CA dapat mengatur CA khusus.
7. Pilih NOTIFICATION_PROVIDER=inbox, MAP_PROVIDER=osm, AI_PROVIDER=offline. Konfigurasi layanan opsional perlu memenuhi ketentuan lomba sebelum diaktifkan.
8. Buat build mobile baru dengan BACKEND_URL yang sesuai. APK dan Flutter web lama harus diganti oleh hasil build terbaru.

## Setelah deployment yang disetujui
Buka /cek-update dan pilih Aktivitas gunung api. Pastikan sumber, status, waktu sinkronisasi, dan laporan terlihat. Uji pilihan gempa melalui fixture BMKG, About, serta redirect URL belajar/pantauan lama. Uji login petugas, wilayah akses, SOS privat, penawaran/penolakan/penerimaan/keberangkatan, dan pembukaan laporan dari inbox. Uji offline dan 429 menggunakan stub lokal, bukan membebani API MAGMA.

Kode autentikasi dan token tidak boleh berada di web/public, bundle Flutter, log, atau repository. Setelah akses kompetisi berakhir, tampilkan data tersimpan sebagai arsip; jangan menganggapnya hasil sinkronisasi terkini.

## Jika dashboard 500 dan MAGMA 503

`NEXT_PUBLIC_SUPABASE_URL` adalah alamat HTTPS untuk Auth/REST; `DATABASE_URL` adalah koneksi PostgreSQL yang diperlukan dashboard dan cache MAGMA. Keduanya harus tersedia pada environment deployment yang sama. Jangan mengisi `DATABASE_URL` dengan alamat HTTPS Supabase.

Backend lama memiliki fallback koneksi PostgreSQL di source. Fallback tersebut sudah dihapus; semua deployment sekarang harus menyediakan `DATABASE_URL` sebagai Secret. Konfigurasi backend lokal dibaca dari `web/.env.local`, sedangkan file `.env.local` di root tidak otomatis dibaca oleh Next.js di direktori web.

Respons baru membedakan `DATABASE_NOT_CONFIGURED`, `DATABASE_AUTH_FAILED`, `DATABASE_CA_MISSING`, `DATABASE_TLS_FAILED`, dan `DATABASE_MIGRATION_REQUIRED`. Kategori itu aman dibagikan untuk diagnosis; jangan membagikan nilai environment.

Untuk lingkungan yang belum dimigrasikan, jalankan dari `web/`:

```sh
node scripts/migrate-magma.cjs
# Default hanya validasi dalam transaksi dan rollback.
node scripts/migrate-magma.cjs --apply
node scripts/migrate-family.cjs
node scripts/migrate-family.cjs --apply
```

Script membuat snapshot definisi fungsi/policy/constraint di `.temp/migration-backups`, membuat fixture akun/kasus hanya dalam savepoint yang selalu dibatalkan, dan memvalidasi akses cache/SOS sebelum commit. Deployment yang memakai database yang sama berbagi cache token dan budget API. Uji alur lintas akun dan penugasan bersamaan tetap diperlukan secara terpisah.

## Penetapan wilayah petugas

Migrasi `20261211000300_authorization_boundaries.sql` memindahkan sumber wewenang petugas dari profil yang bisa diedit ke `public.admin_jurisdictions`. Penetapan awal mengambil wilayah profil petugas yang sudah memiliki peran `GOVERNMENT_ADMIN`; tinjau bahwa penetapan tersebut benar. Perubahan selanjutnya hanya melalui SQL/server tepercaya. Akun petugas tanpa penetapan wilayah mendapat 403. Perpindahan wilayah profil warga tidak mengubah wewenang dashboard.

Migrasi juga menyembunyikan tiga seed bencana lama dan menonaktifkan lima titik posko contoh yang belum diverifikasi serta masih cocok dengan nilai seed asli. Data tidak dihapus. Siapkan posko terverifikasi sebelum demo.

Ganti password akun demo lama dan cabut sesinya. Build terbaru menghapus login cepat bawaan, tetapi source/build yang pernah tersalin tetap perlu diperlakukan sebagai eksposur password.
