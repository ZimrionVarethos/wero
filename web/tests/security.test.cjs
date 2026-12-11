const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const Module=require('node:module');
const ts=require('typescript');
const {NextResponse}=require('next/server');
function load(file,stubs){const mod=new Module(file,module);mod.paths=module.paths;const original=mod.require.bind(mod);mod.require=id=>id==='@/lib/http'?load('src/lib/http.ts',{'@/lib/admin/session':session}):Object.hasOwn(stubs,id)?stubs[id]:original(id);mod._compile(ts.transpileModule(fs.readFileSync(file,'utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022}}).outputText,file);return mod.exports;}
class HttpError extends Error{constructor(status,message){super(message);this.status=status;}}
const session={HttpError,isUuid:value=>typeof value==='string'&&/^[a-f0-9-]{36}$/i.test(value),errorResponse:error=>NextResponse.json({success:false},{status:error.status||500})};
test('an unverified email cannot bootstrap a super admin session',async()=>{
 const prior=process.env.ADMIN_EMAILS;process.env.ADMIN_EMAILS='bootstrap@example.test';
 try{
  for(const verified of [undefined,'2026-12-11T00:00:00Z']){
   const api=load('src/lib/admin/session.ts',{'server-only':{},'@/lib/db':{pool:{query:async()=>({rows:[{roles:[],region_id:null}]})}},'@/lib/supabase/server':{createClient:async()=>({auth:{getUser:async()=>({data:{user:{id:'fixture',email:'bootstrap@example.test',email_confirmed_at:verified}}})}})},'@/lib/database-errors':{databaseFailure:()=>null}});
   assert.equal((await api.getAdminSession()).isSuper,Boolean(verified));
  }
 }finally{if(prior===undefined)delete process.env.ADMIN_EMAILS;else process.env.ADMIN_EMAILS=prior;}
});
test('a responder with another active case cannot claim a public SOS',async()=>{
 let mutations=0;
 const client={query:async sql=>{if(sql.startsWith('select id,victim_id'))return {rows:[{id:'case',victim_id:'resident'}]};if(sql.startsWith('select 1 from public.responder_claims'))return {rows:[{busy:1}]};if(/^(insert|update)/.test(sql))mutations++;return {rows:[]};},release(){}};
 const api=load('src/app/api/sos/public/route.ts',{'@/lib/db':{pool:{connect:async()=>client}},'@/lib/user-session':{requireUser:async()=>({id:'responder'})},'@/lib/admin/session':session,'@/lib/admin/audit':{writeAudit:async()=>{}}});
 const res=await api.POST(new Request('https://local.test/api/sos/public',{method:'POST',body:JSON.stringify({sos_id:'11111111-1111-4111-8111-111111111111',status:'EN_ROUTE'})}));
 assert.equal(res.status,409);assert.equal(mutations,0);
});
test('unauthenticated requests cannot reserve connections for admin writes',async()=>{
 for(const [file,method,args] of [['shelters/route.ts','POST',[]],['shelters/[id]/route.ts','PUT',[{params:Promise.resolve({id:'fixture'})}]],['moderation/route.ts','POST',[]]]){
  let connections=0;
  const api=load(`src/app/api/${file}`,{'@/lib/db':{pool:{connect:async()=>{connections++;throw Error('should not connect');}}},'@/lib/admin/session':{...session,requireAdmin:async()=>{throw new HttpError(401,'Login');}},'@/lib/admin/audit':{},'@/lib/admin/evac-input':{},'@/lib/admin/scope':{}});
  const res=await api[method](new Request('https://local.test/api',{method:'POST',body:'{}'}),...args);
  assert.equal(res.status,401);assert.equal(connections,0);
 }
});
test('paid assistant validates history and authenticates before using a provider',async()=>{
 const prior=process.env.AI_PROVIDER;process.env.AI_PROVIDER='gemini';let budgets=0;
 try{
  const api=load('src/app/api/assistant/chat/route.ts',{'@/lib/admin/session':session,'@/lib/user-session':{requireUser:async()=>{throw new HttpError(401,'Login');}},'@/lib/request-limits':{enforceRateLimit:async()=>{budgets++;}}});
  const bad=await api.POST(new Request('https://local.test/api',{method:'POST',body:JSON.stringify({message:'hello',previousMessages:Array(7).fill({role:'user',text:'hi'})})}));
  assert.equal(bad.status,400);
  const unauthorized=await api.POST(new Request('https://local.test/api',{method:'POST',body:JSON.stringify({message:'hello'})}));
  assert.equal(unauthorized.status,401);assert.equal(budgets,0);
 }finally{if(prior===undefined)delete process.env.AI_PROVIDER;else process.env.AI_PROVIDER=prior;}
});

test('streamed assistant payloads are bounded even without Content-Length',async()=>{
 const http=load('src/lib/http.ts',{'@/lib/admin/session':session});
 const request=new Request('https://local.test/api',{method:'POST',body:JSON.stringify({message:'x'.repeat(21000)})});
 await assert.rejects(http.boundedJson(request),error=>error.status===413);
});
