# Login, peta, dan notifikasi mobile

Seluruh layar Flutter setelah pembuka memerlukan sesi login. Tombol Mulai membuka login; tautan langsung ke beranda, peta, MAGMA, belajar, tur 3D, kerabat, dan komunitas juga melewati guard. Setelah masuk, aplikasi meneruskan tujuan lokal yang diminta, termasuk ID versi publikasi MAGMA. Tujuan eksternal, login berulang, dan rute yang membutuhkan objek `extra` tidak diteruskan mentah-mentah. Logout memperbarui router dan menghentikan listener/alarm siaran. Sesi Supabase yang masih tersimpan tetap dapat digunakan; aplikasi tidak meminta login ulang pada setiap pembukaan.

Halaman login memakai lanskap Merapi, kartu putih, teks navy, aksen peach/oranye, input berlabel, autofill, dan tata letak yang dapat digulir saat keyboard tampil. Pendaftaran tanpa sesi tetap berada di login dan meminta verifikasi email. Respons tanpa sesi tidak dianggap berhasil masuk.

Khusus pratinjau web pada `/app/` dengan query `demo=1`, form mengambil kredensial akun demo melalui `/api/demo/credentials`. Email dan sandi diisi tanpa submit otomatis, tanpa menimpa input yang sudah diketik, dan tanpa menyimpannya ke password manager. Pilihan Gunakan akun sendiri menghapus isian demo dan memulihkan pendaftaran. Akun demo terverifikasi tidak memerlukan email pendaftaran saat login. Pengaturan SMTP/pengiriman email akun biasa tetap merupakan konfigurasi Supabase, bukan sesuatu yang dilewati oleh guard aplikasi.

Endpoint demo hanya memakai dua env server `WERO_WEB_DEMO_EMAIL`/`WERO_WEB_DEMO_PASSWORD` yang sengaja dibagikan sebagai akun uji bersama. Akun wajib terkonfirmasi, tidak diblokir/dihapus, hanya memiliki peran `CITIZEN` atau tanpa peran tambahan, tidak mempunyai wilayah petugas, dan tidak berada dalam allowlist admin. Android, web biasa tanpa penanda, serta akun pribadi tidak memperoleh autofill demo. Password demo tetap dilarang berada di source, Dart defines, bundle publik, dan APK. Gunakan data simulasi pada akun bersama.

## Mapbox

`GET /api/config` mengembalikan `mapProvider` dan hanya token publik Mapbox berawalan `pk.`. Token tersedia tanpa perlu flag provider ketika `NEXT_PUBLIC_MAPBOX_TOKEN` valid secara format; `MAP_PROVIDER=osm` tetap mematikan Mapbox secara eksplisit. Token yang dicabut atau ditolak tetap perlu diperbarui oleh pemilik akun. Konfigurasi tidak memvalidasi keaktifan token dengan memanggil Mapbox pada setiap permintaan.

`mobile-config.cjs` hanya menyertakan URL backend serta URL dan kunci publik Supabase. Token Mapbox tidak dimasukkan ke Dart defines, bundle demo, atau APK. Aplikasi mengambil konfigurasi lewat backend saat berjalan; sebelum konfigurasi tersedia, peta memakai OpenStreetMap. Konfigurasi dinamis yang secara eksplisit memilih OSM tetap dihormati. Permintaan konfigurasi bersamaan disatukan; hasil sukses dipakai ulang lima menit dalam memori.

Pilihan Satelit, Jalan, dan Topografi memakai style Mapbox yang berbeda; OpenStreetMap menjadi pilihan tersendiri. Kontrol menampilkan sumber yang benar, tanpa label Satelit 3D pada raster. Penggantian style membangun ulang tile layer. Kesalahan tile menampilkan pesan aman tanpa URL/token, tombol mencoba kembali, dan pilihan OpenStreetMap. Tidak ada pengunduhan tile massal atau pemaksaan cache 180 hari. Atribusi mengikuti sumber yang sedang dipakai.

HTTP client tile dipertahankan selama layar hidup agar pergantian konfigurasi tidak memutus client pemuat gambar. Status gagal diteruskan ke UI sebelum provider mengganti tile gagal dengan gambar transparan. Pembatalan permintaan akibat pergeseran peta diabaikan sebagai keadaan normal. Client ditutup saat layar dilepas.

Simpan `NEXT_PUBLIC_MAPBOX_TOKEN` di env Vercel dan redeploy backend setelah perubahan nilainya. Mengganti token publik tidak memerlukan build ulang APK/demo. Endpoint konfigurasi tidak pernah mengembalikan token rahasia `sk.`. Token publik tetap terlihat oleh klien ketika dipakai mengakses Mapbox. Referensi: [Mapbox Static Tiles](https://docs.mapbox.com/api/maps/static-tiles/) dan [pengelolaan token](https://docs.mapbox.com/help/dive-deeper/access-tokens/).

## Notifikasi

Kartu siaran dan kartu inbox MAGMA memakai permukaan putih dan komponen yang sama dengan aplikasi. Paket resmi Flutter `animations` versi 2.2.0 menyediakan transisi OpenContainer: kartu berkembang ke detail dan kembali ke posisi semula. Popup siaran otomatis memakai transisi shared axis berskala; preferensi pengurangan animasi perangkat dihormati. Lihat [OpenContainer](https://pub.dev/documentation/animations/2.2.0/animations/OpenContainer-class.html).

Siaran menampilkan isi pesan petugas, sumber, tujuan, waktu WIB, dan label status. Target wilayah serta pesan dipertahankan pada serialisasi. Label AMAN tidak dikonversi menjadi INFO. Status gunung MAGMA tetap terpisah dari tingkat siaran petugas. Inbox MAGMA meneruskan kode gunung dan ID versi publikasi yang sama; membukanya tidak memicu sirine. Daftar siaran dimuat ulang ketika identitas akun berubah, dan callback siaran lama diabaikan setelah logout.

## Validasi

Tes regresi berada di `test/auth_routing_test.dart`, `test/map_configuration_test.dart`, `test/notification_view_test.dart`, dan `web/tests/public-map-config.test.cjs`. Pemeriksaan UI memakai data berlabel SIMULASI, tanpa akun bawaan atau jalur login khusus pada aplikasi produksi. Uji tile langsung dilakukan dalam jumlah kecil menggunakan token publik; isi token tidak dicatat pada laporan. Uji browser demo wajib memeriksa pintasan tanpa sesi menuju login. Akses fitur setelah login di pengujian browser memakai fixture terisolasi, bukan mutasi database nyata.
