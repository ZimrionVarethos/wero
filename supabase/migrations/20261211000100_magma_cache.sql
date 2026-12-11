-- Backend-only cache. Never expose authentication state through the Data API.
create schema if not exists private;
create table if not exists private.magma_state (
  key text primary key,
  payload jsonb not null,
  expires_at timestamptz not null,
  updated_at timestamptz not null default now()
);
revoke all on private.magma_state from public, anon, authenticated;

create table if not exists public.volcano_subscriptions (
  user_id uuid primary key references auth.users(id) on delete cascade,
  volcano_code text not null check (volcano_code ~ '^[A-Z0-9]{2,10}$'),
  updated_at timestamptz not null default now()
);
alter table public.volcano_subscriptions enable row level security;
create policy volcano_subscription_own on public.volcano_subscriptions
  for all to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
grant select, insert, update, delete on public.volcano_subscriptions to authenticated;

create table if not exists private.magma_publications (
  id text primary key,
  volcano_code text not null,
  payload jsonb not null,
  created_at timestamptz not null default now()
);
create table if not exists public.magma_notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  publication_id text not null,
  volcano_code text not null,
  headline text not null,
  version text not null,
  created_at timestamptz not null default now(),
  unique(user_id, publication_id, version)
);
alter table public.magma_notifications enable row level security;
create policy magma_notifications_own on public.magma_notifications for select to authenticated using (user_id = (select auth.uid()));
grant select on public.magma_notifications to authenticated;
revoke all on private.magma_publications from public, anon, authenticated;
