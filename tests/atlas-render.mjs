#!/usr/bin/env node
// Offline render harness for the Proof Atlas (/atlas).
//
// Beyond the render floors (labels, lit pixels, inspect, fallback) this also
// asserts the BLUEPRINT layer added in the "atlas as blueprint" pass: the
// title block carries live values, Technical drawing puts its legend on the
// sheet, the frontier pass found work, dimension figures are drawn, and
// the second stage renders on a different ground. Fields the pipeline supplies
// optionally (callouts, revisions) are asserted PRESENT when the manifest has
// them and asserted ABSENT-AND-SILENT when it does not, so an older manifest
// is a passing case rather than a broken one.
//
// Modelled on tests/render-lean-viewer.mjs: bundle the client with esbuild
// into a temp dir, build the HTML with buildAtlasHtml({scriptSrc}), launch
// puppeteer on a fake origin (https://physproof.test) and serve everything
// from disk through request interception — /atlas, the script, the shared
// glossary reader (/glossary-tooltips.js), /api/atlas/manifest/v2,
// /api/atlas/bin/<h> (raw .bin, no encoding),
// /api/atlas/detail/<h>/<k>, /api/decl-index, /api/file. Two GL flag sets are
// tried and the one that yields a webgl2 context is reported. Then the page is
// relaunched with WebGL disabled to assert the DOM fallback.
//
//   node tests/atlas-render.mjs [--data DIR] [--out DIR] [--require-gl] [--workspace-only]
//
// Data dir default: .proof-atlas if it has a manifest.json, else
// tests/fixtures/atlas. Exit 1 on a hard failure.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import puppeteer from 'puppeteer';
import { GLOSSARY_POPUPS } from '../dashboard/src/lib/glossary-index.js';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(HERE, '..');
const argv = process.argv.slice(2);
const arg = (k, d) => { const i = argv.indexOf(k); return i >= 0 && argv[i + 1] ? argv[i + 1] : d; };
const REQUIRE_GL = argv.includes('--require-gl');
const WORKSPACE_ONLY = argv.includes('--workspace-only');
const OUT = path.resolve(arg('--out', path.join(ROOT, '.atlas-render-out')));
let DATA = arg('--data', null);
if (!DATA) DATA = fs.existsSync(path.join(ROOT, '.proof-atlas', 'manifest.json')) ? path.join(ROOT, '.proof-atlas') : path.join(ROOT, 'tests', 'fixtures', 'atlas');
DATA = path.resolve(DATA);
fs.mkdirSync(OUT, { recursive: true });
console.log('data dir: ' + DATA);
console.log('out dir:  ' + OUT);

const results = [];
function check(name, ok, detail, soft) {
  results.push({ name, ok, detail, soft: !!soft });
  console.log(`${ok ? '  PASS' : (soft ? '  SOFT' : '  FAIL')}  ${name}${detail ? '  — ' + detail : ''}`);
}

// data facts first — the emitted HTML's bin preload needs the artifact hash
const manifestPath = path.join(DATA, 'manifest.json');
const hasData = fs.existsSync(manifestPath);
const manifest = hasData ? JSON.parse(fs.readFileSync(manifestPath, 'utf8')) : { published: false };

// 1. bundle the client and the shared glossary reader + emit the HTML
const t0 = Date.now();
execFileSync('npx', ['esbuild', path.join(ROOT, 'dashboard/src/atlas/main.js'), '--bundle', '--format=iife', '--minify',
  '--charset=ascii', '--target=es2022', '--outfile=' + path.join(OUT, 'atlas.dev.js')],
  { cwd: path.join(ROOT, 'dashboard'), stdio: 'inherit' });
execFileSync('npx', ['esbuild', path.join(ROOT, 'dashboard/src/glossary/main.js'), '--bundle', '--format=iife', '--minify',
  '--charset=ascii', '--target=es2022', '--outfile=' + path.join(OUT, 'glossary-tooltips.js')],
  { cwd: path.join(ROOT, 'dashboard'), stdio: 'inherit' });
const entry = path.join(OUT, '_entry.mjs');
fs.writeFileSync(entry, `
import { buildAtlasHtml } from ${JSON.stringify(path.join(ROOT, 'dashboard/src/atlas/shell.js'))};
import fs from 'node:fs';
fs.writeFileSync(${JSON.stringify(path.join(OUT, 'atlas.html'))}, buildAtlasHtml({ scriptSrc: '/atlas/atlas.dev.js', binHash: ${JSON.stringify(hasData ? manifest.hash : '')} }));
`);
execFileSync('npx', ['esbuild', entry, '--bundle', '--platform=node', '--outfile=' + path.join(OUT, '_emit.cjs')], { cwd: path.join(ROOT, 'dashboard'), stdio: 'inherit' });
execFileSync('node', [path.join(OUT, '_emit.cjs')], { stdio: 'inherit' });
// The Worker injects the shared source-reference overlay (withLeanRefs) and
// the shared glossary reader's loader (index.js, the /atlas route); mirror both here.
// tests/glossary-tooltips-pages.mjs checks the Worker's own /atlas page.
fs.writeFileSync(path.join(OUT, '_emit2.mjs'), `
import { injectLeanRefs } from ${JSON.stringify(path.join(ROOT, 'dashboard/src/lib/lean-refs.js'))};
import { GLOSSARY_TOOLTIP_LOADER } from ${JSON.stringify(path.join(ROOT, 'dashboard/src/lib/glossary-tooltips.js'))};
import fs from 'node:fs';
const p = ${JSON.stringify(path.join(OUT, 'atlas.html'))};
fs.writeFileSync(p, injectLeanRefs(fs.readFileSync(p, 'utf8').replace('</body>', GLOSSARY_TOOLTIP_LOADER + '</body>')));
`);
execFileSync('npx', ['esbuild', path.join(OUT, '_emit2.mjs'), '--bundle', '--platform=node', '--outfile=' + path.join(OUT, '_emit2.cjs')], { cwd: path.join(ROOT, 'dashboard'), stdio: 'inherit' });
execFileSync('node', [path.join(OUT, '_emit2.cjs')], { stdio: 'inherit' });
const html = fs.readFileSync(path.join(OUT, 'atlas.html'), 'utf8');
const js = fs.readFileSync(path.join(OUT, 'atlas.dev.js'), 'utf8');
const glossaryJs = fs.readFileSync(path.join(OUT, 'glossary-tooltips.js'), 'utf8');
console.log(`bundled in ${Date.now() - t0} ms: ${js.length} chars js, ${html.length} chars html`);
check('html has doctype + script tag', html.startsWith('<!DOCTYPE html>') && html.includes('src="/atlas/atlas.dev.js"'));
check('html preloads the boot chain (script + manifest' + (hasData ? ' + bin' : '') + ')',
  html.includes('rel="preload" href="/atlas/atlas.dev.js" as="script"')
  && html.includes('rel="preload" href="/api/atlas/manifest/v2" as="fetch"')
  && (!hasData || html.includes('rel="preload" href="/api/atlas/bin/' + manifest.hash + '" as="fetch"')),
  (html.match(/rel="preload"[^>]*/g) || []).length + ' preload links');

// 2. data (manifest read hoisted above the bundle step — the HTML needs it)
const declIndexPath = path.join(ROOT, '.decl-index.json');
const declIndex = fs.existsSync(declIndexPath) ? fs.readFileSync(declIndexPath, 'utf8') : '{}';
console.log(hasData ? `manifest hash ${manifest.hash}: ${manifest.counts.nodes} nodes, ${manifest.counts.edges} edges, ${manifest.counts.starEdges} star edges, ${manifest.counts.regions} regions` : 'no manifest — testing the unpublished path');

const ORIGIN = 'https://physproof.test';
function intercept(page) {
  page.on('request', (req) => {
    const u = req.url();
    const url = new URL(u);
    if (url.origin === ORIGIN) {
      const p = url.pathname;
      if (p === '/atlas' || p === '/atlas/') return req.respond({ status: 200, contentType: 'text/html; charset=utf-8', body: html });
      if (p === '/atlas/atlas.dev.js') return req.respond({ status: 200, contentType: 'application/javascript; charset=utf-8', body: js });
      if (p === '/glossary-tooltips.js') return req.respond({ status: 200, contentType: 'application/javascript; charset=utf-8', body: glossaryJs });
      if (p === '/api/atlas/manifest/v2') return req.respond({ status: 200, contentType: 'application/json', body: JSON.stringify(manifest) });
      let m = p.match(/^\/api\/atlas\/bin\/([0-9a-f]{12})$/);
      if (m) {
        const f = path.join(DATA, 'atlas-' + m[1] + '.bin');
        if (!fs.existsSync(f)) return req.respond({ status: 404, contentType: 'application/json', body: '{"error":"no bin"}' });
        return req.respond({ status: 200, contentType: 'application/octet-stream', body: fs.readFileSync(f) });
      }
      m = p.match(/^\/api\/atlas\/detail\/([0-9a-f]{12})\/(d\d{1,2})$/);
      if (m) {
        const f = path.join(DATA, 'detail-' + m[1] + '-' + m[2] + '.json');
        if (!fs.existsSync(f)) return req.respond({ status: 404, contentType: 'application/json', body: '{"error":"no shard"}' });
        return req.respond({ status: 200, contentType: 'application/json', body: fs.readFileSync(f, 'utf8') });
      }
      if (p === '/api/decl-index') return req.respond({ status: 200, contentType: 'application/json', body: declIndex });
      if (p === '/api/file') {
        const rel = url.searchParams.get('path') || '';
        const abs = path.join(ROOT, rel);
        if (!abs.startsWith(ROOT) || !fs.existsSync(abs)) return req.respond({ status: 404, contentType: 'text/plain', body: 'File not found' });
        return req.respond({ status: 200, contentType: 'text/plain', body: fs.readFileSync(abs, 'utf8') });
      }
      if (p.startsWith('/fonts/')) {
        const f = path.join(ROOT, 'dashboard/src/fonts', p.slice(7));
        if (fs.existsSync(f)) return req.respond({ status: 200, contentType: 'font/woff2', body: fs.readFileSync(f) });
        return req.respond({ status: 404, body: '' });
      }
      return req.respond({ status: 404, contentType: 'text/plain', body: 'not found: ' + p });
    }
    if (u.startsWith('http')) return req.respond({ status: 204, body: '' });
    req.continue();
  });
}

