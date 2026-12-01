const APP = 'hg-app-v1', TILES = 'hg-tiles-v1';
const SHELL = ['./', './index.html', './manifest.webmanifest', './icon.svg'];
self.addEventListener('install', e => { e.waitUntil(caches.open(APP).then(c => c.addAll(SHELL))); self.skipWaiting(); });
self.addEventListener('activate', e => { e.waitUntil(self.clients.claim()); });
self.addEventListener('fetch', e => {
  const url = new URL(e.request.url);
  if (url.hostname.endsWith('tile.openstreetmap.org')) {
    // Tile: cache trước, mạng sau, lưu lại để dùng offline
    e.respondWith(caches.open(TILES).then(async c => {
      const hit = await c.match(e.request.url);
      if (hit) return hit;
      try { const r = await fetch(e.request); if (r.ok) c.put(e.request.url, r.clone()); return r; }
      catch { return new Response('', { status: 504 }); }
    }));
  } else if (url.origin === location.origin) {
    // App: mạng trước (để cập nhật), mất mạng thì dùng bản cache
    e.respondWith(fetch(e.request).then(r => { const cp = r.clone(); caches.open(APP).then(c => c.put(e.request, cp)); return r; })
      .catch(() => caches.match(e.request).then(r => r || caches.match('./index.html'))));
  }
});
