# Handoff frontend Wero

Frontend final menggunakan Flutter Atlas di `lib/`. Perubahan pada prototipe `web/public/preview-mobile` tidak otomatis masuk aplikasi. Backend berada di `web/`; gunakan kontrak yang sudah tersedia dan pertahankan batas akses server.

## Area pekerjaan

| Area | Titik masuk |
| --- | --- |
| Tema, warna, jarak, tipografi | `lib/theme/`, `lib/widgets/atlas_primary_button.dart` |
| Navigasi | `lib/routing/app_router.dart` |
| Pantauan dan inbox MAGMA | `lib/screens/magma/`, `lib/core/providers/magma_providers.dart`, `lib/services/magma_service.dart` |
| SOS, peta posko, tugas relawan | `lib/screens/operations/`, `lib/core/providers/operations_providers.dart` |
| Website publik | `web/src/app/page.tsx`, `web/src/app/about/`, `web/src/app/cek-update/`, `web/src/components/landing/` |
| Pemeriksaan informasi publik | `web/src/components/updates/`, `web/src/components/MagmaMonitor.tsx`, `web/src/lib/public-quake.ts` |
| Materi belajar mobile | `lib/screens/guides/`, `lib/data/geology_guides_data.dart`, katalog bersama `web/src/content/learning.json` |
| Materi geologi bersama | `web/src/content/learning.json`, `web/scripts/sync-learning-content.cjs`, `lib/data/geology_guides_data.dart` |
| Dashboard petugas | `web/src/app/admin/(panel)/`, `web/src/components/admin/` |
| Fetch dashboard | `web/src/lib/admin/client.ts`, `web/src/lib/admin/use-admin-data.ts` |

Pertahankan loading, kosong, gagal, salinan tersimpan, dan aksi mencoba kembali. Status penting perlu teks/ikon selain warna. Jangan menambahkan data contoh sebagai pengganti laporan resmi yang gagal dimuat.

Tema web diatur melalui `data-theme` pada elemen html, script tetap sebelum render di layout, dan `ThemeToggle`. Gunakan token `--ink`, `--surface`, `--canvas`, `--outline`, `--primary`, serta `--on-primary` untuk UI baru. Warna brand `--navy` tetap gelap; kelas lama `text-navy` memakai token tinta agar teks tetap terbaca pada kedua tema. `ScenicBackground` memakai `merapi-foothills-dense-v1.webp`, ilustrasi rapat yang dibuat berdasarkan gambar hero. `--scenic-seam` dan tinggi bidang gambar yang sama menyelaraskan potongan hero/bagian bawah; jangan mengubah offset salah satunya secara terpisah. Mode tema mengatur filter dan lapisan penyeimbang, sedangkan `scenic-copy-surface` melindungi teks di atas gambar. Tidak ada data pemantauan atau permintaan API pada ornamen. Label level/status resmi tidak diubah oleh tema.

Bagian pratinjau pada landing menempatkan HP di tengah tanpa panel latar. Panduan “Siapkan Wero sebelum dibutuhkan” berada di bawahnya, dengan tiga kartu berikon berjajar dari kiri ke kanan. Pada layar sempit, daftar langkah digulir horizontal dengan scrollbar tema dan dapat difokuskan memakai keyboard. Bingkai HP, kontrol demo, informasi login, dan label build tetap tersedia.

Landing memakai video demo selebar halaman pada `#video-demo`, menggantikan tur 3D web sebelumnya. `YT_URL` dibaca di server saat build; gunakan URL YouTube watch, youtu.be, Shorts, live, atau embed, lalu redeploy setelah mengubah env Vercel. Host dan ID divalidasi sebelum URL player dibentuk. Jika env kosong/tidak valid, tampil poster Merapi dengan pesan video segera hadir. Caption di bawah video memuat penjelasan singkat tanpa deretan tombol. Aplikasi dan pratinjau HP menggunakan video mitigasi terpisah dari `YT_MOBILE_URL`.

Menu publik memakai Beranda, Cek Update, Peta Bantuan, dan About. Tagline beranda adalah “we are hero” dengan deskripsi platform spasial dan komunitas untuk Indonesia. About memakai hero pemandangan pixel dan menjelaskan peran serta mekanisme Wero. `/belajar` dan subrute lamanya mengarah ke About; `/pantauan` mengarah ke `/cek-update` dengan kode gunung valid dipertahankan. Belajar tetap merupakan fitur aplikasi mobile.

