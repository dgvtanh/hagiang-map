// Service worker: cho app chạy khi mất mạng
const APP = 'hg-app-v2', TILES = 'hg-tiles-v1', IMGS = 'hg-img-v1';
const SHELL = ['./', './index.html', './data.js', './vendor/leaflet.js', './vendor/leaflet.css', './manifest.webmanifest', './icon.svg'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(APP).then(c => c.addAll(SHELL)));
  self.skipWaiting();
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith('hg-app-') && k !== APP).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});

// Cache trước, mạng sau; lấy được từ mạng thì lưu lại
function cacheFirst(name, req) {
  return caches.open(name).then(async c => {
    const hit = await c.match(req.url);
    if (hit) return hit;
    try {
      const r = await fetch(req);
      if (r.ok || r.type === 'opaque') c.put(req.url, r.clone());
      return r;
    } catch {
      return new Response('', { status: 504 });
    }
  });
}

self.addEventListener('fetch', e => {
  const url = new URL(e.request.url);
  if (url.hostname.endsWith('tile.openstreetmap.org')) {
    e.respondWith(cacheFirst(TILES, e.request));
  } else if (url.hostname.endsWith('wikimedia.org')) {
    e.respondWith(cacheFirst(IMGS, e.request));
  } else if (url.origin === location.origin) {
    // File của app: lấy bản mới khi có mạng, mất mạng dùng bản đã lưu
    e.respondWith(fetch(e.request).then(r => {
      const cp = r.clone();
      caches.open(APP).then(c => c.put(e.request, cp));
      return r;
    }).catch(() => caches.match(e.request, { ignoreSearch: true }).then(r => r || caches.match('./index.html'))));
  }
});
