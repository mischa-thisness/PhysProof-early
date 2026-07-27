// Verify Lean-reference linking against the deployed site.
//
// Complements tests/render-lean-viewer.mjs (which renders uncommitted local
// changes offline): this one proves the shipped pages actually resolve and
// open references, on the SPA and on the standalone papers/essays/glossary.
//
// Usage: node tests/verify-lean-refs-live.mjs [baseUrl]

import puppeteer from 'puppeteer';

const BASE = process.argv[2] || 'https://physproof.thisness.us';

const PAGES = [
  { path: '/', label: 'SPA (graph)' },
  { path: '/glossary', label: 'glossary' },
  { path: '/proof-indigestion', label: 'paper: Proof Indigestion' },
  { path: '/awareness', label: 'paper: The Participatory Proof' },
  { path: '/yang-mills', label: 'paper: Yang-Mills' },
  { path: '/wheeler-universe', label: 'essay: Wheeler' },
];

const browser = await puppeteer.launch({
  headless: 'new',
  args: ['--no-sandbox', '--disable-dev-shm-usage', '--hide-scrollbars',
         '--use-gl=swiftshader', '--disable-gpu', '--disable-gpu-compositing'],
});

const results = [];
function check(name, ok, detail) {
  results.push({ name, ok });
  console.log(`  ${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? '  — ' + detail : ''}`);
}

// The index endpoint itself.
const idxRes = await fetch(BASE + '/api/decl-index');
const idx = idxRes.ok ? await idxRes.json() : null;
check('/api/decl-index serves', !!idx,
  idx ? `${idx.f.length} files, ${idx.o.reduce((a, o) => a + o.length, 0)} declarations` : `HTTP ${idxRes.status}`);

for (const p of PAGES) {
  const page = await browser.newPage();
  await page.setViewport({ width: 1400, height: 900 });
  try {
    await page.goto(BASE + p.path, { waitUntil: 'domcontentloaded', timeout: 45000 });
    await page.waitForFunction(
      () => window.PPLeanRefs && window.PPLeanRefs.isReady(),
      { timeout: 25000 }
    );
    // The observer is debounced; give the first sweep a beat.
    await new Promise((r) => setTimeout(r, 900));
    const stats = await page.evaluate(() => {
      const linked = document.querySelectorAll('.lean-ref[data-lean-file]');
      const sample = linked[0];
      return {
        linked: linked.length,
        codeSpans: document.querySelectorAll('code').length,
        sample: sample ? sample.textContent.trim().slice(0, 46) + ' -> ' + sample.getAttribute('data-lean-file') : '',
      };
    });
    check(`${p.label}: references linked`, stats.linked > 0,
      `${stats.linked} of ${stats.codeSpans} code spans; e.g. ${stats.sample}`);
  } catch (err) {
    check(`${p.label}: references linked`, false, err.message.split('\n')[0]);
  }
  await page.close();
}

// Clicking a reference on a standalone page must open the overlay and load
// real source through /api/file.
const page = await browser.newPage();
await page.setViewport({ width: 1400, height: 900 });
await page.goto(BASE + '/proof-indigestion', { waitUntil: 'domcontentloaded', timeout: 45000 });
await page.waitForFunction(() => window.PPLeanRefs && window.PPLeanRefs.isReady(), { timeout: 25000 });
await new Promise((r) => setTimeout(r, 900));
const overlay = await page.evaluate(async () => {
  const el = document.querySelector('.lean-ref[data-lean-file]');
  if (!el) return { clicked: false };
  el.click();
  await new Promise((r) => setTimeout(r, 2500));
  const body = document.querySelector('.lrv-body');
  return {
    clicked: true,
    open: !!document.querySelector('.lrv-overlay.lrv-on'),
    lines: body ? body.querySelectorAll('.lrv-line').length : 0,
    title: (document.querySelector('.lrv-title') || {}).textContent || '',
    err: body ? (body.querySelector('.lrv-err') || {}).textContent || '' : '',
  };
});
check('standalone overlay opens with source', overlay.open && overlay.lines > 10,
  `${overlay.title}: ${overlay.lines} lines${overlay.err ? ' ERROR ' + overlay.err : ''}`);
if (overlay.open) await page.screenshot({ path: '/tmp/lean-refs-live-overlay.png' });
await page.close();

// The root import file — the header logo's target.
const rootRes = await fetch(BASE + '/api/file?path=PhysProof.lean');
check('root PhysProof.lean serves', rootRes.ok, `HTTP ${rootRes.status}`);

await browser.close();
const failed = results.filter((r) => !r.ok);
console.log(`\n${results.length - failed.length}/${results.length} live checks passed`);
process.exit(failed.length ? 1 : 0);
