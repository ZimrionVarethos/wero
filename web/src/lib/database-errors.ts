export class DatabaseSetupError extends Error {
  constructor(public readonly code: string, message: string) {
    super(message);
    this.name = 'DatabaseSetupError';
  }
}

export function parseDatabaseUrl(value: string): URL {
  try {
    const url = new URL(value);
    if ((url.protocol !== 'postgres:' && url.protocol !== 'postgresql:') || !url.hostname) throw new Error('Invalid database protocol');
    return url;
  } catch {
    throw new DatabaseSetupError('DATABASE_URL_INVALID', 'DATABASE_URL harus berupa koneksi PostgreSQL (postgresql://), bukan URL HTTPS Supabase.');
  }
}

export function databaseFailure(error: unknown): { code: string; message: string; status: number } | null {
  if (error instanceof DatabaseSetupError) {
    return { code: error.code, message: error.message, status: 503 };
  }
  const code = error && typeof error === 'object' && 'code' in error ? error.code : undefined;
  if (['42P01', '42703', '42883'].includes(String(code))) {
    return { code: 'DATABASE_MIGRATION_REQUIRED', message: 'Skema database belum sesuai aplikasi. Terapkan migrasi terbaru.', status: 503 };
  }
  if (code === '28P01' || code === '28000') {
    return { code: 'DATABASE_AUTH_FAILED', message: 'Koneksi database server ditolak. Periksa DATABASE_URL di environment deployment.', status: 503 };
  }
  if (['SELF_SIGNED_CERT_IN_CHAIN', 'UNABLE_TO_VERIFY_LEAF_SIGNATURE', 'CERT_HAS_EXPIRED', 'ERR_TLS_CERT_ALTNAME_INVALID'].includes(String(code))) {
    return { code: 'DATABASE_TLS_FAILED', message: 'Verifikasi sertifikat database gagal. Periksa konfigurasi CA server.', status: 503 };
  }
  if (['ECONNREFUSED', 'ENOTFOUND', 'ETIMEDOUT', 'EHOSTUNREACH', 'ECONNRESET'].includes(String(code))) {
    return { code: 'DATABASE_UNAVAILABLE', message: 'Database belum dapat dihubungi oleh server.', status: 503 };
  }
  return null;
}
