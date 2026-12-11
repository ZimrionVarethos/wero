const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const { Client } = require('pg');
const { loadEnvConfig } = require('@next/env');

const root = path.resolve(__dirname, '../..');
loadEnvConfig(path.join(root, 'web'));
const apply = process.argv.includes('--apply');
const files = [
  '20261211000100_magma_cache.sql',
  '20261211000200_sos_dispatch_security.sql',
  '20261211000300_authorization_boundaries.sql',
];

async function expectDenied(client, name, statement, expectedCode) {
  await client.query('SAVEPOINT validation_case');
  let code;
  try { await client.query(statement); }
  catch (error) { code = error.code; }
  await client.query('ROLLBACK TO SAVEPOINT validation_case');
  await client.query('RELEASE SAVEPOINT validation_case');
  if (code !== expectedCode) throw new Error(`${name}: expected ${expectedCode}, received ${code || 'success'}`);
  return name;
}

async function main() {
  if (!process.env.DATABASE_URL) throw new Error('DATABASE_URL is missing');
  const ca = process.env.DATABASE_SSL_CA?.replace(/\\n/g, '\n') || fs.readFileSync(path.join(root, 'web/certs/supabase-root.crt'), 'utf8');
  const client = new Client({ connectionString: process.env.DATABASE_URL, ssl: { rejectUnauthorized: true, ca }, connectionTimeoutMillis: 10000 });
  await client.connect();
  try {
    await client.query('BEGIN');
    await client.query("set local lock_timeout='3s'");
    await client.query("set local statement_timeout='30s'");
    await client.query("select pg_advisory_xact_lock(hashtext('wero:magma:migrations'))");
    const prior = (await client.query(`select to_regclass('private.magma_state') is not null as magma,
      exists(select 1 from information_schema.columns where table_schema='public' and table_name='sos_events' and column_name='client_request_id') as sos,
      to_regclass('public.admin_jurisdictions') is not null as boundaries`)).rows[0];
    const snapshot = {
      capturedAt: new Date().toISOString(),
      functions: (await client.query(`select p.oid::regprocedure::text as signature,pg_get_functiondef(p.oid) as definition
        from pg_proc p join pg_namespace n on n.oid=p.pronamespace
        where (n.nspname='public' and p.proname in ('trigger_sos_event','cancel_own_sos_event','resolve_own_sos_event')) or (n.nspname='private' and p.proname='has_active_sos_claim')`)).rows,
      policies: (await client.query("select schemaname,tablename,policyname,cmd,qual,with_check from pg_policies where schemaname='public' and tablename in ('sos_events','audit_logs','evacuation_points','admin_jurisdictions')")).rows,
      constraints: (await client.query("select conname,pg_get_constraintdef(oid) as definition from pg_constraint where conrelid='public.responder_claims'::regclass")).rows,
      storage: (await client.query("select id,file_size_limit,allowed_mime_types from storage.buckets where id='community-images'")).rows,
    };
    const snapshotDirectory = path.join(root, '.temp/migration-backups');
    fs.mkdirSync(snapshotDirectory, { recursive: true });
    fs.writeFileSync(path.join(snapshotDirectory, `before-${Date.now()}.json`), JSON.stringify(snapshot, null, 2), { mode: 0o600 });
    const applied = [];
    for (let i = 0; i < files.length; i++) {
      if ([prior.magma,prior.sos,prior.boundaries][i]) continue;
      await client.query(fs.readFileSync(path.join(root, 'supabase/migrations', files[i]), 'utf8'));
      applied.push(files[i]);
    }
    const checks = [];
    await client.query("select set_config('request.jwt.claim.sub','',true)");
    checks.push(await expectDenied(client, 'sos_requires_authentication', "select public.submit_sos(gen_random_uuid(),'PRIVATE',-7.5,110.4,10,'Simulasi validasi')", '42501'));
    const fakeUser = crypto.randomUUID();
    await client.query("select set_config('request.jwt.claim.sub',$1,true)", [fakeUser]);
    checks.push(await expectDenied(client, 'sos_rejects_invalid_coordinates', "select public.submit_sos(gen_random_uuid(),'PRIVATE',91,110.4,10,'Simulasi validasi')", '22023'));
    checks.push(await expectDenied(client, 'sos_rejects_overlong_notes', "select public.submit_sos(gen_random_uuid(),'PRIVATE',-7.5,110.4,10,repeat('x',501))", '22023'));
    await client.query('SAVEPOINT access_validation');
    await client.query('SET LOCAL ROLE authenticated');
    checks.push(await expectDenied(client, 'token_cache_is_private', 'select count(*) from private.magma_state', '42501'));
    checks.push(await expectDenied(client, 'rate_limit_storage_is_private', 'select count(*) from private.request_limits', '42501'));
    checks.push(await expectDenied(client, 'jurisdiction_cannot_be_self_assigned', `insert into public.admin_jurisdictions(user_id,region_id) values ('${fakeUser}','${crypto.randomUUID()}')`, '42501'));
    const notifications = (await client.query('select count(*)::int as count from public.magma_notifications')).rows[0].count;
    const privateCases = (await client.query("select count(*)::int as count from public.sos_events where mode='PRIVATE'")).rows[0].count;
    if (notifications !== 0 || privateCases !== 0) throw new Error('Unrelated user can read private records');
    checks.push('unrelated_user_cannot_read_private_notifications_or_sos');
    await client.query('ROLLBACK TO SAVEPOINT access_validation');
    await client.query('RELEASE SAVEPOINT access_validation');
    await client.query('SAVEPOINT authorization_fixtures');
    const coordinator = crypto.randomUUID(), victim = crypto.randomUUID(), firstRegion = crypto.randomUUID(), otherRegion = crypto.randomUUID();
    await client.query("insert into public.regions(id,name,level) values($1,'Simulasi Wewenang A','CITY'),($2,'Simulasi Wewenang B','CITY')",[firstRegion,otherRegion]);
    await client.query('insert into auth.users(id) values($1),($2)',[coordinator,victim]);
    await client.query("insert into public.user_roles(user_id,role) values($1,'GOVERNMENT_ADMIN')",[coordinator]);
    await client.query('insert into public.admin_jurisdictions(user_id,region_id) values($1,$2)',[coordinator,firstRegion]);
    await client.query('update public.profiles set region_id=$1 where id=any($2::uuid[])',[otherRegion,[coordinator,victim]]);
    await client.query("select set_config('request.jwt.claim.sub',$1,true)",[victim]);
    const sample = (await client.query("select public.submit_sos(gen_random_uuid(),'PRIVATE',-7.5,110.4,10,'Simulasi audit, dibatalkan') as sample")).rows[0].sample;
    await client.query('SET LOCAL ROLE authenticated');
    const owned = await client.query('select id from public.sos_events where id=$1',[sample.id]);
    if (owned.rows.length!==1) throw new Error('Owner cannot access their own SOS');
    checks.push('sos_owner_retains_access');
    await client.query('RESET ROLE');
    await client.query("select set_config('request.jwt.claim.sub',$1,true)",[coordinator]);
    await client.query('SET LOCAL ROLE authenticated');
    const unauthorized = await client.query('select id from public.sos_events where id=$1',[sample.id]);
    if (unauthorized.rows.length) throw new Error('Editable profile changed the coordinator jurisdiction');
    checks.push('profile_region_changes_do_not_grant_sos_access');
    await client.query('RESET ROLE');
    await client.query("insert into public.responder_claims(sos_id,responder_id,status) values($1,$2,'OFFERED')",[sample.id,coordinator]);
    await client.query('SET LOCAL ROLE authenticated');
    const offered = (await client.query('select public.resolve_own_sos_event($1,null) as resolved',[sample.id])).rows[0].resolved;
    if (offered) throw new Error('Unaccepted offer can resolve an SOS');
    checks.push('unaccepted_offer_cannot_resolve_sos');
    await client.query('RESET ROLE');
    await client.query("update public.responder_claims set status='ARRIVED' where sos_id=$1 and responder_id=$2",[sample.id,coordinator]);
    await client.query('SET LOCAL ROLE authenticated');
    const arrived = (await client.query('select public.resolve_own_sos_event($1,null) as resolved',[sample.id])).rows[0].resolved;
    if (!arrived) throw new Error('Arrived responder cannot resolve an SOS');
    checks.push('arrived_responder_can_resolve_sos');
    await client.query('ROLLBACK TO SAVEPOINT authorization_fixtures');
    await client.query('RELEASE SAVEPOINT authorization_fixtures');
    await client.query(apply ? 'COMMIT' : 'ROLLBACK');
    const report = { checkedAt: new Date().toISOString(), mode: apply ? 'applied' : 'dry-run-rolled-back', migrations: applied, checks, applicationRecordsCreated: 0, credentialsPrinted: false };
    fs.mkdirSync(path.join(root, 'docs/security'), { recursive: true });
    fs.writeFileSync(path.join(root, 'docs/security', apply ? 'migration-apply.json' : 'migration-validation.json'), JSON.stringify(report, null, 2) + '\n');
    console.log(JSON.stringify(report));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => undefined);
    console.error(JSON.stringify({ error: 'Migration validation failed and was rolled back', code: error.code, type: error.name, validation: error.code ? undefined : error.message }));
    process.exitCode = 1;
  } finally { await client.end(); }
}
main().catch(error => { console.error(JSON.stringify({ error: 'Migration connection failed', code: error.code, type: error.name })); process.exitCode = 1; });
