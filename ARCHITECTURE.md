# Arsitektur Wero — Peringatan Cepat dan Respons Darurat

Status implementasi dan batas fitur terbaru ada di [README](README.md) serta [handoff frontend](docs/FRONTEND_HANDOFF.md). Dokumen ini tetap memuat rancangan produk dan kebutuhan lanjutan yang belum seluruhnya diterapkan.

**Status · Draf diskusi tim.** Dokumen ini mengikuti `pengembangan-ide.md`. Usulan tim mencakup peringatan lintas bahaya, panduan evakuasi yang dapat dibuka saat offline, fitur **Saya Aman**, dan koordinasi bantuan. Contoh di bawah menelusuri satu kejadian agar tim bisa menguji desainnya. Jenis bahaya pertama dan wilayah uji masih perlu dipilih.

## Yang dialami warga dan posko

Warga menerima kabar tentang kejadian yang relevan dengan wilayahnya. Saat membuka notifikasi, ia melihat laporan yang memicunya, sumber, waktu, dan arahan yang tersedia. Ia bisa membuka panduan, memberi kabar **Saya Aman**, atau mengirim **SOS** ke posko. Posko melihat antrean, menawarkan tugas ke tim yang sesuai, dan memantau siapa yang masih menunggu. Warga mendapat pembaruan saat tim menerima tugas dan saat tim benar-benar berangkat.

```mermaid
flowchart LR
    M["MAGMA Indonesia · PVMBG"] --> B["Backend Wero membaca laporan"]
    B --> D["Database menyimpan laporan dan versi"]
    D --> N["Wero memilih penerima dan mengirim notifikasi"]
    N --> W["Warga membuka laporan dan panduan"]
    W --> A["Saya Aman · dibagikan ke kontak pilihan"]
    W --> S["SOS privat · tercatat di posko"]
    S --> P["Posko melihat antrean dan menawarkan tugas"]
    P --> R["Relawan menerima, berangkat, dan menyelesaikan"]
    R --> D
    D --> K["Warga melihat status permintaannya"]
```

## 1. Dari MAGMA ke notifikasi

1. **Backend Wero mengambil publikasi.** Satu proses terjadwal menghubungi MAGMA dari server, memakai ulang token sesuai masa berlaku dan menyimpan respons yang sudah divalidasi. Interval pengambilan mengikuti dokumentasi dan kuota yang dikonfirmasi saat briefing. Saat MAGMA lambat atau gagal, proses mencoba kembali dengan jeda. Tiga waktu dicatat terpisah: waktu publikasi, waktu diterima Wero, dan waktu permintaan kirim notifikasi.
2. **Wero menyimpan versi publikasi.** Simpan identitas resmi, jenis bahaya, waktu, sumber, wilayah atau geometri yang diberikan, tingkat aktivitas gunung bila relevan, dan rekomendasi yang tersedia. Gunakan identitas sumber dan versi untuk mengenali publikasi yang sudah diproses. Jika sumber belum memberi penanda revisi, tentukan cara mendeteksinya setelah melihat respons asli. Simpan pekerjaan pengiriman bersama pembaruan publikasi, lalu cegah percobaan ulang membuat notifikasi ganda untuk perangkat dan versi yang sama.
3. **Wero menentukan relevansi.** Gunakan cakupan resmi saat tersedia. Untuk gempa, radius dari episentrum dapat dipakai sebagai **filter penerima** jika cakupan resmi belum tersedia dan tim sudah menyetujui aturannya. Jarak hanyalah perkiraan kedekatan. Warga tanpa izin lokasi atau dengan lokasi lama bisa memilih wilayah pantauan. Simpan lokasi sesedikit mungkin dan tentukan masa berlaku apabila lokasi terakhir dipakai.
4. **Notifikasi membuka laporan yang sama.** Pesan membawa referensi publikasi dan versi. Layar menampilkan “Sumber Data: MAGMA Indonesia, PVMBG”, waktu informasi, dan keterangan bahwa Wero bukan kanal peringatan resmi PVMBG. Saat offline, aplikasi dapat membuka salinan tersimpan dan menampilkan usia datanya. Status pengiriman oleh server dan penerimaan di HP dicatat sebagai dua hal berbeda. Uji penerimaan pada Android terkunci dengan izin dan jaringan aktif sebelum mendemokan kemampuan itu.

### Konteks lintas bahaya

