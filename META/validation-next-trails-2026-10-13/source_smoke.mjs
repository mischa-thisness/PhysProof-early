import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import vm from 'node:vm';
import {spawn} from 'node:child_process';
import {pathToFileURL, fileURLToPath} from 'node:url';
import {createRequire} from 'node:module';
import assert from 'node:assert/strict';
const here=path.dirname(fileURLToPath(import.meta.url)), root=path.resolve(here,'../..');
const staged=path.resolve(process.argv[2]);
const {buildSpaHtml}=await import(pathToFileURL(path.join(staged,'dashboard/src/html/shell.js')));
const {VALIDATION_REPORT_JS}=await import(pathToFileURL(path.join(staged,'dashboard/src/html/validation-report.js')));
const html=buildSpaHtml(); let scripts=0;
for(const match of html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi)) if(match[1].trim()){new vm.Script(match[1]);scripts++;}
console.log('PASS changed source shell syntax: '+scripts+' inline scripts');
const catalogue=JSON.parse(fs.readFileSync(path.join(staged,'dashboard/src/data/unified-validation.json')));
const ctx=vm.createContext({console,esc:x=>String(x??'').replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('\"','&quot;')});vm.runInContext(VALIDATION_REPORT_JS,ctx);
ctx.evEvidence={status:'ready',rows:catalogue.rows};
const fragment=ctx.evReviewedAdvances();
const popup='<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><style>:root{--text:#20252b;--border:#69717c;--text3:#444}body{font:14px system-ui;margin:16px}main{max-width:920px;margin:auto}a{color:#0751a5}summary:focus-visible,a:focus-visible{outline:2px solid blue}a,p{overflow-wrap:anywhere}</style></head><body><main>'+fragment+'</main></body></html>';
const server=http.createServer((req,res)=>{
 if(req.url==='/review-fragment'){res.setHeader('Content-Type','text/html');return res.end(popup);}
 if(/\.(?:js|json)(?:\?|$)/.test(req.url)){res.statusCode=404;return res.end('Resource outside this source-shell fixture');}
 if(req.url==='/atlas'){res.statusCode=404;return res.end('Atlas outside this source-shell fixture');}
 if(req.url.startsWith('/api/')){res.setHeader('Content-Type','application/json');return res.end('{}');}
 res.setHeader('Content-Type','text/html');res.end(html);
});
await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
const url='http://127.0.0.1:'+server.address().port;
try{
 const code=await new Promise(resolve=>{const p=spawn(process.execPath,[path.join(root,'tests/dashboard-smoke.js'),'--url',url,'--skip-server'],{cwd:root,stdio:['ignore','pipe','pipe']});p.stdout.pipe(process.stdout);p.stderr.pipe(process.stderr);p.on('exit',resolve);});
 assert.equal(code,0,'source-shell dashboard smoke');
 const require=createRequire(path.join(root,'tests/package.json')),puppeteer=require('puppeteer');
 let executablePath=process.env.PUPPETEER_EXECUTABLE_PATH||puppeteer.executablePath();if(!fs.existsSync(executablePath))executablePath=puppeteer.executablePath('chrome');
 const browser=await puppeteer.launch({headless:true,executablePath,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage']});
 try{
  console.log('Fragment browser: '+await browser.version());
  const page=await browser.newPage();const errors=[];page.on('pageerror',e=>errors.push(e.message));
  await page.setViewport({width:1280,height:1000});await page.goto(url+'/review-fragment');
  assert.equal(await page.$$eval('article details',r=>r.length),6);
  await page.focus('article:nth-of-type(5) summary');await page.keyboard.press('Space');
  assert.equal(await page.$eval('article:nth-of-type(5) details',e=>e.open),true);
  assert.match(await page.$eval('article:nth-of-type(5)',e=>e.textContent),/six-Pauli-input average/);
  assert.match(await page.$eval('article:nth-of-type(5)',e=>e.textContent),/postselection justification/);
  await page.$eval('article:nth-of-type(6) summary',e=>e.click());
  assert.match(await page.$eval('article:nth-of-type(6)',e=>e.textContent),/single-use, perfect-decoding theorem/);
  await new Promise(resolve=>setTimeout(resolve,200));
  const desktopHeight=await page.evaluate(()=>document.documentElement.scrollHeight);
  await page.setViewport({width:1280,height:desktopHeight});
  await new Promise(resolve=>setTimeout(resolve,200));
  await page.screenshot({path:path.join(here,'review-cards-desktop.png')});
  await page.setViewport({width:390,height:844,isMobile:true,hasTouch:true});await page.goto(url+'/review-fragment');
  await page.tap('article:nth-of-type(6) summary');
  assert.equal(await page.$eval('article:nth-of-type(6) details',e=>e.open),true);
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
  assert.match(await page.$eval('[data-ev-model-law="hom"]',e=>e.textContent),/remain unreviewed/);
  assert.doesNotMatch(await page.$eval('[data-ev-model-law="hom"]',e=>e.textContent),/Reviewed derivation trail/);
  await new Promise(resolve=>setTimeout(resolve,200));
  await page.screenshot({path:path.join(here,'review-cards-phone.png'),fullPage:true});
  assert.deepEqual(errors,[]);console.log('PASS six real review cards; keyboard disclosure, touch disclosure, phone width, exact protocol limits and separate unreviewed HOM model note');
 }finally{await browser.close();}
}finally{await new Promise(resolve=>server.close(resolve));}
