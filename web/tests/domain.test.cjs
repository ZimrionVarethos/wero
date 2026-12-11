const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const Module = require('node:module');
const ts = require('typescript');
function load(file) {
  const compiled = ts.transpileModule(fs.readFileSync(file, 'utf8'), { compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022 } }).outputText;
  const mod = new Module(file, module); mod.paths = module.paths; mod._compile(compiled, file); return mod.exports;
}
const { normalizeVolcanoes, normalizeReports, officialUrl } = load('src/lib/magma/types.ts');
const { resolveBmkgSeverity } = load('src/lib/bmkg-severity.ts');
const { canRespond } = load('src/lib/sos-transitions.ts');
test('negative tsunami statements do not generate an AWAS alert', () => {
  assert.equal(resolveBmkgSeverity('4.8', 'Tidak berpotensi tsunami'), 'INFO');
  assert.equal(resolveBmkgSeverity('4.8', 'Berpotensi tsunami'), 'AWAS');
  assert.equal(resolveBmkgSeverity('5.6', 'Tidak berpotensi tsunami'), 'WASPADA');
});
test('official activity levels are kept and invalid levels are rejected', () => {
  const raw = { ga_code:'MRI', ga_nama_gapi:'Merapi', ga_lat_gapi:-7.5, ga_lon_gapi:110.4, ga_status:3 };
  assert.equal(normalizeVolcanoes([raw])[0].activityLabel,'Level III (Siaga)');
  assert.throws(()=>normalizeVolcanoes([{...raw,ga_status:0}]));
  assert.throws(()=>normalizeVolcanoes([{...raw,ga_lat_gapi:100}]));
});
test('recommendations and source publication date are preserved verbatim', () => {
  const recommendation='Ikuti rekomendasi sektor sumber.\nTidak diubah oleh Wero.';
  const data={data:[{gunung_api:{code:'MRI',nama:'Merapi',status:3},laporan_terakhir:{noticenumber:'202612110600',tanggal:'2026-12-11',rekomendasi:recommendation},share:{url:'https://magma.esdm.go.id/volcano/example'}}]};
  const report=normalizeReports(data,'MRI')[0];
  assert.equal(report.recommendation,recommendation);
  assert.equal(report.publishedAt,'2026-12-11');
  assert.throws(()=>normalizeReports(data,'SMR'));
});
test('source links cannot point to an attacker-controlled domain',()=>{
  assert.equal(officialUrl('https://esdm.go.id.attacker.example/a'),null);
  assert.equal(officialUrl('javascript:alert(1)'),null);
  assert.equal(officialUrl('https://user:pass@magma.esdm.go.id/a'),null);
});
test('acceptance and departure are separate transitions',()=>{
  assert.equal(canRespond('OFFERED','EN_ROUTE'),false);
  assert.equal(canRespond('OFFERED','ACCEPTED'),true);
  assert.equal(canRespond('ACCEPTED','EN_ROUTE'),true);
  assert.equal(canRespond('DECLINED','ARRIVED'),false);
});
