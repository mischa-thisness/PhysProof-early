// Exercise the actual bundled Worker, paper downloads and searchable gallery.
// Run after dashboard/npm run build. --url URL checks the same contract live.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createHash } from 'node:crypto';
import puppeteer from 'puppeteer';
import worker from '../dashboard/dist/index.js';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const artifact = path.join(root, 'Papers/stochastic-superoptimization');
const output = path.join(root, '.render-out/stoke-paper');
fs.mkdirSync(output, { recursive:true });
const slug = '/stochastic-superoptimization';
const arg = process.argv.indexOf('--url');
let base = arg < 0 ? null : process.argv[arg + 1].replace(/\/$/, '');
const sha = data => createHash('sha256').update(data).digest('hex');
const records = [], errors = [];
let server, browser;
try {
  if (!base) {
    server = http.createServer(async (req, res) => {
      try {
        const reply = await worker.fetch(new Request('http://localhost' + req.url),
          { PHYSPROOF:{get:async()=>null} }, { waitUntil(){} });
        res.writeHead(reply.status, Object.fromEntries(reply.headers));
        res.end(Buffer.from(await reply.arrayBuffer()));
      } catch (error) { res.writeHead(500); res.end(error.message); }
    });
    await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
    base = 'http://127.0.0.1:' + server.address().port;
  }
  for (const [name, contentType, disposition] of [
    ['paper.pdf','application/pdf','inline'],
    ['paper.md','text/markdown','attachment'],
    ['plain-language.md','text/markdown','attachment'],
    ['refs.bib','application/x-bibtex','attachment'],
    ['claim-audit.json','application/json','attachment'],
  ]) {
    const response = await fetch(base + slug + '/' + name);
    assert.equal(response.status, 200, name);
    assert(response.headers.get('content-type').startsWith(contentType), name);
    assert(response.headers.get('content-disposition').startsWith(disposition), name);
    assert.equal(response.headers.get('x-content-type-options'), 'nosniff', name);
    const actual = Buffer.from(await response.arrayBuffer());
    const expected = fs.readFileSync(path.join(artifact, name));
    if (name.endsWith('.json')) assert.deepEqual(JSON.parse(actual), JSON.parse(expected));
    else assert.equal(sha(actual), sha(expected), name + ' exact bytes');
    records.push({download:name, bytes:actual.length, sha256:sha(actual)});
  }
  const trailing = await fetch(base + slug + '/');
  assert.equal(trailing.status, 200);
  assert.match(await trailing.text(), /Let Search Wander/);
  assert.equal((await fetch(base + slug + '/missing.pdf')).status, 404);
  const launch = { headless:true, args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader'] };
  if (!process.env.PUPPETEER_EXECUTABLE_PATH && !fs.existsSync(puppeteer.executablePath())) launch.executablePath = puppeteer.executablePath('chrome');
  browser = await puppeteer.launch(launch);
  const page = await browser.newPage();
  page.on('pageerror', error => errors.push(error.message));
  // This is a local rendering contract, independent of third-party CDN uptime.
  // All same-origin scripts, downloads, glossary data and styles execute normally.
  await page.setRequestInterception(true);
  page.on('request', req => {
    if (req.url().startsWith(base) || req.url().startsWith('data:')) req.continue();
    else if (req.resourceType() === 'script') req.respond({status:200,contentType:'application/javascript',body:''});
    else if (req.resourceType() === 'stylesheet') req.respond({status:200,contentType:'text/css',body:''});
    else req.abort('blockedbyclient');
  });
  const expectedSections = JSON.parse(fs.readFileSync(path.join(artifact,'plain-language.json'))).sections;
  for (const width of [1440,768,360]) {
    await page.setViewport({width, height:1000});
    await page.goto(base + slug, {waitUntil:'domcontentloaded',timeout:60000});
    await page.waitForSelector('.lab-interactive:not([hidden])');
    await page.evaluate(() => document.fonts.ready);
    const paper = await page.evaluate(() => {
      const main = document.querySelector('main');
      const ids = [...document.querySelectorAll('[id]')].map(e=>e.id);
      return {
        width:innerWidth, documentWidth:document.documentElement.scrollWidth,
        title:document.querySelector('h1')?.innerText.replace(/\s+/g,' '),
        textLength:main?.textContent.length,
        broken:[...main.querySelectorAll('a[href^="#"]')].map(e=>e.hash.slice(1)).filter(id=>id&&!document.getElementById(decodeURIComponent(id))),
        duplicates:ids.filter((id,index)=>ids.indexOf(id)!==index),
        mathErrors:[...main.querySelectorAll('.katex-error,.MathJax_Error')].map(e=>e.textContent),
        back:!!document.querySelector('.pp-back-papers[href="/papers"]'),
        related:!!document.querySelector('[aria-label="Continue reading"]'),
        explanations:document.querySelectorAll('details.pp-plg').length,
        glossary:document.querySelectorAll('script[src="/glossary-tooltips.js"]').length,
      };
    });
    assert.match(paper.title, /Let Search Wander/);
    assert(paper.textLength > 15000, 'full manuscript missing');
    assert(paper.documentWidth <= width + 1, 'horizontal paper overflow');
    assert.deepEqual(paper.broken, []);
    assert.deepEqual(paper.duplicates, []);
    assert.deepEqual(paper.mathErrors, []);
    assert(paper.back && paper.related);
    assert.equal(paper.explanations, expectedSections.length);
    assert.equal(paper.glossary, 1);
    assert.equal(await page.$$eval('main code .citations', nodes=>nodes.length),0, 'program arrays must not become source citations');
    await page.focus('[data-not-count="1"]');
    await page.keyboard.press('Enter');
    assert.match(await page.$eval('#not-status', e=>e.textContent), /wrong.*rejects/i);
    assert.match(await page.$eval('#not-incumbent', e=>e.textContent), /2 NOTs.*cost 2/);
    await page.click('[data-not-count="0"]');
    assert.match(await page.$eval('#not-incumbent', e=>e.textContent), /0 NOTs.*cost 0/);
    await page.click('[data-not-count="2"]');
    assert.match(await page.$eval('#not-status', e=>e.textContent), /more expensive.*rejects/i);
    assert.match(await page.$eval('#not-incumbent', e=>e.textContent), /cost 0/);
    await page.click('#not-reset');
    assert.match(await page.$eval('#not-incumbent', e=>e.textContent), /cost 2/);
    await page.$eval('#not-lab', e=>e.scrollIntoView({behavior:'instant',block:'start'}));
    await page.screenshot({path:path.join(output,'example-' + width + '.png')});
    await page.evaluate(() => scrollTo({top:0,behavior:'instant'}));
    await page.screenshot({path:path.join(output,'paper-' + width + '.png')});
    await page.goto(base + '/papers?find=superoptimization', {waitUntil:'domcontentloaded',timeout:60000});
    await page.waitForSelector('[data-paper="/stochastic-superoptimization"]');
    const gallery = await page.evaluate(() => {
      const card=document.querySelector('[data-paper="/stochastic-superoptimization"]');
      return {visible:!card.hidden, count:document.querySelectorAll('[data-paper="/stochastic-superoptimization"]').length,
        results:document.getElementById('paper-results').textContent,
        scope:card.querySelector('.pp-paper-scope').textContent,
        documentWidth:document.documentElement.scrollWidth};
    });
    assert(gallery.visible);
    assert.equal(gallery.count,1);
    assert.match(gallery.results,/^1 of /);
    assert.match(gallery.scope,/finite|Python|Lean/);
    assert(gallery.documentWidth <= width + 1, 'horizontal gallery overflow');
    await page.$eval('[data-paper="/stochastic-superoptimization"]', e=>e.scrollIntoView({behavior:'instant',block:'center'}));
    await page.screenshot({path:path.join(output,'papers-' + width + '.png')});
    records.push({paper,gallery});
  }
  await page.goto(base + slug, {waitUntil:'domcontentloaded',timeout:60000});
  await page.waitForSelector('.pp-plg-buttons:not([hidden])');
  await page.click('[data-plg-open="false"]');
  assert.equal(await page.$$eval('.pp-plg[open]', nodes=>nodes.length),0);
  await page.focus('.pp-plg summary');
  await page.keyboard.press('Enter');
  assert.equal(await page.$$eval('.pp-plg[open]', nodes=>nodes.length),1);
  await page.evaluate(() => dispatchEvent(new Event('beforeprint')));
  assert.equal(await page.$$eval('.pp-plg[open]', nodes=>nodes.length),expectedSections.length);
  await page.evaluate(() => dispatchEvent(new Event('afterprint')));
  assert.equal(await page.$$eval('.pp-plg[open]', nodes=>nodes.length),1);
  await page.setJavaScriptEnabled(false);
  await page.reload({waitUntil:'domcontentloaded', timeout:60000});
  assert.equal(await page.$$eval('.pp-plg[open]', nodes=>nodes.length),expectedSections.length);
  assert(await page.$eval('.pp-plg-body', e=>e.getBoundingClientRect().height > 0));
  assert(await page.$eval('.lab-interactive', e=>getComputedStyle(e).display === 'none'), 'no dead no-JS experiment controls');
  assert(await page.$eval('#print-paper', e=>getComputedStyle(e).display === 'none'), 'no dead no-JS print control');
  assert.deepEqual(errors, [], 'uncaught browser errors');
  fs.writeFileSync(path.join(output,'contract.json'), JSON.stringify({status:'PASS',base,records,errors,
    keyboard:true,noJavaScript:true,printRestoration:true,incorrectCandidateRejected:true,correctCheapCandidateAccepted:true,costIncreaseRejected:true},null,2)+'\n');
  console.log('PASS: five downloads; reading route and searchable Papers card at 1440/768/360px; NOT acceptance controls; scope, anchors, scripts, keyboard, no-JS and print explanations.');
} finally {
  if (browser) await browser.close();
  if (server) await new Promise(resolve=>server.close(resolve));
}
