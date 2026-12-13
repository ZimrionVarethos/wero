const { execFileSync } = require('node:child_process');
const path = require('node:path');
const { containsMapboxToken, inspectApk } = require('./artifact-security.cjs');

const root = path.resolve(__dirname, '../..');
const git = (args, encoding) => execFileSync('git', args, { cwd: root, encoding, maxBuffer: 150 * 1024 * 1024, stdio: ['ignore', 'pipe', 'pipe'] });
const base = process.argv[2] || 'origin/main';
if (!/^[A-Za-z0-9_./-]+$/.test(base) || base.startsWith('-')) throw Error('Invalid base reference');
git(['merge-base', '--is-ancestor', base, 'HEAD']);
const objects = git(['rev-list', '--objects', `${base}..HEAD`], 'utf8').trim().split('\n').filter(Boolean);
const findings = [];
let blobsScanned = 0;
let apkEntriesScanned = 0;
for (const line of objects) {
  const separator = line.indexOf(' ');
  const oid = separator < 0 ? line : line.slice(0, separator);
  const name = separator < 0 ? '(git object)' : line.slice(separator + 1);
  if (git(['cat-file', '-t', oid], 'utf8').trim() !== 'blob') continue;
  const content = git(['cat-file', 'blob', oid]);
  blobsScanned++;
  if (containsMapboxToken(content)) findings.push({ blob: oid, path: name });
  if (name.endsWith('.apk')) {
    apkEntriesScanned += inspectApk(content, (bytes, entry) => {
      if (containsMapboxToken(bytes)) findings.push({ blob: oid, path: `${name}:${entry}` });
    });
  }
}
console.log(JSON.stringify({ base, blobsScanned, apkEntriesScanned, passed: findings.length === 0, findings, valuesPrinted: false }));
if (findings.length) process.exitCode = 1;
