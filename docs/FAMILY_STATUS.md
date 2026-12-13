# Kerabat Siaga

Alur versi ini: simpan kontak pribadi → catat kondisi → tunggu konfirmasi server → pratinjau pesan → pilih satu kerabat → buka WhatsApp → pengguna menekan Kirim sendiri. Alternatifnya, pengguna menekan Salin pesan dan memilih aplikasi pesan sendiri.

## Data dan batas akses

`emergency_contacts` dan `family_checkins` dilindungi migrasi `20261213000100_family_privacy.sql`. Pemilik dapat CRUD, akun lain dan role anon tidak dapat membaca atau mengubahnya. Validasi akses serta retry memakai fixture yang seluruhnya dibatalkan; laporan ada di `docs/security/family-migration-*.json`. Tidak ada hubungan penerima atau pemberian izin membaca check-in berdasarkan nomor telepon.

Kontak prioritas (`is_trusted`) hanya mengurutkan pilihan kontak. Tidak ada notifikasi SOS otomatis, status kondisi kerabat dari nomor telepon, ataupun pemantauan lokasi langsung. Aplikasi tidak menyimpan klaim pesan WhatsApp sudah terkirim/diterima. Menyimpan Saya Aman tidak menutup SOS.

## Alur aplikasi

- Tab Kontak: tambah, ubah, hapus, telepon, dan buka WhatsApp. Nomor Indonesia berawalan 0 dinormalisasi menjadi +62; nomor internasional dapat memakai +kode negara. Input URL/huruf tidak diterima sebagai nomor.
- Tab Check-in: kondisi pribadi, catatan maksimal 500 karakter, dan lokasi opsional yang mati secara default. Jika pengambilan lokasi gagal, pengguna harus mengizinkan lokasi atau mematikan pilihan itu; aplikasi tidak berpura-pura melampirkannya.
- Penyimpanan check-in memakai UUID tetap per formulir dan INSERT dengan konflik diabaikan. Percobaan ulang mengambil catatan yang sudah tersimpan, sehingga respons hilang tidak membuat duplikat atau menimpa catatan pertama. Setelah permintaan pertama diajukan, formulir mempertahankan isinya sampai konfirmasi atau ditutup. Jika ditutup saat belum terkonfirmasi, periksa riwayat sebelum membuat catatan baru.
- Pratinjau menampilkan kondisi dan waktu catatan dalam WIB. Catatan dan lokasi tidak dibagikan secara default, termasuk lokasi yang sudah disimpan pada check-in. Keduanya memerlukan pilihan terpisah pada pratinjau.
- Pilihan lokasi menambahkan tautan OpenStreetMap ke pesan; koordinat dapat dilihat penerima yang dipilih. Teks pratinjau sama dengan teks yang diteruskan ke composer WhatsApp atau clipboard.
- WhatsApp hanya dibuka setelah pemilihan penerima dan tindakan pengguna. Jika tidak dapat dibuka, tampilkan opsi menyalin secara eksplisit; aplikasi tidak otomatis menyalin data pribadi.

## Cache dan kegagalan

`FamilySnapshot` memisahkan data server dari salinan lokal dan menyimpan waktu sinkronisasi terakhir. Cache v2 dipisahkan per pemilik dan memiliki metadata waktu; cache lama tanpa metadata tidak ditampilkan sebagai data terbaru. Ketika server gagal dan belum ada salinan, layar menampilkan error serta tindakan coba lagi. Kegagalan izin tidak disamarkan sebagai daftar kosong. Salinan lama tetap diberi label tersimpan beserta waktu sinkronisasi, termasuk saat memilih penerima.

Penulisan dianggap berhasil setelah respons server valid. Kegagalan penyimpanan cache tidak membatalkan respons server yang sudah sah. Penghapusan dan perubahan terkonfirmasi memperbarui salinan lokal yang sudah tersedia. Service menolak memakai kembali data cache setelah pemilik sesi berubah atau logout. Data kontak dan check-in tidak dimasukkan ke log.

## Pengujian dan demo

`test/family_service_test.dart` memakai HTTP lokal untuk normalisasi nomor, privasi isi pesan, filter pemilik, fallback cache, kegagalan izin, retry idempoten, penghapusan cache, dan logout. `test/family_flow_test.dart` memakai akun serta kerabat simulasi dan launcher palsu untuk alur 320/390 piksel, GPS mati, konfirmasi penyimpanan, pemilihan penerima, pilihan catatan/lokasi, kegagalan WhatsApp, dan clipboard. Tidak ada pesan yang dikirim melalui pengujian ini.

```powershell
flutter test test/family_service_test.dart test/family_flow_test.dart
$env:WERO_FAMILY_PREVIEWS='1'
flutter test test/family_flow_test.dart
Remove-Item Env:\WERO_FAMILY_PREVIEWS
powershell -File scripts/update-mobile-demo.ps1
```

Screenshot simulasi disimpan di `.temp/family-previews`. Demo aktual ada di `/demo?route=/family`, melalui tombol Kerabat, atau Profil → Kerabat Siaga; diperlukan login. Login yang kembali ke Beranda dapat dilanjutkan dengan memilih pintasan Kerabat lagi. Jangan membuka akses publik atas kontak asli untuk memudahkan demo. Uji launcher belum membuktikan ketersediaan WhatsApp pada seluruh HP fisik; penerimaan pesan dikonfirmasi melalui aplikasi pesan sendiri.

## Pengembangan berikutnya

Undangan dua pihak, verifikasi nomor, pencabutan akses, cakupan data, RLS penerima, dan inbox diperlukan jika ingin menambahkan berbagi antar akun Wero. Nomor yang disimpan sendiri tidak merupakan persetujuan orang lain. Pengelolaan laporan pelanggaran/riwayat akses database merupakan proses terpisah; perbaikan akses tidak menentukan apakah data pernah diakses sebelumnya.
