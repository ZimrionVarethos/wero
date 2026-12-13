# Desain mobile Wero

Aplikasi Flutter memakai kartu putih, outline navy, shadow tegas, dan aksen peach. Warna status dan tindakan darurat tetap mengikuti maknanya. Logo menggunakan satu identitas dengan varian gelap pada latar terang dan putih pada latar gelap.

| Komponen | Tanggung jawab |
| --- | --- |
| `lib/widgets/atlas_scaffold.dart` | Latar bersama, token permukaan, dan ikon bulat |
| `lib/widgets/atlas_section_hero.dart` | Intro halaman dan ilustrasi |
| `lib/widgets/cards/app_card.dart` | Kartu bersama; gunakan `featured: true` untuk outline dan shadow tegas |
| `lib/widgets/wero_dialog.dart` | Dialog putih dengan ikon, konten bergulir, dan tombol yang dapat membungkus |
| `lib/screens/activity/widgets/greeting_banner.dart` | Sapaan dan pilihan wilayah di atas pemandangan pixel |
| `lib/widgets/mitigation_video_entry.dart` | Kartu pembuka video dari Beranda dan Explore |
| `lib/theme/` | Warna, radius, tipografi, input, dan tombol |

SOS tersedia sebagai segitiga merah pada header sebelum riwayat. Membuka ikon hanya membuka konfirmasi atau status kasus. Pengiriman tetap memerlukan tindakan eksplisit, lokasi, autentikasi, serta konfirmasi server. Dialog dan sheet pengelolaan memakai permukaan putih, outline navy, dan shadow yang sama. Label input terpisah dari kolom agar tidak terpotong pada HP kecil.

Filter komunitas menampung perubahan sebagai draf. Menutup sheet membatalkannya. Reset mengembalikan draf ke Lokal dan Semua Kategori; Terapkan memperbarui keduanya sekaligus. Menerapkan nilai yang sama tidak menghapus kategori atau memicu fetch baru.

## Sorotan bersumber

Sorotan pada Beranda memakai `DisasterHighlights` dan `ContentCarousel`, mengadaptasi pola slider prototipe ClaveAP PR #1. Kartu pertama selalu MAGMA: status resmi, tanggal berlaku, dan waktu sinkronisasi ditampilkan terpisah. Jika belum memilih gunung, item katalog yang tersedia ditampilkan tanpa mengubah langganan pengguna. Kartu kedua memakai data gempa BMKG dan baru dimuat saat slide dibuka; hasil tetap dipakai ketika bergeser kembali dalam sesi layar yang sama. Buletin lain hanya ditambahkan jika sumber MAGMA/PVMBG dan tautan HTTPS resmi tersedia, tanpa data contoh sebagai kejadian nyata.

Sorotan tidak menggunakan klasifikasi `severity` hasil hitungan aplikasi. Keterangan potensi BMKG ditampilkan sebagai teks sumber untuk kejadian tersebut. Tidak ada prediksi, zona aman, penggabungan level antarbahaya, atau auto-slide. Label salinan tersimpan/offline tetap dibedakan dari waktu kejadian dan tanggal status sumber. Teks besar mengubah susunan fakta menjadi vertikal; tinggi slider mengikuti isi dan menghormati reduce motion. Ikon Solar SVG dipaketkan lokal beserta atribusi; review dan batas integrasi ada di [review PR ClaveAP](PR_1_CLAVEAP_REVIEW.md).

## Video mitigasi

Video menggantikan renderer 3D. Rute `/video-mitigasi` tersedia dari Beranda, Explore, dan MAGMA; `/volcano-tour` dialihkan ke rute baru. Seluruh layar setelah pembuka memerlukan login. Materi belajar teks dan kuis tetap berada di aplikasi.

Isi `YT_MOBILE_URL` di Vercel backend lalu redeploy. Endpoint `GET /api/mobile/video` menerima konfigurasi server dan hanya mengembalikan ID serta URL YouTube yang sudah divalidasi, atau `video: null`. Host HTTPS dan format ID diperiksa. Backend tidak mengunduh video. Cache browser 60 detik dan CDN 5 menit; tidak ada polling. Mengubah link setelah deployment tidak membutuhkan rebuild APK. `YT_URL` tetap khusus video demo landing.

- Sebelum tap, aplikasi menampilkan poster pixel lokal; player belum dibuat.
- Sesudah Muat video YouTube, pemutar inline dibuat tanpa autoplay. Kontrol putar dan fullscreen memakai YouTube.
- Playback memerlukan internet. Aplikasi menjeda video saat tidak aktif dan melepas player saat layar ditutup.
- Link kosong/tidak valid menampilkan Video mitigasi segera hadir. Backend gagal menampilkan Coba lagi. Buka di YouTube tersedia jika embed dibatasi atau pemutar gagal.
- Kartu panduan dan MAGMA di bawah video memakai putih, outline navy, dan shadow tegas. Materi edukasi tidak menetapkan zona aman atau menggantikan arahan petugas.

Player memakai [YouTube IFrame Player API melalui Flutter](https://pub.dev/packages/youtube_player_iframe/versions/6.0.4), dengan origin backend, privacy enhanced mode, dan interval pembaruan status satu detik. Tidak ada mesh, partikel, atau render loop 3D tersisa di source mobile.

## Pemeriksaan dan preview

```powershell
flutter analyze
flutter test
$env:WERO_DESIGN_PREVIEWS='1'
flutter test test/mobile_design_test.dart test/mobile_modal_test.dart
Remove-Item Env:\WERO_DESIGN_PREVIEWS
```

Fixture lokal memakai akun, wilayah, dan gunung simulasi. Screenshot layar berada di `.temp/mobile-design/`, sedangkan popup berada di `.temp/mobile-modals/`. Tes mencakup lebar 320 dan 390 piksel, pembesaran teks, keyboard, pembatalan SOS tanpa pengiriman, filter atomik, lazy loading video, fallback/retry, serta login untuk tautan lama dan baru.

Demo aktual tersedia melalui `/demo` dan bagian Demo pada landing. Setelah mengubah Flutter, jalankan staging whitelist (`scripts/build-client-web.ps1`) lalu sync ke `web/public/app` dan rebuild APK. Jangan membangun Flutter web langsung dari root karena folder `web/` juga berisi backend. Vercel harus menerima hasil build melalui push/redeploy. Build dan pengujian widget belum membuktikan playback pada seluruh HP fisik atau video yang belum dipilih.
