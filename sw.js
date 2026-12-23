// Minimal service worker: enables installability and caches the app shell.
// API requests (/api/) always go to the network and are never cached.
const CACHE = "wasla-v4";
const SHELL = ["/", "/index.html", "/manifest.webmanifest", "/api/icon?size=192&v=3", "/api/icon?size=512&v=3"];
self.addEventListener("install", (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(SHELL)).then(() => self.skipWaiting()));
});
self.addEventListener("activate", (e) => {
  e.waitUntil(
    caches.keys().then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});
self.addEventListener("fetch", (e) => {
  const url = new URL(e.request.url);
  if (e.request.method !== "GET") return;
  if (url.origin !== self.location.origin) return; // never cache cross-origin
  if (url.pathname.startsWith("/api/")) return; // network only
  e.respondWith(
    fetch(e.request)
      .then((res) => {
        // Never store URLs with a query string: magic-link sign-in URLs
        // carry a one-time oobCode that must not sit in the cache.
        if (res.ok && !url.search) {
          const copy = res.clone();
          caches.open(CACHE).then((c) => c.put(e.request, copy));
        }
        return res;
      })
      .catch(() => caches.match(e.request, { ignoreSearch: true }))
  );
});
