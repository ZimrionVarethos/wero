import 'server-only';
import { createHash } from 'node:crypto';
import type { PoolClient } from 'pg';
import { pool } from '@/lib/db';
import { MAGMA_SOURCE, MAGMA_DISCLAIMER, normalizeVolcanoes, normalizeReports, type MagmaEnvelope } from './types';

const BASE = 'https://vsi.esdm.go.id/data/api';
const TTL = 5 * 60_000;
export class MagmaError extends Error {
  constructor(public status: number, message: string, public retryAfter = 60) { super(message); }
}
type Stored = { payload: Record<string, unknown>; expires_at: Date; updated_at: Date };

async function read(client: PoolClient, key: string): Promise<Stored | undefined> {
  return (await client.query<Stored>('select payload, expires_at, updated_at from private.magma_state where key = $1', [key])).rows[0];
}
async function save(client: PoolClient, key: string, payload: unknown, expires: number) {
  await client.query(`insert into private.magma_state(key, payload, expires_at) values ($1,$2,$3)
    on conflict(key) do update set payload=excluded.payload, expires_at=excluded.expires_at, updated_at=now()`, [key, JSON.stringify(payload), new Date(expires)]);
}

async function accessToken(client: PoolClient): Promise<string> {
  await client.query("select pg_advisory_xact_lock(hashtext('wero:magma:authentication'))");
  const appId = process.env.MAGMA_APP_ID || process.env.App_ID;
  const secret = process.env.MAGMA_SECRET_KEY || process.env.Secret_Key;
  const identity = createHash('sha256').update(appId || 'configured-token').digest('hex');
  const key = `auth:${identity}`;
  const stored = await read(client, key);
  if (stored && stored.expires_at.getTime() > Date.now()) {
    if (typeof stored.payload.token === 'string') return stored.payload.token;
    throw new MagmaError(503, 'Autentikasi MAGMA sedang dibatasi. Token akan digunakan kembali setelah tersedia.', Math.ceil((stored.expires_at.getTime() - Date.now()) / 1000));
  }
  const importedToken = process.env.MAGMA_ACCESS_TOKEN;
  const importedExpiry = Date.parse(process.env.MAGMA_TOKEN_EXPIRES_AT || '');
  if (importedToken && importedExpiry > Date.now()) {
    await save(client, key, { token: importedToken }, importedExpiry);
    return importedToken;
  }
  if (!appId || !secret) throw new MagmaError(503, 'Akses MAGMA belum dikonfigurasi di server.');
  // Persist the cooldown even on timeout: never automatically repeat an uncertain login.
  await save(client, key, { loginAttempted: true }, Date.now() + 3600_000);
  const url = new URL(`${BASE}/login/stakeholder`);
  url.searchParams.set('app_id', appId);
  url.searchParams.set('secret_key', secret);
  let response: Response;
  try {
    response = await fetch(url, { method: 'POST', headers: { Accept: 'application/json' }, signal: AbortSignal.timeout(12_000), redirect: 'error', cache: 'no-store' });
  } catch { throw new MagmaError(503, 'Login MAGMA belum terkonfirmasi. Tidak mencoba login ulang selama satu jam.', 3600); }
  if (!response.ok) throw new MagmaError(503, 'Autentikasi MAGMA belum berhasil. Periksa konfigurasi atau masa berlaku akses.', 3600);
  const result = await response.json();
  const expiry = Date.parse(String(result.expired_at).slice(0, 10) + 'T00:00:00Z') + 86400_000;
  if (typeof result.token !== 'string' || !result.token || result.type !== 'Bearer' || !Number.isFinite(expiry) || expiry <= Date.now()) throw new MagmaError(503, 'Respons autentikasi MAGMA tidak sesuai.', 3600);
  await save(client, key, { token: result.token }, expiry);
  return result.token;
}

async function budget(client: PoolClient) {
  await client.query("select pg_advisory_xact_lock(hashtext('wero:magma:budget'))");
  const row = await read(client, 'budget');
  const now = Date.now();
  const minute = Math.floor(now / 60000);
  const day = new Date(now).toISOString().slice(0, 10);
  const old = row?.payload || {};
  const minuteCount = old.minute === minute ? Number(old.minuteCount) : 0;
  const dayCount = old.day === day ? Number(old.dayCount) : 0;
  if (minuteCount >= 55 || dayCount >= 4900) throw new MagmaError(429, 'Kuota MAGMA Wero sedang dibatasi.', minuteCount >= 55 ? 60 : 3600);
  await save(client, 'budget', { minute, day, minuteCount: minuteCount + 1, dayCount: dayCount + 1 }, now + 86400_000);
}

async function resource<T>(key: string, endpoint: string, normalize: (raw: unknown) => T): Promise<MagmaEnvelope<T>> {
  const client = await pool.connect();
  let stored: Stored | undefined;
  try {
    await client.query('BEGIN');
    await client.query('select pg_advisory_xact_lock(hashtext($1))', [`wero:magma:${key}`]);
    stored = await read(client, key);
    const envelope = (row: Stored, stale: boolean, cached: boolean): MagmaEnvelope<T> => ({ success: true, data: row.payload.data as T, source: MAGMA_SOURCE, disclaimer: MAGMA_DISCLAIMER, fetchedAt: row.updated_at.toISOString(), expiresAt: row.expires_at.toISOString(), stale, cached });
    if (stored && stored.expires_at.getTime() > Date.now()) {
      await client.query('COMMIT');
      return envelope(stored, false, true);
    }
    const cooldown = await read(client, `retry:${key}`);
    try {
      if (cooldown && cooldown.expires_at.getTime() > Date.now()) throw new MagmaError(503, 'Sinkronisasi MAGMA sedang menunggu percobaan berikutnya.');
      const token = await accessToken(client);
      await budget(client);
      const response = await fetch(`${BASE}/v2/${endpoint}`, { headers: { Accept: 'application/json', Authorization: `Bearer ${token}` }, signal: AbortSignal.timeout(12_000), redirect: 'error', cache: 'no-store' });
      if (!response.ok) throw new MagmaError(response.status === 429 ? 429 : 503, 'Data MAGMA belum dapat diperbarui.', Math.max(60, Math.min(86400, Number(response.headers.get('retry-after')) || 60)));
      const data = normalize(await response.json());
      await save(client, key, { data }, Date.now() + TTL);
      const fresh = (await read(client, key))!;
      await client.query('COMMIT');
      return envelope(fresh, false, false);
    } catch (error) {
      const failure = error instanceof MagmaError ? error : new MagmaError(503, 'Data MAGMA belum dapat diperbarui.');
      await save(client, `retry:${key}`, {}, Date.now() + failure.retryAfter * 1000);
      await client.query('COMMIT');
      if (stored) return envelope(stored, true, true);
      throw failure;
    }
  } catch (error) {
    await client.query('ROLLBACK').catch(() => undefined);
    throw error;
  } finally { client.release(); }
}

export function volcanoes() { return resource('volcanoes', 'volcano/list', normalizeVolcanoes); }
export async function reports(code: string) {
  if (!/^[A-Z0-9]{2,10}$/.test(code)) throw new MagmaError(400, 'Kode gunung tidak valid.');
  const catalog = await volcanoes();
  if (!catalog.data.some(item => item.code === code)) throw new MagmaError(404, 'Gunung tidak ditemukan di katalog MAGMA.');
  return resource(`reports:${code}`, `volcano/var/${code}?page=1`, raw => normalizeReports(raw, code));
}
