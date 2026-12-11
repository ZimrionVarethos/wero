import { NextResponse } from 'next/server';
import { syncMagma } from '@/lib/magma/sync';
export const dynamic = 'force-dynamic';
export const maxDuration = 60;
export async function GET(request: Request) {
  if (!process.env.CRON_SECRET || request.headers.get('authorization') !== `Bearer ${process.env.CRON_SECRET}`) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  try { return NextResponse.json({ success: true, ...await syncMagma() }); }
  catch { return NextResponse.json({ success: false, error: 'Sinkronisasi MAGMA belum berhasil.' }, { status: 503 }); }
}
