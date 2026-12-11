

insert into public.user_roles (user_id, role)
select u.id, 'SUPER_ADMIN'
from auth.users u
where u.email = 'GANTI_EMAIL_SUPER_ADMIN'
on conflict do nothing;

with target as (
  select u.id as user_id, r.id as region_id
  from auth.users u
  cross join public.regions r
  where u.email = 'GANTI_EMAIL_ADMIN_WILAYAH'
    and r.code = 'GANTI_KODE_WILAYAH'
)
, roles as (
  insert into public.user_roles (user_id, role)
  select user_id, 'GOVERNMENT_ADMIN' from target
  on conflict do nothing
)
insert into public.admin_jurisdictions (user_id, region_id)
select user_id, region_id from target
on conflict (user_id) do update set region_id = excluded.region_id, assigned_at = now();

insert into public.user_roles (user_id, role)
select u.id, 'COMMUNITY_MODERATOR'
from auth.users u
where u.email = 'GANTI_EMAIL_MODERATOR'
on conflict do nothing;

select u.email, ur.role, r.name as region
from public.user_roles ur
join auth.users u on u.id = ur.user_id
left join public.admin_jurisdictions j on j.user_id = ur.user_id
left join public.regions r on r.id = j.region_id
where ur.role in ('SUPER_ADMIN', 'GOVERNMENT_ADMIN', 'COMMUNITY_MODERATOR')
order by ur.role, u.email;
