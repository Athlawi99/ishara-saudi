const C='ishara-v6',F=['./','index.html','lib.json','manifest.json','icon.png','fonts/readex-pro-arabic-400-normal.woff2','fonts/readex-pro-arabic-600-normal.woff2','fonts/readex-pro-arabic-700-normal.woff2'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(F)));self.skipWaiting()});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x)))));self.clients.claim()});
self.addEventListener('fetch',e=>{if(e.request.method!=='GET')return;
  const u=new URL(e.request.url);
  // sign frames never change: serve from cache first, keep each one after the first view
  if(u.pathname.includes('/frames/')||u.pathname.includes('/finger/')){e.respondWith(caches.match(e.request).then(h=>h||fetch(e.request).then(r=>{const cp=r.clone();caches.open(C).then(c=>c.put(e.request,cp));return r})));return}
  e.respondWith(fetch(e.request).then(r=>{const cp=r.clone();caches.open(C).then(c=>c.put(e.request,cp));return r}).catch(()=>caches.match(e.request)))});