const FLAG_SETS = [
  { name: 'angle-swiftshader', args: ['--no-sandbox', '--disable-dev-shm-usage', '--hide-scrollbars', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--disable-gpu-compositing'] },
  { name: 'smoke-flags', args: ['--no-sandbox', '--disable-dev-shm-usage', '--hide-scrollbars', '--disable-gpu', '--use-gl=swiftshader'] },
];

// Environment scrub (measured 2026-08-17 on the maintainer's machine): a shell
// that exports VK_LOADER_DRIVERS_SELECT=*nvidia* makes the Vulkan loader skip
// Chrome's bundled SwiftShader ICD, so ANGLE cannot initialise and EVERY
// swiftshader flag set silently yields no WebGL at all. Drop that variable and
// point the loader at the bundled ICD when it exists so both flag sets can work.
function launchEnv() {
  const env = Object.assign({}, process.env);
  const scrubbed = [];
  for (const k of ['VK_LOADER_DRIVERS_SELECT', 'VK_LOADER_DRIVERS_DISABLE']) if (env[k] !== undefined) { scrubbed.push(k + '=' + env[k]); delete env[k]; }
  try {
    const exe = puppeteer.executablePath();
    const icd = path.join(path.dirname(exe), 'vk_swiftshader_icd.json');
    if (fs.existsSync(icd) && !env.VK_ICD_FILENAMES) env.VK_ICD_FILENAMES = icd;
  } catch (e) { /* ignore */ }
  return { env, scrubbed };
}
const LAUNCH_ENV = launchEnv();
if (LAUNCH_ENV.scrubbed.length) console.log('scrubbed from the browser env: ' + LAUNCH_ENV.scrubbed.join(', '));

async function launch(args, extra) {
  const browser = await puppeteer.launch({ headless: 'new', args: args.concat(extra || []), protocolTimeout: 120000, env: LAUNCH_ENV.env });
  const page = await browser.newPage();
  await page.setViewport({ width: 1440, height: 900 });
  const errors = [];
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e)));
  page.on('console', (m) => { if (m.type() === 'error') errors.push('console: ' + m.text()); });
  await page.setRequestInterception(true);
  intercept(page);
  return { browser, page, errors };
}
const filterErrors = (errs) => errs.filter((e) => !/Failed to load resource|net::ERR|cdn\.jsdelivr\.net|fetchData error|font/i.test(e));

// Drive n label passes, then bring the camera to rest. Every caller needs the
// "then rest" half: panBy seeds inertia, and a still-animating renderer starves
// the CDP screenshot that follows.
async function warmLabels(page, n) {
  await page.evaluate(async (count) => {
    const a = window.__atlas;
    for (let k = 0; k < count; k++) { a.camera.panBy(k % 2 ? 1.2 : -1.2, k % 2 ? 0.8 : -0.8); await a.debug.frame(); }
    // discard the cold samples, then take a few clean ones
    if (a.debug.resetLabelMs) a.debug.resetLabelMs();
    for (let k = 0; k < Math.max(4, Math.min(count, 8)); k++) { a.camera.panBy(k % 2 ? 1.2 : -1.2, k % 2 ? 0.8 : -0.8); await a.debug.frame(); }
    a.camera.stop();
    await a.debug.frame();
  }, n);
  await new Promise((r) => setTimeout(r, 250));
}

let galaxyPx = null;

// 3. GL tier probe under both flag sets
let chosen = null;
const tiers = {};
for (const fs_ of FLAG_SETS) {
  let b;
  try {
    b = await launch(fs_.args);
    await b.page.goto(ORIGIN + '/atlas', { waitUntil: 'domcontentloaded', timeout: 60000 });
    const tier = await b.page.evaluate(() => {
      const c = document.createElement('canvas');
      const gl2 = c.getContext('webgl2', { antialias: false });
      if (gl2) { const dbg = gl2.getExtension('WEBGL_debug_renderer_info'); return 'webgl2:' + (dbg ? gl2.getParameter(dbg.UNMASKED_RENDERER_WEBGL) : gl2.getParameter(gl2.RENDERER)); }
      const gl1 = c.getContext('webgl');
      return gl1 ? 'webgl1' : 'none';
    });
    tiers[fs_.name] = tier;
    console.log(`  GL tier under ${fs_.name}: ${tier}`);
    if (!chosen && tier.startsWith('webgl2')) chosen = fs_;
    await b.browser.close();
  } catch (e) {
    tiers[fs_.name] = 'launch-failed: ' + e.message;
    console.log(`  GL tier under ${fs_.name}: launch failed (${e.message})`);
    try { if (b) await b.browser.close(); } catch (_) { /* ignore */ }
  }
}
if (!chosen) chosen = FLAG_SETS[0];
console.log('using flag set: ' + chosen.name);

