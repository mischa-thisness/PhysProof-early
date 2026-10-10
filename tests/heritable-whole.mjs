// Whole-page contract for the authored paper; use --url for deployed readback.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath, pathToFileURL} from 'node:url';
import {createRequire} from 'node:module';
const require = createRequire(import.meta.url);
const puppeteer = require('puppeteer');
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2), urlIndex = args.indexOf('--url');
const url = urlIndex < 0 ? pathToFileURL(path.join(root,'Papers/heritable-whole/index.html')).href : args[urlIndex+1];
const out = path.join(root,'.render-out/heritable-whole');
fs.mkdirSync(out,{recursive:true});
const launch = {headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']};
const browserConfig = puppeteer.default?.configuration || {};
if (!process.env.PUPPETEER_EXECUTABLE_PATH && !browserConfig.executablePath && browserConfig.defaultBrowser === 'chrome' && !browserConfig.chrome?.version && !fs.existsSync(puppeteer.executablePath())) launch.executablePath = puppeteer.executablePath('chrome');
const browser = await puppeteer.launch(launch);
let checks = 0;
const check = (condition,label) => { assert.ok(condition,label); checks++; console.log('PASS '+label); };
try {
  const page = await browser.newPage();
  const errors = [];
  page.on('pageerror',error=>errors.push(error.message));
  await page.setViewport({width:1360,height:1000});
  await page.goto(url,{waitUntil:'domcontentloaded',timeout:60000});
  await page.waitForFunction(()=>!!window.PP_HERITABLE);
  const structure = await page.evaluate(()=>{
    const ids=[...document.querySelectorAll('[id]')].map(x=>x.id);
    return {title:document.title, figures:document.querySelectorAll('.hw-figure').length,
      broken:[...document.querySelectorAll('.hw-publication a[href^="#"]')].map(a=>a.hash).filter(h=>h.length>1&&!document.getElementById(decodeURIComponent(h.slice(1)))) ,
      duplicateIds:ids.filter((id,i)=>ids.indexOf(id)!==i),
      references:document.querySelectorAll('[id^="ref-"]').length,
      thresholdStars:[...document.querySelectorAll('.hw-manuscript sub')].filter(e=>e.textContent==='*').length,
      iframes:document.querySelectorAll('.hw-publication iframe').length,
      youtubeIframes:[...document.querySelectorAll('iframe[src]')].filter(frame=>/youtube(?:-nocookie)?\.com/.test(frame.src)).length,
      placeholders:/<!-- (?:INLINE:|FIGURE:)/.test(document.documentElement.innerHTML)};
  });
  check(structure.title.includes('The Heritable Whole'),'paper title');
  check(structure.figures===4,'four placed figures');
  check(structure.references===21,'all 21 reference anchors');
  check(structure.thresholdStars===3,'all three mathematical threshold subscripts survive Markdown emphasis parsing');
  check(structure.broken.length===0,'internal links resolve: '+JSON.stringify(structure.broken));
  check(structure.duplicateIds.length===0,'unique document IDs: '+JSON.stringify(structure.duplicateIds));
  check(!structure.placeholders,'all figure assets resolved');
  check(structure.iframes===0&&structure.youtubeIframes===0,'video waits for reader action (authored paper and all YouTube frames)');
  const model = await page.evaluate(()=>{
    const m=window.PP_HERITABLE;
    const states=Array.from({length:31},(_,i)=>m.copyState(i));
    let invalid=false; try{m.discoveryProbability(-1,2);}catch(e){invalid=e instanceof RangeError;}
    return {zero:m.discoveryProbability(0,100),initial:m.populationFraction(.2,.02,0),
      half:m.populationFraction(.2,.02,m.timeToHalf(.2,.02)),
      huge:m.populationFraction(100,.02,100),small:m.populationFraction(-100,.02,100),
      immutable:states.every(s=>s.distinctGenotypes===1&&s.parent.join('')==='ACGT'),
      final:states[30].abundance,negative:m.interactionContrast(0,60,60,90),invalid};
  });
  check(model.zero===0&&model.invalid,'discovery boundary and invalid-input contract');
  check(Math.abs(model.initial-.02)<1e-12&&Math.abs(model.half-.5)<1e-12,'seed and half-time identities');
  check(model.huge===1&&model.small===0,'stable logistic extreme parameters');
  check(model.immutable&&model.final===4,'all 31 copy states preserve one genotype');
  check(model.negative===-30,'negative interaction is representable');
  await page.$eval('#hw-copy-step',e=>e.click());
  check((await page.$eval('#hw-copy-operation',e=>e.textContent)).includes('1 / 30'),'copy control advances one operation');
  await page.$eval('#hw-copy-reset',e=>e.click());
  check((await page.$eval('#hw-copy-abundance',e=>e.textContent))==='1','copy reset restores initial abundance');
  for (const width of [1360,650,360]) {
    await page.setViewport({width,height:1000});
    check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'no page overflow at '+width+'px');
    await page.screenshot({path:path.join(out,'paper-'+width+'.png')});
  }
  await page.emulateMediaFeatures([{name:'prefers-reduced-motion',value:'reduce'}]);
  check((await page.$eval('#hw-copy-play',e=>e.getAttribute('aria-pressed')))==='false','animation starts paused under reduced motion');
  await page.emulateMediaType('print');
  const printed=await page.evaluate(()=>({controls:[...document.querySelectorAll('.hw-figure .hw-js')].every(e=>getComputedStyle(e).display==='none'),static:[...document.querySelectorAll('.hw-figure .hw-print')].every(e=>getComputedStyle(e).display!=='none')}));
  check(printed.controls&&printed.static,'print uses static figure versions');
  check(errors.length===0,'no uncaught page errors: '+JSON.stringify(errors));
  const nojs=await browser.newPage();await nojs.setJavaScriptEnabled(false);await nojs.setViewport({width:360,height:844});await nojs.goto(url,{waitUntil:'domcontentloaded',timeout:60000});
  check(await nojs.evaluate(()=>[...document.querySelectorAll('.hw-figure .hw-nojs')].every(e=>getComputedStyle(e).display!=='none')),'static illustrations survive disabled JavaScript');
  const receipt={checked_at:new Date().toISOString(),url,checks,errors,structure,model};
  fs.writeFileSync(path.join(out,'paper-check.json'),JSON.stringify(receipt,null,2)+'\n');
  console.log('PASS '+checks+' whole-paper assertions; receipt '+path.join(out,'paper-check.json'));
} finally { await browser.close(); }
