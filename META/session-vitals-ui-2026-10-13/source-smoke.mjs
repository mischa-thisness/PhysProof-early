import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import {spawn,execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {createRequire} from 'node:module';
import {buildSpaHtml} from '../../dashboard/src/html/shell.js';
import {CLIENT_APP_JS} from '../../dashboard/src/html/client-app.js';
const root=fileURLToPath(new URL('../../',import.meta.url));
// Use an existing isolated dependency installation without generating any
// project assets or running the Worker/deploy entry points.
const deps=process.env.PHYSPROOF_TEST_DEPS;
assert.ok(deps,'PHYSPROOF_TEST_DEPS must name the dependency fixture root');
const {build}=await import(deps+'/dashboard/node_modules/esbuild/lib/main.js');
const baseline=execFileSync('git',['show','501f82d79826ff9e0852037e1668b2ec44fe2721:dashboard/src/html/client-app.js'],{cwd:root,encoding:'utf8',maxBuffer:20*1024*1024});
const oldBundle=await build({stdin:{contents:baseline,resolveDir:root+'dashboard/src/html',sourcefile:'client-app.js'},bundle:true,platform:'node',format:'esm',write:false,logLevel:'silent'});
const old=await import('data:text/javascript;base64,'+Buffer.from(oldBundle.outputFiles[0].text).toString('base64'));
const html=buildSpaHtml();assert.ok(html.includes(CLIENT_APP_JS));
for(const [name,body] of [['baseline',html.replace(CLIENT_APP_JS,()=>old.CLIENT_APP_JS)],['candidate',html]]){
 const server=http.createServer((req,res)=>{
  if(/\.(?:js|css)(?:\?|$)/.test(req.url)){res.writeHead(200,{'Content-Type':req.url.includes('.css')?'text/css':'application/javascript'});res.end('');return;}
  if(req.url.startsWith('/atlas')){res.writeHead(404);res.end('Atlas is outside this source-shell fixture');return;}
  res.writeHead(200,{'Content-Type':'text/html; charset=utf-8'});res.end(body);
 });
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
 const url='http://127.0.0.1:'+server.address().port;
 const result=await new Promise(resolve=>{
  const p=spawn(process.execPath,['tests/dashboard-smoke.js','--url',url,'--skip-server'],{cwd:root,env:{...process.env,NODE_PATH:deps+'/tests/node_modules',NODE_NO_WARNINGS:'1'}});
  let output='';p.stdout.on('data',c=>{output+=c;process.stdout.write(c);});p.stderr.on('data',c=>{output+=c;process.stderr.write(c);});p.on('close',exit=>resolve({exit,output}));
 });
 if(name==='candidate') {
  const puppeteer=createRequire(import.meta.url)(deps+'/tests/node_modules/puppeteer');
  const browser=await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']});
  try {
   const page=await browser.newPage(); await page.setViewport({width:1440,height:1000});
   await page.setRequestInterception(true);
   page.on('request',r=>{ if(r.url().includes('/api/'))r.respond({status:200,contentType:'application/json',body:'{}'});else if(r.url().startsWith(url))r.continue();else r.abort(); });
   await page.goto(url+'/live',{waitUntil:'domcontentloaded'});await page.waitForFunction('typeof renderLiveView === "function"');
   const controls=await page.evaluate(()=>{
    const now=Date.now(),iso=ms=>new Date(ms).toISOString();
    appData={state:{sorry_db:{session:955,stats:{},sorrys:[]}},sessions:[],events:[],sessionVitals:{schema_version:2,session_id:'955',session_state:'active',session_started_at:iso(now-600000),session_ended_at:null,session_elapsed_min:8,session_clock_source:'dated-session-events',ts:iso(now-120000),received_at:iso(now-30000),session_proofs:2,proof_velocity_h:15,harness_metrics_status:'unverified',active_agents:null,total_agents:null,build_status:'clean',sorrys_open:9}};
    SC.session='';SC.investigation='';currentView='live';renderLiveView();
    const read=()=>document.getElementById('session-elapsed-vitals').textContent;
    const active=read();Object.assign(appData.sessionVitals,{session_state:'completed',session_ended_at:iso(now-180000),session_elapsed_min:7});updateRelativeTimes();const completed=read();
    appData.sessionVitals.session_elapsed_min=null;updateRelativeTimes();const unknown=read();
    SC.session='954';renderLiveView();const historical=read();
    return {active,completed,unknown,historical};
   });
   assert.match(controls.active,/Session 955.*10m/);assert.match(controls.completed,/7m \(completed\)/);assert.match(controls.unknown,/Elapsed unavailable/);assert.equal(controls.historical,'');
   fs.writeFileSync(new URL('browser-controls.json',import.meta.url),JSON.stringify(controls,null,2)+'\n');console.log('PASS real browser project clock, completion, unknown and historical controls');
  } finally {await browser.close();}
 }
 await new Promise(resolve=>server.close(resolve));
 fs.writeFileSync(new URL('smoke-'+name+'.log',import.meta.url),result.output);
 assert.equal(result.exit,0,name+' source-shell smoke');
 console.log('PASS '+name+' source-shell smoke');
}
