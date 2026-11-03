// Read-only public API snapshots rendered by the local proposed journal source.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {createRequire} from 'node:module';
import {buildSpaHtml} from '../../dashboard/src/html/shell.js';
const puppeteer=createRequire(new URL('../../tests/research-journal.mjs',import.meta.url))('puppeteer');
const out=path.resolve('META/codex-research-journal-2026-11-03');
const manifest=JSON.parse(fs.readFileSync(path.join(out,'public-snapshot-manifest.json')));
const snapshots=new Map(manifest.map(m=>[m.endpoint,fs.readFileSync(path.join(out,m.filename))]));
const metadata=new Map(manifest.map(m=>[m.endpoint,m]));
const state=JSON.parse(snapshots.get('/api/state?include=sessions,events,sysmetrics'));
const heartbeat=JSON.parse(snapshots.get('/api/heartbeats'));
const index=JSON.parse(snapshots.get('/api/sessions')).sessions;
const continuity=JSON.parse(snapshots.get('/api/session-continuity'));
const sourceFiles=['dashboard/src/html/client-app.js','dashboard/src/html/session-continuity.js','dashboard/src/html/surface-refresh.js'];
const hashes=()=>Object.fromEntries(sourceFiles.map(f=>[f,crypto.createHash('sha256').update(fs.readFileSync(f)).digest('hex')]));
const result={checked_at:new Date().toISOString(),source_hashes:hashes(),public_snapshots:manifest,source_counts:{sessions:state.sessions.length,events:state.events.length,index:index.length,heartbeats:heartbeat.entries.length,continuity_events:continuity.events.length},layouts:[],requests:[],errors:[],unknown_requests:[]};
const html=buildSpaHtml({});
const browser=await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']});
function save(){fs.writeFileSync(path.join(out,'public-preview.json'),JSON.stringify(result,null,2)+'\n');}
try{
 const page=await browser.newPage();page.setDefaultTimeout(30000);
 page.on('pageerror',e=>{result.errors.push(e.message);console.error('PAGE ERROR:',e.message);});
 await page.evaluateOnNewDocument(()=>localStorage.setItem('physproof.welcome.dismissed.v1','1'));
 await page.setRequestInterception(true);
 page.on('request',async r=>{
  try{
   const u=new URL(r.url());if(u.origin!=='https://physproof.test')return r.abort();
   result.requests.push(u.pathname+u.search);
   if(u.pathname==='/live')return r.respond({contentType:'text/html',body:html});
   const key=u.pathname==='/api/state'?'/api/state?include=sessions,events,sysmetrics':u.pathname;
   if(snapshots.has(key)){const m=metadata.get(key)||{};return r.respond({status:m.status||200,contentType:m.content_type||'application/json',body:snapshots.get(key)});}
   if(/^\/api\/session\/[0-9]+$/.test(u.pathname)){
    const start=performance.now(),p=await fetch('https://physproof.thisness.us'+u.pathname,{signal:AbortSignal.timeout(20000)}),raw=await p.text();
    const filename='public-snapshot-'+u.pathname.replaceAll('/','-').slice(1)+'.json';
    fs.writeFileSync(path.join(out,filename),raw);snapshots.set(key,raw);
    result.public_snapshots.push({endpoint:key,filename,status:p.status,bytes:Buffer.byteLength(raw),sha256:crypto.createHash('sha256').update(raw).digest('hex'),fetched_at:new Date().toISOString(),elapsed_ms:Math.round(performance.now()-start)});
    return r.respond({status:p.status,contentType:'application/json',body:raw});
   }
   if(u.pathname.startsWith('/fonts/')){const f=path.resolve('dashboard/src/fonts',path.basename(u.pathname));if(fs.existsSync(f))return r.respond({contentType:'font/woff2',body:fs.readFileSync(f)});}
   result.unknown_requests.push(u.pathname+u.search);return r.respond({status:404,body:''});
  }catch(e){result.errors.push('Request: '+e.message);await r.abort();}
 });
 for(const width of [1287,390]){
  await page.setViewport({width,height:1365});const start=performance.now();
  await page.goto('https://physproof.test/live',{waitUntil:'domcontentloaded'});
  await page.waitForFunction(()=>typeof SC!=='undefined'&&SC.phase==='ready'&&heartbeatsData&&_fullSessionIndex&&appData&&appData.events.length>0&&document.querySelectorAll('.research-lesson').length===3);
  await page.waitForFunction(()=>!document.querySelector('#je-1031 .journal-content[data-lazy]'));
  const ready_ms=Math.round(performance.now()-start);
  const m=await page.evaluate(()=>{
   const b=s=>{const e=document.querySelector(s),r=e.getBoundingClientRect();return {x:r.x,y:r.y,w:r.width,h:r.height,scrollHeight:e.scrollHeight,clientHeight:e.clientHeight};};
   return {width:innerWidth,telemetry:b('.host-observatory'),journal:b('.research-journal'),feed:b('.sc-live .feed'),frames:document.querySelector('.sc-live .main').children.length,overflow:document.documentElement.scrollWidth>innerWidth,journals:document.querySelectorAll('.journal-entry').length,index:_fullSessionIndex.length,loaded_events:appData.events.length,merged_events:SC.allEvents.length,rendered_events:document.querySelectorAll('#event-list .event').length,heartbeats:heartbeatsData.entries.length,lessons:document.querySelectorAll('#je-1031 .research-lesson').length,reflection_cards:document.querySelectorAll('#je-1031 .research-reflection').length,activity_lens:feedLensOf(),default_panel:window._mobileSubView};
  });m.ready_ms=ready_ms;result.layouts.push(m);console.log(JSON.stringify(m));save();
  assert.equal(m.frames,2);assert.ok(!m.overflow);assert.ok(m.journals>=m.index);assert.ok(m.rendered_events>0);assert.equal(m.loaded_events,state.events.length);assert.equal(m.heartbeats,heartbeat.entries.length);assert.ok(ready_ms<30000,'full public data becomes ready within 30 seconds');
  if(width>=1024){assert.ok(m.journal.x+m.journal.w<=m.feed.x+1);assert.ok(m.journal.h>400&&m.feed.h>400);}else{assert.equal(m.default_panel,'journals');assert.equal(m.feed.w,0);}
  assert.equal(await page.$('#heartbeats-panel'),null);assert.equal(await page.$('#sc-context'),null);
  await page.$eval('#je-1031 .research-originals',e=>e.open=true);
  const originals=await page.$eval('#je-1031 .research-originals',e=>({open:e.open,svgs:e.querySelectorAll('.journal-svg svg').length,markdown:e.textContent.length}));
  assert.ok(originals.open&&originals.svgs>0&&originals.markdown>1000,'original session artwork and full journal remain accessible');
  const reflection=await page.$('#je-1031 .research-reflection details');assert.ok(reflection,'real session 1031 reflections are linked');
  await reflection.evaluate(e=>e.open=true);
  const reflectionSvgs=await reflection.evaluate(e=>e.querySelectorAll('svg').length);assert.ok(reflectionSvgs>0,'original reflection artwork remains accessible');
  m.source_graphs={journal_svgs:originals.svgs,reflection_svgs:reflectionSvgs,full_journal_characters:originals.markdown};
  m.source_graphs.visible=await page.evaluate(()=>{
   const j=document.querySelector('.research-journal').getBoundingClientRect();
   const visible=selector=>[...document.querySelectorAll(selector)].map(e=>e.getBoundingClientRect()).filter(r=>r.width>0&&r.height>0).map(r=>({width:r.width,height:r.height,within_journal:r.x>=j.x&&r.right<=j.right+1}));
   return {journal:visible('#je-1031 .research-originals .journal-svg svg'),reflection:visible('#je-1031 .research-reflection details[open] svg')};
  });
  for(const graphs of Object.values(m.source_graphs.visible))assert.ok(graphs.length>0&&graphs.every(g=>g.within_journal),'source graphs visibly render within the journal');
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'open source diagrams create no page overflow');
  await reflection.evaluate(e=>e.open=false);await page.$eval('#je-1031 .research-originals',e=>e.open=false);
  await page.$eval('.research-journal',e=>e.scrollTop=0);
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'opening source diagrams creates no page overflow');
  await page.screenshot({path:path.join(out,'public-preview-'+width+'.png')});
 }
 // The uncapped index actually exposes an old record, whose full body fetches
 // on expansion; no synthetic entries or activity are injected for this test.
 await page.setViewport({width:1287,height:1000});
 const old=index.find(s=>String(s.id)==='100');assert.ok(old);
 const start=performance.now();await page.evaluate(()=>toggleJournal('100'));
 await page.waitForFunction(()=>{const e=document.querySelector('#je-100 .journal-content');return e&&!e.hasAttribute('data-lazy')&&e.textContent.length>500;});
 result.historical_open={id:'100',elapsed_ms:Math.round(performance.now()-start),text_characters:await page.$eval('#je-100 .journal-content',e=>e.textContent.length)};
 result.source_hashes_at_end=hashes();result.source_changed=JSON.stringify(result.source_hashes)!==JSON.stringify(result.source_hashes_at_end);
 assert.deepEqual(result.errors,[],'no runtime errors');result.passed=true;save();
 console.log('PASS public preview: full real activity, 1030+ historical records, exactly two frames, session 1031 source diagrams, desktop/phone bounds, old-session lazy fetch and no runtime errors.');
} catch(e){result.passed=false;result.failure=e.stack;save();throw e;} finally {await browser.close();}
