import 'server-only';
import { createHash } from 'node:crypto';
import { pool } from '@/lib/db';
import { reports, volcanoes } from './client';
import { sendMagmaPush } from '@/lib/fcm';

export async function syncMagma() {
  const catalog = await volcanoes();
  if (catalog.stale) return { synced: 0, stale: true, notified: 0 };
  // Rotate through subscribed volcanoes; at most ten upstream report fetches per run.
  const subscribed = await pool.query<{ volcano_code: string }>(`select s.volcano_code from public.volcano_subscriptions s
    left join private.magma_state c on c.key = 'reports:' || s.volcano_code
    group by s.volcano_code, c.updated_at order by c.updated_at nulls first limit 10`);
  let synced = 0;
  let notified = 0;
  const deadline=Date.now()+40000;
  for (const { volcano_code: code } of subscribed.rows) {
    if(Date.now()>deadline)break;
    if (!catalog.data.some(item => item.code === code)) continue;
    const result = await reports(code);
    const report = result.data[0];
    if (result.stale || !report) continue;
    const version = createHash('sha256').update(JSON.stringify(report)).digest('hex').slice(0, 16);
    const client = await pool.connect();
    let pending = false;
    try {
      await client.query('BEGIN');
      const inserted = await client.query(`insert into private.magma_publications(id,volcano_code,payload)
        values($1,$2,$3) on conflict(id) do nothing returning id`, [`${report.id}:${version}`, code, JSON.stringify(report)]);
      pending = inserted.rowCount === 1;
      const notifications = await client.query(`insert into public.magma_notifications(user_id,publication_id,volcano_code,headline,version)
        select user_id,$1,$2,$3,$4 from public.volcano_subscriptions where volcano_code=$2
        on conflict(user_id,publication_id,version) do nothing returning id`, [`${report.id}:${version}`, code, report.title, version]);
      notified += notifications.rowCount || 0;
      await client.query('COMMIT');
    } catch (error) { await client.query('ROLLBACK'); throw error; }
    finally { client.release(); }
    // At most one push attempt per version; the persistent inbox remains the source of delivery state.
    if (pending) await sendMagmaPush(code, `${report.id}:${version}`, report.title).catch(() => false);
    synced++;
  }
  return { synced, notified, stale: false };
}
