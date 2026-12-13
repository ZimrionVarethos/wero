const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const Module=require('node:module');
const ts=require('typescript');
const mod=new Module('src/lib/public-map-config.ts',module);
mod._compile(ts.transpileModule(fs.readFileSync('src/lib/public-map-config.ts','utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS}}).outputText,'src/lib/public-map-config.ts');
const {publicMapConfig}=mod.exports;

test('mobile gets Mapbox when its public token exists without a provider flag',()=>{
 assert.deepEqual(publicMapConfig({NEXT_PUBLIC_MAPBOX_TOKEN:' pk.simulation-public '}),{mapProvider:'mapbox',mapboxToken:'pk.simulation-public'});
});
test('explicit OSM mode overrides a configured public token',()=>{
 assert.deepEqual(publicMapConfig({MAP_PROVIDER:'osm',NEXT_PUBLIC_MAPBOX_TOKEN:'pk.simulation-public'}),{mapProvider:'osm',mapboxToken:''});
});
test('missing and server-only tokens never enter public map configuration',()=>{
 for(const env of [{},{MAP_PROVIDER:'mapbox'},{MAP_PROVIDER:'mapbox',NEXT_PUBLIC_MAPBOX_TOKEN:'sk.simulation-server'},{MAPBOX_SECRET_TOKEN:'sk.simulation-server'}]){
  assert.deepEqual(publicMapConfig(env),{mapProvider:'osm',mapboxToken:''});
 }
});
