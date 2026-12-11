export const MAGMA_SOURCE = 'MAGMA Indonesia, PVMBG';
export const MAGMA_DISCLAIMER = 'Wero bukan kanal peringatan resmi PVMBG.';
export const ACTIVITY_LABELS: Record<number, string> = {
  1: 'Level I (Normal)', 2: 'Level II (Waspada)', 3: 'Level III (Siaga)', 4: 'Level IV (Awas)',
};

export interface Volcano {
  code: string;
  name: string;
  province: string;
  regency: string;
  latitude: number;
  longitude: number;
  activityLevel: number;
  activityLabel: string;
  statusSince: string | null;
}

export interface VolcanoReport {
  id: string;
  volcanoCode: string;
  volcanoName: string;
  title: string;
  publishedAt: string;
  periodDescription: string;
  activityLevel: number;
  activityLabel: string;
  visual: string;
  recommendation: string;
  sourceUrl: string | null;
}

export interface MagmaEnvelope<T> {
  success: true;
  data: T;
  source: string;
  disclaimer: string;
  fetchedAt: string;
  expiresAt: string;
  stale: boolean;
  cached: boolean;
}

type JsonObject = Record<string, unknown>;
function object(value: unknown): JsonObject {
  if (!value || typeof value !== 'object' || Array.isArray(value)) throw new Error('Bentuk data MAGMA tidak sesuai.');
  return value as JsonObject;
}
function text(value: unknown): string { return typeof value === 'string' ? value : ''; }
function level(value: unknown): number {
  const parsed = Number(value);
  if (!Number.isInteger(parsed) || !ACTIVITY_LABELS[parsed]) throw new Error('Tingkat aktivitas MAGMA tidak valid.');
  return parsed;
}

export function normalizeVolcanoes(raw: unknown): Volcano[] {
  if (!Array.isArray(raw)) throw new Error('Daftar gunung MAGMA tidak sesuai.');
  return raw.map(value => {
    const item = object(value);
    const activityLevel = level(item.ga_status);
    const code = text(item.ga_code);
    const latitude = Number(item.ga_lat_gapi);
    const longitude = Number(item.ga_lon_gapi);
    if (item.ga_lat_gapi == null || item.ga_lon_gapi == null || item.ga_lat_gapi === '' || item.ga_lon_gapi === '' || !/^[A-Z0-9]{2,10}$/.test(code) || !text(item.ga_nama_gapi) || !Number.isFinite(latitude) || !Number.isFinite(longitude) || Math.abs(latitude) > 90 || Math.abs(longitude) > 180) {
      throw new Error('Identitas gunung MAGMA tidak valid.');
    }
    const since = item.since && typeof item.since === 'object' ? item.since as JsonObject : {};
    return { code, name: text(item.ga_nama_gapi), province: text(item.ga_prov_gapi), regency: text(item.ga_kab_gapi), latitude, longitude, activityLevel, activityLabel: ACTIVITY_LABELS[activityLevel], statusSince: text(since.date) || null };
  });
}

export function officialUrl(value: unknown): string | null {
  try {
    const url = new URL(text(value));
    return url.protocol === 'https:' && (url.hostname === 'esdm.go.id' || url.hostname.endsWith('.esdm.go.id')) && !url.username && !url.password && !url.port ? url.href : null;
  } catch { return null; }
}

export function normalizeReports(raw: unknown, code: string): VolcanoReport[] {
  const body = object(raw);
  if (!Array.isArray(body.data)) throw new Error('Laporan MAGMA tidak sesuai.');
  return body.data.map(value => {
    const item = object(value);
    const volcano = object(item.gunung_api);
    const report = object(item.laporan_terakhir);
    const activityLevel = level(volcano.status);
    const notice = text(report.noticenumber);
    const publishedAt = text(report.tanggal);
    if (text(volcano.code) !== code || !notice || !/^\d{4}-\d\d-\d\d/.test(publishedAt)) throw new Error('Identitas laporan MAGMA tidak sesuai.');
    const share = item.share && typeof item.share === 'object' ? item.share as JsonObject : {};
    const visual = report.visual && typeof report.visual === 'object' ? report.visual as JsonObject : {};
    return { id: `${code}:${notice}`, volcanoCode: code, volcanoName: text(volcano.nama), title: `Laporan aktivitas ${text(volcano.nama)}`, publishedAt, periodDescription: text(share.description), activityLevel, activityLabel: ACTIVITY_LABELS[activityLevel], visual: text(visual.deskripsi), recommendation: text(report.rekomendasi), sourceUrl: officialUrl(share.url) };
  });
}
