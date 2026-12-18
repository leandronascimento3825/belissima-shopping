// Service worker de limpeza: versoes anteriores registravam um SW que
// servia o index antigo em cache (icones quebrados). Este substitui o
// antigo, apaga todos os caches, se desregistra e recarrega as abas.
self.addEventListener('install', function () { self.skipWaiting(); });
self.addEventListener('activate', function (event) {
  event.waitUntil((async function () {
    var keys = await caches.keys();
    await Promise.all(keys.map(function (k) { return caches.delete(k); }));
    await self.registration.unregister();
    var clients = await self.clients.matchAll({ type: 'window' });
    clients.forEach(function (c) { c.navigate(c.url); });
  })());
});
self.addEventListener('fetch', function () {});
