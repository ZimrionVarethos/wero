# Desain mobile Wero

Perubahan diterapkan pada aplikasi Flutter, bukan hanya prototipe statis. Desain splash/onboarding yang sudah ada dipertahankan; halaman konten memakai warna krem, navy, oranye, kontur tipis, serta permukaan kartu yang sama.

| Komponen | Tanggung jawab |
| --- | --- |
| `lib/widgets/atlas_scaffold.dart` | Latar bersama dan dekorasi permukaan; tidak menangkap gesture konten |
| `lib/widgets/atlas_section_hero.dart` | Intro halaman, ilustrasi, dan aksi utama |
| `lib/widgets/cards/app_card.dart` | Panel bersama dengan radius dan border yang konsisten |
| `lib/widgets/magma_status.dart` | Label level resmi dan waktu sinkronisasi; bukan level simulasi |
| `lib/theme/` | Token warna, radius, tipografi, input, kartu, dan dialog |
| `lib/widgets/volcano_tour_entry.dart` | Kartu pembuka fitur edukasi |

Pantauan MAGMA kini memisahkan katalog dan detail laporan. Pemilihan tetap disimpan melalui provider lama; sumber, waktu, level resmi, rekomendasi, serta label cache tidak dihilangkan. Inbox dan tugas relawan menggunakan panel keadaan kosong/error yang sama. Tahap SOS dan otorisasi backend tetap mengikuti kontrak sebelumnya.

Navigasi mempertahankan lima tujuan dan tampilan kapsul Atlas. Layout kini membatasi label panjang serta menghindari AnimatedSize berdurasi nol ketika gerak minimal aktif. Warna merah tombol SOS harus tetap terbaca; jangan memberikan tileColor putih secara global karena dapat menutupi latar merah tombol tersebut.

## Tur gunung 3D

Rute `/volcano-tour` dapat dibuka tanpa login dan tersedia dari Beranda, Explore, serta Pantauan MAGMA.

Demo aktual tersedia melalui `/demo` dan bagian Demo landing page. Tombol tur 3D membukanya langsung tanpa login. Indikator loading baru hilang setelah Flutter merender frame pertama. Iframe menggunakan viewport logis 390 × 844, lalu diskalakan agar proporsi aplikasi tetap sesuai HP. Gunakan Tab penuh untuk memeriksa ukuran layar lain.

Jalankan `powershell -File scripts/update-mobile-demo.ps1` dari root setelah mengubah Flutter. Script menyiapkan konfigurasi publik, membangun staging terisolasi, menyalin ke `web/public/app`, mencatat ID/waktu build, dan memeriksa aset dari kebocoran secret yang terkonfigurasi. Vercel perlu menerima hasil build ini melalui push. Aset demo direvalidasi dan worker Flutter lama pada scope `/app/` dinonaktifkan; cache/session aplikasi lain tidak dihapus.

- Model lokal memiliki vertex 3D, permukaan segitiga, proyeksi perspektif, pengurutan kedalaman, dan peneduhan.
- Geser untuk berputar/mengubah sudut; cubit atau gunakan tombol untuk zoom. Zoom dibatasi dan dapat di-reset.
- Enam pilihan: bentang gunung, kawah, kolom abu, awan panas, lahar, dan permukiman.
- Animasi partikel terpisah dari terrain statis dan mengikuti pengaturan gerak minimal/TickerMode. Tombol jeda tersedia.
- Konten dan geometri tersedia offline tanpa request MAGMA. Font lokal mencegah perubahan tipografi saat jaringan putus.

Bentuk gunung, tata permukiman, arah angin, dan jalur material merupakan rekaan. Model bukan prakiraan, peta KRB, atau rekomendasi jalur aman. Penjelasan istilah merujuk [glosarium Volcano Hazards Program USGS](https://www.usgs.gov/glossary/volcano-hazards-program-glossary); laporan kondisi gunung nyata dibuka melalui Pantauan MAGMA.

## Pemeriksaan dan preview

```powershell
flutter analyze
flutter test
$env:WERO_DESIGN_PREVIEWS='1'
flutter test test/mobile_design_test.dart
Remove-Item Env:\WERO_DESIGN_PREVIEWS
```

Tes UI memakai akun/wilayah/gunung simulasi lokal, tanpa koneksi ke MAGMA. Screenshot delapan layar dan empat mode model disimpan di `.temp/mobile-design/` ketika flag preview aktif. Pengujian mencakup 320 piksel dengan pembesaran teks 1,35 dan 390 piksel dengan ukuran teks normal, pemilihan bagian tur, serta kontras tombol SOS. Tes renderer mencakup jumlah/validitas vertex, putar, batas zoom, reset, dan gerak minimal.

APK/Flutter web perlu dibuild ulang agar pengujian di HP memakai tampilan terbaru. Gunakan staging whitelist pada README; jangan menjalankan build Flutter web langsung dari root. Pengujian widget dan build belum membuktikan performa pada seluruh HP fisik.
