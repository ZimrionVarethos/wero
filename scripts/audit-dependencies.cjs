const fs = require('node:fs');
const path = require('node:path');
const { execFile } = require('node:child_process');

const root = path.resolve(__dirname, '..');
const output = path.join(root, 'docs/audits');
const npmCli = [
  process.env.npm_execpath,
  path.join(path.dirname(process.execPath), 'node_modules/npm/bin/npm-cli.js'),
  path.resolve(path.dirname(process.execPath), '../lib/node_modules/npm/bin/npm-cli.js'),
].find(file => file && fs.existsSync(file));

function auditNpm() {
  if (!npmCli) throw Error('Run this check with npm run audit:report from web/.');
  return new Promise((resolve, reject) => {
    execFile(process.execPath, [npmCli, 'audit', '--json', '--registry=https://registry.npmjs.org'], {
      cwd: path.join(root, 'web'),
      timeout: 90_000,
      maxBuffer: 20 * 1024 * 1024,
      windowsHide: true,
    }, (error, stdout) => {
      let report;
      try { report = JSON.parse(stdout); } catch { reject(Error('npm audit did not return a complete JSON report.')); return; }
      if (report.error || !report.metadata || error && error.code !== 1) {
        reject(Error('npm audit could not complete.')); return;
      }
      fs.writeFileSync(path.join(output, 'npm-audit.json'), JSON.stringify(report, null, 2) + '\n');
      resolve({ complete: true, vulnerabilities: report.metadata.vulnerabilities, passed: report.metadata.vulnerabilities.total === 0 });
    });
  });
}

async function auditPub() {
  const lock = fs.readFileSync(path.join(root, 'pubspec.lock'), 'utf8').replace(/\r\n/g, '\n');
  const packages = [];
  for (const match of lock.matchAll(/^  ([a-zA-Z0-9_]+):\n([\s\S]*?)(?=^  [a-zA-Z0-9_]+:|^sdks:)/gm)) {
    const block = match[2];
    const version = block.match(/    version: "([^"]+)"/)?.[1];
    if (version && block.includes('source: hosted')) packages.push({ name: match[1], version });
  }
  if (!packages.length) throw Error('No hosted Pub packages were found in pubspec.lock.');
  const response = await fetch('https://api.osv.dev/v1/querybatch', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ queries: packages.map(item => ({ package: { ecosystem: 'Pub', name: item.name }, version: item.version })) }),
    signal: AbortSignal.timeout(30_000),
  });
  if (!response.ok) throw Error('The Pub advisory service did not complete the request.');
  const data = await response.json();
  if (data.results?.length !== packages.length) throw Error('The Pub advisory response was incomplete.');
  const findings = data.results.flatMap((result, index) => (result.vulns || []).map(item => ({ ...packages[index], advisory: item.id })));
  const incomplete = data.results.some(result => result.next_page_token);
  const report = {
    checkedAt: new Date().toISOString(),
    source: 'https://api.osv.dev/v1/querybatch',
    ecosystem: 'Pub',
    packagesChecked: packages.length,
    sdkPackagesExcluded: true,
    findings,
    incomplete,
    passed: !incomplete && findings.length === 0,
  };
  fs.writeFileSync(path.join(output, 'pub-advisories.json'), JSON.stringify(report, null, 2) + '\n');
  return { complete: !incomplete, packagesChecked: packages.length, findings: findings.length, passed: report.passed };
}

async function main() {
  fs.mkdirSync(output, { recursive: true });
  const startedAt = new Date().toISOString();
  const results = await Promise.allSettled([auditNpm(), auditPub()]);
  const report = { startedAt, checkedAt: new Date().toISOString(), node: process.version, npm: null, pub: null, passed: false };
  for (const [index, result] of results.entries()) {
    report[index === 0 ? 'npm' : 'pub'] = result.status === 'fulfilled' ? result.value : { complete: false, passed: false };
  }
  report.passed = report.npm.passed && report.pub.passed;
  fs.writeFileSync(path.join(output, 'dependency-scan.json'), JSON.stringify(report, null, 2) + '\n');
  console.log(JSON.stringify(report));
  if (!report.passed) process.exitCode = 1;
}

main().catch(() => { console.error('Dependency scanning failed; no complete passing report was produced.'); process.exitCode = 1; });
