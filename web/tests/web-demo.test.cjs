const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const Module = require('node:module');
const ts = require('typescript');

function load(file, stubs = {}) {
  const mod = new Module(file, module);
  mod.paths = module.paths;
  const original = mod.require.bind(mod);
  mod.require = id => Object.hasOwn(stubs, id) ? stubs[id] : original(id);
  mod._compile(ts.transpileModule(fs.readFileSync(file, 'utf8'), { compilerOptions: { module: ts.ModuleKind.CommonJS } }).outputText, file);
  return mod.exports;
}
const logic = load('src/lib/web-demo.ts');
const env = { WERO_WEB_DEMO_EMAIL: ' demo@example.test ', WERO_WEB_DEMO_PASSWORD: 'simulation-only-password' };
const resident = { confirmed: true, privileged: false, restricted: false };

test('demo disclosure is opt-in and requires a verified unrestricted resident account', async () => {
  let calls = 0;
  const lookup = async email => { calls++; assert.equal(email, 'demo@example.test'); return resident; };
  assert.equal(await logic.webDemoCredentials({}, lookup), null);
  assert.equal(await logic.webDemoCredentials({ ...env, WERO_WEB_DEMO_PASSWORD: '' }, lookup), null);
  assert.equal(calls, 0);
  assert.deepEqual(await logic.webDemoCredentials(env, lookup), { email: 'demo@example.test', password: env.WERO_WEB_DEMO_PASSWORD });
});

test('unverified, elevated, banned and deleted accounts never expose credentials', async () => {
  for (const account of [null, { ...resident, confirmed: false }, { ...resident, privileged: true }, { ...resident, restricted: true }]) {
    assert.equal(await logic.webDemoCredentials(env, async () => account), null);
  }
  let queried = false;
  assert.equal(await logic.webDemoCredentials({ ...env, ADMIN_EMAILS: 'DEMO@example.test,other@example.test' }, async () => { queried = true; return resident; }), null);
  assert.equal(queried, false);
});

test('demo endpoint refuses caching and uses a parameterized lookup without privileged role assumptions', async () => {
  const previous = { email: process.env.WERO_WEB_DEMO_EMAIL, password: process.env.WERO_WEB_DEMO_PASSWORD, admins: process.env.ADMIN_EMAILS };
  let unavailable = false;
  try {
    process.env.WERO_WEB_DEMO_EMAIL = env.WERO_WEB_DEMO_EMAIL;
    process.env.WERO_WEB_DEMO_PASSWORD = env.WERO_WEB_DEMO_PASSWORD;
    process.env.ADMIN_EMAILS = '';
    const route = load('src/app/api/demo/credentials/route.ts', {
      'next/server': { NextResponse: Response },
      '@/lib/web-demo': logic,
      '@/lib/db': { pool: { async query(sql, params) {
        assert.match(sql, /r\.role::text <> 'CITIZEN'/);
        assert.ok(!sql.includes('demo@example.test'));
        assert.deepEqual(params, ['demo@example.test']);
        if (unavailable) throw Error('SIMULATION database unavailable');
        return { rows: [resident] };
      } } },
    });
    const response = await route.GET();
    assert.equal(response.status, 200);
    assert.match(response.headers.get('cache-control'), /no-store/);
    assert.equal(response.headers.get('access-control-allow-origin'), null);
    assert.deepEqual((await response.json()).credentials, { email: 'demo@example.test', password: env.WERO_WEB_DEMO_PASSWORD });
    unavailable = true;
    const failed = await route.GET();
    assert.equal(failed.status, 503);
    assert.equal((await failed.json()).credentials, undefined);
  } finally {
    for (const [key, value] of [['WERO_WEB_DEMO_EMAIL', previous.email], ['WERO_WEB_DEMO_PASSWORD', previous.password], ['ADMIN_EMAILS', previous.admins]]) {
      if (value === undefined) delete process.env[key]; else process.env[key] = value;
    }
  }
});
