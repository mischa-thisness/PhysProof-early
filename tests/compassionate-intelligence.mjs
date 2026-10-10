// Publication contract: complete manuscript, usable math/navigation, unchanged
// downloadable artifacts, and a searchable permanent card at desktop/mobile widths.
// Run after npm run build in dashboard/. Optional --url verifies a live deployment.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createHash } from 'node:crypto';
import puppeteer from 'puppeteer';
import worker from '../dashboard/dist/index.js';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const artifact = path.join(root, 'Papers/compassionate-intelligence');
const output = path.join(root, '.render-out/compassionate-intelligence');
fs.mkdirSync(output, { recursive:true });
const args = process.argv.slice(2), urlIndex = args.indexOf('--url');
const sha = data => createHash('sha256').update(data).digest('hex');
const records = [];
let server, browser;
let base = urlIndex < 0 ? null : args[urlIndex + 1].replace(/\/$/, '');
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
  for (const [route, name, contentType] of [
    ['paper.pdf','compassionate-intelligence.pdf','application/pdf'],
    ['paper.md','paper.md','text/markdown'],
    ['refs.bib','refs.bib','application/x-bibtex'],
    ['review-bundle.zip','compassionate-intelligence-review-bundle.zip','application/zip'],
  ]) {
    const response = await fetch(base + '/compassionate-intelligence/' + route);
    assert.equal(response.status, 200, route);
    assert(response.headers.get('content-type').startsWith(contentType), route);
    const actual = Buffer.from(await response.arrayBuffer());
    const expected = fs.readFileSync(path.join(artifact, name));
    assert.equal(sha(actual), sha(expected), route + ' exact bytes');
    records.push({download:route, bytes:actual.length, sha256:sha(actual)});
  }
  const launch = { headless:true, args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader'] };
  if (!process.env.PUPPETEER_EXECUTABLE_PATH && !fs.existsSync(puppeteer.executablePath())) launch.executablePath = puppeteer.executablePath('chrome');
  browser = await puppeteer.launch(launch);
  const page = await browser.newPage();
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  for (const width of [1440, 768, 390]) {
    await page.setViewport({width, height:1000});
    await page.goto(base + '/compassionate-intelligence', {waitUntil:'domcontentloaded', timeout:60000});
    await page.waitForFunction(() => !!window.katex && document.querySelectorAll('.ci-manuscript .katex').length > 20, {timeout:20000});
    const result = await page.evaluate(() => {
      const body = document.querySelector('.ci-manuscript');
      const ids = [...document.querySelectorAll('[id]')].map(e=>e.id);
      return { width:innerWidth, documentWidth:document.documentElement.scrollWidth,
        title:document.querySelector('.ci-title h1').textContent,
        references:body.querySelectorAll('[id^="ref-"]').length,
        figures:body.querySelectorAll('figure svg').length,
        math:body.querySelectorAll('.katex').length,
        mathErrors:[...body.querySelectorAll('.katex-error')].map(e=>e.textContent),
        broken:[...document.querySelectorAll('.ci-publication a[href^="#"]')].map(e=>e.hash.slice(1)).filter(id=>id&&!document.getElementById(decodeURIComponent(id))),
        duplicates:ids.filter((id,index)=>ids.indexOf(id)!==index),
        backToPapers:!!document.querySelector('.pp-back-papers[href="/papers"]'),
        related:!!document.querySelector('[aria-label="Continue reading"]'),
        textLength:body.textContent.length };
    });
    assert.match(result.title, /Compassionate intelligence/);
    assert.equal(result.references, 27);
    assert.equal(result.figures, 2);
    assert(result.math > 100, 'mathematical content missing');
    assert.deepEqual(result.mathErrors, []);
    assert.deepEqual(result.broken, []);
    assert.deepEqual(result.duplicates, []);
    assert(result.backToPapers && result.related);
    assert(result.textLength > 75000, 'manuscript unexpectedly short');
    assert(result.documentWidth <= width + 1, 'horizontal page overflow: ' + JSON.stringify(result));
    await page.screenshot({path:path.join(output,'paper-' + width + '.png'), fullPage:false});
    await page.goto(base + '/papers?find=compassionate', {waitUntil:'domcontentloaded',timeout:60000});
    await page.waitForSelector('[data-paper="/compassionate-intelligence"]');
    const gallery = await page.evaluate(() => {
      const card=document.querySelector('[data-paper="/compassionate-intelligence"]');
      return { visible:!card.hidden, cards:document.querySelectorAll('[data-paper="/compassionate-intelligence"]').length,
        results:document.getElementById('paper-results').textContent,
        href:card.getAttribute('href'), width:document.documentElement.scrollWidth };
    });
    assert(gallery.visible);
    assert.equal(gallery.cards,1);
    assert.match(gallery.results,/^1 of /);
    assert(gallery.width <= width + 1);
    await page.screenshot({path:path.join(output,'papers-' + width + '.png'),fullPage:false});
    records.push({paper:result,gallery});
  }
  assert.deepEqual(errors, [], 'uncaught browser errors');
  fs.writeFileSync(path.join(output,'publication-contract.json'), JSON.stringify({status:'PASS',base,records,errors},null,2)+'\n');
  console.log('PASS: four exact-byte downloads; 27 references; two embedded figures; complete rendered math and anchors; permanent searchable card at 1440, 768 and 390 px.');
} finally {
  if (browser) await browser.close();
  if (server) await new Promise(resolve=>server.close(resolve));
}
