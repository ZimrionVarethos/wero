# Demo dan uji penerimaan Wero

Gunakan database uji dan akun warga, koordinator wilayah, serta relawan. Setiap replay/skenario buatan harus berlabel Simulasi. Koneksi MAGMA nyata hanya melalui backend dan dengan cache.

## Urutan video aktual
1. Buka /pantauan dan aplikasi Flutter. Pilih satu gunung yang sama.
2. Cocokkan level, tanggal laporan, rekomendasi, dan tautan sumber MAGMA. Tunjukkan disclaimer.
3. Buka laporan di HP saat online, putuskan internet, lalu buka salinan yang sama. Tunjukkan tanggal sumber dan label offline.
4. Kirim SOS privat memakai lokasi contoh di database uji. Tampilkan Tercatat di posko setelah konfirmasi server.
5. Posko membuka kasus dan menawarkan tugas kepada relawan.
6. Relawan menerima, lalu mengonfirmasi berangkat melalui aksi terpisah. Tunjukkan perubahan status di HP warga.
7. Relawan tiba dan petugas menyelesaikan kasus. Bedakan Saya Aman dari penutupan kasus.
8. Tunjukkan kasus menunggu ketika jumlah permintaan lebih banyak dari tim.

## Pemeriksaan sebelum merekam

Ruang belajar: buka `/belajar`, pilih topik gunung api dari tautan laporan MAGMA, lalu tunjukkan sumber serta tanggal pemeriksaan editorial. Kerjakan kuis dan tampilkan pembahasan/nilai aktual. Unduh paket HTML, putus jaringan, dan buka bacaan serta pembahasannya. Tunjukkan bahwa tur 3D adalah rekaan dan rekomendasi tetap berasal dari laporan MAGMA. Rencana uji pengguna ada di `docs/EDUCATION.md`; hasil harus dicatat setelah uji dilakukan.
- [ ] Dua pengiriman ulang dengan request ID sama menghasilkan satu kasus.
- [ ] Putus jaringan setelah server menyimpan SOS tetapi sebelum respons sampai; percobaan ulang membuka kasus yang sama.
- [ ] Dua koordinator menawarkan kasus yang sama bersamaan; satu berhasil dan lainnya mendapat konflik.
- [ ] Relawan tidak bisa melompati OFFERED langsung ke EN_ROUTE.
- [ ] Warga lain, relawan tanpa tugas, dan koordinator luar wilayah ditolak membuka SOS privat.
- [ ] Permintaan tanpa sesi ditolak mengubah penugasan publik.
- [ ] Cache kedaluwarsa tidak berlabel terkini; 429 menghormati Retry-After dengan stub lokal.
- [ ] Notifikasi membuka publikasi yang sama dan tidak menyalakan sirine hanya karena status gunung tetap.
- [ ] Unggahan jenis/ukuran tidak valid ditolak bucket; admin memerlukan login.
- [ ] Build dan audit dependensi sesuai commit yang dikumpulkan.
- [ ] Jika memakai FCM, uji HP terkunci dan catat hasil; inbox standar tidak menjamin notifikasi saat aplikasi ditutup.
