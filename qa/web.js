// Juega la exportación web en Chromium con pantalla táctil.
// Uso: node qa/web.js carpeta_web carpeta_capturas
const http=require('http'),fs=require('fs'),path=require('path');
const {chromium}=require('playwright');
const [root,out]=[process.argv[2],process.argv[3]].map(p=>path.resolve(p));
const types={'.html':'text/html','.js':'text/javascript','.wasm':'application/wasm','.json':'application/json','.png':'image/png'};
(async()=>{
 fs.mkdirSync(out,{recursive:true});
 const server=http.createServer((q,r)=>{
  const f=path.join(root,q.url.split('?')[0]==='/'?'index.html':q.url.split('?')[0]);
  if(!f.startsWith(root)||!fs.existsSync(f)){r.writeHead(404);return r.end();}
  r.writeHead(200,{'Content-Type':types[path.extname(f)]||'application/octet-stream'});
  fs.createReadStream(f).pipe(r);
 });
 await new Promise(ok=>server.listen(0,'127.0.0.1',ok));
 const browser=await chromium.launch({args:['--enable-unsafe-swiftshader','--use-angle=swiftshader','--no-sandbox']});
 const page=await (await browser.newContext({viewport:{width:390,height:844},hasTouch:true,isMobile:true})).newPage();
 const problems=[];
 page.on('console',m=>{if(m.type()==='error'||m.text().includes('SCRIPT ERROR')){console.log(m.type(),m.text().slice(0,260));problems.push(m.text());}});
 page.on('pageerror',e=>problems.push(String(e)));
 const began=Date.now();
 await page.goto(`http://127.0.0.1:${server.address().port}/`);
 await page.locator('#status').waitFor({state:'hidden',timeout:120000});
 console.log('carga',((Date.now()-began)/1000).toFixed(1),'s');
 const shot=async(name,wait)=>{await page.waitForTimeout(wait);await page.screenshot({path:path.join(out,name+'.png'),timeout:60000});};
 await shot('1-inicio',5000);
 await page.touchscreen.tap(140,363);  // ¡A jugar!
 await shot('2-juego',5000);
 await page.touchscreen.tap(157,810);  // Mora
 await shot('3-rueda',4000);
 await page.setViewportSize({width:844,height:390});
 await shot('4-horizontal',5000);
 await browser.close();
 server.close();
 if(problems.length){console.log('FALLA',problems);process.exit(1);}
 console.log('WEB OK');
})();
