const fs=require('node:fs');
const path=require('node:path');
const zlib=require('node:zlib');
const {loadEnvConfig}=require('@next/env');
const root=path.resolve(__dirname,'../..');
loadEnvConfig(path.join(root,'web'));
const keys=['App_ID','MAGMA_APP_ID','Secret_Key','MAGMA_SECRET_KEY','MAGMA_ACCESS_TOKEN','DATABASE_URL','GEMINI_API_KEY','FIREBASE_PRIVATE_KEY','FIREBASE_SERVICE_ACCOUNT','CRON_SECRET','WERO_LEGACY_DEMO_PASSWORD'];
const secrets=keys.map(key=>process.env[key]).filter(value=>value&&value.length>=8);
if(process.env.DATABASE_URL){try{const value=decodeURIComponent(new URL(process.env.DATABASE_URL).password);if(value.length>=8)secrets.push(value);}catch{}}
if(process.env.FIREBASE_SERVICE_ACCOUNT){try{const value=JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT).private_key;if(value)secrets.push(value);}catch{}}
const needles=[...new Set(secrets)].flatMap(value=>[Buffer.from(value),Buffer.from(value,'utf16le'),Buffer.from(Buffer.from(value).toString('base64'))]);
const failures=[];let scanned=0,apkEntriesScanned=0;
function inspect(content,name){scanned++;if(needles.some(value=>content.includes(value)))failures.push(name);}
function walk(directory){if(!fs.existsSync(directory))return;for(const entry of fs.readdirSync(directory,{withFileTypes:true})){
 const file=path.join(directory,entry.name);
 if(entry.isSymbolicLink()){failures.push(path.relative(root,file));continue;}
 if(entry.name.startsWith('.env')||['node_modules','.next','src'].includes(entry.name)&&directory.startsWith(path.join(root,'web/public/app')))failures.push(path.relative(root,file));
 if(entry.isDirectory())walk(file);
 else if(/\.(js|json|html|css|txt)$/.test(entry.name))inspect(fs.readFileSync(file),path.relative(root,file));
}}
walk(path.join(root,'web/public/app'));walk(path.join(root,'web/.next/static'));
const apk=path.join(root,'web/public/wero.apk');
if(fs.existsSync(apk)){
 const zip=fs.readFileSync(apk);let end=-1;
 for(let i=zip.length-22;i>=Math.max(0,zip.length-65557);i--)if(zip.readUInt32LE(i)===0x06054b50){end=i;break;}
 if(end<0)throw Error('APK ZIP directory missing');
 const count=zip.readUInt16LE(end+10);let cursor=zip.readUInt32LE(end+16);
 for(let i=0;i<count;i++){
  if(zip.readUInt32LE(cursor)!==0x02014b50)throw Error('Invalid APK ZIP entry');
  const method=zip.readUInt16LE(cursor+10),size=zip.readUInt32LE(cursor+20),nameLength=zip.readUInt16LE(cursor+28),extra=zip.readUInt16LE(cursor+30),comment=zip.readUInt16LE(cursor+32),local=zip.readUInt32LE(cursor+42);
  const name=zip.toString('utf8',cursor+46,cursor+46+nameLength);cursor+=46+nameLength+extra+comment;
  if(name.split('/').some(part=>part.startsWith('.env')))failures.push(`APK:${name}`);
  if(!/\.(so|dex|json|xml|js|html|txt)$/.test(name))continue;
  const start=local+30+zip.readUInt16LE(local+26)+zip.readUInt16LE(local+28),data=zip.subarray(start,start+size);
  const content=method===0?data:method===8?zlib.inflateRawSync(data,{maxOutputLength:100*1024*1024}):null;
  if(!content)throw Error('Unsupported APK compression');
  inspect(content,`APK:${name}`);apkEntriesScanned++;
 }
}
const report={checkedAt:new Date().toISOString(),filesScanned:scanned,apkEntriesScanned,passed:failures.length===0,unexpectedFiles:[...new Set(failures)],valuesPrinted:false};
fs.mkdirSync(path.join(root,'docs/security'),{recursive:true});
fs.writeFileSync(path.join(root,'docs/security/public-artifacts.json'),JSON.stringify(report,null,2)+'\n');
console.log(JSON.stringify(report));if(!report.passed)process.exitCode=1;
