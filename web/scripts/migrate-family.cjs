const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const { Client } = require('pg');
const { loadEnvConfig } = require('@next/env');

const root = path.resolve(__dirname, '../..');
loadEnvConfig(path.join(root, 'web'));
const apply = process.argv.includes('--apply');

async function denied(client, statement, values) {
  await client.query('SAVEPOINT denied_case');
  let code;
  try { await client.query(statement, values); } catch (error) { code = error.code; }
  await client.query('ROLLBACK TO SAVEPOINT denied_case');
  await client.query('RELEASE SAVEPOINT denied_case');
  if (code !== '42501') throw Error('Expected permission denial');
}

async function main() {
  if (!process.env.DATABASE_URL) throw Error('Database configuration missing');
  const url = new URL(process.env.DATABASE_URL);
  for (const key of ['sslmode', 'sslcert', 'sslkey', 'sslrootcert', 'sslpassword']) url.searchParams.delete(key);
  const ca = process.env.DATABASE_SSL_CA?.replace(/\\n/g, '\n') || fs.readFileSync(path.join(root, 'web/certs/supabase-root.crt'), 'utf8');
  const client = new Client({ connectionString: url.toString(), ssl: { rejectUnauthorized: true, ca }, connectionTimeoutMillis: 10000 });
  const checks = [];
  try {
    await client.connect();
    await client.query('BEGIN');
    await client.query("set local lock_timeout='3s'");
    await client.query("set local statement_timeout='20s'");
    await client.query("select pg_advisory_xact_lock(hashtext('wero:family:migrations'))");
    const names = ['emergency_contacts', 'family_checkins'];
    const policies = (await client.query('select tablename,policyname,roles,cmd,qual,with_check from pg_policies where schemaname=$1 and tablename=any($2::text[])', ['public', names])).rows;
    const grants = (await client.query('select table_name,grantee,privilege_type from information_schema.role_table_grants where table_schema=$1 and table_name=any($2::text[])', ['public', names])).rows;
    const routines = (await client.query("select p.proname,p.prosecdef from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.prokind='f' and (p.prosrc ilike '%family_checkins%' or p.prosrc ilike '%emergency_contacts%')")).rows;
    const backup = path.join(root, '.temp/migration-backups');
    fs.mkdirSync(backup, { recursive: true });
    fs.writeFileSync(path.join(backup, `family-${Date.now()}.json`), JSON.stringify({ policies, grants, routines }, null, 2));
    await client.query(fs.readFileSync(path.join(root, 'supabase/migrations/20261213000100_family_privacy.sql'), 'utf8'));
    await client.query('SAVEPOINT family_fixtures');
    const owner = crypto.randomUUID(), other = crypto.randomUUID();
    await client.query('insert into auth.users(id) values($1),($2)', [owner, other]);
    for (const table of names) {
      const first = crypto.randomUUID(), second = crypto.randomUUID();
      const insert = table === 'emergency_contacts'
        ? `insert into public.${table}(id,user_id,name,phone_number,relationship) values($1,$2,'SIMULASI VALIDASI','+620000000000','Uji')`
        : `insert into public.${table}(id,user_id,user_name,status,note) values($1,$2,'SIMULASI VALIDASI','SAFE','Fixture sementara')`;
      await client.query("select set_config('request.jwt.claim.sub',$1,true)", [owner]);
      await client.query('SET LOCAL ROLE authenticated');
      await client.query(insert, [first, owner]);
      const own = await client.query(`select id from public.${table} where id=$1`, [first]);
      if (own.rowCount !== 1) throw Error('Owner cannot read own fixture');
      const retry = await client.query(`${insert} on conflict(id) do nothing returning id`, [first, owner]);
      if (retry.rowCount !== 0) throw Error('Retry inserted a second fixture');
      checks.push(`${table}:duplicate_request_keeps_existing_row`);
      await denied(client, `update public.${table} set user_id=$1 where id=$2`, [other, first]);
      checks.push(`${table}:owner_create_read_and_no_owner_transfer`);
      await client.query('RESET ROLE');
      await client.query("select set_config('request.jwt.claim.sub',$1,true)", [other]);
      await client.query('SET LOCAL ROLE authenticated');
      if ((await client.query(`select id from public.${table} where id=$1`, [first])).rowCount !== 0) throw Error('Cross-account read allowed');
      if ((await client.query(`update public.${table} set user_id=user_id where id=$1 returning id`, [first])).rowCount !== 0) throw Error('Cross-account update allowed');
      if ((await client.query(`delete from public.${table} where id=$1 returning id`, [first])).rowCount !== 0) throw Error('Cross-account delete allowed');
      await denied(client, insert, [second, owner]);
      await client.query(insert, [second, other]);
      checks.push(`${table}:other_account_cannot_read_change_delete_or_forge_owner`);
      await client.query('RESET ROLE');
      await client.query("select set_config('request.jwt.claim.sub','',true)");
      await client.query('SET LOCAL ROLE anon');
      await denied(client, `select id from public.${table} where id=$1`, [first]);
      await denied(client, insert, [crypto.randomUUID(), owner]);
      checks.push(`${table}:anonymous_read_write_denied`);
      await client.query('RESET ROLE');
      await client.query("select set_config('request.jwt.claim.sub',$1,true)", [owner]);
      await client.query('SET LOCAL ROLE authenticated');
      const updated = await client.query(`update public.${table} set user_id=user_id where id=$1 returning id`, [first]);
      const removed = await client.query(`delete from public.${table} where id=$1 returning id`, [first]);
      if (updated.rowCount !== 1 || removed.rowCount !== 1) throw Error('Owner CRUD broken');
      checks.push(`${table}:owner_update_delete_allowed`);
      await client.query('RESET ROLE');
    }
    await client.query('ROLLBACK TO SAVEPOINT family_fixtures');
    await client.query('RELEASE SAVEPOINT family_fixtures');
    await client.query(apply ? 'COMMIT' : 'ROLLBACK');
    const report = { checkedAt: new Date().toISOString(), mode: apply ? 'applied' : 'dry-run-rolled-back', migration: '20261213000100_family_privacy.sql', checks, relatedDatabaseRoutines: routines, fixtureRecordsPersisted: 0, existingFamilyRecordsRead: 0, credentialsPrinted: false };
    fs.mkdirSync(path.join(root, 'docs/security'), { recursive: true });
    fs.writeFileSync(path.join(root, 'docs/security', apply ? 'family-migration-apply.json' : 'family-migration-validation.json'), JSON.stringify(report, null, 2) + '\n');
    console.log(JSON.stringify(report));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => undefined);
    console.error(JSON.stringify({ error: 'Family migration rolled back', type: error.name, code: error.code || null }));
    process.exitCode = 1;
  } finally { await client.end(); }
}

main().catch(error => { console.error(JSON.stringify({ error: 'Family migration failed', type: error.name, code: error.code || null })); process.exitCode = 1; });
