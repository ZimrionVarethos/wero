import 'server-only';
import { NextResponse } from 'next/server';
import { pool } from '@/lib/db';
import { createClient } from '@/lib/supabase/server';
import { databaseFailure } from '@/lib/database-errors';

export type AdminRole = 'SUPER_ADMIN' | 'GOVERNMENT_ADMIN' | 'COMMUNITY_MODERATOR';

export interface AdminSession {
  userId: string;
  email: string | null;
  displayName: string;
  roles: AdminRole[];
  isSuper: boolean;
  regionId: string | null;
  regionName: string | null;
}

export const PANEL_ROLES: AdminRole[] = ['SUPER_ADMIN', 'GOVERNMENT_ADMIN'];

export const MODERATION_ROLES: AdminRole[] = ['SUPER_ADMIN', 'GOVERNMENT_ADMIN', 'COMMUNITY_MODERATOR'];

const ADMIN_ROLES = new Set<string>(MODERATION_ROLES);

export class HttpError extends Error {
  constructor(public status: number, message: string) {
    super(message);
  }
}

function allowlistedEmails(): Set<string> {
  const configured = [
    ...(process.env.ADMIN_EMAILS ?? '').split(','),
  ];
  return new Set(
    configured
      .map((e) => e.trim().toLowerCase())
      .filter(Boolean),
  );
}

export async function getAdminSession(): Promise<AdminSession> {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) throw new HttpError(401, 'Sesi berakhir. Silakan masuk kembali.');

  let roles: AdminRole[] = [];
  let displayName: string | null = null;
  let regionId: string | null = null;
  let regionName: string | null = null;

  try {
    const { rows } = await pool.query<{
      roles: string[];
      display_name: string | null;
      region_id: string | null;
      region_name: string | null;
    }>(
      `select
         coalesce((select array_agg(ur.role::text) from public.user_roles ur where ur.user_id = $1), '{}') as roles,
         p.display_name, j.region_id, r.name as region_name
       from (select $1::uuid as id) u
       left join public.profiles p on p.id = u.id
       left join public.admin_jurisdictions j on j.user_id = u.id
       left join public.regions r on r.id = j.region_id`,
      [user.id],
    );
    const row = rows[0];
    roles = (row?.roles ?? []).filter((r): r is AdminRole => ADMIN_ROLES.has(r));
    displayName = row?.display_name ?? null;
    regionId = row?.region_id ?? null;
    regionName = row?.region_name ?? null;
  } catch (dbErr) {
    console.warn('Postgres query failed in getAdminSession; attempting Supabase client fallback.', { code: databaseFailure(dbErr)?.code ?? 'DATABASE_QUERY_FAILED' });
    try {
      const [{ data: userRoles }, { data: profile }, { data: jurisdiction }] = await Promise.all([
        supabase.from('user_roles').select('role').eq('user_id', user.id),
        supabase.from('profiles').select('display_name').eq('id', user.id).maybeSingle(),
        supabase.from('admin_jurisdictions').select('region_id, regions(name)').eq('user_id', user.id).maybeSingle(),
      ]);

      roles = (userRoles || [])
        .map((r: { role: string }) => r.role)
        .filter((r): r is AdminRole => ADMIN_ROLES.has(r));
      displayName = profile?.display_name ?? null;
      regionId = jurisdiction?.region_id ?? null;
      const rObj = jurisdiction?.regions as unknown as { name?: string } | { name?: string }[] | undefined;
      regionName = Array.isArray(rObj) ? (rObj[0]?.name ?? null) : (rObj?.name ?? null);
    } catch (fallbackErr) {
      console.error('Supabase fallback in getAdminSession also failed.', { type: fallbackErr instanceof Error ? fallbackErr.name : 'UnknownError' });
    }
  }

  if (user.email_confirmed_at && user.email && allowlistedEmails().has(user.email.toLowerCase()) && !roles.includes('SUPER_ADMIN')) {
    roles.push('SUPER_ADMIN');
  }

  return {
    userId: user.id,
    email: user.email ?? null,
    displayName: displayName ?? user.email ?? 'Petugas',
    roles,
    isSuper: roles.includes('SUPER_ADMIN'),
    regionId: regionId,
    regionName: regionName,
  };
}

export async function requireAdmin(allowed: AdminRole[] = PANEL_ROLES): Promise<AdminSession> {
  const session = await getAdminSession();
  if (!session.roles.some((r) => allowed.includes(r))) {
    throw new HttpError(403, 'Akun Anda belum memiliki akses ke modul ini.');
  }
  return session;
}

export function regionScope(session: AdminSession): string | null {
  if (session.isSuper) return null;
  if (!session.regionId) {
    throw new HttpError(403, 'Akun Anda belum ditetapkan ke wilayah. Hubungi super admin.');
  }
  return session.regionId;
}

export function errorResponse(error: unknown, fallback: string) {
  if (error instanceof HttpError) {
    return NextResponse.json({ success: false, error: error.message }, { status: error.status });
  }
  const database = databaseFailure(error);
  if (database) {
    console.error(fallback, { code: database.code });
    return NextResponse.json({ success: false, error: database.message, code: database.code }, { status: database.status });
  }
  console.error(fallback, error instanceof Error ? error.name : 'UnknownError');
  return NextResponse.json({ success: false, error: fallback }, { status: 500 });
}

export function isUuid(value: unknown): value is string {
  return typeof value === 'string' && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(value);
}