| Skenario dari ide tim | Cara Wero menampilkannya |
| --- | --- |
| Gempa dekat pesisir | Kaitkan peringatan tsunami dari sumber berwenang dengan wilayah yang disebut sumber. Jika cocok, tampilkan arahan resminya dan kapan diterbitkan. |
| Gempa di zona rentan gerakan tanah | Jika lapisan kerentanan dan konteks hujan tersedia, tampilkan sumber, cakupan, dan waktu masing-masing sebagai konteks. Status kejadian atau arahan darurat mengikuti publikasi berwenang. |
| Gempa dekat gunung aktif | Tampilkan level dan zona larangan dari laporan gunung yang relevan, beserta waktunya. Gempa dan status gunung tetap memiliki identitas publikasi sendiri. |

**Peta evakuasi.** Wero menampilkan posisi warga bila diizinkan, lokasi kejadian jika tersedia, dan titik kumpul yang divalidasi pengelola setempat. Jika tim menguji mesin rute, hasilnya ditampilkan sebagai usulan lintasan dengan batas data yang terlihat, termasuk pembaruan jalan terakhir bila tersedia. Label “jalur aman” dan instruksi evakuasi membutuhkan arahan atau validasi yang berwenang. Saat offline, yang tetap tersedia adalah lapisan dan panduan yang sudah diunduh. Versi paket, tanggal pembaruan, cakupan unduhan, serta lisensi data peta perlu ditetapkan sebelum memilih penyedia.

## 2. Dari SOS ke tim yang berangkat

1. **Warga mengirim SOS.** Pilih bantuan yang dibutuhkan, konfirmasi lokasi atau patokan, dan kaitkan dengan publikasi jika SOS dimulai dari laporan. Server memvalidasi identitas dan posko tujuan. Aplikasi membuat ID pengiriman sebelum mencoba mengirim. Percobaan ulang memakai ID yang sama dan mendapatkan kembali kasus yang sama.
2. **Posko menerima kasus.** Setelah server mengonfirmasi penyimpanan, warga melihat **Tercatat di posko**. Sebelum itu, tampilkan **Belum terkonfirmasi terkirim** dan kontak posko bila tersedia. Di dasbor, koordinator melihat kebutuhan, lama menunggu, serta ketersediaan tim. Prioritas ditentukan posko berdasarkan SOP dan kapasitas. Kasus yang belum mendapat tim tetap terlihat.
3. **Koordinator menawarkan tugas.** Server memeriksa wilayah koordinator dan kelayakan tim. Penawaran dan perubahan status tersimpan dalam satu transaksi. Database menjaga agar satu kasus hanya punya satu tim utama aktif, termasuk saat dua petugas menugaskan bersamaan. Tim dapat menerima atau menolak. Penolakan mengembalikan kasus ke antrean.
4. **Relawan memberi kabar.** Relawan yang ditugaskan membuka rincian yang diperlukan dan mengonfirmasi keberangkatan secara terpisah setelah menerima tugas. Server memeriksa hak akses dan urutan perpindahan status di setiap aksi. Simpan siapa melakukan perubahan, kapan, dan alasan jika tugas dialihkan.
5. **Status kembali ke warga.** Aplikasi membaca kasus dengan ID yang sama saat layar aktif, saat dibuka kembali, dan setelah koneksi pulih. Saat offline, pertahankan status terakhir beserta waktunya. Push pembaruan bisa membuka detail kasus, dengan isi pesan yang tidak memuat alamat atau rincian SOS.

| Yang dilihat warga | Kapan tampil |
| --- | --- |
| Belum terkonfirmasi terkirim | Aplikasi belum menerima konfirmasi server. |
| Tercatat di posko | Server menyimpan kasus. Warga masih menunggu penugasan. |
| Menunggu jawaban tim | Koordinator menawarkan tugas ke tim. |
| Tim menerima tugas | Tim mengonfirmasi penerimaan. |
| Tim sudah berangkat | Tim mengonfirmasi keberangkatan. |
| Bantuan selesai | Petugas yang berwenang menutup kasus dan server menyimpan waktunya. |

**Saya Aman** adalah aksi terpisah. Warga memilih kontak dan memutuskan apakah lokasi ikut dibagikan. Aplikasi menunjukkan kegagalan berbagi bila pengiriman belum terkonfirmasi. Aksi ini tidak mengubah status SOS yang sedang ditangani.

## 3. Cara membangun di repo sekarang

