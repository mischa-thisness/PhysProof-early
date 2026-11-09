// Exercises the built Worker with isolated source fixtures, never production KV.
// Run after the dashboard build. Browser selection honors Puppeteer's configuration.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import os from 'node:os';
import { execFileSync } from 'node:child_process';
import { fileURLToPath, pathToFileURL } from 'node:url';
import puppeteer from 'puppeteer';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
// A rerun must not overwrite a prior submission's historical evidence.
const out = process.env.RESULT_PAGES_ARTIFACT_DIR
  ? path.resolve(process.env.RESULT_PAGES_ARTIFACT_DIR)
  : fs.mkdtempSync(path.join(os.tmpdir(), 'physproof-result-pages-'));
fs.mkdirSync(out, { recursive: true });
console.log('Browser artifacts:', out);
const catalogue = JSON.parse(fs.readFileSync(path.join(root, 'dashboard/src/results/catalogue.json')));
const temporary = fs.mkdtempSync(path.join(os.tmpdir(), 'physproof-result-worker-'));
fs.copyFileSync(path.join(root, 'dashboard/dist/index.js'), path.join(temporary, 'worker.mjs'));
const worker = (await import(pathToFileURL(path.join(temporary, 'worker.mjs')))).default;
fs.rmSync(temporary, { recursive: true, force: true });
const kv = new Map();
kv.set('decl-index', JSON.stringify({ f: [], o: [], ns: [] }));
for (const result of catalogue.results) for (const d of result.declarations) {
  kv.set('lean-file:' + d.file, execFileSync('git', ['show', catalogue.sourceRevision + ':' + d.file], { cwd: root, encoding: 'utf8' }));
}
let sourceMode = 'matching';
const env = { PHYSPROOF: { async get(key, type) {
  let value = kv.get(key) ?? null;
  if (key.startsWith('lean-file:')) {
    if (sourceMode === 'missing') return null;
    if (sourceMode === 'changed') value += '\n-- controlled browser-test change\n';
  }
  return value !== null && type === 'json' ? JSON.parse(value) : value;
} } };
const server = http.createServer(async (req, res) => {
  try {
    const response = await worker.fetch(new Request('http://127.0.0.1:' + server.address().port + req.url), env, { waitUntil() {} });
    res.writeHead(response.status, Object.fromEntries(response.headers));
    res.end(Buffer.from(await response.arrayBuffer()));
  } catch (error) { res.writeHead(500); res.end(String(error)); }
});
await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
const base = 'http://127.0.0.1:' + server.address().port;
const options = { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] };
const config = puppeteer.configuration || {};
if (!config.executablePath && !config.chrome?.version && (config.defaultBrowser || 'chrome') === 'chrome'
    && !fs.existsSync(puppeteer.executablePath())) {
  try { options.executablePath = puppeteer.executablePath('chrome'); } catch { /* preserve normal missing-browser failure */ }
}
let browser;
let page;
const pendingRequests = new Set();
const checks = [];
const pass = name => { checks.push(name); console.log('PASS ' + name); };
const href = result => '/results?declaration=' + encodeURIComponent(result.declaration);
try {
  browser = await puppeteer.launch(options);
  // Static satellite memo keys must never alias dynamic result queries.
  for (const q of ['aaaa', 'bbbb']) {
    const filtered = await fetch(base + '/results?q=' + q);
    assert.equal(filtered.status, 200);
    assert.ok((await filtered.text()).includes('name="q" type="search" value="' + q + '"'));
  }
  pass('Equal-length search queries keep distinct server-rendered content');
  page = await browser.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  page.on('request', req => pendingRequests.add(req.url()));
  page.on('requestfinished', req => pendingRequests.delete(req.url()));
  page.on('requestfailed', req => pendingRequests.delete(req.url()));
  await page.setRequestInterception(true);
  page.on('request', req => {
    if (req.url().startsWith(base) || req.url().startsWith('data:')) req.continue();
    else req.abort();
  });
  await page.setViewport({ width: 1440, height: 1000 });
  let response = await page.goto(base + '/results', { waitUntil: 'networkidle0' });
  assert.equal(response.status(), 200);
  assert.match(response.headers()['content-security-policy'], /frame-ancestors/);
  assert.equal(await page.$$eval('[data-result-card]', nodes => nodes.length), 10);
  assert.equal(await page.$eval('h1', e => e.textContent), 'Start with a question.');
  await page.type('#result-search', 'classical bit');
  assert.equal(await page.$$eval('[data-result-card]:not([hidden])', nodes => nodes.length), 1);
  assert.match(page.url(), /q=classical\+bit/);
  await page.reload({ waitUntil: 'networkidle0' });
  assert.equal(await page.$$eval('[data-result-card]:not([hidden])', nodes => nodes.length), 1);
  await page.$eval('#result-search', e => { e.value = 'no such result'; e.dispatchEvent(new Event('input')); });
  assert.equal(await page.$eval('#result-empty', e => e.hidden), false);
  await page.click('.result-reset');
  await page.waitForFunction(() => document.querySelectorAll('[data-result-card]:not([hidden])').length === 10);
  pass('Catalogue search, empty state, reload and reset');

  for (const result of catalogue.results) {
    response = await page.goto(base + href(result), { waitUntil: 'domcontentloaded' });
    assert.equal(response.status(), 200, result.title);
    assert.equal(await page.$eval('h1', e => e.textContent), result.title);
    assert.equal(await page.$eval('link[rel="canonical"]', e => e.href), 'https://physproof.thisness.us' + href(result));
    assert.equal(await page.$$eval('meta[property="og:title"]', nodes => nodes.map(e => e.content).join('|')), result.title + ' · PhysProof');
    assert.equal(await page.$$eval('[data-dimension]', nodes => nodes.length), 6);
    assert.match(await page.$eval('#review', e => e.textContent), /not recorded/i);
    assert.equal(await page.evaluate(() => document.documentElement.scrollWidth > innerWidth + 1), false);
  }
  pass('All ten direct detail routes show six independent dimensions');

  const first = catalogue.results[0];
  await page.goto(base + href(first), { waitUntil: 'networkidle0' });
  await page.waitForSelector('.pp-cluster[data-cluster-ready="true"]');
  assert.equal(await page.$$eval('.cluster-site:not(:disabled)', nodes => nodes.length), 9);
  assert.equal(await page.$eval('.pp-cluster', e => e.dataset.regionEligible), 'false');
  await page.focus('[data-cluster-bit="2"]');
  await page.keyboard.press('Space');
  assert.equal(await page.$eval('.pp-cluster', e => e.dataset.regionEligible), 'false');
  await page.focus('[data-cluster-bit="1"]');
  await page.keyboard.press('Enter');
  assert.equal(await page.$eval('.pp-cluster', e => e.dataset.regionEligible), 'true');
  assert.match(await page.$eval('[data-cluster-conclusion]', e => e.textContent), /binary POVM.*exists/);
  await page.click('[data-cluster-preset="461"]');
  assert.equal(await page.$eval('.pp-cluster', e => e.dataset.regionEligible), 'false');
  assert.match(await page.$eval('[data-cluster-conclusion]', e => e.textContent), /Every finite-outcome POVM/);
  await page.click('[data-cluster-preset="32"]');
  assert.equal(await page.$eval('.pp-cluster', e => e.dataset.regionEligible), 'true');
  assert.match(await page.$eval('[data-cluster-reason]', e => e.textContent), /some other measurements.*uninformative/);
  const controls = await page.$$eval('.cluster-site', nodes => nodes.map(e => ({ pressed: e.getAttribute('aria-pressed'), height: e.getBoundingClientRect().height, width: e.getBoundingClientRect().width })));
  assert.ok(controls.every(e => ['true', 'false'].includes(e.pressed) && e.width >= 44 && e.height >= 44));
  pass('Built interactive criterion, keyboard operation and distinct quantifiers');

  await page.$eval('.result-snapshot', e => { e.open = true; });
  for (const [mode, expected] of [['matching', /All \d+ cited source files match/], ['changed', /Published source differs/], ['missing', /Comparison unavailable/], ['matching', /All \d+ cited source files match/]]) {
    sourceMode = mode;
    await page.click('#result-check-source');
    await page.waitForFunction(() => !document.getElementById('result-check-source').disabled);
    assert.match(await page.$eval('#result-source-status', e => e.textContent), expected);
    assert.match(await page.$eval('#review', e => e.textContent), /not recorded/i, 'File match must not promote semantic review');
  }
  pass('Matching, changed and missing source evidence, with retry and no review promotion');

  const sample = ['/results', href(first), href(catalogue.results.find(r => r.role === 'open_target')),
    href(catalogue.results.find(r => r.empirical.rows.length))];
  for (const theme of ['light', 'dark']) for (const width of [320, 390, 600, 640, 820, 1440]) {
    await page.setViewport({ width, height: width === 1440 ? 1000 : 844 });
    await page.evaluate(t => localStorage.setItem('theme', t), theme);
    for (const route of sample) {
      await page.goto(base + route, { waitUntil: 'networkidle0' });
      await page.evaluate(() => document.fonts.ready);
      assert.equal(await page.evaluate(() => document.documentElement.scrollWidth > innerWidth + 1), false, theme + ' ' + width + ' ' + route);
      assert.equal(await page.evaluate(() => document.fonts.check('400 15px "Source Sans 3"')), true);
      if ((width === 390 || width === 1440) && sample.indexOf(route) < 2) {
        await page.screenshot({ path: path.join(out, (route === '/results' ? 'catalogue' : 'cluster') + '-' + width + '-' + theme + '.png'), fullPage: true });
        if (route !== '/results') {
          await page.screenshot({ path: path.join(out, 'cluster-viewport-' + width + '-' + theme + '.png') });
          await page.$eval('#cluster-explorer', e => e.scrollIntoView());
          await page.screenshot({ path: path.join(out, 'interaction-' + width + '-' + theme + '.png') });
        }
      }
    }
  }
  pass('Six widths including filter breakpoints, both themes, real font assets and no horizontal overflow');

  await page.setJavaScriptEnabled(false);
  response = await page.goto(base + '/results?q=classical+bit', { waitUntil: 'domcontentloaded' });
  assert.equal(response.status(), 200);
  assert.equal(await page.$$eval('[data-result-card]:not([hidden])', nodes => nodes.length), 1);
  await page.goto(base + href(first), { waitUntil: 'domcontentloaded' });
  assert.match(await page.$eval('noscript', e => e.textContent), /needs JavaScript/);
  assert.equal(await page.$$eval('[data-dimension]', nodes => nodes.length), 6);
  pass('No-JavaScript catalogue filtering and complete scientific reading');
  response = await page.goto(base + '/results?declaration=Missing.name', { waitUntil: 'domcontentloaded' });
  assert.equal(response.status(), 404);
  assert.equal(errors.length, 0, errors.join('\n'));
  pass('Unknown result 404 and no uncaught browser errors');
  fs.writeFileSync(path.join(out, 'report.json'), JSON.stringify({ passed: true, checks, limitations: ['Isolated KV fixtures; not a public deployment readback.', 'Browser criterion tests are not a Lean proof or measurement simulation.'] }, null, 2) + '\n');
} catch (error) {
  console.error('Browser failure:', error.message, 'Pending requests:', [...pendingRequests]);
  if (page && !page.isClosed()) {
    await page.screenshot({ path: path.join(out, 'failure.png') }).catch(() => {});
    fs.writeFileSync(path.join(out, 'failure.html'), await page.content().catch(() => ''));
  }
  throw error;
} finally {
  if (browser) await browser.close();
  server.closeAllConnections();
  await new Promise(resolve => server.close(resolve));
}