Cek Update menunggu pilihan pengunjung sebelum memuat data. Gunung api memakai `MagmaMonitor`, gempa memakai proxy `/api/bmkg?type=latest`, dan peta bantuan mengarahkan ke aplikasi. Hasil tetap terpasang saat pindah pilihan sehingga tidak memicu fetch baru. Tidak ada polling; muat ulang gempa bersifat manual, dibatasi saat loading dan minimum tiga detik. Keterangan potensi tsunami ditampilkan sebagai teks sumber untuk kejadian gempa tersebut, tanpa mengubahnya menjadi penilaian keamanan wilayah. Label waktu kejadian, waktu pemeriksaan, error, dan salinan tersimpan tetap terpisah.

Hero About, Cek Update, dan pengantar demo memakai `PublicPageHero` yang sama: ilustrasi pixel, lapisan navy, tipografi terang, outline, dan shadow tegas. Kartu `.info-card`, `.info-panel`, serta judul bagian memakai outline dan shadow yang selaras dengan hero.

Pratinjau HP menambahkan `demo=1` pada URL iframe. Setelah Mulai menuju login, form boleh mengisi akun uji dari `/api/demo/credentials` tanpa submit otomatis. Backend hanya mempublikasikan akun warga terverifikasi yang diset lewat env khusus; kredensial sengaja tersedia untuk pengunjung, bukan secret yang boleh ditanam dalam build. Gunakan data simulasi dan pertahankan pilihan Gunakan akun sendiri. Jangan menyalakan autofill ini pada APK/native atau mengubahnya menjadi login tanpa sesi Supabase.

## Kontrak MAGMA

| Endpoint | Akses | Hasil |
| --- | --- | --- |
| `GET /api/magma/volcanoes` | Publik | `MagmaEnvelope<Volcano[]>` |
| `GET /api/magma/reports/{code}` | Publik | `MagmaEnvelope<VolcanoReport[]>` |
| `GET /api/magma/publications?id={publicationId}` | Publik | Arsip versi laporan, selalu ditandai stale |
| `GET /api/magma/cron` | Bearer `CRON_SECRET`, server saja | Sinkronisasi inbox, bukan endpoint refresh UI |

Tipe lengkap ada di `web/src/lib/magma/types.ts`. Gunakan `code` dari katalog untuk meminta laporan. Contoh kode Merapi adalah `MER`. Biarkan urutan laporan dari backend menentukan laporan terbaru.

```ts
{
  success: true,
  data: [],
  source: "MAGMA Indonesia, PVMBG",
  disclaimer: "Wero bukan kanal peringatan resmi PVMBG.",
  fetchedAt: "2026-12-11T00:00:00.000Z",
  expiresAt: "2026-12-11T00:05:00.000Z",
  stale: false,
  cached: true
}
```

Contoh waktu di atas merupakan ilustrasi kontrak, bukan data pemantauan. Tanggal laporan berada di `publishedAt`; `fetchedAt` hanya waktu sinkronisasi. `cached: true` berarti data berasal dari cache dan masih bisa segar; tampilkan kedaluwarsa berdasarkan `stale`/`expiresAt`. Mobile menambah label `offline` untuk salinan lokal.

Gunakan `activityLevel` 1–4 dan `activityLabel` dari MAGMA. Jangan menyamakan indikator gempa Wero dengan level gunung. Rekomendasi ditampilkan sebagai teks biasa; jangan memasukkan HTML sumber ke DOM. `sourceUrl` hanya boleh dibuka jika tersedia. Tidak boleh ada Secret Key atau login MAGMA di browser/Flutter.

Ketika backend mengembalikan 503, data pertama mungkin sedang disinkronkan. Hormati `Retry-After` dan tampilkan tombol coba lagi. Hindari loop fetch otomatis pada error. Mobile membatasi fetch berulang; backend menyatukan refresh lintas klien.

## Inbox

Baca `public.magma_notifications` melalui Supabase dalam sesi pemilik; RLS membatasi baris. Pemantauan memakai `public.volcano_subscriptions` milik pengguna. Buka `publication_id` yang disimpan pada notifikasi agar pembaca melihat versi laporan yang sama, bukan laporan terbaru yang sudah berbeda.

Push MAGMA adalah pemberitahuan publikasi dan tidak memicu sirene. Inbox tidak menjamin notifikasi ketika aplikasi ditutup.

