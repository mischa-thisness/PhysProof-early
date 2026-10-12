// Read-only browser fixtures exercise the actual locally bundled glossary/runtime.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
const meta=path.dirname(fileURLToPath(import.meta.url)), root=path.resolve(meta,'../..');
const puppeteer=createRequire(path.join(root,'tests/dashboard-smoke.js'))('puppeteer').default;
const base='http://127.0.0.1:18848', shots=path.join(meta,'screenshots');fs.mkdirSync(shots,{recursive:true});
const env={...process.env};delete env.VK_LOADER_DRIVERS_SELECT;delete env.VK_LOADER_DRIVERS_DISABLE;
const launch={headless:true,env,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--disable-gpu-compositing']};
if(!puppeteer.configuration.executablePath&&!fs.existsSync(puppeteer.executablePath()))launch.executablePath=puppeteer.executablePath('chrome');
const browser=await puppeteer.launch(launch), errors=[];
try {
 const page=await browser.newPage();page.on('pageerror',e=>errors.push(String(e)));
 await page.setRequestInterception(true);page.on('request',r=>{const u=new URL(r.url());if(u.origin!==base&&!['data:','blob:'].includes(u.protocol)){if(r.resourceType()==='script')return r.respond({contentType:'application/javascript',body:''});if(r.resourceType()==='stylesheet')return r.respond({contentType:'text/css',body:''});return r.abort();}r.continue();});
 await page.setViewport({width:1280,height:940});await page.goto(base+'/glossary',{waitUntil:'domcontentloaded'});await page.waitForFunction(()=>window.PPGlossary?.pending===0);
 for(const id of ['conditional-expectation','heat-bath','correlation'])assert.ok(await page.$('[data-entry="'+id+'"]'));
 await page.type('#glossary-search','conditional expectation');await page.waitForFunction(()=>!document.querySelector('[data-entry="conditional-expectation"]').hidden);
 await page.$eval('#conditional-expectation',n=>n.scrollIntoView({block:'start'}));await page.screenshot({path:path.join(shots,'conditional-expectation-desktop.png')});
 await page.click('#glossary-search-clear');
 // Newly injected prose is a browser-only reader fixture, not repository source.
 await page.evaluate(()=>{const p=document.createElement('p');p.id='wilson-review-fixture';p.textContent='Conditional expectation, heat-bath and covariance belong to this finite-volume review.';p.style.cssText='position:fixed;top:8px;left:8px;right:8px;background:white;color:black;padding:18px;z-index:10000';document.body.append(p);window.PPGlossary.annotate(p);});
 await page.waitForFunction(()=>document.querySelectorAll('#wilson-review-fixture [data-pp-glossary]').length===3);
 assert.deepEqual(await page.$$eval('#wilson-review-fixture [data-pp-glossary]',ns=>ns.map(n=>n.dataset.ppGlossary)),['conditional-expectation','heat-bath','correlation']);
 await page.hover('#wilson-review-fixture [data-pp-glossary="conditional-expectation"]');await page.waitForSelector('#pp-glossary-popup:not([hidden])');
 let text=await page.$eval('#pp-glossary-definition',n=>n.textContent);assert.match(text,/unique up to equality almost everywhere/);assert.match(text,/outside/);assert.match(text,/mixing or a spectral gap/);
 await page.keyboard.press('Escape');await page.focus('#wilson-review-fixture [data-pp-glossary="heat-bath"]');await page.waitForSelector('#pp-glossary-popup:not([hidden])');
 text=await page.$eval('#pp-glossary-definition',n=>n.textContent);assert.match(text,/randomly updated equilibrium sample/);assert.match(text,/configuration space is continuous/);assert.match(text,/At nonzero coupling plain Haar replacement is not generally/);
 await page.keyboard.press('Tab');assert.equal(await page.evaluate(()=>document.activeElement.id),'pp-glossary-close');await page.keyboard.press('Tab');assert.equal(await page.evaluate(()=>document.activeElement.id),'pp-glossary-full');await page.keyboard.press('Escape');
 await page.focus('#wilson-review-fixture [data-pp-glossary="correlation"]');await page.waitForSelector('#pp-glossary-popup:not([hidden])');text=await page.$eval('#pp-glossary-definition',n=>n.textContent);assert.match(text,/finite second moments/);assert.match(text,/when both are nonzero/);await page.keyboard.press('Escape');
 console.log('PASS: actual new definitions, scoped search result, three intended match IDs, desktop hover, keyboard tab/Escape and complete scope in popups.');
 await page.setViewport({width:390,height:844,isMobile:true,hasTouch:true,deviceScaleFactor:1});
 await page.goto(base+'/glossary',{waitUntil:'domcontentloaded'});await page.waitForFunction(()=>window.PPGlossary?.pending===0);
 await page.evaluate(()=>{const p=document.createElement('p');p.id='wilson-review-fixture';p.textContent='Heat-bath';p.style.cssText='position:fixed;top:8px;left:8px;right:8px;background:white;color:black;padding:18px;z-index:10000';document.body.append(p);window.PPGlossary.annotate(p);});
 await page.waitForSelector('#wilson-review-fixture [data-pp-glossary="heat-bath"]');await page.tap('#wilson-review-fixture [data-pp-glossary="heat-bath"]');await page.waitForSelector('#pp-glossary-popup:not([hidden])');
 assert.ok(await page.$eval('#pp-glossary-popup',n=>{const r=n.getBoundingClientRect();return r.left>=0&&r.right<=innerWidth&&r.top>=0&&r.bottom<=innerHeight;}));
 await page.screenshot({path:path.join(shots,'heat-bath-mobile-popup.png')});await page.tap('#pp-glossary-close');assert.equal(await page.$eval('#pp-glossary-popup',n=>n.hidden),true);
 assert.deepEqual(errors,[]);console.log('PASS: new heat-bath touch popup fits 390px viewport, accessible close, no browser errors. Screenshots retained.');
} finally {await browser.close();}
