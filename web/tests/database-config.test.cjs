const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const Module = require('node:module');
const ts = require('typescript');
const source = ts.transpileModule(fs.readFileSync('src/lib/database-errors.ts', 'utf8'), {
  compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022 },
}).outputText;
const compiled = new Module('database-errors.ts', module);
compiled._compile(source, 'database-errors.ts');
const { DatabaseSetupError, databaseFailure, parseDatabaseUrl } = compiled.exports;

test('an HTTPS Supabase project URL cannot be used as the database connection', () => {
  assert.throws(() => parseDatabaseUrl('https://example.supabase.co'), error => error.code === 'DATABASE_URL_INVALID');
  assert.throws(() => parseDatabaseUrl('not a database URL'), error => error.code === 'DATABASE_URL_INVALID');
  assert.equal(parseDatabaseUrl('postgresql://user:example-password@localhost:5432/database').protocol, 'postgresql:');
});

test('missing server database configuration is distinguishable from missing MAGMA credentials', () => {
  const failure = databaseFailure(new DatabaseSetupError('DATABASE_NOT_CONFIGURED', 'DATABASE_URL belum dikonfigurasi.'));
  assert.equal(failure.code, 'DATABASE_NOT_CONFIGURED');
  assert.equal(failure.status, 503);
});

test('database failures expose safe categories without raw connection details', () => {
  const authentication = databaseFailure({ code: '28P01', message: 'sensitive server details' });
  assert.equal(authentication.code, 'DATABASE_AUTH_FAILED');
  assert.equal(JSON.stringify(authentication).includes('sensitive server details'), false);
  assert.equal(databaseFailure({ code: '42P01' }).code, 'DATABASE_MIGRATION_REQUIRED');
  assert.equal(databaseFailure({ code: 'SELF_SIGNED_CERT_IN_CHAIN' }).code, 'DATABASE_TLS_FAILED');
  assert.equal(databaseFailure(new Error('unclassified internal details')), null);
});
