const fs=require('node:fs');
const path=require('node:path');
const root=path.resolve(__dirname,'../..');
const source=path.join(root,'.temp/flutter-client/build/web');
const destination=path.join(root,'web/public/app');
if(!fs.existsSync(path.join(source,'index.html')))throw Error('Run scripts/build-client-web.ps1 first.');
function inspect(directory){for(const item of fs.readdirSync(directory,{withFileTypes:true})){
  if(item.name.startsWith('.env')||['node_modules','.next','src'].includes(item.name)||item.isSymbolicLink())throw Error('Unexpected backend file in Flutter artifact');
  if(item.isDirectory())inspect(path.join(directory,item.name));
}}
inspect(source);
if(fs.existsSync(destination)&&fs.lstatSync(destination).isSymbolicLink())throw Error('Unexpected destination symlink');
if(path.resolve(destination)!==path.join(root,'web/public/app'))throw Error('Unexpected destination');
fs.rmSync(destination,{recursive:true,force:true});
fs.mkdirSync(destination,{recursive:true});
fs.cpSync(source,destination,{recursive:true});
console.log('Isolated Flutter web build copied; backend directories and environment files excluded.');
