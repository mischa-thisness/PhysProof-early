// New observatory layout and live refresh, exercised with explicit fixtures.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
const puppeteer=createRequire(new URL('../../tests/dashboard-surfaces-browser.js',import.meta.url))('puppeteer');
import {buildSpaHtml} from '../../dashboard/src/html/shell.js';
const html=buildSpaHtml({});
const compact=process.argv.includes('--compact');
const out=path.resolve('META/codex-telemetry-compact-2026-11-03');
fs.mkdirSync(out,{recursive:true});
const phase=compact?'after':'before';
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
 page.on('pageerror',e=>errors.push(e.message));
 await page.evaluateOnNewDocument(()=>localStorage.setItem('physproof.welcome.dismissed.v1','1'));
 await page.setRequestInterception(true);
 page.on('request',r=>{
  const u=new URL(r.url());
  if(u.origin!=='https://physproof.test')return r.abort();
  const json=b=>r.respond({status:200,contentType:'application/json',body:JSON.stringify(b)});
  if(u.pathname==='/live')return r.respond({status:200,contentType:'text/html',body:html});
  if(u.pathname==='/api/state')return json(state);
  if(u.pathname==='/api/session-continuity')return json(continuity);
  if(u.pathname==='/api/progress')return json(progress);
  if(u.pathname==='/api/intelligence')return json(intel);
  if(u.pathname==='/api/sessions')return json({sessions:[session]});
  if(u.pathname.startsWith('/fonts/')){const f=path.resolve('dashboard/src/fonts',path.basename(u.pathname));if(fs.existsSync(f))return r.respond({contentType:'font/woff2',body:fs.readFileSync(f)});}
  return json({});
 });
 await page.setViewport({width:1287,height:1365});
 await page.goto('https://physproof.test/live',{waitUntil:'load'});
 await page.waitForSelector('.host-instruments');
 for(const [width,height] of [[1527,1365],[1287,1365],[1024,900],[768,900],[390,844],[320,700]]){
  await page.setViewport({width,height});
  await new Promise(r=>setTimeout(r,150));
  const m=await page.evaluate(()=>{
   const box=e=>{const b=e.getBoundingClientRect();return {x:b.x,y:b.y,w:b.width,h:b.height};};
   const cards=[...document.querySelectorAll('.host-instrument')];
   return {telemetry:box(document.querySelector('.host-observatory')),heading:box(document.querySelector('.host-observatory-heading')),overflow:document.documentElement.scrollWidth>innerWidth,
    cards:cards.map(e=>({box:box(e),reading:box(e.querySelector('.host-reading')),font:getComputedStyle(e.querySelector('.host-reading')).fontSize,overflow:e.querySelector('.host-reading').scrollWidth>e.querySelector('.host-reading').clientWidth+1})),
    sparklines:[...document.querySelectorAll('.host-instruments .host-spark')].map(box)};
  });
  metrics.push({width,height,...m}); console.log(JSON.stringify(metrics.at(-1)));
  assert.ok(!m.overflow,`${width}: page overflow`);
  assert.equal(m.cards.length,4);
  if(compact){
   assert.ok(m.telemetry.h<=(width>=1024?80:170),`${width}: compact height ${m.telemetry.h}`);
   for(const c of m.cards){assert.ok(parseFloat(c.font)>=14);assert.ok(!c.overflow&&c.reading.x+c.reading.w<=c.box.x+c.box.w+1,`${width}: reading overflow`);}
   assert.ok(m.sparklines.every(b=>b.h>=14),'real sparklines remain visible');
  }
  if(width===1287||width===390||width===320)await (await page.$('.host-observatory')).screenshot({path:path.join(out,`${phase}-${width}.png`)});
 }
 if(compact){
  await page.setViewport({width:320,height:700});
  for(const [name,observations] of [
   ['missing',[]],
   ['stale',[{...samples.at(-1),sampled_at:new Date(now-90000).toISOString()}]],
   ['large', [{...samples.at(-1),lean_count:100,mem_avail_gb:1234.2,mem_total_gb:2048,disk_read_mbs:1234.5,disk_write_mbs:4321.1}]],
  ]){
   await page.evaluate(s=>{appData.sysmetrics=s;refreshTelemetry();},observations);
   assert.ok(await page.$$eval('.host-reading',es=>es.every(e=>e.scrollWidth<=e.clientWidth+1)),`${name}: compact readings do not overflow`);
   assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),`${name}: page does not overflow`);
   if(name==='stale')assert.equal(await page.$('.host-build-progress'),null,'historical build sample has no live progress bar');
   await (await page.$('.host-observatory')).screenshot({path:path.join(out,`${name}-320.png`)});
  }
  await page.evaluate(s=>{appData.sysmetrics=s;refreshTelemetry();},samples);
 }
 for(const width of [1287,390,320]){
  await page.setViewport({width,height:900});
  await page.click('#host-status-slot button');
  await page.waitForSelector('#host-details-modal',{visible:true});
  assert.equal(await page.$eval('.host-metrics',e=>getComputedStyle(e).display),'grid');
  const modalText=await page.$eval('#host-details-body',e=>e.textContent);
  assert.match(modalText,/latest 60 observations/);assert.match(modalText,/Free drive capacity/);
  assert.ok(await page.$eval('#host-details-modal .modal-content',e=>{const b=e.getBoundingClientRect();return e.contains(document.elementFromPoint(b.x+b.width/2,b.y+20));}),'modal above header');
  await page.click('#host-toggle-units');
  assert.equal(await page.evaluate(()=>document.activeElement.id),'host-toggle-units');
  await page.keyboard.press('Escape');
  assert.ok(await page.$eval('#host-status-slot button',e=>document.activeElement===e),'modal restores focus');
 }
 assert.deepEqual(errors,[]);
 fs.writeFileSync(path.join(out,`${phase}-metrics.json`),JSON.stringify(metrics,null,2)+'\n');
 console.log('PASS: six responsive layouts; readable primary readings; visible sparklines; modal history, stacking, unit focus and Escape return.');
}finally{await browser.close();}