// 4. the real run
{
  const { browser, page, errors } = await launch(chosen.args);
  const tStart = Date.now();
  await page.goto(ORIGIN + '/atlas', { waitUntil: 'domcontentloaded', timeout: 60000 });
  let ready = false;
  try {
    await page.waitForFunction(() => window.__atlas && window.__atlas.ready && (window.__atlas.__done = window.__atlas.__done || (window.__atlas.ready.then(() => { window.__atlas.__ok = true; }), true)) && window.__atlas.__ok === true, { timeout: 20000, polling: 100 });
    ready = true;
  } catch (e) { /* timeout */ }
  const tti = Date.now() - tStart;
  check('window.__atlas.ready resolved', ready, `TTI ${tti} ms`);
  await new Promise((r) => setTimeout(r, 600));
  const glTier = await page.evaluate(() => window.__atlas && window.__atlas.debug.gl);
  const isGL = glTier === 'webgl2';
  check('debug.gl === webgl2', isGL, String(glTier), !REQUIRE_GL);
  const status = await page.evaluate(() => (document.getElementById('atlas-status') || {}).textContent || '');
  console.log('  status text: ' + JSON.stringify(status));

  if (hasData && isGL) {
    // wait a frame or two then sample
    await page.evaluate(() => window.__atlas.debug.frame && window.__atlas.debug.frame());
    const sample = await page.evaluate(() => window.__atlas.debug.sample());
    check('sample().lit > 0', sample && sample.lit > 0, `lit=${sample && sample.lit}`);
    galaxyPx = await page.evaluate(() => window.__atlas.debug.ground());
    const stats = await page.evaluate(() => window.__atlas.debug.stats());
    console.log('  stats: ' + JSON.stringify({ fps: stats.fps, p50: stats.p50, p95: stats.p95, draws: stats.draws, band: stats.band, scale: +stats.scale.toFixed(3), labels: stats.labels, N: stats.N, E: stats.E, SE: stats.SE, renderer: stats.gl && stats.gl.renderer }));
    const nLabels = await page.evaluate(() => window.__atlas.debug.labels());
    // the fixture has 2 regions: 8 labels is a real-data expectation
    const minLabels = manifest.counts.decls >= 100 ? 8 : 2;
    check(`labels() >= ${minLabels} (band ${stats.band})`, nLabels >= minLabels, `${nLabels} labels`);
    await page.screenshot({ path: path.join(OUT, 'atlas-band0.png') });
    await page.screenshot({ path: path.join(OUT, 'atlas-galaxy-band0.png') });

    // Default workspace: browsing is visible, drafting detail is optional.
    const workspace = await page.evaluate(() => ({
      regions: document.querySelectorAll('.a-ex-region').length,
      heading: document.querySelector('#atlas-context strong').textContent,
      technical: getComputedStyle(document.getElementById('atlas-margin')).display,
      title: document.title,
    }));
    check('workspace starts with the region index and a clear overview title', workspace.regions === manifest.counts.regions && workspace.heading.length > 10 && workspace.technical === 'none', JSON.stringify(workspace));
    const graphLinks = await page.evaluate(() => {
      const a = window.__atlas;
      const href = () => document.querySelector('#atlas-inspect a[href^="/#node:"]')?.getAttribute('href');
      a.inspect.render({ kind: 'd', idx: 0 });
      const decl = href(), declFile = a.atlas.moduleFile(a.atlas.S.MODL[0]);
      a.inspect.render({ kind: 'm', idx: 0 });
      const module = href(), moduleFile = a.atlas.moduleFile(0);
      a.inspect.close();
      return { decl, declFile, module, moduleFile };
    });
    check('declaration and module Graph actions preserve full file identity',
      graphLinks.decl === '/#node:' + encodeURIComponent(graphLinks.declFile)
      && graphLinks.module === '/#node:' + encodeURIComponent(graphLinks.moduleFile), JSON.stringify(graphLinks));
    const workspacePerf = await page.evaluate(async () => {
      const a = window.__atlas, wait = (ms) => new Promise((r) => setTimeout(r, ms));
      a.camera.stop(); a.camera.setView(0, 0, 4.5); await a.debug.frame();
      await wait(120);
      const before = a.renderer.stats.frames; await wait(300);
      const idle = a.renderer.stats.frames - before;
      const p0 = a.renderer.stats.pickPasses;
      await a.renderer.pick(120, 140);
      const first = a.renderer.stats.pickPasses - p0;
      a.renderer.setHover(0);
      await a.renderer.pick(124, 142);
      const reused = a.renderer.stats.pickPasses - p0;
      a.camera.setView(5, 0, 4.5);
      await a.renderer.pick(124, 142);
      const moved = a.renderer.stats.pickPasses - p0;
      const h0 = a.renderer.stats.hullRebuilds;
      a.camera.setView(10, 0, 4.5); await a.debug.frame();
      const hulls = a.renderer.stats.hullRebuilds - h0;
      const candidates = a.debug.labelMs().candidates;
      a.renderer.setHover(-1); await a.debug.fit(); await a.debug.frame();
      return { idle, first, reused, moved, hulls, candidates, N: a.atlas.N };
    });
    check('stationary close-up renders no idle frames', workspacePerf.idle === 0, JSON.stringify(workspacePerf));
    check('hover reuses the pick buffer; camera movement rebuilds it', workspacePerf.first === 1 && workspacePerf.reused === 1 && workspacePerf.moved === 2, JSON.stringify(workspacePerf));
    check('close-up skips invisible density hulls and narrows label candidates', workspacePerf.hulls === 0 && workspacePerf.candidates < workspacePerf.N, JSON.stringify(workspacePerf), manifest.counts.decls < 100);
    if (!WORKSPACE_ONLY) {
    await page.click('#atlas-settings > summary');
    await page.click('#atlas-btn-drawing');
    await page.evaluate(() => window.__atlas.debug.frame());

    // Warm the label pass before quoting a budget: the first pass pays for font
    // load, the first measureText of every string, and a cold curved-text
    // advance cache. A one-sample p50 is a cold-start number, not a budget.
    //
    // camera.stop() at the end is load-bearing: panBy() seeds the inertia
    // velocity, so a warm-up that just returns leaves the renderer animating
    // forever, the compositor saturated, and the next page.screenshot() dies on
    // the CDP protocol timeout (seen 2026-08-20 at band 2).
    await warmLabels(page, 10);

    // ---- glyphs in the details, rollovers, kind lens, load marks ---------
    const gx = await page.evaluate(async (readerIds) => {
      const a = window.__atlas;
      const S = a.atlas.S;
      const findStat = (want) => { for (let i = 0; i < a.atlas.nDecl; i++) if (S.STAT[i] === want) return i; return -1; };
      const glyphInfo = (i) => {
        a.debug.focusNode(i, { fly: false });
        const cv = document.querySelector('#atlas-inspect .a-ins-glyph');
        if (!cv) return null;
        const c2 = cv.getContext('2d');
        const px = c2.getImageData(0, 0, cv.width, cv.height).data;
        let ink = 0; for (let k = 3; k < px.length; k += 4) if (px[k] > 8) ink++;
        return { ink, word: cv.getAttribute('aria-label') || '' };
      };
      const gPerm = findStat(2) >= 0 ? glyphInfo(findStat(2)) : null;      // SORRY_PERMANENT → hollow ring
      const gAx = findStat(0) >= 0 ? glyphInfo(findStat(0)) : null;        // AXIOM → four-pointed star
      a.debug.clear();
      // load marks: the boot waterfall must be attributed, in order
      const lt = a.debug.loadTimings ? a.debug.loadTimings() : null;
      // rollover: focus a visible glossable term → the shared glossary
      // reader's popup shows that entry; the Atlas has no popover of its own
      for (let k = 0; k < 100 && !(window.PPGlossary && window.PPGlossary.pending === 0); k++) await new Promise((r) => setTimeout(r, 50));
      const marked = Array.from(document.querySelectorAll('[data-gloss]'));
      const known = new Set(readerIds);
      const unresolved = marked.map((n) => n.dataset.gloss).filter((id) => !known.has(id));
      const term = marked.find((n) => n.getClientRects().length);
      let glossed = null;
      if (term) {
        term.focus();
        await new Promise((r) => setTimeout(r, 80));
        const pop = document.getElementById('pp-glossary-popup');
        const text = (id) => (document.getElementById(id) || {}).textContent || '';
        glossed = { id: term.dataset.gloss, open: !!pop && !pop.hidden, title: text('pp-glossary-title'), definition: text('pp-glossary-definition'),
          expanded: term.getAttribute('aria-expanded'), legacy: !!document.getElementById('atlas-glosspop') };
        document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }));
        await new Promise((r) => setTimeout(r, 30));
        glossed.closed = !!pop && pop.hidden;
      }
      // kind lens: the legend swaps to the shapes group
      a.state.set({ lens: 'kind' });
      await new Promise((r) => setTimeout(r, 120));
      const leg = document.getElementById('atlas-legend');
      const firstGroup = leg ? (leg.querySelector('.a-leg-group') || {}).textContent || '' : '';
      const kindRows = leg ? leg.querySelectorAll('.a-leg-row').length : 0;
      a.state.set({ lens: 'purity' });
      await new Promise((r) => setTimeout(r, 60));
      return { gPerm, gAx, lt, glossed, unresolved, firstGroup, kindRows, terms: marked.length };
    }, GLOSSARY_POPUPS.map((e) => e.id));
    // soft when the data carries no permanent gap at all (the 2-module fixture); a real atlas always does
    check('inspect header carries the node\u2019s map glyph (hollow ring for a permanent gap)',
      !!gx.gPerm && gx.gPerm.ink > 40 && /hollow ring/.test(gx.gPerm.word), JSON.stringify(gx.gPerm), gx.gPerm === null);
    check('inspect glyph follows the shared shape table (star for an axiom)',
      !!gx.gAx && gx.gAx.ink > 40 && /four-pointed star/.test(gx.gAx.word), JSON.stringify(gx.gAx));
    check('load waterfall is attributed by performance marks',
      !!gx.lt && gx.lt.manifestMs !== null && gx.lt.binMs !== null && gx.lt.parseMs !== null && gx.lt.gpuBuildMs !== null && gx.lt.firstFrameAt > 0,
      JSON.stringify(gx.lt));
    const glossEntry = gx.glossed && GLOSSARY_POPUPS.find((e) => e.id === gx.glossed.id);
    check('every glossable term resolves in the shared glossary reader',
      gx.terms > 0 && gx.unresolved.length === 0, gx.terms + ' terms; unresolved ' + JSON.stringify(gx.unresolved));
    check('a glossable term opens the shared popup with its entry\u2019s definition on focus, Esc closes it, and the Atlas has no popover of its own',
      !!glossEntry && gx.glossed.open && gx.glossed.title === glossEntry.title && gx.glossed.definition === glossEntry.popup_definition
      && gx.glossed.expanded === 'true' && gx.glossed.closed && !gx.glossed.legacy,
      JSON.stringify(gx.glossed && { ...gx.glossed, definition: gx.glossed.definition.length + ' chars' }) + ' of ' + gx.terms + ' terms');
    check('kind lens swaps the legend to the shapes group',
      /shape/i.test(gx.firstGroup) && gx.kindRows >= 5, JSON.stringify({ firstGroup: gx.firstGroup, rows: gx.kindRows }));

    // ---- the blueprint layer -------------------------------------------------
    const bp = await page.evaluate(() => {
      const a = window.__atlas;
      const tb = document.getElementById('atlas-title-block');
      const rows = tb ? Array.from(tb.querySelectorAll('.a-tb-rows dd')).map((d) => d.textContent.trim()) : [];
      const dwg = tb ? (tb.querySelector('.a-tb-dwg') || {}).textContent || '' : '';
      const leg = document.getElementById('atlas-legend');
      const notes = document.getElementById('atlas-notes');
      const plates = document.getElementById('atlas-plates');
      const revs = document.getElementById('atlas-revisions');
      const vis = (el) => !!el && !el.hidden && el.getBoundingClientRect().width > 0 && el.getBoundingClientRect().height > 0;
      return {
        dwg: dwg.trim(),
        scale: rows[0] || '', sheet: rows[1] || '', rev: rows[7] || '', zone: rows[4] || '',
        rowsNonEmpty: rows.filter((r) => r && r !== '\u2014').length,
        legendVisible: vis(leg), legendText: (leg && leg.textContent || '').length,
        notesVisible: vis(notes), notesText: (notes && notes.textContent || '').length,
        platesVisible: vis(plates), plateCount: plates ? plates.querySelectorAll('.a-plate').length : 0,
        revsVisible: vis(revs), revRows: revs ? revs.querySelectorAll('tr.a-rev-row').length : 0,
        frontier: a.debug.frontierCount(), callouts: a.debug.calloutCount(),
        kinds: a.debug.labels(true), stage: a.debug.stage(),
        zoneOfOrigin: a.debug.zoneOf(0, 0),
        labelMs: a.debug.labelMs ? a.debug.labelMs() : null,
      };
    });
    check('title block: DWG + SCALE + REV are live, non-empty',
      /^DWG PP-[0-9a-f]{4,}/.test(bp.dwg) && /\d/.test(bp.scale) && /\S/.test(bp.rev) && bp.rowsNonEmpty >= 6,
      `dwg=${JSON.stringify(bp.dwg)} scale=${JSON.stringify(bp.scale)} rev=${JSON.stringify(bp.rev)} rows=${bp.rowsNonEmpty}`);
    check('technical drawing keeps its legend on the sheet', bp.legendVisible && bp.legendText > 200, `visible=${bp.legendVisible} chars=${bp.legendText}`);
    check('general notes are on the sheet', bp.notesVisible && bp.notesText > 200, `visible=${bp.notesVisible} chars=${bp.notesText}`);
    check('frontier count > 0', bp.frontier > 0, `${bp.frontier} dependency-review candidates`, manifest.counts.decls < 100);
    check('at least one dimension figure drawn', (bp.kinds.dim || 0) >= 1, JSON.stringify(bp.kinds));
    check('zone grid names the bedrock core', bp.zoneOfOrigin === 'BEDROCK/0', String(bp.zoneOfOrigin));
    if (Array.isArray(manifest.callouts) && manifest.callouts.length) {
      check('callouts + detail plates render from the manifest',
        bp.callouts > 0 && bp.platesVisible && bp.plateCount === bp.callouts && (bp.kinds.callout || 0) > 0,
        `resolved=${bp.callouts} plates=${bp.plateCount} circled=${bp.kinds.callout || 0}`);
    } else {
      check('no manifest callouts → plate strip stays hidden', bp.callouts === 0 && !bp.platesVisible, `callouts=${bp.callouts} platesVisible=${bp.platesVisible}`);
    }
    if (Array.isArray(manifest.revisions) && manifest.revisions.length) {
      check('revision table renders from the manifest', bp.revsVisible && bp.revRows > 0, `rows=${bp.revRows}`);
    } else {
      check('no manifest revisions → revision table stays hidden', !bp.revsVisible, `visible=${bp.revsVisible}`);
    }
    if (bp.labelMs) console.log(`  label pass (band ${stats.band}): last ${bp.labelMs.last.toFixed(2)} ms  p50 ${bp.labelMs.p50.toFixed(2)} ms  p95 ${bp.labelMs.p95.toFixed(2)} ms over ${bp.labelMs.n} passes`);

    // ---- the empirical layer (s888): on exactly when manifest.validation exists ----
    // Every present check has an absent twin so the EMP-free fixture passes too.
    const emp = await page.evaluate(() => {
      const a = window.__atlas; const S = a.atlas.S;
      const info = a.debug.empirical ? a.debug.empirical() : null;
      let role3 = -1;
      if (a.atlas.hasEmpirical) for (let i = 0; i < a.atlas.nDecl; i++) if (S.EMPR[i] === 3) { role3 = i; break; }
      const tip = (role3 >= 0 && a.debug.hover) ? a.debug.hover(role3) : '';
      if (a.debug.hover) a.debug.hover(-1);
      const tb = document.getElementById('atlas-title-block');
      const dts = tb ? Array.from(tb.querySelectorAll('.a-tb-rows dt')).map((d) => d.textContent.trim()) : [];
      const dds = tb ? Array.from(tb.querySelectorAll('.a-tb-rows dd')).map((d) => d.textContent.trim()) : [];
      const rows = Array.from(document.querySelectorAll('#atlas-legend .a-leg-mark')).map((b) => +((b.querySelector('.a-leg-n') || {}).textContent || 0));
      const stats2 = a.labels ? a.labels.list().filter((l) => l.kind === 'region-stat').map((l) => l.text) : [];
      return { on: !!a.atlas.hasEmpirical, info, tip, dts, dds, rows, stats: stats2, role3, glossMarks: document.querySelectorAll('#atlas-legend [data-gloss="band-dot"]').length };
    });
    const expectOn = !!(manifest.validation && typeof manifest.validation === 'object');
    check('empirical layer is on exactly when the manifest carries validation', emp.on === expectOn, JSON.stringify({ on: emp.on, manifest: expectOn }));
    if (expectOn) {
      const roles = manifest.validation.roles || {};
      const markable = (roles.measurement || 0) + (roles.prediction || 0) + (roles.falsifier || 0) + (roles.negation || 0) + (roles.mutant_rejected || 0) + (roles.derived || 0);
      const rowSum = emp.rows.reduce((s, n) => s + n, 0);
      check('legend carries the touches-the-world group without interaction (counts = manifest roles)', emp.rows.length === 4 && rowSum === markable, JSON.stringify({ rows: emp.rows, markable }));
      check('title block appends MARGIN after REV with a live figure', emp.dts[7] === 'REV' && emp.dts[8] === 'MARGIN' && /DEC/.test(emp.dds[8] || ''), JSON.stringify({ dts: emp.dts.slice(6), dd: emp.dds[8] }));
      check('general note 7 is on the sheet', !!emp.info && emp.info.notes === 7, (emp.info && emp.info.notes) + ' notes');
      check('the marks group names its glossary term (band-dot)', emp.glossMarks >= 1, emp.glossMarks + ' glossable terms');
      check('hover tooltip carries the empirical line on a prediction', emp.role3 >= 0 && emp.tip.split('\n').length >= 3 && /band/.test(emp.tip), JSON.stringify(emp.tip).slice(0, 140));
      check('band-0 continent stat lines carry the empirical tallies', emp.stats.some((s) => /cited data|mention a datum/.test(s)), JSON.stringify(emp.stats.slice(0, 3)).slice(0, 160), true);
    } else {
      check('no validation block: no marks group, 8 title rows, 6 notes, 2-line tooltip', emp.rows.length === 0 && emp.dts.length === 8 && !!emp.info && emp.info.notes === 6, JSON.stringify({ rows: emp.rows.length, dts: emp.dts.length, notes: emp.info && emp.info.notes }));
    }

    // band 1: fly to a module-scale view
    await page.evaluate(async () => { const a = window.__atlas; await a.camera.flyTo({ cx: a.camera.cx, cy: a.camera.cy, scale: 1.4 }, 0); await a.debug.frame(); });
    await new Promise((r) => setTimeout(r, 300));
    await warmLabels(page, 8);
    const b1 = await page.evaluate(() => ({ band: window.__atlas.camera.band(), labels: window.__atlas.debug.labels(), lit: window.__atlas.debug.sample().lit, labelMs: window.__atlas.debug.labelMs() }));
    check('band 1 renders', b1.band === 1 && b1.lit > 0, JSON.stringify({ band: b1.band, labels: b1.labels, lit: b1.lit }));
    console.log(`  label pass (band 1): p50 ${b1.labelMs.p50.toFixed(2)} ms  p95 ${b1.labelMs.p95.toFixed(2)} ms`);
    await page.screenshot({ path: path.join(OUT, 'atlas-band1.png') });

    // band 2: pick a high fan-in decl and fly close
    await page.evaluate(async () => {
      const a = window.__atlas, S = a.atlas.S; let best = 0;
      for (let i = 0; i < a.atlas.nDecl; i++) if (S.FANI[i] > S.FANI[best]) best = i;
      const p = a.atlas.sunXY(best);
      await a.camera.flyTo({ cx: p[0], cy: p[1], scale: 6 }, 0);
      a.debug.focusNode(best, { fly: false });
      await a.debug.frame();
    });
    await new Promise((r) => setTimeout(r, 400));
    const b2 = await page.evaluate(() => ({ band: window.__atlas.camera.band(), labels: window.__atlas.debug.labels(), lit: window.__atlas.debug.sample().lit, inspect: (document.getElementById('atlas-inspect').textContent || '').length }));
    check('band 2 renders with a selection', b2.band === 2 && b2.lit > 0 && b2.inspect > 50, JSON.stringify(b2));
    await page.screenshot({ path: path.join(OUT, 'atlas-band2.png') });
    // Band 2 is by far the expensive band under SwiftShader — 52k star edges
    // lit by the selection, seconds per frame — so warm it with two passes, not
    // twenty. Two is enough to leave the cold first pass behind; a longer warm
    // here buys a smoother number at the price of minutes on every lifecycle
    // run, which is not a trade a gate should make.
    await warmLabels(page, 2);
    const b2ms = await page.evaluate(() => window.__atlas.debug.labelMs());
    console.log(`  label pass (band 2): p50 ${b2ms.p50.toFixed(2)} ms  p95 ${b2ms.p95.toFixed(2)} ms`);
    // the selection dimension is a measurement, drawn only when one is selected
    const seldim = await page.evaluate(() => window.__atlas.debug.labels(true));
    check('selection draws a radial dimension to the bedrock', (seldim.seldim || 0) >= 1, JSON.stringify(seldim));

    // inspect 300 random decl indices
    const insp = await page.evaluate(() => {
      const a = window.__atlas; const N = a.atlas.nDecl; const out = { ok: 0, empty: 0, threw: 0, samples: [] };
      let seed = 12345; const rnd = () => { seed = (seed * 1103515245 + 12345) & 0x7fffffff; return seed / 0x7fffffff; };
      const n = Math.min(300, N);
      for (let k = 0; k < n; k++) {
        const i = Math.floor(rnd() * N);
        try { const t = a.debug.inspect(i); if (t && t.trim().length > 0) out.ok++; else out.empty++; if (out.samples.length < 2) out.samples.push(t.slice(0, 120)); } catch (e) { out.threw++; if (out.samples.length < 4) out.samples.push('THREW ' + i + ': ' + e.message); }
      }
      // also every bedrock node
      for (let i = N; i < a.atlas.N; i++) { try { const t = a.debug.inspect(i); if (!t || !t.trim()) out.empty++; } catch (e) { out.threw++; } }
      a.debug.clear();
      return out;
    });
    check('inspect(i) over 300 random decls never throws, non-empty', insp.threw === 0 && insp.empty === 0, `ok=${insp.ok} empty=${insp.empty} threw=${insp.threw} ${insp.samples[0] ? '| ' + insp.samples[0] : ''}`);
    // let detail shards resolve
    await new Promise((r) => setTimeout(r, 500));

    // ---- the empirical layer in the inspect panel: known nodes, by NAME (SOFT when a name is gone) ----
    if (manifest.validation && typeof manifest.validation === 'object') {
      const KNOWN = [
        { name: 'PhysProof.hensen2015', re: [/cited datum/, /\u00b1/, /2015/], mark: /reticle/ },
        { name: 'PhysProof.hensen_consistent_with_qm', re: [/inside its band/, /decades/], mark: /band-dot/, bd: true },
        { name: 'PhysProof.chsh_tsirelson_matches_derived', re: [/derived cross-reference/, /_matches_derived/], mark: /lock/ },
        { name: 'PhysProof.bbn_lithium7_not_consistent_with_sbbn_band', re: [/outside/, /own prediction/], mark: /bead outside/ },
        { name: 'PhysProof.z_mass_mutant_rejected', re: [/planted/], mark: /bead outside/ },
        { name: 'PhysProof.gr_prediction_not_mem_hulse_taylor_1sigma', re: [/outside/, /honest negation/] },
      ];
      for (const k of KNOWN) {
        const got = await page.evaluate(async (name) => {
          const a = window.__atlas; const i = a.atlas.byName.get(name);
          if (i === undefined) return null;
          a.debug.inspect(i);
          await new Promise((r) => setTimeout(r, 700));   // the region shard arrives, the panel re-renders
          const mk = document.querySelector('#atlas-inspect .a-ins-mark');
          return { text: a.inspect.text(), mark: mk ? mk.getAttribute('aria-label') || '' : '', bd: !!document.querySelector('#atlas-inspect .a-bd') };
        }, k.name);
        const short = k.name.replace(/^PhysProof\./, '');
        if (!got) { check('inspect: ' + short + ' (name present)', false, 'not in this atlas', true); continue; }
        const okText = k.re.every((re) => re.test(got.text));
        const okMark = !k.mark || k.mark.test(got.mark);
        const okBd = !k.bd || got.bd;
        check('inspect: ' + short + ' says how it touches the world', okText && okMark && okBd, JSON.stringify({ mark: got.mark.slice(0, 60), bd: got.bd, missing: k.re.filter((re) => !re.test(got.text)).map(String) }));
      }
      await page.evaluate(() => window.__atlas.debug.clear());
    } else {
      const noEmp = await page.evaluate(() => { const a = window.__atlas; const t = a.debug.inspect(0); a.debug.clear(); return { touches: /Touches the world/.test(t), mark: !!document.querySelector('#atlas-inspect .a-ins-mark') }; });
      check('no validation block: the inspect panel carries no empirical section', !noEmp.touches && !noEmp.mark, JSON.stringify(noEmp));
    }
    // time-lapse + strata quick exercise
    const tl = await page.evaluate(async () => {
      const a = window.__atlas; a.debug.setSession(Math.floor((a.renderer.sessionMin + a.renderer.sessionMax) / 2)); await a.debug.frame(); const l1 = a.debug.sample().lit;
      a.debug.setSession(65535); a.debug.setLayout(1); await a.camera.flyTo({ cx: 0, cy: -a.atlas.world.R_MAX / 2, scale: 0.4 }, 0); await a.debug.frame(); const l2 = a.debug.sample().lit;
      return { l1, l2 };
    });
    check('time-lapse + strata layouts render', tl.l1 >= 0 && tl.l2 > 0, JSON.stringify(tl));
    await page.screenshot({ path: path.join(OUT, 'atlas-strata.png') });
    await page.evaluate(async () => { const a = window.__atlas; a.debug.setLayout(0); await a.debug.fit(); await a.debug.frame(); });
    // fps sample: scripted pan for 1.5 s
    const perf = await page.evaluate(async () => {
      const a = window.__atlas; const t0 = performance.now(); let n = 0;
      while (performance.now() - t0 < 1500) { a.camera.panBy(3, 1); await new Promise((r) => requestAnimationFrame(r)); n++; }
      return { frames: n, ms: performance.now() - t0, stats: a.debug.stats() };
    });
    console.log(`  scripted pan: ${perf.frames} rAF ticks in ${perf.ms.toFixed(0)} ms (~${(perf.frames / perf.ms * 1000).toFixed(1)} fps), renderer p50 ${perf.stats.p50.toFixed(1)} ms p95 ${perf.stats.p95.toFixed(1)} ms`);
    }
  } else if (hasData && !isGL) {
    const fb = await page.evaluate(() => { const f = document.getElementById('atlas-fallback'); return { hidden: f.hidden, len: (f.textContent || '').length }; });
    check('no-GL fallback rendered (data present)', !fb.hidden && fb.len > 200, JSON.stringify(fb));
    await page.screenshot({ path: path.join(OUT, 'atlas-nogl.png') });
  } else {
    const fb = await page.evaluate(() => { const f = document.getElementById('atlas-fallback'); return { hidden: f.hidden, len: (f.textContent || '').length, status: document.getElementById('atlas-status').textContent }; });
    check('unpublished state renders fallback + status', !fb.hidden && fb.len > 200 && /not been published/i.test(fb.status), JSON.stringify(fb));
    await page.screenshot({ path: path.join(OUT, 'atlas-unpublished.png') });
  }
  const real = filterErrors(errors);
  check('no console errors / pageerrors', real.length === 0, real.slice(0, 3).join(' | '));
  await browser.close();
}

