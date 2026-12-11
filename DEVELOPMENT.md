# Pengembangan Wero

Kontrak implementasi dan cara menjalankan proyek ada di [README](README.md) serta [handoff frontend](docs/FRONTEND_HANDOFF.md). [PRODUCT](PRODUCT.md) dan [ARCHITECTURE](ARCHITECTURE.md) memuat rancangan produk; kemampuan yang sudah tersedia dijelaskan pada README.

## Checkout dan konfigurasi

```powershell
git clone https://github.com/ZimrionVarethos/wero.git
cd wero
cd web
npm ci
Copy-Item .env.example .env.local
```

Gunakan Node.js 24.x minimal 24.12. Isi environment milik tim pada `web/.env.local`. `DATABASE_URL` PostgreSQL berbeda dari URL HTTPS Supabase. Jangan memasukkan secret ke `NEXT_PUBLIC_*`, Dart defines, screenshot, atau Git.

```powershell
node scripts/migrate-magma.cjs
npm run dev
```

Script migrasi default melakukan rollback dan membuat fixture sementara yang dibatalkan. `--apply` hanya digunakan setelah hasil dry-run diperiksa. Database baru membutuhkan seluruh migrasi lama secara berurutan; database yang sudah dipakai cukup menerima migrasi yang belum terpasang. Detail ada di [deployment](docs/DEPLOYMENT.md).

## Akun dan wilayah uji

Gunakan akun warga, koordinator, relawan, serta warga pembanding yang terpisah. Pengelola memberikan peran melalui `public.user_roles` dan menetapkan wilayah petugas melalui `public.admin_jurisdictions`. Template SQL ada di [admin_roles_setup.sql](supabase/admin_roles_setup.sql); ganti placeholder dan jalankan hanya melalui akses database tepercaya. Mengganti wilayah profil warga tidak memberikan wewenang dashboard.

Jangan membuat login cepat dengan password di source. Gunakan data simulasi, pisahkan dari kasus nyata, dan hapus fixture setelah pengujian.

## Flutter

Dari root:

```powershell
flutter pub get
node web/scripts/mobile-config.cjs
flutter devices
flutter run --dart-define-from-file=.temp/flutter-defines.json
```

Pastikan `WERO_BACKEND_URL` atau `BACKEND_URL` saat membuat defines menunjuk backend yang dapat dijangkau perangkat. Gunakan HTTPS untuk pengujian perangkat; debug localhost/emulator memerlukan pengaturan jaringan platform yang sesuai. Script hanya mengeluarkan konfigurasi publik.

Build Flutter web menggunakan staging whitelist:

```powershell
powershell -File scripts/build-client-web.ps1
node web/scripts/sync-flutter-web.cjs
```

Untuk APK, ikuti README. Rebuild diperlukan setelah source Flutter berubah; deployment Next.js tidak mengompilasi Flutter secara otomatis.

## Preview statis

```powershell
python web/scripts/preview.py
```

Buka `http://localhost:3000/preview-mobile/splash-review/`. Preview memakai simulasi/arsip bertanggal. Port tersebut harus bebas sebelum menjalankan Next.js. Hasil desain baru diterapkan ke aplikasi setelah diimplementasikan pada `lib/`.

## Pemeriksaan perubahan

Jalankan `npm test`, `npm run lint`, `npm run build` dari `web/`; jalankan `flutter analyze` dan `flutter test` dari root. Gunakan `dart format` untuk file Dart yang diubah. Setelah build publik, jalankan `node web/scripts/check-public-artifacts.cjs` dari root.

Uji ulang akses lintas akun/wilayah, konflik penugasan, retry SOS yang sama, laporan kedaluwarsa, dan jaringan putus sesuai perubahan. Gunakan mock untuk kegagalan/kuota API MAGMA. Jangan login berulang atau memanggil endpoint panitia di luar dokumentasi.
