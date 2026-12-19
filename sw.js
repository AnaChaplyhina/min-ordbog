// Service worker для «Мій словник» — офлайн-доступ до оболонки застосунку.
// Переклад і синхронізація потребують мережі; сам застосунок і вже
// збережені слова працюють офлайн.
var CACHE = "slovnyk-v4";
var ASSETS = [
  "./",
  "./index.html",
  "./manifest.json",
  "./favicon.svg",
  "./favicon-32.png",
  "./icon-192.png",
  "./icon-512.png",
  "./apple-touch-icon.png"
];

self.addEventListener("install", function (e) {
  e.waitUntil(
    caches.open(CACHE).then(function (c) { return c.addAll(ASSETS); })
      .then(function () { return self.skipWaiting(); })
  );
});

self.addEventListener("activate", function (e) {
  e.waitUntil(
    caches.keys().then(function (keys) {
      return Promise.all(keys.map(function (k) {
        if (k !== CACHE) return caches.delete(k);
      }));
    }).then(function () { return self.clients.claim(); })
  );
});

self.addEventListener("fetch", function (e) {
  var req = e.request;
  if (req.method !== "GET") return;
  var url = new URL(req.url);
  // Запити до Supabase, Google, MyMemory — лише мережа (не кешуємо дані).
  if (url.origin !== self.location.origin) return;

  // Для оболонки: спершу мережа, відкат у кеш (щоб оновлення підхоплювались,
  // але офлайн усе одно відкривалось).
  e.respondWith(
    fetch(req).then(function (res) {
      var copy = res.clone();
      caches.open(CACHE).then(function (c) { c.put(req, copy); });
      return res;
    }).catch(function () {
      return caches.match(req).then(function (hit) {
        return hit || caches.match("./index.html");
      });
    })
  );
});
