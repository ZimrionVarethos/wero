# Lampiran pemeriksaan Wero

Lampiran ini memenuhi kewajiban hasil pemindaian kerentanan dependensi pada Ketentuan Teknis dan Keamanan bagian 7 MAGMA API Hackathon 2026. Hasil berlaku pada versi lockfile dan waktu pemeriksaan yang tercatat, bukan jaminan bahwa seluruh aplikasi bebas kerentanan.

| Berkas | Isi |
| --- | --- |
| [npm-audit.json](npm-audit.json) | Hasil lengkap `npm audit --json`, termasuk dependensi pengembangan |
| [pub-advisories.json](pub-advisories.json) | Pencocokan versi paket hosted pada `pubspec.lock` dengan advisory OSV untuk ekosistem Pub |
| [dependency-scan.json](dependency-scan.json) | Waktu, kelengkapan, dan ringkasan kedua pemindaian |
| [implementation-checks.json](implementation-checks.json) | Ringkasan tes, analyzer, lint, build, dan pemeriksaan artefak tanpa kredensial atau log kasus |

Untuk memperbarui dua pemindaian dependensi, gunakan Node.js 24 dari direktori `web/`:

```powershell
npm run audit:report
```

Perintah ini menghubungi registry npm serta OSV dan tidak mengubah dependency atau lockfile. Versi paket dikirim untuk dicocokkan dengan advisory; kode aplikasi dan environment tidak dikirim. Proses keluar dengan status gagal jika ada temuan, jaringan gagal, atau hasil tidak lengkap. Periksa `checkedAt`, `complete`, dan `passed` pada ringkasan sebelum memakai lampiran.

Untuk memeriksa implementasi:

```powershell
cd web
npm ls --all
npm test
npm run lint
npm run build
node scripts/check-public-artifacts.cjs
cd ..
flutter analyze
flutter test
```

SDK Flutter/Dart, Android/iOS, layanan cloud, konfigurasi deployment, dan kerentanan yang belum masuk database advisory tidak dicakup oleh pemindaian paket Pub. `npm audit` juga tidak menggantikan pemeriksaan izin, logika bisnis, upload, dan akses data. Rujuk [kontrol keamanan](../../SECURITY.md) untuk cakupan pemeriksaan kode.

Catatan pemeliharaan: lockfile menggunakan ESLint 9.39.5. Lini ESLint 9 telah mencapai EOL menurut [daftar dukungan resmi](https://eslint.org/version-support/). Status dukungan ini berbeda dari temuan advisory pada `npm audit`; pembaruan tool lint perlu dilakukan dengan pemeriksaan kompatibilitas dan lint ulang.

Laporan diagnostik internal tetap berada di direktori lokal yang diabaikan Git. Lampiran publik ini hanya memuat hasil audit dan ringkasan pemeriksaan yang diperlukan untuk meninjau karya.
