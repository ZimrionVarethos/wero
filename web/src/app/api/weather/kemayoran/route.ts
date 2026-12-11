import { NextResponse } from 'next/server';

export async function GET() {
  try {
    const response = await fetch(
      'https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4=31.71.03.1001',
      { next: { revalidate: 600 }, signal: AbortSignal.timeout(6000) },
    );
    if (!response.ok) throw new Error('BMKG unavailable');
    return NextResponse.json(await response.json(), {
      headers: { 'Cache-Control': 'public, max-age=600' },
    });
  } catch {
    return NextResponse.json({ error: 'Prakiraan BMKG belum tersedia.' }, { status: 503 });
  }
}
