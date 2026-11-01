#!/usr/bin/env node
// Integration against the current built Worker. Optional --url URL reuses an
// existing local server; browser fixtures affect only this isolated browser.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';
import { execFileSync, spawn } from 'node:child_process';
import os from 'node:os';
import puppeteer from 'puppeteer';
import { withGlossaryTooltips } from '../dashboard/src/lib/glossary-tooltips.js';
import { GLOSSARY_POPUPS } from '../dashboard/src/lib/glossary-index.js';
import { SITE_PAGES } from '../dashboard/src/lib/site-registry.js';
import { ROUTES as ATLAS_ROUTES } from '../dashboard/src/atlas/data/format.js';
const root = new URL('..', import.meta.url).pathname;
const at = process.argv.indexOf('--url');
const base = at >= 0 ? process.argv[at + 1] : 'http://127.0.0.1:18936';
const shots = process.env.GLOSSARY_SCREENSHOT_DIR || '/tmp/physproof-glossary-tooltips';
fs.mkdirSync(shots, { recursive: true });
const session = { id: '936', goal: 'Glossary fixture', timestamp: '2026-10-10T12:00:00Z',
  markdown: '# Glossary fixture\n\nA mass gap and a Hilbert space appear in this journal.\n\n## Detail\n\nThe Yang–Mills statement remains scoped.', svg: '' };
const heartbeats = { generated: '2026-10-10T12:00:00Z', count: 1,
  entries: [{ label: 'fixture', session: '936', title: 'Glossary fixture', body_md: 'A Hilbert space and mass gap appear in this heartbeat.' }] };
