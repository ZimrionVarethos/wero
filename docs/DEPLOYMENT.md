# Deployment ke proyek Vercel yang sudah ada

## Mempertahankan environment variable
Nama folder lokal tidak menentukan koneksi Vercel. Jika repo GitHub baru dibuat, buka proyek Vercel lama ? Settings ? Git, disconnect repo lama, lalu connect repo baru. Tetap gunakan proyek Vercel yang sama agar konfigurasi environment dan domain tersimpan di proyek tersebut. Pastikan Root Directory = web dan Production Branch sesuai branch repo baru.

Config dapat dibaca/ditarik sesuai izin. Secret tidak dapat dipulihkan sebagai plaintext. Tidak perlu mengekspor Secret untuk memakai ulang proyek yang sama. Jangan membuat endpoint untuk mengeluarkan environment variable ke browser.

Referensi:
- https://vercel.com/docs/project-configuration/git-settings
- https://vercel.com/docs/environment-variables/sensitive-environment-variables

## Sebelum deployment
1. Simpan backup database dan uji dua migrasi 20261211 di database uji. Tinjau RLS, pengiriman ulang, dan penugasan bersamaan.
2. Hapus/rotasi kredensial database yang pernah ditulis dalam kode lama jika masih aktif. Menghapus Git lokal tidak mencabut kredensial.
3. Tambahkan MAGMA_APP_ID dan MAGMA_SECRET_KEY ke environment server Vercel; alias App_ID dan Secret_Key tetap didukung.
4. Jika memiliki token sah, impor MAGMA_ACCESS_TOKEN dan MAGMA_TOKEN_EXPIRES_AT untuk menghindari login baru. Jangan mengganti kredensial panitia atau login berulang.
5. Tetapkan CRON_SECRET. Samakan GitHub secret WERO_CRON_SECRET. Set WERO_BACKEND_URL ke URL deployment yang benar; worker lama tidak lagi diarahkan ke host lama secara hardcoded.
6. Pastikan DATABASE_URL, URL Supabase, dan public anon/publishable key tersedia. CA publik Supabase disertakan agar verifikasi TLS tetap aktif. DATABASE_SSL_CA dapat mengatur CA khusus.
7. Pilih NOTIFICATION_PROVIDER=inbox, MAP_PROVIDER=osm, AI_PROVIDER=offline. Konfigurasi layanan opsional perlu memenuhi ketentuan lomba sebelum diaktifkan.
8. Buat build mobile baru dengan BACKEND_URL yang sesuai. APK dan Flutter web lama harus diganti oleh hasil build terbaru.

## Setelah deployment yang disetujui
Buka /pantauan. Pastikan sumber, status, waktu sinkronisasi, dan laporan terlihat. Uji login petugas, wilayah akses, SOS privat, penawaran/penolakan/penerimaan/keberangkatan, dan pembukaan laporan dari inbox. Uji offline dan 429 menggunakan stub lokal, bukan membebani API MAGMA.

Kode autentikasi dan token tidak boleh berada di web/public, bundle Flutter, log, atau repository. Setelah akses kompetisi berakhir, tampilkan data tersimpan sebagai arsip; jangan menganggapnya hasil sinkronisasi terkini.
