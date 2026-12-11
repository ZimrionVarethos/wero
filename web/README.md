# Backend dan website Wero

Direktori ini menjalankan Next.js untuk landing page, pantauan MAGMA, dashboard petugas, serta API. Panduan utama ada di [README root](../README.md); kontrak UI dan API ada di [handoff frontend](../docs/FRONTEND_HANDOFF.md).

Gunakan Node.js 24.x, minimal 24.12.

```powershell
npm ci
Copy-Item .env.example .env.local
npm run dev
```

Isi `web/.env.local` dengan URL/kunci publik Supabase, `DATABASE_URL` PostgreSQL, kredensial MAGMA server, serta `CRON_SECRET`. URL HTTPS Supabase tidak menggantikan `DATABASE_URL`. Semua secret hanya di environment server.

```powershell
node scripts/migrate-magma.cjs
npm test
npm run lint
npm run build
node scripts/check-public-artifacts.cjs
```

Migrasi default hanya validasi dan rollback; `--apply` menerapkan migrasi yang belum terpasang. Baca [deployment](../docs/DEPLOYMENT.md) sebelum menerapkan pada database lain.

Folder ini juga memuat template Flutter web. Build Flutter web dari root melalui `scripts/build-client-web.ps1`, kemudian `node web/scripts/sync-flutter-web.cjs`. Hindari menyalin environment atau source backend ke `public/`.

Di Vercel gunakan Root Directory `web`. Mengganti nama folder lokal tidak memindahkan project Vercel maupun environment; hubungan Git diatur pada project Vercel yang sama.
