# Wero — we are hero

Platform kesiapsiagaan dan tanggap darurat bencana berbasis spasial dan komunitas untuk Indonesia. Wero menghubungkan informasi bersumber, aplikasi warga, SOS, dan dashboard koordinasi petugas. Flutter menyediakan fitur warga dan materi belajar; Next.js menyediakan pengenalan produk, download APK, Cek Update, dashboard, serta backend.

Wero bukan kanal peringatan resmi PVMBG. Level aktivitas gunung mengikuti MAGMA. Indikator gempa BMKG yang dihitung Wero, laporan warga, dan siaran petugas harus ditampilkan sebagai informasi dari sumber yang berbeda.

## Mulai di sini

| Keperluan | Dokumen |
| --- | --- |
| Meneruskan desain dan implementasi frontend | [FRONTEND_HANDOFF.md](docs/FRONTEND_HANDOFF.md) |
| Environment, migrasi, dan Vercel | [DEPLOYMENT.md](docs/DEPLOYMENT.md) |
| Batas produk dan arsitektur | [PRODUCT.md](PRODUCT.md), [ARCHITECTURE.md](ARCHITECTURE.md) |
| Kontrol keamanan dan hasil pemeriksaan | [SECURITY.md](SECURITY.md), [docs/security](docs/security) |
| Pengumpulan lomba, komponen, dan AI | [SUBMISSION.md](SUBMISSION.md), [THIRD_PARTY.md](THIRD_PARTY.md), [AI_USAGE.md](AI_USAGE.md) |

## Struktur proyek

| Lokasi | Isi |
| --- | --- |
| `lib/screens`, `lib/widgets`, `lib/theme` | Layar, komponen, dan token desain Flutter |
| `lib/core/providers`, `lib/services`, `lib/models` | State, integrasi data, dan model aplikasi |
| `web/src/app`, `web/src/components` | Halaman Next.js, dashboard, komponen, dan rute API |
| `web/src/lib/magma` | Normalisasi, token, cache bersama, budget, dan sinkronisasi MAGMA |
| `supabase/migrations` | Skema PostgreSQL/PostGIS, fungsi, grant, dan RLS |
| `web/public/preview-mobile` | Prototipe statis berlabel simulasi; terpisah dari Flutter |
| `scripts`, `web/scripts` | Build aman, migrasi, inventaris, dan pemeriksaan aset |

## Backend lokal

Gunakan Node.js 24.12 atau lebih baru pada jalur 24.x, Flutter/Dart yang kompatibel dengan `pubspec.lock`, serta database Supabase dengan PostGIS.

```powershell
cd web
npm ci
Copy-Item .env.example .env.local
npm run dev
```

Isi `web/.env.local` sebelum menjalankan backend. Next.js membaca environment di direktori `web`; `.env.local` pada root bukan sumber konfigurasi backend secara otomatis.

| Variabel | Penggunaan |
| --- | --- |
| `NEXT_PUBLIC_SUPABASE_URL` | URL HTTPS Supabase untuk Auth/REST |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Kunci publik Supabase; alias `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` didukung |
| `DATABASE_URL` | Koneksi PostgreSQL server, biasanya pooler port 6543; berbeda dari URL HTTPS Supabase |
| `MAGMA_APP_ID`, `MAGMA_SECRET_KEY` | Login MAGMA hanya dari backend |
| `MAGMA_ACCESS_TOKEN`, `MAGMA_TOKEN_EXPIRES_AT` | Impor opsional token sah yang sudah diterbitkan agar tidak login ulang |
| `CRON_SECRET` | Bearer rahasia untuk sinkronisasi terjadwal |
| `WERO_BACKEND_URL` | URL backend yang disalin ke konfigurasi build mobile |
| `YT_URL` | Link video YouTube demo Wero pada landing; opsional, tersedia fallback jika kosong atau tidak valid |

