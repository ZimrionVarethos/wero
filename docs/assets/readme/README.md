# Visual README Wero

| Berkas | Penggunaan |
| --- | --- |
| `showcase.png` | Mockup web dan mobile berdampingan pada bagian atas README |
| `showcase.html` | Source layout mockup, bingkai pixel, judul, dan latar |
| `desktop.png` | Tangkapan layar dashboard asli dari pengujian UI dengan data simulasi |
| `mobile.png` | Tangkapan layar beranda Flutter hasil build, memakai fixture simulasi |
| `system-flow.svg` | Diagram empat langkah dan status penanganan; source vector yang dapat diedit |
| `video-demo.svg` | Poster video yang siap ditautkan tanpa perlu mengubah gambar |
| `system-flow.png`, `video-demo.png` | Versi PNG untuk ekspor atau presentasi |

Mockup menampilkan UI aplikasi, bukan konsep fitur yang belum dibuat. Angka, identitas, dan kasus pada screenshot merupakan simulasi. Jangan mengganti dengan screenshot berisi kredensial, lokasi warga, atau kasus privat nyata.

Latar mockup memakai kembali `web/public/merapi-foothills-dense-v1.webp` dan logo Wero yang sudah tersedia. Font mengikuti DM Sans lokal. Bingkai dan diagram pixel dibuat dengan HTML/CSS/SVG; gambar screenshot sumber tidak diubah. Atribusi aset dan font mengikuti `THIRD_PARTY.md`.

## Render ulang

Dari root repo, gunakan Node.js 24 dan Edge/Chrome yang tersedia:

```powershell
node scripts/render-readme-visuals.cjs
```

Jika lokasi browser berbeda, isi `WERO_BROWSER_PATH` dengan path executable browser. Script membuat browser headless terisolasi, melayani file visual melalui localhost, memeriksa batas teks SVG, lalu mengekspor PNG. Tidak membuka database atau API MAGMA. Source screenshot disalin apa adanya.

Untuk mengganti video demo pada GitHub, ubah referensi terakhir README root:

```markdown
[video-demo]: https://www.youtube.com/watch?v=VIDEO_ID
```

Poster tetap dapat dipakai setelah URL video diisi. Link README bersifat statis, terpisah dari `YT_URL` pada website dan `YT_MOBILE_URL` pada aplikasi mobile. Sebelum link diisi, referensi mengarah ke bagian video pada README.
