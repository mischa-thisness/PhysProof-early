import assert from 'node:assert/strict';
import vm from 'node:vm';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
// Optional module supports reviewing a prepared patch before a reserved source path is handed off.
const { CLIENT_APP_JS } = await import(process.env.PHYSPROOF_CLIENT_MODULE || '../dashboard/src/html/client-app.js');
import { PHYSICS_METRICS_JS } from '../dashboard/src/html/physics-metrics.js';
import { VALIDATION_REPORT_JS } from '../dashboard/src/html/validation-report.js';
import { ROUTES as ATLAS_ROUTES } from '../dashboard/src/atlas/data/format.js';

const REPO = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

// Execute the shipped functions, including template-literal escaping. The DOM
// and charts are peripheral to these tests; the metric/text logic is real.
function functionSource(name) {
  let start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  if (start < 0) start = CLIENT_APP_JS.indexOf('\nasync function ' + name + '(');
  assert.ok(start >= 0, 'Production function exists: ' + name);
  const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function /);
  return CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next);
}
// A minimal element: innerHTML/textContent/attributes/style, enough for the
// in-place repaint paths. getElementById('pp-hb-pill') is answered from the
// rendered stats row, so the heartbeats repaint key is read from real output.
function fakeElement(id) {
  const attrs = {};
  return {
    id, innerHTML: '', textContent: '', style: {}, classList: {
      _s: new Set(), add(c) { this._s.add(c); }, contains(c) { return this._s.has(c); },
      toggle(c, force) {
        const on = arguments.length > 1 ? Boolean(force) : !this._s.has(c);
        if (on) this._s.add(c); else this._s.delete(c);
        return on;
      },
    },
    getAttribute: k => (k in attrs ? attrs[k] : null), setAttribute(k, v) { attrs[k] = String(v); }, hasAttribute: k => k in attrs,
    addEventListener() {}, contains: () => false, querySelectorAll: () => [],
  };
}
function harness(rows, stats = {}, db = {}, opts = {}) {
  const elements = new Map(['stats-inline', 'validation-modal', 'validation-modal-body', 'last-activity-modal-body', 'ev-result-count', 'ev-plot', 'ev-list', 'ev-inspector'].map(id => [id, fakeElement(id)]));
  const timers = [];
  const document = {
    getElementById(id) {
      if (id === 'pp-hb-pill') {
        const m = elements.get('stats-inline').innerHTML.match(/id="pp-hb-pill" data-hb-key="([^"]*)"/);
        if (!m) return null;
        const el = fakeElement(id); el.setAttribute('data-hb-key', m[1].replaceAll('&quot;', '"').replaceAll('&amp;', '&')); return el;
      }
      return elements.get(id) || null;
    },
    querySelector: sel => (opts.querySelector ? opts.querySelector(sel) : null),
    querySelectorAll: sel => (opts.querySelectorAll ? opts.querySelectorAll(sel) : []),
    activeElement: null, hidden: false,
  };
  const context = vm.createContext({
    appData: { state: { sorry_db: { stats: {}, ...db } }, sessions: [] },
    intelData: { experiment_benchmark: { experiments: rows, stats } },
    NODES: [], refData: null, narrativeData: null, heartbeatsData: null, isSessionLive: false,
    _intelDataPromise: null, _intelRequestId: 0, currentView: 'live', Date, Promise, console, AbortController, clearTimeout,
    heartbeatsPromise: null, heartbeatsRetryAt: 0,
    setTimeout: (fn, ms) => { timers.push({ fn, ms }); return timers.length; },
    document, window: {},
    esc: x => String(x).replaceAll('&', '&amp;').replaceAll('"', '&quot;').replaceAll('<', '&lt;'),
    ensureReportModal() {}, relTime: x => x, absTime: x => 'abs:' + x, openModal() {},
    ppHardChipTitle: () => '', ppHardChipInner: () => '', recentProofTrend: () => ({}),
    validationPapers: () => [], validationPaperLinksHtml: () => '',
    vzMicroColsSvg: () => '', vzPrecisionLadderSvg: () => '', vzDecadeColsSvg: () => '',
    vzExperimentRowHtml: () => '', vzBandDotSvg: () => '', vzParseBandStr: () => null,
    _mergeIntelTrustIntoNodes() {}, _mergeIntelFrontierIntoNodes() {}, refreshHardNowChip() { context.chipRefreshes = (context.chipRefreshes || 0) + 1; },
    initSpinner() { context.spinnerStarts = (context.spinnerStarts || 0) + 1; },
    // The separate progress rendering/browser suites cover its async evidence
    // lifecycle; this harness isolates the existing header metric semantics.
    renderProgressSummary: () => '', initProgressView() {},
    // Likewise the roadmap link beside it (tests/roadmap-rendering.js).
    renderRoadmapSummary: () => '', rmInstallStyles() {}, rmBindEvents() {},
    ...(opts.context || {}),
  });
  vm.runInContext(VALIDATION_REPORT_JS, context);
  vm.runInContext(PHYSICS_METRICS_JS, context);
  const names = ['refreshLiveActivity', 'renderDerivedModal', 'experimentFlagInfo', 'experimentVerdicts', 'experimentFlagSummary', 'renderStats', 'renderValidationModal',
    'ppAgeBandColor', 'ppHbStamp', 'ppHbNewer', 'ppHeartbeatsSummary', 'refreshHeartbeatsPill', 'ppRerenderStatsRow',
    'loadIntelData', '_intelRetryOnce', 'updateRelativeTimes', 'ppLiveRecent',
    'renderMetricReport', 'showStatTip', ...(opts.functions || [])];
  for (const name of names) {
    if (CLIENT_APP_JS.includes('\nfunction ' + name + '(')) vm.runInContext(functionSource(name), context);
  }
  return { context, elements, timers, render(name, id) { vm.runInContext(name + '()', context); return elements.get(id).innerHTML; } };
}
const row = (name, source_path) => ({ name, source_path, pass: false, domain: 'other' });
const co = row('co_vibrational_spacing_ratio', 'PhysProof/Validation/COVibrationTest.lean');
const li = row('bbn_lithium7_observed', 'PhysProof/Validation/CosmologyGravity/BBNDeuteriumTest.lean');
const hogan = row('hogan_holographic_noise_prediction', 'PhysProof/Validation/DigitalTest.lean');
const mutants = [row('z_mass_mutant_rejected', 'PhysProof/Validation/MutationTest.lean'), row('alpha_inverse_mutant_rejected', 'PhysProof/Validation/MutationTest.lean')];
let failures = 0;
const pending = [];
function test(name, run) {
  try {
    const out = run();
    if (out && typeof out.then === 'function') {
      pending.push(out.then(() => console.log('PASS ' + name), error => { failures++; console.error('FAIL ' + name + ': ' + error.message.split('\n')[0]); }));
      return;
    }
    console.log('PASS ' + name);
  } catch (error) { failures++; console.error('FAIL ' + name + ': ' + error.message.split('\n')[0]); }
}
const iso = minutesAgo => new Date(Date.now() - minutesAgo * 60000).toISOString();
const tick = () => new Promise(resolve => setImmediate(resolve));

