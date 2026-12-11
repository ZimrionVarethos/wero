import { NextRequest, NextResponse } from 'next/server';
import { syncBmkgToDatabase, resolveBmkgSeverity } from '@/lib/bmkg';


import { requireAdmin, errorResponse } from '@/lib/admin/session';

// Server-side in-memory cache for BMKG feeds
interface QuakePayload {Tanggal?:string;Jam?:string;DateTime?:string;Coordinates?:string;Magnitude?:string;Kedalaman?:string;Wilayah?:string;Potensi?:string;Dirasakan?:string;Shakemap?:string}
interface BmkgFeed {Infogempa?:{gempa?:QuakePayload}}
let cachedLatest: { data: BmkgFeed; timestamp: number } | null = null;
let cachedFelt: { data: BmkgFeed; timestamp: number } | null = null;

const CACHE_TTL_MS = 25000; // 25 seconds TTL

/**
 * Maps BMKG earthquake data to Wero 4-tier alert level:
 * - AWAS: M >= 7.0 or Tsunami potential (Ancaman sedang terjadi, segera bertindak)
 * - SIAGA: M >= 6.0 (Ancaman dekat, bersiap evakuasi)
 * - WASPADA: M >= 5.0 or felt quake (Potensi ancaman, pantau perkembangan)
 * - INFO: M < 5.0 (Informasi umum tanpa tindakan segera)
 */
export async function GET(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const type = searchParams.get('type') || 'latest';
    const autoSync = false;
    const now = Date.now();

    if (type === 'latest') {
      let json = cachedLatest && now - cachedLatest.timestamp < CACHE_TTL_MS ? cachedLatest.data : null;

      if (!json) {
        const res = await fetch('https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json', {
          headers: { 'User-Agent': 'Wero-Operations-Server/1.0' },
          next: { revalidate: 25 },
        });

        if (!res.ok) throw new Error(`BMKG server error: ${res.status}`);
        json = await res.json();
        cachedLatest = { data: json!, timestamp: now };
      }

      const quake = json?.Infogempa?.gempa;
      const severity = quake ? resolveBmkgSeverity(quake.Magnitude, quake.Potensi) : 'INFO';

      let syncResult = null;
      if (autoSync && quake) {
        try {
          syncResult = await syncBmkgToDatabase(quake);
        } catch (e) {
          console.warn('Auto-sync BMKG error:', e);
        }
      }

      return NextResponse.json({
        success: true,
        data: json,
        quake,
        severity,
        synced: Boolean(syncResult),
        event: syncResult,
      }, {
        headers: {
          'Access-Control-Allow-Origin': '*',
          'Cache-Control': 'public, max-age=25',
        },
      });
    }

    if (type === 'felt') {
      let json = cachedFelt && now - cachedFelt.timestamp < CACHE_TTL_MS ? cachedFelt.data : null;

      if (!json) {
        const res = await fetch('https://data.bmkg.go.id/DataMKG/TEWS/gempadirasakan.json', {
          headers: { 'User-Agent': 'Wero-Operations-Server/1.0' },
          next: { revalidate: 35 },
        });

        if (!res.ok) throw new Error(`BMKG server error: ${res.status}`);
        json = await res.json();
        cachedFelt = { data: json!, timestamp: now };
      }

      return NextResponse.json(json, {
        headers: {
          'Access-Control-Allow-Origin': '*',
          'Cache-Control': 'public, max-age=25',
        },
      });
    }

    return NextResponse.json(
      { error: 'Tipe BMKG tidak valid. Gunakan type=latest atau type=felt' },
      { status: 400, headers: { 'Access-Control-Allow-Origin': '*' } },
    );
  } catch (err: unknown) {
    console.error('BMKG proxy error:', err);
    if (cachedLatest?.data) {
      const quake = cachedLatest.data?.Infogempa?.gempa;
      return NextResponse.json({
        success: true,
        data: cachedLatest.data,
        quake: quake ? {...quake, isStale: true} : null,
        severity: quake ? resolveBmkgSeverity(quake.Magnitude, quake.Potensi) : 'INFO',
        cached: true,
      }, {
        headers: { 'Access-Control-Allow-Origin': '*' },
      });
    }
    return NextResponse.json(
      { error: 'Gagal mengambil data BMKG' },
      { status: 502, headers: { 'Access-Control-Allow-Origin': '*' } },
    );
  }
}

export async function POST() {
  try {
    const session = await requireAdmin();

    // Official-source broadcasts always fetch the source; caller data cannot impersonate BMKG.
    let quake;
    if (!quake) {
      const res = await fetch('https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json', {
        headers: { 'User-Agent': 'Wero-Operations-Server/1.0' },
      });
      if (!res.ok) throw new Error('Gagal mengambil data terkini dari server BMKG.');
      const json = await res.json();
      quake = json?.Infogempa?.gempa;
    }

    if (!quake) {
      return NextResponse.json(
        { success: false, error: 'Data gempa BMKG tidak ditemukan.' },
        { status: 400 },
      );
    }

    const result = await syncBmkgToDatabase(quake, undefined, session.userId, true);
    return NextResponse.json({ success: true, data: result });
  } catch (error) {
    return errorResponse(error, 'Gagal menyiarkan sinyal BMKG');
  }
}
