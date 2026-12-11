const fs=require('node:fs');const path=require('node:path');const {loadEnvConfig}=require('@next/env');
const root=path.resolve(__dirname,'../..');loadEnvConfig(path.join(root,'web'));
const keys=['Secret_Key','MAGMA_SECRET_KEY','MAGMA_ACCESS_TOKEN','DATABASE_URL','GEMINI_API_KEY','FIREBASE_PRIVATE_KEY'];
const secrets=keys.map(key=>process.env[key]).filter(value=>value&&value.length>=12);
if(process.env.DATABASE_URL){try{const password=decodeURIComponent(new URL(process.env.DATABASE_URL).password);if(password.length>=8)secrets.push(password);}catch{}}
const failures=[];let scanned=0;
function walk(directory){if(!fs.existsSync(directory))return;for(const entry of fs.readdirSync(directory,{withFileTypes:true})){
 const file=path.join(directory,entry.name);
 if(entry.name.startsWith('.env')||['node_modules','.next','src'].includes(entry.name)&&directory.startsWith(path.join(root,'web/public/app')))failures.push(path.relative(root,file));
 if(entry.isDirectory())walk(file);
 else if(/\.(js|json|html|css|txt)$/.test(entry.name)){scanned++;const content=fs.readFileSync(file,'utf8');if(secrets.some(value=>content.includes(value)||content.includes(Buffer.from(value).toString('base64'))))failures.push(path.relative(root,file));}
}}
walk(path.join(root,'web/public/app'));walk(path.join(root,'web/.next/static'));
const report={checkedAt:new Date().toISOString(),filesScanned:scanned,passed:failures.length===0,unexpectedFiles:[...new Set(failures)],valuesPrinted:false};
fs.mkdirSync(path.join(root,'docs/security'),{recursive:true});fs.writeFileSync(path.join(root,'docs/security/public-artifacts.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify(report));if(!report.passed)process.exitCode=1;