// 4b. the blueprint stage: same data, different ground. The check is a PIXEL
// one — a stage that only changed a CSS variable but never reached the GL clear
// colour would still look like the galaxy where it matters.
if (hasData && !WORKSPACE_ONLY) {
  const { browser, page, errors } = await launch(chosen.args);
  await page.goto(ORIGIN + '/atlas?stage=blueprint', { waitUntil: 'domcontentloaded', timeout: 60000 });
  let ok = false;
  try {
    await page.waitForFunction(() => window.__atlas && window.__atlas.ready && (window.__atlas.__done = window.__atlas.__done || (window.__atlas.ready.then(() => { window.__atlas.__ok = true; }), true)) && window.__atlas.__ok === true, { timeout: 20000, polling: 100 });
    ok = true;
  } catch (e) { /* timeout */ }
  await new Promise((r) => setTimeout(r, 700));
  const isGL2 = await page.evaluate(() => window.__atlas && window.__atlas.debug.gl === 'webgl2');
  const info = await page.evaluate(async () => {
    const a = window.__atlas;
    // a boot that died routes through fail(): report that as a FAILING check
    // (with the page's own errors), never as a harness crash that hides
    // every later check
    if (!a || !a.debug || typeof a.debug.stage !== 'function') {
      return { bootFailed: true, errors: (a && a.debug && a.debug.errors || []).slice(0, 3) };
    }
    if (a.debug.frame) await a.debug.frame();
    const app = document.getElementById('atlas-app');
    const stageEl = document.getElementById('atlas-stage');
    return {
      stage: a.debug.stage(),
      dataStage: app ? app.getAttribute('data-stage') : null,
      ground: getComputedStyle(stageEl).backgroundColor,
      lit: a.debug.sample ? a.debug.sample().lit : 0,
      labels: a.debug.labels(),
      kinds: a.debug.labels(true),
      titleBlock: (document.getElementById('atlas-title-block') || {}).textContent || '',
    };
  });
  if (info.bootFailed) {
    check('?stage=blueprint boots on the blueprint stage', false, 'BOOT FAILED: ' + (info.errors || []).join(' | '));
  } else {
  check('?stage=blueprint boots on the blueprint stage', ok && info.stage === 'blueprint' && info.dataStage === 'blueprint', JSON.stringify({ stage: info.stage, dataStage: info.dataStage }));
  check('blueprint title block says STAGE: BLUEPRINT', /BLUEPRINT/.test(info.titleBlock), info.titleBlock.replace(/\s+/g, ' ').slice(0, 90));

  // What the GPU actually painted, not what a CSS variable claims: render one
  // frame into the sample FBO and read an empty corner.
  const px = isGL2 ? await page.evaluate(() => window.__atlas.debug.ground()) : null;
  if (px && galaxyPx) {
    const differs = Math.abs(px[0] - galaxyPx[0]) + Math.abs(px[1] - galaxyPx[1]) + Math.abs(px[2] - galaxyPx[2]) > 20;
    const blueish = px[2] > px[0] + 20 && px[2] > 40;
    check('blueprint stage paints a different ground than the galaxy', differs && blueish,
      'blueprint rgb(' + px.join(',') + ') vs galaxy rgb(' + galaxyPx.join(',') + ')');
  } else {
    check('blueprint stage paints a different ground than the galaxy', /rgb/.test(String(info.ground)), String(info.ground), true);
  }
  check('blueprint stage still renders the drawing', info.lit > 0 && info.labels >= (manifest.counts.decls >= 100 ? 8 : 2), JSON.stringify({ lit: info.lit, labels: info.labels }));
  await page.screenshot({ path: path.join(OUT, 'atlas-blueprint-band0.png') });
  }
  const real = filterErrors(errors);
  check('no console errors on the blueprint stage', real.length === 0, real.slice(0, 3).join(' | '));
  await browser.close();
}
// 4c. the book (milestone B): the drawing's companion document, scroll-linked
// in both directions. The split view must genuinely shrink the stage (grid),
// chapters must build lazily from the bin + manifest, landmark statements must
// arrive from the region's detail shard, a route must draw on the drawing and
// clear again, and the two sync directions must both move something real.
if (hasData && !WORKSPACE_ONLY) {
  const { browser, page, errors } = await launch(chosen.args);
  // The sync LOGIC is the subject here, not the easing: under SwiftShader the
  // browser's rAF ticks at ~2.7 fps, so smooth scrollIntoView and eased camera
  // flights stall far past any reasonable fixed wait (measured: the first run
  // of these checks failed on timing alone, with the reveal visibly completed
  // in the end-of-run screenshot). Reduced motion makes both paths instant.
  await page.emulateMediaFeatures([{ name: 'prefers-reduced-motion', value: 'reduce' }]);
  await page.goto(ORIGIN + '/atlas?book=1', { waitUntil: 'domcontentloaded', timeout: 60000 });
  let ok = false;
  try {
    await page.waitForFunction(() => window.__atlas && window.__atlas.ready && (window.__atlas.__done = window.__atlas.__done || (window.__atlas.ready.then(() => { window.__atlas.__ok = true; }), true)) && window.__atlas.__ok === true, { timeout: 20000, polling: 100 });
    ok = true;
  } catch (e) { /* timeout */ }
  await new Promise((r) => setTimeout(r, 500));
  const bk0 = await page.evaluate(() => {
    const a = window.__atlas;
    const book = document.getElementById('atlas-book');
    const rect = book ? book.getBoundingClientRect() : { width: 0 };
    return {
      info: a.debug.book ? a.debug.book() : null,
      vis: !!book && !book.hidden && rect.width > 0,
      split: document.getElementById('atlas-app').classList.contains('has-book'),
      stageW: document.getElementById('atlas-stage').getBoundingClientRect().width,
      chapters: book ? book.querySelectorAll('.a-bk-ch').length : 0,
      routes: book ? book.querySelectorAll('.a-bk-route').length : 0,
      authored: a.debug.book ? a.debug.book().authored : 0,
    };
  });
  check('?book=1 opens the book as a real split view', ok && bk0.vis && bk0.split && bk0.info && bk0.info.open && bk0.stageW < 1400, JSON.stringify({ vis: bk0.vis, split: bk0.split, stageW: Math.round(bk0.stageW) }));
  check('the book has one chapter per continent', bk0.chapters === manifest.counts.regions, `${bk0.chapters} chapters vs ${manifest.counts.regions} regions`);
  const nAuthored = (manifest.regions || []).filter((r) => r && r.chapter).length;
  if (nAuthored) check('authored chapter paragraphs are counted', bk0.authored === nAuthored, `${bk0.authored} vs ${nAuthored} in the manifest`);
  if (Array.isArray(manifest.pathways) && manifest.pathways.length) {
    check('the routes section lists every named pathway', bk0.routes === manifest.pathways.length, `${bk0.routes} vs ${manifest.pathways.length}`);
  } else {
    check('no manifest pathways → no routes section', bk0.routes === 0, `${bk0.routes}`);
  }

  // opening a chapter builds its schedule and fetches its shard's statements
  const ch0 = await page.evaluate(async () => {
    const book = document.getElementById('atlas-book');
    const det = book.querySelector('.a-bk-ch');
    det.open = true; // fires the toggle event → buildChapter → shard fetch
    await new Promise((r) => setTimeout(r, 900));
    const sigs = Array.from(det.querySelectorAll('.a-bk-sig'));
    return {
      rows: det.querySelectorAll('.a-bk-sched tbody tr').length,
      mods: det.querySelectorAll('.a-bk-mod').length,
      lms: det.querySelectorAll('.a-bk-lm').length,
      filled: sigs.filter((p2) => p2.textContent && p2.textContent.length > 6).length,
    };
  });
  check('a chapter opens with its schedule table and module sections', ch0.rows > 0 && ch0.mods === ch0.rows, JSON.stringify(ch0));
  check('landmark statements arrive from the detail shard', ch0.lms > 0 && ch0.filled > 0, `${ch0.filled}/${ch0.lms} filled`);

  if (Array.isArray(manifest.pathways) && manifest.pathways.length) {
    const rt = await page.evaluate(async () => {
      const a = window.__atlas;
      a.debug.showRoute(0);
      await new Promise((r) => setTimeout(r, 900)); // the route flight settles
      await a.debug.frame();
      const on = { badges: a.debug.labels(true).route || 0, active: a.debug.book().route };
      a.debug.showRoute(null);
      await a.debug.frame();
      return { on, offBadges: a.debug.labels(true).route || 0 };
    });
    check('a route draws numbered steps on the drawing and clears again', rt.on.badges >= 2 && rt.on.active === 0 && rt.offBadges === 0, JSON.stringify(rt));
  }

  // book→camera: putting a later chapter's heading at the top of the panel
  // peeks the camera at that continent (no selection, no history entry)
  const sync = await page.evaluate(async () => {
    const a = window.__atlas;
    const scroll = document.querySelector('#atlas-book .a-bk-scroll');
    const chs = document.querySelectorAll('#atlas-book .a-bk-ch');
    const det = chs[Math.min(10, chs.length - 1)];
    const before = { cx: a.camera.cx, cy: a.camera.cy, s: a.camera.scale, url: location.search };
    scroll.scrollTop = det.getBoundingClientRect().top - scroll.getBoundingClientRect().top + scroll.scrollTop - 4;
    // poll: IntersectionObserver delivery and the flight are both rAF-aligned,
    // and rAF is slow under software GL — wait for movement, not for a clock
    let moved = false;
    for (let k = 0; k < 40 && !moved; k++) {
      await new Promise((r) => setTimeout(r, 200));
      moved = Math.abs(a.camera.cx - before.cx) + Math.abs(a.camera.cy - before.cy) > 1 || Math.abs(a.camera.scale - before.s) > 0.01;
    }
    return { moved, scrollTop: scroll.scrollTop, focusInURL: /focus=/.test(location.search) && !/focus=/.test(before.url) };
  });
  check('scrolling the book flies the camera without touching history', sync.moved && !sync.focusInURL, JSON.stringify(sync));

  // camera→book: a map selection turns the book to its page
  const m2b = await page.evaluate(async () => {
    const scroll = document.querySelector('#atlas-book .a-bk-scroll');
    scroll.scrollTop = 0;
    await new Promise((r) => setTimeout(r, 200));
    const before = scroll.scrollTop;
    // the last chapter the data has (7 on the real atlas, 1 on the 2-region fixture)
    const rr = Math.min(7, document.querySelectorAll('#atlas-book .a-bk-ch').length - 1);
    window.__atlas.debug.focusRegion(rr);
    let after = scroll.scrollTop;
    for (let k = 0; k < 40 && after <= before + 40; k++) {
      await new Promise((r) => setTimeout(r, 200));
      after = scroll.scrollTop;
    }
    const det = document.querySelectorAll('#atlas-book .a-bk-ch')[rr];
    return { before, after, open: !!det && det.open };
  });
  // soft when the book is too short to scroll (fewer than four chapters: the fixture)
  check('selecting a continent on the map turns the book to its chapter', m2b.open && m2b.after > m2b.before + 40, JSON.stringify(m2b), manifest.counts.regions < 4);

  // the validation ledger (s888): only the continent the manifest names carries it
  const lg = await page.evaluate(async () => {
    const a = window.__atlas;
    const on = !!(a.atlas.hasEmpirical && a.atlas.validation);
    const r = on ? a.atlas.regionBySlug.get(a.atlas.validation.region) : -1;
    const det = r >= 0 ? document.querySelectorAll('#atlas-book .a-bk-ch')[r] : null;
    if (det && !det.open) { det.open = true; }
    await new Promise((res) => setTimeout(res, 1200));
    const led = document.querySelector('#atlas-book .a-bk-ledger');
    const txt = det ? (det.textContent || '') : (document.getElementById('atlas-book').textContent || '');
    return {
      on, r,
      ledgers: document.querySelectorAll('#atlas-book .a-bk-ledger').length,
      rows: led ? led.querySelectorAll('tbody tr').length : 0,
      tightest: led ? Array.from(led.querySelectorAll('tbody tr')).filter((tr) => /dec/.test((tr.children[6] || {}).textContent || '')).length : 0,
      fails: document.querySelectorAll('#atlas-book .a-bk-ledger-fail li').length,
      quoted: Array.from(document.querySelectorAll('#atlas-book .a-bk-ledger-quote')).filter((q) => /«/.test(q.textContent)).length,
      doms: document.querySelectorAll('#atlas-book .a-bk-ledger-dom tbody tr').length,
      conf: /Analogy confidence/.test(txt), breaks: /Where this breaks/.test(txt),
    };
  });
  if (manifest.validation && typeof manifest.validation === 'object') {
    const V = manifest.validation, vd = V.verdict || {};
    check('the validation chapter carries the ledger (per-file rows with tightest margins from the shard)', lg.ledgers === 1 && lg.rows > 0 && lg.tightest > 0, JSON.stringify({ ledgers: lg.ledgers, rows: lg.rows, tightest: lg.tightest }));
    check('the ledger lists every proved miss and rejected mutant, quoting the source', lg.fails === (vd.ownMiss || 0) + (vd.mutant || 0) && lg.quoted === lg.fails, JSON.stringify({ fails: lg.fails, expected: (vd.ownMiss || 0) + (vd.mutant || 0), quoted: lg.quoted }));
    check('the per-domain table has one row per domain, and the how-to-read carries its analogy confidence', lg.doms === Object.keys(V.domains || {}).length && lg.conf && lg.breaks, JSON.stringify({ doms: lg.doms, conf: lg.conf, breaks: lg.breaks }));
    // the empirical-anchor route: present in the manifest, its stops resolved, ending in the awareness test file
    const ea = (manifest.pathways || []).find((p) => p.id === 'empirical-anchor');
    const eaStops = ea ? (ea.stops || ea.steps || []) : [];
    const eaLast = ea && ea.steps && ea.steps.length ? ea.steps[ea.steps.length - 1] : '';
    check('the empirical-anchor route ships in the manifest with its stops resolved', !!ea && eaStops.length >= 8 && /AwarenessTest\.lean$/.test(eaLast), JSON.stringify({ present: !!ea, stops: eaStops.length, last: eaLast }));
    // a callout letter lands in the validation continent (a rank tie decided this before nine letters; SOFT)
    const vplate = await page.evaluate(() => {
      const a = window.__atlas, S = a.atlas.S;
      const r = a.atlas.regionBySlug.get(a.atlas.validation.region);
      const cs = (a.atlas.manifest.callouts || []);
      const inV = cs.filter((c) => { const m = a.atlas.moduleByName.get(c.module); return m !== undefined && S.MREG[m] === r; }).map((c) => c.letter);
      return { total: cs.length, inV };
    });
    check('at most nine callouts, one of them in the validation continent', vplate.total <= 9 && vplate.inV.length >= 1, JSON.stringify(vplate), vplate.total <= 9);
    await page.screenshot({ path: path.join(OUT, 'atlas-empirical-book.png') });
  } else {
    check('no validation block: no chapter carries a ledger', lg.ledgers === 0 && lg.fails === 0, JSON.stringify(lg));
  }
  await page.screenshot({ path: path.join(OUT, 'atlas-book.png') });
  const real = filterErrors(errors);
  check('no console errors with the book open', real.length === 0, real.slice(0, 3).join(' | '));
  await browser.close();
}

