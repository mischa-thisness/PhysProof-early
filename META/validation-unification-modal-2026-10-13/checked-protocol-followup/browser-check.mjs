import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {createRequire} from 'node:module';
import assert from 'node:assert/strict';
const here=path.dirname(fileURLToPath(import.meta.url)), root=path.resolve(here,'../../..');
const require=createRequire(path.join(root,'tests/package.json')), puppeteer=require('puppeteer');
const url=process.env.MODAL_TEST_URL||'http://127.0.0.1:8796';
const catalogue=JSON.parse(fs.readFileSync(path.join(root,'dashboard/src/data/unified-validation.json')));
const benchmark=JSON.parse(fs.readFileSync(path.join(root,'data/experiment-benchmark.json')));
const browser=await puppeteer.launch({headless:true,executablePath:process.env.PUPPETEER_EXECUTABLE_PATH,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage']});
const errors=[];
async function fixture(page) {
  page.on('pageerror',e=>errors.push(e.stack));
  await page.setRequestInterception(true);
  page.on('request',r=>{
    const u=new URL(r.url());
    if(u.origin!==url) return r.respond({status:200,contentType:r.resourceType()==='script'?'application/javascript':'text/plain',body:''});
    if(u.pathname==='/api/unified-validation') return r.respond({status:200,contentType:'application/json',body:JSON.stringify(catalogue)});
    if(u.pathname==='/api/decl-index') return r.respond({status:503,contentType:'text/plain',body:'Declaration index outside this local source fixture'});
    if(u.pathname==='/api/file') {
      const file=u.searchParams.get('path');
      if(!file?.startsWith('PhysProof/')||file.includes('..')) return r.abort();
      return r.respond({status:200,contentType:'text/plain; charset=utf-8',body:fs.readFileSync(path.join(root,file),'utf8')});
    }
    if(u.pathname.startsWith('/api/')) return r.respond({status:200,contentType:'application/json',body:'{}'});
    return r.continue();
  });
}
try {
  console.log('Browser '+await browser.version()+'; actual bundled local Worker, local catalogue/Lean API fixture, unrelated APIs empty and remote assets stubbed.');
  for(const width of [1440,390]) {
    const page=await browser.newPage(); await fixture(page);
    await page.setViewport({width,height:1000,isMobile:width===390,hasTouch:width===390});
    await page.goto(url+'/',{waitUntil:'domcontentloaded'});
    await page.evaluate(b=>{intelData={experiment_benchmark:b};renderValidationModal();},benchmark);
    await page.waitForSelector('[data-ev-unification-count="reviewed"]');
    assert.equal(await page.$eval('[data-ev-unification-count="reviewed"]',e=>e.textContent),'22');
    assert.equal(await page.$eval('[data-ev-unification-count="audited"]',e=>e.textContent),'10');
    assert.equal(await page.$$eval('[data-ev-connection]',r=>r.length),6);
    const summary='[data-ev-connection="quantum"] summary';
    await page.$eval(summary,e=>e.scrollIntoView({block:'center'}));
    if(width===390) await page.tap(summary); else {await page.focus(summary);await page.keyboard.press('Space');}
    assert.equal(await page.$eval('[data-ev-connection="quantum"]',e=>e.open),true);
    await page.focus(summary);
    for(const status of ['loading','unavailable','ready']) {
      await page.evaluate((s,rows)=>{evEvidence={status:s,rows:s==='ready'?rows:[]};evRefreshReviews();},status,catalogue.rows);
      assert.equal(await page.$eval('[data-ev-connection="quantum"]',e=>e.open),true);
      assert.equal(await page.$eval(summary,e=>e===document.activeElement),true);
      assert.equal(await page.$$eval('[data-ev-unification-count]',e=>e.length),status==='ready'?3:0);
    }
    const sourcePath=width===1440?'PhysProof/Physics/Quantum/HOMMeasurementBridge.lean':'PhysProof/Validation/Unified.lean';
    const expectedDeclaration=width===1440?'operational_visibility':'unified_validation_with_quantum_protocols';
    const source='[data-ev-connection="quantum"] nav a[href="/?file='+encodeURIComponent(sourcePath)+'"]';
    await page.focus(source);
    await page.evaluate(()=>{evRefreshReviews();});
    assert.equal(await page.$eval(source,e=>e===document.activeElement),true);
    const targetPromise=new Promise(resolve=>page.once('popup',resolve));
    // Set interception before the query-string handler's delayed source request.
    await page.click(source);
    const popup=await targetPromise; await fixture(popup);
    await popup.waitForFunction(name=>document.querySelector('#lean-file-body')?.getAttribute('data-raw')?.includes(name),{timeout:20000},expectedDeclaration);
    assert.equal(new URL(popup.url()).searchParams.get('file'),sourcePath);
    assert.equal(await popup.$eval('#lean-file-modal',e=>getComputedStyle(e).display),'flex');
    await popup.close();await page.bringToFront();
    assert.ok(await page.$eval('.ev-unification',e=>e.scrollWidth<=e.clientWidth));
    assert.ok(await page.$eval('#validation-modal .modal-content',e=>e.scrollWidth<=e.clientWidth));
    for(const theme of ['light','dark']) {
      await page.evaluate(t=>document.documentElement.setAttribute('data-theme',t),theme);
      await page.$eval('.ev-unification',e=>e.scrollIntoView({block:'start'}));
      await new Promise(r=>setTimeout(r,200));
      await page.screenshot({path:path.join(here,'modal-'+width+'-'+theme+'.png')});
    }
    await page.$eval('.ev-unification-next',e=>e.scrollIntoView({block:'end'}));
    await new Promise(r=>setTimeout(r,200));
    await page.screenshot({path:path.join(here,'modal-'+width+'-lower.png')});
    await page.close();
    console.log('PASS '+width+'px: actual modal, six disclosures, keyboard/touch, loading/unavailable counts, focus/open state retention, source popup content, no modal overflow, light/dark captures');
  }
  assert.deepEqual(errors,[]);
  console.log('PASS zero browser page errors');
} finally {await browser.close();}
