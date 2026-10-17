// Focused real-Worker publication contract. Run against an explicitly started
// private local server; this script never starts, kills, or deploys a Worker.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createHash} from 'node:crypto';
import {createRequire} from 'node:module';
const [fixture,base,output]=process.argv.slice(2);
assert(fixture&&/^http:\/\/127\.0\.0\.1:\d+$/.test(base)&&output,'Expected fixture, local URL, output directory');
const require=createRequire(path.join(fixture,'tests/package.json'));
const puppeteer=require('puppeteer');
const paper=path.join(fixture,'Papers/theophyseval-gpt6');
fs.mkdirSync(output,{recursive:true});
const sha=data=>createHash('sha256').update(data).digest('hex');
const records=[],errors=[];
let browser;
try {
  for (const name of ['main.tex','publication-audit.json','source-audit.json','web-receipt.json']) {
    const response=await fetch(base+'/theophyseval-gpt6/'+name);
    assert.equal(response.status,200,name);
    assert.match(response.headers.get('Content-Disposition'),/^attachment;/,name);
    assert.equal(response.headers.get('X-Content-Type-Options'),'nosniff',name);
    const actual=Buffer.from(await response.arrayBuffer()),expected=fs.readFileSync(path.join(paper,name));
    if (name.endsWith('.tex')) {
      assert.match(response.headers.get('Content-Type'),/^application\/x-tex/);
      assert.equal(sha(actual),sha(expected));
    } else {
      assert.match(response.headers.get('Content-Type'),/^application\/json/);
      assert.deepEqual(JSON.parse(actual),JSON.parse(expected));
    }
    records.push({download:name,bytes:actual.length,source_sha256:sha(expected),response_sha256:sha(actual),exact_bytes:sha(actual)===sha(expected)});
  }
  const webReceipt=await (await fetch(base+'/theophyseval-gpt6/web-receipt.json')).json();
  assert.equal(webReceipt.html_sha256,sha(fs.readFileSync(path.join(paper,'index.html'))));
  for (const missing of ['paper.pdf','main.pdf','not-present.json']) assert.equal((await fetch(base+'/theophyseval-gpt6/'+missing)).status,404);
  assert.equal((await fetch(base+'/theophyseval-gpt6/')).status,200);
  const launch={headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']};
  if (!process.env.PUPPETEER_EXECUTABLE_PATH && !fs.existsSync(puppeteer.executablePath())) launch.executablePath=puppeteer.executablePath('chrome');
  browser=await puppeteer.launch(launch);
  const page=await browser.newPage();
  page.on('pageerror',e=>errors.push(e.message));
  await page.setRequestInterception(true);
  page.on('request',req=>{
    const url=req.url();
    if (url.startsWith(base)||url.startsWith('data:')) {
      if(url.includes('/api/'))req.respond({status:200,contentType:'application/json',body:'{}'});
      else req.continue();
    } else if(req.resourceType()==='script')req.respond({status:200,contentType:'application/javascript',body:''});
    else if(req.resourceType()==='stylesheet')req.respond({status:200,contentType:'text/css',body:''});
    else req.abort('blockedbyclient');
  });
  const source=fs.readFileSync(path.join(paper,'index.html'),'utf8');
  for (const width of [1440,768,360]) {
    await page.setViewport({width,height:1000});
    await page.goto(base+'/theophyseval-gpt6',{waitUntil:'domcontentloaded',timeout:60000});
    await page.evaluate(()=>document.fonts.ready);
    const evidence=await page.evaluate(source=>{
      const parsed=new DOMParser().parseFromString(source,'text/html');
      const text=el=>el.textContent.replace(/\s+/g,' ').trim();
      const ids=[...document.querySelectorAll('[id]')].map(e=>e.id);
      const main=document.querySelector('main')||document.body;
      return {width:innerWidth,documentWidth:document.documentElement.scrollWidth,
        title:document.querySelector('h1')?.innerText.replace(/\s+/g,' ').trim(),
        textLength:main.textContent.length,math:document.querySelectorAll('math').length,
        expectedMath:parsed.querySelectorAll('math').length,
        sourceHeadings:[...parsed.querySelectorAll('h1,h2,h3,h4,h5,h6')].map(text),
        actualHeadings:[...document.querySelectorAll('h1,h2,h3,h4,h5,h6')].map(text),
        broken:[...main.querySelectorAll('a[href^="#"]')].map(e=>decodeURIComponent(e.hash.slice(1))).filter(id=>id&&!document.getElementById(id)),
        duplicateIds:ids.filter((id,i)=>ids.indexOf(id)!==i),
        back:!!document.querySelector('.pp-back-papers[href="/papers"]'),
        related:!!document.querySelector('[aria-label="Continue reading"]'),
        citationGroups:document.querySelectorAll('.citation').length,
        tableBodyRows:[...main.querySelectorAll('table')].map(t=>t.querySelectorAll('tbody tr').length),
        expectedTableBodyRows:[...parsed.querySelectorAll('table')].map(t=>t.querySelectorAll('tbody tr').length),
        model:main.textContent.includes('GPT-6-Astra')};
    },source);
    assert.match(evidence.title,/From Physics Benchmark Answers to Lean Certificates/);
    assert(evidence.textLength>15000);
    assert.equal(evidence.math,evidence.expectedMath);
    assert(evidence.math>=160);
    assert.deepEqual(evidence.expectedTableBodyRows,[8,2],'Expected local and raw-official result tables');
    assert.deepEqual(evidence.tableBodyRows,evidence.expectedTableBodyRows,'Worker preserves both result tables');
    for(const heading of evidence.sourceHeadings)assert(evidence.actualHeadings.includes(heading),'Missing heading: '+heading);
    assert.deepEqual(evidence.broken,[]);
    assert.deepEqual(evidence.duplicateIds,[]);
    assert(evidence.back&&evidence.related&&evidence.model);
    assert(evidence.documentWidth<=width+1,'Page overflow at '+width+': '+evidence.documentWidth);
    await page.screenshot({path:path.join(output,'paper-'+width+'.png')});
    await page.goto(base+'/papers?find=theophyseval%20gpt-6-astra',{waitUntil:'domcontentloaded',timeout:60000});
    await page.waitForSelector('[data-paper="/theophyseval-gpt6"]');
    const gallery=await page.evaluate(()=>{
      const cards=[...document.querySelectorAll('[data-paper="/theophyseval-gpt6"]')];
      return {count:cards.length,visible:!cards[0]?.hidden,label:cards[0]?.querySelector('h3')?.textContent,
        scope:cards[0]?.querySelector('.pp-paper-scope')?.textContent,
        results:document.querySelector('#paper-results')?.textContent,
        documentWidth:document.documentElement.scrollWidth};
    });
    assert.equal(gallery.count,1);assert(gallery.visible);assert.match(gallery.label,/GPT-6-Astra/);
    assert.match(gallery.scope,/official benchmark score/);assert.match(gallery.results,/^1 of /);
    assert(gallery.documentWidth<=width+1);
    await page.$eval('[data-paper="/theophyseval-gpt6"]',e=>e.scrollIntoView({block:'center'}));
    await page.screenshot({path:path.join(output,'gallery-'+width+'.png')});
    records.push({paper:evidence,gallery});
  }
  await page.setJavaScriptEnabled(false);
  await page.goto(base+'/theophyseval-gpt6',{waitUntil:'domcontentloaded',timeout:60000});
  assert(await page.$eval('math',e=>e.getBoundingClientRect().width>0),'Native MathML without JavaScript');
  assert.deepEqual(errors,[]);
  fs.writeFileSync(path.join(output,'contract.json'),JSON.stringify({status:'PASS',base,records,errors,nativeMathMLWithoutJavaScript:true,
    scope:'Actual bundled Worker in local Wrangler; external resources blocked/stubbed and /api calls stubbed as in standard dashboard smoke. No production deployment.'},null,2)+'\n');
  console.log(JSON.stringify({status:'PASS',widths:[1440,768,360],downloads:4,exactTex:true,allJSONSemanticallyEqual:true,errors,output}));
} finally {if(browser)await browser.close();}