// 4d. guided tours: a pathway played one stop at a time. The card must narrate
// from manifest `stops`, the active badge must grow (kind route-here), arrows
// must advance, the URL must carry ?tour&stop, and Esc must put it all back.
if (hasData && !WORKSPACE_ONLY && Array.isArray(manifest.pathways) && manifest.pathways.length) {
  const { browser, page, errors } = await launch(chosen.args);
  await page.emulateMediaFeatures([{ name: 'prefers-reduced-motion', value: 'reduce' }]);
  const pw0 = manifest.pathways[0];
  await page.goto(ORIGIN + '/atlas?tour=' + pw0.id, { waitUntil: 'domcontentloaded', timeout: 60000 });
  let ok = false;
  try {
    await page.waitForFunction(() => window.__atlas && window.__atlas.ready && (window.__atlas.__done = window.__atlas.__done || (window.__atlas.ready.then(() => { window.__atlas.__ok = true; }), true)) && window.__atlas.__ok === true, { timeout: 20000, polling: 100 });
    ok = true;
  } catch (e) { /* timeout */ }
  await new Promise((r) => setTimeout(r, 600));
  const t0 = await page.evaluate(async () => {
    const a = window.__atlas;
    if (a.debug.frame) await a.debug.frame();
    const card = document.getElementById('atlas-tour');
    return {
      cur: a.debug.tour ? a.debug.tour() : null,
      vis: !!card && !card.hidden && card.getBoundingClientRect().height > 0,
      count: (card.querySelector('.a-tour-count') || {}).textContent || '',
      title: (card.querySelector('.a-tour-stop') || {}).textContent || '',
      prose: ((card.querySelector('.a-tour-prose') || {}).textContent || '').length,
      dots: card.querySelectorAll('.a-tour-dot').length,
      kinds: a.debug.labels(true),
    };
  });
  const nStops = (pw0.stops || pw0.steps || []).length;
  check('?tour=<id> boots into the tour with the card narrating', ok && t0.vis && t0.cur && t0.cur.id === pw0.id && t0.cur.stop === 0 && /1 of /.test(t0.count) && t0.title.length > 0, JSON.stringify({ count: t0.count, title: t0.title.slice(0, 40) }));
  check('one progress dot per stop', t0.dots === nStops, t0.dots + ' vs ' + nStops);
  check('the active stop badge reads as here', (t0.kinds['route-here'] || 0) === 1 && (t0.kinds.route || 0) >= 1, JSON.stringify({ here: t0.kinds['route-here'] || 0, route: t0.kinds.route || 0 }));
  check('stops carry narration from the manifest', t0.prose > 0 || !(pw0.stops && pw0.stops[0] && pw0.stops[0].d), t0.prose + ' chars');
  const t1 = await page.evaluate(async () => {
    const a = window.__atlas;
    const before = { cx: a.camera.cx, cy: a.camera.cy, s: a.camera.scale };
    a.debug.tourNext();
    let moved = false;
    for (let k = 0; k < 25 && !moved; k++) {
      await new Promise((r) => setTimeout(r, 200));
      moved = Math.abs(a.camera.cx - before.cx) + Math.abs(a.camera.cy - before.cy) > 0.5 || Math.abs(a.camera.scale - before.s) > 0.005;
    }
    await new Promise((r) => setTimeout(r, 400)); // the replaceState debounce
    return { cur: a.debug.tour(), moved, url: location.search };
  });
  check('next advances the stop and frames its module', t1.cur && t1.cur.stop === 1 && t1.moved, JSON.stringify({ stop: t1.cur && t1.cur.stop, moved: t1.moved }));
  check('the URL carries the tour address', new RegExp('tour=' + pw0.id).test(t1.url) && /stop=1/.test(t1.url), t1.url.slice(0, 70));
  await page.screenshot({ path: path.join(OUT, 'atlas-tour.png') });
  const t2 = await page.evaluate(async () => {
    const a = window.__atlas;
    document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }));
    await new Promise((r) => setTimeout(r, 500));
    if (a.debug.frame) await a.debug.frame();
    const card = document.getElementById('atlas-tour');
    return { cur: a.debug.tour(), vis: !!card && !card.hidden, kinds: a.debug.labels(true), url: location.search };
  });
  check('Escape leaves the tour and clears the route', !t2.cur && !t2.vis && !(t2.kinds.route || t2.kinds['route-here']) && !/tour=/.test(t2.url), JSON.stringify({ vis: t2.vis, url: t2.url.slice(0, 50) }));
  // the Book's route rows offer the walk
  const t3 = await page.evaluate(async () => {
    window.__atlas.debug.toggleBook(true);
    await new Promise((r) => setTimeout(r, 300));
    const row = document.querySelector('#atlas-book .a-bk-route');
    const btns = row ? Array.from(row.querySelectorAll('button')).map((b) => b.textContent) : [];
    const tourBtn = row ? Array.from(row.querySelectorAll('button')).find((b) => b.textContent === 'Tour') : null;
    if (tourBtn) tourBtn.click();
    await new Promise((r) => setTimeout(r, 500));
    return { btns, active: !!window.__atlas.debug.tour() };
  });
  check('the Book starts a tour from its route row', t3.btns.includes('Tour') && t3.active, JSON.stringify(t3.btns));
  const real = filterErrors(errors);
  check('no console errors across the tour', real.length === 0, real.slice(0, 3).join(' | '));
  await browser.close();
}

