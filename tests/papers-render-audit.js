#!/usr/bin/env node
//
// papers-render-audit.js — Surface 3 dynamic render audit.
//
// Reads `.papers-coverage-audit.json` to discover the set of modal-loadable
// nodes, populates each Papers/modules/*.html into local KV via
// `wrangler kv key put`, opens the paper modal in a headless browser, and
// asserts per-paper:
//
//   - modal becomes visible
//   - .katex element count > 0 (math actually rendered)
//   - .katex-error count == 0 (KaTeX uses throwOnError:false, so render
//     errors are silent .katex-error spans only visible post-render)
//
// Bespoke pillar papers (/yang-mills, /awareness, /gup, /bootstrap,
// /riemann) are tested via direct navigation — they're served from bundled
// ES modules, not from KV.
//
// Writes `.papers-render-audit.json` keyed by Lean file path. The next
// `make papers-coverage` run merges these results into Surface 3 fields.
//
// Runtime: ~170 nodes × 4-6 s ≈ 12-17 min. Opt-in only; not on critical path.
//
// Usage:
//   node papers-render-audit.js                # full audit (default)
//   node papers-render-audit.js --limit 5      # smoke test (first 5 nodes)
//   node papers-render-audit.js --skip-server  # assume wrangler already up
//   node papers-render-audit.js --skip-pillars # nodes only, no pillar pages
//
const { spawn, execSync } = require('child_process');
const path = require('path');
const fs = require('fs');

let puppeteer;
try {
  puppeteer = require('puppeteer');
} catch {
  console.error('ERROR: puppeteer is not installed. cd tests && npm install');
  process.exit(1);
}

const PROJECT_ROOT = path.resolve(__dirname, '..');
const DASHBOARD_DIR = path.join(PROJECT_ROOT, 'dashboard');
const COVERAGE_JSON = path.join(PROJECT_ROOT, '.papers-coverage-audit.json');
const OUTPUT_JSON = path.join(PROJECT_ROOT, '.papers-render-audit.json');
const PAPERS_MODULES = path.join(PROJECT_ROOT, 'Papers', 'modules');

const args = process.argv.slice(2);
const skipServer = args.includes('--skip-server');
const skipPillars = args.includes('--skip-pillars');
const limitIdx = args.indexOf('--limit');
const LIMIT = limitIdx !== -1 ? parseInt(args[limitIdx + 1], 10) : null;
const BASE_URL = 'http://localhost:8787';

const PILLARS = [
  { name: 'yang-mills', url: '/yang-mills' },
  { name: 'awareness',  url: '/awareness'  },
  { name: 'bootstrap',  url: '/bootstrap'  },
  { name: 'gup',        url: '/gup'        },
  { name: 'riemann',    url: '/riemann'    },
];

function loadCoverage() {
  if (!fs.existsSync(COVERAGE_JSON)) {
    console.error(`ERROR: ${COVERAGE_JSON} not found. Run \`make papers-coverage\` first.`);
    process.exit(2);
  }
  return JSON.parse(fs.readFileSync(COVERAGE_JSON, 'utf-8'));
}

function leanToStaticHtml(leanPath) {
  // PhysProof/Foundations/Awareness/Core.lean
  //   → Papers/modules/PhysProof_Foundations_Awareness_Core.html
  const stem = leanPath.replace(/\.lean$/, '').replace(/\//g, '_');
  return path.join(PAPERS_MODULES, `${stem}.html`);
}

async function waitForServer(url, timeoutMs = 30000) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    try {
      const resp = await fetch(url);
      if (resp.ok) return;
    } catch {}
    await new Promise(r => setTimeout(r, 500));
  }
  throw new Error(`Server at ${url} did not become ready within ${timeoutMs / 1000}s`);
}

