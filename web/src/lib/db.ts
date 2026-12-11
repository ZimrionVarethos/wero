import { Pool } from 'pg';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { DatabaseSetupError, parseDatabaseUrl } from './database-errors';

declare global {
  var __dbPool: Pool | undefined;
}

let localPool: Pool | undefined;

function getPool(): Pool {
  const existing = global.__dbPool ?? localPool;
  if (existing) return existing;

  let connectionString = process.env.DATABASE_URL;
  if (!connectionString) throw new DatabaseSetupError('DATABASE_NOT_CONFIGURED', 'DATABASE_URL belum dikonfigurasi pada environment server deployment ini.');

  if (connectionString.includes('pooler.supabase.com:5432')) {
    connectionString = connectionString.replace(
      'pooler.supabase.com:5432',
      'pooler.supabase.com:6543',
    );
  }

  const databaseUrl = parseDatabaseUrl(connectionString);
  for (const option of ['sslmode', 'sslcert', 'sslkey', 'sslrootcert', 'sslpassword']) databaseUrl.searchParams.delete(option);
  let certificateAuthority = process.env.DATABASE_SSL_CA?.replace(/\\n/g, '\n');
  if (!certificateAuthority && databaseUrl.hostname.endsWith('.supabase.com')) {
    try {
      certificateAuthority = readFileSync(join(process.cwd(), 'certs/supabase-root.crt'), 'utf8');
    } catch {
      throw new DatabaseSetupError('DATABASE_CA_MISSING', 'Sertifikat CA database belum tersedia pada deployment server.');
    }
  }

  const created = new Pool({
    connectionString: databaseUrl.toString(),
    max: process.env.NODE_ENV === 'production' ? 5 : 10,
    idleTimeoutMillis: 10000,
    connectionTimeoutMillis: 10000,
    statement_timeout: 30000,
    idle_in_transaction_session_timeout: 15000,
    ssl: process.env.DATABASE_SSL === 'false' && process.env.NODE_ENV !== 'production' && ['localhost','127.0.0.1','[::1]'].includes(databaseUrl.hostname) ? false : {
      rejectUnauthorized: true,
      ca: certificateAuthority,
    },
  });

  global.__dbPool = created;
  localPool = created;
  return created;
}

export const pool: Pool = new Proxy({} as Pool, {
  get(_target, prop) {
    const target = getPool();
    const value = Reflect.get(target, prop, target);
    return typeof value === 'function' ? value.bind(target) : value;
  },
});
