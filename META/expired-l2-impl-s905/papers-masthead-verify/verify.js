#!/usr/bin/env node
// Verification for prop-2026-08-19-001 (papers masthead, option B).
// usage: node verify.js --before DIR --after DIR [--tests T1a,T1b,...] [--fixture DIR]
// Every selected test FAILS when the rows it needs are absent -- an empty or
// partial run must never read as a pass.
//
// Thresholds were fixed BEFORE any after-data existed, from the s905
// re-verification's measurements of /awareness at 844x390: base 789,
// option (A) 664, option (B) 534, dateline collapsed 410, disclaimer hidden
// 245. The (B) band [450, 600] therefore separates B from A above it and from
// every hiding variant below it.
const fs = require('fs');
const path = require('path');
const args = process.argv.slice(2);
const flag = (n, d) => { const i = args.indexOf(n); return i !== -1 ? args[i + 1] : d; };
const ALL = ['T1a', 'T1b', 'T1c', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'T8'];
const tests = (flag('--tests', ALL.join(','))).split(',');

function load(dir) {
  const rows = {}; const reports = [];
  if (!dir || !fs.existsSync(dir)) return { rows, reports };
  const walk = (d) => {
    for (const e of fs.readdirSync(d, { withFileTypes: true })) {
      const p = path.join(d, e.name);
      if (e.isDirectory()) walk(p);
      else if (e.name === 'report.json') {
        const r = JSON.parse(fs.readFileSync(p, 'utf8'));
        reports.push(r);
        for (const row of r.results) rows[row.route + '@' + (row.viewport || row.width)] = row;
      }
    }
  };
  walk(dir);
  return { rows, reports };
}
const B = load(flag('--before'));
const A = load(flag('--after'));
const F = load(flag('--fixture'));

const LAND = ['844x390', '740x360', '932x430'];
const ALL_PAPERS = ['/awareness', '/in-verse', '/validation-as-proof', '/chiang-reply', '/cyclic-universe',
  '/compression-intelligence', '/aware-sun', '/proof-indigestion', '/language-of-thought', '/common-model',
  '/objectivity-geometry', '/einselection-coarse-grained', '/extractable-fraction', '/p-vs-np',
  '/yang-mills', '/bootstrap', '/gup', '/riemann', '/signed-riesz'];
// --papers narrows T1b/T1c/T4/T5 to a declared subset (mutant runs); rows
// missing WITHIN the subset still fail.
const PAPERS = flag('--papers') ? flag('--papers').split(',') : ALL_PAPERS;
if (!PAPERS.every((p) => ALL_PAPERS.includes(p))) { console.error('unknown route in --papers'); process.exit(2); }
const H1TITLE = PAPERS.filter((r) => !['/validation-as-proof', '/objectivity-geometry', '/einselection-coarse-grained'].includes(r));
const CTL = ['/awareness', '/in-verse', '/validation-as-proof', '/einselection-coarse-grained', '/yang-mills'];
const CTL_VP = ['390', '1280'];
const ESSAY_VP = [...LAND, '390', '1280'];

let failed = 0;
const out = [];
function check(name, ok, detail) { out.push((ok ? 'PASS ' : 'FAIL ') + name + (detail ? '  -- ' + detail : '')); if (!ok) failed++; }
const need = (set, key, what) => { const r = set.rows[key]; if (!r) throw new Error('missing ' + what + ' row ' + key); return r; };
const fold = (row, key) => { if (!row.paperFold) throw new Error('no paperFold on ' + key); return row.paperFold; };

function run(name, fn) {
  if (!tests.includes(name)) return;
  try { const r = fn(); check(name, r.ok, r.detail); } catch (e) { check(name, false, e.message); }
}