// s894. This returned a bare `false` and threw the exception away, so every
// failure surfaced as the single uninterpretable token `kv_populate_failed`.
// That token was carried for three sessions as though it named 21 broken
// papers. It did not: measured s894, every one of those files populates in
// ~900 ms standalone (budget 15 000 ms), their static HTML sizes are
// indistinguishable from the passing set (median 25 768 vs 24 671 bytes), and
// all 25 failures of the s848 run sit at node indices 0-22 of 235 — a startup
// window, with 210 passes and 2 failures in the 212 audits after it. Worse,
// the token was MASKING real defects: re-auditing three of those files found
// two with genuine KaTeX errors underneath.
//
// So: retry with backoff (the window is contention while `wrangler dev` and
// Chrome are still coming up), and when it does finally fail, SAY WHAT
// HAPPENED. A reason string that cannot be acted on is worse than no check.
function populateKv(leanPath, htmlPath) {
  const attempts = 3;
  let last = '';
  for (let i = 0; i < attempts; i++) {
    try {
      execSync(
        `npx wrangler kv key put --binding PHYSPROOF "paper:${leanPath}" --path "${htmlPath}" --local`,
        { cwd: DASHBOARD_DIR, stdio: 'pipe', timeout: 30000 }
      );
      return { ok: true, attempts: i + 1, error: '' };
    } catch (e) {
      const stderr = (e.stderr && e.stderr.toString()) || '';
      const stdout = (e.stdout && e.stdout.toString()) || '';
      last = (e.signal === 'SIGTERM' ? 'timeout after 30s: ' : '') +
             (stderr || stdout || e.message || 'unknown').trim().split('\n').slice(-3).join(' | ').slice(0, 400);
      if (i < attempts - 1) {
        // synchronous backoff — this function is called from a sync context
        try { execSync(`sleep ${(i + 1) * 2}`); } catch {}
      }
    }
  }
  return { ok: false, attempts, error: last };
}

async function auditNode(page, node) {
  // 1. populate KV
  const htmlPath = leanToStaticHtml(node.file);
  if (!fs.existsSync(htmlPath)) {
    return { ok: false, reason: 'no_static_html', katex_count: 0, error_count: 0, error_samples: [] };
  }
  const populated = populateKv(node.file, htmlPath);
  if (!populated.ok) {
    return {
      ok: false,
      // The reason now carries the actual wrangler error. A bare
      // `kv_populate_failed` is what made this class unreadable for three
      // sessions — and it is a HARNESS fault, never a statement about the
      // paper, so it must not be counted as a render failure.
      reason: `kv_populate_failed after ${populated.attempts} attempts: ${populated.error}`,
      harness_fault: true,
      katex_count: 0, error_count: 0, error_samples: [],
    };
  }

  // 2. open modal
  try {
    await page.evaluate((p) => {
      if (typeof openPaper === 'function') openPaper(p);
    }, node.file);
    await new Promise(r => setTimeout(r, 4000));  // fetch + KaTeX auto-render
  } catch (e) {
    return { ok: false, reason: `openPaper_threw: ${e.message}`, katex_count: 0, error_count: 0, error_samples: [] };
  }

  // 3. assertions
  const result = await page.evaluate(() => {
    const modal = document.getElementById('paper-modal');
    const visible = modal && getComputedStyle(modal).display !== 'none';
    const katex_count = document.querySelectorAll('.paper-body .katex').length;
    const errs = document.querySelectorAll('.paper-body .katex-error');
    const error_samples = [];
    errs.forEach((e, i) => { if (i < 5) error_samples.push((e.textContent || '').slice(0, 100)); });
    return { visible, katex_count, error_count: errs.length, error_samples };
  });

  // 4. close modal for next iteration
  await page.evaluate(() => {
    const m = document.getElementById('paper-modal');
    if (m) m.style.display = 'none';
    const body = document.querySelector('.paper-body');
    if (body) body.innerHTML = '';
  });

  const ok = result.visible && result.katex_count > 0 && result.error_count === 0;
  return {
    ok,
    reason: ok ? 'pass' : (!result.visible ? 'modal_invisible' :
                            result.katex_count === 0 ? 'no_katex' : 'katex_errors'),
    katex_count: result.katex_count,
    error_count: result.error_count,
    error_samples: result.error_samples,
  };
}

