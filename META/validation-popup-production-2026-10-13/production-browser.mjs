import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import {createRequire} from 'node:module';
import {pathToFileURL} from 'node:url';
const root=process.cwd(), out=path.join(root,'META/validation-popup-production-2026-10-13/browser');
fs.mkdirSync(out,{recursive:true});
const require=createRequire(path.join(root,'tests/package.json'));
const puppeteer=require('puppeteer');
const {buildSpaHtml}=await import(pathToFileURL(path.join(root,'dashboard/src/html/shell.js')));
const {CLIENT_APP_JS: original}=await import(pathToFileURL(path.join(root,'dashboard/src/html/client-app.js')));
const candidate=original;
const normal=buildSpaHtml();assert.ok(normal.includes(original));const html=normal.replace(original,()=>candidate);
const catalogue=JSON.parse(fs.readFileSync('dashboard/src/data/unified-validation.json'));
const benchmark=JSON.parse(fs.readFileSync('data/experiment-benchmark.json'));
const producer=fs.readFileSync('scripts/push-dashboard.sh','utf8');
const projection=producer.match(/_EB_ROW_FIELDS = \(([\s\S]*?)\n            \)/);assert.ok(projection,'actual publisher projection');
const fields=Array.from(projection[1].matchAll(/'([^']+)'/g),m=>m[1]);
benchmark.experiments=benchmark.experiments.map(row=>Object.fromEntries(fields.filter(k=>Object.hasOwn(row,k)&&row[k]!==null&&row[k]!=='').map(k=>[k,row[k]])));
const captured=JSON.parse(fs.readFileSync('tests/fixtures/validation-production-records.json'));
for(const row of captured.experiments)assert.deepEqual(benchmark.experiments.find(r=>r.name===row.name&&r.source_path===row.source_path),row,'publisher projection matches live fixture');
const db=JSON.parse(fs.readFileSync('.sorry-db'));const items=[];
function walk(dir){for(const entry of fs.readdirSync(dir,{withFileTypes:true})){const p=path.join(dir,entry.name);if(entry.isDirectory())walk(p);else if(p.endsWith('.lean'))for(const line of fs.readFileSync(p,'utf8').split('\n')){const m=/^\s*theorem\s+(\w*_matches_derived\w*)\b/.exec(line);if(m)items.push({thm:m[1],file:p.slice('PhysProof/'.length)});}}}
walk('PhysProof/Validation');db.derived_bounds={count:items.length,items,files_with:new Set(items.map(i=>i.file)).size,files_total:100};
const state={state:{sorry_db:db,git_hash:'candidate'},sessions:[],events:[],lastSync:new Date().toISOString()};
let reviewDelay=0,fail=false;
const server=http.createServer(async(req,res)=>{const u=new URL(req.url,'http://localhost');res.setHeader('Cache-Control','no-store');
if(u.pathname.startsWith('/api/')){res.setHeader('Content-Type','application/json');
if(u.pathname==='/api/state')return res.end(JSON.stringify(state));
if(u.pathname==='/api/intelligence')return res.end(JSON.stringify({experiment_benchmark:benchmark}));
if(u.pathname==='/api/unified-validation'){if(reviewDelay)await new Promise(r=>setTimeout(r,reviewDelay));res.statusCode=fail?503:200;return res.end(JSON.stringify(fail?{}:catalogue));}
return res.end('{}');}
if(u.pathname.endsWith('.js')){res.setHeader('Content-Type','application/javascript');return res.end('');}
if(u.pathname.endsWith('.css')){res.setHeader('Content-Type','text/css');return res.end('');}
res.setHeader('Content-Type','text/html');res.end(html);});
await new Promise(r=>server.listen(0,'127.0.0.1',r));const base='http://127.0.0.1:'+server.address().port;
let browser;const errors=[];
try{
 const opts={headless:true,args:['--no-sandbox','--disable-dev-shm-usage','--disable-gpu']};
 if(!fs.existsSync(puppeteer.executablePath()))opts.executablePath=puppeteer.executablePath('chrome');
 browser=await puppeteer.launch(opts);const page=await browser.newPage();
 page.on('pageerror',e=>{errors.push(e.message);console.error('BROWSER ERROR',e.message);});await page.setRequestInterception(true);
 page.on('request',req=>{if(req.url().startsWith(base))return req.continue();return req.respond({status:200,contentType:req.resourceType()==='script'?'application/javascript':'text/css',body:''});});
 await page.setViewport({width:1440,height:1000});await page.goto(base+'/live',{waitUntil:'domcontentloaded'});
 await page.waitForFunction(()=>typeof showStatTip==='function');
 await page.evaluate(()=>loadIntelData());
 await page.waitForFunction(()=>intelData&&intelData.experiment_benchmark);
 assert.equal(await page.evaluate(()=>appData.state.sorry_db.derived_bounds.count),94);
 await page.locator('.pp-stat[onclick*="derived"]').click();
 await page.waitForFunction(()=>document.querySelector('#dv-review-summary')?.textContent.includes('20 reviewed bound rows'));
 const derived=await page.$eval('#derived-modal-body',e=>e.textContent);
 assert.match(derived,/94 named theorem markers/);assert.match(derived,/microscopic gap equation/);assert.equal(await page.$$eval('#dv-review-summary article',e=>e.length),4);
 await page.locator('#dv-review-summary details summary').click();
 await page.focus('#dv-review-summary details[open] a');
 await page.evaluate(()=>evLoadReviews());
 assert.equal(await page.evaluate(()=>document.activeElement.matches('#dv-review-summary details[open] a')),true,'refresh preserves focus inside an open details card');
 await page.screenshot({path:path.join(out,'derived-desktop.png')});
 await page.keyboard.press('Escape');
 reviewDelay=600;await page.locator('.pp-stat[onclick*="validation"]').click();
 await page.waitForSelector('#ev-query');await page.locator('#ev-query').fill('bcs_gap_ratio');
 await page.waitForFunction(()=>document.querySelector('#ev-selected-title')?.textContent.includes('BCS'));
 await page.focus('#ev-inspector [data-ev-source]');
 await page.waitForFunction(()=>document.querySelector('#ev-record-review')?.textContent.includes('Reviewed derivation trail'));
 assert.equal(await page.evaluate(()=>document.activeElement.hasAttribute('data-ev-source')),true);
 assert.match(await page.$eval('#ev-record-review',e=>e.textContent),/3.52/);
 assert.match(await page.$eval('#ev-record-review',e=>e.textContent),/microscopic/);
 await page.screenshot({path:path.join(out,'empirical-bcs-desktop.png')});
 for(const name of ['margolus_levitin_saturation_coefficient','buzek_hillery_universal_1to2_ceiling','lamas_linares_photon_cloning_fidelity']){
 await page.locator('#ev-query').fill(name);const expected=catalogue.rows.find(r=>r.name===name);await page.waitForFunction(limits=>document.querySelector('#ev-record-review')?.textContent.includes(limits),{},expected.review.limits);
 assert.ok((await page.$eval('#ev-record-review',e=>e.textContent)).includes(expected.review.limits));
 assert.equal(await page.$eval('#ev-record-review a',e=>e.getAttribute('href')),'/validation?experiment='+expected.id);
 }
 await page.setViewport({width:390,height:844});await page.screenshot({path:path.join(out,'empirical-phone.png')});
 assert.equal(await page.$eval('.ev-report',e=>e.scrollWidth<=e.clientWidth+1),true,'report fits phone');
 assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),true,'page fits phone');
 fail=true;reviewDelay=0;await page.evaluate(()=>evLoadReviews());
 assert.match(await page.$eval('#ev-review-summary',e=>e.textContent),/unavailable/);
 assert.doesNotMatch(await page.$eval('#ev-record-review',e=>e.textContent),/Reviewed derivation trail/);
 assert.deepEqual(errors,[]);
 console.log('PASS:94 markers,20 reviewed rows,four exact trails,desktop and390px layout,delayed fetch focus preservation,failed review fetch cannot promote evidence.');
}finally{if(browser)await browser.close();await new Promise(r=>server.close(r));}
