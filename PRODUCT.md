# Wero — Peringatan Cepat dan Respons Darurat

Status implementasi dan batas fitur terbaru ada di [README](README.md) serta [handoff frontend](docs/FRONTEND_HANDOFF.md). Dokumen ini tetap memuat rancangan produk dan kebutuhan lanjutan yang belum seluruhnya diterapkan.

**Draf diskusi tim.** Usulan versi pertama ini diambil dari `pengembangan-ide.md`. Pilihan yang perlu disepakati ditandai **Untuk diskusi**. Rancangan teknis ada di [ARCHITECTURE.md](ARCHITECTURE.md).

## Masalah dan pengguna

Setelah kejadian geologi, warga perlu tahu apakah kabar itu relevan untuk wilayahnya, apa arahan yang tersedia, dan apakah bantuan sudah bergerak. Di saat yang sama, posko perlu melihat permintaan yang belum ditangani dan mengarahkan tim sesuai kapasitas.

- **Warga dan keluarga** perlu kabar yang relevan, panduan yang jelas, dan status bantuan yang bisa dicek kembali.
- **Koordinator posko** perlu satu antrean yang menunjukkan kebutuhan warga, kasus yang masih menunggu, dan tim yang bisa ditugaskan.
- **Relawan** perlu tahu tugas yang ditawarkan, rincian yang diperlukan, dan cara memberi kabar bahwa mereka sudah berangkat.

## Skenario demo

Gunakan satu publikasi MAGMA yang diputar ulang dengan label **Simulasi**. **Untuk diskusi:** pilih jenis bahaya, wilayah uji, dan mitra posko setelah melihat data yang tersedia. Gempa di satu wilayah adalah contoh awal dari ide tim.

1. Warga menerima notifikasi yang relevan, lalu membuka laporan yang sama. Ia bisa melihat sumber, waktu, dan panduan yang tersedia.
2. Warga mengirim SOS privat berisi kebutuhan dan lokasi atau patokan. Setelah permintaan dikonfirmasi, HP menampilkan **Tercatat di posko**.
3. Koordinator melihat permintaan dalam antrean dan menawarkan tugas. Permintaan lain tetap terlihat menunggu saat tim terbatas.
4. Relawan menerima tugas, kemudian mengonfirmasi keberangkatan lewat aksi terpisah. Warga melihat **Tim menerima tugas** lalu **Tim sudah berangkat** pada permintaan yang sama.

## Fitur versi pertama

| Prioritas | Cakupan |
| --- | --- |
| **Wajib · usulan** | Notifikasi dari publikasi MAGMA untuk wilayah yang relevan, detail laporan dengan sumber dan waktu, panduan dasar, SOS privat, antrean posko, penugasan relawan, dan pembaruan status di HP warga. Informasi yang sudah tersimpan tetap bisa dibaca saat offline dengan waktu pembaruan terakhir. |
| **Untuk diskusi** | Apakah **Saya Aman** dan unduhan peta titik kumpul masuk demo pertama. Tentukan cara memilih penerima saat lokasi tidak tersedia, serta siapa yang memvalidasi titik kumpul dan panduan. **Saya Aman** memberi kabar ke kontak pilihan dan tidak menutup SOS. |
| **Menyusul · usulan** | Peringatan lintas bahaya, rute evakuasi otomatis, paket peta offline lengkap, dan chatbot mitigasi. Untuk korelasi lintas bahaya, buktikan sumber dan cakupan tiap informasi terlebih dahulu. Arahan darurat mengikuti sumber berwenang. |

## Kriteria berhasil

- [ ] Notifikasi muncul di HP uji dengan izin dan koneksi aktif, lalu membuka publikasi yang benar. Warga bisa melihat sumber, waktu, dan label simulasi.
- [ ] SOS yang dikirim ulang hanya membuat satu kasus. Jika terkirimnya belum terkonfirmasi, HP menampilkan keadaan itu dengan jelas.
- [ ] Saat jumlah permintaan melebihi jumlah tim, posko bisa menunjukkan siapa yang sudah mendapat penugasan dan siapa yang masih menunggu.
- [ ] Warga melihat **Tim menerima tugas** dan **Tim sudah berangkat** sebagai dua pembaruan terpisah. Setelah jaringan putus dan tersambung kembali, HP menampilkan status terbaru untuk kasus yang sama.
- [ ] Akun warga lain dan relawan yang tidak ditugaskan tidak bisa membuka rincian SOS privat.
