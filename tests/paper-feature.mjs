// Temporal boundary, persistence and responsive integration checks for the
// temporary promotion; the permanent catalogue must survive its expiry.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import puppeteer from 'puppeteer';
import { PAPER_FEATURE, paperFeatureIsActive } from '../dashboard/src/html/paper-feature.js';
import { buildSpaHtml } from '../dashboard/src/html/shell.js';

const start = Date.parse(PAPER_FEATURE.startsAt), end = Date.parse(PAPER_FEATURE.expiresAt);
assert.equal(paperFeatureIsActive(PAPER_FEATURE, start + 1, false), false, 'Published promotion is disabled');
const enabledFeature = {...PAPER_FEATURE, enabled: true};
assert.equal(paperFeatureIsActive(PAPER_FEATURE, start - 1, false), false);
assert.equal(paperFeatureIsActive(enabledFeature, start, false), true);
assert.equal(paperFeatureIsActive(enabledFeature, end - 1, false), true);
assert.equal(paperFeatureIsActive(enabledFeature, end, false), false);
assert.equal(paperFeatureIsActive(enabledFeature, start + 1, true), false);
assert.equal(paperFeatureIsActive(enabledFeature, NaN, false), false);
assert.equal(paperFeatureIsActive({...enabledFeature, expiresAt: 'invalid'}, start, false), false);
const html = buildSpaHtml();
const server = http.createServer((req, res) => {
  if (req.url.startsWith('/api/')) {
    res.setHeader('Content-Type', 'application/json');
    return res.end('{}');
  }
  res.setHeader('Content-Type', 'text/html'); res.end(html);
});
await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
const base = 'http://127.0.0.1:' + server.address().port;
let browser;
try {
  const opts = {headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader']};
  if (!fs.existsSync(puppeteer.executablePath())) opts.executablePath = puppeteer.executablePath('chrome');
  browser = await puppeteer.launch(opts);
  const page = await browser.newPage();
  await page.evaluateOnNewDocument(value => { Date.now = () => value; }, start + 1000);
  await page.setRequestInterception(true);
  page.on('request', req => {
    if (new URL(req.url()).origin === base) return req.continue();
    if (req.resourceType() === 'script') return req.respond({contentType: 'application/javascript', body: ''});
    if (req.resourceType() === 'stylesheet') return req.respond({contentType: 'text/css', body: ''});
    return req.abort();
  });
  const sizes = [[1440, 900], [768, 1024], [390, 844], [320, 640], [844, 390]];
  fs.mkdirSync('.render-out/heritable-whole', {recursive: true});
  for (const [width, height] of sizes) {
    await page.setViewport({width, height});
    await page.goto(base + '/papers', {waitUntil: 'domcontentloaded'});
    await page.waitForSelector('[data-paper="/heritable-whole"]');
    assert.equal(await page.$('#pp-paper-feature'), null, 'Disabled promotion must be absent at ' + width);
    // Retain lifecycle coverage for a future explicitly enabled promotion.
    await page.evaluate(() => { PP_PAPER_FEATURE.enabled = true; PPPaperFeature.refresh(); });
    await page.waitForSelector('#pp-paper-feature a');
    const bounds = await page.evaluate(() => {
      const feature = document.getElementById('pp-paper-feature');
      const rect = feature.getBoundingClientRect();
      const hit = document.elementFromPoint(rect.x + rect.width / 2, rect.y + rect.height / 2);
      return {left: rect.left, right: rect.right, top: rect.top, bottom: rect.bottom,
        hit: feature.contains(hit), headerHeight: document.getElementById('header').getBoundingClientRect().height,
        closeHeight: feature.querySelector('button').getBoundingClientRect().height};
    });
    assert(bounds.left >= 0 && bounds.right <= width + 1, JSON.stringify({width, bounds}));
    assert(bounds.hit, 'Feature covered by another element: ' + JSON.stringify({width, bounds}));
    assert(bounds.closeHeight >= 44, 'Dismiss target too small');
    assert.equal(await page.$eval('#pp-paper-feature a', e => e.getAttribute('href')), '/heritable-whole');
    assert.equal(await page.$$eval('[data-paper="/heritable-whole"]', els => els.length), 1);
    await page.screenshot({path: `.render-out/heritable-whole/header-${width}x${height}.png`});
    console.log('PASS responsive feature', width + 'x' + height, JSON.stringify(bounds));
  }
  await page.setViewport({width: 1440, height: 900});
  await page.goto(base + '/papers', {waitUntil: 'domcontentloaded'});
  await page.evaluate(() => { PP_PAPER_FEATURE.enabled = true; PPPaperFeature.refresh(); });
  await page.waitForSelector('#pp-paper-feature button');
  await page.click('#pp-paper-feature button');
  assert.equal(await page.$('#pp-paper-feature'), null);
  await page.reload({waitUntil: 'domcontentloaded'});
  await page.evaluate(() => { PP_PAPER_FEATURE.enabled = true; PPPaperFeature.refresh(); });
  assert.equal(await page.$('#pp-paper-feature'), null, 'Dismissal must survive reload');
  assert.equal(await page.$$eval('[data-paper="/heritable-whole"]', els => els.length), 1);
  await page.evaluate(() => localStorage.clear());
  await page.reload({waitUntil: 'domcontentloaded'});
  await page.evaluate(() => { PP_PAPER_FEATURE.enabled = true; PPPaperFeature.refresh(); });
  await page.waitForSelector('#pp-paper-feature');
  await page.evaluate(() => {
    const realNow = performance.timeOrigin + performance.now();
    Date.now = () => performance.timeOrigin + performance.now();
    PP_PAPER_FEATURE.startsAt = new Date(realNow - 1000).toISOString();
    PP_PAPER_FEATURE.expiresAt = new Date(realNow + 100).toISOString();
    PPPaperFeature.refresh();
  });
  await page.waitForFunction(() => !document.getElementById('pp-paper-feature'));
  assert.equal(await page.$$eval('[data-paper="/heritable-whole"]', els => els.length), 1, 'Expiry must retain catalogue');
  await page.evaluate(() => {
    PP_PAPER_FEATURE.startsAt = '2026-10-09T06:00:00Z';
    PP_PAPER_FEATURE.expiresAt = '2026-10-24T06:00:00Z';
    Date.now = () => Date.parse('2026-10-10T06:00:00Z');
    Object.defineProperty(window, 'localStorage', {get() { throw new Error('Storage disabled'); }});
    PPPaperFeature.refresh();
  });
  await page.waitForSelector('#pp-paper-feature button');
  await page.click('#pp-paper-feature button');
  await page.evaluate(() => PPPaperFeature.refresh());
  assert.equal(await page.$('#pp-paper-feature'), null, 'In-memory dismissal works without storage');
  console.log('PASS: published promotion absent at five viewports; enabled fixture date boundaries, responsive layouts, persistent dismissal, open-page expiry, permanent listing, unavailable storage');
} finally {
  if (browser) await browser.close();
  await new Promise(resolve => server.close(resolve));
}
