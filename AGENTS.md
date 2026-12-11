# Panduan kerja di Wero

Panduan ini berlaku untuk seluruh repo. Tujuannya agar perubahan bisa dipahami, ditinjau, dan diteruskan oleh developer, desainer, serta tim produk. Baca [README](README.md) untuk menjalankan proyek dan [cakupan produk](PRODUCT.md) untuk perilaku serta kriteria selesai. Kontrak UI dan API ada di [handoff frontend](docs/FRONTEND_HANDOFF.md).

## Peta kode

| Bagian | Letak dan tanggung jawab |
| --- | --- |
| Aplikasi warga | `lib/screens/` menyusun layar, `lib/widgets/` menampung komponen lintas layar, dan `lib/routing/` mengatur navigasi. |
| Data dan integrasi mobile | `lib/services/` menangani komunikasi dengan sistem lain dan penyimpanan. `lib/models/` mendefinisikan bentuk data. Periksa `lib/data/` untuk data lokal dan contoh yang sudah ada. |
| Tampilan mobile | `lib/theme/` menyimpan warna, tipografi, dan jarak. Gunakan kembali token dan komponen sebelum menambah variasi. |
| Web dan backend | `web/src/app/` berisi halaman dan rute API, `web/src/components/` berisi komponen tampilan, dan `web/src/lib/` berisi logika bersama serta integrasi. |
| Database | `supabase/migrations/` mencatat perubahan skema, fungsi, dan kebijakan akses secara berurutan. |
| Prototipe desain | `web/public/preview-mobile/` berisi demo statis. Perubahan di sini baru masuk ke aplikasi Flutter setelah diimplementasikan di `lib/`. |

## Arsitektur dan keterbacaan

- Ikuti pola fitur terdekat. Tempatkan keputusan bisnis bersama di logika fitur yang bisa diuji, dan panggilan jaringan atau penyimpanan di lapisan integrasi. Layar menampilkan keadaan dan meneruskan aksi pengguna.
- Pisahkan bentuk data dari API dan bentuk data yang dipakai layar bila kebutuhannya berbeda. Validasi input di batas sistem. Gunakan tipe untuk membedakan keadaan penting, seperti menunggu konfirmasi dan berhasil.
- Gunakan nama yang menjelaskan tujuan. Pakai nama Inggris yang sudah konsisten di kode, istilah Indonesia untuk teks pengguna, dan istilah domain yang sama di PRD, UI, dan dokumentasi. Kalau harus memakai singkatan baru, jelaskan saat pertama dipakai.
- Buat fungsi dengan satu tujuan yang jelas. Pecah bagian panjang saat tanggung jawabnya bisa diberi nama. Ekstrak komponen atau helper saat ada perilaku yang benar-benar dipakai bersama atau pemisahannya membuat alur lebih mudah dibaca.
- Tulis komentar untuk menjelaskan alasan keputusan, aturan domain, atau kondisi yang sulit terlihat dari kode. Hapus komentar yang sekadar mengulang baris di bawahnya.
- Jaga perubahan tetap fokus. Pertimbangkan pengguna yang masih memakai versi lama, data yang sudah ada, dan jalur pemanggil yang lain sebelum mengganti API, skema, atau perilaku. Tambahkan migrasi baru untuk perubahan database yang sudah pernah diterapkan.

## Aturan khusus Wero

- Pisahkan data resmi, laporan warga, dan data simulasi. Tampilkan sumber dan waktu publikasi untuk informasi resmi. Tandai simulasi dan informasi tersimpan yang mungkin sudah kedaluwarsa. Ikuti PRD untuk label status gunung, alarm, dan arahan evakuasi.
- Untuk SOS, tampilkan status terkirim setelah server mengonfirmasi. Percobaan ulang harus merujuk ke permintaan yang sama. Penugasan yang dilakukan bersamaan harus menghasilkan keadaan yang konsisten. Simpan riwayat perubahan status yang dibutuhkan posko.
- Batasi akses atas lokasi dan detail SOS berdasarkan peran, cakupan wilayah, dan penugasan. Terapkan aturan di server dan database, termasuk kebijakan akses per baris (RLS) jika relevan. Gunakan data contoh untuk pengujian dan tangkapan layar.
- Simpan kredensial dan akses istimewa di server. Gunakan nama variabel dan nilai contoh di template konfigurasi. Jangan menaruh token, kredensial, koordinat warga, atau detail kasus privat di log, commit, dan dokumen.
- Tangani loading, data kosong, gagal, dan offline sesuai alur. Jelaskan tindakan yang bisa diambil dalam bahasa pengguna. Untuk status penting, gunakan teks atau ikon bersama warna dan beri label aksesibilitas pada kontrol.

## Cara bekerja dan memeriksa perubahan

1. Baca PRD dan kode yang sudah berjalan sebelum menambah fitur. Tulis hasil yang bisa dilihat pengguna dan pilih satu alur yang dapat diperiksa ujung ke ujung.
2. Ubah bagian dalam cakupan. Pertahankan perubahan lokal milik kontributor lain. Jelaskan di PR bila perubahan butuh konfigurasi, migrasi, atau langkah pemulihan.
3. Jalankan pemeriksaan sesuai bagian yang berubah. Untuk Flutter, gunakan `dart format` pada file Dart yang diedit, lalu `flutter analyze` dan `flutter test` bila ada tes relevan. Untuk web, jalankan `npm run lint` dari `web/`, dan `npm run build` bila perubahan memengaruhi hasil build. Untuk database, cek migrasi di lingkungan uji dan coba akses sebagai peran yang diizinkan dan yang harus ditolak.
4. Uji alur dari tempat pengguna benar-benar memulainya. Untuk alur kritis, cek juga jalur kegagalan yang terpengaruh, seperti percobaan ulang, data kedaluwarsa, koneksi putus, atau akses lintas peran. Tambahkan tes bila ada regresi penting yang belum tercakup.
5. Tulis ringkasan PR dalam bahasa yang bisa dipahami nondeveloper. Mulai dari apa yang berubah bagi warga, relawan, atau posko. Sertakan cara mencoba, hasil pemeriksaan, serta bagian yang masih simulasi atau belum terverifikasi.

Untuk pertanyaan tentang library, framework, SDK, API, CLI, atau layanan cloud, gunakan dokumentasi resmi sesuai versi repo. Jika Context7 tersedia, gunakan `resolve-library-id` lalu `query-docs` dengan pertanyaan yang spesifik. Gunakan kode dan tes repo untuk refactor, penelusuran logika bisnis, dan tinjauan kode.