## SOS dan relawan

| Aksi | Kontrak |
| --- | --- |
| Kirim SOS | RPC `submit_sos(p_request_id,p_mode,p_latitude,p_longitude,p_accuracy_m,p_note)` melalui Supabase Auth |
| Status milik warga | `OperationsService.fetchResidentSos()` dan provider yang sudah tersedia |
| SOS publik sekitar | `GET /api/sos/public?lat=…&lng=…&radius=…`, Bearer Supabase; radius maksimum 20.000 meter, lokasi perkiraan |
| Ambil/ubah tugas publik | `POST /api/sos/public`, body `{sos_id,status}`; identitas dari sesi |
| Tugas yang ditawarkan | `GET /api/volunteer`, Bearer Supabase |
| Tanggapi tugas | `POST /api/volunteer`, body `{sos_id,status}` |
| Penawaran petugas | `/api/sos/{id}/assignment`, sesi cookie dashboard |

Alur tawaran: `OFFERED → ACCEPTED → EN_ROUTE → ARRIVED`. `DECLINED` menolak tawaran; `RELEASED` melepas penanganan sesuai transisi server. Jangan menampilkan “relawan sudah berangkat” ketika baru ditawarkan atau diterima. Penyelesaian oleh relawan baru diizinkan setelah `ARRIVED`; pemilik dapat menyelesaikan kasusnya sendiri.

Retry pengiriman mempertahankan `p_request_id`. Timeout belum berarti gagal terkirim; muat ulang status sebelum membuat permintaan baru. Tampilkan salinan terakhir sebagai belum terkonfirmasi ketika jaringan putus. Respons 409 berarti konflik/status sudah berubah; muat ulang sebelum menawarkan aksi berikutnya.

Satu relawan hanya mengambil satu kasus aktif. UI tidak boleh mengirim `responder_id` sebagai pengganti autentikasi pada endpoint relawan. Jangan memasukkan koordinat warga, token, atau detail privat ke log, analytics, maupun screenshot publik.

## Dashboard dan peran

Dashboard memakai cookie Supabase. `adminFetch` menangani sesi berakhir; 401 meminta login, 403 menunjukkan batas akses. Peran berasal dari `user_roles`; wilayah wewenang berasal dari `admin_jurisdictions`, bukan wilayah profil yang diedit warga.

Petugas wilayah mengelola SOS dan posko sesuai wilayah, menyiarkan pesan ke wilayah sendiri, serta memoderasi kiriman lokalnya. Siaran nasional/lintas wilayah dan publikasi BMKG nasional memerlukan super admin. Moderator komunitas memiliki modul moderasi sesuai peran khusus. Batas ini tetap diperiksa backend/RLS meskipun tombol disembunyikan UI.

Error backend dapat mengandung `code` diagnosis seperti `DATABASE_NOT_CONFIGURED`, `DATABASE_TLS_FAILED`, atau `DATABASE_MIGRATION_REQUIRED`. Tampilkan pesan yang aman; jangan meminta pengguna memasukkan connection string pada UI.

## Fitur yang perlu dibatasi dalam desain

- Offline berarti laporan/panduan/metadata posko tersimpan, tanpa janji navigasi atau tile peta offline.
- Seed bencana lama disembunyikan dan ditandai simulasi; posko contoh yang belum diverifikasi dinonaktifkan. Tambahkan data posko nyata melalui petugas, dengan sumber dan verifikasi.
- Kerabat Siaga memakai RLS pemilik di `20261213000100_family_privacy.sql`. Service menghasilkan `FamilySnapshot` dengan label cache/waktu; retry check-in memakai UUID tetap. Alur berbagi: simpan pribadi → pratinjau → pilih penerima → buka WhatsApp atau salin. GPS, pembagian catatan, dan pembagian lokasi mati secara default. Membuka WhatsApp tidak mengonfirmasi pengiriman/penerimaan; pengaitan akun dan notifikasi antaranggota belum tersedia. Kontrak serta pengujian ada di `docs/FAMILY_STATUS.md`. Migrasi dapat divalidasi melalui `node scripts/migrate-family.cjs` tanpa `--apply`.
- Halaman simulasi/prototipe harus terus memakai label Simulasi.
- Kredensial login demo lama sudah dihapus. Gunakan akun uji terpisah dan jangan menulis password di source.

## Sebelum handoff disetujui

