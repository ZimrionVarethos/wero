# Rencana implementasi redesign Wero Atlas di Flutter

**Tujuan:** ganti tampilan aplikasi Wero yang sekarang dengan desain Atlas 2D dari preview dan Figma. Hasilnya harus bisa dibuka sebagai aplikasi native di Simulator atau emulator. Rencana ini mencakup layout, ilustrasi, komponen, navigasi, dan keadaan layar. Fitur yang sudah terhubung tetap memakai layanan dan data yang sekarang.

## Acuan desain

- [Preview Atlas](web/public/preview-mobile/index.html) untuk susunan layar dan perilaku saat ditekan atau di-scroll. Jalankan lewat [panduan development](DEVELOPMENT.md).
- [Pembuka Atlas](web/public/preview-mobile/splash-review/index.html) untuk urutan loading → splash → pilih wilayah → akun.
- [Figma Atlas 2D](https://www.figma.com/design/Z2lD8wyJ9OREkGYxllk1XB/Untitled?node-id=60-1340) untuk komponen dan detail visual. Jika ada perbedaan, pakai preview web berpallet logo sebagai acuan putaran pertama dan catat perbedaannya saat review.
- [Aset Atlas](web/public/preview-mobile/atlas) untuk Merapi, dusun, dan ekspresi Tera. Masukkan aset yang dipakai ke bundel Flutter agar ilustrasi inti tampil saat offline.

## Urutan migrasi layar

| Tahap | Yang diganti | Bagian Flutter yang dipakai ulang |
| --- | --- | --- |
| **1. Fondasi visual** | Gunakan navy `#12263F`, oranye `#E8590C`, krem `#F4F2EE`, dan Plus Jakarta Sans. Siapkan gaya kartu, tombol, header, chip status, dan tempat untuk ilustrasi Tera. Tambahkan komponen saat dipakai oleh layar. | [Tema](lib/theme), [komponen bersama](lib/widgets) |
| **2. Pembuka dan akun** | Terapkan splash 2D, pembuka Tera, dan pilih wilayah. Ubah tampilan login, daftar, dan pemulihan yang sudah tersedia. Cek jalur pengguna baru, sesi yang masih aktif, dan navigasi kembali. | [Onboarding](lib/screens/onboarding_screen.dart), [login](lib/screens/auth/login_screen.dart), [layanan akun](lib/services/auth_service.dart), [router](lib/routing/app_router.dart) |
| **3. Beranda dan navigasi** | Terapkan tata letak Atlas untuk laporan, peta, bantuan, dan kabar warga. Ganti navigasi empat tab lama dengan **Beranda · Peta · Explore · Komunitas · Profil**. Sambungkan launcher **Tanya Tera** ke jalur asisten yang tersedia. Audit tautan lama agar asisten, laporan, dan bantuan tetap bisa dibuka. | [Beranda sekarang](lib/screens/activity_screen.dart), [navbar](lib/widgets/app_bottom_navigation.dart), [asisten](lib/screens/assistant/assistant_screen.dart) |
| **4. Tab lain dan detail** | Redesign **Peta** dengan fokus denah, filter, titik kumpul, dan simpan offline. **Explore** jadi pintu ke berita, laporan, dan panduan yang tersedia. **Komunitas** menonjolkan laporan warga. **Profil** mengelompokkan wilayah dan pengaturan. Selaraskan detail laporan, formulir, dan status bantuan dengan komponen yang sama. | [Peta](lib/screens/operations/evacuation_screen.dart), [komunitas](lib/screens/community/community_feed_screen.dart), [profil](lib/screens/profile/profile_screen.dart), [rute berita dan panduan](lib/routing/app_router.dart) |
| **5. Keadaan layar dan gerak** | Terapkan loading, data kosong, offline, gagal, dan 404 pada jalur yang relevan. Tambahkan respons tombol, transisi tab, animasi Tera seperlunya, serta dukungan pengaturan kurangi gerakan. | Komponen dari tahap 1–4 dan penanganan loading/error yang sudah ada |

## Cara review

1. **Checkpoint pertama: splash → akun → Beranda.** Jalankan Flutter di Simulator atau emulator. Bandingkan screenshot dengan Atlas pada ukuran sebanding, terutama jarak, tipografi, crop ilustrasi, ukuran tombol, dan posisi navbar.
2. **Checkpoint kedua: lima tab dan detail.** Coba semua tab, tombol kembali, launcher asisten, dan tautan masuk ke detail. Cek area aman layar, teks diperbesar, keyboard, dan scroll agar tombol penting tetap terjangkau.
3. **Checkpoint ketiga: keadaan nyata.** Gunakan data uji untuk memeriksa login, laporan, peta offline, komunitas, dan akses bantuan. Uji loading dan koneksi putus. Kalau layar menampilkan data contoh, beri label **Simulasi** yang terlihat.
4. **Verifikasi build.** Jalankan format dan analisis Flutter sesuai [AGENTS.md](AGENTS.md). Uji kembali aplikasi native setelah hot restart. Untuk APK debug, verifikasi di Android sebelum dibagikan. Simulator iPhone dipakai untuk build iOS.

**Batas perubahan:** migrasi ini mengganti desain dan menyambungkan interaksi ke fitur yang sudah ada. Implementasi baru untuk ingest MAGMA, push, penugasan relawan, dan perubahan database mengikuti [ARCHITECTURE.md](ARCHITECTURE.md). Jika elemen desain belum punya perilaku yang tersedia, catat ketergantungannya saat review dan gunakan label simulasi hanya pada contoh yang memang disiapkan untuk review.

**Mulai dari:** cek SDK dan target native, lalu selesaikan tahap 1–3 sampai checkpoint pertama bisa dilihat. Perubahan kode Flutter dilakukan setelah rencana redesign ini.