async function auditPillar(page, pillar) {
  // Pillar pages are full standalone documents — yang-mills, awareness,
  // bootstrap, gup, riemann each use MathJax (CDN-loaded chtml output)
  // rather than KaTeX, so the per-node assertions don't apply directly.
  // Detect either renderer; tolerate longer async load.
  try {
    await page.goto(`${BASE_URL}${pillar.url}`, { waitUntil: 'networkidle2', timeout: 30000 });
    // MathJax loads async from CDN + renders in animation frames; pillar
    // pages also tend to be long (40-100 KB of LaTeX), so wait generously.
    await new Promise(r => setTimeout(r, 10000));
  } catch (e) {
    return { ok: false, reason: `goto_failed: ${e.message}`,
             katex_count: 0, mathjax_count: 0, error_count: 0, error_samples: [] };
  }
  const result = await page.evaluate(() => {
    const katex = document.querySelectorAll('.katex').length;
    const mathjax = document.querySelectorAll(
      'mjx-container, .MathJax, mjx-math'
    ).length;
    // KaTeX surfaces errors as .katex-error spans. MathJax surfaces them
    // via [data-mjx-error] attributes or .mjx-merror elements.
    const katex_err = document.querySelectorAll('.katex-error');
    const mathjax_err = document.querySelectorAll('[data-mjx-error], .mjx-merror');
    const error_samples = [];
    [...katex_err, ...mathjax_err].forEach((e, i) => {
      if (i < 5) error_samples.push((e.textContent || '').slice(0, 100));
    });
    // Heuristic for "page even loaded": did it produce any heading text?
    const has_content = !!document.querySelector('h1, h2');
    return {
      katex_count: katex, mathjax_count: mathjax,
      error_count: katex_err.length + mathjax_err.length,
      error_samples, has_content,
    };
  });
  const math_total = result.katex_count + result.mathjax_count;
  const ok = result.has_content && math_total > 0 && result.error_count === 0;
  let reason = 'pass';
  if (!ok) {
    if (!result.has_content) reason = 'page_empty';
    else if (math_total === 0) reason = 'no_math_rendered';
    else reason = 'math_errors';
  }
  return {
    ok, reason,
    katex_count: result.katex_count,
    mathjax_count: result.mathjax_count,
    error_count: result.error_count,
    error_samples: result.error_samples,
  };
}