Jalankan pemeriksaan pada README. Coba satu gunung dari katalog, buka laporan, putuskan jaringan dan cek label salinan, lalu baca inbox. Uji satu SOS privat menggunakan akun warga, petugas, dan relawan terpisah; pastikan akun luar wilayah ditolak. Uji alarm pada wilayah yang sesuai dan tidak sesuai menggunakan data simulasi, tanpa mengirim siaran darurat nyata.

Setelah mengedit Flutter, rebuild lewat script staging dan ganti APK. Setelah mengedit backend atau environment Vercel, redeploy proyek yang sama. Perubahan lokal tidak mengubah deployment yang sedang live.

## Sistem desain dan simulasi mobile

Beranda memakai `GreetingBanner` dengan sapaan nama depan, pilihan wilayah, dan pemandangan pixel `assets/images/atlas/landscape-banner.webp` (salinan aset landing `merapi-foothills-dense-v1.webp`). SOS tersedia sebagai ikon segitiga merah di `AppHeader`, tepat sebelum riwayat; ikon membuka konfirmasi atau status kasus yang sudah ada. Membuka ikon tidak mengirim permintaan. Hindari menambahkan kembali tombol SOS besar di isi beranda atau peta.

Di bawah sapaan, `DisasterHighlights` menggantikan kartu kondisi lama dengan slider manual. Urutan tetap MAGMA, gempa BMKG, lalu maksimum tiga buletin MAGMA/PVMBG dengan tautan resmi jika tersedia. Header berikon Solar, kotak fakta, panel putih, outline navy, serta bayangan mengikuti pola Sorotan prototipe ClaveAP. Data gempa baru diminta ketika slide dibuka, tanpa timer atau retry otomatis; navigasi kembali dalam layar yang sama mempertahankan hasil. Gunakan nilai resmi dan label salinan/waktu sumber; jangan memasukkan getter severity hitungan aplikasi ke Sorotan. Review PR dan aset yang diadaptasi tercatat pada `docs/PR_1_CLAVEAP_REVIEW.md`.

Percakapan Tera memakai kartu putih dengan outline navy dan bayangan tegas, pesan warga serta aksi beraksen peach. Intro dan saran ikut bergulir agar kolom kirim tetap dapat digunakan saat keyboard terbuka. Reset percakapan berada di kartu intro. Logo tetap satu identitas melalui `AppLogo`: varian gelap untuk permukaan terang, varian putih (`light: true`) untuk pemandangan gelap. Jangan memilih varian logo hanya berdasarkan nama layar.

Gunakan `AtlasScaffold` untuk halaman konten agar latar bertekstur, jarak, dan permukaan tetap seragam. `AtlasSurfaces.card`/`AppCard` menyediakan radius dari token tema, outline navy, dan bayangan. `AtlasSectionHero` menyediakan judul/intro halaman; `AppFeedbackCard` tetap dipakai untuk loading, kosong, error, dan offline. Warna status resmi dan tindakan SOS tetap dibedakan dari warna dekorasi.

Layar video berada di `lib/screens/learning/mitigation_video_screen.dart`, dengan player YouTube pada `lib/widgets/mitigation_video_player.dart`. Metadata berasal dari `GET /api/mobile/video`, menggunakan `YT_MOBILE_URL` server, terpisah dari `YT_URL` landing. Host/ID divalidasi sebelum metadata publik dibentuk. Player dibuat setelah tap, tidak autoplay, berhenti saat aplikasi tidak aktif, dan dilepas saat layar ditutup. Renderer 3D beserta kontrolnya sudah dihapus.

Rute `/video-mitigasi` memerlukan login; rute lama `/volcano-tour` mengarah ke sana. Entry video ada di Beranda, Explore, dan MAGMA. Env kosong/tidak valid menampilkan poster, kegagalan backend menampilkan retry, dan pembatasan embed memiliki alternatif Buka di YouTube. Video membutuhkan internet. Materi teks tetap dapat disimpan offline. Kartu di bawah video memakai `AppCard(featured: true)` putih dengan outline dan shadow yang sama.

Popup konfirmasi/status SOS menggunakan `WeroDialog`; sheet pengelolaan dan filter memakai permukaan yang sama. Label formulir tidak dipotong dalam floating label. Konten dapat digulir ketika keyboard atau ukuran teks mengurangi ruang. Filter menyimpan draf sampai Terapkan; `CommunityFeedNotifier.applyFilters` mengubah scope/kategori dalam satu pembaruan dan tidak memuat ulang jika nilainya sama.