test('header accounts for every failing row by its actual provenance', () => {
  const h = harness([co, li, hogan, ...mutants], { total_experiments: 5, pass_count: 0, fail_count: 5 });
  const text = h.render('renderStats', 'stats-inline');
  assert.match(text, /5 flagged/);
  assert.match(text, /2 negative controls/);
  assert.match(text, /1 model mismatch/);
  assert.match(text, /1 refuted prediction/);
  assert.match(text, /1 open tension/);
});
test('each flagged card explains its own source and unknown rows stay unclassified', () => {
  for (const [r, expected] of [[co, /anharmonic/], [hogan, /Holometer/], [li, /primordial lithium/], [mutants[0], /deliberately wrong/]]) {
    const h = harness([r]); h.render('renderValidationModal', 'validation-modal-body');
    const text = h.elements.get('ev-inspector').innerHTML;
    assert.match(text, expected);
    if (r !== li) assert.doesNotMatch(text, /primordial lithium/);
  }
  const h = harness([row('new_mutant_like_name', 'PhysProof/Validation/NewTest.lean')]);
  h.render('renderValidationModal', 'validation-modal-body');
  const text = h.elements.get('ev-inspector').innerHTML;
  assert.match(text, /flagged comparison/);
  assert.doesNotMatch(text, /falsifier fired|primordial lithium|deliberately wrong/);
});
test('missing verdict metadata does not turn unscored rows into failures', () => {
  const h = harness([{ name: 'unscored', domain: 'other' }, co], { total_experiments: 2 });
  const text = h.render('renderStats', 'stats-inline');
  assert.match(text, /1 flagged/);
  assert.match(text, /1 unscored/);
  assert.doesNotMatch(text, /2 flagged|negative controls/);
});
test('zero failures remain zero when the corpus includes an unscored row', () => {
  const h = harness([{ name: 'unscored' }], { total_experiments: 1, pass_count: 0, fail_count: 0 });
  assert.doesNotMatch(h.render('renderStats', 'stats-inline'), /1 flagged/);
});
test('session odometer is distinct from journal count and survives omitted journals', () => {
  const h = harness([], {}, { session: 910 });
  const text = h.render('renderStats', 'stats-inline');
  assert.match(text, /latest session #910/);
  assert.doesNotMatch(text, /910 work sessions|honest proofs\/session/);
});
test('activity events cannot make old metric data look freshly synchronized', () => {
  const h = harness([], {});
  h.context.appData.lastSync = '2026-09-19T00:00:00Z';
  h.context.appData.lastActivity = '2026-09-22T00:00:00Z';
  const text = h.render('renderStats', 'stats-inline');
  assert.match(text, /⧖ <span data-reltime="2026-09-19T00:00:00Z" data-age-band="1"[^>]*>2026-09-19T00:00:00Z<\/span>/);
  assert.doesNotMatch(text, /2026-09-22/);
});

// ── s920 header freshness ──
test('C3: the sync age is a ticking span coloured by the staleness band', () => {
  for (const [mins, colour] of [[5, null], [45, 'var(--amber)'], [400, 'var(--red)']]) {
    const h = harness([], {});
    h.context.appData.lastSync = iso(mins);
    const text = h.render('renderStats', 'stats-inline');
    const span = text.match(/<span data-reltime="[^"]+" data-age-band="1"([^>]*)>/);
    assert.ok(span, 'age span present at ' + mins + ' min');
    if (colour) assert.ok(span[1].includes('color:' + colour), mins + ' min is ' + colour);
    else assert.equal(span[1], '', 'a fresh sync is not coloured');
  }
});
test('C3: updateRelativeTimes rewrites ages and toggles live navigation activity', () => {
  const now = Date.now();
  const ages = [fakeElement('a')];
  ages[0].setAttribute('data-reltime', iso(400)); ages[0].setAttribute('data-age-band', '1');
  const liveLink = fakeElement('live-nav');
  const h = harness([], {}, {}, {
    context: { Date: class extends Date { static now() { return now; } } },
    querySelectorAll: sel => (sel === '[data-reltime]' ? ages : []),
    querySelector: sel => (sel === '#header [data-nav="live"]' ? liveLink : null),
  });
  h.context.appData.lastActivity = iso(0.5);
  vm.runInContext('updateRelativeTimes()', h.context);
  assert.equal(ages[0].textContent, ages[0].getAttribute('data-reltime'), 'text recomputed from the ISO attribute');
  assert.equal(ages[0].style.color, 'var(--red)');
  assert.equal(liveLink.classList.contains('is-live'), true, 'recent activity lights the live navigation link');
  assert.equal(h.context.isSessionLive, true, 'shared activity state follows the recent event');
  assert.equal(liveLink.style.animationDelay, '-' + (now % 12000) + 'ms', 'live navigation preserves animation phase');
  h.context.appData.lastActivity = iso(10);
  vm.runInContext('updateRelativeTimes()', h.context);
  assert.equal(liveLink.classList.contains('is-live'), false, 'the live navigation link goes quiet after 2 min');
  assert.equal(h.context.isSessionLive, false);
});
test('C4: the sync pill title names the published revision and dirty flag', () => {
  const h = harness([], {}, { publish: { tree_dirty: true, git_hash_full: '50f5f1589674f48ff9809d2718bbdab00e9d2a68' } });
  h.context.appData.lastSync = iso(3);
  h.context.appData.state.git_hash = '50f5f1589';
  const text = h.render('renderStats', 'stats-inline');
  // tree_dirty alone was measured over PhysProof/ and is worded as measured.
  assert.match(text, /title="Last state synchronization\. It carried the tree at commit 50f5f1589, with uncommitted changes under PhysProof\/\. /);
  // source_dirty (2026-10-11) covers PhysProof.lean too and wins when present.
  const h2 = harness([], {}, { publish: { tree_dirty: false, source_dirty: true, git_hash_full: '50f5f1589674f48ff9809d2718bbdab00e9d2a68' } });
  h2.context.appData.lastSync = iso(3);
  h2.context.appData.state.git_hash = '50f5f1589';
  assert.match(h2.render('renderStats', 'stats-inline'), /It carried the tree at commit 50f5f1589, with uncommitted changes under PhysProof\/ or to PhysProof\.lean\. /);
});
test('C4: the last-sync report bands on the data sync, never on telemetry', () => {
  const h = harness([], {}, { publish: { tree_dirty: false, seat: 'seat-a' } });
  h.context.appData.lastSync = iso(400);
  h.context.appData.lastActivity = iso(0.2);
  h.context.appData.state.git_hash = 'abcdef123';
  vm.runInContext("showStatTip('last-activity')", h.context);
  const body = h.elements.get('last-activity-modal-body').innerHTML;
  assert.match(body, /Last Data Sync/);
  assert.match(body, /mreport-glance-val" style="color:var\(--red\)">[^<]+<\/div><div class="mreport-glance-label">Last data sync<\/div><div class="mreport-glance-sub">stale/);
  assert.match(body, /Last telemetry/);
  assert.match(body, /<code>abcdef123<\/code>/);
  assert.match(body, /no uncommitted changes under PhysProof\/ &middot; seat-a/, 'a tree_dirty-only publish is worded as measured');
  assert.doesNotMatch(body, /max\(state\.synced_at, state\.lastActivity\)/, 'the old max() formula is gone');
  assert.match(body, /stamped by the worker/);
});
test('C1: intel landing after the first state render repaints the stats row', async () => {
  const h = harness([], {}, { done: 650, open: 7 }, { context: { intelData: null } });
  const tracked = h.render('renderStats', 'stats-inline');
  assert.match(tracked, /closed <span[^>]*>\(tracked\)/);
  h.context.fetch = async () => ({ ok: true, json: async () => ({ trust_weighted: { raw_headline_done: 650, trust_weighted_done: 599.8, trust_ratio: 0.92 } }) });
  h.context.pkTrustBar = () => '';
  await vm.runInContext('loadIntelData()', h.context);
  const repainted = h.elements.get('stats-inline').innerHTML;
  assert.match(repainted, /599\.8/, 'the trust-weighted headline replaces the fallback without a navigation');
  assert.match(repainted, /\(trust-weighted\)/);
  assert.equal(h.context.chipRefreshes || 0, 0, 'renderStats rebuilds the chip itself');
});
test('C1: an open phone "more" panel stays open across the repaint', async () => {
  const extra = fakeElement('extra'); const btn = fakeElement('stats-toggle-btn');
  const h = harness([], {}, {}, { context: { intelData: null }, querySelector: sel => (sel === '.pp-stats-extra.expanded' || sel === '.pp-stats-extra' ? extra : null) });
  h.elements.set('stats-toggle-btn', btn);
  h.render('renderStats', 'stats-inline');
  h.context.fetch = async () => ({ ok: true, json: async () => ({ effort: { counts: { total_attackable: 2, total_open: 7, yellow: 2 } } }) });
  await vm.runInContext('loadIntelData()', h.context);
  assert.ok(extra.classList.contains('expanded'));
  assert.equal(btn.textContent, 'Close stats');
  assert.match(h.elements.get('stats-inline').innerHTML, />2<span[^>]*>\/<\/span>7</, 'the work reads the measured 2/7');
});
test('C2: a failed intel fetch is retried once after 5 s, then not again', async () => {
  const h = harness([], {}, {}, { context: { intelData: null } });
  h.render('renderStats', 'stats-inline');
  let calls = 0;
  h.context.fetch = async () => { calls++; throw new Error('offline'); };
  await vm.runInContext('loadIntelData()', h.context);
  assert.equal(h.timers.length, 1); assert.equal(h.timers[0].ms, 5000);
  h.timers[0].fn(); await tick(); await tick();
  assert.equal(calls, 2, 'the retry fetched');
  assert.equal(h.timers.length, 1, 'a failed retry does not schedule another');
  h.context.fetch = async () => { calls++; return { ok: true, json: async () => ({ literature: { total_distinct: 471 } }) }; };
  await vm.runInContext('loadIntelData(true)', h.context);
  assert.match(h.elements.get('stats-inline').innerHTML, />471</);
  h.context.fetch = async () => { calls++; return { ok: true, json: async () => ({}) }; };
  await vm.runInContext('loadIntelData(true)', h.context);
  assert.equal(h.timers.length, 2, 'success re-arms one retry for the next empty or failed load');
});
test('C5: a session_start event raises the odometer, within a ghost cap', () => {
  const h = harness([], {}, { session: 920 });
  h.context.appData.events = [
    { type: 'session_start', target: 'session_921' },
    { type: 'session_start', target: 'session_260422' },
    { type: 'session_start', target: '923' },
    { type: 'proved', target: 'session_922' },
  ];
  const text = h.render('renderStats', 'stats-inline');
  assert.match(text, /latest session #921/);
  h.context.appData.events.push({ type: 'session_start', target: '922' });
  assert.match(h.render('renderStats', 'stats-inline'), /latest session #922/, 'cap is max(journal, pushed) + 2');
});
test('C8: the heartbeats pill shows the newer of its summaries, and repaints when a newer one arrives', () => {
  const older = { count: 687, svg_count: 160, latest_label: '688', generated: '2026-10-07T00:32:13+00:00' };
  const newer = { count: 688, svg_count: 161, latest_label: '689', generated: '2026-10-07T01:40:00+00:00' };
  const olderPayload = { count: 687, latest_label: '688', generated: older.generated, entries: [{ svg: '<svg/>' }] };
  // A heartbeats payload this tab loaded earlier must not override newer intel
  // (intel carries the worker's W2 heartbeats-summary overlay).
  const h = harness([], {}, {}, { context: { intelData: { heartbeats_summary: newer }, heartbeatsData: olderPayload } });
  assert.match(h.render('renderStats', 'stats-inline'), /title="688 hourly written reflections \(161 with original SVG art\)/, 'an older loaded payload does not override newer intel');
  const h2 = harness([], {}, {}, { context: { intelData: { heartbeats_summary: older } } });
  const before = h2.render('renderStats', 'stats-inline');
  assert.match(before, /title="687 hourly written reflections/);
  vm.runInContext('refreshHeartbeatsPill()', h2.context);
  assert.equal(h2.elements.get('stats-inline').innerHTML, before, 'nothing newer: no re-render');
  h2.elements.get('stats-inline').innerHTML = before + ' ';
  vm.runInContext('refreshHeartbeatsPill()', h2.context);
  assert.equal(h2.elements.get('stats-inline').innerHTML, before + ' ', 'an unchanged summary does not re-render');
  h2.context.heartbeatsData = { count: 689, latest_label: '690', generated: '2026-10-07T02:00:00+00:00', entries: [{ svg: '<svg/>' }, { svg: '  ' }] };
  vm.runInContext('refreshHeartbeatsPill()', h2.context);
  assert.match(h2.elements.get('stats-inline').innerHTML, /title="689 hourly written reflections \(1 with original SVG art\)/, 'a loaded payload newer than intel wins');
});
test('C8: a successful heartbeats fetch repaints the header pill', async () => {
  const older = { count: 687, svg_count: 160, latest_label: '688', generated: '2026-10-07T00:32:13+00:00' };
  const h = harness([], {}, {}, { context: { intelData: { heartbeats_summary: older }, heartbeatsLoading: false, heartbeatsFetchedAt: 0, HEARTBEATS_TTL_MS: 60000 },
    functions: ['fetchHeartbeats'] });
  h.render('renderStats', 'stats-inline');
  h.context.fetch = async () => ({ ok: true, json: async () => ({ count: 690, latest_label: '691', generated: '2026-10-07T03:00:00+00:00', entries: [{ svg: '' }] }) });
  let cbCount = null;
  vm.runInContext('fetchHeartbeats', h.context)(d => { cbCount = d.count; });
  await tick(); await tick(); await tick();
  assert.equal(cbCount, 690);
  assert.match(h.elements.get('stats-inline').innerHTML, /title="690 hourly written reflections/);
});
test('C9: plain-lang reads the published aggregate first, and labels the browser fallback', () => {
  const refData = { files: { a: { plain: { confidence: 10 } } } };
  const h = harness([], {}, {}, { context: { refData, intelData: { plg_summary: { mean: 79.101, n: 583, n_ref: 427, n_narr: 0, n_hb: 156, generated: 'x' } } } });
  const text = h.render('renderStats', 'stats-inline');
  assert.match(text, /title="Mean self-rated fidelity of 583 plain-language analogies across the dashboard \(90/);
  assert.match(text, />79<span[^>]*>\/100/);
  const fb = harness([], {}, {}, { context: { refData, intelData: {} } }).render('renderStats', 'stats-inline');
  assert.match(fb, /of 1 plain-language analogies across the dashboard \(computed in this browser from the glosses loaded so far\)/);
  assert.match(fb, />10<span[^>]*>\/100/);
});
test('C11: the rigor title gives the inputs age, not the aggregation time', () => {
  const rigor = { detector_count: 9, actionable: 35, by_severity: {}, generated: 'SUMMED', inputs: { oldest_generated: '2026-07-30T01:22:20Z', stale_detectors: ['a', 'b', 'c'] } };
  const text = harness([], {}, {}, { context: { intelData: { rigor_suite: rigor } } }).render('renderStats', 'stats-inline');
  assert.match(text, /Oldest detector report: 2026-07-30T01:22:20Z; 3 of 9 reports flagged stale against the current Lean tree\./);
  assert.doesNotMatch(text, /SUMMED/);
  const none = harness([], {}, {}, { context: { intelData: { rigor_suite: { ...rigor, inputs: undefined } } } }).render('renderStats', 'stats-inline');
  assert.match(none, /Report ages were not published with this aggregate\./);
});
test('C12: bundled checks disclose their implemented scope and separate ledger', () => {
  const h = harness([], {}, {}, { context: {
    FORMAL_BOUNDS: [{ bound: { type: 'lower', value: 1 }, dataset: 'd', matchSymbols: ['x'] }],
    PHYS_DATASETS: { d: { entries: [{ symbol: 'x', value: 2, uncertainty: 0.1 }] } },
    checkBound: () => ({ status: 'pass' }), intelData: null,
  } });
  assert.match(h.render('renderStats', 'stats-inline'), /1\/1 bundled comparisons return pass under their implemented rules; unsupported types are unevaluated \(separate from the Lean benchmark rows\)/);
});
test('C13: the closed pill says when the census was not current', () => {
  const tw = { raw_headline_done: 650, trust_weighted_done: 599.8, trust_ratio: 0.92 };
  const stale = harness([], {}, {}, { context: { pkTrustBar: () => '', intelData: { trust_weighted: { ...tw, census_current: false, census_generated: '2026-10-07T00:16:14Z' } } } }).render('renderStats', 'stats-inline');
  assert.match(stale, /\(census stale\)/);
  assert.match(stale, /census generated 2026-10-07T00:16:14Z/);
  const current = harness([], {}, {}, { context: { pkTrustBar: () => '', intelData: { trust_weighted: { ...tw, census_current: true } } } }).render('renderStats', 'stats-inline');
  assert.doesNotMatch(current, /census stale/);
});
test('R9 interim: the blocked pill says what it counts, not graph state', () => {
  const text = harness([], {}, { stats: { blocked: 2 } }).render('renderStats', 'stats-inline');
  assert.match(text, /title="Open sorrys marked blocked in \.sorry-db: a status set by hand/);
  assert.doesNotMatch(text, /blocked by an unproved dependency inside this repo/);
  assert.ok(!CLIENT_APP_JS.includes('flips this sorry&apos;s status to <code>ready</code>'), 'the false reclassify claim is gone from the modal');
});

// ── s920 fix pass (review-client.md findings 3, 4, 5, 7) ──
test('C4: with no data sync on record the report says "never synced", not "fresh"', () => {
  for (const [lastSync, sub] of [[undefined, 'never synced'], ['not-a-date', 'unreadable sync stamp']]) {
    const h = harness([], {});
    h.context.appData.lastSync = lastSync;
    h.context.appData.lastActivity = iso(0.2);
    vm.runInContext("showStatTip('last-activity')", h.context);
    const body = h.elements.get('last-activity-modal-body').innerHTML;
    const glance = body.match(/<div class="mreport-glance-label">Last data sync<\/div><div class="mreport-glance-sub">([^<]*)</);
    assert.ok(glance, 'the Last data sync glance is rendered');
    assert.equal(glance[1], sub, String(lastSync) + ' reads ' + sub);
  }
});
test('C8: a payload with a newer stamp but fewer heartbeats does not roll the pill back', () => {
  // sync-heartbeats.sh re-extracts (generated = now) before every POST, so a
  // checkout that is behind sends a newer stamp with a lower count.
  const intel = { count: 688, svg_count: 161, latest_label: '689', generated: '2026-10-07T01:40:00+00:00' };
  const behind = { count: 687, latest_label: '688', generated: '2026-10-07T03:00:00+00:00', entries: [{ svg: '<svg/>' }] };
  const h = harness([], {}, {}, { context: { intelData: { heartbeats_summary: intel }, heartbeatsData: behind } });
  assert.match(h.render('renderStats', 'stats-inline'), /title="688 hourly written reflections \(161 with original SVG art\)/);
  // Equal counts: the newer stamp breaks the tie (an SVG added to an entry).
  const sameCount = { count: 688, latest_label: '689', generated: '2026-10-07T03:00:00+00:00', entries: [{ svg: '<svg/>' }, { svg: '<svg/>' }] };
  const h2 = harness([], {}, {}, { context: { intelData: { heartbeats_summary: intel }, heartbeatsData: sameCount } });
  assert.match(h2.render('renderStats', 'stats-inline'), /title="688 hourly written reflections \(2 with original SVG art\)/);
});
test('C2: the boot idle callback that loads intel has a timeout of at most 1.5 s', () => {
  const start = CLIENT_APP_JS.indexOf('\n// Fetch data and render\nfetchData();');
  const end = CLIENT_APP_JS.indexOf('\n// Update self-referential footer', start);
  assert.ok(start >= 0 && end > start, 'boot block located');
  const boot = CLIENT_APP_JS.slice(start, end);
  const run = win => {
    const rec = { idle: null, timeouts: [], intel: 0 };
    const ctx = vm.createContext({ window: win(rec), fetchData() {}, loadClaudeMd() {}, loadClaudeNatureMeta() {},
      loadIntelData() { rec.intel++; }, setTimeout: (fn, ms) => { rec.timeouts.push(ms); fn(); } });
    vm.runInContext(boot, ctx);
    return rec;
  };
  const idle = run(rec => ({ requestIdleCallback(fn, opts) { rec.idle = { fn, opts }; } }));
  assert.ok(idle.idle, 'the boot path schedules intel on idle');
  assert.ok(idle.idle.opts && typeof idle.idle.opts.timeout === 'number' && idle.idle.opts.timeout <= 1500,
    'requestIdleCallback is given a timeout <= 1500 ms (got ' + JSON.stringify(idle.idle.opts) + ')');
  idle.idle.fn();
  assert.equal(idle.intel, 1, 'the idle callback loads intel');
  const noIdle = run(() => ({}));
  assert.deepEqual(noIdle.timeouts, [1200], 'without requestIdleCallback the fallback timer loads intel');
  assert.equal(noIdle.intel, 1);
});
function fetchDataHarness(app, newData) {
  const calls = { relTimes: 0, poLoad: [], intel: [], stats: 0, timers: [], urls: [], staleNotice: null };
  const context = vm.createContext({
    window: { _stateHydrated: true, _fetchInFlight: false, _svgPopupWired: true },
    appData: app, currentView: 'graph', selectedNode: null, console, Promise, Date,
    fetch: async url => { calls.urls.push(url); return { ok: true, json: async () => newData }; },
    document: { querySelector: () => null, querySelectorAll: () => [], getElementById: () => null,
      createElement: () => fakeElement('x'), addEventListener() {} },
    // The 1000 ms timer is fetchData's retry wait: run it so an error in the
    // path under test surfaces as a stale-data notice instead of hanging.
    setTimeout: (fn, ms) => { calls.timers.push(ms); if (ms === 1000) fn(); return calls.timers.length; },
    _clearStaleDataNotice() {}, _schedulePanelData() {}, loadPanelData() {}, _showStaleDataNotice(e) { calls.staleNotice = e; },
    refreshTelemetry() {}, updateGaugeAgeLabels() {}, updateRelativeTimes() { calls.relTimes++; }, scEnsureContinuity() {},
    loadIntelData: force => { calls.intel.push(force); return Promise.resolve(); },
    poLoad: force => { calls.poLoad.push(force); },
    syncAPP() {}, buildNodes() {}, _tryOpenNodeFromHash() {}, renderHeader() {}, renderStats() { calls.stats++; },
    _svgGraphActive: () => false, renderCurrentView() {}, updateToggleIcon() {}, renderLazyJournalContent() {},
  });
  vm.runInContext(functionSource('fetchData'), context);
  return { context, calls };
}
const cachedApp = lastSync => ({ state: { sorry_db: {} }, lastSync, sessionsSig: 'sig', sessions: [], history: [{}],
  events: [{ type: 'note', timestamp: '2026-10-07T00:00:00Z' }], lastActivity: 'A0' });
test('C3: an idle lite poll keeps the header ages ticking (updateRelativeTimes in the early return)', async () => {
  const { context, calls } = fetchDataHarness(cachedApp('S1'),
    { lite: true, lastSync: 'S1', sessionsSig: 'sig', events: [{ type: 'note', timestamp: '2026-10-07T00:00:00Z' }], lastActivity: 'A1' });
  await vm.runInContext('fetchData()', context);
  assert.equal(calls.staleNotice, null, 'no error path: ' + (calls.staleNotice && calls.staleNotice.message));
  assert.match(calls.urls[0], /&lite=1/, 'the poll ran lite');
  assert.equal(calls.stats, 0, 'an idle tick takes the early return (no stats re-render)');
  assert.equal(context.appData.lastActivity, 'A1');
  assert.equal(calls.relTimes, 1, 'the early return recomputes the relative times');
  assert.deepEqual(calls.poLoad, [], 'no Progress refetch without a new sync');
});
test('C6 (i): a lite poll that sees a new sync refetches the Progress report', async () => {
  const { context, calls } = fetchDataHarness(cachedApp('S1'),
    { lite: true, lastSync: 'S2', sessionsSig: 'sig', events: [{ type: 'note', timestamp: '2026-10-07T00:00:00Z' }], lastActivity: 'A1' });
  await vm.runInContext('fetchData()', context);
  assert.equal(calls.staleNotice, null, 'no error path: ' + (calls.staleNotice && calls.staleNotice.message));
  assert.deepEqual(calls.poLoad, [true], 'poLoad(true) once on the new sync');
  assert.deepEqual(calls.intel, [true], 'and the intel force-refetch beside it');
  assert.ok(calls.timers.includes(80), 'the full state refetch is scheduled');
});

// L2: the deploy gate for header freshness (scripts/deploy-dashboard.sh). The
// Layer 5 block is extracted between its markers and run under bash with a
// stub checker, so the verdict wiring is exercised, not just read.
const DEPLOY = fs.readFileSync(path.join(REPO, 'scripts/deploy-dashboard.sh'), 'utf8');
test('L2: Layer 4 probes the header routes as non-empty JSON objects', () => {
  const list = DEPLOY.match(/for spec in ((?:"[^"]+"\s*(?:\\\n\s*)?)+); do/);
  assert.ok(list, 'Layer 4 probe list located');
  const specs = [...list[1].matchAll(/"([^"]+)"/g)].map(m => m[1]);
  for (const spec of ['/api/state?include=:json', '/api/heartbeats:json', '/heartbeats.xml:xml', ATLAS_ROUTES.manifest + ':json',
    '/api/intelligence:jsonobj', '/api/progress:jsonobj', '/api/roadmap:jsonobj', '/api/session-continuity:jsonobj', '/api/universe-metrics:jsonobj']) {
    assert.ok(specs.includes(spec), 'probe list carries ' + spec);
  }
  const pred = DEPLOY.match(/jsonobj\) python3 -c "([^"]+)"/);
  assert.ok(pred, 'jsonobj predicate located');
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'hs-jsonobj-'));
  try {
    for (const [text, rc] of [['{}', 1], ['{"a":1}', 0], ['[]', 1], ['[1]', 1], ['junk', 1], ['null', 1]]) {
      const f = path.join(dir, 'body'); fs.writeFileSync(f, text);
      assert.equal(spawnSync('python3', ['-c', pred[1], f]).status, rc, 'jsonobj on ' + text);
    }
  } finally { fs.rmSync(dir, { recursive: true, force: true }); }
});
test('L2: Layer 5 sits after Layer 4 and before the verdict, and only exit 0 keeps the deploy verified', () => {
  const begin = DEPLOY.indexOf('# BEGIN HEADER FRESHNESS GATE'), end = DEPLOY.indexOf('# END HEADER FRESHNESS GATE');
  assert.ok(begin > DEPLOY.indexOf('PROBE_COUNT=0') && end > begin, 'gate block after Layer 4');
  const verdict = DEPLOY.indexOf('# ── Final verdict');
  assert.ok(verdict > end && /if \[ "\$PROD_OK" = true \]/.test(DEPLOY.slice(verdict)), 'the verdict after the gate reads PROD_OK');
  const block = DEPLOY.slice(begin, end);
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'hs-layer5-'));
  try {
    const proj = path.join(tmp, 'proj'); fs.mkdirSync(path.join(proj, 'scripts'), { recursive: true });
    const tmpdir = path.join(tmp, 'tmp'); fs.mkdirSync(tmpdir);
    const wrapper = path.join(tmp, 'gate.sh');
    fs.writeFileSync(wrapper, 'set -euo pipefail\nPROJECT_DIR="$1"; DOMAIN=example.test; PROD_OK=true\n' + block + '\necho "PROD_OK=$PROD_OK"\n');
    const stub = path.join(proj, 'scripts/check-dashboard-freshness.py');
    const stubOut = path.join(tmp, 'stub.json');
    const stubSrc = 'import json, os, shutil, sys\ncp = shutil.which("cp")\n'
      + 'json.dump({"argv": sys.argv[1:], "cp_real": os.path.realpath(cp) if cp else None}, open(os.environ["STUB_OUT"], "w"))\n'
      + 'sys.exit(int(os.environ.get("FAKE_RC", "0")))\n';
    const realCp = spawnSync('bash', ['-c', 'command -v cp'], { encoding: 'utf8' }).stdout.trim();
    const py = spawnSync('bash', ['-c', 'command -v python3'], { encoding: 'utf8' }).stdout.trim();
    const basePath = [path.dirname(py), '/usr/bin', '/bin'].join(':');
    const run = (rc, extraPath = '') => {
      fs.rmSync(stubOut, { force: true });
      const r = spawnSync('bash', [wrapper, proj], { encoding: 'utf8',
        env: { PATH: (extraPath ? extraPath + ':' : '') + basePath, TMPDIR: tmpdir, STUB_OUT: stubOut, FAKE_RC: String(rc), HOME: tmp } });
      assert.equal(r.status, 0, 'the gate block never aborts the script: ' + r.stderr);
      assert.deepEqual(fs.readdirSync(tmpdir), [], 'the cp probe directory is removed');
      return { prodOk: /PROD_OK=true\s*$/.test(r.stdout), out: r.stdout, stub: fs.existsSync(stubOut) ? JSON.parse(fs.readFileSync(stubOut, 'utf8')) : null };
    };
    // Missing checker: unverified, never a pass.
    let r = run(0);
    assert.equal(r.prodOk, false, 'a missing checker fails the verdict'); assert.equal(r.stub, null);
    fs.writeFileSync(stub, stubSrc);
    r = run(0);
    assert.equal(r.prodOk, true, 'exit 0 keeps the deploy verified');
    assert.deepEqual(r.stub.argv, ['--tier', 'full', '--url', 'https://example.test', '--root', proj, '--json', path.join(proj, '.dashboard-freshness.json')]);
    for (const rc of [1, 2, 3, 7]) assert.equal(run(rc).prodOk, false, 'exit ' + rc + ' fails the verdict');
    assert.equal(fs.realpathSync(r.stub.cp_real), fs.realpathSync(realCp), 'a GNU cp seat runs the check with its own cp');
    assert.doesNotMatch(r.out, /no --reflink|no GNU --reflink/);
    // A seat whose cp rejects --reflink (BSD cp): with gcp installed the check
    // runs with gcp as cp; without it the cause is named. The verdict is unchanged.
    const bsd = path.join(tmp, 'bsd'); fs.mkdirSync(bsd);
    fs.writeFileSync(path.join(bsd, 'cp'), '#!/bin/sh\nfor a in "$@"; do case "$a" in --reflink*) echo "cp: illegal option -- -" >&2; exit 64;; esac; done\nexec ' + realCp + ' "$@"\n', { mode: 0o755 });
    const coreutils = path.join(tmp, 'coreutils'); fs.mkdirSync(coreutils);
    fs.writeFileSync(path.join(coreutils, 'gcp'), '#!/bin/sh\nexec ' + realCp + ' "$@"\n', { mode: 0o755 });
    r = run(0, bsd + ':' + coreutils);
    assert.equal(r.prodOk, true);
    assert.equal(path.basename(r.stub.cp_real), 'gcp', 'the check sees GNU cp (gcp) as cp');
    assert.match(r.out, /running the check with GNU cp/);
    assert.equal(run(2, bsd + ':' + coreutils).prodOk, false, 'the shim never turns a failure into a pass');
    if (spawnSync('bash', ['-c', 'command -v gcp'], { env: { PATH: bsd + ':' + basePath } }).status !== 0) {
      r = run(0, bsd);
      assert.match(r.out, /gcp is not installed/, 'without gcp the cause is named');
      assert.equal(path.basename(r.stub.cp_real), 'cp', 'and the check still runs');
      assert.equal(run(2, bsd).prodOk, false);
    }
  } finally { fs.rmSync(tmp, { recursive: true, force: true }); }
});

// These assertions also validate a prepared module before a reserved source edit lands.
test('derived naming census stays distinct from reviewed rows and benchmark records', () => {
  const h=harness([{name:'reference',source_file:'QuantumCloningTest.lean',domain:'quantum_info'}],{total_experiments:359},{derived_bounds:{count:94,items:[{thm:'buzek_hillery_optimality_matches_derived',file:'Validation/QuantumCloningTest.lean'}],files_with:47,files_total:90}});
  // Explicit review fixtures keep this metric contract independent of the live
  // catalogue census. Stale/unreviewed records and non-featured current reviews
  // distinguish the summary count from both visible cards and other inventories.
  const reviewed = (name, source_path, claim) => ({
    id:name, name, source_path, review_status:'reviewed_bound',
    review:{claim, inputs_note:'Fixture premises', limits:'Fixture model scope', author:'Fixture reviewer', date:'2026-10-13'},
  });
  const featuredReviews = [
    reviewed('margolus_levitin_saturation_coefficient','PhysProof/Validation/QuantumSpeedLimitTest.lean','Fixture saturation bound'),
    reviewed('bcs_gap_ratio','PhysProof/Validation/CondensedMatter/SuperconductorTest.lean','Fixture microscopic gap equation'),
    reviewed('teleportation_fidelity','PhysProof/Validation/QuantumInfo/TeleportationTest.lean','Fixture finite protocol'),
  ];
  const excludedReviews = [
    {id:'cloning-unreviewed',name:'buzek_hillery_universal_1to2_ceiling',source_path:'PhysProof/Validation/QuantumCloningTest.lean',review_status:'unreviewed',pass:true},
    {...reviewed('lamas_linares_photon_cloning_fidelity','PhysProof/Validation/QuantumCloningTest.lean','Stale claim must stay hidden'),review_status:'stale_review'},
  ];
  h.context.evLoadReviews=()=>Promise.resolve();
  h.elements.set('derived-modal-body',fakeElement('derived-modal-body'));
  const header=h.render('renderStats','stats-inline');
  assert.match(header,/Source-marked derivation bridges: 94/);
  assert.match(header,/359 benchmark rows/);
  assert.doesNotMatch(header,/94 validation bounds re-derived/);
  for (const extra of [[], [reviewed('other_bound','PhysProof/Validation/OtherTest.lean','Non-featured fixture review')]]) {
    h.context.evEvidence={status:'ready',rows:[...featuredReviews,...excludedReviews,...extra]};
    const modal=h.render('renderDerivedModal','derived-modal-body');
    assert.match(modal,/94 <span[^>]*>named theorem markers/);
    assert.match(modal,new RegExp('<strong>'+(featuredReviews.length+extra.length)+' reviewed bound rows</strong>'));
    assert.equal((modal.match(/Reviewed derivation trail/g)||[]).length,featuredReviews.length);
    assert.match(modal,/Derivation trail unreviewed/);
    assert.match(modal,/Review needs refresh/);
    assert.match(modal,/microscopic gap equation/);
    assert.doesNotMatch(modal,/Stale claim must stay hidden|Non-featured fixture review/);
    assert.doesNotMatch(modal,/falls out of BCS theory itself|Up is the only good direction|bounds derived, not quoted/);
  }
  h.context.evEvidence.status='unavailable'; // Cached rows cannot confer current review status.
  const unavailable=h.render('renderDerivedModal','derived-modal-body');
  assert.match(unavailable,/Derivation review data unavailable/);
  assert.match(unavailable,/94 <span[^>]*>named theorem markers/);
  assert.doesNotMatch(unavailable,/Reviewed derivation trail|\d+ reviewed bound rows/);
});

await Promise.all(pending);
if (failures) process.exitCode = 1;
