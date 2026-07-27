// Offline render check for the source viewer + reference linking.
//
// Follows the s740 recipe: bundle buildSpaHtml for node, strip CDN tags,
// setOfflineMode + setContent (page.goto never completes in this sandbox), and
// launch with --use-gl=swiftshader or captureScreenshot hangs.
//
// Stubs /api/decl-index and /api/file from the local repo so the whole path —
// index load, code-span enhancement, outline, honesty marks, meta bar — is
// exercised without a deploy.
//
// Usage: node tests/render-lean-viewer.mjs [outDir]

import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import puppeteer from 'puppeteer';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(HERE, '..');
const OUT = process.argv[2] || path.join(ROOT, '.render-out');
fs.mkdirSync(OUT, { recursive: true });

// 1. Emit standalone HTML (re-bundle every run; a stale bundle renders stale UI).
const entry = path.join(OUT, '_entry.mjs');
fs.writeFileSync(entry, `
import { buildSpaHtml } from ${JSON.stringify(path.join(ROOT, 'dashboard/src/html/shell.js'))};
import fs from 'node:fs';
fs.writeFileSync(${JSON.stringify(path.join(OUT, 'spa.html'))}, buildSpaHtml({}));
`);
execFileSync('npx', ['esbuild', entry, '--bundle', '--platform=node',
  '--loader:.woff2=binary', '--outfile=' + path.join(OUT, '_emit.cjs')],
  { cwd: path.join(ROOT, 'dashboard'), stdio: 'inherit' });
execFileSync('node', [path.join(OUT, '_emit.cjs')], { stdio: 'inherit' });

let html = fs.readFileSync(path.join(OUT, 'spa.html'), 'utf8');
// 2. A deferred CDN script blocks DOMContentLoaded forever with no network.
html = html.replace(/<script[^>]+src="https?:\/\/[^"]*"[^>]*><\/script>/g, '')
           .replace(/<link[^>]+href="https?:\/\/[^"]*"[^>]*>/g, '');

const declIndex = fs.readFileSync(path.join(ROOT, '.decl-index.json'), 'utf8');

const browser = await puppeteer.launch({
  headless: 'new',
  args: ['--no-sandbox', '--disable-dev-shm-usage', '--hide-scrollbars',
         '--use-gl=swiftshader', '--disable-gpu', '--disable-gpu-compositing'],
});
const page = await browser.newPage();
await page.setViewport({ width: 1440, height: 900 });

const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });

// 3. Serve the page and the two APIs it needs entirely from disk.
//    setContent() alone gives the document an opaque origin, so relative
//    fetches never reach the interceptor and history.replaceState throws.
//    Intercepting a real https origin gives both a proper base URL.
const ORIGIN = 'https://physproof.test';
await page.setRequestInterception(true);
page.on('request', (req) => {
  const u = req.url();
  if (u === ORIGIN + '/' || u === ORIGIN) {
    return req.respond({ status: 200, contentType: 'text/html; charset=utf-8', body: html });
  }
  if (u.includes('/api/decl-index')) {
    return req.respond({ status: 200, contentType: 'application/json', body: declIndex });
  }
  const m = u.match(/\/api\/file\?path=([^&]+)/);
  if (m) {
    const rel = decodeURIComponent(m[1]);
    const abs = path.join(ROOT, rel);
    if (!abs.startsWith(ROOT) || !fs.existsSync(abs)) {
      return req.respond({ status: 404, contentType: 'text/plain', body: 'File not found' });
    }
    return req.respond({ status: 200, contentType: 'text/plain', body: fs.readFileSync(abs, 'utf8') });
  }
  if (u.startsWith('http')) return req.respond({ status: 204, body: '' });
  req.continue();
});

await page.goto(ORIGIN + '/', { waitUntil: 'domcontentloaded', timeout: 60000 });
await new Promise((r) => setTimeout(r, 1500));

const results = [];
function check(name, ok, detail) {
  results.push({ name, ok, detail });
  console.log(`${ok ? '  PASS' : '  FAIL'}  ${name}${detail ? '  — ' + detail : ''}`);
}

// --- reference linking -----------------------------------------------------
const indexReady = await page.evaluate(async () => {
  await new Promise((res) => window.PPLeanRefs.load(res));
  return window.PPLeanRefs.isReady();
});
check('declaration index loads', indexReady);

const resolved = await page.evaluate(() => {
  const R = window.PPLeanRefs;
  const probe = (t) => { const h = R.resolveToken(t); return h ? h.file + ':' + h.line : null; };
  return {
    decl: probe('is_implies_ought_gap'),
    path: probe('PhysProof/Foundations/Awareness/Core.lean'),
    bare: probe('HonestGaps.lean'),
    module: probe('PhysProof.Foundations.Awareness.Core'),
    buildErr: probe('BorelPVM.lean:311'),
    ambiguous: probe('Basic.lean'),
    tactic: probe('norm_num'),
  };
});
check('declaration name resolves', !!resolved.decl, resolved.decl || '');
check('full path resolves', !!resolved.path, resolved.path || '');
check('bare basename resolves', !!resolved.bare, resolved.bare || '');
check('module name resolves', !!resolved.module, resolved.module || '');
check('build-error location resolves', resolved.buildErr && resolved.buildErr.endsWith(':311'), resolved.buildErr || '');
check('ambiguous basename refuses', resolved.ambiguous === null, 'Basic.lean -> null');
check('non-project identifier refuses', resolved.tactic === null, 'norm_num -> null');

