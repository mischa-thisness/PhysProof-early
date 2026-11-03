#!/usr/bin/env node
// Header and Live status renderer for scripts/check-dashboard-freshness.py.
//
// Executes the SHIPPED client code, the technique of tests/header-stats-regression.mjs:
// renderStats/renderLiveView from CLIENT_APP_JS, renderProgressSummary from PROGRESS_JS and
// renderRoadmap from ROADMAP_JS run in a node vm whose globals are endpoint
// responses. Nothing here re-implements a pill: the checker uses what the
// shipped code renders.
//
//   stats    --responses F [--variants live|all] [--client DIR] [--out O]
//       -> {variants: {NAME: {pills:[{label,key,value,title}], unlabeled:[...],
//           progress_summary, roadmap_summary, summary_location_issues:[...], loaded:[...], missing:[...]}},
//           labels:[...]}
//       A pill is any element whose class list holds the token pp-stat (any
//       tag, class attribute anywhere in the tag); one without a pp-stat-label
//       element is listed in `unlabeled`, which the checker treats as a pill
//       without a freshness contract.
//       The "live" variant renders the responses as they are. "all" adds two
//       synthetic variants built from them: "maximal" switches on every
//       conditional pill (blocked, in progress, derived, build, physics, ...)
//       and "tracked" drops the trust-weighted block so the (tracked) fallback
//       label renders. Coverage is then not limited to the pills today's data
//       happens to show.
//   progress --report F [--client DIR]      -> {text}
//   roadmap  --roadmap F --continuity F [--client DIR] -> {summary}
//
// Responses file: {"responses": {"/api/state?include=": {status, body}, ...},
// "keys": {state, intelligence, progress, heartbeats, references, narratives}}.
//
// Unknown identifiers are resolved lazily against CLIENT_APP_JS: a top-level
// `function NAME(` found there is loaded for real. Only purely decorative
// helpers (SVG micro-charts, the hard-target chip, colours, DOM wiring) are
// stubbed, plus relTime/absTime so output is deterministic. A function that is
// neither found nor stubbed is reported in `missing`; the checker treats a
// non-empty `missing` as an instrument failure rather than trusting a header
// rendered with holes.
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath, pathToFileURL } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));

function parseArgs(argv) {
  const out = { _: [] };
  for (let i = 0; i < argv.length; i++) {
    if (argv[i].startsWith('--')) { out[argv[i].slice(2)] = argv[i + 1]; i++; } else out._.push(argv[i]);
  }
  return out;
}

const args = parseArgs(process.argv.slice(2));
const clientDir = path.resolve(args.client || path.join(here, '../../dashboard/src/html'));
const { CLIENT_APP_JS } = await import(pathToFileURL(path.join(clientDir, 'client-app.js')).href);
const { PROGRESS_JS } = await import(pathToFileURL(path.join(clientDir, 'progress.js')).href);
const { ROADMAP_JS } = await import(pathToFileURL(path.join(clientDir, 'roadmap.js')).href);

function functionSource(name) {
  const start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  if (start < 0) return null;
  const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function |\n\/\/ ===/);
  return CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next);
}

const STUBS = {
  // decorative: SVG micro-visualisations, chip markup and colours carry no header number
  pkTrustBar: () => '', vzMicroColsSvg: () => '', vzMeterSvg: () => '', vzMicroStackSvg: () => '',
  vzDecadeColsSvg: () => '', vzPrecisionLadderSvg: () => '', vzBandDotSvg: () => '',
  ppHardChipInner: () => '', ppHardChipTitle: () => '', ppAgeBandColor: () => '',
  // DOM wiring and lifecycle
  _a11yEnhance() {}, showStatTip() {}, openModal() {}, initProgressView() {}, initRoadmapView() {},
  rmInstallStyles() {}, rmBindEvents() {}, poInstallStyles() {}, poBindEvents() {},
  linkifyLeanProse: s => s,
  // deterministic time text: the checker compares numbers, not ages
  relTime: x => (x ? 'RELTIME' : 'never'), absTime: x => String(x || ''),
};

// Host builtins the shipped code may reach for (isFinite, Set, Intl, ...). The
// context is a Proxy so that unknown names can be resolved lazily; without
// this fallback every builtin the target does not list would read undefined.
const HOST = globalThis;

