const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');

async function shell(registrations = [], controller = null) {
  const listeners = new Map(), messages = [], scripts = [], replacements = [];
  const parent = { postMessage: (value, origin) => messages.push({ value, origin }) };
  const location = { href: 'https://preview.example/app/index.html#/volcano-tour', origin: 'https://preview.example', replace: value => replacements.push(value) };
  const window = { parent, location, addEventListener: (name, callback) => listeners.set(name, callback) };
  vm.runInNewContext(fs.readFileSync('mobile-shell.js', 'utf8'), {
    window, location, URL,
    navigator: { serviceWorker: { controller, getRegistrations: async () => registrations } },
    document: { baseURI: 'https://preview.example/app/', createElement: () => ({}), body: { appendChild: value => scripts.push(value) } },
  });
  await new Promise(resolve => setImmediate(resolve));
  return { listeners, messages, scripts, replacements, parent };
}

test('mobile demo reports ready only after the Flutter first frame and ignores foreign messages', async () => {
  const app = await shell();
  assert.equal(app.scripts[0].src, 'https://preview.example/app/flutter_bootstrap.js');
  assert.equal(app.messages.length, 0);
  app.listeners.get('message')({ origin: 'https://foreign.example', source: app.parent, data: { type: 'wero-mobile-ping' } });
  app.listeners.get('message')({ origin: 'https://preview.example', source: {}, data: { type: 'wero-mobile-ping' } });
  assert.equal(app.messages.length, 0);
  app.listeners.get('flutter-first-frame')();
  assert.equal(app.messages[0].value.state, 'ready');
  assert.equal(app.messages[0].origin, 'https://preview.example');
  app.listeners.get('message')({ origin: 'https://preview.example', source: app.parent, data: { type: 'wero-mobile-ping' } });
  assert.equal(app.messages[1].value.state, 'ready');
});

test('retiring an old Flutter worker preserves unrelated workers and the requested route', async () => {
  let unrelated = 0, retired = 0;
  const app = await shell([
    { scope: 'https://preview.example/other/', unregister: async () => { unrelated++; return true; } },
    { scope: 'https://preview.example/app/', unregister: async () => { retired++; return true; } },
  ], { scriptURL: 'https://preview.example/app/flutter_service_worker.js' });
  assert.equal(unrelated, 0);
  assert.equal(retired, 1);
  assert.equal(app.scripts.length, 0);
  const destination = new URL(app.replacements[0]);
  assert.equal(destination.hash, '#/volcano-tour');
  assert.equal(destination.searchParams.get('wero-refresh'), '1');
});

test('a failed bootstrap reports an error to the embedding page', async () => {
  const app = await shell();
  app.scripts[0].onerror();
  assert.equal(app.messages[0].value.state, 'error');
});
