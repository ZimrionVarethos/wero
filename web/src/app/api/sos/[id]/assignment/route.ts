import { boundedJson } from '@/lib/http';
import { NextResponse } from 'next/server';
import { pool } from '@/lib/db';
import { errorResponse, HttpError, isUuid, regionScope, requireAdmin } from '@/lib/admin/session';
import { SOS_SCOPE_CTE, SOS_SCOPE_JOIN, SOS_SCOPE_WHERE } from '@/lib/admin/scope';
import { writeAudit } from '@/lib/admin/audit';
type Params = { params: Promise<{ id: string }> };

export async function GET(_request: Request, { params }: Params) {
  try {
    const session = await requireAdmin(); const scope = regionScope(session); const {id} = await params;
    if (!isUuid(id)) throw new HttpError(400,'ID tidak valid.');
    const match = await pool.query(`${SOS_SCOPE_CTE} select p.region_id from public.sos_events s ${SOS_SCOPE_JOIN} where s.id=$2 and ${SOS_SCOPE_WHERE}`, [scope,id]);
    if (!match.rows[0]) throw new HttpError(404,'Kasus tidak ditemukan di wilayah Anda.');
    const candidates = await pool.query(`select p.id, coalesce(p.display_name,'Relawan') as name from public.profiles p
      where ($1::uuid is null or p.region_id=$1) and p.id<>(select victim_id from public.sos_events where id=$2)
      and not exists(select 1 from public.responder_claims rc join public.sos_events active on active.id=rc.sos_id
        where rc.responder_id=p.id and rc.status in ('OFFERED','ACCEPTED','EN_ROUTE','ARRIVED') and active.status in ('ACTIVE','CLAIMED'))
      order by p.display_name limit 100`, [scope ?? match.rows[0].region_id,id]);
    return NextResponse.json({success:true,data:candidates.rows});
  } catch(error) { return errorResponse(error,'Daftar relawan belum tersedia.'); }
}

export async function POST(request: Request,{params}:Params) {
  let client;
  try {
    const session=await requireAdmin(); const scope=regionScope(session); const {id}=await params;
    const body=await boundedJson(request);
    if (!isUuid(id)||!isUuid(body.responder_id)) throw new HttpError(400,'ID tidak valid.');
    client=await pool.connect(); await client.query('BEGIN');
    const match=await client.query(`${SOS_SCOPE_CTE} select s.id,s.victim_id,p.region_id from public.sos_events s ${SOS_SCOPE_JOIN}
      where s.id=$2 and s.status in ('ACTIVE','CLAIMED') and ${SOS_SCOPE_WHERE} for update of s`,[scope,id]);
    if(!match.rows[0]) throw new HttpError(404,'Kasus tidak ditemukan di wilayah Anda.');
    const candidate=await client.query('select id from public.profiles where id=$1 and id<>$3 and ($2::uuid is null or region_id=$2)',[body.responder_id,scope ?? match.rows[0].region_id,match.rows[0].victim_id]);
    if(!candidate.rows[0])throw new HttpError(400,'Relawan tidak sesuai wilayah kasus.');
    await client.query('select pg_advisory_xact_lock(hashtext($1))', [`wero:responder:${body.responder_id}`]);
    const occupied=await client.query(`select rc.id from public.responder_claims rc join public.sos_events s on s.id=rc.sos_id
      where rc.responder_id=$1 and rc.status in ('OFFERED','ACCEPTED','EN_ROUTE','ARRIVED') and s.status in ('ACTIVE','CLAIMED')`,[body.responder_id]);
    if(occupied.rowCount)throw new HttpError(409,'Relawan masih memiliki tugas aktif. Kasus tetap menunggu.');
    const active=await client.query("select id from public.responder_claims where sos_id=$1 and status in ('OFFERED','ACCEPTED','EN_ROUTE','ARRIVED')",[id]);
    if(active.rowCount)throw new HttpError(409,'Kasus sudah memiliki penugasan aktif.');
    await client.query(`insert into public.responder_claims(sos_id,responder_id,status) values($1,$2,'OFFERED')
      on conflict(sos_id,responder_id) do update set status='OFFERED',claimed_at=now()`,[id,body.responder_id]);
    await client.query("update public.sos_events set status='CLAIMED',stage_changed_at=now() where id=$1",[id]);
    await writeAudit({actorId:session.userId,action:'SOS_STATUS_CHANGED',targetType:'SOS',targetId:id,metadata:{to:'OFFERED',responder_id:body.responder_id}},client);
    await client.query('COMMIT'); return NextResponse.json({success:true});
  }catch(error){if(client)await client.query('ROLLBACK').catch(()=>undefined);return errorResponse(error,'Penugasan belum berhasil.');}
  finally{client?.release();}
}
