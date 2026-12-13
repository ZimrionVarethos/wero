create table if not exists public.emergency_contacts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  phone_number text not null,
  relationship text not null default 'Keluarga',
  is_trusted boolean not null default true,
  status text not null default 'UNKNOWN',
  status_note text,
  status_updated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.family_checkins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  user_name text not null,
  status text not null,
  note text,
  latitude double precision,
  longitude double precision,
  address text,
  created_at timestamptz not null default now()
);

alter table public.emergency_contacts enable row level security;
alter table public.family_checkins enable row level security;

do $family$
declare policy_record record;
begin
  for policy_record in
    select tablename, policyname from pg_policies
    where schemaname = 'public' and tablename in ('emergency_contacts', 'family_checkins')
  loop
    execute format('drop policy %I on public.%I', policy_record.policyname, policy_record.tablename);
  end loop;
end;
$family$;

revoke all privileges on public.emergency_contacts, public.family_checkins from public, anon, authenticated;
grant select, insert, update, delete on public.emergency_contacts, public.family_checkins to authenticated;

create policy emergency_contacts_owner on public.emergency_contacts
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy emergency_contacts_owner_guard on public.emergency_contacts
  as restrictive for all to public
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy family_checkins_owner on public.family_checkins
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy family_checkins_owner_guard on public.family_checkins
  as restrictive for all to public
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create index if not exists emergency_contacts_owner_created_idx
  on public.emergency_contacts (user_id, created_at desc);
create index if not exists family_checkins_owner_created_idx
  on public.family_checkins (user_id, created_at desc);
