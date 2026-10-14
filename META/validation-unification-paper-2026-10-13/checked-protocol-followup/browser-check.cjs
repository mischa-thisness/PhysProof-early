const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const puppeteer = require(process.env.PUPPETEER_MODULE || 'puppeteer');
const root = process.cwd();
const out = __dirname;
const url = process.argv[2] || 'file://' + path.join(root,'Papers/validation-as-proof/index.html');
(async()=>{
 const browser=await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-dev-shm-usage','--disable-gpu']});
 const checks=[],errors=[];
 const ok=(name,value)=>{assert.ok(value,name);checks.push(name);console.log('PASS '+name);};
 try {
  const page=await browser.newPage();page.on('pageerror',e=>errors.push(e.message));
  for (const width of [1440,390]) for(const theme of ['light','dark']) {
   await page.setViewport({width,height:1000});await page.goto(url,{waitUntil:'networkidle0'});
   await page.evaluate(t=>document.documentElement.dataset.theme=t,theme);
   ok('milestone and six connections '+width+' '+theme,await page.$$eval('#unification .vp-connection',x=>x.length===6));
   ok('no horizontal overflow '+width+' '+theme,await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
   await page.$eval('#unification',e=>e.scrollIntoView({behavior:'instant',block:'start'}));
   await page.screenshot({path:path.join(out,'paper-'+width+'-'+theme+'.png')});
   await page.$eval('.vp-connection summary',e=>e.focus());await page.keyboard.press('Enter');
   ok('keyboard disclosure closes '+width+' '+theme,await page.$eval('.vp-connection',e=>!e.open));
   await page.keyboard.press('Enter');
   ok('keyboard disclosure opens '+width+' '+theme,await page.$eval('.vp-connection',e=>e.open));
   if(theme==='light') { await (await page.$('.vp-connection')).screenshot({path:path.join(out,'paper-quantum-'+width+'.png')}); await (await page.$('.vp-milestone-list')).screenshot({path:path.join(out,'paper-ledger-'+width+'.png')}); }
   ok('source links retain fallback '+width+' '+theme,await page.$$eval('#unification [data-lean-file]',els=>els.length>=16&&els.every(e=>e.tagName==='A'&&e.href.includes('/api/file?path=PhysProof/'))));
  }
  ok('completed finite-model bridge with open goals',await page.$eval('#unification',e=>e.textContent.includes('Established in the finite models: connect representations')&&e.textContent.includes('Open: share the physical inputs')&&e.textContent.includes('Open: certify executable predictions')&&e.textContent.includes('Open: test the common account')&&!e.querySelector('#vp-bridge-progress').textContent.includes('In progress')));
  ok('new source anchors present',await page.$$eval('#unification [data-lean-file]',els=>els.some(e=>e.dataset.leanFile.endsWith('HOMMeasurementBridge.lean')&&e.dataset.leanLine==='220')&&els.some(e=>e.dataset.leanFile.endsWith('Unified.lean')&&e.dataset.leanLine==='237')));
  ok('no runtime errors',errors.length===0);
  fs.writeFileSync(path.join(out,'browser-check.json'),JSON.stringify({url,checks,errors},null,2));
 }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
