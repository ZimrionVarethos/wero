const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const Module=require('node:module');
const ts=require('typescript');
function compile(file,stubs={}){
  const source=ts.transpileModule(fs.readFileSync(file,'utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022}}).outputText;
  const mod=new Module(file,module);mod.paths=module.paths;const original=mod.require.bind(mod);mod.require=id=>Object.hasOwn(stubs,id)?stubs[id]:original(id);mod._compile(source,file);return mod.exports;
}
test('durable cache survives client recreation and stale fallback keeps the original update time',async()=>{
  const state=new Map();let fetches=0;let offline=false;
  const db={async query(sql,args=[]){
    if(sql.startsWith('select payload'))return {rows:state.has(args[0])?[state.get(args[0])]:[]};
    if(sql.startsWith('insert into private.magma_state')){
      const row={payload:JSON.parse(args[1]),expires_at:args[2],updated_at:new Date()};state.set(args[0],row);return {rows:[],rowCount:1};
    }
    return {rows:[]};
  },release(){}};
  const pool={connect:async()=>db};
  const shapes=compile('src/lib/magma/types.ts');
  const stubs={'server-only':{},'@/lib/db':{pool},'./types':shapes};
  const oldFetch=global.fetch;
  const oldToken=process.env.MAGMA_ACCESS_TOKEN;
  const oldExpiry=process.env.MAGMA_TOKEN_EXPIRES_AT;
  process.env.MAGMA_ACCESS_TOKEN='local-unit-test-token';
  process.env.MAGMA_TOKEN_EXPIRES_AT=new Date(Date.now()+86400000).toISOString();
  global.fetch=async()=>{
    fetches++;
    if(offline)throw Error('offline fixture');
    return new Response(JSON.stringify([{ga_code:'MRI',ga_nama_gapi:'Merapi',ga_status:3,ga_lat_gapi:-7.5,ga_lon_gapi:110.4}]),{status:200});
  };
  try{
    const first=await compile('src/lib/magma/client.ts',stubs).volcanoes();
    const second=await compile('src/lib/magma/client.ts',stubs).volcanoes();
    assert.equal(fetches,1);
    assert.equal(second.cached,true);
    assert.equal(second.fetchedAt,first.fetchedAt);
    state.get('volcanoes').expires_at=new Date(Date.now()-1);
    offline=true;
    const stale=await compile('src/lib/magma/client.ts',stubs).volcanoes();
    assert.equal(stale.stale,true);
    assert.equal(stale.fetchedAt,first.fetchedAt);
    await compile('src/lib/magma/client.ts',stubs).volcanoes();
    assert.equal(fetches,2,'cooldown prevents repeated failing requests');
    assert.equal(JSON.stringify(stale).includes('local-unit-test-token'),false);
  }finally{
    global.fetch=oldFetch;
    if(oldToken===undefined)delete process.env.MAGMA_ACCESS_TOKEN;else process.env.MAGMA_ACCESS_TOKEN=oldToken;
    if(oldExpiry===undefined)delete process.env.MAGMA_TOKEN_EXPIRES_AT;else process.env.MAGMA_TOKEN_EXPIRES_AT=oldExpiry;
  }
});
