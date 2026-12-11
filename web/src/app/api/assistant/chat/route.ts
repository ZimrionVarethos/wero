import { boundedJson } from '@/lib/http';
﻿import { NextRequest, NextResponse } from 'next/server';
import { requireUser } from '@/lib/user-session';
import { errorResponse, HttpError } from '@/lib/admin/session';
import { enforceRateLimit } from '@/lib/request-limits';

const headers = { 'Access-Control-Allow-Origin': '*', 'Cache-Control': 'no-store' };
const SYSTEM_INSTRUCTION = 'Anda adalah Tera, asisten edukasi kesiapsiagaan Wero. Jawab dalam Bahasa Indonesia. Jangan mengaku sebagai kanal resmi atau menggantikan petugas. Jangan mengarang status gunung, prediksi bencana, atau jalur aman. Arahkan pembaca ke Pantauan MAGMA untuk laporan resmi bertanggal dan ke Posko/SOS untuk bantuan. Jangan meminta lokasi, kredensial, atau identitas pribadi.';

export async function OPTIONS() {
  return new NextResponse(null, { status: 204, headers: { ...headers, 'Access-Control-Allow-Methods': 'POST, OPTIONS', 'Access-Control-Allow-Headers': 'Content-Type, Authorization' } });
}

export async function POST(req: NextRequest) {
  try {
    if (Number(req.headers.get('content-length')) > 20000) throw new HttpError(413, 'Pesan terlalu panjang.');
    const body = await boundedJson(req);
    const message = typeof body?.message === 'string' ? body.message.trim() : '';
    const previous = body?.previousMessages ?? [];
    if (!message || message.length > 1000 || !Array.isArray(previous) || previous.length > 6 || previous.some(m => !m || !['user','model','assistant'].includes(m.role) || typeof m.text !== 'string' || m.text.length > 2000)) throw new HttpError(400, 'Pesan atau riwayat tidak valid.');
    if (process.env.AI_PROVIDER !== 'gemini') return NextResponse.json({ success: true, text: 'Tera membantu menemukan informasi kesiapsiagaan. Untuk status dan rekomendasi terkini, buka Pantauan MAGMA dan periksa sumber serta tanggal laporan. Untuk kebutuhan bantuan, buka Posko dan SOS. Wero bukan kanal peringatan resmi PVMBG.', suggestedActions: [{label:'Pantauan MAGMA',route:'/magma',iconName:'menu_book'},{label:'Panduan tersimpan',route:'/guides',iconName:'menu_book'}] }, { headers });
    const user = await requireUser(req);
    await enforceRateLimit(user.id, 'assistant-minute', 6, 60);
    await enforceRateLimit(user.id, 'assistant-day', 100, 86400);
    await enforceRateLimit('all', 'assistant-total-day', 1000, 86400);
    const apiKey = process.env.GEMINI_API_KEY;
    const model = process.env.GEMINI_MODEL || 'gemini-flash-lite-latest';
    if (!apiKey || !/^[a-zA-Z0-9.-]{1,100}$/.test(model)) throw new HttpError(503, 'Layanan AI belum tersedia.');
    const contents = previous.map(m => ({ role: m.role === 'user' ? 'user' : 'model', parts: [{ text: m.text }] }));
    contents.push({ role: 'user', parts: [{ text: message }] });
    const response = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
      method: 'POST', headers: { 'Content-Type': 'application/json', 'x-goog-api-key': apiKey },
      body: JSON.stringify({ systemInstruction: { parts: [{ text: SYSTEM_INSTRUCTION }] }, contents, generationConfig: { maxOutputTokens: 1024 } }),
      signal: AbortSignal.timeout(15000), redirect: 'error', cache: 'no-store',
    });
    if (!response.ok) throw new HttpError(502, 'Layanan AI belum dapat menjawab. Coba lagi nanti.');
    const data = await response.json();
    const text = data.candidates?.[0]?.content?.parts?.[0]?.text;
    if (typeof text !== 'string' || !text.trim()) throw new HttpError(502, 'Jawaban AI belum tersedia.');
    return NextResponse.json({ success: true, text: text.trim(), suggestedActions: [{ label: 'Pantauan MAGMA', route: '/magma', iconName: 'menu_book' }] }, { headers });
  } catch (error) {
    const response = errorResponse(error, 'Layanan asisten belum tersedia.');
    for (const [key,value] of Object.entries(headers)) response.headers.set(key,value);
    return response;
  }
}
