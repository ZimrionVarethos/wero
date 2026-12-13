export interface PublicQuake {
  magnitude: string;
  depth: string;
  region: string;
  coordinates: string;
  occurredAt: string | null;
  sourceTime: string;
  potential: string;
  felt: string;
  stale: boolean;
}

export function publicQuake(value: unknown): PublicQuake | null {
  if (!value || typeof value !== 'object') throw Error('Invalid earthquake response');
  const response = value as Record<string, unknown>;
  if (response.success === false) throw Error('Earthquake source unavailable');
  if (response.quake == null) return null;
  if (typeof response.quake !== 'object' || Array.isArray(response.quake)) throw Error('Invalid earthquake record');
  const quake = response.quake as Record<string, unknown>;
  const text = (key: string) => typeof quake[key] === 'string' ? (quake[key] as string).trim().slice(0, 1000) : '';
  const magnitude = text('Magnitude');
  if (!magnitude || !Number.isFinite(Number(magnitude.replace(',', '.'))) || !text('Wilayah')) throw Error('Incomplete earthquake record');
  const time = text('DateTime');
  return {
    magnitude,
    depth: text('Kedalaman'),
    region: text('Wilayah'),
    coordinates: text('Coordinates'),
    occurredAt: time && Number.isFinite(Date.parse(time)) ? time : null,
    sourceTime: [text('Tanggal'), text('Jam')].filter(Boolean).join(', '),
    potential: text('Potensi'),
    felt: text('Dirasakan'),
    stale: quake.isStale === true || response.stale === true,
  };
}
