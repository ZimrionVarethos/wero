# Review PR #1 — ClaveAP

PR: https://github.com/ZimrionVarethos/wero/pull/1  
Head yang diperiksa: `58df798f21f213a815169c8836a2ea564d8b35d6b76c603c663b56a412fcb222`  
Cakupan PR: 136 berkas, terutama pemindahan ikon Material ke Solar. Review berfokus pada mapping, aset, dependency, serta jalur integrasi Sorotan. PR tidak di-merge, di-approve, atau dikomentari melalui GitHub.

## Temuan

1. **P2 — Dependency baru belum dicatat dalam lockfile.** PR menambahkan `flutter_svg: ^2.6.0` pada `pubspec.yaml`, tetapi `pubspec.lock` di head PR belum memuat `flutter_svg` dan tidak diubah oleh kedua commit PR. Resolver harus menentukan dependency lagi; build staging yang memakai cache/offline pada mesin bersih tidak memiliki hasil resolusi yang lengkap. Integrasi ini menjalankan resolusi dependency dan menyertakan lockfile yang diperbarui. [Manifest PR](https://github.com/ZimrionVarethos/wero/blob/58df798f21f213a815169c8836a2ea564d8b35d6b76c603c663b56a412fcb222/pubspec.yaml#L13).

2. **P3 — Ikon dengan makna berbeda memakai glyph yang sama.** `public_outlined` dan `public_rounded` pada baris 214–217 memakai `0xe177`, sama dengan `landscape_outlined` pada baris 128–129 dan `terrain_outlined` pada baris 248–249. Mapping ini menghilangkan pembeda visual antara ikon nasional/globe dan bentang gunung. Integrasi ini memakai SVG bertipe dengan simbol gunung dan seismogram yang jelas, tanpa mengambil mapping global tersebut. [Kode PR](https://github.com/ZimrionVarethos/wero/blob/58df798f21f213a815169c8836a2ea564d8b35d6b76c603c663b56a412fcb222/lib/theme/wero_icons.dart#L214).

Build demo Flutter web dan APK tidak diubah dalam PR. Mengambil kode sumber saja belum memperbarui demo yang ditayangkan dari `web/public/app` atau APK unduhan; keduanya harus dibuild ulang setelah integrasi.

## Bagian yang diadaptasi

Pola slider pada screenshot berada di prototipe `web/public/preview-mobile/atlas/ui.css` dan `resident-features.js` pada branch PR. Pola ini belum menjadi carousel di layar Flutter PR; PR terutama mengganti ikonnya. Integrasi menerapkan pola header berikon besar, kotak fakta, panel putih, dan peek slide berikutnya pada aplikasi Flutter saat ini.

- Tiga SVG dari PR: `mountain`, `arrow`, `chevron`, beserta atribusi Solar/480 Design CC BY 4.0. Simbol seismogram dan gelombang dibuat Wero dalam gaya stroke yang serupa. Tidak mengambil font, seluruh SVG, atau migrasi ikon di 136 berkas.
- MAGMA selalu slide pertama; pilihan gunung yang tersimpan diutamakan. Jika belum memilih, kartu menampilkan item katalog yang tersedia tanpa menyimpan pilihan atau membuat langganan otomatis.
- BMKG dimuat saat slide gempa pertama kali dibuka. Magnitudo, kedalaman, waktu kejadian, wilayah, dan keterangan potensi berasal dari data sumber. Getter severity hasil hitungan aplikasi tidak digunakan dalam Sorotan.
- Buletin lain muncul hanya ketika source MAGMA/PVMBG dan tautan HTTPS resmi tersedia. Source lain dan host yang menyerupai host resmi ditolak. Tidak membuat kejadian contoh atau memperkirakan bahaya dari data yang tidak tersedia.
- Tidak mengambil auto-slide tujuh detik maupun perubahan urutan dari prototipe. Navigasi manual, teks besar, reduce motion, keadaan kosong/error, dan salinan tersimpan diperiksa dalam tes integrasi.

Aturan guidebook yang dipakai adalah larangan menyajikan informasi kebencanaan secara menyesatkan atau mengubah data sehingga tidak sesuai sumber resmi. Format kartu dan penanggalan disesuaikan untuk keterbacaan; nilai dan makna informasi sumber dipertahankan.

Tes widget menggunakan fixture berlabel simulasi dan tidak memanggil MAGMA, mengirim SOS, atau mengakses kasus warga nyata. Review ini bukan audit keamanan penuh seluruh aplikasi atau hasil uji ulang keseluruhan branch PR.
