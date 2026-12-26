"""Run after Godot Web export. Stage a complete build before activating the worker."""
from pathlib import Path
import json,hashlib
root=Path(__file__).resolve().parents[1]
web=root/'build/web'
html=web/'index.html'
notice="""<script id="pbw-update">
if ('serviceWorker' in navigator) {
 navigator.serviceWorker.register('index.service.worker.js',{updateViaCache:'none'}).then(reg=>{
  const offer=()=>{
   if (!reg.waiting || !navigator.serviceWorker.controller || document.querySelector('#pbw-save')) return;
   const b=document.createElement('button');
   b.id='pbw-save';
   b.textContent='Nueva tarde disponible · Guardá en pausa y tocá acá para actualizar';
   b.style.cssText='position:fixed;bottom:18%;left:10%;width:80%;z-index:999;background:#ffdf99;color:#482650;border:0;border-radius:25px;padding:16px;font:bold 16px sans-serif';
   b.onclick=()=>{if(reg.waiting && confirm('¿Ya guardaste tu mundo? Se reiniciará el juego.')){
    navigator.serviceWorker.addEventListener('controllerchange',()=>location.reload(),{once:true});
    reg.waiting.postMessage('apply');
   }};
   document.body.appendChild(b);
  };
  offer();
  reg.addEventListener('updatefound',()=>reg.installing?.addEventListener('statechange',offer));
  document.addEventListener('visibilitychange',()=>{if(!document.hidden)reg.update().catch(()=>{});});
 }).catch(()=>console.warn('Modo sin conexión no disponible'));
}
</script>"""
if 'pbw-update' not in html.read_text():
 html.write_text(html.read_text().replace('</body>',notice+'</body>'))
files={f.name:hashlib.sha256(f.read_bytes()).hexdigest() for f in sorted(web.glob('index.*')) if f.name!='index.service.worker.js'}
manifest={'version':(root/'version.gd').read_text().split('"')[1],'files':files}
blob=json.dumps(manifest,sort_keys=True,ensure_ascii=False,indent=2)
(web/'build.json').write_text(blob)
key=hashlib.sha256(blob.encode()).hexdigest()
files['build.json']=key
(web/'index.service.worker.js').write_text('const files='+json.dumps(files)+';\n'+"""
const cacheName='pbw:'+self.registration.scope+files['build.json'];
self.oninstall=e=>e.waitUntil((async()=>{
 const cache=await caches.open(cacheName);
 for(const [path,hash] of Object.entries(files)){
  const res=await fetch(path,{cache:'no-store'});
  if(!res.ok || res.redirected)throw Error(path);
  const digest=await crypto.subtle.digest('SHA-256',await res.clone().arrayBuffer());
  const hex=Array.from(new Uint8Array(digest),x=>x.toString(16).padStart(2,'0')).join('');
  if(hex!==hash)throw Error('Descarga incompleta: '+path);
  await cache.put(path,res);
 }
})());
self.onmessage=e=>{if(e.data==='apply')e.waitUntil(self.skipWaiting());};
self.onactivate=e=>e.waitUntil(self.clients.claim());
self.onfetch=e=>{
 if(e.request.method!=='GET'||!e.request.url.startsWith(self.registration.scope))return;
 const path=e.request.url.slice(self.registration.scope.length).split('?')[0]||'index.html';
 if(Object.hasOwn(files,path))e.respondWith(caches.open(cacheName).then(async c=>(await c.match(path))||Response.error()));
};
""")
