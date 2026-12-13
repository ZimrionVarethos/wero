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
const { publicQuake } = load('src/lib/public-quake.ts');
const quake = { Magnitude: '5.4', Wilayah: 'Wilayah SIMULASI', DateTime: '2026-12-13T01:00:00Z', Kedalaman: '10 km', Coordinates: '1.00,120.00', Potensi: 'Tidak berpotensi tsunami' };

test('earthquake display preserves source potential and separates stale status from ordinary cache', () => {
  const record = publicQuake({ success: true, cached: true, quake });
  assert.equal(record.potential, quake.Potensi);
  assert.equal(record.occurredAt, quake.DateTime);
  assert.equal(record.stale, false);
  assert.equal(publicQuake({ quake: { ...quake, isStale: true } }).stale, true);
  assert.equal(publicQuake({ quake, stale: true }).stale, true);
});

test('missing or malformed earthquake information never becomes a fabricated event', () => {
  assert.equal(publicQuake({ success: true, quake: null }), null);
  for (const value of [null, { success: false }, { quake: [] }, { quake: { Magnitude: 'not-a-number', Wilayah: 'SIMULASI' } }, { quake: { Magnitude: '5.4' } }]) {
    assert.throws(() => publicQuake(value));
  }
  const record = publicQuake({ quake: { ...quake, DateTime: 'invalid', Tanggal: '13 Des 2026', Jam: '08:00 WIB' } });
  assert.equal(record.occurredAt, null);
  assert.equal(record.sourceTime, '13 Des 2026, 08:00 WIB');
});

const navigation = { redirect(destination) { throw Object.assign(new Error('Redirect'), { destination }); } };
test('former learning pages redirect to About instead of rendering web lessons', () => {
  for (const [file, destination] of [['src/app/belajar/page.tsx', '/about'], ['src/app/belajar/[slug]/page.tsx', '/about#aplikasi-warga']]) {
    const page = load(file, { 'next/navigation': navigation }).default;
    assert.throws(() => page(), error => error.destination === destination);
  }
});

test('former monitor URL preserves a valid volcano selection without forwarding untrusted paths', async () => {
  const page = load('src/app/pantauan/page.tsx', { 'next/navigation': navigation }).default;
  for (const [gunung, destination] of [['mer', '/cek-update?gunung=MER'], ['../../admin', '/cek-update'], [undefined, '/cek-update']]) {
    await assert.rejects(page({ searchParams: Promise.resolve({ gunung }) }), error => error.destination === destination);
  }
});