| Bagian | Fondasi di repo | Pekerjaan yang dirancang |
| --- | --- | --- |
| Pengambilan laporan | API dan proses terjadwal BMKG di [web/src/app/api/bmkg](web/src/app/api/bmkg), tabel `disaster_events` | Buat integrasi MAGMA dengan aturan sumber, versi, cakupan, dan pengiriman tersendiri. Tingkat aktivitas gunung disimpan terpisah dari klasifikasi gempa. |
| Notifikasi | Pengirim [web/src/lib/fcm.ts](web/src/lib/fcm.ts) dan penerima [lib/services/fcm_notification_service.dart](lib/services/fcm_notification_service.dart) | Hubungkan penerima dengan wilayah pantauan dan ketukan dengan ID laporan. FCM adalah jalur di repo saat ini. Keputusan penyedia untuk lomba bergantung pada aturan dan uji HP terkunci. Jika memilih alternatif, buktikan dukungan Android yang sama pada perangkat target. |
| Panduan dan peta | [Layar evakuasi Flutter](lib/screens/operations/evacuation_screen.dart) dan [layanan cache](lib/services/evacuation_cache_service.dart) | Tambah titik, panduan, dan lapisan bahaya secara bertahap sesuai data yang dapat diverifikasi. Uji apa yang benar-benar tersimpan saat offline. |
| SOS warga | [OperationsService](lib/services/operations_service.dart), tabel `sos_events`, dan kebijakan akses database | Buat jalur SOS ke posko yang privat, tahan kirim ulang, dan bisa memuat kasus berdasarkan ID sampai selesai. Pastikan kasus privat tidak muncul di jalur SOS publik lama. |
| Posko dan relawan | [Dasbor SOS](web/src/app/admin/%28panel%29/sos/page.tsx), [API SOS](web/src/app/api/sos/route.ts), [VolunteerService](lib/services/volunteer_service.dart), tabel `responder_claims` dan `audit_logs` | Tambahkan penawaran tugas, konfirmasi penerimaan, keberangkatan, dan penyelesaian. Migrasi harus membedakan status ini dari perilaku klaim yang ada. |

**Usulan stack awal.** Pakai Flutter untuk warga, Next.js untuk backend dan dasbor, serta PostgreSQL/PostGIS yang sudah dipakai repo. Database menjadi sumber status bersama untuk warga, posko, dan relawan. FastAPI, Redis GEO, mesin rute, dan audit berantai adalah opsi di usulan tim. Tambahkan setelah ada kebutuhan dan hasil uji yang mendukung. Audit awal dapat memakai tabel riwayat yang sudah ada. Redis atau proses terpisah bisa dinilai kalau penjadwalan dan beban kirim tidak tertangani dengan jalur repo saat ini.

**Batas akses.** Pemilik membaca SOS miliknya. Koordinator membaca kasus dalam cakupan wilayah yang disetujui. Relawan membaca detail kasus yang ditugaskan kepadanya selama akses diperlukan. Tetapkan ini di server dan kebijakan database, lalu uji juga API publik dan pembacaan langsung. Kredensial MAGMA ada di server. Hindari alamat, lokasi presisi, dan token perangkat pada log umum atau isi push. Tetapkan masa simpan dan akses lokasi sebelum memakai data warga sungguhan.

## Yang perlu diputuskan saat diskusi

1. **Skenario pertama.** Pilih satu kejadian, satu wilayah uji, dan satu jenis arahan yang datanya tersedia. Gunakan rangkaian itu untuk membuktikan alur utuh sebelum menguji korelasi beberapa bahaya.
2. **Data dan aturan.** Konfirmasi endpoint, bentuk respons, data revisi, cakupan resmi, batas pengambilan, dan syarat lisensi layanan dari panitia dan dokumentasi resmi. Tetapkan data minimum untuk menampilkan setiap jenis pesan.
3. **Notifikasi serta relevansi lokasi.** Pilih penyedia yang memenuhi ketentuan lomba dan lolos uji HP terkunci. Sepakati rentang lokasi yang diperlukan, pilihan wilayah bagi warga tanpa GPS, serta seberapa lama data lokasi disimpan.
4. **Peta dan penanganan kasus.** Sepakati siapa yang memvalidasi titik kumpul dan batas rute, siapa yang dapat menutup kasus, dan bagaimana posko memilih tim saat antrean penuh. Tentukan apakah **Saya Aman** masuk demo pertama.

### Bukti untuk demo

Putar ulang satu publikasi berlabel **Simulasi**. Tunjukkan notifikasi yang membuka laporan itu, SOS yang membuat tepat satu kasus walau dikirim ulang, penugasan di dasbor, dan dua pembaruan terpisah di HP warga saat tim menerima dan berangkat. Ulangi dengan jaringan putus dan periksa bahwa keluarga masih bisa melihat status tersimpan. Pakai kasus lebih banyak dari jumlah tim untuk menunjukkan antrean, lalu coba membuka rincian dari akun di luar wilayah atau penugasan.