// 4e. the empirical lens (s888): colour is accuracy and verdict. Present <=> manifest.validation;
//     on the EMP-free fixture ?lens=empirical coerces to honesty with a status line. Motion stays ON
//     here (the later flood / settle checks need it).
if (!WORKSPACE_ONLY) {
  const { browser, page, errors } = await launch(chosen.args);
  await page.goto(ORIGIN + '/atlas?lens=empirical', { waitUntil: 'domcontentloaded', timeout: 60000 });
  let ok = false;
  try {
    await page.waitForFunction(() => window.__atlas && window.__atlas.ready && (window.__atlas.__done = window.__atlas.__done || (window.__atlas.ready.then(() => { window.__atlas.__ok = true; }), true)) && window.__atlas.__ok === true, { timeout: 20000, polling: 100 });
    ok = true;
  } catch (e) { /* timeout */ }
  await new Promise((r) => setTimeout(r, 600));
  const e0 = await page.evaluate(async () => {
    const a = window.__atlas; if (a.debug.frame) await a.debug.frame();
    const leg = document.getElementById('atlas-legend');
    return {
      lens: a.debug.lens ? a.debug.lens() : null, glLens: a.renderer ? a.renderer.state.lens : null, on: !!(a.atlas && a.atlas.hasEmpirical),
      sheet: a.debug.titleBlock ? a.debug.titleBlock() : '',
      firstGroup: leg ? ((leg.querySelector('.a-leg-group') || {}).textContent || '') : '', rows: leg ? leg.querySelectorAll('.a-leg-row').length : 0,
      guide: ((document.getElementById('atlas-guide') || {}).textContent || ''), status: ((document.getElementById('atlas-status') || {}).textContent || ''),
      lit: a.debug.sample ? a.debug.sample().lit : -1,
    };
  });
  const expectOnE = !!(manifest.validation && typeof manifest.validation === 'object');
  if (expectOnE) {
    check('?lens=empirical boots on the empirical lens', ok && e0.lens === 'empirical' && e0.glLens === 5, JSON.stringify({ lens: e0.lens, gl: e0.glLens }));
    check('title block SHEET reads EMPIRICAL', /EMPIRICAL/.test(e0.sheet), e0.sheet.replace(/\s+/g, ' ').slice(0, 80));
    check('legend swaps to the accuracy group under the lens', /accuracy/i.test(e0.firstGroup) && e0.rows >= 8, JSON.stringify({ firstGroup: e0.firstGroup, rows: e0.rows }));
    check('guide copy names where the lens breaks', /breaks/i.test(e0.guide) && /decades/i.test(e0.guide), e0.guide.length + ' chars');
    check('the empirical lens renders', e0.lit > 0, 'lit=' + e0.lit);
    await page.screenshot({ path: path.join(OUT, 'atlas-empirical-band0.png') });
    // the evidence flood: select the most leaned-on cited datum; the pulse runs OUTWARD (dir -1), the
    // mask lights its reverse cone, the status says what it reaches, the title block shows REACH
    const fl = await page.evaluate(async () => {
      const a = window.__atlas, S = a.atlas.S;
      let best = -1, bestFan = -1;
      for (let i = 0; i < a.atlas.nDecl; i++) if (S.EMPR[i] === 1 && S.FANI[i] > bestFan) { best = i; bestFan = S.FANI[i]; }
      if (best < 0) return null;
      const r = a.debug.flood(best);
      await a.debug.frame();
      const lit0 = a.debug.sample().lit;
      let lit1 = lit0, changed = false;
      for (let k = 0; k < 12 && !changed; k++) { await new Promise((res) => setTimeout(res, 150)); await a.debug.frame(); lit1 = a.debug.sample().lit; changed = lit1 !== lit0; }
      const status = (document.getElementById('atlas-status') || {}).textContent || '';
      const tb = a.debug.titleBlock();
      return { name: a.atlas.name(best), r, lit0, lit1, changed, status, reach: /REACH\s*\d+/.test(tb) };
    });
    check('selecting a cited datum floods outward (pulseDir -1, mask lit, pulse on)', !!fl && fl.r.pulseDir === -1 && fl.r.maskCount > 0 && fl.r.pulseOn, JSON.stringify(fl && fl.r));
    check('the flood is drawn (lit changes between frames)', !!fl && fl.changed, JSON.stringify(fl && { lit0: fl.lit0, lit1: fl.lit1 }), true);
    check('status says what the datum reaches; the title block shows REACH', !!fl && /reaches \d+ statements in \d+ files/.test(fl.status) && fl.reach, JSON.stringify(fl && { status: fl.status.slice(0, 90), reach: fl.reach }));
    await page.screenshot({ path: path.join(OUT, 'atlas-empirical-flood.png') });
    await page.evaluate(() => window.__atlas.debug.clear());
    // band 2 on a selected prediction: the mark must be visible at the selection floor
    const b2e = await page.evaluate(async () => {
      const a = window.__atlas, S = a.atlas.S;
      let i = a.atlas.byName.get('PhysProof.hensen_consistent_with_qm');
      if (i === undefined) for (let k = 0; k < a.atlas.nDecl; k++) if (S.EMPR[k] === 3) { i = k; break; }
      if (i === undefined) return null;
      const p = a.atlas.sunXY(i);
      await a.camera.flyTo({ cx: p[0], cy: p[1], scale: 9 }, 0);
      a.debug.focusNode(i, { fly: false });
      await a.debug.frame(); await new Promise((r) => setTimeout(r, 300)); await a.debug.frame();
      return { name: a.atlas.name(i), band: a.camera.band(), lit: a.debug.sample().lit };
    });
    check('band 2 renders a selected prediction under the lens', !!b2e && b2e.band === 2 && b2e.lit > 0, JSON.stringify(b2e));
    await page.screenshot({ path: path.join(OUT, 'atlas-empirical-band2.png') });
    await page.evaluate(() => window.__atlas.debug.clear());
  } else {
    check('?lens=empirical without the layer coerces to honesty and says so', ok && e0.lens === 'purity' && e0.glLens === 0 && /no experimental data/i.test(e0.status), JSON.stringify({ lens: e0.lens, gl: e0.glLens, status: e0.status.slice(0, 70) }));
  }
  const realE = filterErrors(errors);
  check('no console errors under the empirical lens', realE.length === 0, realE.slice(0, 3).join(' | '));
  await browser.close();
}

