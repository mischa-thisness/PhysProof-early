// New observatory layout and live refresh, exercised with explicit fixtures.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import puppeteer from 'puppeteer';
import {buildSpaHtml} from '../dashboard/src/html/shell.js';
const html=buildSpaHtml({});
const out=path.resolve(process.env.OBSERVATORY_TEST_OUT || '/tmp/physproof-research-observatory');
fs.mkdirSync(out,{recursive:true});
const now=Date.now();
const samples=Array.from({length:60},(_,i)=>({sampled_at:new Date(now-(59-i)*30000).toISOString(),cpu_avg:25+12*Math.sin(i/6),cpu_count:24,mem_avail_gb:36-i*.03,mem_total_gb:64,mem_used_gb:28+i*.03,lean_count:4,lean_rss_gb:5.2,lake_building:true,build_completed:9600+i,build_total:10240,build_elapsed_s:800+i*30,lake_procs:[{module:'PhysProof.Physics.QFT.FreeField',elapsed_s:900}],lean_procs:[{module:'FreeScalarTubeErrorStability',rss_mb:1800,elapsed_s:220}],disk_read_mbs:Math.max(0,4+Math.sin(i)*3),disk_write_mbs:Math.max(0,8+Math.sin(i/3)*6),disk_free_gb:1000-i*.1,disk_total_gb:2000,disk_used_gb:1000+i*.1}));
const db=JSON.parse(fs.readFileSync('.sorry-db','utf8'));
const session={id:'1030',session_id:'1030',goal:'Following the error through the tube',timestamp:new Date(now-3600000).toISOString(),markdown:'# Following the error through the tube\n\nThe current work bounds how a finite tube changes when the target moves.\n\n## What changed\n\nThe estimate now has an explicit budget.'};
let events=[{event_id:'fixture-event',session_id:'1030',type:'insight',target:'tube_error',message:'The approximation budget becomes a geometric distance to the feasible set.',timestamp:new Date(now-60000).toISOString()}];
let state={state:{sorry_db:db,build_status:'clean'},sessions:[session],events,lastSync:new Date(now-300000).toISOString(),lastActivity:events[0].timestamp,sessionsSig:'fixture',sysmetrics:samples};
const progress={schema_version:1,generated_at:new Date(now-120000).toISOString(),methodology:{annotation_status:'stale'},session_activity:{items:[{session_id:'1029',title:'Centered tube error and grid boundaries',outcome:'A sharper comparison was recorded.',recorded_at:new Date(now-3600000).toISOString(),evidence_valid:true}]},dividends:{status:'unavailable',items:[]}};
const continuity={schema_version:1,generated_at:new Date(now).toISOString(),sessions:{},events:[],investigations:[],warnings:[],decisions:[],followups:[]};
const intel={trust_weighted:{raw_headline_done:650,trust_weighted_done:601.9,trust_ratio:.93},effort:{counts:{total_attackable:1,total_open:8}},heartbeats_summary:{count:840,generated:new Date(now).toISOString()},plg_summary:{mean:83,n:25},literature:{total_distinct:471},honesty_self_test:{detectors_total:10,detectors_passed:10,all_pass:true},rigor_suite:{detector_count:9,actionable:142},axioms:[{name:'fixture_axiom',level:3}]};
const browser=await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']});
const metrics=[], errors=[];
try{
 const page=await browser.newPage();
 page.on('pageerror',e=>{errors.push(e.message);console.error(e.stack);});
 await page.evaluateOnNewDocument(()=>localStorage.setItem('physproof.welcome.dismissed.v1','1'));
 await page.setRequestInterception(true);
 page.on('request',r=>{
  const u=new URL(r.url());
  if(u.origin!=='https://physproof.test')return r.abort();
  const json=b=>r.respond({status:200,contentType:'application/json',body:JSON.stringify(b)});
  if(['/', '/live'].includes(u.pathname))return r.respond({status:200,contentType:'text/html',body:html});
  if(u.pathname==='/api/state')return json(state);
  if(u.pathname==='/api/session-continuity')return json(continuity);
  if(u.pathname==='/api/progress')return json(progress);
  if(u.pathname==='/api/intelligence')return json(intel);
  if(u.pathname==='/api/heartbeats')return json({entries:[{n:816,session:'1030',date:new Date(now).toISOString().slice(0,10),title:'A bounded approximation',body_md:'The budget controls the distance, while the limit retains its assumptions.',timestamp:new Date(now).toISOString()}]});
  if(u.pathname==='/api/sessions')return json({sessions:[session]});
  if(u.pathname.startsWith('/fonts/')){const f=path.resolve('dashboard/src/fonts',path.basename(u.pathname));if(fs.existsSync(f))return r.respond({contentType:'font/woff2',body:fs.readFileSync(f)});}
  return json({});
 });
 for(const route of ['/live','/']){
  await page.setViewport({width:1527,height:1365});
  await page.goto('https://physproof.test'+route,{waitUntil:'load'});
  await page.waitForFunction(()=>appData&&document.querySelector('.pp-stats'));
  if(route==='/live')await page.waitForSelector('.host-instruments');
  else await page.waitForSelector('.graph-controls-primary');
  for(const [width,height] of [[1527,1365],[1280,800],[1100,800],[768,900],[390,844],[320,700]]){
   await page.setViewport({width,height});
   await new Promise(r=>setTimeout(r,350));
   const m=await page.evaluate(()=>{const b=s=>{const e=document.querySelector(s);if(!e)return null;const r=e.getBoundingClientRect();return {x:r.x,y:r.y,w:r.width,h:r.height};};return {header:b('#header'),stats:b('#stats-inline'),content:b('#content'),telemetry:b('.host-observatory'),main:b('.sc-live .main'),overflow:document.documentElement.scrollWidth>innerWidth,progress:!!document.querySelector('#header #progress-summary time')};});
   metrics.push({route,width,height,...m});
   fs.writeFileSync(path.join(out,"layout.json"),JSON.stringify(metrics,null,2));
   console.log(JSON.stringify(metrics.at(-1)));
   if(width===1527||width===390)await page.screenshot({path:path.join(out,(route==="/live"?"live":"graph")+"-"+width+".png")});
   assert.ok(!m.overflow,`${route} ${width}: page overflow`);
   assert.ok(m.stats.h<=62,`${route} ${width}: stats ${m.stats.h}px exceeds two lines`);
   assert.ok(m.progress,'timestamp remains in masthead');
   if(width>=1024)assert.ok(m.header.h<=125,`${width}: header ${m.header.h}px`);
   if(route==='/live'){
    assert.equal(await page.$('#session-continuity-controls'),null);
    assert.equal(await page.$('.live-narrative-banner'),null);
    assert.equal(await page.$('[data-focus-sess]'),null);
    assert.equal(await page.$('.journal-header button[title*="Artwork Gallery"]'),null);
    assert.ok(m.telemetry.w>=m.content.w-30,'telemetry fills available viewport width');
    assert.equal(await page.$$eval('.sc-unified .main > *',es=>es.length),2,'only journal and activity occupy research frames');
    assert.ok(await page.$('.research-journal .research-context'),'context is inside the journal');
    assert.equal(await page.$('.main > .heartbeats-panel'),null,'reflections have no separate frame');
    if(width<=1023){
     assert.notEqual(await page.$eval('.research-journal',e=>getComputedStyle(e).display),'none','compact Live defaults to the journal');
     assert.equal(await page.$eval('.feed',e=>getComputedStyle(e).display),'none','compact Activity is a separate subview');
    }
   } else {
    assert.equal(await page.$('.detail-empty img'),null);
    assert.equal(await page.$('.detail-empty [onclick*="toggleStickbug"]'),null);
    assert.ok(await page.$('.detail-empty [onclick*="rollProofOracle"]'));
   }
  }
 }
 await page.setViewport({width:1527,height:900});
 await page.goto('https://physproof.test/live?session=1030',{waitUntil:'load'});
 await page.waitForSelector('.sc-selection');
 const before=await page.$eval('#header',e=>e.getBoundingClientRect().height);
 await page.click('#stats-toggle-btn');
 assert.equal(await page.$eval('#header',e=>e.getBoundingClientRect().height),before,'expanded stats do not move content');
 await page.click('#stats-toggle-btn');
 await page.setViewport({width:390,height:844});
 await page.click('#stats-toggle-btn');
 assert.ok(await page.$eval('.pp-metric-proof-expanded',e=>{const r=e.getBoundingClientRect();return r.height>0&&e.contains(document.elementFromPoint(r.x+r.width/2,r.y+10));}),'all primary metrics remain visible and reachable on phones');
 await page.screenshot({path:path.join(out,'stats-expanded-390.png')});
 await page.click('#stats-toggle-btn');
 await page.setViewport({width:1527,height:900});
 const chronology=await page.evaluate(()=>{
  const old=appData.events;appData.events=[{type:'insight',message:'Old pulse',timestamp:'2026-10-01T00:00:00Z'},{type:'insight',message:'<svg><style>garbage</style></svg>',timestamp:new Date().toISOString()}];
  const h=renderProgressSummary({session_activity:{items:[{session_id:'1030',title:'New authored outcome',recorded_at:'2026-11-01T00:00:00Z',conflict:true}]}});
  appData.events=old;const e=document.createElement('div');e.innerHTML=h;return {headline:e.querySelector('.pp-latest-headline').textContent,warning:e.querySelector('.pp-latest-warning').textContent};
 });
 assert.match(chronology.headline,/New authored outcome/,'newer outcome wins over old or figure-only pulse');
 assert.match(chronology.warning,/Conflicting accounts/,'evidence conflict remains visibly labelled');
 await page.$eval('.research-context',e=>{e.open=true;});
 await page.focus('.research-context > summary');
 events=[...events,{event_id:'fixture-new',session_id:'1031',type:'strategy',target:'next_test',message:'Compare the next bound before widening the construction.',timestamp:new Date().toISOString()}];
 state={...state,events,lastActivity:events[1].timestamp,lite:true};
 await page.evaluate(async()=>{await fetchData();});
 await page.waitForFunction(()=>document.querySelector('#progress-summary').textContent.includes('Compare the next bound'));
 assert.ok((await page.$$eval('#event-list [data-sc-event-session]',es=>es.map(e=>e.dataset.scEventSession))).every(s=>s==='1030'),'event-only poll respects selected session');
 assert.ok(await page.$eval('.research-context',e=>e.open),'poll preserves context reading state');
 assert.ok(await page.evaluate(()=>document.activeElement.matches('.research-context > summary')),'poll preserves keyboard focus on the context summary');
 assert.ok(!await page.$eval('.research-context',e=>e.textContent.includes('Compare the next bound')),'other-session event does not leak into context');
 events=[...events,{event_id:'fixture-selected',session_id:'1030',type:'insight',target:'selected_update',message:'The selected session now has a tighter comparison.',timestamp:new Date(Date.now()+1000).toISOString()}];
 state={...state,events,lastActivity:events.at(-1).timestamp};
 await page.evaluate(async()=>{await fetchData();});
 await page.waitForFunction(()=>document.querySelector('.research-context').textContent.includes('The selected session now has a tighter comparison.'));
 assert.ok(await page.$eval('.research-context',e=>e.open),'selected-session update preserves context disclosure');
 await page.click('[data-sc-reset]');
 await page.waitForFunction(()=>!SC.session&&!SC.reader);
 assert.equal(new URL(page.url()).searchParams.get('session'),null,'clear selection returns to all activity');
 assert.deepEqual(errors,[],'no browser errors');
 fs.writeFileSync(path.join(out,'layout.json'),JSON.stringify(metrics,null,2));
 console.log('PASS observatory: twelve responsive layouts, two metric lines, top timestamp, full-width telemetry, removed controls, bounded stats disclosure, event-only refresh and deep-link reset.');
}finally{await browser.close();}
