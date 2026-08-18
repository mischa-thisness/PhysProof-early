#!/usr/bin/env node
// Offline render harness for the Proof Atlas (/atlas).
//
// Modelled on tests/render-lean-viewer.mjs: bundle the client with esbuild
// into a temp dir, build the HTML with buildAtlasHtml({scriptSrc}), launch
// puppeteer on a fake origin (https://physproof.test) and serve everything
// from disk through request interception — /atlas, the script,
// /api/atlas/manifest, /api/atlas/bin/<h> (raw .bin, no encoding),
// /api/atlas/detail/<h>/<k>, /api/decl-index, /api/file. Two GL flag sets are
// tried and the one that yields a webgl2 context is reported. Then the page is
// relaunched with WebGL disabled to assert the DOM fallback.
//
//   node tests/atlas-render.mjs [--data DIR] [--out DIR] [--require-gl]
//
// Data dir default: .proof-atlas if it has a manifest.json, else
// tests/fixtures/atlas. Exit 1 on a hard failure.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import puppeteer from 'puppeteer';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(HERE, '..');
const argv = process.argv.slice(2);
const arg = (k, d) => { const i = argv.indexOf(k); return i >= 0 && argv[i + 1] ? argv[i + 1] : d; };
const REQUIRE_GL = argv.includes('--require-gl');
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

// 1. bundle the client + emit the HTML
const t0 = Date.now();
execFileSync('npx', ['esbuild', path.join(ROOT, 'dashboard/src/atlas/main.js'), '--bundle', '--format=iife', '--minify',
  '--charset=ascii', '--target=es2022', '--outfile=' + path.join(OUT, 'atlas.dev.js')],
  { cwd: path.join(ROOT, 'dashboard'), stdio: 'inherit' });
const entry = path.join(OUT, '_entry.mjs');
fs.writeFileSync(entry, `
import { buildAtlasHtml } from ${JSON.stringify(path.join(ROOT, 'dashboard/src/atlas/shell.js'))};
import fs from 'node:fs';
fs.writeFileSync(${JSON.stringify(path.join(OUT, 'atlas.html'))}, buildAtlasHtml({ scriptSrc: '/atlas/atlas.dev.js' }));
`);
execFileSync('npx', ['esbuild', entry, '--bundle', '--platform=node', '--outfile=' + path.join(OUT, '_emit.cjs')], { cwd: path.join(ROOT, 'dashboard'), stdio: 'inherit' });
execFileSync('node', [path.join(OUT, '_emit.cjs')], { stdio: 'inherit' });
// The shared source-reference overlay is injected by the Worker (withLeanRefs); mirror it here.
fs.writeFileSync(path.join(OUT, '_emit2.mjs'), `
import { injectLeanRefs } from ${JSON.stringify(path.join(ROOT, 'dashboard/src/lib/lean-refs.js'))};
import fs from 'node:fs';
const p = ${JSON.stringify(path.join(OUT, 'atlas.html'))};
fs.writeFileSync(p, injectLeanRefs(fs.readFileSync(p, 'utf8')));
`);
execFileSync('npx', ['esbuild', path.join(OUT, '_emit2.mjs'), '--bundle', '--platform=node', '--outfile=' + path.join(OUT, '_emit2.cjs')], { cwd: path.join(ROOT, 'dashboard'), stdio: 'inherit' });
execFileSync('node', [path.join(OUT, '_emit2.cjs')], { stdio: 'inherit' });
const html = fs.readFileSync(path.join(OUT, 'atlas.html'), 'utf8');
const js = fs.readFileSync(path.join(OUT, 'atlas.dev.js'), 'utf8');
console.log(`bundled in ${Date.now() - t0} ms: ${js.length} chars js, ${html.length} chars html`);
check('html has doctype + script tag', html.startsWith('<!DOCTYPE html>') && html.includes('src="/atlas/atlas.dev.js"'));

// 2. data
const manifestPath = path.join(DATA, 'manifest.json');
const hasData = fs.existsSync(manifestPath);
const manifest = hasData ? JSON.parse(fs.readFileSync(manifestPath, 'utf8')) : { published: false };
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
      if (p === '/api/atlas/manifest') return req.respond({ status: 200, contentType: 'application/json', body: JSON.stringify(manifest) });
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
    const stats = await page.evaluate(() => window.__atlas.debug.stats());
    console.log('  stats: ' + JSON.stringify({ fps: stats.fps, p50: stats.p50, p95: stats.p95, draws: stats.draws, band: stats.band, scale: +stats.scale.toFixed(3), labels: stats.labels, N: stats.N, E: stats.E, SE: stats.SE, renderer: stats.gl && stats.gl.renderer }));
    const nLabels = await page.evaluate(() => window.__atlas.debug.labels());
    // the fixture has 2 regions: 8 labels is a real-data expectation
    const minLabels = manifest.counts.decls >= 100 ? 8 : 2;
    check(`labels() >= ${minLabels} (band ${stats.band})`, nLabels >= minLabels, `${nLabels} labels`);
    await page.screenshot({ path: path.join(OUT, 'atlas-band0.png') });

    // band 1: fly to a module-scale view
    await page.evaluate(async () => { const a = window.__atlas; await a.camera.flyTo({ cx: a.camera.cx, cy: a.camera.cy, scale: 1.4 }, 0); await a.debug.frame(); });
    await new Promise((r) => setTimeout(r, 300));
    const b1 = await page.evaluate(() => ({ band: window.__atlas.camera.band(), labels: window.__atlas.debug.labels(), lit: window.__atlas.debug.sample().lit }));
    check('band 1 renders', b1.band === 1 && b1.lit > 0, JSON.stringify(b1));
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