// Workspace navigation exercises real controls, including a phone viewport.
if (hasData) {
  const { browser, page, errors } = await launch(chosen.args);
  await page.emulateMediaFeatures([{ name: 'prefers-reduced-motion', value: 'reduce' }]);
  try {
    await page.goto(ORIGIN + '/atlas', { waitUntil: 'domcontentloaded' });
    await page.waitForFunction(() => !!window.__atlas?.camera, { timeout: 20000 });
    await page.evaluate(() => window.__atlas.ready);
    const region = await page.evaluate(() => ({ name: window.__atlas.atlas.regionName(0), slug: window.__atlas.atlas.regionSlug(0) }));
    await page.type('#atlas-search', region.name, { delay: 0 });
    await page.keyboard.press('ArrowDown');
    const active = await page.$eval('#atlas-search', (el) => ({ expanded: el.getAttribute('aria-expanded'), active: el.getAttribute('aria-activedescendant') }));
    check('search arrows expose an active option to assistive technology', active.expanded === 'true' && !!active.active, JSON.stringify(active));
    await page.keyboard.press('Enter');
    const selected = await page.evaluate(() => ({ focus: window.__atlas.state.get().focus, title: document.title, heading: document.querySelector('#atlas-context strong').textContent }));
    check('search selects a region and updates the visible and browser titles', selected.focus === 'r:' + region.slug && selected.title.includes(region.name) && selected.heading === region.name, JSON.stringify(selected));
    // With focus still selected, dismissing search must not clear the map.
    await page.click('#atlas-search', { clickCount: 3 });
    await page.type('#atlas-search', 'zzzz_atlas_missing_zzzz', { delay: 0 });
    await page.keyboard.press('ArrowDown');
    const empty = await page.$eval('#atlas-search-results', (el) => !el.hidden && /No matches/.test(el.textContent));
    await page.keyboard.press('Escape');
    const kept = await page.evaluate(() => window.__atlas.state.get().focus);
    check('empty search is explained and Escape preserves the selection', empty && kept === selected.focus);
    await page.focus('#atlas-search');
    await page.keyboard.press('Tab');
    const tabbed = await page.evaluate(() => document.activeElement.id);
    check('Tab leaves search for the next native control', tabbed === 'atlas-btn-explore', tabbed);
    await page.click('#atlas-fit');
    const view = await page.evaluate(() => window.__atlas.camera.toV());
    await page.reload({ waitUntil: 'domcontentloaded' });
    await page.waitForFunction(() => !!window.__atlas?.camera);
    await page.evaluate(() => window.__atlas.ready);
    const restored = await page.evaluate(() => window.__atlas.camera.toV());
    check('reloading a fitted camera restores its view instead of chasing its zone', view === restored, `${view} -> ${restored}`);
    await page.click('#atlas-settings > summary');
    const reduced = await page.$eval('#atlas-btn-motion', (el) => el.disabled);
    check('ambient motion respects the reduced-motion preference', reduced);
    await page.click('#atlas-btn-drawing');
    const drawing = await page.$eval('#atlas-margin', (el) => getComputedStyle(el).display !== 'none');
    await page.click('#atlas-settings > summary');
    await page.click('#atlas-btn-drawing');
    const ordinary = await page.$eval('#atlas-margin', (el) => getComputedStyle(el).display === 'none');
    check('technical drawing is optional and reversible', drawing && ordinary);

    await page.setViewport({ width: 390, height: 844 });
    await page.goto(ORIGIN + '/atlas', { waitUntil: 'domcontentloaded' });
    await page.waitForFunction(() => !!window.__atlas?.camera);
    await page.evaluate(() => window.__atlas.ready);
    const bounds = async (selector) => page.$eval(selector, (el) => { const r = el.getBoundingClientRect(); return { left: r.left, right: r.right, bottom: r.bottom, top: r.top, width: innerWidth, height: innerHeight }; });
    const inside = (r) => r.left >= 0 && r.right <= r.width + 1 && r.top >= 0 && r.bottom <= r.height + 1;
    await page.click('#atlas-btn-lens');
    const lens = await bounds('.a-menu');
    check('phone colour menu stays inside the viewport', inside(lens), JSON.stringify(lens));
    await page.keyboard.press('Escape');
    await page.click('#atlas-settings > summary');
    const options = await bounds('.a-settings-pop');
    check('phone View menu stays inside the viewport', inside(options), JSON.stringify(options));
    await page.click('#atlas-settings > summary');
    await page.screenshot({ path: path.join(OUT, 'atlas-workspace-phone.png') });
    await page.click('#atlas-btn-explore');
    await page.click('.a-ex-region');
    const phoneSelected = await page.evaluate(() => ({ closed: document.getElementById('atlas-explorer').hidden, focus: window.__atlas.state.get().focus }));
    check('choosing a phone region closes the explorer and opens its inspector', phoneSelected.closed && phoneSelected.focus === 'r:' + region.slug, JSON.stringify(phoneSelected));
    const framing = await page.evaluate(() => {
      const a = window.__atlas, i = 0;
      a.debug.focusNode(i);
      const [x, y] = a.camera.worldToScreen(...a.atlas.sunXY(i));
      const stage = document.getElementById('atlas-stage').getBoundingClientRect();
      const panel = document.getElementById('atlas-inspect').getBoundingClientRect();
      return { x, y, panelTop: panel.top - stage.top, width: stage.width };
    });
    check('phone selection is framed above the bottom inspector', framing.x > 0 && framing.x < framing.width && framing.y > 0 && framing.y < framing.panelTop, JSON.stringify(framing));
    await page.screenshot({ path: path.join(OUT, 'atlas-workspace-phone-selection.png') });
    await page.setViewport({ width: 844, height: 390 });
    await page.click('#atlas-settings > summary');
    const landscape = await bounds('.a-settings-pop');
    check('landscape View options remain reachable within the screen', inside(landscape), JSON.stringify(landscape));
    check('workspace controls produce no console errors', filterErrors(errors).length === 0, filterErrors(errors).join(' | '));
  } finally { await browser.close(); }
}

