#!/usr/bin/env node
// Focused, non-mutating live readback. No request interception, API fixtures,
// browser clock overrides, publication, or repository writes.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {createRequire} from 'node:module';
import {isDeepStrictEqual} from 'node:util';
const root='/home/mischa/.codex/worktrees/life-computation-intake/PhysProof';
const require=createRequire(path.join(root,'tests/package.json'));
const puppeteer=require('puppeteer');
const args=process.argv.slice(2);
function option(name,fallback){const i=args.indexOf(name);if(i<0)return fallback;if(!args[i+1]||args[i+1].startsWith('--'))throw Error('Missing value for '+name);return args[i+1];}
if(args.includes('--help')){
  console.log('node /tmp/heritable-live-readback.mjs [--url https://physproof.thisness.us] [--receipt /tmp/heritable-live-readback.json] [--screenshots /tmp/heritable-live-readback]');
  process.exit(0);
}
const base=new URL(option('--url','https://physproof.thisness.us'));
if(!['http:','https:'].includes(base.protocol)||base.username||base.password)throw Error('Use an HTTP(S) site URL without credentials');
const receiptPath=path.resolve(option('--receipt','/tmp/heritable-live-readback.json'));
const screenshotDir=path.resolve(option('--screenshots','/tmp/heritable-live-readback'));
for(const output of [receiptPath,screenshotDir])if(output==='/tmp'||!output.startsWith('/tmp/'))throw Error('Readback outputs must stay under /tmp');
const url=p=>new URL(p,base.origin).href;
const sha=b=>crypto.createHash('sha256').update(b).digest('hex');
const downloads=[
  {name:'PDF',route:'/heritable-whole/paper.pdf',file:'paper.pdf',mime:'application/pdf',exact:true},
  {name:'Markdown',route:'/heritable-whole/paper.md',file:'paper.md',exact:true},
  {name:'Bibliography JSON',route:'/heritable-whole/bibliography.json',file:'bibliography.json',exact:true},
  {name:'Claim audit JSON',route:'/heritable-whole/claim-audit.json',file:'claim-audit.json',exact:true},
].map(x=>({...x,localPath:path.join(root,'Papers/heritable-whole',x.file)}));
const sourceAtStart=new Map(downloads.map(x=>[x.localPath,fs.readFileSync(x.localPath)]));
const receipt={started_at:new Date().toISOString(),origin:base.origin,local_root:root,network_policy:'All pages and downloads use real network responses. No request interception, JSON/API substitution, time override, or authentication mutation.',checks:[],pages:[],downloads:[],errors:[],screenshots:[]};
function check(ok,label,details){receipt.checks.push({status:ok?'PASS':'FAIL',label,...(details===undefined?{}:{details})});console.log((ok?'PASS ':'FAIL ')+label);return ok;}
async function fetchDownload(item){
  try{
    const response=await fetch(url(item.route),{headers:{'Cache-Control':'no-cache'},signal:AbortSignal.timeout(60000)});
    const actual=Buffer.from(await response.arrayBuffer());const expected=sourceAtStart.get(item.localPath);
    const d={name:item.name,url:response.url,status:response.status,content_type:response.headers.get('content-type'),remote_bytes:actual.length,local_bytes:expected.length,remote_sha256:sha(actual),local_sha256:sha(expected),comparison:item.exact?'exact bytes':'parsed JSON equality'};
    receipt.downloads.push(d);check(response.status===200,item.name+' returns HTTP 200',response.status);
    if(item.mime)check(d.content_type?.split(';')[0].trim().toLowerCase()===item.mime,'PDF has application/pdf MIME',d.content_type);
    if(item.exact)check(actual.equals(expected),item.name+' bytes equal the current local file',{local_sha256:d.local_sha256,remote_sha256:d.remote_sha256});
    else check(isDeepStrictEqual(JSON.parse(actual.toString('utf8')),JSON.parse(expected.toString('utf8'))),item.name+' matches local JSON');
  }catch(error){check(false,item.name+' download completed',error.message);}
}
let browser;
async function pageCase(label,route,viewport,test){
  const page=await browser.newPage();const record={label,url:url(route),viewport,page_errors:[],api_responses:[],request_failures:[]};receipt.pages.push(record);
  page.on('pageerror',e=>record.page_errors.push(e.message));
  page.on('response',r=>{const u=new URL(r.url());if(u.origin===base.origin&&u.pathname.startsWith('/api/'))record.api_responses.push({url:u.href,status:r.status()});});
  page.on('requestfailed',r=>record.request_failures.push({url:r.url(),type:r.resourceType(),error:r.failure()?.errorText}));
  try{
    await page.setCacheEnabled(false);await page.setExtraHTTPHeaders({'Cache-Control':'no-cache'});await page.setViewport(viewport);
    const response=await page.goto(url(route),{waitUntil:'domcontentloaded',timeout:90000});record.status=response?.status();
    check(record.status===200,label+' returns HTTP 200',record.status);await test(page,record);
    const screenshot=path.join(screenshotDir,label.replace(/[^a-z0-9-]/gi,'-')+'.png');await page.screenshot({path:screenshot});receipt.screenshots.push(screenshot);
  }catch(error){record.error=error.message;check(false,label+' completed',error.message);}
  finally{check(record.page_errors.length===0,label+' has no uncaught page errors',record.page_errors);await page.close();}
}
async function feature(page,record){
  await page.waitForSelector('#pp-paper-feature a',{visible:true,timeout:45000});
  const result=await page.evaluate(()=>{
    const feature=document.getElementById('pp-paper-feature'),link=feature.querySelector('a'),r=link.getBoundingClientRect(),s=getComputedStyle(link),hit=document.elementFromPoint(r.left+r.width/2,r.top+r.height/2);
    return {count:document.querySelectorAll('#pp-paper-feature').length,href:link.getAttribute('href'),text:link.textContent.trim(),visible:s.display!=='none'&&s.visibility!=='hidden'&&s.opacity!=='0'&&r.width>0&&r.height>0,insideViewport:r.left>=0&&r.right<=innerWidth+1&&r.top>=0&&r.bottom<=innerHeight+1,uncovered:link===hit||link.contains(hit),bounds:{left:r.left,right:r.right,top:r.top,bottom:r.bottom},viewport:{width:innerWidth,height:innerHeight}};
  });record.feature=result;
  check(result.count===1&&result.visible&&result.insideViewport&&result.uncovered,record.label+' header promotion is visible and unobstructed',result);
  check(result.href==='/heritable-whole',record.label+' header promotion links to /heritable-whole',result.href);
}
async function papers(page,record){
  await page.waitForSelector('[data-paper="/heritable-whole"]',{timeout:45000});
  const result=await page.$$eval('[data-paper="/heritable-whole"]',nodes=>({count:nodes.length,text:nodes[0]?.textContent.trim(),tag:nodes[0]?.tagName,href:nodes[0]?.getAttribute('href')}));record.card=result;
  check(result.count===1,record.label+' has exactly one permanent paper card',result);
}
async function paper(page,record){
  await page.waitForFunction(()=>document.querySelectorAll('figure.hw-figure').length===4&&!!window.PP_HERITABLE,{timeout:45000});
  await page.evaluate(async()=>{await Promise.race([document.fonts.ready,new Promise(resolve=>setTimeout(resolve,12000))]);await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));});
  const result=await page.evaluate(()=>({title:document.title,bodyClass:document.body.className,figures:[...document.querySelectorAll('figure.hw-figure')].map(f=>({id:f.id,width:f.getBoundingClientRect().width,height:f.getBoundingClientRect().height})),viewportWidth:innerWidth,documentWidth:document.documentElement.scrollWidth,bodyWidth:document.body.scrollWidth,overflowingElements:[...document.querySelectorAll('.hw-publication *')].map(e=>({tag:e.tagName,id:e.id,className:typeof e.className==='string'?e.className:'',rect:e.getBoundingClientRect()})).filter(e=>e.rect.width>0&&(e.rect.left<-.5||e.rect.right>innerWidth+1)).slice(0,12).map(e=>({tag:e.tag,id:e.id,className:e.className,left:e.rect.left,right:e.rect.right}))}));record.paper=result;
  check(result.title.includes('The Heritable Whole')&&result.bodyClass.split(/\s+/).includes('hw-paper'),record.label+' renders the authored paper');
  const expected=['fig-causal-map','fig-discovery-takeover','fig-integration','fig-replication'].sort();
  check(isDeepStrictEqual(result.figures.map(f=>f.id).sort(),expected)&&result.figures.every(f=>f.width>0&&f.height>0),record.label+' renders four figures',result.figures);
  check(result.documentWidth<=result.viewportWidth+1&&result.bodyWidth<=result.viewportWidth+1,record.label+' has no horizontal page overflow',{viewport:result.viewportWidth,document:result.documentWidth,body:result.bodyWidth,candidates:result.overflowingElements});
}
async function preservedHeader(page,record){
  await feature(page,record);
  await page.waitForFunction(()=>document.querySelectorAll('#stats-inline .pp-stat-clickable').length===19,{timeout:45000});
  const toggle=await page.$('#stats-toggle-btn');if(toggle&&await toggle.isVisible())await toggle.click();
  const data=await page.evaluate(()=>{const q=s=>document.querySelector(s),stats=[...document.querySelectorAll('#stats-inline .pp-stat-clickable')],box=e=>{const r=e.getBoundingClientRect();return {width:r.width,height:r.height,left:r.left,right:r.right};};return {metricCount:stats.length,visibleMetrics:stats.filter(e=>e.getBoundingClientRect().height>0).length,removedDecorations:document.querySelectorAll('.lens-icon,#sidebar-mascot,#claude-spinner,.pp-live-dot').length,liveText:q('#header [data-nav="live"]')?.textContent.trim(),logo:box(q('.logo-wrap')),live:box(q('#header [data-nav="live"]')),divider:getComputedStyle(q('#stats-inline')).borderTopWidth,viewport:innerWidth,documentWidth:document.documentElement.scrollWidth};});
  record.preservedHeader=data;
  check(data.metricCount===19&&data.visibleMetrics===19,record.label+' retains all 19 metrics',data);
  check(data.removedDecorations===0&&data.liveText==='Live'&&data.divider==='0px',record.label+' retains clean compact header and removed decorations',data);
  check(data.documentWidth<=data.viewport+1,record.label+' has no horizontal overflow',data);
  if(data.viewport>=1280)check(data.logo.height===38&&data.live.height===38,record.label+' retains 38px compact identity controls',data);
}
async function astra(page,record){
  await page.waitForSelector('.story-sheet h1',{visible:true,timeout:45000});
  const result=await page.evaluate(()=>({title:document.title,heading:document.querySelector('.story-sheet h1').textContent,text:document.querySelector('.story-sheet').textContent.length,viewport:innerWidth,width:document.documentElement.scrollWidth}));record.astra=result;
  check(result.heading.includes('GPT-6 Astra')&&result.text>3000,record.label+' preserves authored Astra companion',result);
  check(result.width<=result.viewport+1,record.label+' has no horizontal overflow',result);
}
try{
  fs.mkdirSync(screenshotDir,{recursive:true});fs.mkdirSync(path.dirname(receiptPath),{recursive:true});
  await Promise.all(downloads.map(fetchDownload));
  const launch={headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']};
  const browserConfig=puppeteer.default?.configuration||{};
  if(!process.env.PUPPETEER_EXECUTABLE_PATH&&!browserConfig.executablePath&&browserConfig.defaultBrowser==='chrome'&&!browserConfig.chrome?.version&&!fs.existsSync(puppeteer.executablePath()))launch.executablePath=puppeteer.executablePath('chrome');
  browser=await puppeteer.launch(launch);
  for(const viewport of [{width:1440,height:1000},{width:390,height:844}]){
    const size=viewport.width+'x'+viewport.height;
    await pageCase('home-'+size,'/',viewport,feature);
    await pageCase('papers-'+size,'/papers',viewport,async(p,r)=>{await feature(p,r);await papers(p,r);});
    await pageCase('paper-'+size,'/heritable-whole',viewport,paper);
    await pageCase('paper-slash-'+size,'/heritable-whole/',viewport,paper);
    await pageCase('live-header-'+size,'/live',viewport,preservedHeader);
    await pageCase('astra-'+size,'/astra-nature',viewport,astra);
  }
  for(const [file,expected]of sourceAtStart)check(fs.readFileSync(file).equals(expected),'Local source stayed stable: '+path.basename(file));
}catch(error){receipt.errors.push({message:error.message,stack:error.stack});check(false,'Live readback run completed',error.message);}
finally{
  if(browser)await browser.close();receipt.completed_at=new Date().toISOString();receipt.status=receipt.errors.length||receipt.checks.some(c=>c.status==='FAIL')?'FAIL':'PASS';
  receipt.check_count=receipt.checks.length;receipt.passed=receipt.checks.filter(c=>c.status==='PASS').length;
  fs.mkdirSync(path.dirname(receiptPath),{recursive:true});fs.writeFileSync(receiptPath,JSON.stringify(receipt,null,2)+'\n');
  console.log(receipt.status+': '+receipt.passed+'/'+receipt.check_count+' checks; receipt '+receiptPath);process.exitCode=receipt.status==='PASS'?0:1;
}
