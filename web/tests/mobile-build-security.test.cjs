const test = require('node:test');
const assert = require('node:assert/strict');
const { mobileBuildConfig } = require('../scripts/mobile-build-config.cjs');
const { containsMapboxToken, inspectApk } = require('../scripts/artifact-security.cjs');

const env = { NEXT_PUBLIC_SUPABASE_URL: 'https://simulation.supabase.co', NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY: 'sb_publishable_simulation' };
const token = ['pk', 'synthetic_payload_for_security_test', 'synthetic_signature_for_security_test'].join('.');

test('mobile build only exports Supabase public configuration and backend URL', () => {
  const values = mobileBuildConfig({ ...env, NEXT_PUBLIC_MAPBOX_TOKEN: token, MAPBOX_TOKEN: token, MAGMA_SECRET_KEY: 'simulation-secret', DATABASE_URL: 'postgres://simulation' });
  assert.deepEqual(values, { SUPABASE_URL: env.NEXT_PUBLIC_SUPABASE_URL, SUPABASE_ANON_KEY: env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY, BACKEND_URL: 'https://wero-mu.vercel.app' });
  assert.equal(JSON.stringify(values).includes(token), false);
});

test('mobile rejects Supabase server keys and service-role JWTs', () => {
  const jwt = ['eyJsimulation', Buffer.from(JSON.stringify({ role: 'service_role' })).toString('base64url'), 'simulation'].join('.');
  for (const key of ['sb_secret_simulation', jwt]) {
    assert.throws(() => mobileBuildConfig({ ...env, NEXT_PUBLIC_SUPABASE_ANON_KEY: key }), /publishable or anon/);
  }
});

test('artifact scanner detects both Mapbox token types in compiled encodings', () => {
  for (const key of [token, token.replace(/^pk/, 'sk')]) {
    for (const encoding of ['utf8', 'utf16le']) {
      assert.equal(containsMapboxToken(Buffer.from('binary\0' + key + '\0', encoding)), true);
    }
  }
  assert.equal(containsMapboxToken(Buffer.from('pk.simulation-public')), false);
  assert.equal(containsMapboxToken(Buffer.from(token), { publicTokens: false }), false);
  assert.equal(containsMapboxToken(Buffer.from(token.replace(/^pk/, 'sk')), { publicTokens: false }), true);
});

test('APK scanner inspects compressed native libraries', () => {
  const name = Buffer.from('lib/arm64-v8a/libapp.so');
  const content = Buffer.from('binary\0' + token + '\0');
  const data = require('node:zlib').deflateRawSync(content);
  const local = Buffer.alloc(30);
  local.writeUInt32LE(0x04034b50); local.writeUInt16LE(8, 8); local.writeUInt16LE(name.length, 26);
  const central = Buffer.alloc(46);
  central.writeUInt32LE(0x02014b50); central.writeUInt16LE(8, 10); central.writeUInt32LE(data.length, 20); central.writeUInt16LE(name.length, 28);
  const end = Buffer.alloc(22);
  end.writeUInt32LE(0x06054b50); end.writeUInt16LE(1, 10); end.writeUInt32LE(local.length + name.length + data.length, 16);
  const findings = [];
  const count = inspectApk(Buffer.concat([local, name, data, central, name, end]), (bytes, file) => {
    if (containsMapboxToken(bytes)) findings.push(file);
  });
  assert.equal(count, 1);
  assert.deepEqual(findings, ['lib/arm64-v8a/libapp.so']);
});