Default layanan adalah `NOTIFICATION_PROVIDER=inbox` dan `AI_PROVIDER=offline`. Peta memilih Mapbox saat `NEXT_PUBLIC_MAPBOX_TOKEN` berisi token publik `pk.` yang aktif dan `MAP_PROVIDER` tidak diisi atau bernilai `mapbox`; gunakan `MAP_PROVIDER=osm` untuk memilih OpenStreetMap secara eksplisit. FCM, Mapbox, dan Gemini memerlukan konfigurasi terpisah serta pemeriksaan ketentuan lomba. Kunci server tidak boleh memakai awalan `NEXT_PUBLIC_` atau masuk ke Dart defines.

Untuk video demo di landing, isi `YT_URL` dengan link YouTube pada Environment Variables Vercel, lalu redeploy. Lokal memakai `YT_URL` di `web/.env.local`. Nilai dibaca saat build, tanpa awalan `NEXT_PUBLIC_`. Jika belum diisi atau URL tidak valid, tampil poster “Video demo segera hadir”. Player mengikuti format embed dan domain [Privacy Enhanced Mode YouTube](https://support.google.com/youtube/answer/171780?hl=en), tanpa autoplay.

### Database

Untuk database baru, terapkan migrasi berurutan. Database lama yang telah memiliki migrasi dasar cukup menerima migrasi yang belum terpasang:

1. `20261211000100_magma_cache.sql`
2. `20261211000200_sos_dispatch_security.sql`
3. `20261211000300_authorization_boundaries.sql`
4. `20261213000100_family_privacy.sql`

Dari `web/`, jalankan validasi terlebih dahulu:

```powershell
node scripts/migrate-magma.cjs
node scripts/migrate-magma.cjs --apply
node scripts/migrate-family.cjs
node scripts/migrate-family.cjs --apply
```

Perintah pertama melakukan rollback. Script menyimpan snapshot definisi database di `.temp/migration-backups` dan menguji akses dengan fixture yang seluruhnya dibatalkan. Migrasi ketiga memisahkan wilayah wewenang petugas dalam `public.admin_jurisdictions`, memperketat RLS posko/SOS, serta menyembunyikan seed bencana dan posko simulasi lama yang belum diverifikasi. Tinjau penetapan wilayah awal yang disalin dari profil petugas lama. Penetapan berikutnya harus melalui SQL/server tepercaya, bukan edit profil warga.

### Halaman

Ikon bulan/matahari di sebelah navigasi mengganti tema web terang/gelap. Pilihan disimpan pada `wero-theme` di browser; kunjungan tanpa pilihan mengikuti tema perangkat. Ornamen lanskap pixel art memakai WebP teroptimasi yang mengikuti detail gambar hero, dengan gradasi terang/gelap dan potongan yang diselaraskan pada sambungan hero. Panel teks memakai permukaan yang tetap terbaca. Iframe demo Flutter tetap memakai tema aplikasinya sendiri. Prompt dan asal aset ada di `docs/art/merapi-foothills-dense-v1.prompt.txt`.

- `/`: landing page dan demo mobile.
- `/demo`: aplikasi Flutter interaktif dengan pintasan layar pembuka, login, MAGMA, peta, video mitigasi, dan belajar. Seluruh layar aplikasi setelah pembuka memerlukan login, termasuk tautan langsung. Sesi yang masih tersimpan tetap dapat digunakan.
- `/about`: tentang Wero, peran warga/petugas/relawan, dan mekanisme informasi, peta, SOS, akses, serta salinan offline.
- `/cek-update`: pilihan pemeriksaan gunung api MAGMA, informasi gempa BMKG, dan akses peta bantuan di aplikasi. Data dimuat saat pemeriksaan dipilih; berpindah pilihan mempertahankan hasil tanpa polling.
- `/pantauan`: pengalihan ke Cek Update dengan pilihan kode gunung yang valid tetap diteruskan.
- `/belajar` dan subrute lama: pengalihan ke About; materi belajar tersedia melalui aplikasi mobile.
- `/admin/login`: login petugas menggunakan Supabase Auth.
- `/admin/magma`, `/admin/sos`, `/admin/siaran`: laporan resmi dan operasi petugas.

Berikan peran melalui `public.user_roles`. `ADMIN_EMAILS` hanya untuk bootstrap akun dengan email terverifikasi; kosongkan setelah peran resmi disiapkan. Demo web dapat memakai akun warga khusus yang dikonfigurasi melalui env; tidak ada password bawaan di source atau hasil build.

## Mobile dan build

Alur login wajib, konfigurasi Mapbox, dan transisi notifikasi dijelaskan pada [panduan mobile](docs/MOBILE_AUTH_MAP_NOTIFICATIONS.md). Guard Flutter tidak menggantikan pemeriksaan izin di backend/RLS.

Pratinjau `/demo` dan HP pada landing menandai iframe dengan `demo=1`. Setelah Mulai membuka login, aplikasi mengambil akun dari `GET /api/demo/credentials` untuk mengisi email/kata sandi; pengguna tetap menekan Masuk ke Wero dan melalui Supabase Auth biasa. Android dan Flutter web tanpa penanda demo tidak memakai autofill ini. Input yang sudah diketik tidak ditimpa, dan Gunakan akun sendiri membersihkan isian demo serta mengembalikan pendaftaran biasa.

Isi `WERO_WEB_DEMO_EMAIL` dan `WERO_WEB_DEMO_PASSWORD` di env server lokal/Vercel menggunakan akun uji terverifikasi dengan peran `CITIZEN`. Endpoint menolak akun hilang, belum terkonfirmasi, diblokir, dihapus, memiliki peran tambahan/wilayah petugas, atau masuk `ADMIN_EMAILS`. Kredensial akun demo sengaja tersedia kepada pengunjung web, sehingga akun tersebut digunakan bersama untuk data simulasi. Respons tidak boleh di-cache dan kredensial tidak masuk Dart defines, bundle, APK, maupun log. Ini login akun warga biasa, bukan sandbox atau bypass autentikasi.

Dari root repo:

```powershell
flutter pub get
node web/scripts/mobile-config.cjs
flutter run --dart-define-from-file=.temp/flutter-defines.json
```

Script hanya menyalin URL backend, URL Supabase, dan kunci publik Supabase. Token Mapbox tidak masuk Dart defines, bundle demo, maupun APK; aplikasi mengambil token publik `pk.` lewat `/api/config` dari env Vercel saat berjalan. Token rahasia `sk.` tidak boleh dipakai untuk peta klien. Untuk menghasilkan build publik:

```powershell
powershell -File scripts/build-client-web.ps1
node web/scripts/sync-flutter-web.cjs
flutter build apk --release --dart-define-from-file=.temp/flutter-defines.json --no-tree-shake-icons
Copy-Item build/app/outputs/flutter-apk/app-release.apk web/public/wero.apk
```

**Gunakan script staging untuk Flutter web.** Folder `web/` juga menyimpan backend dan environment; `flutter build web` langsung dari root berisiko menyalinnya ke aset publik. Staging menggunakan daftar file yang diizinkan dan menolak direktori backend/environment.

Sebelum commit hasil build, jalankan `node web/scripts/check-public-artifacts.cjs`. Pemeriksaan ini menolak token Mapbox dalam aset publik serta isi APK, dan kredensial server dalam aset publik/Next.js. Sebelum push, `node web/scripts/check-git-mapbox.cjs origin/main` memeriksa seluruh blob baru pada riwayat commit yang akan dikirim, termasuk isi APK. Fetch remote terlebih dahulu agar acuan `origin/main` terkini.

Untuk memperbarui demo browser setelah mengedit Flutter, cukup jalankan dari root:

```powershell
powershell -File scripts/update-mobile-demo.ps1
cd web
npm run dev -- --port 3100
```

Buka `http://localhost:3100/demo` atau bagian Demo di landing page. Demo memakai build Flutter yang sama dengan aplikasi, dengan viewport 390 × 844, pintasan layar, dan waktu build WIB. `/demo?route=/video-mitigasi` membuka video mitigasi; tautan lama `/volcano-tour` dialihkan ke layar ini. `/demo?route=/belajar/gunung-api` membuka panduan gunung api native. Fitur akun tetap memerlukan login. Backend demo yang dihosting di `/app/` mengikuti domain tempat demo dibuka; Android dan server pengembangan Flutter terpisah menggunakan `BACKEND_URL` dari Dart defines.

Hasil pembaruan ada di `web/public/app`; sertakan folder itu dalam commit/push. Build Vercel biasa hanya membangun Next.js, sehingga perubahan `lib/` perlu dibangun melalui script di atas sebelum push. Website publik menampilkan pembaruan setelah deployment selesai. Jika server produksi lokal sudah berjalan dengan `npm start`, restart server setelah mengganti aset demo.

## Materi belajar

Materi gunung api, gempa, tsunami, dan gerakan tanah disediakan di aplikasi Flutter, termasuk rujukan, pemeriksaan editorial, kuis, dan bacaan offline. Website publik tidak lagi menampilkan katalog belajar, progres, atau kuis. Halaman dan tautan unduhan belajar web yang lama mengarahkan pengunjung ke penjelasan aplikasi pada About.

Sumber materi bersama ada di `web/src/content/learning.json`. Setelah menyuntingnya, naikkan versi/tanggal dan jalankan `node web/scripts/sync-learning-content.cjs`; script build demo juga menyinkronkan otomatis. File `lib/data/geology_guides_data.dart` merupakan hasil generator, lalu dipakai panduan Flutter offline. Proses peninjauan dan skenario uji pengguna ada di [EDUCATION.md](docs/EDUCATION.md).

APK demo memakai signing debug. Signing produksi dan uji perangkat nyata tetap diperlukan untuk distribusi produksi. Setelah mengganti kode Flutter, rebuild Flutter web dan APK agar demo yang diunduh sesuai source.

## Perilaku yang harus dipertahankan

Backend MAGMA memakai cache PostgreSQL bersama dengan TTL lima menit, lease untuk mencegah refresh ganda, jeda kegagalan, dan budget internal di bawah kuota panitia. Koneksi database dilepas sebelum menunggu HTTP. Marker percobaan login sudah di-commit sebelum login; hasil yang belum pasti tidak memicu login ulang selama satu jam.

Tampilkan sumber, tanggal publikasi, dan waktu sinkronisasi secara terpisah. Salinan offline/arsip/kedaluwarsa harus berlabel. Kode gunung berasal dari katalog API; jangan membuat kode sendiri atau mengarang laporan ketika API gagal.

SOS baru dianggap terkirim setelah server mengonfirmasi. Retry memakai ID yang sama. Penawaran, penerimaan, keberangkatan, kedatangan, dan penyelesaian merupakan status terpisah. Kasus privat hanya dapat dibaca pemilik, petugas sesuai wilayah penugasan, dan relawan yang ditugaskan. Alarm aplikasi memeriksa data server, umur laporan, dan wilayah penerima.

## Batas fitur

- Simpan posko menyediakan metadata titik. Tile peta offline, navigasi jalan, dan penentuan jalur evakuasi aman belum tersedia.
- Inbox dibaca ketika aplikasi berjalan. FCM perlu uji notifikasi pada perangkat terkunci; tidak ada jaminan pengiriman darurat.
- Kerabat Siaga: kontak pribadi, check-in terkonfirmasi server, pratinjau, pilih penerima, lalu buka WhatsApp atau salin pesan. Pengguna mengirim sendiri; tidak ada klaim pesan sudah diterima atau notifikasi keluarga otomatis. GPS serta pembagian catatan/lokasi mati secara default. Data memakai RLS pemilik dari `20261213000100_family_privacy.sql`. Lihat [FAMILY_STATUS.md](docs/FAMILY_STATUS.md); demo `/demo?route=/family` memerlukan login.
- Gemini bersifat opsional, membutuhkan login, memiliki batas permintaan, dan tidak menjadi sumber status gunung atau keputusan evakuasi.

## Pemeriksaan

```powershell
cd web
npm test
npm run lint
npm run build
node scripts/check-public-artifacts.cjs
cd ..
flutter analyze
flutter test
```

Sinkronisasi terjadwal berada di `.github/workflows/magma_sync.yml`. Atur GitHub Actions secrets `WERO_BACKEND_URL` dan `WERO_CRON_SECRET` sesuai deployment. Uji timeout, retry, dan kuota dengan stub lokal; jangan membebani API panitia.

Komentar penjelas kode telah dibersihkan untuk handoff. Direktif compiler/tooling, notice lisensi, dan berkas pihak ketiga yang dihasilkan build tetap dipertahankan. Lisensi karya tim dan dokumen pengalihan hak ekonomi tetap perlu ditetapkan pemilik karya.

## Desain mobile dan video mitigasi

Beranda menampilkan Sorotan berupa slider manual: MAGMA pada kartu pertama, gempa BMKG pada kartu kedua, dan buletin geologi lain jika tersedia dari sumber resmi. Kartu merangkum nilai sumber tanpa membuat klasifikasi bahaya tambahan. Data BMKG baru dimuat saat slide dibuka. SVG Solar dipaketkan lokal; asal desain, temuan review, dan batas integrasi tercatat di [review PR ClaveAP #1](docs/PR_1_CLAVEAP_REVIEW.md).

Layar konten menggunakan latar Atlas abu muda, kartu putih dengan outline navy dan shadow tegas, serta aksen peach/oranye. Radius, input, dan tipografi mengikuti token bersama. Template splash/onboarding tetap menggunakan desain Atlas yang sudah ada. Komponen utama ada di `lib/widgets/atlas_scaffold.dart`, `atlas_section_hero.dart`, dan `cards/app_card.dart`.

Video tersedia di `/video-mitigasi` dari Beranda, Explore, dan Pantauan MAGMA, menggantikan renderer 3D. Isi `YT_MOBILE_URL=https://www.youtube.com/watch?v=VIDEO_ID` di environment backend Vercel lalu redeploy. Berbeda dari `YT_URL` untuk video landing, variabel ini dipakai khusus aplikasi mobile dan pratinjau Flutter. `GET /api/mobile/video` memvalidasi host dan ID YouTube, lalu mengembalikan metadata publik atau `video: null`. Respons memakai cache browser 60 detik dan CDN 5 menit. Mengganti video setelah deployment tidak memerlukan rebuild APK.

Player YouTube baru dibuat setelah pengguna menekan Muat video YouTube dan tidak autoplay. Video memerlukan internet; tersedia tombol Buka di YouTube jika pemutar gagal atau embedding dibatasi pemilik video. Env kosong/tidak valid menampilkan poster pixel dan pesan segera hadir. Koneksi ke backend gagal menampilkan Coba lagi. Panduan teks tetap tersedia offline sesuai cache aplikasi. Renderer, animasi, dan kontrol 3D sudah dihapus.

Popup SOS dan filter komunitas mengikuti kartu putih, outline navy, bayangan tegas, dan aksen peach. Batal/tutup filter membuang perubahan draf; Terapkan mengganti cakupan dan kategori sekaligus tanpa menghapus kategori yang tidak berubah.

Font aplikasi dibundel dalam `assets/fonts/` beserta lisensinya. Lihat [catatan desain mobile](docs/MOBILE_DESIGN.md) untuk komponen video, sumber edukasi, dan pemeriksaan layout.
