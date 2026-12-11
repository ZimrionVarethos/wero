create or replace function public.cancel_own_sos_event(p_sos_id uuid,p_reason text default null)
returns boolean language plpgsql security definer set search_path='' as $$
declare v_user uuid := (select auth.uid()); v_count integer;
begin
  if v_user is null then raise exception 'Authentication required' using errcode='42501'; end if;
  if length(coalesce(p_reason,''))>500 then raise exception 'Invalid reason' using errcode='22023'; end if;
  update public.sos_events set status='CANCELLED',resolved_at=now(),stage_changed_at=now()
    where id=p_sos_id and victim_id=v_user and status in ('ACTIVE','CLAIMED');
  get diagnostics v_count=row_count;
  if v_count=0 then return false; end if;
  insert into public.audit_logs(actor_id,action,target_type,target_id,metadata)
    values(v_user,'CANCEL_SOS','SOS',p_sos_id,jsonb_build_object('reason_provided',p_reason is not null));
  return true;
end;
$$;

create or replace function public.resolve_own_sos_event(p_sos_id uuid,p_resolution_note text default null)
returns boolean language plpgsql security definer set search_path='' as $$
declare v_user uuid := (select auth.uid()); v_case public.sos_events;
begin
  if v_user is null then raise exception 'Authentication required' using errcode='42501'; end if;
  if length(coalesce(p_resolution_note,''))>500 then raise exception 'Invalid note' using errcode='22023'; end if;
  select * into v_case from public.sos_events where id=p_sos_id and status in ('ACTIVE','CLAIMED') for update;
  if not found then return false; end if;
  if v_case.victim_id<>v_user and not exists(select 1 from public.responder_claims
    where sos_id=p_sos_id and responder_id=v_user and status='ARRIVED') then return false; end if;
  update public.sos_events set status='RESOLVED',resolved_at=now(),stage_changed_at=now() where id=p_sos_id;
  insert into public.audit_logs(actor_id,action,target_type,target_id,metadata)
    values(v_user,'RESOLVE_SOS','SOS',p_sos_id,jsonb_build_object('note_provided',p_resolution_note is not null));
  return true;
end;
$$;

create table if not exists private.request_limits (
  key text primary key,
  count integer not null,
  expires_at timestamptz not null
);
revoke all on private.request_limits from public,anon,authenticated;
create index if not exists audit_sos_view_recent on public.audit_logs(actor_id,target_id,occurred_at desc)
where action='SOS_VIEWED';

update public.disaster_events set is_published=false,
  headline=case when headline like '[Simulasi]%' then headline else '[Simulasi] '||headline end,
  source_payload=source_payload||'{"simulation":true}'::jsonb
where (source,source_event_id) in (('BMKG','gempa_20261014_01'),('BMKG','cuaca_20261014_02'),('BNPB','banjir_20261014_03'));
update public.evacuation_points set is_active=false,source='SIMULASI'
where verified_at is null and source is null and region_id is null
  and (name,address) in (
    ('GOR KONI Baleendah','Jl. Adipati Agung No. 12, Baleendah'),
    ('Puskesmas Dayeuhkolot 24 Jam','Jl. Raya Dayeuhkolot No. 88'),
    ('Lapang Abra Ciparay','Jl. Raya Laswi, Ciparay'),
    ('Stadion Si Jalak Harupat','Kutawaringin, Soreang'),
    ('RSUD Otto Iskandar Dinata','Jl. Gading Tutuka, Soreang'));

create table if not exists public.admin_jurisdictions (
  user_id uuid primary key references auth.users(id) on delete cascade,
  region_id uuid not null references public.regions(id),
  assigned_at timestamptz not null default now()
);

insert into public.admin_jurisdictions(user_id,region_id)
select p.id,p.region_id from public.profiles p
where p.region_id is not null and exists (
  select 1 from public.user_roles ur where ur.user_id=p.id and ur.role='GOVERNMENT_ADMIN'
) on conflict(user_id) do nothing;

alter table public.admin_jurisdictions enable row level security;
revoke all on public.admin_jurisdictions from public,anon,authenticated;
grant select on public.admin_jurisdictions to authenticated;
create policy admin_jurisdictions_read on public.admin_jurisdictions for select to authenticated
using (user_id=(select auth.uid()) or (select public.has_role('SUPER_ADMIN')));

drop policy if exists sos_events_read_authorized on public.sos_events;
create policy sos_events_read_authorized on public.sos_events for select to authenticated using (
  victim_id=(select auth.uid()) or (select public.has_role('SUPER_ADMIN'))
  or (select private.has_active_sos_claim(sos_events.id))
  or exists(select 1 from public.admin_jurisdictions coordinator
    join public.regions r on r.id=coordinator.region_id
    left join public.profiles victim on victim.id=sos_events.victim_id
    where coordinator.user_id=(select auth.uid()) and (select public.has_role('GOVERNMENT_ADMIN'))
    and ((r.boundary is not null and public.st_dwithin(sos_events.location,r.boundary,r.buffer_m::double precision))
      or (r.boundary is null and victim.region_id=coordinator.region_id)))
);

drop policy if exists audit_logs_read_admin on public.audit_logs;
create policy audit_logs_read_admin on public.audit_logs for select to authenticated using (
  (select public.has_role('SUPER_ADMIN'))
  or exists(select 1 from public.admin_jurisdictions coordinator
    join public.regions r on r.id=coordinator.region_id
    join public.sos_events s on s.id=audit_logs.target_id
    left join public.profiles victim on victim.id=s.victim_id
    where coordinator.user_id=(select auth.uid()) and (select public.has_role('GOVERNMENT_ADMIN'))
      and audit_logs.target_type='SOS'
      and ((r.boundary is not null and public.st_dwithin(s.location,r.boundary,r.buffer_m::double precision))
        or (r.boundary is null and victim.region_id=coordinator.region_id)))
);

drop policy if exists evacuation_points_admin_write on public.evacuation_points;
create policy evacuation_points_admin_insert on public.evacuation_points for insert to authenticated
with check ((select public.has_role('SUPER_ADMIN')) or (
  (select public.has_role('GOVERNMENT_ADMIN')) and region_id=(
    select j.region_id from public.admin_jurisdictions j where j.user_id=(select auth.uid()))));
create policy evacuation_points_admin_update on public.evacuation_points for update to authenticated
using ((select public.has_role('SUPER_ADMIN')) or (
  (select public.has_role('GOVERNMENT_ADMIN')) and region_id=(
    select j.region_id from public.admin_jurisdictions j where j.user_id=(select auth.uid()))))
with check ((select public.has_role('SUPER_ADMIN')) or (
  (select public.has_role('GOVERNMENT_ADMIN')) and region_id=(
    select j.region_id from public.admin_jurisdictions j where j.user_id=(select auth.uid()))));
create policy evacuation_points_admin_delete on public.evacuation_points for delete to authenticated
using ((select public.has_role('SUPER_ADMIN')) or (
  (select public.has_role('GOVERNMENT_ADMIN')) and region_id=(
    select j.region_id from public.admin_jurisdictions j where j.user_id=(select auth.uid()))));
