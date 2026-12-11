import { NextResponse } from 'next/server';
import { reports, MagmaError } from '@/lib/magma/client';
import { databaseFailure } from '@/lib/database-errors';

export const dynamic = 'force-dynamic';
export async function GET(_request: Request, { params }: { params: Promise<{ code: string }> }) {
  try { return NextResponse.json(await reports((await params).code), { headers: { 'Cache-Control': 'no-store', 'Access-Control-Allow-Origin': '*' } }); }
  catch (error) {
    const database = databaseFailure(error);
    if (database) return NextResponse.json({ success: false, error: database.message, code: database.code }, { status: database.status, headers: { 'Access-Control-Allow-Origin': '*', 'Retry-After': '60' } });
    const failure = error instanceof MagmaError ? error : new MagmaError(503, 'Laporan MAGMA belum tersedia.');
    return NextResponse.json({ success: false, error: failure.message }, { status: failure.status, headers: { 'Retry-After': String(failure.retryAfter), 'Access-Control-Allow-Origin': '*' } });
  }
}
