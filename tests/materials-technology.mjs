import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
import {fileURLToPath,pathToFileURL} from 'node:url';
const require=createRequire(import.meta.url),puppeteer=require('puppeteer');
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const args=process.argv.slice(2),ui=args.indexOf('--url');
const url=ui>=0?args[ui+1]:pathToFileURL(path.join(root,'Papers/materials-technology/index.html')).href;
const out=path.join(root,'.render-out/materials-technology');fs.mkdirSync(out,{recursive:true});
const opts={headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']};
const config=puppeteer.default?.configuration||{};
if(!process.env.PUPPETEER_EXECUTABLE_PATH&&!config.executablePath&&config.defaultBrowser==='chrome'&&!config.chrome?.version&&!fs.existsSync(puppeteer.executablePath()))opts.executablePath=puppeteer.executablePath('chrome');
const browser=await puppeteer.launch(opts);let checks=0;
const check=(x,s)=>{assert.ok(x,s);checks++;console.log('PASS '+s);};
try{
 const p=await browser.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.message));
 await p.setViewport({width:1440,height:1000});await p.goto(url,{waitUntil:'domcontentloaded'});await p.waitForFunction(()=>window.PP_MATERIALS,{timeout:10000});
 const math=await p.evaluate(()=>{const m=window.PP_MATERIALS;return {zero:m.circuitBits(2,0,20),base:m.circuitBits(2,1,4),four:m.circuitBits(4,2,3),heat:m.heat(300,1e12),boundary:m.fits(m.limit),below:m.fits(m.limit-1e-9),after:m.fits(2),self:m.selfCheck()};});
 check(math.zero===0&&math.base===8&&math.four===24,'entropy budget boundaries and units');
 check(Math.abs(math.heat.joules/1e-21-2.870978885078724)<1e-12&&Math.abs(math.heat.watts/1e-9-2.870978885078724)<1e-12,'Landauer energy-to-power unit conversion');
 check(!math.boundary&&math.below&&!math.after&&math.self.exactBoundary&&math.self.endpoints,'exact strict CHSH boundary and rational endpoint certificates');
 await p.click('[data-k="boundary"]');
 check((await p.$eval('#mp-chsh-verdict',e=>e.textContent)).includes('touches 2 exactly'),'boundary button reports strict failure');
 check((await p.$eval('#mp-interval-3',e=>e.textContent))==='[2.0000, 2.7000]','Hensen limiting interval displays exact boundary');
 await p.click('[data-k="2"]');check(await p.$eval('#mp-chsh-verdict',e=>e.dataset.state)==='outside','k=2 failure shown');
 await p.click('[data-k="1"]');check(await p.$eval('#mp-chsh-verdict',e=>e.dataset.state)==='inside','reset restores certificate');
 await p.$eval('#mp-uses',e=>{e.value='0';e.dispatchEvent(new Event('input',{bubbles:true}));});check(await p.$eval('#mp-circuit-result',e=>e.textContent)==='0 bits','slider updates zero-use circuit');
 await p.$eval('#mp-uses',e=>{e.value='1';e.dispatchEvent(new Event('input',{bubbles:true}));});
 await p.$eval('#mp-temp',e=>{e.value='1';e.dispatchEvent(new Event('input',{bubbles:true}));});
 check((await p.$eval('#mp-heat-result',e=>e.textContent)).startsWith('0.00957'),'temperature control reaches cryogenic floor');
 await p.$eval('#mp-temp',e=>{e.value='300';e.dispatchEvent(new Event('input',{bubbles:true}));});
 const dom=await p.evaluate(()=>{const main=document.querySelector('.mp-page'),ids=[...main.querySelectorAll('[id]')].map(e=>e.id);return {cards:main.querySelectorAll('.mp-card').length,rows:main.querySelectorAll('.mp-chart-row').length,duplicate:ids.filter((id,i)=>ids.indexOf(id)!==i),broken:[...main.querySelectorAll('a[href^="#"]')].filter(a=>!document.getElementById(a.hash.slice(1))).map(a=>a.hash),labels:[...main.querySelectorAll('input,select')].every(e=>main.querySelector(`label[for="${e.id}"]`)),title:document.title};});
 check(dom.cards===6&&dom.rows===10,'six application cards and ten experiment records');
 check(!dom.duplicate.length&&!dom.broken.length&&dom.labels,'unique IDs, resolving internal links and labeled inputs');
 // Resizing can put the stationary mouse over a glossary term. Dismiss that
 // unrelated hover state before screenshots and exercise reset as a real click.
 const clearHover=async()=>{await p.mouse.move(1,1);await p.keyboard.press('Escape');};
 for(const width of [1440,768,390,360]){await p.setViewport({width,height:1000});check(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'no horizontal page overflow at '+width);await p.evaluate(()=>window.scrollTo({top:0,behavior:'instant'}));await clearHover();await p.screenshot({path:path.join(out,'page-'+width+'.png')});}
 await p.$eval('#mp-k',e=>{e.value='3';e.dispatchEvent(new Event('input',{bubbles:true}));});check(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'maximum interval scale stays within page');check(await p.$eval('#mp-bar-8',e=>parseFloat(e.style.left)+parseFloat(e.style.width)<=100),'largest interval remains within plotting domain');await clearHover();await p.click('[data-k="1"]');
 check(await p.evaluate(()=>document.querySelector('#mp-k').value==='1'&&document.querySelector('#mp-chsh-verdict').dataset.state==='inside'),'reset after maximum interval scale restores original certificate');
 await p.setViewport({width:1440,height:1000});await p.$eval('#chsh-lab',e=>e.scrollIntoView({behavior:'instant'}));await p.screenshot({path:path.join(out,'chsh-desktop.png')});
 await p.setViewport({width:390,height:1000});await p.$eval('#chsh-lab',e=>e.scrollIntoView({behavior:'instant'}));await p.screenshot({path:path.join(out,'chsh-mobile.png')});
 await p.emulateMediaFeatures([{name:'prefers-reduced-motion',value:'reduce'}]);check(await p.evaluate(()=>getComputedStyle(document.documentElement).scrollBehavior)==='auto','reduced motion respected');
 const nojs=await browser.newPage();await nojs.setJavaScriptEnabled(false);await nojs.goto(url,{waitUntil:'domcontentloaded'});
 check(await nojs.evaluate(()=>document.querySelectorAll('.mp-card').length===6&&document.querySelectorAll('#mp-chsh-table tr').length===10&&getComputedStyle(document.querySelector('.mp-controls')).display==='none'),'complete prose, data and static examples without JavaScript');
 check(errors.length===0,'no uncaught browser errors');
 fs.writeFileSync(path.join(out,'browser-receipt.json'),JSON.stringify({url,checked_at:new Date().toISOString(),checks,errors,math,dom},null,2)+'\n');console.log('PASS '+checks+' materials paper checks');
}finally{await browser.close();}
