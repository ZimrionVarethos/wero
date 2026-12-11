alter table public.sos_events add column if not exists client_request_id uuid;
create unique index if not exists sos_request_dedup on public.sos_events(victim_id, client_request_id);
alter table public.responder_claims drop constraint if exists responder_claims_status_check;
alter table public.responder_claims add constraint responder_claims_status_check check(status in ('OFFERED','ACCEPTED','EN_ROUTE','ARRIVED','RELEASED','DECLINED'));
-- Existing public cases may already have multiple responders. One primary assignee is
-- enforced for all new coordinator offers under the case row lock in the backend.

create or replace function private.has_active_sos_claim(p_sos_id uuid)
returns boolean language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.responder_claims where sos_id=p_sos_id
    and responder_id=(select auth.uid()) and status in ('OFFERED','ACCEPTED','EN_ROUTE','ARRIVED'));
$$;

create or replace function public.submit_sos(
  p_request_id uuid, p_mode text, p_latitude double precision, p_longitude double precision,
  p_accuracy_m real default 10, p_note text default null
) returns jsonb language plpgsql security definer set search_path='' as $$
declare v_user uuid := (select auth.uid()); v_row public.sos_events; v_location public.geography;
begin
  if v_user is null then raise exception 'Authentication required' using errcode='42501'; end if;
  if p_request_id is null or p_mode not in ('PUBLIC','PRIVATE') or p_mode is null
    or p_latitude is null or not(p_latitude between -90 and 90)
    or p_longitude is null or not(p_longitude between -180 and 180)
    or p_accuracy_m is null or not(p_accuracy_m between 0 and 10000)
    or length(coalesce(p_note,'')) > 500 then
    raise exception 'Invalid SOS input' using errcode='22023';
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext(v_user::text));
  select * into v_row from public.sos_events where victim_id=v_user and client_request_id=p_request_id;
  if found then return to_jsonb(v_row) - 'location' - 'approx_location'; end if;
  select * into v_row from public.sos_events where victim_id=v_user and status in ('ACTIVE','CLAIMED') order by created_at desc limit 1;
  if found then return to_jsonb(v_row) - 'location' - 'approx_location'; end if;
  v_location := public.st_setsrid(public.st_makepoint(p_longitude,p_latitude),4326)::public.geography;
  insert into public.sos_events(victim_id,client_request_id,mode,location,approx_location,accuracy_m,note,status)
    values(v_user,p_request_id,p_mode,v_location,
      public.st_snaptogrid(public.st_setsrid(public.st_makepoint(p_longitude,p_latitude),4326),0.01)::public.geography,
      p_accuracy_m,p_note,'ACTIVE') returning * into v_row;
  insert into public.audit_logs(actor_id,action,target_type,target_id,metadata)
    values(v_user,'TRIGGER_SOS','SOS',v_row.id,jsonb_build_object('mode',p_mode));
  return to_jsonb(v_row) - 'location' - 'approx_location';
end;
$$;
revoke all on function public.submit_sos(uuid,text,double precision,double precision,real,text) from public,anon;
grant execute on function public.submit_sos(uuid,text,double precision,double precision,real,text) to authenticated;

drop policy if exists sos_events_read_authorized on public.sos_events;
create policy sos_events_read_authorized on public.sos_events for select to authenticated using (
  victim_id=(select auth.uid()) or (select public.has_role('SUPER_ADMIN'))
  or (select private.has_active_sos_claim(sos_events.id))
  or exists(select 1 from public.profiles coordinator join public.regions r on r.id=coordinator.region_id
    left join public.profiles victim on victim.id=sos_events.victim_id
    where coordinator.id=(select auth.uid()) and (select public.has_role('GOVERNMENT_ADMIN'))
    and ((r.boundary is not null and public.st_dwithin(sos_events.location,r.boundary,r.buffer_m::double precision))
      or (r.boundary is null and victim.region_id=coordinator.region_id)))
);

-- Keep older installed clients on the same validation and serialization path.
create or replace function public.trigger_sos_event(p_mode text,p_latitude double precision,p_longitude double precision,p_accuracy_m real default 10,p_note text default null)
returns jsonb language sql security definer set search_path='' as $$
  select public.submit_sos(gen_random_uuid(),p_mode,p_latitude,p_longitude,p_accuracy_m,p_note);
$$;

-- Keep unvalidated map metadata out of the upload path.
update storage.buckets set file_size_limit=5242880, allowed_mime_types=array['image/jpeg','image/png','image/webp']
  where id='community-images';
