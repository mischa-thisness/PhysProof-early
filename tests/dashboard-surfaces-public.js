// Publication checks: real public data and the rendered release, without fixtures.
const assert=require('node:assert/strict');
const fs=require('node:fs');
const puppeteer=require('puppeteer');
const base=process.argv[2]||'https://physproof.thisness.us';
const out=process.env.SURFACE_READBACK_DIR||'/tmp/surface-public-readback';
(async()=>{
  fs.mkdirSync(out,{recursive:true});
  const report={url:base,checked_at:new Date().toISOString(),checks:[]};
  for(const view of ['reach','experience','service']){
    const response=await fetch(base+'/api/analytics?days=30&view='+view);
    assert.equal(response.status,200);const data=await response.json();assert.equal(data.view,view);
    if(view==='reach'){assert.equal(data.series.length,30);assert.equal(Date.parse(data.range.end_exclusive)-Date.parse(data.range.start),30*86400000);}
    else assert.equal(data.status,'available');
    fs.writeFileSync(out+'/'+view+'.json',JSON.stringify(data,null,2)+'\n');report.checks.push(view+' public API');
  }
  const browser=await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']});
  try{
    const page=await browser.newPage(),errors=[];page.on('pageerror',e=>errors.push(e.message));
    await page.setViewport({width:1035,height:1092});await page.emulateMediaFeatures([{name:'prefers-reduced-motion',value:'reduce'}]);
    await page.goto(base+'/live',{waitUntil:'networkidle0'});
    await page.waitForFunction(()=>document.querySelector('.host-status-row')?.textContent.includes('CPU'));
    assert.equal(await page.$('.sysmetrics-widget'),null);
    await page.screenshot({path:out+'/live-header.png'});report.checks.push('real header sample rendered');
    await page.evaluate(()=>openCommandPalette(document.getElementById('logo-wrap')));await page.waitForSelector('#cmdk-input');await page.focus('#cmdk-input');await page.keyboard.down('Shift');await page.keyboard.press('Tab');await page.keyboard.up('Shift');assert.notEqual(await page.evaluate(()=>document.activeElement.id),'cmdk-input');await page.keyboard.press('Tab');assert.equal(await page.evaluate(()=>document.activeElement.id),'cmdk-input');await page.keyboard.press('Escape');report.checks.push('command palette focus wraps');
    await page.click('#logo-wrap');assert.match(await page.$eval('#logo-content',e=>e.textContent),/neither consciousness nor/);await page.keyboard.press('Escape');
    await page.click('#itfrombit-trigger');assert.match(await page.$eval('#itfrombit-content',e=>e.textContent),/Build checked/);await page.screenshot({path:out+'/it-from-bit.png'});await page.keyboard.press('Escape');
    await page.click('#host-status-slot button');assert.match(await page.$eval('#host-details-body',e=>e.textContent),/Swap in \/ out/);await page.keyboard.press('Escape');
    await page.evaluate(()=>showAnalytics());await page.waitForSelector('#analytics-canvas');await page.screenshot({path:out+'/analytics-reach.png'});
    await page.click('[data-analytics-view=experience]');await page.waitForFunction(()=>document.getElementById('analytics-content').textContent.includes('LCP p75'));await page.screenshot({path:out+'/analytics-experience.png'});
    await page.click('[data-analytics-view=service]');await page.waitForFunction(()=>document.getElementById('analytics-content').textContent.includes('Invocation outcomes'));await page.keyboard.press('Escape');report.checks.push('three analytics views render real responses');
    await page.evaluate(()=>openGlossary('honest-count',document.getElementById('logo-wrap')));
    await page.waitForSelector('#glossary-iframe');let frame;
    for(let i=0;i<100;i++){frame=page.frames().find(f=>f.url().includes('/glossary'));if(frame&&await frame.$('#glossary-search'))break;await new Promise(r=>setTimeout(r,100));}
    assert.ok(frame);await frame.waitForFunction(()=>document.getElementById('glossary-search-count').textContent==='Selected term');
    await page.focus('#glossary-modal .modal-close');await page.keyboard.press('Tab');await frame.waitForFunction(()=>document.activeElement.id==='glossary-search');
    await page.screenshot({path:out+'/glossary.png'});
    await page.click('#glossary-modal-changelog');assert.equal(await frame.$eval('.glossary-history',e=>e.open),true);
    await frame.focus('#glossary-search');await page.keyboard.press('Escape');await page.waitForFunction(()=>document.getElementById('glossary-modal').style.display==='none');assert.equal(await page.evaluate(()=>document.activeElement.id),'logo-wrap');
    report.checks.push('glossary deep link, Tab into iframe, changelog, Escape and focus return');assert.deepEqual(errors,[]);
    fs.writeFileSync(out+'/checks.json',JSON.stringify(report,null,2)+'\n');console.log('PASS: '+report.checks.join('; ')+'. No page errors.');
  }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
