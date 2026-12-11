import { pool } from '@/lib/db';
import { sendFcmBroadcast } from '@/lib/fcm';
import { writeAudit } from '@/lib/admin/audit';
import { resolveBmkgSeverity } from './bmkg-severity';
export { resolveBmkgSeverity } from './bmkg-severity';
export async function syncBmkgToDatabase(
  quake: {
    Tanggal?: string;
    Jam?: string;
    DateTime?: string;
    Coordinates?: string;
    Magnitude?: string;
    Kedalaman?: string;
    Wilayah?: string;
    Potensi?: string;
    Dirasakan?: string;
    Shakemap?: string;
  },
  overrideSeverity?: string,
  actorId?: string,
  forcePush?: boolean,
) {
  const mag = parseFloat(quake.Magnitude || '0') || null;
  const depth = parseFloat((quake.Kedalaman || '').replace(/[^0-9.]/g, '')) || null;
  const potensi = quake.Potensi || 'Gempa bumi tektonik';
  const severity = overrideSeverity || resolveBmkgSeverity(quake.Magnitude || 0, potensi);
  const headline = `Gempa M ${quake.Magnitude || '0'} - ${quake.Wilayah || 'Wilayah Indonesia'}`;
  const isTsunami = (/\b(?:berpotensi|potensi)\s+tsunami\b/i.test(potensi) && !/\b(?:tidak|tak)\b/i.test(potensi));
  const disasterType = isTsunami ? 'TSUNAMI' : 'EARTHQUAKE';
  const sourceEventId = `BMKG-${quake.DateTime || `${quake.Tanggal}-${quake.Jam}`}`;

  // Check if this exact BMKG earthquake is already recorded in the database
  const existing = await pool.query<{ id: string; severity: string; source_payload: Record<string,unknown> }>(
    `select id, severity, source_payload from public.disaster_events
     where source = 'BMKG TEWS' and source_event_id = $1 limit 1`,
    [sourceEventId],
  );

  const isNewEvent = existing.rows.length === 0;
  const isSeverityEscalated = !isNewEvent && existing.rows[0].severity !== severity;

  // If this earthquake has already been ingested and pushed, and is NOT a manual admin broadcast or severity escalation, SKIP PUSH completely!
  if (!isNewEvent && !isSeverityEscalated && !forcePush && !actorId) {
    return {
      id: existing.rows[0].id,
      isNew: false,
      alreadyPushed: true,
      delivered: false,
      sourceEventId,
      severity,
      headline,
    };
  }

  const payload = {
    message: potensi,
    target_type: 'ALL',
    target_regions: ['Seluruh Wilayah Indonesia'],
    broadcasted_by: 'BMKG Indonesia (TEWS)',
    actor_id: actorId || null,
    coordinates: quake.Coordinates,
    shakemap: quake.Shakemap,
    dirasakan: quake.Dirasakan,
    bmkg_raw: quake,
  };

  const occurredAt = quake.DateTime ? new Date(quake.DateTime).toISOString() : new Date().toISOString();

  const { rows } = await pool.query<{ id: string }>(
    `insert into public.disaster_events
       (headline, disaster_type, severity, source, source_event_id, is_published,
        region_id, magnitude, depth_km, occurred_at, source_payload)
     values ($1, $2, $3, 'BMKG TEWS', $4, true, null, $5, $6, $7, $8)
     on conflict (source, source_event_id) do update
     set severity = excluded.severity,
         headline = excluded.headline,
         source_payload = public.disaster_events.source_payload || excluded.source_payload,
         updated_at = now()
     returning id`,
    [
      headline,
      disasterType,
      severity,
      sourceEventId,
      mag,
      depth,
      occurredAt,
      JSON.stringify(payload),
    ],
  );

  const eventId = rows[0]?.id;

  // Dispatch FCM push to mobile users only for new event, severity escalation, or manual push
  const fcm = await sendFcmBroadcast({
    headline,
    severity,
    targetType: 'ALL',
    targetRegions: ['Seluruh Wilayah Indonesia'],
    eventId,
  }).catch((err) => {
    console.error('[FCM] Error dispatching BMKG broadcast:', err);
    return { success: false };
  });

  const delivered = Boolean((fcm as { success?: boolean })?.success);

  if (eventId) {
    await pool.query(
      `update public.disaster_events set source_payload = source_payload || $2::jsonb where id = $1`,
      [eventId, JSON.stringify({ fcm: { delivered } })],
    );
  }

  if (actorId && eventId) {
    await writeAudit({
      actorId,
      action: 'ADMIN_BROADCAST',
      targetType: 'DISASTER_EVENT',
      targetId: eventId,
      metadata: {
        source: 'BMKG TEWS',
        severity,
        headline,
        magnitude: quake.Magnitude ?? null,
        push_delivered: delivered,
      },
    });
  }

  return {
    id: eventId,
    isNew: isNewEvent,
    alreadyPushed: false,
    delivered,
    sourceEventId,
    severity,
    headline,
  };
}

