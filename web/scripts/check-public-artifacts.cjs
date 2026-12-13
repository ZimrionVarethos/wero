const fs=require('node:fs');
const path=require('node:path');
const {containsMapboxToken,inspectApk}=require('./artifact-security.cjs');
const {loadEnvConfig}=require('@next/env');
const root=path.resolve(__dirname,'../..');
loadEnvConfig(path.join(root,'web'));
const keys=['App_ID','MAGMA_APP_ID','Secret_Key','MAGMA_SECRET_KEY','MAGMA_ACCESS_TOKEN','DATABASE_URL','GEMINI_API_KEY','FIREBASE_PRIVATE_KEY','FIREBASE_SERVICE_ACCOUNT','CRON_SECRET','WERO_LEGACY_DEMO_PASSWORD','WERO_WEB_DEMO_PASSWORD'];
const secrets=keys.map(key=>process.env[key]).filter(value=>value&&value.length>=8);
const mapboxValues=Object.entries(process.env).filter(([key,value])=>/MAPBOX.*TOKEN/.test(key)&&value&&value.length>=8).map(([,value])=>value.trim());
if(process.env.DATABASE_URL){try{const value=decodeURIComponent(new URL(process.env.DATABASE_URL).password);if(value.length>=8)secrets.push(value);}catch{}}
if(process.env.FIREBASE_SERVICE_ACCOUNT){try{const value=JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT).private_key;if(value)secrets.push(value);}catch{}}
const needles=[...new Set(secrets)].flatMap(value=>[Buffer.from(value),Buffer.from(value,'utf16le'),Buffer.from(Buffer.from(value).toString('base64'))]);
const mapboxNeedles=[...new Set(mapboxValues)].flatMap(value=>[Buffer.from(value),Buffer.from(value,'utf16le'),Buffer.from(Buffer.from(value).toString('base64'))]);
const failures=[];let scanned=0,apkEntriesScanned=0;
function inspect(content,name,publicTokens=true){
 scanned++;
 if(needles.some(value=>content.includes(value))||containsMapboxToken(content,{publicTokens})||publicTokens&&mapboxNeedles.some(value=>content.includes(value)))failures.push(name);
}
function walk(directory,publicTokens=true){if(!fs.existsSync(directory))return;for(const entry of fs.readdirSync(directory,{withFileTypes:true})){
 const file=path.join(directory,entry.name);
 if(entry.isSymbolicLink()){failures.push(path.relative(root,file));continue;}
 if(entry.name.startsWith('.env')||['node_modules','.next','src'].includes(entry.name)&&directory.startsWith(path.join(root,'web/public/app')))failures.push(path.relative(root,file));
 if(entry.isDirectory())walk(file,publicTokens);
 else if(!entry.name.endsWith('.apk'))inspect(fs.readFileSync(file),path.relative(root,file),publicTokens);
}}
walk(path.join(root,'web/public'));walk(path.join(root,'web/.next/static'),false);
const apk=path.join(root,'web/public/wero.apk');
if(fs.existsSync(apk)){
 apkEntriesScanned=inspectApk(fs.readFileSync(apk),(content,name)=>{
  if(name.split('/').some(part=>part.startsWith('.env')))failures.push(`APK:${name}`);
  inspect(content,`APK:${name}`);
 });
}
const report={checkedAt:new Date().toISOString(),filesScanned:scanned,apkEntriesScanned,passed:failures.length===0,unexpectedFiles:[...new Set(failures)],valuesPrinted:false};
fs.mkdirSync(path.join(root,'docs/security'),{recursive:true});
fs.writeFileSync(path.join(root,'docs/security/public-artifacts.json'),JSON.stringify(report,null,2)+'\n');
console.log(JSON.stringify(report));if(!report.passed)process.exitCode=1;
