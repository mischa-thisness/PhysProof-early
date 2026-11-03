// Composed journal regression: real historical prose/art, controlled API state.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {execFileSync} from 'node:child_process';
import puppeteer from 'puppeteer';
import {buildSpaHtml} from '../dashboard/src/html/shell.js';
const out=path.resolve('META/codex-research-journal-2026-11-03');
fs.mkdirSync(out,{recursive:true});
const html=buildSpaHtml({});
const hb=JSON.parse(execFileSync('python3',['scripts/extract-heartbeats.py','--json'],{maxBuffer:24*1024*1024}));
const records=hb.entries.filter(e=>String(e.session_id||e.session)==='1031');
assert.ok(records.length,'real session reflections exist');
const id=String(records[0].label||records[0].n).replace(/^heartbeat-/,'');
const session={id:'1031',timestamp:'2026-11-02T23:35:00Z',markdown:fs.readFileSync('JOURNAL/session-1031.md','utf8')};
const now=Date.now();
let state={state:{sorry_db:JSON.parse(fs.readFileSync('.sorry-db','utf8')),build_status:'clean'},sessions:[session],sessionsSig:'research-fixture',events:[{event_id:'fixture-current',session_id:'1031',type:'insight',target:'projection',message:'Compare the closest point with the operator that realizes it.',timestamp:new Date(now-10000).toISOString()}],lastSync:new Date(now).toISOString(),sysmetrics:Array.from({length:60},(_,i)=>({sampled_at:new Date(now-(59-i)*30000).toISOString(),cpu_avg:10+3*Math.sin(i),mem_avail_gb:43+i*.01,mem_total_gb:62.2,lean_count:2,lean_rss_gb:2.4,lake_building:true,lean_procs:[{module:'FreeScalarTubeErrorAttainment',rss_mb:1200}],disk_read_mbs:i%10*.2,disk_write_mbs:i%7*.15,disk_free_gb:291.1,disk_total_gb:1800}))};
let continuity={schema_version:1,generated_at:new Date(now).toISOString(),sessions:{},events:[],investigations:[{investigation_id:'codex-remote-box-growing-budget-2026-11-02',session_ids:['1031'],title:'Remote budget'}],decisions:[],warnings:[],followups:[{id:'fixture-followup',session_id:'1032',author:'Test fixture',recorded_at:'2026-11-03T00:42:40Z',subject:{kind:'heartbeat',id},status:'revised',summary:'Correction fixture: a positive error floor; convergence to one is not established.',match_status:'matched',evidence_valid:true,evidence:[]}]};
let payload={...hb,entries:records}, fail=false;
const errors=[],metrics=[];
const browser=await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']});
try {
 const page=await browser.newPage();
 page.on('pageerror',e=>{errors.push(e.message);console.error('PAGE ERROR',e.message);});
 await page.evaluateOnNewDocument(()=>localStorage.setItem('physproof.welcome.dismissed.v1','1'));
 await page.setRequestInterception(true);
 page.on('request',r=>{const u=new URL(r.url());if(u.origin!=='https://physproof.test')return r.abort();const json=b=>r.respond({contentType:'application/json',body:JSON.stringify(b)});if(u.pathname==='/live')return r.respond({contentType:'text/html',body:html});if(u.pathname==='/api/state')return json(state);if(u.pathname==='/api/session-continuity')return json(continuity);if(u.pathname==='/api/heartbeats')return fail?r.respond({status:503,body:'{}'}):json(payload);if(u.pathname==='/api/sessions')return json({sessions:[{id:'1031'}]});if(u.pathname==='/api/session/1001')return setTimeout(()=>json({session:{id:'1001',markdown:'# Older journal\n\nAn original historical account.'}}),150);if(u.pathname.startsWith('/api/session/'))return json({session:u.pathname.endsWith('/1031')?session:null});if(u.pathname.startsWith('/api/'))return json({});return r.respond({status:404,body:''});});
 for(const width of [1527,1287,1024,768,390,320]) {
  await page.setViewport({width,height:width>=1024?1000:844});
  await page.goto('https://physproof.test/live',{waitUntil:'domcontentloaded'});
  await page.waitForFunction(()=>SC.phase==='ready'&&heartbeatsData&&document.querySelectorAll('.research-lesson').length===3);
  await page.waitForSelector('.research-reflection');
  const m=await page.evaluate(()=>{const box=s=>{const r=document.querySelector(s).getBoundingClientRect();return {x:r.x,y:r.y,w:r.width,h:r.height};};return {width:innerWidth,telemetry:box('.host-observatory'),journal:box('.research-journal'),feed:box('.sc-live .feed'),overflow:document.documentElement.scrollWidth>innerWidth,frames:document.querySelectorAll('.sc-live .main>:is(.journal-panel,.feed)').length,mainChildren:document.querySelector('.sc-live .main').children.length,compactPanel:window._mobileSubView};});
  metrics.push(m);console.log(JSON.stringify(m));
  assert.equal(m.frames,2);assert.equal(m.mainChildren,2);assert.equal(m.overflow,false);
  if(width>=1024){assert.ok(m.telemetry.h<=80);assert.ok(m.journal.x+m.journal.w<=m.feed.x);assert.ok(m.journal.h>400);assert.ok(m.feed.h>400);}else{assert.equal(m.compactPanel,'journals');assert.equal(m.feed.w,0);}
  assert.equal(await page.$('#heartbeats-panel'),null);assert.equal(await page.$('#sc-context'),null);
  assert.ok(await page.$('.research-journal .research-context'));
  assert.match(await page.$eval('.research-reflection',e=>e.textContent),/dated follow-up/);
  assert.match(await page.$eval('.research-reflection',e=>e.textContent),/positive error floor/);
  if(width===1287||width===390)await page.screenshot({path:path.join(out,'journal-'+width+'.png')});
 }
 await page.setViewport({width:1287,height:1000});await new Promise(r=>setTimeout(r,400));
 const saved=await page.evaluate(()=>{document.querySelector('.research-lesson').open=false;document.querySelector('.research-originals').open=true;document.querySelector('.research-context').open=true;const j=document.querySelector('.research-journal');j.scrollTop=220;const f=document.querySelector('#event-list');f.scrollTop=0;scCaptureReading();return j.scrollTop;});
 await page.evaluate(()=>renderLiveView());
 assert.equal(await page.$eval('.research-lesson',e=>e.open),false,'closed lesson survives poll');
 assert.equal(await page.$eval('.research-originals',e=>e.open),true,'sources stay open');
 assert.equal(await page.$eval('.research-context',e=>e.open),true,'context stays open');
 assert.ok(Math.abs(await page.$eval('.research-journal',e=>e.scrollTop)-saved)<2,'journal scroll survives poll');
 await page.evaluate(()=>{document.getElementById('je-1031').classList.remove('open');renderLiveView();});
 assert.equal(await page.$eval('#je-1031',e=>e.classList.contains('open')),false,'closed session stays closed');
 await page.setViewport({width:390,height:844});await new Promise(r=>setTimeout(r,400));
 await page.goto('https://physproof.test/live?panel=activity',{waitUntil:'domcontentloaded'});
 await page.waitForFunction(()=>SC.phase==='ready'&&heartbeatsData);
 assert.equal(await page.$eval('.research-journal',e=>getComputedStyle(e).display),'none');
 await page.evaluate(()=>navigateTo('heartbeats'));
 await page.waitForFunction(()=>document.querySelector('.research-reflection details').open);
 assert.equal(await page.$eval('.sc-live .feed',e=>getComputedStyle(e).display),'none');
 assert.ok(await page.$eval('#bottom-tab-bar [data-nav="journals"]',e=>e.getAttribute('aria-current')==='page'));
 // A late heartbeat contributes its actual session, while an unassigned one
 // stays explicitly unassigned. The cache callback must not recursively render.
 await page.evaluate(()=>{heartbeatsData.entries.push({n:99901,session:'1039',title:'A reflection without a journal',body_md:'A late recorded reflection.'},{n:99902,title:'Unassigned reflection',body_md:'No session claim.'});scRefreshResearchReflections();});
 assert.ok(await page.$('#je-1039'));assert.match(await page.$eval('#research-unassigned',e=>e.textContent),/Unassigned reflection/);
 await page.evaluate(()=>toggleJournal('1039'));
 assert.match(await page.$eval('#je-1039',e=>e.textContent),/A late recorded reflection/);
 fail=true;
 await page.evaluate(()=>{heartbeatsData=null;heartbeatsFetchedAt=0;heartbeatsRetryAt=0;ensureHeartbeats();});
 await page.waitForFunction(()=>document.getElementById('research-reflection-status').textContent.includes('could not be loaded'));
 await page.evaluate(()=>renderLiveView());
 assert.match(await page.$eval('#research-reflection-status',e=>e.textContent),/unavailable|could not be loaded/,'error survives re-render');
 fail=false;
 await page.evaluate(()=>{heartbeatsRetryAt=0;ensureHeartbeats();});
 await page.waitForFunction(()=>heartbeatsData&&!heartbeatsError);
 await page.evaluate(()=>{SC.views={};scNavigate('1031','codex-remote-box-growing-budget-2026-11-02','journals',false);});
 await page.waitForSelector('.research-lesson');
 assert.equal(await page.$$eval('.research-lesson',es=>es.length),1,'investigation gets only exact-linked explainer');
 // Old index-only journals resolve asynchronously and retain nested reading state.
 await page.evaluate(()=>{_fullSessionIndex.push({id:'1001'});heartbeatsData.entries.push({n:99903,session:'1001',title:'Older reflection',body_md:'An original account.'});scNavigate('1001','','journals',false);navigateTo('heartbeats');});
 await page.waitForFunction(()=>!SC.reflectionJump&&document.querySelector('#je-1001 .research-reflection details')?.open);
 await page.evaluate(()=>{document.querySelector('#je-1001 .research-originals').open=true;document.querySelector('#je-1001 .research-originals>summary').focus();renderLiveView();});
 assert.equal(await page.$eval('#je-1001 .research-originals',e=>e.open),true);
 assert.equal(await page.$eval('#je-1001 .research-reflection details',e=>e.open),true);
 assert.equal(await page.evaluate(()=>document.activeElement.parentElement.getAttribute('data-sc-detail')),'originals-1001','summary keyboard focus survives refresh');
 await page.evaluate(()=>{heartbeatsData.entries.push({n:99904,session:'1041',investigation_id:'fixture-hb-inv',title:'Explicit linked reflection',body_md:'A bounded reflection.'});scNavigate('','fixture-hb-inv','journals',false);});
 assert.ok(await page.$('#je-1041'),'explicit heartbeat investigation supplies its session membership');
 await page.evaluate(()=>{SC.views={};scNavigate('1031','','journals',false);document.documentElement.dataset.theme='light';localStorage.setItem('theme','light');});
 await page.screenshot({path:path.join(out,'journal-light-390.png')});
 assert.deepEqual(errors,[],'no browser runtime errors');
 fs.writeFileSync(path.join(out,'layout.json'),JSON.stringify(metrics,null,2));
 console.log('PASS research journal: six layouts; source and corrections; disclosures/scroll; separate activity; old links; heartbeat-only and unassigned records; failure/retry; exact investigation join.');
}finally{await browser.close();}
