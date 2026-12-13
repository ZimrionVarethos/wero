import { NextResponse } from 'next/server';
import { pool } from '@/lib/db';
import { webDemoCredentials, type WebDemoAccount } from '@/lib/web-demo';

export const dynamic = 'force-dynamic';

export async function GET() {
  const headers = {
    'Cache-Control': 'no-store, max-age=0',
    'X-Robots-Tag': 'noindex, nofollow',
    'Cross-Origin-Resource-Policy': 'same-origin',
  };
  try {
    const credentials = await webDemoCredentials(process.env, async email => {
      const { rows } = await pool.query<WebDemoAccount>(
        `select
          u.email_confirmed_at is not null as confirmed,
          (exists(select 1 from public.user_roles r where r.user_id=u.id and r.role::text <> 'CITIZEN')
            or exists(select 1 from public.admin_jurisdictions j where j.user_id=u.id)) as privileged,
          (u.deleted_at is not null or u.banned_until > now()) is true as restricted
        from auth.users u where lower(u.email)=$1 limit 1`,
        [email],
      );
      return rows[0] ?? null;
    });
    if (credentials) return NextResponse.json({ success: true, credentials }, { headers });
  } catch {}
  return NextResponse.json({ success: false, error: 'Akun demo web belum tersedia.' }, { status: 503, headers });
}