const state = { state: { sorry_db: { stats: {}, sorrys: [], nodes: [] } }, sessions: [session], events: [], lastSync: 'fixture', sessionsSig: 'fixture' };
// The Atlas client reads only the v2 manifest; the committed fixture is v1, so
// write the same fixture as v2 for this run.
const atlasDir = fs.mkdtempSync(path.join(os.tmpdir(), 'glossary-atlas-v2-'));
execFileSync('python3', [path.join(root, 'scripts/atlas_format.py'), '--write-fixture', atlasDir, '--version', '2'], { stdio: 'ignore' });
const atlasManifest = JSON.parse(fs.readFileSync(path.join(atlasDir, 'manifest.json'), 'utf8'));
let worker;
let workerOutput = '';
let browser;
try {
  if (at < 0) {
    worker = spawn(process.execPath, [path.join(root, 'dashboard/node_modules/wrangler/bin/wrangler.js'), 'dev', '--port', '18936', '--inspector-port', '0'],
      { cwd: path.join(root, 'dashboard'), stdio: ['ignore', 'pipe', 'pipe'], detached: true });
    const collect = chunk => { workerOutput = (workerOutput + chunk).slice(-12000); };
    worker.stdout.on('data', collect);
    worker.stderr.on('data', collect);
  }
  for (let attempt = 0; ; attempt++) {
    try { if ((await fetch(base + '/live')).ok) break; } catch (_) {}
    if (attempt >= 240 || worker?.exitCode != null) throw new Error('Local Worker did not become ready:\n' + workerOutput);
    await new Promise(resolve => setTimeout(resolve, 500));
  }
  const routes = Array.from(new Set(['/live', '/papers', '/growth', '/paper-manifests',
    ...SITE_PAGES.filter(page => page.section !== 'story' || at >= 0).map(page => page.href)]));
  for (const route of routes) {
    const response = await fetch(base + route);
    assert.equal(response.status, 200, route + ' returns HTML');
    const html = await response.text();
    assert.equal((html.match(/<script defer src="\/glossary-tooltips.js"><\/script>/g) || []).length, 1, route + ' has exactly one shared loader');
  }
  const { default: bundledWorker } = await import('../dashboard/dist/index.js');
  const stories = SITE_PAGES.filter(page => page.section === 'story');
  for (const story of stories) {
    const response = await bundledWorker.fetch(new Request('http://fixture' + story.href),
      { PHYSPROOF: { get: async key => key === story.kvKey ? '# Fixture story\n\nA mass gap and Hilbert space.' : null } });
    assert.equal(response.status, 200, story.href + ' renders with scoped KV fixture');
    const html = await response.text();
    assert.equal((html.match(/<script defer src="\/glossary-tooltips.js"><\/script>/g) || []).length, 1, story.href + ' fixture has one loader');
    assert.match(html, /Fixture story/);
  }
  const rawPaper = '<html><head><title>KV paper</title></head><body><p>A mass gap and Hilbert space.</p></body></html>';
  const paperPath = 'PhysProof/Fixture.lean', paperNonce = 'a'.repeat(32);
  const fixtureSourceHash = createHash('sha256').update('-- Scoped glossary paper fixture\n').digest('hex');
  for (const content of [rawPaper, withGlossaryTooltips(rawPaper)]) {
    const currentness = { schema_version: 1, publish_nonce: paperNonce, generated_at: '2026-10-13T20:00:00Z',
      files: { [paperPath]: { status: 'current', reasons: [], generated_at: '2026-10-13T20:00:00Z',
        cached_input_hash: fixtureSourceHash.slice(0, 16), current_input_hash: fixtureSourceHash.slice(0, 16),
        current_source_sha256: fixtureSourceHash, paper_sha256: createHash('sha256').update(content).digest('hex') } } };
    const fixture = new Map([['paper:' + paperPath, content], ['paper-currentness', JSON.stringify(currentness)],
      ['sync-meta', JSON.stringify({ nonce: paperNonce })]]);
    const response = await bundledWorker.fetch(new Request('http://fixture/api/paper?path=' + encodeURIComponent(paperPath)),
      { PHYSPROOF: { get: async (key, type) => {
        const value = fixture.get(key);
        return type === 'json' && value ? JSON.parse(value) : value || null;
      } } });
    assert.equal(response.status, 200);
    assert.match(response.headers.get('content-type'), /text\/html/);
    assert.equal(await response.text(), withGlossaryTooltips(rawPaper), 'KV paper preserves original HTML and has exactly one loader');
  }
  console.log('PASS: all ' + stories.length + ' story routes render with scoped KV data; HTML paper API preserves markup and adds exactly one loader.');
  const script = await fetch(base + '/glossary-tooltips.js');
  assert.match(script.headers.get('content-type'), /javascript/);
  assert.match(script.headers.get('cache-control'), /must-revalidate/);
  assert.equal((await fetch(base + '/glossary-tooltips.js', { headers: { 'If-None-Match': script.headers.get('etag') } })).status, 304);
  assert.match(await script.text(), /PPGlossary/);
  console.log('PASS: shared loader on ' + routes.length + ' actual SPA, paper, essay, glossary and Atlas routes; same-origin runtime endpoint.');
  const browserEnv = { ...process.env };
  delete browserEnv.VK_LOADER_DRIVERS_SELECT;
  delete browserEnv.VK_LOADER_DRIVERS_DISABLE;
  const launch = { headless: true, env: browserEnv, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage',
    '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--disable-gpu-compositing'] };
  const config = puppeteer.configuration;
  if (!config.executablePath && config.defaultBrowser === 'chrome' && !config.chrome?.version && !fs.existsSync(puppeteer.executablePath())) launch.executablePath = puppeteer.executablePath('chrome');
  const icd = path.join(path.dirname(launch.executablePath || puppeteer.executablePath()), 'vk_swiftshader_icd.json');
  if (!browserEnv.VK_ICD_FILENAMES && fs.existsSync(icd)) browserEnv.VK_ICD_FILENAMES = icd;
  browser = await puppeteer.launch(launch);
  const page = await browser.newPage();
  const errors = [];
  page.on('pageerror', error => errors.push(String(error)));
  await page.evaluateOnNewDocument(() => { localStorage.setItem('physproof_welcome_dismissed', '1'); localStorage.setItem('theme', 'light'); });
  await page.setRequestInterception(true);
  page.on('request', request => {
    const url = new URL(request.url());
    const json = body => request.respond({ contentType: 'application/json', body: JSON.stringify(body) });
    if (url.origin !== new URL(base).origin && !['data:', 'blob:'].includes(url.protocol)) {
      if (request.resourceType() === 'script') return request.respond({ contentType: 'application/javascript', body: '' });
      if (request.resourceType() === 'stylesheet') return request.respond({ contentType: 'text/css', body: '' });
      return request.abort();
    }
    if (url.pathname === '/api/state') return json(state);
    if (url.pathname === '/api/session-continuity') return json({ schema_version: 1, sessions: {}, investigations: [], events: [], followups: [], decisions: [], warnings: [] });
    if (url.pathname === '/api/heartbeats') return json(heartbeats);
    if (url.pathname === '/api/sessions') return json({ sessions: [session] });
    if (url.pathname === '/api/session/936') return json({ session });
    if (url.pathname === ATLAS_ROUTES.manifest) return json(atlasManifest);
    const atlasBin = url.pathname.match(/^\/api\/atlas\/bin\/([0-9a-f]{12})$/);
    if (atlasBin) return request.respond({ contentType: 'application/octet-stream', body: fs.readFileSync(path.join(atlasDir, 'atlas-' + atlasBin[1] + '.bin')) });
    const atlasDetail = url.pathname.match(/^\/api\/atlas\/detail\/([0-9a-f]{12})\/(d\d+)$/);
    if (atlasDetail) return json(JSON.parse(fs.readFileSync(path.join(atlasDir, 'detail-' + atlasDetail[1] + '-' + atlasDetail[2] + '.json'), 'utf8')));
    return request.continue();
  });
  await page.setViewport({ width: 1280, height: 940 });
  await page.goto(base + '/yang-mills', { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('.pp-glossary-term');
  await page.waitForFunction(() => window.PPGlossary?.pending === 0);
  await page.evaluate(() => document.fonts.ready);
  await page.evaluate(() => Array.from(document.querySelectorAll('.pp-glossary-term')).find(node => node.getClientRects().length).focus());
  await page.waitForSelector('#pp-glossary-popup:not([hidden])');
  await page.screenshot({ path: path.join(shots, 'paper-desktop.png') });
  assert.ok((await page.$eval('#pp-glossary-definition', node => node.textContent)).length > 40);
  await page.keyboard.press('Escape');
  await page.goto(base + '/heritable-whole', { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('.pp-glossary-term');
  await page.waitForSelector('.pp-plg-body [data-pp-glossary]');
  await page.goto(base + '/compassionate-intelligence', { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('.ci-manuscript [data-pp-glossary]');
  await page.waitForSelector('.pp-plg-body [data-pp-glossary]');
  await page.waitForFunction(() => window.PPGlossary?.pending === 0);
  assert.equal(await page.$$eval('[data-pp-glossary] [data-pp-glossary]', nodes => nodes.length), 0);
  await page.evaluate(() => { const term = document.querySelector('.pp-plg-body [data-pp-glossary]'); term.scrollIntoView({ behavior: 'instant', block: 'center' }); term.focus({ preventScroll: true }); });
  await page.waitForSelector('#pp-glossary-popup:not([hidden])');
  await page.screenshot({ path: path.join(shots, 'compassionate-plain-language-desktop.png') });
  await page.keyboard.press('Escape');
  console.log('PASS: compassionate-intelligence manuscript and both papers’ plain-language explanations annotate without nested triggers.');
  await page.goto(base + '/materials-technology', { waitUntil: 'domcontentloaded' });
  await page.waitForFunction(() => !!window.PP_MATERIALS && window.PPGlossary?.pending === 0);
  await page.waitForSelector('#flux [data-pp-glossary="josephson-metrology"]');
  assert.equal(await page.$$eval('.mp-page label [data-pp-glossary]', nodes => nodes.length), 0, 'materials control labels remain noninteractive');
  await page.evaluate(() => { const term = document.querySelector('#flux [data-pp-glossary="josephson-metrology"]'); term.scrollIntoView({ behavior: 'instant', block: 'center' }); term.focus({ preventScroll: true }); });
  await page.waitForSelector('#pp-glossary-popup:not([hidden])');
  assert.match(await page.$eval('#pp-glossary-definition', node => node.textContent), /model inputs.*does not derive/s);
  await page.screenshot({ path: path.join(shots, 'materials-prose-desktop.png') });
  await page.keyboard.press('Escape');
  console.log('PASS: the materials #flux card links its Josephson definition once while input labels retain their original action.');
  await page.goto(base + '/atlas', { waitUntil: 'domcontentloaded' });
  await page.waitForFunction(() => !!window.PPGlossary);
  await page.waitForSelector('[data-gloss]');
  await page.click('#atlas-settings > summary');
  await page.click('#atlas-btn-legend');
  await page.waitForFunction(() => Array.from(document.querySelectorAll('[data-gloss]')).some(node => node.getClientRects().length));
  assert.equal(await page.$$eval('[data-gloss] [data-pp-glossary]', nodes => nodes.length), 0);
  await page.evaluate(() => Array.from(document.querySelectorAll('[data-gloss]')).find(node => node.getClientRects().length).focus());
  await page.waitForSelector('#pp-glossary-popup:not([hidden])');
  const atlasTerm = await page.evaluate(() => ({ id: document.activeElement.dataset.gloss, definition: document.querySelector('#pp-glossary-definition').textContent }));
  assert.equal(atlasTerm.definition, GLOSSARY_POPUPS.find(entry => entry.id === atlasTerm.id)?.popup_definition, 'Atlas curated term opens its complete shared definition');
  assert.equal(await page.$('#atlas-glosspop'), null, 'the Atlas has no glossary popover of its own');
  await page.keyboard.press('Tab');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'pp-glossary-close');
  await page.keyboard.press('Escape');
  console.log('PASS: actual papers annotate; Atlas curated terms open their complete definitions in the shared accessible popup, and the Atlas has none of its own.');

  await page.goto(base + '/live', { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('.sc-journal-reader [data-pp-glossary]');
  await page.waitForSelector('.hb-card-body [data-pp-glossary]');
  await page.evaluate(() => document.querySelector('.sc-journal-reader [data-pp-glossary]').focus());
  await page.keyboard.press('Tab');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'pp-glossary-close');
  await page.keyboard.press('Tab');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'pp-glossary-full');
  await page.keyboard.press('Enter');
  await page.waitForFunction(() => document.querySelector('#glossary-modal').style.display === 'flex');
  assert.equal(await page.$eval('#pp-glossary-popup', node => node.hidden), true);
  assert.ok(await page.$eval('#glossary-modal', node => node.contains(document.activeElement)));
  await page.keyboard.press('Escape');
  assert.ok(await page.evaluate(() => document.activeElement.matches('.sc-journal-reader [data-pp-glossary]')), 'modal returns focus to original visible term');
  console.log('PASS: real journal and heartbeat renderers annotate late API data; full-entry modal receives focus and returns to original term.');

  await page.setViewport({ width: 390, height: 844, isMobile: true, hasTouch: true, deviceScaleFactor: 1 });
  await page.goto(base + '/yang-mills', { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('.pp-glossary-term');
  await page.waitForFunction(() => window.PPGlossary?.pending === 0);
  await page.evaluate(() => document.fonts.ready);
  const term = await page.$('.pp-glossary-term');
  await term.tap();
  await page.waitForSelector('#pp-glossary-popup:not([hidden])');
  assert.ok(await page.$eval('#pp-glossary-popup', node => { const r = node.getBoundingClientRect(); return r.left >= 0 && r.right <= innerWidth && r.top >= 0 && r.bottom <= innerHeight; }));
  await page.screenshot({ path: path.join(shots, 'paper-mobile.png') });
  await page.goto(base + '/materials-technology', { waitUntil: 'domcontentloaded' });
  await page.waitForFunction(() => !!window.PP_MATERIALS && window.PPGlossary?.pending === 0);
  const longTerm = await page.waitForSelector('#flux [data-pp-glossary="josephson-metrology"]');
  await page.evaluate(() => document.fonts.ready);
  await longTerm.evaluate(node => node.scrollIntoView({ behavior: 'instant', block: 'center' }));
  await longTerm.tap();
  await page.waitForSelector('#pp-glossary-popup:not([hidden])');
  assert.match(await page.$eval('#pp-glossary-definition', node => node.textContent), /model inputs.*does not derive/s);
  assert.equal(await longTerm.evaluate(node => node.getAttribute('aria-expanded')), 'true');
  await page.screenshot({ path: path.join(shots, 'materials-first-touch.png') });
  await page.keyboard.press('Escape');
  assert.equal(await page.$eval('#pp-glossary-popup', node => node.hidden), true);
  await longTerm.focus();
  await page.keyboard.press('Tab');
  await page.keyboard.down('Shift'); await page.keyboard.press('Tab'); await page.keyboard.up('Shift');
  await page.waitForSelector('#pp-glossary-popup:not([hidden])');
  console.log('PASS: first touch opens a long materials definition without click retargeting; keyboard focus still opens it after touch.');
  assert.deepEqual(errors, []);
  console.log('PASS: actual paper touch popup fits a 390px viewport; no page errors. Screenshots: ' + shots);
} finally {
  if (browser) await browser.close();
  if (worker) { try { process.kill(-worker.pid, 'SIGTERM'); } catch (_) {} }
  fs.rmSync(atlasDir, { recursive: true, force: true });
}
