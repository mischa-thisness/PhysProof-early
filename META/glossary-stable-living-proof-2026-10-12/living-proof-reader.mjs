import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import crypto from 'node:crypto';
import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
const require=createRequire(new URL('../../tests/package.json',import.meta.url));
const puppeteer=require('puppeteer').default;
const root=new URL('../../',import.meta.url);
const out=new URL('living-proof-reader-02/',import.meta.url);fs.mkdirSync(out,{recursive:false});
const {default:worker}=await import(new URL('dashboard/dist/index.js',root));
const hash=b=>crypto.createHash('sha256').update(b).digest('hex');
let origin;
const server=http.createServer(async(req,res)=>{
 try {const r=await worker.fetch(new Request(origin+req.url),{},{});res.writeHead(r.status,Object.fromEntries(r.headers));res.end(Buffer.from(await r.arrayBuffer()));}
 catch(e){res.writeHead(500);res.end(String(e));}
});
await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));origin='http://127.0.0.1:'+server.address().port;
let browser;
const errors=[],blocked=[],rows=[];
try {
 const expectedHTML=Buffer.from(await (await fetch(origin+'/glossary')).arrayBuffer());
 const expectedJS=Buffer.from(await (await fetch(origin+'/glossary-tooltips.js')).arrayBuffer());
 const launch={headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']};
 const c=puppeteer.configuration;if(!c.executablePath&&c.defaultBrowser==='chrome'&&!c.chrome?.version&&!fs.existsSync(puppeteer.executablePath()))launch.executablePath=puppeteer.executablePath('chrome');
 browser=await puppeteer.launch(launch);
 for(const mobile of [false,true]){
  const page=await browser.newPage();await page.setCacheEnabled(false);
  page.on('pageerror',e=>errors.push(String(e)));
  await page.setRequestInterception(true);page.on('request',r=>{
   const u=new URL(r.url());if(!['GET','HEAD'].includes(r.method())){blocked.push({method:r.method(),path:u.pathname});return r.abort();}
   if(u.origin!==origin&&!['data:','blob:'].includes(u.protocol))return r.abort();return r.continue();
  });
  await page.setViewport(mobile?{width:390,height:844,isMobile:true,hasTouch:true,deviceScaleFactor:1}:{width:1200,height:900});
  const jsResponse=page.waitForResponse(r=>r.url()===origin+'/glossary-tooltips.js');
  const html=await page.goto(origin+'/glossary',{waitUntil:'domcontentloaded'});assert.equal(hash(await html.buffer()),hash(expectedHTML));
  const js=await jsResponse;assert.equal(js.status(),200);assert.equal(hash(await js.buffer()),hash(expectedJS));
  await page.waitForFunction(()=>!!window.PPGlossary);
  assert.match(await page.$eval('[data-entry="living-proof"]',n=>n.textContent),/docs\/LIVING-PROOF\.md/);
  assert.doesNotMatch(await page.$eval('[data-entry="living-proof"]',n=>n.textContent),/Source: docs\/STRATEGY\.md/);
  await page.evaluate(()=>{const p=document.createElement('p');p.id='living-proof-trigger-fixture';p.textContent='The Living Proof';p.style.cssText='position:fixed;left:20px;top:20px;background:white;padding:16px;z-index:1000;color:black;font:20px sans-serif';document.body.append(p);});
  const term='#living-proof-trigger-fixture [data-pp-glossary="living-proof"]';await page.waitForSelector(term);
  if(mobile)await (await page.$(term)).tap();else await page.hover(term);
  await page.waitForSelector('#pp-glossary-popup:not([hidden])');
  const definition=await page.$eval('#pp-glossary-definition',n=>n.textContent);
  assert.match(definition,/strategic framing/);assert.match(definition,/not a theorem/);assert.match(definition,/every strategic pillar is proved/);
  assert.ok(await page.$eval('#pp-glossary-popup',n=>{const r=n.getBoundingClientRect();return r.left>=0&&r.right<=innerWidth&&r.top>=0&&r.bottom<=innerHeight;}));
  await page.screenshot({path:fileURLToPath(new URL(mobile?'mobile.png':'desktop.png',out))});
  if(!mobile){await page.keyboard.press('Escape');await page.waitForFunction(()=>document.querySelector('#pp-glossary-popup').hidden);await page.focus(term);await page.waitForSelector('#pp-glossary-popup:not([hidden])');}
  await page.click('#pp-glossary-full');await page.waitForFunction(()=>location.hash==='#living-proof');
  assert.ok(await page.$eval('[data-entry="living-proof"]',n=>n.getClientRects().length>0));
  rows.push({viewport:mobile?'390px touch':'1200px desktop hover and keyboard',actual_browser_html_sha256:hash(expectedHTML),actual_browser_runtime_sha256:hash(expectedJS),new_source_visible:true,qualified_popup:true,full_entry:true,passed:true});
  await page.close();
 }
 assert.deepEqual(errors,[]);assert.deepEqual(blocked,[]);
 fs.writeFileSync(new URL('receipt.json',out),JSON.stringify({scope:'Actual local compiled Worker HTML/runtime. Only the short trigger sentence is injected in the browser; no product source or dictionary is replaced. No public requests.',bundle_sha256:hash(fs.readFileSync(new URL('dashboard/dist/index.js',root))),rows,errors,blocked,verdict:'PASS'},null,2)+'\n');
 console.log('PASS: Living Proof stable source and qualified popup on desktop hover, keyboard and 390px touch; actual compiled HTML/runtime hashes match; full-entry navigation works.');
}finally{if(browser)await browser.close();await new Promise(resolve=>server.close(resolve));}
