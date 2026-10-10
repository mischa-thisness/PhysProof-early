// Reader contract: every manuscript section has its own complete explanation,
// usable with keyboard, on narrow screens, in print, and without JavaScript.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import puppeteer from 'puppeteer';
import worker from '../dashboard/dist/index.js';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const output = path.join(root, '.render-out/papers-plain-language');
fs.mkdirSync(output, {recursive:true});
const arg = process.argv.indexOf('--url');
let base = arg < 0 ? null : process.argv[arg + 1].replace(/\/$/, '');
let server, browser;
const records = [], errors = [];
try {
  if (!base) {
    server = http.createServer(async (req, res) => {
      try {
        const reply = await worker.fetch(new Request('http://localhost' + req.url),
          {PHYSPROOF:{get:async()=>null}}, {waitUntil(){}});
        res.writeHead(reply.status, Object.fromEntries(reply.headers));
        res.end(Buffer.from(await reply.arrayBuffer()));
      } catch (error) { res.writeHead(500); res.end(error.message); }
    });
    await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
    base = 'http://127.0.0.1:' + server.address().port;
  }
  const launch = {headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']};
  if (!process.env.PUPPETEER_EXECUTABLE_PATH && !fs.existsSync(puppeteer.executablePath())) launch.executablePath = puppeteer.executablePath('chrome');
  browser = await puppeteer.launch(launch);
  for (const slug of ['compassionate-intelligence', 'heritable-whole']) {
    const dir = path.join(root, 'Papers', slug);
    const manuscript = fs.readFileSync(path.join(dir, 'paper.md'), 'utf8');
    const expectedHeadings = [...manuscript.matchAll(/^#{2,3} (.+)$/gm)].map(m=>m[1]);
    const expected = JSON.parse(fs.readFileSync(path.join(dir, 'plain-language.json'))).sections;
    assert.deepEqual(expected.map(item=>item.heading), expectedHeadings);
    const download = await fetch(base + '/' + slug + '/plain-language.md');
    assert.equal(download.status, 200);
    assert.match(download.headers.get('content-type'), /^text\/markdown/);
    assert.match(download.headers.get('content-disposition'), /^attachment;/);
    assert.equal(await download.text(), fs.readFileSync(path.join(dir, 'plain-language.md'), 'utf8'));
    const page = await browser.newPage();
    page.on('pageerror', error => errors.push(error.message));
    await page.setViewport({width:1440, height:1000});
    await page.goto(base + '/' + slug, {waitUntil:'domcontentloaded',timeout:60000});
    await page.waitForSelector('.pp-plg-buttons:not([hidden])');
    const actual = await page.evaluate(() => [...document.querySelectorAll('details.pp-plg')].map(item=>({
      heading:item.previousElementSibling.textContent,
      anchor:item.dataset.section,
      previousId:item.previousElementSibling.id,
      open:item.open,
      text:[...item.querySelectorAll('.pp-plg-body > p:not(.pp-plg-reason):not(.pp-plg-limit)')].map(p=>p.textContent).join('\n\n'),
      confidence:item.querySelector('.plg-conf').textContent,
      justification:item.querySelector('.pp-plg-reason').textContent.replace('Why this rating: ', ''),
      breaks:item.querySelector('.pp-plg-limit').textContent.replace('Where the analogy stops: ', '')
    })));
    assert.equal(actual.length, expected.length);
    actual.forEach((item, i) => {
      assert.equal(item.heading, expected[i].heading);
      assert.equal(item.anchor, item.previousId);
      assert(item.open);
      assert.equal(item.text, expected[i].text);
      assert.equal(item.justification, expected[i].justification);
      assert.equal(item.breaks, expected[i].breaks);
      assert(item.confidence.startsWith(expected[i].confidence + '/100'));
    });
    assert.match(await page.$eval('.pp-plg-guide', e=>e.textContent), /not a measured probability/);
    await page.click('[data-plg-open="false"]');
    assert.equal(await page.$$eval('.pp-plg[open]', elements=>elements.length), 0);
    await page.focus('.pp-plg summary');
    await page.keyboard.press('Enter');
    assert.equal(await page.$$eval('.pp-plg[open]', elements=>elements.length), 1, 'native keyboard disclosure');
    await page.evaluate(() => dispatchEvent(new Event('beforeprint')));
    assert.equal(await page.$$eval('.pp-plg[open]', elements=>elements.length), expected.length, 'print includes all explanations');
    await page.evaluate(() => dispatchEvent(new Event('afterprint')));
    assert.equal(await page.$$eval('.pp-plg[open]', elements=>elements.length), 1, 'print restores reader choices');
    await page.click('[data-plg-open="true"]');
    assert.equal(await page.$$eval('.pp-plg[open]', elements=>elements.length), expected.length);
    for (const width of [1440, 768, 360]) {
      await page.setViewport({width, height:1000});
      await page.$eval('.pp-plg-guide', e=>e.scrollIntoView({behavior:'instant',block:'start'}));
      const layout = await page.evaluate(() => ({width:innerWidth, documentWidth:document.documentElement.scrollWidth,
        overflowing:[...document.querySelectorAll('.pp-plg,.pp-plg-guide')].filter(e=>e.scrollWidth>e.clientWidth+1).length}));
      assert(layout.documentWidth <= width + 1, slug + ' page overflow');
      assert.equal(layout.overflowing, 0, slug + ' explanation overflow');
      await page.screenshot({path:path.join(output, slug + '-' + width + '.png')});
    }
    await page.setJavaScriptEnabled(false);
    await page.reload({waitUntil:'domcontentloaded', timeout:60000});
    assert.equal(await page.$$eval('.pp-plg[open]', elements=>elements.length), expected.length);
    assert(await page.$eval('.pp-plg-body', e=>e.getBoundingClientRect().height > 0), 'no-JS text visible');
    assert(await page.$eval('.pp-plg-buttons', e=>getComputedStyle(e).display === 'none'), 'no dead no-JS controls');
    records.push({slug, sections:expected.length, exactText:true, download:true, keyboard:true, noJavaScript:true,
      printRestoration:true, widths:[1440,768,360]});
    await page.close();
  }
  assert.deepEqual(errors, []);
  fs.writeFileSync(path.join(output,'contract.json'), JSON.stringify({status:'PASS',base,records,errors},null,2)+'\n');
  console.log('PASS: 66 source sections, exact explanations and downloads, confidence/justification/limits, keyboard, print restoration, no-JS and responsive layouts.');
} finally {
  if (browser) await browser.close();
  if (server) await new Promise(resolve=>server.close(resolve));
}
