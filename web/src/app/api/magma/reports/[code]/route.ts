import { NextResponse } from 'next/server';
import { reports, MagmaError } from '@/lib/magma/client';

export const dynamic = 'force-dynamic';
export async function GET(_request: Request, { params }: { params: Promise<{ code: string }> }) {
  try { return NextResponse.json(await reports((await params).code), { headers: { 'Cache-Control': 'no-store', 'Access-Control-Allow-Origin': '*' } }); }
  catch (error) {
    const failure = error instanceof MagmaError ? error : new MagmaError(503, 'Laporan MAGMA belum tersedia.');
    return NextResponse.json({ success: false, error: failure.message }, { status: failure.status, headers: { 'Retry-After': String(failure.retryAfter), 'Access-Control-Allow-Origin': '*' } });
  }
}