// 5. forced fallback: no WebGL
{
  const { browser, page, errors } = await launch(chosen.args, ['--disable-webgl', '--disable-3d-apis']);
  await page.goto(ORIGIN + '/atlas', { waitUntil: 'domcontentloaded', timeout: 60000 });
  try { await page.waitForFunction(() => window.__atlas && window.__atlas.debug && (document.getElementById('atlas-fallback') && !document.getElementById('atlas-fallback').hidden), { timeout: 20000 }); } catch (e) { /* fallthrough */ }
  await new Promise((r) => setTimeout(r, 400));
  const fb = await page.evaluate(() => { const f = document.getElementById('atlas-fallback'); return { hidden: f.hidden, len: (f.textContent || '').length, gl: window.__atlas && window.__atlas.debug.gl, first: (f.textContent || '').slice(0, 100) }; });
  check('#atlas-fallback visible with > 200 chars when WebGL is disabled', !fb.hidden && fb.len > 200, `gl=${fb.gl} len=${fb.len}`);
  const real = filterErrors(errors);
  check('no errors in fallback mode', real.length === 0, real.slice(0, 3).join(' | '));
  await page.screenshot({ path: path.join(OUT, 'atlas-fallback.png') });
  await browser.close();
}

console.log('\nGL tiers: ' + JSON.stringify(tiers));
const failed = results.filter((r) => !r.ok && !r.soft);
const soft = results.filter((r) => !r.ok && r.soft);
console.log(`${results.length - failed.length - soft.length}/${results.length} checks passed${soft.length ? ` (${soft.length} soft)` : ''}`);
console.log(`screenshots in ${OUT}`);
process.exit(failed.length ? 1 : 0);
