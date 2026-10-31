#!/usr/bin/env node
// Offline browser checks against the bundled Worker, with local Atlas data.
// No production writes and no remote fonts. Also exercises fetch failures.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import puppeteer from 'puppeteer';
import worker from '../dashboard/dist/index.js';
import { buildAtlasHtml } from '../dashboard/src/atlas/shell.js';
import { ROUTES as ATLAS_ROUTES } from '../dashboard/src/atlas/data/format.js';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const OUT = process.env.UV_RENDER_OUT || '/tmp/physproof-unified-render';
const ATLAS = process.env.UV_ATLAS_DATA || path.join(ROOT, '.proof-atlas');
fs.mkdirSync(OUT, { recursive: true });
const data = JSON.parse(fs.readFileSync(path.join(ROOT, 'dashboard/src/data/unified-validation.json')));
const manifest = fs.existsSync(path.join(ATLAS, 'manifest.json')) ? JSON.parse(fs.readFileSync(path.join(ATLAS, 'manifest.json'))) : { published: false };
const atlasHTML = buildAtlasHtml({ scriptSrc: '/atlas-test.js', binHash: manifest.hash });
const origin = 'https://physproof.test';
const errors = [], checks = [];
const check = (name, value) => { assert.ok(value, name); checks.push(name); console.log('PASS ' + name); };
const env = { ...process.env };
delete env.VK_LOADER_DRIVERS_SELECT; delete env.VK_LOADER_DRIVERS_DISABLE;
const icd = path.join(path.dirname(puppeteer.executablePath()), 'vk_swiftshader_icd.json');
if (fs.existsSync(icd) && !env.VK_ICD_FILENAMES) env.VK_ICD_FILENAMES = icd;
const browser = await puppeteer.launch({ headless: true, env, args: ['--no-sandbox', '--disable-dev-shm-usage', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--disable-gpu-compositing'] });
let failCatalogue = false;
try {
  const page = await browser.newPage();
  page.on('pageerror', e => errors.push(e.message));
  await page.setRequestInterception(true);
  page.on('request', async req => {
    try {
      const url = new URL(req.url()), p = url.pathname;
      if (url.origin !== origin) return req.respond({ status: 204, body: '' });
      if (p === '/api/unified-validation' && failCatalogue) return req.respond({ status: 503, body: 'unavailable' });
      if (p === '/atlas') return req.respond({ status: 200, contentType: 'text/html', body: atlasHTML });
      if (p === '/atlas-test.js') return req.respond({ status: 200, contentType: 'application/javascript', body: fs.readFileSync(path.join(ROOT, 'dashboard/dist/atlas/atlas.js')) });
      if (p === ATLAS_ROUTES.manifest) return req.respond({ status: 200, contentType: 'application/json', body: JSON.stringify(manifest) });
      const bin = p.match(/^\/api\/atlas\/bin\/([\da-f]{12})$/), detail = p.match(/^\/api\/atlas\/detail\/([\da-f]{12})\/(d\d+)$/);
      if (bin || detail) { const file = path.join(ATLAS, bin ? 'atlas-' + bin[1] + '.bin' : 'detail-' + detail[1] + '-' + detail[2] + '.json'); return req.respond({ status: fs.existsSync(file) ? 200 : 404, contentType: bin ? 'application/octet-stream' : 'application/json', body: fs.existsSync(file) ? fs.readFileSync(file) : '{}' }); }
      if (p === '/api/decl-index') return req.respond({ status: 200, contentType: 'application/json', body: '{}' });
      if (p === '/api/file') { const rel = url.searchParams.get('path') || '', file = path.resolve(ROOT, rel); return req.respond({ status: file.startsWith(ROOT + '/') && fs.existsSync(file) ? 200 : 404, body: file.startsWith(ROOT + '/') && fs.existsSync(file) ? fs.readFileSync(file) : '' }); }
      const res = await worker.fetch(new Request(req.url()), { DASHBOARD_KV: { get: async () => null } });
      const headers = Object.fromEntries(res.headers); delete headers['content-encoding'];
      return req.respond({ status: res.status, headers, body: Buffer.from(await res.arrayBuffer()) });
    } catch (e) { errors.push(e.message); try { await req.respond({ status: 500, body: 'test server error' }); } catch {} }
  });
  await page.setViewport({ width: 1440, height: 1100, deviceScaleFactor: 1 });
  await page.goto(origin + '/validation', { waitUntil: 'networkidle0' });
  await page.waitForFunction(() => window.__unifiedValidation);
  check('all benchmark rows and points rendered', await page.$$eval('#uv-rows tr', r => r.length) === data.counts.rows && await page.$$eval('.uv-dot', r => r.length) === data.counts.rows);
  check('review and observation limits visible', (await page.$eval('#uv-detail', e => e.textContent)).includes('external inputs'));
  check('ten distinct CHSH intervals rendered', await page.$$eval('.uv-window-row', r => r.length) === 10);
  await page.$eval('#uv-radius', e => { e.value = '194'; e.dispatchEvent(new Event('input')); });
  check('1.94 remains within the proved radius', await page.$eval('#uv-radius-status', e => e.dataset.separated === 'true'));
  await page.$eval('#uv-radius', e => { e.value = '195'; e.dispatchEvent(new Event('input')); });
  check('1.95 loses uniform separation and names the witness', await page.$eval('#uv-radius-status', e => e.dataset.separated === 'false' && e.textContent.includes('Hensen 2016')));
  await page.$eval('#uv-radius', e => { e.value = '100'; e.dispatchEvent(new Event('input')); });
  const storz = data.rows.find(r => r.lean_def === 'storz_chsh');
  await page.click('.uv-window-row[data-id="' + storz.id + '"] button');
  check('interval chart opens the exact reviewed record', new URL(page.url()).searchParams.get('experiment') === storz.id);
  await page.screenshot({ path: path.join(OUT, 'validation-desktop.png'), fullPage: true });
  await page.select('#uv-status', 'reviewed');
  check('review filter is exact', await page.$$eval('#uv-rows tr', r => r.length) === data.counts.reviewed);
  await page.type('#uv-search', 'no-match-925');
  check('empty search is explicit', await page.$eval('#uv-empty', e => !e.hidden));
  await page.$eval('#uv-search', e => { e.value = ''; e.dispatchEvent(new Event('input')); });
  await page.select('#uv-status', '');
  const hydrogen = data.rows.find(r => r.lean_def === 'hydrogen_2s_6p_2026');
  await page.click('#uv-rows tr[data-id="' + hydrogen.id + '"] button');
  check('hydrogen remains a reviewed failed approximation', await page.$eval('#uv-detail', e => e.textContent.includes('failed approximation') && e.textContent.includes('not full QED') && e.textContent.includes('Refutation:')));
  await page.select('#uv-status', 'registered');
  check('negative hydrogen result is absent from positive comparisons', !(await page.$('#uv-rows tr[data-id="' + hydrogen.id + '"]')));
  await page.select('#uv-status', '');
  const pending = data.rows.find(r => r.review_status === 'unreviewed' && r.registered);
  await page.click('#uv-rows tr[data-id="' + pending.id + '"] button');
  check('registration never promotes an unreviewed trail', (await page.$eval('#uv-detail', e => e.textContent)).includes('Derivation trail unreviewed'));
  check('selected row is URL-addressable', new URL(page.url()).searchParams.get('experiment') === pending.id);
  await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 1 });
  await page.goto(origin + '/validation', { waitUntil: 'networkidle0' });
  check('phone has no horizontal page overflow', await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
  await page.screenshot({ path: path.join(OUT, 'validation-phone.png'), fullPage: true });
  await page.setViewport({ width: 844, height: 390, deviceScaleFactor: 1 });
  check('landscape has no horizontal page overflow', await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
  await page.screenshot({ path: path.join(OUT, 'validation-landscape.png'), fullPage: true });
  await page.setViewport({ width: 1440, height: 1000, deviceScaleFactor: 1 });
  await page.goto(origin + '/atlas?validation=all', { waitUntil: 'networkidle0' });
  await page.waitForSelector('#atlas-validation-select');
  await page.evaluate(() => window.__atlas.ready);
  check('Atlas opens the same reviewed trail', await page.$eval('#atlas-validation', e => !e.hidden && e.textContent.includes('BOUND TRAIL REVIEWED')));
  const mapState = await page.evaluate(() => ({ gl: window.__atlas.debug.gl, status: document.querySelector('[data-validation-status]').textContent, route: window.__atlas.debug.validation(), labels: window.__atlas.debug.labels(true) }));
  console.log('Atlas evidence:', JSON.stringify(mapState));
  if (manifest.hash) check('Atlas has WebGL and located trail steps', mapState.gl === 'webgl2' && /[2-9] \/ \d+ steps/.test(mapState.status));
  await page.screenshot({ path: path.join(OUT, 'validation-atlas.png') });
  await page.select('#atlas-validation-select', pending.id);
  check('Atlas distinguishes unreviewed trails', (await page.$eval('#atlas-validation', e => e.textContent)).includes('DERIVATION TRAIL UNREVIEWED'));
  await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 1 });
  await page.goto(origin + '/atlas?validation=all', { waitUntil: 'networkidle0' });
  await page.waitForSelector('#atlas-validation-select');
  check('phone Atlas drawer remains within viewport', await page.$eval('#atlas-validation', e => { const b = e.getBoundingClientRect(); return b.left >= 0 && b.right <= innerWidth + 1 && b.bottom <= innerHeight + 1; }));
  await page.screenshot({ path: path.join(OUT, 'validation-atlas-phone.png') });
  await page.focus('#atlas-validation-select'); await page.keyboard.press('Escape');
  check('Escape closes trails and restores trigger focus', await page.evaluate(() => document.querySelector('#atlas-validation').hidden && document.activeElement.id === 'atlas-btn-validation'));
  await page.goto(origin + '/atlas?nogl=1&validation=all', { waitUntil: 'networkidle0' });
  await page.waitForSelector('#atlas-validation-select');
  check('no-WebGL fallback keeps catalogue available', (await page.$eval('[data-validation-status]', e => e.textContent)).includes('Map unavailable'));
  failCatalogue = true;
  await page.goto(origin + '/validation', { waitUntil: 'networkidle0' });
  check('failed catalogue request shows an explicit error', await page.$eval('#uv-error', e => !e.hidden && e.textContent.includes('could not be loaded')));
  await page.goto(origin + '/atlas?validation=all', { waitUntil: 'networkidle0' });
  check('Atlas catalogue failure preserves close and retry', (await page.$eval('#atlas-validation', e => e.textContent)).includes('Retry'));
  check('no browser runtime errors', errors.length === 0);
  fs.writeFileSync(path.join(OUT, 'checks.json'), JSON.stringify({ checks, errors, atlas: mapState }, null, 2) + '\n');
} finally { await browser.close(); }
