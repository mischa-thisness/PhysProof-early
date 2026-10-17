#!/usr/bin/env node
// Isolated headless check: never opens or controls the user's browser/editor.
const fs = require('fs');
const path = require('path');
const http = require('http');
const crypto = require('crypto');
const puppeteer = require('puppeteer');
const root = path.resolve(__dirname, '../..');
const paper = path.join(root, 'Papers/theophyseval-gpt6');
const output = process.argv[2];
if (!output) throw new Error('Pass a private output directory');
fs.mkdirSync(output, {recursive:true});
const allowed = new Map([
  ['/theophyseval-gpt6', ['index.html','text/html; charset=utf-8']],
  ['/theophyseval-gpt6/main.tex', ['main.tex','application/x-tex; charset=utf-8']],
  ['/theophyseval-gpt6/publication-audit.json', ['publication-audit.json','application/json']],
  ['/theophyseval-gpt6/web-receipt.json', ['web-receipt.json','application/json']],
  ['/theophyseval-gpt6/source-audit.json', ['source-audit.json','application/json']],
]);
const hash = data => crypto.createHash('sha256').update(data).digest('hex');
(async()=>{
  let browser;
  const server = http.createServer((req,res)=>{
    const row = allowed.get(req.url);
    if (!row || !fs.existsSync(path.join(paper,row[0]))) {res.writeHead(404);res.end();return;}
    res.writeHead(200, {'Content-Type':row[1]});res.end(fs.readFileSync(path.join(paper,row[0])));
  });
  try {
    await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
    const base = `http://127.0.0.1:${server.address().port}`;
    browser=await puppeteer.launch({headless:true,executablePath:process.env.PUPPETEER_EXECUTABLE_PATH || '/opt/google/chrome/chrome',args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']});
    const page=await browser.newPage();const errors=[];const requests=[];
    page.on('pageerror',e=>errors.push(String(e)));page.on('request',r=>requests.push(r.url()));
    const sizes=[];
    for (const width of [1440,1024,768,390,360]) {
      await page.setViewport({width,height:1000});
      await page.goto(base+'/theophyseval-gpt6',{waitUntil:'networkidle0'});
      const value=await page.evaluate(()=>({
        viewport:innerWidth,documentWidth:document.documentElement.scrollWidth,
        math:document.querySelectorAll('math').length,
        visibleMath:[...document.querySelectorAll('math')].filter(m=>m.getBoundingClientRect().height>0).length,
        tableRows:document.querySelector('table').querySelectorAll('tbody tr').length,
        tables:document.querySelectorAll('table').length,
        officialTableRows:document.querySelectorAll('table')[1].querySelectorAll('tbody tr').length,
        references:document.querySelectorAll('.references>li').length,
        citationLinks:document.querySelectorAll('.citation a').length,
        missingFragments:[...document.querySelectorAll('a[href^="#"]')].filter(a=>!document.getElementById(a.hash.slice(1))).map(a=>a.hash),
        title:document.querySelector('h1').innerText,
        pending:document.querySelector('.status').innerText,
      }));
      if(value.documentWidth>width+1||value.math!==165||value.visibleMath!==165||value.tableRows!==8||value.tables!==2||value.officialTableRows!==2||value.references!==7||value.missingFragments.length) throw new Error('Reading check failed: '+JSON.stringify(value));
      sizes.push({width,...value});
      if(width===1440||width===390) {
        await page.screenshot({path:path.join(output,`reading-${width}.png`)});
        await page.evaluate(()=>document.documentElement.style.scrollBehavior='auto');
        await page.$eval('table',e=>e.scrollIntoView({block:'start'}));
        await page.screenshot({path:path.join(output,`table-${width}.png`)});
        await page.$eval('#sec\\:official',e=>e.scrollIntoView({block:'start'}));
        await page.screenshot({path:path.join(output,`official-${width}.png`)});
        await page.$eval('#post-freeze-access-and-boundary-audit',e=>e.scrollIntoView({block:'start'}));
        await page.screenshot({path:path.join(output,`access-audit-${width}.png`)});
        await page.$eval('math[display="block"]',e=>e.scrollIntoView({block:'start'}));
        await page.screenshot({path:path.join(output,`equations-${width}.png`)});
      }
    }
    await page.setJavaScriptEnabled(false);await page.reload({waitUntil:'networkidle0'});
    const withoutJS=await page.$eval('main',e=>e.innerText.length);
    if(withoutJS<20000)throw new Error('Reading content unavailable without JavaScript');
    const downloads=[];
    for(const [route,[file]] of allowed) {
      if(route==='/theophyseval-gpt6')continue;
      if(!fs.existsSync(path.join(paper,file)))throw new Error('Required download missing: '+file);
      const r=await fetch(base+route);const bytes=Buffer.from(await r.arrayBuffer());
      if(r.status!==200||hash(bytes)!==hash(fs.readFileSync(path.join(paper,file))))throw new Error('Download mismatch: '+file);
      downloads.push({file,sha256:hash(bytes),status:r.status});
    }
    const external=requests.filter(u=>!u.startsWith(base));
    if(errors.length||external.length)throw new Error(JSON.stringify({errors,external}));
    const receipt={checked_utc:new Date().toISOString(),scope:'Standalone reading edition on isolated local HTTP fixture; not Worker deployment evidence',html_sha256:hash(fs.readFileSync(path.join(paper,'index.html'))),sizes,downloads,javascript_disabled_text_characters:withoutJS,uncaught_errors:errors,external_requests:external};
    fs.writeFileSync(path.join(output,'reading-browser-check.json'),JSON.stringify(receipt,null,2)+'\n');
    console.log(JSON.stringify({result:'passed',widths:sizes.map(x=>x.width),math_expressions:165,downloads:downloads.length,external_requests:external.length}));
  } finally {if(browser)await browser.close();await new Promise(resolve=>server.close(resolve));}
})().catch(e=>{console.error(e);process.exitCode=1;});
