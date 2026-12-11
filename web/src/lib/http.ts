import { NextResponse } from 'next/server';
import { HttpError } from '@/lib/admin/session';

export function userPreflight() {
  return new NextResponse(null, { status: 204, headers: {
    'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization', 'Access-Control-Max-Age': '600',
  } });
}

export async function boundedJson(request: Request, limit = 20000) {
  const reader = request.body?.getReader();
  if (!reader) throw new HttpError(400, 'Isi permintaan tidak valid.');
  const chunks: Uint8Array[] = [];
  let size = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      size += value.byteLength;
      if (size > limit) { await reader.cancel(); throw new HttpError(413, 'Isi permintaan terlalu panjang.'); }
      chunks.push(value);
    }
  } finally { reader.releaseLock(); }
  try {
    const value = JSON.parse(Buffer.concat(chunks).toString('utf8'));
    if (!value || typeof value !== 'object' || Array.isArray(value)) throw new Error('Invalid object');
    return value;
  }
  catch { throw new HttpError(400, 'Isi permintaan tidak valid.'); }
}