(async () => {
  let wranglerProc = null;
  let browser = null;
  let exitCode = 0;
  const t0 = Date.now();

  try {
    const coverage = loadCoverage();
    // Modal-loadable nodes with static HTML (so KV can be populated).
    let nodes = coverage.nodes.filter(
      r => r.surface2.modal_loadable && r.surface2.has_static_html
    );
    if (LIMIT) nodes = nodes.slice(0, LIMIT);
    console.log(`Auditing ${nodes.length} nodes${skipPillars ? '' : ' + ' + PILLARS.length + ' pillars'}.`);
    console.log(`Estimated runtime: ${Math.ceil(nodes.length * 5 / 60)} min.\n`);

    if (!skipServer) {
      console.log('Starting wrangler dev ...');
      wranglerProc = spawn('npx', ['wrangler', 'dev', '--port', '8787'], {
        cwd: DASHBOARD_DIR,
        stdio: ['ignore', 'pipe', 'pipe'],
        detached: false,
      });
      wranglerProc.stderr.on('data', (chunk) => {
        const line = chunk.toString();
        if (line.includes('Error') || line.includes('Ready')) {
          process.stderr.write(`  [wrangler] ${line}`);
        }
      });
      await waitForServer(BASE_URL, 30000);
      console.log('Server ready.\n');
    }

    browser = await puppeteer.launch({
      headless: true,
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage',
             '--disable-gpu', '--use-gl=swiftshader'],
    });
    const page = await browser.newPage();
    await page.setViewport({ width: 1280, height: 900 });

    // Load the dashboard once; subsequent openPaper() calls reuse the page.
    await page.goto(`${BASE_URL}/`, { waitUntil: 'networkidle2', timeout: 60000 });
    await new Promise(r => setTimeout(r, 3000));  // initial JS load

    const files = {};
    let n_pass = 0, n_fail = 0;
    for (let i = 0; i < nodes.length; i++) {
      const node = nodes[i];
      process.stdout.write(`  [${i+1}/${nodes.length}] ${node.id.padEnd(40)}  `);
      const r = await auditNode(page, node);
      files[node.file] = r;
      if (r.ok) {
        n_pass++;
        console.log(`✓ ${r.katex_count} katex`);
      } else {
        n_fail++;
        console.log(`✗ ${r.reason} (katex=${r.katex_count}, err=${r.error_count})`);
      }
    }

    const pillars = {};
    if (!skipPillars) {
      console.log('\n--- Bespoke pillars (MathJax-rendered) ---');
      for (const p of PILLARS) {
        process.stdout.write(`  ${p.name.padEnd(15)}  `);
        const r = await auditPillar(page, p);
        pillars[p.name] = r;
        if (r.ok) {
          n_pass++;
          const renderer = r.mathjax_count > 0 ? `${r.mathjax_count} mj` : `${r.katex_count} katex`;
          console.log(`✓ ${renderer}`);
        } else {
          n_fail++;
          console.log(`✗ ${r.reason} (mj=${r.mathjax_count}, katex=${r.katex_count}, err=${r.error_count})`);
        }
      }
    }

    // s894: the published summary counted NODE AUDITS while `files` is keyed by
    // Lean PATH, and four files carry several dashboard nodes each
    // (WightmanAxioms x7, LatticeGaugeTheory x3, YangMillsClassical x2,
    // YangMillsMassGap x2 = 10 extra rows). So `files[node.file] = r` collapsed
    // ten audits and the s848 run published `225 pass / 250 total` against a
    // record holding 235 files, 210 of them passing: ten phantom passes, and a
    // denominator a reader reads as "250 papers" when 235 distinct papers were
    // seen. Report BOTH, and separate the harness faults from the render
    // verdicts — a paper the harness never managed to load has not failed to
    // render, and lumping the two is what let 21 rows hide two real KaTeX
    // errors for three sessions.
    const fileVals = Object.values(files);
    const filePass = fileVals.filter(r => r.ok).length;
    const harnessFaults = fileVals.filter(r => r.harness_fault).length;
    const pillarVals = Object.values(pillars);
    const pillarPass = pillarVals.filter(r => r.ok).length;
    const out = {
      generated: new Date().toISOString(),
      total_runtime_sec: Math.round((Date.now() - t0) / 1000),
      // Distinct subjects — what a reader means by "papers".
      summary: {
        pass: filePass + pillarPass,
        fail: (fileVals.length - filePass) + (pillarVals.length - pillarPass),
        total: fileVals.length + pillarVals.length,
        distinct_files: fileVals.length,
        render_fail: (fileVals.length - filePass) - harnessFaults,
        harness_faults: harnessFaults,
      },
      // Raw attempt counters, kept so the duplication is visible rather than
      // silently absorbed.
      node_audits: { pass: n_pass, fail: n_fail, total: n_pass + n_fail,
                     duplicate_rows: n_pass + n_fail - (fileVals.length + pillarVals.length) },
      files,
      pillars,
    };
    fs.writeFileSync(OUTPUT_JSON, JSON.stringify(out, null, 2) + '\n');
    console.log(`\n${out.summary.pass}/${out.summary.total} distinct subjects passed `
      + `(${out.summary.render_fail} render failures, ${out.summary.harness_faults} harness faults).`);
    if (out.node_audits.duplicate_rows > 0) {
      console.log(`  note: ${out.node_audits.total} node audits over `
        + `${out.summary.total} distinct subjects — `
        + `${out.node_audits.duplicate_rows} repeat audits of files carrying several dashboard nodes.`);
    }
    console.log(`→ wrote .papers-render-audit.json (${out.total_runtime_sec}s total)`);
    if (n_fail > 0) exitCode = 1;
  } catch (err) {
    console.error(`\nFATAL: ${err.message}`);
    console.error(err.stack);
    exitCode = 2;
  } finally {
    if (browser) await browser.close().catch(() => {});
    if (wranglerProc) {
      console.log('Stopping wrangler dev ...');
      try { process.kill(-wranglerProc.pid, 'SIGTERM'); } catch { wranglerProc.kill('SIGTERM'); }
      await new Promise(r => setTimeout(r, 1000));
      try { process.kill(-wranglerProc.pid, 'SIGKILL'); } catch {}
    }
    process.exit(exitCode);
  }
})();
