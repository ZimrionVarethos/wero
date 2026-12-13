# Keamanan Wero

## Kontrol pada kode

- Kredensial database, MAGMA, Gemini, dan Firebase Admin hanya berada di environment server. Aset publik diperiksa terhadap nilai secret lokal tanpa mencetaknya.
- Token MAGMA, marker percobaan login, budget, dan cache berada di schema `private`. Login yang belum terkonfirmasi tidak diulang selama satu jam. Lease menghindari refresh bersamaan; koneksi database tidak ditahan saat HTTP berjalan.
- Sesi admin diverifikasi melalui Supabase. Bootstrap `ADMIN_EMAILS` membutuhkan email terverifikasi. Wilayah wewenang petugas berada di `admin_jurisdictions` dan tidak dapat diganti dengan mengedit profil.
- Petugas wilayah tidak dapat menghapus siaran nasional/lintas wilayah atau menjalankan siaran BMKG nasional. Moderasi petugas wilayah dibatasi ke kiriman lokal wilayahnya.
- RLS membatasi SOS privat, inbox, penetapan wilayah, dan perubahan posko. Aksi relawan memakai identitas dari sesi, bukan body, serta mengunci kasus dan kapasitas relawan dalam transaksi.
- Relawan yang baru ditawari tugas tidak dapat menyelesaikan SOS. Penyelesaian oleh relawan membutuhkan status `ARRIVED`; pemilik tetap bisa menyelesaikan kasusnya sendiri.
- Daftar SOS publik membutuhkan login, koordinat valid, radius terbatas, dan hanya menampilkan lokasi perkiraan. API privat menggunakan respons tanpa cache.
- Alarm mobile memeriksa data server, umur publikasi, dan wilayah. Push tanpa ID tidak membunyikan alarm; pembaruan MAGMA bukan pemicu sirene.
- Cache keluarga/komunitas dipisahkan per akun. Kontak/check-in tidak dianggap terkirim ketika server gagal; data keluarga contoh tidak digunakan sebagai fallback.
- Payload mutasi JSON dibatasi 20 KB termasuk request tanpa `Content-Length`. Gemini opsional membutuhkan login dan budget PostgreSQL bersama: 6/menit, 100/hari per akun, dan 1.000/hari total. Batas ini memakai jendela sejak permintaan pertama.
- Panggilan eksternal mempunyai timeout. Error API dan log server menggunakan pesan/kategori aman tanpa respons provider, connection string, token, atau lokasi privat.
- TLS PostgreSQL memverifikasi CA/hostname. Parameter SSL di URL tidak dapat melemahkan konfigurasi TLS. Penonaktifan TLS hanya tersedia untuk localhost nonproduksi.
- Bucket gambar privat membatasi JPEG/PNG/WebP dan ukuran 5 MB. MIME dan ekstensi bukan pengganti pemindaian isi file.
- Header respons menambahkan `nosniff`, kebijakan referrer, batas framing satu origin, serta kebijakan tanpa cache untuk API privat. Preview URL dibatasi ke origin sendiri atau localhost.

## Bukti pemeriksaan

Jalankan tes, lint, dan build dari `web/`, lalu `node scripts/check-public-artifacts.cjs`. Untuk mobile, jalankan `flutter analyze` dan `flutter test` dari root. Sebelum push, gunakan `node web/scripts/check-git-mapbox.cjs origin/main` setelah fetch remote. Panduan lengkap tersedia di [README](README.md).

Hasil pemindaian dependensi yang diwajibkan ketentuan teknis kompetisi disertakan pada [docs/audits](docs/audits/README.md). Dari `web/`, jalankan `npm run audit:report` untuk menghasilkan ulang laporan npm dan advisory Pub/Flutter. Kegagalan jaringan atau respons tidak lengkap tidak dianggap hasil bersih.

Laporan diagnostik internal yang dihasilkan skrip lain disimpan secara lokal di `docs/security/` dan diabaikan Git. Direktori internal tersebut tidak disertakan dalam repository publik. Validasi migrasi menggunakan akun/kasus simulasi dalam savepoint yang di-rollback; hasil pengujian perlu diperiksa sebelum menerapkan migrasi pada lingkungan lain.

Pemeriksaan lokal dan advisory dependensi tidak membuktikan bahwa aplikasi bebas seluruh kerentanan. Uji penugasan lintas perangkat, penggunaan produksi, batas layanan cloud, konfigurasi Supabase, dan notifikasi perangkat terkunci tetap diperlukan.

## Kredensial lama dan pelaporan

Autofill demo web merupakan publikasi sengaja atas akun uji bersama melalui `/api/demo/credentials`, bukan penyimpanan secret dalam build. Dua env `WERO_WEB_DEMO_EMAIL`/`WERO_WEB_DEMO_PASSWORD` hanya boleh menunjuk akun warga terverifikasi tanpa peran tambahan atau wilayah petugas; allowlist admin, akun terhapus, dan akun diblokir ditolak. Endpoint memakai query berparameter dan respons no-store. Login tetap melalui Supabase dan seluruh pemeriksaan akses normal tetap berlaku. Akun ini bukan sandbox; gunakan data simulasi. Password demo juga dipindai oleh pemeriksaan artefak publik agar tidak masuk commit.

Password akun demo pernah ditulis di kode lama dan telah dihapus dari source serta build terbaru. Pemilik akun harus mengganti password dan mencabut sesi lama. Hapus akun demo atau gunakan akun uji dengan peran minimum. Connection string database yang pernah di-hardcode juga perlu dirotasi jika masih aktif; menghapus source atau Git lokal tidak mencabut kredensial yang telah tersalin.

Jangan melaporkan secret melalui issue publik. Laporkan kerentanan kepada pengelola secara privat dengan rute, langkah reproduksi, dan data simulasi yang tidak memuat identitas/lokasi warga.