Font lokal memiliki nama yang cocok dengan `google_fonts` versi terkunci. Runtime fetching dimatikan. Sertakan lisensi dan seluruh aset font saat mengubah pipeline build. Pemeriksaan UI menggunakan fixture berlabel simulasi di `test/mobile_design_test.dart`; jangan memindahkan fixture tersebut ke source produksi.

## Permukaan kartu web dan dashboard

Navbar, kartu konten, header panel, tabel, formulir, serta dialog memakai `--surface`: putih `#ffffff` dalam mode terang dan `#112b3a` dalam mode gelap. Gunakan `--canvas` untuk latar halaman, `--line` untuk pemisah, `--outline` untuk batas kartu, dan `--ink`/`--muted` untuk teks. Pertahankan lanskap pixel art di belakang konten publik. Aksen peach/oranye dipakai pada ikon dan label kecil; warna bahaya tetap menyertai teks status.

Komponen admin bersama berada di `components/admin/ui.tsx`, dengan aturan tata letak di `components/admin/admin.css`. Sidebar, topbar, tujuh halaman operasional, dan login mengikuti token yang sama. Tombol aktif memakai pasangan `--primary`/`--on-primary`; gunakan warna foreground status `--danger-ink`, `--success-ink`, `--info-ink`, dan `--warning-ink` untuk teks di atas permukaan kartu. Jangan memakai `text-navy/75` untuk keterangan karena nilai brand tetap gelap saat night mode.

Tombol tema pada topbar admin dan halaman login memakai preferensi yang sama dengan web publik (`wero-theme`). Legenda peta berada di bawah, terpisah dari kontrol layer di kiri atas. Tabel lebar menggulir di dalam kartu, bukan melebarkan halaman pada HP. Dialog tetap meminta konfirmasi dan alasan sesuai aksi semula.

Hasil pemeriksaan browser tercatat di `docs/security/admin-design-validation.json`. Data kasus, relawan, siaran, moderasi, dan MAGMA pada pemeriksaan ini adalah fixture SIMULASI yang dicegat di browser lokal; tidak ada fixture login pada aplikasi produksi dan tidak ada perubahan data operasional selama pemeriksaan.

Kartu angka ringkasan memakai `admin-stats` dan `admin-stat`. Baris judul/ikon, angka, serta keterangan mengikuti grid bersama agar tetap sejajar ketika teks berbeda panjang. Ukuran angka 24 px, keterangan 11 px, dan ikon Lucide 14 px pada dudukan peach; tinggi kartu mengikuti isi tanpa memotong teks.

Pada halaman siaran, draf manual memenuhi lebar konten. Tombol **Pratinjau & riwayat** membuka `components/admin/Modal.tsx`, dengan pilihan pratinjau draf dan riwayat siaran. State formulir berada di halaman sehingga menutup popup tidak menghapus draf. Konfirmasi kirim dan hapus tetap terpisah. Modal hanya menangani event `close` miliknya sendiri agar menutup konfirmasi hapus tidak ikut menutup riwayat; kegagalan hapus tampil pada konfirmasi yang masih terbuka. Pemeriksaan ukuran, mode tema, fokus keyboard, serta popup bertingkat ada di `docs/security/admin-layout-revision-validation.json`.

Scrollbar halaman dan seluruh area gulir di dokumen Next.js mengikuti `web/src/app/scrollbars.css`, yang diimpor oleh CSS global. Track memakai warna canvas, handle berupa kapsul biru abu, dengan warna hover/aktif dari token tema. Aturan yang sama berlaku untuk sidebar, daftar, tabel horizontal, textarea, dan popup. Tombol panah scrollbar disembunyikan melalui pseudo-element WebKit; properti standar menjadi fallback pada browser lain. Pengaturan forced colors mengikuti warna sistem. Daftar langkah pada landing dapat digulir horizontal di layar sempit.

Jangan menggabungkan properti standar non-`auto` dengan gaya pseudo-element pada browser yang mendukung keduanya: properti standar dapat mengalahkan gaya handle/panah. Referensi: [MDN scrollbar](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Selectors/::-webkit-scrollbar), [Chrome scrollbar styling](https://developer.chrome.com/docs/css-ui/scrollbar-styling). CSS global ini tidak mengubah scrollbar yang digambar Canvas Flutter di dalam iframe demo.
