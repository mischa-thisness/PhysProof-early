// The shipped SPA HTML with locally calculated metrics. --serve keeps a read-only
// preview open for manual browser inspection; the default runs interaction tests.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';
import puppeteer from 'puppeteer';
import { buildSpaHtml } from '../dashboard/src/html/shell.js';

const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const metrics=JSON.parse(execFileSync('python3',['scripts/compute-universe-metrics.py','--local'],{cwd:root,encoding:'utf8',maxBuffer:20*1024*1024}));
const db=JSON.parse(fs.readFileSync(path.join(root,'.sorry-db'),'utf8'));
const state={state:{sorry_db:db},sessions:[],events:[],universeMetrics:metrics,lastSync:metrics.computed_at};
const html=buildSpaHtml();
const server=http.createServer((req,res)=>{
  const u=new URL(req.url,'http://localhost');
  res.setHeader('Cache-Control','no-store');
  if (u.pathname.startsWith('/api/')) {
    res.setHeader('Content-Type','application/json');
    if(u.pathname==='/api/state') return res.end(JSON.stringify(state));
    if(u.pathname==='/api/universe-metrics') return res.end(JSON.stringify(metrics));
    if(u.pathname==='/api/file') {
      const f=u.searchParams.get('path');
      if(f&&/^PhysProof\/[\w/-]+\.lean$/.test(f)&&fs.existsSync(path.join(root,f))) {
        res.setHeader('Content-Type','text/plain');return res.end(fs.readFileSync(path.join(root,f)));
      }
      res.statusCode=404;return res.end('{}');
    }
    return res.end('{}');
  }
  res.setHeader('Content-Type','text/html');res.end(html);
});
const serve=process.argv.includes('--serve');
await new Promise(resolve=>server.listen(serve?18794:0,'127.0.0.1',resolve));
const base='http://127.0.0.1:'+server.address().port;
console.log('Physics metrics preview: '+base+'/progress');
if(!serve) {
  let browser;
  try {
    const opts={headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu']};
    if(!fs.existsSync(puppeteer.executablePath())) opts.executablePath=puppeteer.executablePath('chrome');
    browser=await puppeteer.launch(opts);
    const page=await browser.newPage(), errors=[];
    page.on('pageerror',e=>errors.push(e.message));
    await page.setRequestInterception(true);
    page.on('request',req=>{
      if(new URL(req.url()).origin===base) return req.continue();
      if(req.resourceType()==='script') return req.respond({contentType:'application/javascript',body:''});
      if(req.resourceType()==='stylesheet') return req.respond({contentType:'text/css',body:''});
      return req.abort();
    });
    await page.setViewport({width:1380,height:1000});
    await page.goto(base+'/progress',{waitUntil:'domcontentloaded'});
    await page.waitForSelector('.pm-pill');
    assert.equal(await page.$$eval('.pm-pill',els=>els.length),5);
    await page.locator('.pm-pill[onclick*="spectral"]').click();
    await page.waitForSelector('#physics-metrics-modal[style*="flex"]');
    assert.match(await page.$eval('#pm-title',e=>e.textContent),/connected/);
    assert.match(await page.$eval('.pm-stamp',e=>e.textContent),/UTC/);
    await page.locator('[data-pm-example="bridge"]').click();
    assert.match(await page.$eval('#pm-example',e=>e.textContent),/0\.4384/);
    await page.locator('[data-pm-example="ring"]').click();
    assert.match(await page.$eval('#pm-example',e=>e.textContent),/stays connected/);
    await page.locator('#pm-tab-entropy').click();
    assert.equal(await page.$$eval('.pm-spectrum-bars span',els=>els.length),24);
    assert.match(await page.$eval('.pm-hero',e=>e.textContent),/effective modes/);
    await page.locator('#pm-tab-darwinism').click();
    await page.focus('#pm-threshold');await page.keyboard.press('End');
    const max=metrics.darwinism.max_redundancy;
    const atMax=Object.entries(metrics.darwinism.dependent_histogram).reduce((n,[r,c])=>n+(Number(r)>=max?c:0),0);
    assert.match(await page.$eval('#pm-threshold-result',e=>e.textContent),new RegExp('^'+atMax+' of '));
    await page.locator('#pm-tab-kolmogorov').click();
    assert.match(await page.$eval('.pm-report',e=>e.textContent),/mean module ratio/);
    await page.locator('#pm-tab-energy').click();
    await page.locator('#pm-watts').fill('90');
    const expected=(90*3*metrics.energy.session_count/metrics.energy.total_proofs/1000).toLocaleString('en-US',{maximumFractionDigits:3});
    assert.match(await page.$eval('#pm-energy-result',e=>e.textContent),new RegExp('^'+expected.replace('.','\\.')));
    await page.focus('#pm-watts');await page.keyboard.down('Control');await page.keyboard.press('A');await page.keyboard.up('Control');await page.keyboard.press('Backspace');
    assert.match(await page.$eval('#pm-energy-result',e=>e.textContent),/Enter valid assumptions/);
    await page.locator('#pm-watts').fill('-5');
    assert.match(await page.$eval('#pm-energy-result',e=>e.textContent),/Enter valid assumptions/);
    await page.keyboard.press('Escape');
    assert.equal(await page.$eval('#physics-metrics-modal',e=>getComputedStyle(e).display),'none');
    assert.equal(await page.$eval('.pm-pill[onclick*="spectral"]',e=>document.activeElement===e),true,'Escape restores the original trigger');
    await page.setViewport({width:380,height:820});
    await page.waitForFunction(()=>_wasPhone===true);
    assert.equal(await page.$$eval('.pm-pill',els=>els.length),5,'breakpoint redraw retains all metrics');
    await page.locator('#stats-toggle-btn').click();
    await page.locator('.pm-pill[onclick*="spectral"]').click();
    for(const key of ['spectral','entropy','darwinism','kolmogorov','energy']) {
      await page.locator('#pm-tab-'+key).click();
      assert.equal(await page.$eval('.pm-report',e=>e.scrollWidth<=e.clientWidth+1),true,key+' report fits on mobile');
      assert.equal(await page.$eval('#pm-tab-'+key,e=>e.getBoundingClientRect().height>=44),true,'touch target');
    }
    await page.keyboard.press('Escape');
    await page.setViewport({width:1380,height:1000});
    await page.waitForFunction(()=>_wasPhone===false);
    assert.equal(await page.$$eval('.pm-pill',els=>els.length),5,'return to desktop retains all metrics');
    assert.deepEqual(errors,[]);
    console.log('PASS: five reports, graph examples, threshold slider, energy assumptions, keyboard close/focus, and 380px layout');
  } finally {
    if(browser) await browser.close();
    await new Promise(resolve=>server.close(resolve));
  }
}