// Code-span enhancement over injected prose.
const enhanced = await page.evaluate(() => {
  const host = document.createElement('div');
  host.innerHTML = '<p>See <code>is_implies_ought_gap</code> in '
    + '<code>PhysProof/Foundations/Metatheory/HonestGaps.lean</code>, and '
    + '<code>norm_num</code> which is not ours.</p>';
  document.body.appendChild(host);
  window.PPLeanRefs.enhance(host);
  return {
    linked: host.querySelectorAll('code.lean-ref[data-lean-file]').length,
    total: host.querySelectorAll('code').length,
  };
});
check('code spans enhanced', enhanced.linked === 2 && enhanced.total === 3,
  `${enhanced.linked}/${enhanced.total} linked`);

// --- the viewer ------------------------------------------------------------
await page.evaluate(() => window.openLeanFile('PhysProof/Foundations/Metatheory/HonestGaps.lean'));
await new Promise((r) => setTimeout(r, 1500));

const viewer = await page.evaluate(() => {
  const body = document.getElementById('lean-file-body');
  return {
    open: document.getElementById('lean-file-modal').style.display === 'flex',
    lines: body.querySelectorAll('.lean-line').length,
    sorryLines: body.querySelectorAll('.lean-line.sorry-line, .lean-line.sorry-line-done').length,
    markLines: body.querySelectorAll('.lean-line.mark-line').length,
    metaChips: document.querySelectorAll('#lean-meta-bar .lean-meta-chip').length,
    metaText: document.getElementById('lean-meta-bar').textContent.trim(),
    importLinks: body.querySelectorAll('.lean-import-link').length,
    title: document.getElementById('lean-file-title').textContent,
  };
});
check('viewer opens', viewer.open);
check('source renders with lines', viewer.lines > 100, viewer.lines + ' lines');
check('sorry gutter marks render', viewer.sorryLines > 0, viewer.sorryLines + ' marked');
check('meta bar populated', viewer.metaChips >= 3, viewer.metaText.slice(0, 110));
check('forward imports linkified', viewer.importLinks > 0, viewer.importLinks + ' imports');

// Outline
const outline = await page.evaluate(() => {
  window.toggleLeanOutline(true);
  const items = document.querySelectorAll('.lean-outline-item');
  return { count: items.length, first: items[0] ? items[0].textContent.trim() : '' };
});
check('declaration outline renders', outline.count >= 3, `${outline.count} entries, first "${outline.first}"`);

// History stack
const hist = await page.evaluate(async () => {
  window.openLeanFile('PhysProof/Foundations/Awareness/Core.lean');
  await new Promise((r) => setTimeout(r, 900));
  const after = document.getElementById('lean-file-title').textContent;
  const backDisabled = document.getElementById('lean-nav-back').disabled;
  window.leanGo(-1);
  await new Promise((r) => setTimeout(r, 900));
  return { after, backDisabled, backTo: document.getElementById('lean-file-title').textContent };
});
check('navigating pushes history', hist.after.includes('Core.lean') && !hist.backDisabled);
check('back returns to the previous file', hist.backTo.includes('HonestGaps.lean'), hist.backTo);

// A file with a detector finding, to prove the honesty overlay renders.
const markFile = JSON.parse(fs.readFileSync(path.join(ROOT, '.decl-index.json'), 'utf8'));
const firstMarkIdx = Object.keys(markFile.marks)[0];
if (firstMarkIdx !== undefined) {
  const f = markFile.f[Number(firstMarkIdx)];
  const marks = await page.evaluate(async (file) => {
    window.openLeanFile(file);
    await new Promise((r) => setTimeout(r, 1200));
    return {
      marked: document.querySelectorAll('#lean-file-body .lean-line.mark-line').length,
      badges: document.querySelectorAll('#lean-file-body .lean-anno-mark').length,
      axioms: document.querySelectorAll('#lean-file-body .lean-anno-axiom').length,
    };
  }, f);
  check('detector marks render in the gutter', marks.marked > 0,
    `${f.split('/').pop()}: ${marks.marked} lines, ${marks.badges} badges, ${marks.axioms} axiom badges`);
  await page.screenshot({ path: path.join(OUT, 'viewer-marks.png') });
}

// Ctrl-K palette reaching declarations.
const palette = await page.evaluate(async () => {
  document.getElementById('lean-file-modal').style.display = 'none';
  window.openCommandPalette();
  const inp = document.getElementById('cmdk-input');
  inp.value = 'is_implies_ought';
  window.renderCommandPaletteResults(inp.value);
  await new Promise((r) => setTimeout(r, 200));
  const rows = [...document.querySelectorAll('#cmdk-results [data-leanfile]')];
  return { count: rows.length, first: rows[0] ? rows[0].textContent.trim().slice(0, 70) : '' };
});
check('palette finds declarations', palette.count > 0, `${palette.count} hits: ${palette.first}`);

await page.evaluate(() => { window.closeCommandPalette(); window.openLeanFile('PhysProof/Foundations/Metatheory/HonestGaps.lean'); });
await new Promise((r) => setTimeout(r, 1200));
await page.evaluate(() => window.toggleLeanOutline(true));
await new Promise((r) => setTimeout(r, 300));
await page.screenshot({ path: path.join(OUT, 'viewer-outline.png') });

// Expected offline artifacts: the Shiki CDN is unreachable (the monochrome
// fallback is what the "source renders with lines" check above exercised), and
// /api/state is stubbed 204 so the SPA's own data fetch fails.
const realErrors = errors.filter((e) =>
  !/Failed to load resource|net::ERR|cdn\.jsdelivr\.net|fetchData error/.test(e));
check('no page errors', realErrors.length === 0, realErrors.slice(0, 3).join(' | '));

await browser.close();

const failed = results.filter((r) => !r.ok);
console.log(`\n${results.length - failed.length}/${results.length} checks passed`);
console.log(`screenshots in ${OUT}`);
process.exit(failed.length ? 1 : 0);
