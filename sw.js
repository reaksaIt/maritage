const V='cd-v1';
const SHELL=['/','/index.html','/config.js','/places.json','/manifest.webmanifest','/icons/icon-192.png','/icons/icon-512.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(V).then(c=>c.addAll(SHELL)).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==V).map(k=>caches.delete(k)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{
  const req=e.request,u=new URL(req.url);
  if(req.method!=='GET'||u.hostname.endsWith('supabase.co'))return;
  const same=u.origin===location.origin;
  // pages and config: network first, fall back to cache when offline
  if(same&&(req.mode==='navigate'||u.pathname==='/config.js'||u.pathname==='/index.html')){
    e.respondWith(fetch(req).then(r=>{const c=r.clone();caches.open(V).then(x=>x.put(req,c));return r}).catch(()=>caches.match(req).then(r=>r||caches.match('/index.html'))));return;
  }
  // static files, fonts and the supabase library: cache first
  if(same||/fonts\.(googleapis|gstatic)\.com|cdn\.jsdelivr\.net/.test(u.hostname)){
    e.respondWith(caches.match(req).then(hit=>hit||fetch(req).then(r=>{if(r.ok||r.type==='opaque'){const c=r.clone();caches.open(V).then(x=>x.put(req,c))}return r})));
  }
});
