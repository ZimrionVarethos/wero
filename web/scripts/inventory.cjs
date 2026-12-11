const fs=require('node:fs');
const path=require('node:path');
const root=path.resolve(__dirname,'../..');
const {fileURLToPath,pathToFileURL}=require('node:url');
const configFile=path.join(root,'.dart_tool/package_config.json');
const configs=JSON.parse(fs.readFileSync(configFile,'utf8')).packages;
const packageRoots=new Map(configs.map(item=>[item.name,fileURLToPath(new URL(item.rootUri,pathToFileURL(configFile)))]));
const docs=path.join(root,'docs');
fs.mkdirSync(docs,{recursive:true});
const quote=value=>'"'+String(value??'UNKNOWN').replaceAll('"','""')+'"';
const csv=rows=>rows.map(row=>row.map(quote).join(',')).join('\n')+'\n';
const lock=JSON.parse(fs.readFileSync(path.join(root,'web/package-lock.json'),'utf8'));
const rows=[['name','version','source','license','scope']];
for(const [location,item]of Object.entries(lock.packages||{})){
  if(!location)continue;
  const name=location.split('node_modules/').at(-1);
  const manifest=path.join(root,'web',location,'package.json');
  const pkg=fs.existsSync(manifest)?JSON.parse(fs.readFileSync(manifest,'utf8')):{};
  rows.push([name,item.version,(typeof pkg.repository==='string'?pkg.repository:pkg.repository?.url)||pkg.homepage||item.resolved||'UNKNOWN',item.license||pkg.license||pkg.licenses?.map(entry=>entry.type).join(' OR ')||'REVIEW',item.dev?'development':'runtime']);
}
fs.writeFileSync(path.join(docs,'components-web.csv'),csv(rows));
const pub=fs.readFileSync(path.join(root,'pubspec.lock'),'utf8').replace(/\r\n/g,'\n');
const dart=[['name','version','source','license']];
for(const match of pub.matchAll(/^  ([a-zA-Z0-9_]+):\n([\s\S]*?)(?=^  [a-zA-Z0-9_]+:|^sdks:)/gm)){
  const name=match[1];const block=match[2];const version=block.match(/    version: "([^"]+)"/)?.[1]||'SDK';
  const base=packageRoots.get(name)||path.join(process.env.LOCALAPPDATA||'', 'Pub/Cache/hosted/pub.dev',name+'-'+version);
  const licenseFile=['LICENSE','LICENSE.md','LICENSE.txt'].map(f=>path.join(base,f)).find(f=>fs.existsSync(f));
  const text=licenseFile?fs.readFileSync(licenseFile,'utf8'):'';
  const license=/Apache License[\s\S]*Version 2/i.test(text)?'Apache-2.0':/MIT License|Permission is hereby granted, free of charge/i.test(text)?'MIT':/Redistribution and use in source and binary forms/i.test(text)?(/Neither the name/i.test(text)?'BSD-3-Clause':'BSD-2-Clause'):/Mozilla Public License[\s\S]*2\.0/i.test(text)?'MPL-2.0':'REVIEW';
  dart.push([name,version,block.includes('source: sdk')?'https://github.com/flutter/flutter':'https://pub.dev/packages/'+name,block.includes('source: sdk')?'BSD-3-Clause':license]);
}
fs.writeFileSync(path.join(docs,'components-flutter.csv'),csv(dart));
console.log(JSON.stringify({webPackages:rows.length-1,flutterPackages:dart.length-1,flutterLicenseReview:dart.filter(row=>row[3]==='REVIEW').length}));
