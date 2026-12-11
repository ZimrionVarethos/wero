const test=require('node:test');const assert=require('node:assert/strict');const fs=require('node:fs');const Module=require('node:module');const ts=require('typescript');const {NextResponse}=require('next/server');
class HttpError extends Error{constructor(status,message){super(message);this.status=status;}}
const errorResponse=(error,fallback)=>NextResponse.json({success:false,error:error instanceof HttpError?error.message:fallback},{status:error instanceof HttpError?error.status:500});
function route(file,stubs){const mod=new Module(file,module);mod.paths=module.paths;const original=mod.require.bind(mod);mod.require=id=>id==='@/lib/http'?route('src/lib/http.ts',{'@/lib/admin/session':session}):Object.hasOwn(stubs,id)?stubs[id]:original(id);mod._compile(ts.transpileModule(fs.readFileSync(file,'utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022}}).outputText,file);return mod.exports;}
const session={HttpError,errorResponse,isUuid:value=>typeof value==='string'&&/^[a-f0-9-]{36}$/i.test(value)};
test('public SOS actions reject unauthenticated callers before connecting to the database',async()=>{
  let connections=0;
  const api=route('src/app/api/sos/public/route.ts',{'@/lib/db':{pool:{connect:async()=>{connections++;}}},'@/lib/user-session':{requireUser:async()=>{throw new HttpError(401,'Login required');}},'@/lib/admin/session':session,'@/lib/admin/audit':{writeAudit:async()=>{}}});
  const response=await api.POST(new Request('https://local.test/api/sos/public',{method:'POST',body:'{}'}));
  assert.equal(response.status,401);assert.equal(connections,0);
});
test('public SOS list requires valid coordinates and a bounded radius',async()=>{
  let queries=0;
  const api=route('src/app/api/sos/public/route.ts',{'@/lib/db':{pool:{query:async()=>{queries++;}}},'@/lib/user-session':{requireUser:async()=>({id:'test-user'})},'@/lib/admin/session':session,'@/lib/admin/audit':{writeAudit:async()=>{}}});
  const response=await api.GET(new Request('https://local.test/api/sos/public?lat=91&lng=110&radius=99999999'));
  assert.equal(response.status,400);assert.equal(queries,0);
});
test('a user cannot update another responders assignment using a forged body ID',async()=>{
  let updates=0;
  const client={async query(sql){if(sql.startsWith('select id from public.sos_events'))return {rows:[{id:'case'}]};if(sql.startsWith('select status from'))return {rows:[]};if(sql.startsWith('update'))updates++;return {rows:[]};},release(){}};
  const api=route('src/app/api/volunteer/route.ts',{'@/lib/db':{pool:{connect:async()=>client}},'@/lib/user-session':{requireUser:async()=>({id:'authenticated-user'})},'@/lib/admin/session':session,'@/lib/admin/audit':{writeAudit:async()=>{}},'@/lib/sos-transitions':{canRespond:()=>true}});
  const response=await api.POST(new Request('https://local.test/api/volunteer',{method:'POST',body:JSON.stringify({sos_id:'11111111-1111-4111-8111-111111111111',responder_id:'forged-user',status:'EN_ROUTE'})}));
  assert.equal(response.status,403);assert.equal(updates,0);
});