// T1a: option (B) lands /awareness at 844x390 inside the pre-registered band.
run('T1a', () => {
  const k = '/awareness@844x390';
  const f = fold(need(A, k, 'after'), k);
  const ok = f.proseFound && f.proseTopPx >= 450 && f.proseTopPx <= 600;
  return { ok, detail: `${k} after prose top ${f.proseTopPx}px (band 450-600)` };
});
// T1b: no paper row gets worse at any short landscape viewport.
run('T1b', () => {
  const bad = []; let n = 0;
  for (const r of PAPERS) for (const v of LAND) {
    const k = r + '@' + v; const b = fold(need(B, k, 'before'), k); const a = fold(need(A, k, 'after'), k);
    n++; if (!(a.proseTopPx <= b.proseTopPx + 1)) bad.push(`${k} ${b.proseTopPx}->${a.proseTopPx}`);
  }
  return { ok: bad.length === 0, detail: `${n} rows; worse: ${bad.join(', ') || 'none'}` };
});
// T1c: every h1.title paper starts >= 40px sooner at every landscape viewport.
run('T1c', () => {
  const bad = []; let n = 0; const deltas = [];
  for (const r of H1TITLE) for (const v of LAND) {
    const k = r + '@' + v; const b = fold(need(B, k, 'before'), k); const a = fold(need(A, k, 'after'), k);
    n++; deltas.push(b.proseTopPx - a.proseTopPx);
    if (!(b.proseTopPx - a.proseTopPx >= 40)) bad.push(`${k} ${b.proseTopPx}->${a.proseTopPx}`);
  }
  return { ok: bad.length === 0, detail: `${n} rows; min drop ${Math.min(...deltas)}px; short of 40: ${bad.join(', ') || 'none'}` };
});
// T2: nothing moves outside the short-viewport query (portrait 390, desktop 1280).
run('T2', () => {
  const bad = []; let n = 0;
  for (const r of CTL) for (const v of CTL_VP) {
    const k = r + '@' + v; const b = need(B, k, 'before'); const a = need(A, k, 'after');
    const bf = fold(b, k), af = fold(a, k); n++;
    if (bf.proseTopPx !== af.proseTopPx || b.scrollH !== a.scrollH) bad.push(`${k} prose ${bf.proseTopPx}->${af.proseTopPx} scrollH ${b.scrollH}->${a.scrollH}`);
  }
  return { ok: bad.length === 0, detail: `${n} rows; moved: ${bad.join(', ') || 'none'}` };
});
// T3: the essay (shares .eyebrow/h1.title/.byline/.disclaimer) is untouched.
run('T3', () => {
  const bad = []; let n = 0;
  for (const v of ESSAY_VP) {
    const k = '/wheeler-universe@' + v; const b = need(B, k, 'before'); const a = need(A, k, 'after'); n++;
    if (b.scrollH !== a.scrollH) bad.push(`${k} scrollH ${b.scrollH}->${a.scrollH}`);
  }
  return { ok: bad.length === 0, detail: `${n} rows; moved: ${bad.join(', ') || 'none'}` };
});
// T4: the probe itself -- found, ordered, consistent, and right on known cases.
run('T4', () => {
  const bad = []; let n = 0;
  for (const r of PAPERS) for (const v of LAND) {
    const k = r + '@' + v; const f = fold(need(A, k, 'after'), k); n++;
    if (!f.proseFound) bad.push(k + ' prose not found');
    if (!f.titleFound) bad.push(k + ' title not found');
    if (f.titleFound && f.proseFound && !(f.titleBottomPx <= f.proseTopPx)) bad.push(`${k} title ${f.titleBottomPx} > prose ${f.proseTopPx}`);
    if (f.aboveFold !== (f.proseTopPx < f.innerH)) bad.push(`${k} aboveFold ${f.aboveFold} vs ${f.proseTopPx}<${f.innerH}`);
  }
  const aw = fold(need(A, '/awareness@844x390', 'after'), '/awareness@844x390');
  if (aw.aboveFold !== false) bad.push('/awareness@844x390 should be below the fold (prose ' + aw.proseTopPx + ')');
  return { ok: bad.length === 0, detail: `${n} rows; ${bad.join('; ') || 'all consistent'}` };
});
// T5: every paper route is declared; the fold never reaches the gate.
run('T5', () => {
  if (!A.reports.length) throw new Error('no after reports');
  const fails = [].concat(...A.reports.map((r) => (r.gate && r.gate.failures) || []));
  const undeclared = fails.filter((f) => PAPERS.some((p) => f.startsWith(p + '@')) && /not declared/.test(f));
  const foldInGate = fails.filter((f) => /fold/i.test(f));
  const summaries = A.reports.filter((r) => r.paperFold);
  const gatedFlag = summaries.length === A.reports.length && summaries.every((r) => r.paperFold.gated === false);
  const covered = PAPERS.every((p) => LAND.some((v) => A.rows[p + '@' + v]));
  return { ok: covered && undeclared.length === 0 && foldInGate.length === 0 && gatedFlag,
    detail: `covered=${covered} undeclared=${undeclared.length} foldInGate=${foldInGate.length} paperFold.gated=false on ${summaries.length}/${A.reports.length} reports` };
});
// T6: a declared selector that matches nothing is a finding with a null top.
run('T6', () => {
  const bad = []; let n = 0;
  const findings = [].concat(...F.reports.map((r) => (r.paperFold && r.paperFold.findings) || []));
  for (const v of LAND) {
    const k = '/awareness@' + v; const f = fold(need(F, k, 'fixture'), k); n++;
    if (f.proseFound !== false || f.proseTopPx !== null || f.aboveFold !== null) bad.push(`${k} found=${f.proseFound} top=${f.proseTopPx} above=${f.aboveFold}`);
    if (!findings.some((s) => s.startsWith(k + ':') && s.includes('.no-such-abstract'))) bad.push(k + ' no finding');
  }
  return { ok: bad.length === 0, detail: `${n} rows; ${bad.join('; ') || 'null + finding on every row'}` };
});
// T7: the shared 44px satellite bar is untouched.
run('T7', () => {
  const bad = []; let n = 0;
  for (const r of ['/extractable-fraction', '/p-vs-np']) for (const v of LAND) {
    const k = r + '@' + v; const b = need(B, k, 'before'); const a = need(A, k, 'after'); n++;
    if (!(a.chromeFound && a.chromePx === b.chromePx && a.chromePx === 44)) bad.push(`${k} bar ${b.chromePx}->${a.chromePx}`);
  }
  return { ok: bad.length === 0, detail: `${n} rows; ${bad.join(', ') || 'bar 44px before and after'}` };
});

// T8: no paper route that cleared the 11px compact-type floor (the gate's
// tablet-tier fontMin) falls under it after the change.
run('T8', () => {
  const bad = []; let n = 0;
  for (const r of PAPERS) for (const v of LAND) {
    const k = r + '@' + v; const b = need(B, k, 'before'); const a = need(A, k, 'after'); n++;
    const cleared = (m) => m == null || m >= 11;
    if (cleared(b.minFontPx) && !cleared(a.minFontPx)) bad.push(`${k} min font ${b.minFontPx}->${a.minFontPx}`);
  }
  return { ok: bad.length === 0, detail: `${n} rows; newly under 11px: ${bad.join(', ') || 'none'}` };
});

console.log(out.join('\n'));
console.log(failed ? `\n${failed} FAILED` : '\nALL SELECTED TESTS PASSED');
process.exit(failed ? 1 : 0);