function makeContext(base) {
  const loaded = [];
  const missing = new Set();
  const target = Object.assign({}, STUBS, base);
  let ctx;
  const proxy = new Proxy(target, {
    has(t, k) { return typeof k === 'string' ? true : (k in t); },
    get(t, k) {
      if (k in t) return t[k];
      if (typeof k !== 'string') return undefined;
      if (k in HOST) return HOST[k];
      if (k === 'undefined') return undefined;
      const src = functionSource(k);
      if (src && ctx) {
        loaded.push(k);
        vm.runInContext(src, ctx);
        if (k in t) return t[k];
      }
      missing.add(k);
      return undefined;
    },
  });
  ctx = vm.createContext(proxy);
  return { ctx, target, loaded, missing };
}

function readJson(file) { return file ? JSON.parse(fs.readFileSync(file, 'utf8')) : null; }

function decode(s) {
  return s.replace(/&nbsp;/g, ' ').replace(/&rarr;/g, '→').replace(/&mdash;/g, '—').replace(/&ndash;/g, '–')
    .replace(/&#8322;/g, '₂').replace(/&lambda;/g, 'λ').replace(/&bull;/g, '•').replace(/&#9650;/g, '▲')
    .replace(/&quot;/g, '"').replace(/&apos;|&#39;/g, "'")
    .replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&');
}
function text(html) { return decode(String(html).replace(/<[^>]*>/g, '')).replace(/\s+/g, ' ').trim(); }

// The manifest's pill_label: the rendered label with its volatile parts
// removed (the deterministic age text, the build glyph, the census-stale
// suffix), so "build ✓" and "build ✗" are one pill and "⧖ RELTIME" is "⧖".
function labelKey(label) {
  return label.replace(/\bRELTIME\b|\bnever\b/g, '').replace(/[✓✗]/g, '')
    .replace(/\(census stale\)/g, '').replace(/\s+/g, ' ').trim();
}

// Start tags of the rendered HTML, with their attributes. Quoted attribute
// values may hold '>' (titles do), so they are consumed whole.
const START_TAG = /<([a-zA-Z][\w-]*)((?:[^>"']|"[^"]*"|'[^']*')*)>/g;

function attr(attrs, name) {
  const m = new RegExp('(?:^|\\s)' + name + '\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\'|([^\\s"\'>]+))', 'i').exec(attrs);
  return m ? (m[1] !== undefined ? m[1] : m[2] !== undefined ? m[2] : m[3]) : null;
}

function classTokens(attrs) {
  const c = attr(attrs, 'class');
  return c ? c.split(/\s+/).filter(Boolean) : [];
}

// Every element whose class list holds `token`, wherever the class attribute
// sits among the attributes and whatever the tag is (div, a, span, button).
function elementsWithClass(html, token) {
  const out = [];
  START_TAG.lastIndex = 0;
  let m;
  while ((m = START_TAG.exec(html))) {
    if (classTokens(m[2]).includes(token)) out.push({ index: m.index, end: START_TAG.lastIndex, tag: m[1].toLowerCase(), attrs: m[2] });
  }
  return out;
}

// The inner HTML of an element that starts at `start` (its start tag ends at
// start.end), up to its matching close tag, counting nested same-name tags.
function innerOf(html, start) {
  const re = new RegExp('<(/?)' + start.tag + '\\b(?:[^>"\']|"[^"]*"|\'[^\']*\')*>', 'gi');
  re.lastIndex = start.end;
  let depth = 1, m;
  while ((m = re.exec(html))) {
    depth += m[1] ? -1 : 1;
    if (depth === 0) return html.slice(start.end, m.index);
  }
  return html.slice(start.end);
}

// Split the stats row into pills: each element whose class list holds the
// token `pp-stat`, up to the next pill. Labels and values are read from the
// elements carrying `pp-stat-label` / `pp-stat-value`. A pill with no label
// is returned in `unlabeled`, never dropped: the coverage check cannot match
// it to a freshness contract, so the checker fails on it.
function pills(html) {
  const out = [];
  const unlabeled = [];
  const starts = elementsWithClass(html, 'pp-stat');
  for (let i = 0; i < starts.length; i++) {
    const chunk = html.slice(starts[i].end, i + 1 < starts.length ? starts[i + 1].index : undefined);
    const titleRaw = attr(starts[i].attrs, 'title');
    const title = titleRaw === null ? '' : decode(titleRaw);
    const lab = elementsWithClass(chunk, 'pp-stat-label')[0];
    if (!lab) { unlabeled.push({ tag: starts[i].tag, title: title.slice(0, 120), html: chunk.slice(0, 160) }); continue; }
    const values = elementsWithClass(chunk.slice(0, lab.index), 'pp-stat-value').map(v => text(innerOf(chunk, v)));
    const label = text(innerOf(chunk, lab));
    out.push({ label, key: labelKey(label), value: values.join(' '), title });
  }
  return { pills: out, unlabeled };
}

function elementById(html, id) {
  START_TAG.lastIndex = 0;
  let m;
  while ((m = START_TAG.exec(html))) {
    if (attr(m[2], 'id') === id) return { index: m.index, end: START_TAG.lastIndex, tag: m[1].toLowerCase(), attrs: m[2] };
  }
  return null;
}

// Run the actual Live view, including the calls that mount its status links.
// Unrelated journals/feed/telemetry contents and asynchronous hydration are
// excluded; Progress and Roadmap themselves remain the real shipped renderers.
// Calling those renderers in isolation would miss a removed or misplaced link.
function renderLiveStatus(ctx, target, elements, headerHtml) {
  elements.set('content', { innerHTML: '' });
  Object.assign(target, {
    appData: { ...target.appData, events: [], sessions: [] },
    SC: { reader: false, session: '', investigation: '', data: { sessions: {} } },
    currentView: 'live', _fullSessionIndex: [],
    scCaptureReading() {}, scMergeEvents: () => [], scAttributeEvents: x => x, scFilterEvents: x => x,
    feedLensOf: () => 'all', rebuildTargetFileMaps() {}, loadIntelData() {},
    scControls: () => '', renderLiveSubnavHtml: () => '', scContextPanel: () => '', scResearchContext: () => '',
    scFilterHeartbeats: () => [], scResearchReflectionStatus: () => '', heartbeatsError: '',
    renderSvgGallery: () => '', renderProjectArt: () => '', _ensureFullSessionIndex() {},
    ppFeedLensPills: () => '', renderInverterWidget: () => '', renderSysmetricsWidget: () => '',
    renderTelemetryHeader: () => '', renderHeartbeatsPanel: () => '', scRenderEventGroups: () => '',
    bindLiveSubnav() {}, _isCompact: () => false, ensureHeartbeats() {}, scRestoreReading() {}, scEnsureContinuity() {},
  });
  elements.set('progress-summary',{innerHTML:''});
  vm.runInContext('renderLiveView()', ctx);
  const liveHtml = elements.get('content').innerHTML;
  if (!liveHtml) throw new Error('renderLiveView wrote nothing into #content');
  // Exercise the real masthead: links belong between identity and navigation.
  target.renderMoreMenuHtml=()=>'';
  const masthead=vm.runInContext('renderHeaderHtml("")',ctx);
  const issues=[];
  const summaries={};
  for (const [id,label,href] of [['progress-summary','Progress','/progress'],['roadmap-summary','Roadmap','/roadmap']]) {
    if(elementById(headerHtml,id)) issues.push(label+' is duplicated in the metric strip');
    if(elementById(liveHtml,id)) issues.push(label+' is duplicated below the header');
    START_TAG.lastIndex=0;
    let occurrences=0, match;
    while((match=START_TAG.exec(masthead))) if(attr(match[2],'id')===id) occurrences++;
    if(occurrences>1) issues.push(label+' is duplicated in the masthead');
    const container=elementById(masthead,id);
    const html=container?innerOf(masthead,container):'';
    const linked=elementsWithClass(html,'pp-observatory-summary').some(e=>e.tag==='a'&&attr(e.attrs,'href')===href);
    if(!linked) issues.push(label+' link did not render in the masthead');
    if(id==='progress-summary'&&!elements.get(id).innerHTML) issues.push('Progress refresh did not update the masthead slot');
    summaries[id]=linked?text(html):null;
  }
  return { summaries, issues };
}

function body(responses, key) {
  const r = responses && responses[key];
  return r && r.status === 200 ? r.body : null;
}

function clone(x) { return x === null || x === undefined ? x : JSON.parse(JSON.stringify(x)); }

// Synthetic variant with every conditional pill switched on. Values are
// placeholders; only which pills render matters to the coverage check.
function maximal(state, intel) {
  const s = clone(state) || {};
  s.state = s.state || {};
  const db = s.state.sorry_db = s.state.sorry_db || {};
  const st = db.stats = db.stats || {};
  st.blocked = Math.max(1, st.blocked || 0);
  st.in_progress = Math.max(1, st.in_progress || 0);
  if (!(db.derived_bounds && db.derived_bounds.count > 0)) db.derived_bounds = { count: 1, files_with: 1, files_total: 2, items: [] };
  if (s.state.build_status !== 'clean' && s.state.build_status !== 'broken') s.state.build_status = 'clean';
  if (!s.lastSync) s.lastSync = '2026-01-01T00:00:00Z';
  const um = s.universeMetrics = s.universeMetrics || {};
  um.spectral = um.spectral || { component_count: 1, spectral_gap: 0.01, von_neumann_entropy: 1, effective_modes: 2 };
  um.energy = um.energy || { est_joules_per_proof: 1 };
  um.darwinism = um.darwinism || { classical_count: 1, decoherent_count: 1, quantum_count: 1 };
  if (!(um.kolmogorov && um.kolmogorov.total_raw != null)) um.kolmogorov = { total_raw: 4, total_compressed: 1 };
  const i = clone(intel) || {};
  if (!(i.trust_weighted && typeof i.trust_weighted.trust_weighted_done === 'number')) i.trust_weighted = { raw_headline_done: 1, trust_weighted_done: 1, trust_ratio: 1 };
  i.effort = i.effort && i.effort.counts ? i.effort : { counts: { total_attackable: 1, total_open: 1 } };
  if (!(i.pillars && i.pillars.pillars && Object.keys(i.pillars.pillars).length)) i.pillars = { pillars: { p: { verdict: 'SHAPED' } } };
  if (!(i.experiment_benchmark && i.experiment_benchmark.stats && i.experiment_benchmark.stats.total_experiments)) i.experiment_benchmark = { stats: { total_experiments: 1, domains: { a: 1 } }, experiments: [{ name: 'x', pass: true }] };
  if (!((i.axiom_stratification && i.axiom_stratification.axioms && i.axiom_stratification.axioms.length) || (i.axioms && i.axioms.length))) i.axioms = [{ name: 'a', level: 3 }];
  if (!(i.honesty_self_test && i.honesty_self_test.detectors_total)) i.honesty_self_test = { detectors_total: 1, detectors_passed: 1, all_pass: true };
  if (!(i.rigor_suite && i.rigor_suite.detector_count)) i.rigor_suite = { detector_count: 1, actionable: 0 };
  if (!(i.literature && i.literature.total_distinct)) i.literature = { total_distinct: 1 };
  if (!(i.heartbeats_summary && i.heartbeats_summary.count)) i.heartbeats_summary = { count: 1, svg_count: 0, latest_label: '1', generated: '2026-01-01T00:00:00Z' };
  if (!(i.plg_summary && i.plg_summary.n > 0)) i.plg_summary = { mean: 50, n: 1 };
  return { state: s, intel: i };
}

function renderStatsOnce(appData, intelData, extra) {
  const elements = new Map([['stats-inline', { innerHTML: '' }]]);
  const { ctx, target, loaded, missing } = makeContext({
    appData,
    intelData: intelData || null,
    refData: extra.refData || null,
    narrativeData: extra.narrativeData || null,
    heartbeatsData: extra.heartbeatsData || null,
    NODES: [], FORMAL_BOUNDS: undefined, PHYS_DATASETS: undefined, checkBound: undefined, selectedNode: null,
    document: {
      getElementById: id => elements.get(id) || null,
      querySelector: () => null, querySelectorAll: () => [], createElement: () => ({ style: {} }),
      head: { appendChild() {} }, addEventListener() {}, body: { classList: { add() {}, remove() {}, contains() { return false; } } },
    },
    window: { innerWidth: 1280, matchMedia: () => ({ matches: false }) },
  });
  new vm.Script(PROGRESS_JS, { filename: 'progress-client.js' }).runInContext(ctx);
  new vm.Script(ROADMAP_JS, { filename: 'roadmap-client.js' }).runInContext(ctx);
  // The client scripts above define their own lifecycle hooks; keep the stubs.
  Object.assign(target, { initProgressView() {}, rmInstallStyles() {}, rmBindEvents() {} });
  target.__progress = extra.progress || null;
  vm.runInContext('PP_PROGRESS.data = __progress; PP_PROGRESS.phase = __progress ? "ready" : "failed"; PP_PROGRESS.error = __progress ? null : "unavailable";', ctx);
  const src = functionSource('renderStats');
  if (!src) throw new Error('renderStats not found in CLIENT_APP_JS');
  vm.runInContext(src, ctx);
  vm.runInContext('renderStats()', ctx);
  const html = elements.get('stats-inline').innerHTML;
  if (!html) throw new Error('renderStats wrote nothing into #stats-inline');
  const parsed = pills(html);
  const live = renderLiveStatus(ctx, target, elements, html);
  return {
    pills: parsed.pills,
    unlabeled: parsed.unlabeled,
    progress_summary: live.summaries['progress-summary'],
    roadmap_summary: live.summaries['roadmap-summary'],
    summary_location_issues: live.issues,
    loaded: [...new Set(loaded)].sort(),
    missing: [...missing].sort(),
  };
}

function renderStatsMode() {
  const doc = readJson(args.responses);
  const responses = doc.responses || doc;
  const keys = doc.keys || {};
  const state = body(responses, keys.state || '/api/state?include=');
  if (!state) throw new Error('no /api/state body to render');
  const intel = body(responses, keys.intelligence || '/api/intelligence');
  const extra = {
    refData: body(responses, keys.references || '/api/references'),
    narrativeData: body(responses, keys.narratives || '/api/narratives'),
    heartbeatsData: body(responses, keys.heartbeats || '/api/heartbeats'),
    progress: body(responses, keys.progress || '/api/progress'),
  };
  const variants = { live: renderStatsOnce(clone(state), clone(intel), extra) };
  if ((args.variants || 'live') === 'all') {
    const max = maximal(state, intel);
    variants.maximal = renderStatsOnce(max.state, max.intel, extra);
    const tracked = clone(max.intel); delete tracked.trust_weighted;
    variants.tracked = renderStatsOnce(clone(max.state), tracked, extra);
  }
  const labels = new Set();
  for (const v of Object.values(variants)) {
    for (const p of v.pills) labels.add(p.key);
    if (v.progress_summary !== null) labels.add('Progress');
    if (v.roadmap_summary !== null) labels.add('Roadmap');
  }
  return { variants, labels: [...labels].sort() };
}

function progressMode() {
  const report = readJson(args.report);
  const { ctx, target, missing } = makeContext({appData:null});
  new vm.Script(PROGRESS_JS, { filename: 'progress-client.js' }).runInContext(ctx);
  vm.runInContext('PP_PROGRESS.phase = "ready"; PP_PROGRESS.error = null;', ctx);
  target.__report = report;
  return { text: text(vm.runInContext('renderProgressSummary(__report)', ctx)), missing: [...missing].sort() };
}

function roadmapMode() {
  const roadmap = readJson(args.roadmap);
  const continuity = readJson(args.continuity);
  // The roadmap receipt reads appData (the page's /api/state copy) when it has one.
  const { ctx, target, missing } = makeContext({ appData: args.state ? readJson(args.state) : null });
  for (const name of ['esc', 'renderMd', 'inlineMd']) { const s = functionSource(name); if (s) vm.runInContext(s, ctx); }
  new vm.Script(ROADMAP_JS, { filename: 'roadmap-client.js' }).runInContext(ctx);
  target.__roadmap = roadmap; target.__continuity = continuity;
  // The page is rendered first, though its HTML is not compared (the row's
  // markdown and decision fields cover its inputs): the summary contract then
  // sees any state renderRoadmap leaves behind, and `missing` names what the
  // shipped page needs.
  vm.runInContext('renderRoadmap(__roadmap, __continuity, __continuity ? null : "unavailable")', ctx);
  return { summary: text(vm.runInContext('renderRoadmapSummary()', ctx)), missing: [...missing].sort() };
}

const mode = args._[0];
let result;
if (mode === 'stats') result = renderStatsMode();
else if (mode === 'progress') result = progressMode();
else if (mode === 'roadmap') result = roadmapMode();
else { console.error('usage: render_header.mjs stats|progress|roadmap ...'); process.exit(2); }
const out = JSON.stringify(result);
if (args.out) fs.writeFileSync(args.out, out); else process.stdout.write(out + '\n');
