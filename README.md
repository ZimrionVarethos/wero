# Wero ? informasi geologi dan koordinasi bantuan
Wero membantu warga memilih gunung pantauan, membaca status dan rekomendasi MAGMA Indonesia/PVMBG, menyimpan laporan untuk dibaca offline, serta mengirim SOS ke posko. Dashboard web membantu petugas membaca laporan resmi dan menawarkan penugasan kepada relawan.

Wero bukan kanal peringatan resmi PVMBG. Tingkat aktivitas gunung mengikuti sumber MAGMA; indikator gempa Wero dan pesan petugas bukan status resmi MAGMA.

## Komponen
- Flutter/Dart untuk warga dan relawan; versi tepat ada di pubspec.lock.
- Next.js/React untuk web, backend MAGMA, dan dashboard.
- PostgreSQL/PostGIS dengan Supabase Auth dan RLS.
- MAGMA API v2 sebagai sumber status/laporan gunung. BMKG sebagai sumber tambahan gempa dan cuaca.
- Inbox berbasis PostgreSQL sebagai jalur notifikasi standar. FCM opsional.
- OpenStreetMap sebagai peta standar. Mapbox dan Gemini opsional dan dinonaktifkan secara standar.

## Menjalankan backend
Gunakan Node.js 24.12 atau lebih baru dalam jalur 24.x. package.json memilih Node 24.x untuk deployment Vercel.
```sh
cd web
npm ci
# Salin .env.example ke .env.local dan isi konfigurasi server.
npm run dev
```
Aplikasi membaca konfigurasi dari **web/.env.local**. Jangan memasukkan Secret Key MAGMA ke konfigurasi mobile atau NEXT_PUBLIC_*.

Terapkan migrasi lama berurutan ke database pengujian, lalu:
1. supabase/migrations/20261211000100_magma_cache.sql
2. supabase/migrations/20261211000200_sos_dispatch_security.sql

Jangan mengulang seluruh migrasi lama pada database live yang sudah dipakai. Tinjau dan uji dua migrasi baru sebelum menerapkannya. Detail ada di [panduan deployment](docs/DEPLOYMENT.md).

Rute:
- /pantauan: pantauan MAGMA publik.
- /admin/magma: laporan dan rekomendasi untuk petugas.
- /admin/sos: antrean kasus dan penawaran tugas.
- /api/magma/volcanoes dan /api/magma/reports/{code}: proxy backend dengan cache bersama.

## Menjalankan mobile
```sh
flutter pub get
node web/scripts/mobile-config.cjs
flutter run --dart-define-from-file=.temp/flutter-defines.json
```
Script konfigurasi hanya menyalin URL backend, URL Supabase, dan kunci publik. Kredensial MAGMA, database, Firebase Admin, dan Gemini tidak ikut dibundel.

```sh
powershell -File scripts/build-client-web.ps1
flutter build apk --release --dart-define-from-file=.temp/flutter-defines.json --no-tree-shake-icons
```
**Jangan menjalankan flutter build web langsung dari root.** Folder web juga memuat backend Next.js dan environment server; gunakan staging whitelist pada scripts/build-client-web.ps1.

Publikasi build Flutter web ke web/public/app dilakukan dengan web/scripts/sync-flutter-web.cjs setelah build. APK rilis memerlukan setup Android/Firebase sesuai target; jangan menganggap APK lama di public sebagai hasil kode terbaru.

## Data, cache, dan batas fitur
Backend menyimpan token, cooldown login, anggaran permintaan, dan cache di schema private. Login tidak diulang sebelum satu jam ketika hasilnya belum pasti. Pengambilan data bersama memakai TTL 5 menit, jeda kegagalan, dan batas internal di bawah kuota MAGMA.

Aplikasi menyimpan laporan beserta waktu sinkronisasi. Salinan offline dan cache kedaluwarsa diberi label. Tanggal laporan berasal dari sumber; waktu sinkronisasi ditampilkan terpisah.

Fitur simpan posko menyimpan metadata titik. **Tile peta, navigasi jalan, dan perhitungan jalur evakuasi offline belum tersedia.** Tidak ada klaim jalur aman otomatis. Titik posko perlu validasi pengelola setempat.

SOS privat hanya dibuka pemilik, petugas sesuai wilayah, dan relawan yang ditugaskan. Pengiriman memakai ID permintaan yang tetap saat percobaan ulang. Penawaran, penerimaan, keberangkatan, kedatangan, dan penyelesaian adalah status terpisah.

## Notifikasi
.github/workflows/magma_sync.yml memanggil backend setiap lima menit. Atur GitHub Actions secrets WERO_BACKEND_URL dan WERO_CRON_SECRET; nilainya harus cocok dengan backend.
Inbox tidak menjamin pemberitahuan ketika aplikasi ditutup. FCM opsional perlu konfigurasi platform, pemeriksaan ketentuan lomba, dan uji perangkat terkunci. Replay untuk demo wajib berlabel Simulasi.

## Pemeriksaan
```sh
cd web
npm test
npm run lint
npm run build
# Kembali ke root:
flutter analyze
flutter test
```
Laporan dependensi dan pengumpulan: [SUBMISSION.md](SUBMISSION.md), [SECURITY.md](SECURITY.md), [THIRD_PARTY.md](THIRD_PARTY.md), dan [AI_USAGE.md](AI_USAGE.md).

Lisensi karya tim dan dokumen pengalihan hak ekonomi harus ditetapkan serta ditandatangani pemilik karya. Komponen pihak ketiga tetap mengikuti lisensinya; inventaris otomatis tidak membuktikan izin atas aset buatan/desain lama.

APK demo menggunakan signing debug yang sudah ada di proyek; konfigurasi signing produksi diperlukan untuk distribusi produksi.
