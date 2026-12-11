import 'server-only';

export const SOS_SCOPE_CTE = `
  with scope as (
    select r.boundary, r.buffer_m from public.regions r where r.id = $1::uuid
  )`;

export const SOS_SCOPE_JOIN = `
  left join public.profiles p on p.id = s.victim_id
  left join scope sc on true`;

export const SOS_SCOPE_WHERE = `(
    $1::uuid is null
    or (sc.boundary is not null and st_dwithin(s.location, sc.boundary, sc.buffer_m))
    or (sc.boundary is null and p.region_id = $1::uuid)
  )`;

export const SOS_INSIDE_REGION = `(
    case
      when $1::uuid is null then true
      when sc.boundary is not null then st_intersects(s.location, sc.boundary)
      else p.region_id = $1::uuid
    end
  )`;

export const EVAC_SCOPE_WHERE = `($1::uuid is null or e.region_id = $1::uuid)`;
