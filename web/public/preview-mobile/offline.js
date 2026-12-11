const cacheName = 'wero-mobile-design-v1';
const files = ['index.html', 'style.css', 'app.js', 'resident-features.js', 'preparedness.js', 'volcano.js', 'volcano-archives.json', 'kemayoran-snapshot.json', 'monitoring-areas.js', 'wordmark.webp', 'splash-design/plus-jakarta-sans.woff2', 'splash-design/onboarding.js', 'splash-review/index.html', 'splash-review/mulai.html', 'splash-review/style.css', 'atlas/ui.css', 'atlas/opening.css', 'atlas/denah.svg', 'atlas/dusun.svg', 'atlas/hening.svg', 'atlas/merapi.svg', 'atlas/simpang.svg', 'atlas/tera-khawatir.svg', 'atlas/tera-pandu.svg', 'atlas/tera-sapa.svg', 'atlas/tera-tunggu.svg', 'atlas/tera.svg', 'atlas/tera-head.svg'];
const urls = files.map(file => new URL(file,self.registration.scope).href);
self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    if (await cache.match(urls[0])) {
      await cache.addAll(urls.map(url => new Request(url, {cache: 'reload'})));
    }
    await self.skipWaiting();
  })());
});
self.addEventListener('activate', event => event.waitUntil(self.clients.claim()));
self.addEventListener('message', event => {
  event.waitUntil((async () => {
    try {
      const cache = await caches.open(cacheName);
      if(event.data === 'save') await cache.addAll(urls);
      const results = await Promise.all(urls.map(url=>cache.match(url)));
      event.ports[0].postMessage(results.every(Boolean));
    } catch {event.ports[0].postMessage(false)}
  })());
});
self.addEventListener('fetch', event => {
  const url = new URL(event.request.url);
  if(event.request.method !== 'GET' || !url.href.startsWith(self.registration.scope)) return;
  const key = url.pathname === new URL(self.registration.scope).pathname ? urls[0] : url.origin + url.pathname;
  if(!urls.includes(key)) return;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const cached = await cache.match(key);
    if(!key.endsWith('/index.html') && !key.endsWith('.js') && !key.endsWith('.css') && !key.includes('/atlas/')) {
      return cached || fetch(event.request);
    }
    try {
      const online = await fetch(event.request);
      if(online.ok) {
        if(cached) await cache.put(key, online.clone()).catch(() => {});
        return online;
      }
      return cached || online;
    } catch(error) {
      if(cached) return cached;
      throw error;
    }
  })());
});
