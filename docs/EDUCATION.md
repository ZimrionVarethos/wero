# Ruang belajar Wero

Web publik tersedia di `/belajar` dengan empat topik: gunung api, gempa bumi, tsunami, dan gerakan tanah. Materi tidak memerlukan login. Tur 3D dan pantauan MAGMA menautkan materi gunung api; tautan dari laporan membawa kode gunung kembali ke pemilih katalog tanpa mengubah rekomendasi sumber. Kode yang tidak ada dalam katalog tidak diganti dengan laporan gunung lain.

Materi umum, model rekaan, dan laporan resmi tetap terpisah. Tidak ada radius evakuasi, status gunung terkini, atau penilaian keamanan lokasi yang dihasilkan dari materi. Tanggal pemeriksaan editorial berbeda dari tanggal publikasi laporan MAGMA. Pemeriksaan editorial Wero bukan pengesahan oleh BNPB, BMKG, atau PVMBG.

## Sumber dan pembaruan

Sumber bersama: `web/src/content/learning.json`. Setiap topik memuat ringkasan, bagian bacaan, sumber HTTPS resmi, dan tiga pertanyaan dengan jawaban serta pembahasan. Rujukan awal adalah Buku Saku BNPB, Antisipasi Gempa Bumi BMKG, panduan tsunami BMKG, informasi Badan Geologi, dan glosarium USGS. URL rujukan lengkap disimpan pada setiap topik dan ditampilkan ke pembaca.

Saat mengubah materi:

1. Cocokkan ringkasan serta jawaban dengan sumber dan catat rujukannya. Materi tindakan darurat perlu ditinjau orang yang memahami kebencanaan sebelum dipakai dalam program lapangan.
2. Naikkan `version` dan ubah `reviewedAt` setelah pemeriksaan editorial. Jangan memperbarui tanggal hanya untuk membuat materi terlihat baru.
3. Jalankan `node web/scripts/sync-learning-content.cjs` untuk menghasilkan panduan Dart. Jangan mengedit `lib/data/geology_guides_data.dart` secara langsung.
4. Jalankan tes web dan Flutter. Tes memeriksa rujukan, penilaian kuis, versi progres, escaping paket offline, serta kesesuaian materi web/mobile.
5. Bangun ulang demo menggunakan `scripts/update-mobile-demo.ps1`, lalu sertakan hasil `web/public/app` dalam push. APK juga perlu dibangun ulang bila akan didistribusikan.

Panduan Flutter memakai teks geologi yang sama dan dapat dibuka melalui `/belajar/{slug}` atau daftar Panduan Siaga. Rujukan serta kuis web dibuka melalui tautan yang memerlukan internet. Materi tambahan warisan di luar empat topik diberi keterangan apabila belum memiliki rujukan dan pemeriksaan editorial.

## Kuis dan privasi

Jawaban diperiksa di browser. Hasil pertama, terakhir, terbaik, jumlah percobaan, dan waktu penyelesaian disimpan pada `wero_learning_progress_v1` di localStorage. Tidak ada nama, email, koordinat, atau permintaan penyimpanan hasil ke backend. Progres merupakan milik perangkat/browser, bukan akun; tersedia tombol menghapus progres. Browser yang menolak penyimpanan tetap menampilkan hasil pada halaman. Versi materi baru memulai progres baru agar nilai lama tidak dianggap berlaku untuk soal baru.

Nilai latihan menunjukkan jawaban pada soal tersebut, bukan bukti ketangguhan masyarakat, sertifikasi, atau kesiapan darurat. Penilaian browser dapat dimodifikasi pengguna; jangan menggunakannya sebagai bukti kelulusan resmi.

## Paket offline

`GET /belajar/offline` mengunduh satu HTML mandiri berisi keempat topik, versi, tanggal, sumber, soal, dan jawaban dalam elemen details. Bacaan dan pembahasan berfungsi tanpa JavaScript, font eksternal, gambar, atau API. Paket tidak menyimpan nilai dan tidak memuat data pemantauan. Pembaca perlu mengunduh ulang untuk memperbarui versi; tautan sumber resmi memerlukan koneksi.

## Uji pengguna untuk demo lomba

Gunakan beberapa peserta sukarela dan catat hasil aktual tanpa identitas pribadi:

| Tugas | Catatan yang dikumpulkan |
| --- | --- |
| Temukan tanggal dan rekomendasi pada satu laporan MAGMA | Berhasil/gagal, waktu, bagian yang membingungkan |
| Bedakan model rekaan dengan laporan gunung nyata | Penjelasan peserta menggunakan kata-katanya sendiri |
| Kerjakan kuis, baca materi, lalu ulangi | Nilai pertama/terakhir serta jumlah peserta; jangan mengklaim perubahan sebagai bukti dampak lapangan |
| Unduh HTML, putus jaringan, lalu buka bacaan dan pembahasan | Berhasil/gagal, perangkat/browser |
| Temukan rujukan dan kembali ke gunung yang dipilih | Berhasil/gagal dan hambatan navigasi |

Jangan mengisi hasil sebelum pengujian dilakukan. Untuk pengembangan berikutnya, tentukan penanggung jawab peninjauan materi, jadwal pembaruan, biaya hosting, mitra BPBD/komunitas, dan skema akses MAGMA setelah kompetisi. Halaman pengelolaan materi oleh admin belum ditambahkan; penyuntingan saat ini melalui repository agar setiap perubahan dapat ditinjau.
