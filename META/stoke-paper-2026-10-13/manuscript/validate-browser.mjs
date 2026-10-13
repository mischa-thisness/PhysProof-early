// Local reading-artifact check. The parent separately checks the bundled Worker routes.
import {createRequire} from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
import {pathToFileURL} from 'node:url';
const require=createRequire(path.resolve('tests/dashboard-smoke.js'));
const puppeteer=require('puppeteer');
const config=puppeteer.default?.configuration||{};
const launch={headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']};
if(!process.env.PUPPETEER_EXECUTABLE_PATH&&!config.executablePath&&config.defaultBrowser==='chrome'&&!config.chrome?.version&&!fs.existsSync(puppeteer.executablePath()))launch.executablePath=puppeteer.executablePath('chrome');
const output='META/stoke-paper-2026-10-13/manuscript';
const browser=await puppeteer.launch(launch);
const checks=[];
try {
 const page=await browser.newPage(); const errors=[];
 page.on('pageerror',error=>errors.push(error.message));
 for(const width of [1440,768,360]){
  await page.setViewport({width,height:1000});
  await page.goto(pathToFileURL(path.resolve('Papers/stochastic-superoptimization/index.html')).href,{waitUntil:'load'});
  await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
  assert.equal(await page.$eval('html',e=>e.scrollWidth),width,'viewport overflow');
  assert.equal(await page.$$eval('.pp-plg',e=>e.length),10);
  assert.equal(await page.$$eval('code .citations',e=>e.length),0);
  const click=async(selector)=>{await page.$eval(selector,e=>e.focus());await page.keyboard.press('Enter');};
  await click('[data-not-count="1"]');assert.match(await page.$eval('#not-status',e=>e.textContent),/wrong.*rejects/);assert.match(await page.$eval('#not-incumbent',e=>e.textContent),/^2 NOTs/);
  await click('[data-not-count="0"]');assert.match(await page.$eval('#not-incumbent',e=>e.textContent),/^0 NOTs/);
  await click('[data-not-count="2"]');assert.match(await page.$eval('#not-status',e=>e.textContent),/more expensive/);assert.match(await page.$eval('#not-incumbent',e=>e.textContent),/^0 NOTs/);
  await click('#not-reset');assert.match(await page.$eval('#not-incumbent',e=>e.textContent),/^2 NOTs/);
  await click('[data-plg-open="false"]');assert.equal(await page.$$eval('.pp-plg[open]',e=>e.length),0);
  await click('[data-plg-open="true"]');assert.equal(await page.$$eval('.pp-plg[open]',e=>e.length),10);
  await page.evaluate(()=>window.scrollTo({top:0,behavior:'instant'}));
  await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
  await page.screenshot({path:`${output}/screen-${width}.png`});
  if(width===360){await page.$eval('#not-lab',e=>e.scrollIntoView({behavior:'instant'}));await (await page.$('#not-lab')).screenshot({path:`${output}/example-360.png`});assert.ok(await page.$eval('.card-cost',e=>parseFloat(getComputedStyle(e).fontSize))>=12);}
  checks.push({width,no_horizontal_overflow:true,keyboard_not_path:true,expensive_rejection:true,reset:true,plain_language_expand_collapse:true});
 }
 await page.setJavaScriptEnabled(false);await page.reload({waitUntil:'load'});
 assert.equal(await page.$eval('#print-paper',e=>getComputedStyle(e).display),'none');
 assert.equal(await page.$eval('.lab-interactive',e=>getComputedStyle(e).display),'none');
 assert.equal(await page.$$eval('.pp-plg[open]',e=>e.length),10);
 assert.match(await page.$eval('.static-account',e=>e.textContent),/incumbent becomes 0/);
 assert.deepEqual(errors,[]);
 fs.writeFileSync(`${output}/browser-check.json`,JSON.stringify({status:'pass',browser:await browser.version(),scope:'Local self-contained file; public routing tested separately by parent',checks,no_javascript:{controls_hidden:true,static_walkthrough:true,ten_plain_language_sections_open:true},page_errors:errors},null,2)+'\n');
 console.log('Local browser checks passed at1440,768,360; keyboard,PLG,noJS,overflow,code-citations.');
}finally{await browser.close();}
