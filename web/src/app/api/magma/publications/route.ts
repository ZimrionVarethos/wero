import { NextResponse } from 'next/server';
import { pool } from '@/lib/db';
export async function GET(request: Request) {
  const url = new URL(request.url);
  const id = url.searchParams.get('id') || '';
  if (!/^[A-Z0-9]{2,10}:[A-Za-z0-9-]{1,100}:[a-f0-9]{16}$/.test(id)) return NextResponse.json({ error: 'ID laporan tidak valid.' }, { status: 400 });
  try {
    const row = (await pool.query(`select payload, created_at from private.magma_publications where id=$1 order by created_at desc limit 1`, [id])).rows[0];
    if (!row) return NextResponse.json({ error: 'Arsip belum tersedia.' }, { status: 404, headers: { 'Access-Control-Allow-Origin': '*' } });
    return NextResponse.json({ success: true, data: [row.payload], source: 'MAGMA Indonesia, PVMBG', disclaimer: 'Wero bukan kanal peringatan resmi PVMBG.', fetchedAt: row.created_at, expiresAt: row.created_at, stale: true, cached: true }, { headers: { 'Access-Control-Allow-Origin': '*', 'Cache-Control': 'no-store' } });
  } catch { return NextResponse.json({ error: 'Arsip belum tersedia.' }, { status: 503, headers: { 'Access-Control-Allow-Origin': '*' } }); }
}
