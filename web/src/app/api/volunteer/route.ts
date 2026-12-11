import { boundedJson } from '@/lib/http';
import { userPreflight } from '@/lib/http';
import { NextResponse } from 'next/server';
import { pool } from '@/lib/db';
import { requireUser } from '@/lib/user-session';
import { errorResponse,HttpError,isUuid } from '@/lib/admin/session';
import { canRespond } from '@/lib/sos-transitions';
import { writeAudit } from '@/lib/admin/audit';

export async function GET(request:Request){
  try{
    const user=await requireUser(request);
    const result=await pool.query(`select rc.sos_id,rc.status,s.note,s.stage_changed_at,
      st_y(s.location::geometry) as latitude,st_x(s.location::geometry) as longitude
      from public.responder_claims rc join public.sos_events s on s.id=rc.sos_id
      where rc.responder_id=$1 and rc.status in ('OFFERED','ACCEPTED','EN_ROUTE','ARRIVED') and s.status in ('ACTIVE','CLAIMED')`,[user.id]);
    for(const row of result.rows)await writeAudit({actorId:user.id,action:'SOS_VIEWED',targetType:'SOS',targetId:row.sos_id,metadata:{role:'assigned_responder'}});
    return NextResponse.json({success:true,data:result.rows},{headers:{'Cache-Control':'no-store','Access-Control-Allow-Origin':'*'}});
  }catch(error){return errorResponse(error,'Tugas belum tersedia.');}
}

export async function POST(request:Request){
  let client;
  try{
    const user=await requireUser(request);const body=await boundedJson(request);
    if(!isUuid(body.sos_id)||typeof body.status!=='string')throw new HttpError(400,'Permintaan tidak valid.');
    client=await pool.connect();await client.query('BEGIN');

    const active=await client.query("select id from public.sos_events where id=$1 and status in ('ACTIVE','CLAIMED') for update",[body.sos_id]);
    if(!active.rows[0])throw new HttpError(409,'Kasus sudah tidak aktif.');
    const current=await client.query('select status from public.responder_claims where sos_id=$1 and responder_id=$2 for update',[body.sos_id,user.id]);
    if(!current.rows[0])throw new HttpError(403,'Anda tidak ditugaskan pada kasus ini.');
    if(current.rows[0].status!==body.status&&!canRespond(current.rows[0].status,body.status))throw new HttpError(409,'Urutan status tidak valid.');
    await client.query('update public.responder_claims set status=$3 where sos_id=$1 and responder_id=$2',[body.sos_id,user.id,body.status]);
    if(['DECLINED','RELEASED'].includes(body.status))await client.query(`update public.sos_events set status='ACTIVE',stage_changed_at=now() where id=$1
      and not exists(select 1 from public.responder_claims where sos_id=$1 and status in ('OFFERED','ACCEPTED','EN_ROUTE','ARRIVED'))`,[body.sos_id]);
    else await client.query('update public.sos_events set stage_changed_at=now() where id=$1',[body.sos_id]);
    await writeAudit({actorId:user.id,action:'SOS_STATUS_CHANGED',targetType:'SOS',targetId:body.sos_id,metadata:{from:current.rows[0].status,to:body.status}},client);
    await client.query('COMMIT');return NextResponse.json({success:true});
  }catch(error){if(client)await client.query('ROLLBACK').catch(()=>undefined);return errorResponse(error,'Status tugas belum diperbarui.');}
  finally{client?.release();}
}

export const OPTIONS = userPreflight;
