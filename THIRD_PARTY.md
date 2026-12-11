# Komponen dan lisensi
Inventaris versi tepat dependency npm di docs/components-web.csv; dependency Dart di docs/components-flutter.csv. Sumber dan lisensi disalin dari metadata paket terpasang. Nilai UNKNOWN/REVIEW perlu diverifikasi, bukan dianggap berlisensi bebas.

Komponen utama: Flutter/Dart, Next.js/React, PostgreSQL/PostGIS, Supabase Auth/Realtime/Storage, OpenStreetMap, MAGMA/PVMBG, dan BMKG. Runtime layanan/versi database di deployment perlu dicatat berdasarkan lingkungan nyata.

Data MAGMA/BMKG tidak menjadi milik tim. Cantumkan atribusi dan ikuti ketentuan sumber. OpenStreetMap memerlukan atribusi dan mengikuti ODbL; layanan tile publik memiliki kebijakan pemakaian tersendiri, bukan layanan tile tanpa batas.
Referensi: https://www.openstreetmap.org/copyright dan https://operations.osmfoundation.org/policies/tiles/

FCM, Mapbox, dan Gemini adalah runtime opsional; default proyek menggunakan inbox PostgreSQL, peta OSM, dan panduan lokal. Untuk layanan proprietary, pastikan alternatif memenuhi kebutuhan demo atau minta persetujuan tertulis panitia sesuai ketentuan.

Aset gambar/ilustrasi lama, font, dan konten edukasi memerlukan catatan pencipta/sumber dan lisensi. Font di prototipe menyertakan OFL.txt. Jangan menganggap ilustrasi lama otomatis MIT karena README lama pernah menampilkan badge MIT.

CA Supabase di web/certs adalah trust anchor publik, diperoleh dari https://supabase-downloads.s3-ap-southeast-1.amazonaws.com/prod/ssl/prod-ca-2021.crt; bukan kredensial.
