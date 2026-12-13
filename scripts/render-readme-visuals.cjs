const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const { spawn } = require('node:child_process');

const root = path.resolve(__dirname, '..');
const assetDir = path.join(root, 'docs/assets/readme');
const browserPath = [
  process.env.WERO_BROWSER_PATH,
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  '/usr/bin/chromium', '/usr/bin/chromium-browser', '/usr/bin/google-chrome',
].find(candidate => candidate && fs.existsSync(candidate));
if (!browserPath) throw Error('Install Edge/Chrome or set WERO_BROWSER_PATH.');

const types = {
  '.html': 'text/html; charset=utf-8', '.png': 'image/png', '.svg': 'image/svg+xml',
  '.webp': 'image/webp', '.jpg': 'image/jpeg', '.ttf': 'font/ttf',
};
const allowedRoots = ['docs/assets/readme', 'assets/fonts', 'web/public']
  .map(directory => path.resolve(root, directory) + path.sep);
const server = http.createServer((request, response) => {
  if (!['GET', 'HEAD'].includes(request.method)) { response.writeHead(405).end(); return; }
  let file;
  try { file = path.resolve(root, '.' + decodeURIComponent(new URL(request.url, 'http://localhost').pathname)); }
  catch { response.writeHead(400).end(); return; }
  const type = types[path.extname(file)];
  if (!type || !allowedRoots.some(directory => file.startsWith(directory)) ||
      !fs.existsSync(file) || !fs.statSync(file).isFile()) {
    response.writeHead(404).end(); return;
  }
  response.writeHead(200, { 'Content-Type': type, 'Cache-Control': 'no-store' });
  if (request.method === 'HEAD') response.end();
  else fs.createReadStream(file).pipe(response);
});

let browser, socket;
let messageId = 0;
const pending = new Map();
const delay = milliseconds => new Promise(resolve => setTimeout(resolve, milliseconds));
const call = (method, params = {}) => new Promise((resolve, reject) => {
  const id = ++messageId;
  pending.set(id, { resolve, reject });
  socket.send(JSON.stringify({ id, method, params }));
});
async function evaluate(expression) {
  const result = await call('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true });
  if (result.exceptionDetails) throw Error('Visual render evaluation failed: ' +
    (result.exceptionDetails.exception?.description ?? result.exceptionDetails.text));
  return result.result.value;
}
async function waitFor(check, label) {
  for (let attempt = 0; attempt < 160; attempt++) {
    if (await check()) return;
    await delay(200);
  }
  throw Error('Timed out: ' + label);
}

(async () => {
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const origin = 'http://127.0.0.1:' + server.address().port;
  fs.mkdirSync(path.join(root, '.temp'), { recursive: true });
  const profile = fs.mkdtempSync(path.join(root, '.temp/readme-render-'));
  browser = spawn(browserPath, [
    '--headless=new', '--remote-debugging-port=0', '--user-data-dir=' + profile,
    '--no-first-run', '--no-default-browser-check', 'about:blank',
  ], { windowsHide: true, stdio: 'ignore' });
  const portFile = path.join(profile, 'DevToolsActivePort');
  await waitFor(async () => fs.existsSync(portFile), 'isolated browser');
  const port = Number(fs.readFileSync(portFile, 'utf8').split('\n')[0]);
  let target;
  await waitFor(async () => {
    const targets = await (await fetch('http://127.0.0.1:' + port + '/json/list')).json();
    target = targets.find(item => item.type === 'page');
    return Boolean(target);
  }, 'browser page');
  socket = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = reject; });
  socket.onmessage = event => {
    const message = JSON.parse(event.data);
    if (!message.id) return;
    const result = pending.get(message.id);
    if (!result) return;
    pending.delete(message.id);
    if (message.error) result.reject(Error(message.error.message));
    else result.resolve(message.result);
  };
  await call('Page.enable');
  await call('Runtime.enable');
  const outputs = [];
  for (const asset of [
    { input: 'showcase.html', output: 'showcase.png', width: 1680, height: 1120 },
    { input: 'system-flow.svg', output: 'system-flow.png', width: 1600, height: 850 },
    { input: 'video-demo.svg', output: 'video-demo.png', width: 1280, height: 310 },
  ]) {
    await call('Emulation.setDeviceMetricsOverride', {
      width: asset.width, height: asset.height, deviceScaleFactor: 1, mobile: false,
    });
    const url = origin + '/docs/assets/readme/' + asset.input;
    await call('Page.navigate', { url });
    await waitFor(() => evaluate('location.href===' + JSON.stringify(url) + '&&document.readyState==="complete"'), asset.input);
    await evaluate('(async()=>{await document.fonts.ready;for(const image of Array.from(document.images||[])){try{await image.decode();}catch{throw Error("Image failed to load: "+image.getAttribute("src"));}}return true;})()');
    const overflow = await evaluate('Array.from(document.querySelectorAll("svg text")).some(element=>{const r=element.getBoundingClientRect();return r.left<0||r.top<0||r.right>innerWidth+1||r.bottom>innerHeight+1;})');
    if (overflow) throw Error('SVG text exceeds canvas: ' + asset.input);
    await delay(150);
    const screenshot = await call('Page.captureScreenshot', { format: 'png', captureBeyondViewport: false });
    const bytes = Buffer.from(screenshot.data, 'base64');
    if (bytes.readUInt32BE(16) !== asset.width || bytes.readUInt32BE(20) !== asset.height) {
      throw Error('Unexpected PNG dimensions: ' + asset.output);
    }
    fs.writeFileSync(path.join(assetDir, asset.output), bytes);
    outputs.push({ file: 'docs/assets/readme/' + asset.output, width: asset.width, height: asset.height });
  }
  console.log(JSON.stringify({ rendered: outputs, sourceImagesUnmodified: true }));
})().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
}).finally(async () => {
  if (socket?.readyState === WebSocket.OPEN) {
    await call('Browser.close').catch(() => {});
    socket.close();
  } else if (browser && !browser.killed) browser.kill();
  server.close();
});
