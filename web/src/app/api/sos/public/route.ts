import { boundedJson } from '@/lib/http';
import { userPreflight } from '@/lib/http';
import { NextResponse } from 'next/server';
import { pool } from '@/lib/db';
import { requireUser } from '@/lib/user-session';
import { writeAudit } from '@/lib/admin/audit';
import { errorResponse,HttpError,isUuid } from '@/lib/admin/session';

export async function GET(request:Request){
  try{
    await requireUser(request);
    const url=new URL(request.url);const lat=Number(url.searchParams.get('lat'));const lng=Number(url.searchParams.get('lng'));const radius=Number(url.searchParams.get('radius')||10000);
    if(!url.searchParams.has('lat')||!url.searchParams.has('lng')||!Number.isFinite(lat)||!Number.isFinite(lng)||Math.abs(lat)>90||Math.abs(lng)>180||!Number.isFinite(radius)||radius<1||radius>20000)throw new HttpError(400,'Koordinat dan radius 1-20000 meter wajib valid.');
    const result=await pool.query(`select s.id,s.mode,s.status,s.stage,s.created_at,
      st_y(s.approx_location::geometry) as lat,st_x(s.approx_location::geometry) as lng,
      st_distance(s.approx_location,st_setsrid(st_makepoint($1,$2),4326)::geography) as distance_m,
      'Warga meminta bantuan' as victim_name, null as note, true as is_approximate,
      (select count(*)::int from public.responder_claims rc where rc.sos_id=s.id and rc.status in ('ACCEPTED','EN_ROUTE','ARRIVED')) as responders_count
      from public.sos_events s where s.mode='PUBLIC' and s.status in ('ACTIVE','CLAIMED')
      and st_dwithin(s.approx_location,st_setsrid(st_makepoint($1,$2),4326)::geography,$3)
      order by distance_m limit 50`,[lng,lat,radius]);
    return NextResponse.json({success:true,data:result.rows},{headers:{'Cache-Control':'no-store','Access-Control-Allow-Origin':'*'}});
  }catch(error){return errorResponse(error,'Daftar SOS belum tersedia.');}
}

export async function POST(request:Request){
  let client;
  try{
    const user=await requireUser(request);const body=await boundedJson(request);
    if(!isUuid(body.sos_id)||!['EN_ROUTE','ARRIVED','RELEASED'].includes(body.status||'EN_ROUTE'))throw new HttpError(400,'Permintaan tidak valid.');
    const status=body.status||'EN_ROUTE';
    client=await pool.connect();await client.query('BEGIN');
    const row=(await client.query("select id,victim_id from public.sos_events where id=$1 and mode='PUBLIC' and status in ('ACTIVE','CLAIMED') for update",[body.sos_id])).rows[0];
    if(!row||row.victim_id===user.id)throw new HttpError(404,'Kasus publik tidak tersedia.');
    await client.query('select pg_advisory_xact_lock(hashtext($1))',[`wero:responder:${user.id}`]);
    const busy=await client.query(`select 1 from public.responder_claims rc
      join public.sos_events s on s.id=rc.sos_id where rc.responder_id=$1 and rc.sos_id<>$2
      and rc.status in ('OFFERED','ACCEPTED','EN_ROUTE','ARRIVED') and s.status in ('ACTIVE','CLAIMED') limit 1`,[user.id,body.sos_id]);
    if(busy.rows.length&&status!=='RELEASED')throw new HttpError(409,'Selesaikan tugas aktif sebelum mengambil kasus lain.');
    const claims=(await client.query("select responder_id,status from public.responder_claims where sos_id=$1 and status in ('OFFERED','ACCEPTED','EN_ROUTE','ARRIVED')",[body.sos_id])).rows;
    const own=claims.find(item=>item.responder_id===user.id);
    if(claims.length&&!own)throw new HttpError(409,'Kasus sudah ditangani relawan.');
    if(!own&&status!=='EN_ROUTE')throw new HttpError(409,'Ambil tugas terlebih dahulu.');
    if(own&&own.status!==status&&!((own.status==='EN_ROUTE'&&['ARRIVED','RELEASED'].includes(status))||(own.status==='ARRIVED'&&status==='RELEASED')))throw new HttpError(409,'Gunakan alur penugasan untuk menerima tawaran.');
    await client.query(`insert into public.responder_claims(sos_id,responder_id,status) values($1,$2,$3)
      on conflict(sos_id,responder_id) do update set status=excluded.status`,[body.sos_id,user.id,status]);
    await client.query("update public.sos_events set status=$2,stage_changed_at=now() where id=$1",[body.sos_id,status==='RELEASED'?'ACTIVE':'CLAIMED']);
    await writeAudit({actorId:user.id,action:'SOS_STATUS_CHANGED',targetType:'SOS',targetId:body.sos_id,metadata:{to:status}},client);
    await client.query('COMMIT');return NextResponse.json({success:true});
  }catch(error){if(client)await client.query('ROLLBACK').catch(()=>undefined);return errorResponse(error,'Status relawan belum diperbarui.');}
  finally{client?.release();}
}

export const OPTIONS = userPreflight;
