import { NextResponse } from 'next/server';
import { volcanoes, MagmaError } from '@/lib/magma/client';

export const dynamic = 'force-dynamic';
export async function GET() {
  try { return NextResponse.json(await volcanoes(), { headers: { 'Cache-Control': 'no-store', 'Access-Control-Allow-Origin': '*' } }); }
  catch (error) {
    const failure = error instanceof MagmaError ? error : new MagmaError(503, 'Layanan MAGMA belum tersedia. Periksa konfigurasi dan migrasi server.');
    return NextResponse.json({ success: false, error: failure.message }, { status: failure.status, headers: { 'Retry-After': String(failure.retryAfter), 'Access-Control-Allow-Origin': '*' } });
  }
}
