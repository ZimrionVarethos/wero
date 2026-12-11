# Menjalankan Wero untuk pengembangan

Mulai dari [PRODUCT.md](PRODUCT.md) untuk memahami skenario yang ingin dibangun dan [ARCHITECTURE.md](ARCHITECTURE.md) untuk melihat bagaimana aplikasi warga, dasbor, dan database terhubung.

## 1. Ambil kode

Jika belum punya salinan lokal:

```bash
git clone https://github.com/ClaveAP/wero-esdm.git
cd wero-esdm
```

Jika sudah punya, jalankan `git remote -v` dari folder proyek dan pastikan `origin` mengarah ke `ClaveAP/wero-esdm`.

## 2. Buka preview desain

Jalur ini bisa dipakai tim produk dan desain untuk mencoba alur contoh tanpa menyiapkan akun atau database. Dari folder utama:

```bash
python3 web/scripts/preview.py
```

Buka [preview dari splash](http://localhost:3000/preview-mobile/splash-review/) di browser, lalu aktifkan mode tampilan HP jika memakai desktop. Prakiraan Kemayoran diambil dari BMKG lewat server lokal. Jika sumber tidak tersedia, kartu menampilkan salinan bertanggal. Alur respons warga memakai data simulasi. Matikan server preview dengan `Ctrl+C` sebelum menjalankan web pada port yang sama.

## 3. Siapkan database uji dan akun

Untuk menguji Flutter dan dasbor bersama, pakai **satu proyek Supabase khusus pengembangan**. Minta pengelola proyek tim menyiapkan skema dari [migrasi yang ada](supabase/migrations), dari nomor terkecil untuk proyek uji yang baru. Gunakan data dan akun contoh.

| Akun uji | Peran di sistem | Kegunaan |
| --- | --- | --- |
| Warga | `CITIZEN` | Membuka aplikasi warga dan mencoba jalur SOS yang tersedia. |
| Koordinator | `GOVERNMENT_ADMIN` dengan wilayah uji | Membuka dasbor posko dan mengecek cakupan kasus. |
| Relawan | `VOLUNTEER` | Mencoba fitur relawan dan memeriksa batas akses. |
| Warga pembanding | `CITIZEN` dari luar wilayah atau pemilik kasus lain | Memeriksa bahwa rincian SOS privat tidak terlihat bagi akun lain. |

Pengelola database menetapkan peran dan wilayah akun uji. [Contoh konfigurasi peran admin](supabase/admin_roles_setup.sql) menunjukkan cara menerapkan cakupan wilayah. Gunakan akun koordinator dengan akses wilayah saat menguji dasbor.

## 4. Jalankan web posko

Siapkan Node.js dan npm. Dari folder utama repo:

```bash
cd web
npm ci
cp -n .env.example .env.local
```

Isi `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, dan `DATABASE_URL` dengan konfigurasi database uji. Gunakan template untuk melihat konfigurasi tambahan fitur yang sedang diuji. `DATABASE_URL` dan kredensial layanan tetap di server. Simpan `.env.local` di mesin masing-masing.

```bash
npm run dev
```

Buka [dasbor petugas](http://localhost:3000/admin), lalu masuk sebagai koordinator uji. Cek apakah antrean terbuka dan cakupan wilayahnya sesuai.

## 5. Jalankan aplikasi warga

Siapkan Flutter yang kompatibel dengan versi Dart di [pubspec.yaml](pubspec.yaml). Nyalakan Android Emulator atau iPhone Simulator terlebih dahulu. Dari folder utama repo:

```bash
flutter pub get
flutter devices
flutter run -d '<ID_PERANGKAT>' \
  --dart-define=SUPABASE_URL='<URL_SUPABASE_UJI>' \
  --dart-define=SUPABASE_ANON_KEY='<PUBLIC_KEY_SUPABASE_UJI>' \
  --dart-define=BACKEND_URL='<URL_BACKEND_UJI>'
```

Pakai ID dari `flutter devices`. Untuk Android Emulator bawaan Android Studio, backend di komputer biasanya diakses melalui `http://10.0.2.2:3000`. Di iPhone Simulator pada Mac yang sama, mulai dari `http://localhost:3000`. Untuk HP fisik, gunakan alamat backend uji yang dapat dijangkau perangkat. Isi ketiga nilai secara eksplisit karena kode saat ini punya alamat bawaan.

## 6. Cek kesiapan sebelum mulai fitur MAGMA

- [ ] Preview desain bisa dibuka dari splash.
- [ ] Flutter dan dasbor terhubung ke proyek Supabase uji yang sama. Warga dan koordinator dapat masuk dengan akun masing-masing.
- [ ] Tim bisa mencoba kemampuan SOS yang sudah ada dengan data contoh dan memeriksa kasus dari dasbor sesuai wilayah.
- [ ] Tim memilih satu kejadian, satu wilayah uji, dan satu posko untuk alur pertama. Catat pilihannya di [PRODUCT.md](PRODUCT.md).
- [ ] Tim menerima dokumentasi API dan akses lomba dari panitia. Catat batas kuota dan cakupan data yang diizinkan sebelum membuat koneksi.
- [ ] Pilih satu gunung dan satu publikasi dari respons resmi untuk alur pertama. Uji dari laporan yang ditampilkan sampai status **Tim sudah berangkat** setelah integrasi dan alur penugasan tersedia.

Kalau akses MAGMA masih menunggu, tim bisa menyiapkan lingkungan uji dan mencoba bentuk alur dengan arsip bertanggal atau data berlabel **Simulasi**. Verifikasi akses API, notifikasi pada HP, dan status penugasan secara terpisah sebelum menganggap demo siap.

### Catatan dari briefing API

Isi bagian ini dari dokumentasi panitia. Jangan menebak path, nama parameter, nama kolom, atau masa berlaku token.

- [ ] Cara autentikasi, format permintaan token, masa berlaku token, dan cara menggunakan ulang atau memperbaruinya.
- [ ] Endpoint resmi untuk daftar gunung dan laporan aktivitas, termasuk parameter gunung/wilayah, rentang waktu, pagination, dan batas pemanggilan.
- [ ] Bentuk respons untuk nama gunung, tingkat aktivitas, rekomendasi, waktu terbit, waktu pembaruan, dan tautan publikasi asli.
- [ ] Arti setiap status dan aturan untuk memilih laporan terbaru jika ada revisi atau beberapa publikasi.
- [ ] Bentuk respons gagal, aturan percobaan ulang, dan arahan panitia soal cache atau jeda pengambilan.
- [ ] Konfirmasi bahwa penggunaan data dan pola pengambilan tersebut sesuai cakupan akses lomba.

Simpan App ID, Secret Key, dan token hanya di konfigurasi server lokal atau secret store. Jangan mengirim nilainya lewat chat, memasukkannya ke preview browser, atau melakukan commit.

### Pantauan gunung di preview

Beranda dan Explore mengikuti wilayah pantauan yang tersimpan saat onboarding. Setiap kartu arsip menampilkan nama gunung, judul laporan, tanggal terbit, atribusi **MAGMA Indonesia, PVMBG**, dan tautan ke laporan sumber. Arsip Marapi dan Semeru yang lama tetap berlabel arsip supaya tidak tampak sebagai kondisi terkini.

Saat ini preview memakai arsip publik resmi. Koneksi MAGMA API live belum diaktifkan. Peraturan lomba melarang mengakses endpoint di luar dokumentasi API resmi, dan dokumen itu dibagikan saat technical briefing bersama akses tim. Setelah briefing, tambahkan autentikasi backend sesuai kontrak resmi, simpan App ID, Secret Key, dan token pada server, patuhi batas satu login per jam dan kuota endpoint, lalu tampilkan waktu publikasi atau pembaruan dari respons sumber. Jangan menaruh kredensial di browser, aplikasi mobile, atau repositori publik.
