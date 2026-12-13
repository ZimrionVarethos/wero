# Komponen dan lisensi

Sorotan mobile memakai tiga aset SVG Solar Linear (`mountain`, `arrow`, `chevron`) oleh 480 Design, diadaptasi dari PR ClaveAP #1 pada commit `58df798f21f213a815169c8836a2ea564d8b35d6b76c603c663b56a412fcb222`. Lisensi CC BY 4.0 dan asal aset dicatat di `assets/icons/solar/ATTRIBUTION.txt` serta Flutter LicenseRegistry. Sumber: https://github.com/480-Design/Solar-Icon-Set dan https://solar-icons.dev/docs/v1/community/license. Simbol `pulse` dan `waves` dibuat Wero dengan gaya stroke yang serupa. Renderer lokal memakai `flutter_svg` 2.6.0; versi transitif terkunci pada `pubspec.lock`.
Inventaris versi tepat dependency npm di docs/components-web.csv; dependency Dart di docs/components-flutter.csv. Sumber dan lisensi disalin dari metadata paket terpasang. Nilai UNKNOWN/REVIEW perlu diverifikasi, bukan dianggap berlisensi bebas.

Komponen utama: Flutter/Dart, Next.js/React, PostgreSQL/PostGIS, Supabase Auth/Realtime/Storage, OpenStreetMap, MAGMA/PVMBG, dan BMKG. Runtime layanan/versi database di deployment perlu dicatat berdasarkan lingkungan nyata.

Transisi notifikasi mobile memakai paket resmi Flutter `animations` 2.2.0 (BSD-3-Clause), termasuk OpenContainer dan shared axis. Versi terkunci tercatat pada `pubspec.lock` dan inventaris Flutter.

Data MAGMA/BMKG tidak menjadi milik tim. Cantumkan atribusi dan ikuti ketentuan sumber. OpenStreetMap memerlukan atribusi dan mengikuti ODbL; layanan tile publik memiliki kebijakan pemakaian tersendiri, bukan layanan tile tanpa batas.
Referensi: https://www.openstreetmap.org/copyright dan https://operations.osmfoundation.org/policies/tiles/

FCM, Mapbox, dan Gemini adalah runtime opsional; default proyek menggunakan inbox PostgreSQL, peta OSM, dan panduan lokal. Untuk layanan proprietary, pastikan alternatif memenuhi kebutuhan demo atau minta persetujuan tertulis panitia sesuai ketentuan.

Aset gambar/ilustrasi lama, font, dan konten edukasi memerlukan catatan pencipta/sumber dan lisensi. Font di prototipe menyertakan OFL.txt. Jangan menganggap ilustrasi lama otomatis MIT karena README lama pernah menampilkan badge MIT.

CA Supabase di web/certs adalah trust anchor publik, diperoleh dari https://supabase-downloads.s3-ap-southeast-1.amazonaws.com/prod/ssl/prod-ca-2021.crt; bukan kredensial.

Plus Jakarta Sans pada aplikasi Flutter dibundel di `assets/fonts/` (14 varian normal/italic). Sumber file mengikuti manifest hash `google_fonts` 6.3.3; seluruh SHA-256 diverifikasi pada unduhan. Lisensi SIL Open Font License 1.1 ada pada `assets/fonts/OFL.txt` dan didaftarkan ke Flutter LicenseRegistry. Sumber keluarga font dan lisensi: https://github.com/google/fonts/tree/main/ofl/plusjakartasans. Laporan integritas ada pada `docs/security/bundled-fonts.json`.

Geometri gunung rekaan pada tur 3D dibentuk oleh kode lokal proyek. Ringkasan istilah edukasi merujuk pada glosarium Volcano Hazards Program USGS: https://www.usgs.gov/glossary/volcano-hazards-program-glossary. Model tidak menggunakan elevasi atau zona bahaya gunung nyata.
