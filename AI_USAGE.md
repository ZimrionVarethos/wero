# Penggunaan asisten AI
OpenAI Codex digunakan untuk membaca guidebook/dokumentasi API, meninjau kode lama, menulis patch integrasi MAGMA, memperbaiki keamanan dan akurasi, menyiapkan tes regresi, serta memperbarui dokumentasi.

Built-in image_gen digunakan untuk membuat ilustrasi dekoratif `web/public/merapi-foothills-dense-v1.webp` dengan gambar hero proyek sebagai referensi gaya. Ilustrasi bukan peta wilayah nyata, KRB, atau data pemantauan. Prompt lengkap dan asal referensi dicatat di `docs/art/merapi-foothills-dense-v1.prompt.txt`; hasil dikodekan ke WebP untuk penggunaan web.

Tim tetap bertanggung jawab atas kebenaran, keamanan, lisensi, dan penjelasan kode. Lengkapi daftar ini dengan asisten AI lain yang benar-benar digunakan oleh anggota tim dan penggunaannya.

Gemini adalah integrasi runtime opsional pada karya lama. Secara standar AI_PROVIDER=offline menonaktifkan panggilan Gemini dan menggunakan panduan/navigasi lokal. Mengaktifkan runtime eksternal harus memenuhi aturan komponen lomba.
