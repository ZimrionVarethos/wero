(() => {
  let state = 'loading';
  const tellParent = () => {
    if (window.parent !== window) {
      window.parent.postMessage({ type: 'wero-mobile-state', state }, window.location.origin);
    }
  };
  window.addEventListener('flutter-first-frame', () => {
    state = 'ready';
    tellParent();
  }, { once: true });
  window.addEventListener('message', event => {
    if (event.origin === window.location.origin && event.source === window.parent && event.data?.type === 'wero-mobile-ping') tellParent();
  });
  async function start() {
    try {
      if ('serviceWorker' in navigator) {
        const appScope = new URL('.', document.baseURI).href;
        const registrations = await navigator.serviceWorker.getRegistrations();
        let retired = false;
        for (const registration of registrations) {
          if (registration.scope === appScope) retired = await registration.unregister() || retired;
        }
        const controller = navigator.serviceWorker.controller;
        const url = new URL(location.href);
        if (retired && controller && controller.scriptURL.startsWith(appScope) && !url.searchParams.has('wero-refresh')) {
          url.searchParams.set('wero-refresh', '1');
          location.replace(url.href);
          return;
        }
      }
    } catch {}
    const script = document.createElement('script');
    script.src = new URL('flutter_bootstrap.js', document.baseURI).href;
    script.onerror = () => { state = 'error'; tellParent(); };
    document.body.appendChild(script);
  }
  start();
})();
