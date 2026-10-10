// Behavior and failure-mode checks for all six Honest Ledger surfaces.
const assert=require('node:assert/strict'),fs=require('node:fs'),puppeteer=require('puppeteer');
const base=process.argv[2]||'http://127.0.0.1:8799',out=process.env.LEDGER_TEST_OUTPUT||'/tmp/physproof-ledger-deploy';
(async()=>{
 const browser=await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']});
 const checks=[],errors=[];function ok(name,value){assert.ok(value,name);checks.push(name);console.log('PASS '+name);}
 try{
 const p=await browser.newPage();p.on('pageerror',e=>errors.push(e.message));
 await p.evaluateOnNewDocument(()=>{localStorage.setItem('physproof_welcome_dismissed','1');localStorage.setItem('theme','dark');});
 await p.setRequestInterception(true);p.on('request',r=>{if(!r.url().startsWith(base)&&r.resourceType()==='script')r.respond({status:200,contentType:'text/javascript',body:''});else r.continue();});
 for(const width of [1288,390,768,320]){
  await p.setViewport({width,height:1000});
  for(const [route,selector] of [['/sorrys','.sorry-card'],['/falsifiers','.fals-record'],['/honest-history','.honest-chart'],['/axiom-simulator','.ax-row'],['/validation','.uv-dot'],['/openai-math','.family'],['/astra-nature','.story-sheet h1']]){
   await p.goto(base+route,{waitUntil:'networkidle0'});await p.waitForSelector(selector,{timeout:15000});
   ok(route+' fits '+width,await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
   if(route!=='/astra-nature')ok(route+' has six ledger links '+width,await p.$$eval('.ledger-nav a',n=>n.length===6));
   if(width===1288||width===390)await p.screenshot({path:out+'/'+route.slice(1)+'-'+width+'.png'});
  }
 }
 await p.setViewport({width:1288,height:1000});
 await p.goto(base+'/falsifiers',{waitUntil:'networkidle0'});await p.waitForSelector('.fals-record');
 const counts=await p.evaluate(()=>({total:intelData.experiment_benchmark.experiments.length,flagged:intelData.experiment_benchmark.experiments.filter(r=>r.pass===false).length}));
 ok('all benchmark rows available',await p.$$eval('.fals-record',n=>n.length)===counts.total);
 await p.select('#fals-status','flagged');ok('flag filter matches data',await p.$$eval('.fals-record',n=>n.length)===counts.flagged);await p.click('.fals-record summary');ok('expanded row marker renders as a minus',await p.$eval('.fals-record[open] summary',e=>getComputedStyle(e,'::before').content==='"-"'));ok('flagged evidence has source link',!!await p.$('.fals-record[open] a[href^="/?file="]'));
 await p.type('#fals-search','zz-no-match');ok('empty search has zero results',await p.$$eval('.fals-record',n=>n.length)===0);await p.click('#fals-reset');ok('reset restores all',await p.$$eval('.fals-record',n=>n.length)===counts.total);
 await p.waitForSelector('.ledger-source-audit');
 ok('ten source audits match the loaded benchmark',await p.$$eval('.ledger-source-audit[data-current=true]',n=>n.length===10));
 await p.select('#fals-status','flagged');ok('all six false flags have source audits',await p.$$eval('.ledger-source-audit',n=>n.length)===counts.flagged);
 ok('mutant DOI placeholder is not linked',await p.$$eval('a[href*="doi.org/N/A"]',n=>n.length===0));
 ok('Holometer audit names the versioned source',!!await p.$('.ledger-source-audit a[href="https://arxiv.org/abs/1512.01216v1"]'));
 await p.evaluate(()=>{const r=intelData.experiment_benchmark.experiments.find(r=>r.name==='z_mass_mutant_rejected');r.value=101;renderFalsifiersView();});
 ok('independently published benchmark drift invalidates its audit',!!await p.$('[data-audit=z_mass_mutant_rejected][data-current=false]'));
 await p.evaluate(()=>{const original=window.fetch;window.fetch=(url,...args)=>url==='/api/unified-validation'?Promise.resolve({ok:true,json:async()=>({schema_version:1,rows:[]})}):original(url,...args);ledgerEvidence={status:'idle',rows:[]};renderFalsifiersView();});await p.waitForSelector('#fals-audit-retry');ok('empty audit service response has explicit retry',!!await p.$('#fals-audit-retry'));
 await p.goto(base+'/validation?q=alpha_inverse_codata2022',{waitUntil:'networkidle0'});await p.waitForSelector('.uv-source-audit');
 ok('passing record exposes the transposition blind spot',await p.$eval('.uv-source-audit',e=>e.textContent.includes('transposition mutant')));
 ok('source audit does not promote the derivation badge',await p.$eval('.uv-badge',e=>e.textContent==='Derivation trail unreviewed'));
 await p.goto(base+'/falsifiers',{waitUntil:'networkidle0'});await p.waitForSelector('.fals-record');
 await p.evaluate(()=>{intelData.experiment_benchmark=null;loadIntelData=async()=>({});renderFalsifiersView();});ok('missing data never invents benchmark counts',await p.$eval('#content',e=>e.textContent.includes('No result or zero count')));
 await p.goto(base+'/honest-history',{waitUntil:'networkidle0'});await p.waitForSelector('.honest-chart');await p.click('#history-zero');ok('zero axis toggles',await p.$eval('#history-zero',e=>e.checked));
 await p.evaluate(()=>{intelData.proof_kind.history=[{session:1,date:'a',raw:0,trust_weighted:0},{session:2,date:'b',raw:4},{session:3,date:'c',raw:6,trust_weighted:9}];renderHonestHistoryView();});
 ok('missing weighted value breaks line',await p.$eval('[data-series=trust]',e=>(e.getAttribute('d').match(/M/g)||[]).length===2));ok('zero is a value and weighted maximum fits',await p.$eval('#content',e=>e.textContent.includes('0–9')));
 await p.goto(base+'/axiom-simulator',{waitUntil:'networkidle0'});await p.waitForSelector('.ax-row');await p.click('.ax-pick');ok('selection computes candidates',await p.$eval('#axsim-whatif',e=>e.textContent.includes('candidates')));await p.click('#ax-reset');ok('clear selection removes simulation',await p.$eval('#axsim-whatif',e=>!e.textContent));await p.type('#ax-search','zz-no-match');ok('axiom empty filter',await p.$eval('#ax-filter-count',e=>e.textContent.startsWith('0 of')));
 await p.evaluate(()=>{window._axSimQuery='';intelData.axiom_stratification=[{name:'fixture',level:2,dependents:['D'],dependents_total:2,dependents_source:'collectAxioms'}];window._axSimPicks={fixture:true};renderAxiomSimulatorView();});ok('incomplete census withholds zero claim',await p.$eval('#axsim-whatif',e=>e.textContent.includes('unknown')&&!e.textContent.includes('ZERO')));
 await p.goto(base+'/validation?q=hensen',{waitUntil:'networkidle0'});await p.waitForSelector('.uv-dot');ok('validation search deep link',await p.$eval('#uv-search',e=>e.value==='hensen'));ok('search limits table',await p.$$eval('#uv-rows tr',n=>n.length>0&&n.length<20));await p.click('#uv-reset');await p.select('#uv-status','flagged');ok('validation metadata flags separate',await p.$$eval('#uv-rows tr',n=>n.length)===counts.flagged);await p.reload({waitUntil:'networkidle0'});ok('validation filters persist in URL',await p.$eval('#uv-status',e=>e.value==='flagged'));
 await p.goto(base+'/openai-math?action=done',{waitUntil:'networkidle0'});await p.waitForSelector('.family');ok('action URL filter restored',await p.$eval('#action-status',e=>e.value==='done'));await p.type('#action-search','zz-no-match');ok('action search empty state',!!await p.$('#action-list .empty'));
 await p.goto(base+'/sorrys',{waitUntil:'networkidle0'});await p.waitForSelector('.sorry-card');ok('permanent count is derived',await p.$eval('#content',e=>e.textContent.includes('Permanent admissions: 32')));await p.evaluate(()=>{appData.state.sorry_db=null;renderSorrysView();});ok('missing sorry DB is explicit',await p.$eval('#content',e=>e.textContent.includes('unavailable')));
 ok('no runtime errors',errors.length===0);
 fs.writeFileSync(out+'/ledger-check.json',JSON.stringify({checks,errors},null,2));
 }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
