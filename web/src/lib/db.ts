import { Pool } from 'pg';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

declare global {
  var __dbPool: Pool | undefined;
}

let localPool: Pool | undefined;

function getPool(): Pool {
  const existing = global.__dbPool ?? localPool;
  if (existing) return existing;

  let connectionString = process.env.DATABASE_URL;
  if (!connectionString) throw new Error('DATABASE_URL belum dikonfigurasi.');

  // Supabase pooler on port 5432 is Session Mode (limited to 15 clients total).
  // In serverless environments (Vercel) and web dashboards, Transaction Mode
  // on port 6543 is required to avoid EMAXCONNSESSION errors.
  if (connectionString.includes('pooler.supabase.com:5432')) {
    connectionString = connectionString.replace(
      'pooler.supabase.com:5432',
      'pooler.supabase.com:6543',
    );
  }

  const created = new Pool({
    connectionString,
    max: process.env.NODE_ENV === 'production' ? 5 : 10,
    idleTimeoutMillis: 10000,
    connectionTimeoutMillis: 10000,
    ssl: process.env.DATABASE_SSL === 'false' && process.env.NODE_ENV !== 'production' ? false : {
      rejectUnauthorized: true,
      ca: process.env.DATABASE_SSL_CA?.replace(/\\n/g, '\n') ||
        (new URL(connectionString).hostname.endsWith('.supabase.com') ? readFileSync(join(process.cwd(), 'certs/supabase-root.crt'), 'utf8') : undefined),
    },
  });

  global.__dbPool = created;
  localPool = created;
  return created;
}

// Created on first use so a missing DATABASE_URL fails the request, not the build.
export const pool: Pool = new Proxy({} as Pool, {
  get(_target, prop) {
    const target = getPool();
    const value = Reflect.get(target, prop, target);
    return typeof value === 'function' ? value.bind(target) : value;
  },
});
