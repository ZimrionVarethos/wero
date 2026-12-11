# Keamanan Wero
- Kredensial database/MAGMA dan Firebase Admin hanya di environment server; tidak ada fallback password bawaan.
- Token MAGMA, cooldown login, cache, dan budget bersama berada di schema private yang tidak dapat dibaca anon/authenticated.
- Status MAGMA divalidasi 1?4 dan tidak dihitung ulang dari magnitudo gempa.
- Sumber publikasi, tanggal sumber, waktu sinkronisasi, dan label cache dipisahkan.
- Cron memerlukan bearer CRON_SECRET. Login panitia dibatasi satu percobaan otomatis per jam.
- Peran admin diberikan lewat user_roles atau bootstrap ADMIN_EMAILS yang ditetapkan eksplisit. Tidak ada email admin bawaan.
- Endpoint aksi relawan memverifikasi sesi; identitas tidak dipercaya dari body.
- Daftar SOS publik memerlukan login dan koordinat valid serta hanya mengeluarkan lokasi perkiraan. Kasus privat tidak masuk daftar publik.
- Penawaran tugas mengunci kasus dalam transaksi. Relawan hanya boleh mengubah penugasannya sendiri melalui urutan status yang sah.
- Unggahan dibatasi JPEG/PNG/WebP, 5 MB, authenticated, dan bucket privat. Pemeriksaan MIME/ukuran di bucket harus diterapkan melalui migrasi.
- Error API umum tidak mengeluarkan detail koneksi database.
- TLS database memverifikasi CA/hostname; CA Supabase publik berada di web/certs.
- Laporan audit npm tersedia di docs/security/npm-audit.json setelah pemeriksaan akhir. Tidak ada pemindaian/fuzzing terhadap layanan panitia.

Dokumen ini menjelaskan kontrol pada kode. Kelulusan build tidak menggantikan uji RLS dan penugasan pada database uji atau uji notifikasi perangkat nyata. Kredensial lama yang pernah terekspos perlu dirotasi oleh pemilik layanan.
