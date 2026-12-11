import 'server-only';
import { createHash } from 'node:crypto';
import { pool } from '@/lib/db';
import { HttpError } from '@/lib/admin/session';

export async function enforceRateLimit(identity: string, purpose: string, limit: number, seconds: number) {
  const key = createHash('sha256').update(`${purpose}:${identity}`).digest('hex');
  const result = await pool.query(`insert into private.request_limits(key,count,expires_at)
    values($1,1,now()+$3 * interval '1 second')
    on conflict(key) do update set
      count=case when request_limits.expires_at<=now() then 1 else request_limits.count+1 end,
      expires_at=case when request_limits.expires_at<=now() then excluded.expires_at else request_limits.expires_at end
    where request_limits.expires_at<=now() or request_limits.count<$2 returning count`, [key,limit,seconds]);
  if (!result.rowCount) throw new HttpError(429, 'Terlalu banyak permintaan. Tunggu sebentar sebelum mencoba lagi.');
}
