import assert from 'node:assert/strict';
import vm from 'node:vm';
import { CLIENT_APP_JS } from '../dashboard/src/html/client-app.js';

// Exercise the evaluated browser code: source-template escaping is part of the
// contract, and a disconnected or ambiguous input must never invent evidence.
new vm.Script(CLIENT_APP_JS);
function fn(name) {
  const start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  assert.ok(start >= 0, name);
  const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function /);
  return CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next);
}
function assigned(name) {
  const start = CLIENT_APP_JS.indexOf('window.' + name + ' = function(');
  assert.ok(start >= 0, name);
  return CLIENT_APP_JS.slice(start, CLIENT_APP_JS.indexOf('\n};', start) + 3);
}
const slots = new Map();
const esc = value => String(value).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('"', '&quot;');
const context = vm.createContext({
  console, Date, Number, Set, esc, encodeURIComponent,
  appData: { events: [{ type: 'proved', target: 'WRONG_GLOBAL_SESSION', session_id: '999' }] },
  window: {}, document: {
    getElementById(id) { if (!slots.has(id)) slots.set(id, { innerHTML: '' }); return slots.get(id); },
    querySelector() { return null; },
  },
  location: { hash: '' }, currentView: 'graph', selectedNode: null,
  renderDetail() {}, renderGraph() {}, renderDetailInDrawer() {},
  navigateTo(view) { context.currentView = view; },
  _GEODESIC_ALIASES: {}, NODES: [], NODE_MAP: {}, EDGES: [], intelData: null,
});
for (const name of ['_leanBaseMap', '_mapTextRuns', 'linkifyLeanProse', 'generateNarrative', '_graphFileIdentity', 'resolveGraphNodeReference', 'renderGraphNodeLinkNotice', '_tryOpenNodeFromHash', 'graphCoverageSummary', 'renderGraphCoverage', '_computeGeodesicBFS', '_renderGeodesicStrip', '_applyGeodesicHighlight']) {
  vm.runInContext(fn(name), context);
}
for (const name of ['traceGeodesicPath', 'renderLighthouse']) vm.runInContext(assigned(name), context);
let passed = 0;
function check(name, run) { run(); passed++; console.log('PASS ' + name); }
const event = (type, extra = {}) => ({ type, timestamp: '2026-11-01T20:00:00Z', session_id: '11', investigation_id: 'alpha', ...extra });
const narrative = events => context.generateNarrative({ stats: { done: 650, total: 9, open: 8 } }, [], events);

check('Pulse consumes the selected records, not the global event stream', () => {
  const text = narrative([event('proved', { target: 'SelectedAlpha' })]);
  assert.match(text, /Session 11.*alpha.*SelectedAlpha/);
  assert.doesNotMatch(text, /WRONG_GLOBAL_SESSION|999|%|proofs this session/);
  assert.match(text, /Recorded closure event.*evidence/);
});
check('unrelated sessions and investigations are not aggregated as one session', () => {
  const text = narrative([event('proved', { target: 'Alpha' }), event('proved', { session_id: '12', investigation_id: 'beta', target: 'Beta' })]);
  assert.match(text, /Session 12.*beta.*Beta/);
  assert.doesNotMatch(text, /Alpha|2 proofs|this session/);
});
check('historical, future and lifecycle-only events never assert active work or scientific completion', () => {
  for (const type of ['session_start', 'session_end', 'build', 'pulse']) {
    for (const timestamp of ['2000-01-01T00:00:00Z', '2099-01-01T00:00:00Z', 'invalid']) {
      const text = narrative([event(type, { timestamp })]);
      assert.doesNotMatch(text, /Session active|Between sessions|%|path.*proved|mountain/);
      assert.match(text, /record|event time unavailable/);
    }
  }
});
check('empty selections are empty, and inferred attribution stays qualified', () => {
  assert.match(narrative([]), /No recorded activity matches/);
  assert.match(narrative([event('strategy', { _scSession: '11', _scAttribution: 'inferred' })]), /inferred attribution/);
  assert.match(narrative([event('proved', { target: '<img onerror="x">' })]), /&lt;img/);
});

check('bare prose filenames require the complete ready inventory; full paths remain usable', () => {
  const collisions = ['PortChecks.lean', 'Model.lean', 'HydrogenDiracEnclosure.lean', 'Basic.lean', 'Spectrum.lean', 'QuantumInfoBridge.lean', 'PhysProof.lean'];
  context.appData.leanFileIndex = Object.fromEntries(collisions.map(base => [base, 'PhysProof/Partial/' + base]));
  let ready = false;
  let index = { f: [...collisions.flatMap(base => ['PhysProof/One/' + base, 'PhysProof/Two/' + base]), 'PhysProof/One/Unique.lean', 'PhysProof.lean'] };
  context.window.PPLeanRefs = { isReady: () => ready, index: () => index };
  assert.equal(context._leanBaseMap()['PortChecks.lean'], undefined);
  assert.doesNotMatch(context.linkifyLeanProse('PortChecks.lean and Unique.lean'), /data-lean-file/);
  assert.match(context.linkifyLeanProse('PhysProof/One/PortChecks.lean:12'), /data-lean-file="PhysProof\/One\/PortChecks.lean" data-lean-line="12"/);
  ready = true;
  for (const base of collisions) assert.equal(context._leanBaseMap()[base], null, base + ' is ambiguous');
  assert.equal(context._leanBaseMap()['PhysProof.lean'], null);
  assert.doesNotMatch(context.linkifyLeanProse('PortChecks.lean'), /data-lean-file/);
  assert.match(context.linkifyLeanProse('Unique.lean'), /data-lean-file="PhysProof\/One\/Unique.lean"/);
  assert.match(context.linkifyLeanProse('PhysProof.lean'), /data-lean-file="PhysProof.lean"/);
  index = { f: [...index.f, 'PhysProof/Two/Unique.lean'] };
  assert.equal(context._leanBaseMap()['Unique.lean'], null);
  assert.doesNotMatch(context.linkifyLeanProse('Unique.lean'), /data-lean-file/);
  ready = false;
  assert.equal(context._leanBaseMap()['Unique.lean'], undefined);
});

const nodes = [
  { id: 'a', label: 'Alpha', file: 'One/Shared.lean', status: 'done', sorry: 0, phase: 0 },
  { id: 'b', label: 'Beta', file: 'Two/Shared.lean', status: 'done', sorry: 0, phase: 1 },
  { id: 'c', label: 'Gamma', file: 'Three/Unique.lean', status: 'open', sorry: 1, phase: 2 },
  { id: 'd', label: 'Delta', file: 'Four/Detached.lean', status: 'planned', sorry: 0, phase: 3 },
];
context.NODES = nodes;
context.NODE_MAP = Object.fromEntries(nodes.map(n => [n.id, n]));
const resolve = value => context.resolveGraphNodeReference(value, nodes);
check('exact node IDs, full files and full module identities resolve deterministically', () => {
  for (const input of ['a', 'PhysProof/One/Shared.lean', 'One/Shared.lean', 'PhysProof.One.Shared']) assert.equal(resolve(input).node.id, 'a');
  assert.equal(resolve('PhysProof/Two/Shared.lean').node.id, 'b');
});
check('legacy basenames resolve only when unique', () => {
  assert.equal(resolve('Unique').node.id, 'c');
  assert.equal(resolve('Shared').status, 'ambiguous');
  assert.equal(resolve('Shared').node, null);
  assert.equal(resolve('Shared').candidates.length, 2);
});
check('missing full identities never fall back to the same basename in another directory', () => {
  assert.equal(resolve('PhysProof/Missing/Shared.lean').status, 'missing');
  assert.equal(resolve('PhysProof.Missing.Shared').status, 'missing');
});
check('several conceptual nodes for one exact file require a choice', () => {
  const r = context.resolveGraphNodeReference('PhysProof/One/Shared.lean', [...nodes, { ...nodes[0], id: 'a2' }]);
  assert.equal(r.status, 'ambiguous');
});
check('encoded Atlas links open the exact source node and unresolved links clear prior selection', () => {
  context.location.hash = '#node:' + encodeURIComponent('PhysProof/Two/Shared.lean');
  context._tryOpenNodeFromHash();
  assert.equal(context.selectedNode.id, 'b');
  context.location.hash = '#node:Shared';
  context._tryOpenNodeFromHash();
  assert.equal(context.selectedNode, null);
  assert.match(slots.get('graph-node-link-notice').innerHTML, /several curated nodes.*#node:a.*#node:b/s);
  context.location.hash = '#node:' + encodeURIComponent('PhysProof/Missing/<script>.lean');
  context._tryOpenNodeFromHash();
  assert.match(slots.get('graph-node-link-notice').innerHTML, /not represented.*&lt;script>.*\/atlas/s);
});

check('background link resolution refreshes notices without replacing a newer selection', () => {
  context.location.hash = '#node:Shared';
  context.selectedNode = nodes[2];
  context._tryOpenNodeFromHash(false);
  assert.equal(context.selectedNode.id, 'c');
  assert.match(slots.get('graph-node-link-notice').innerHTML, /several curated nodes/);
  context.NODES = [nodes[0], nodes[2]];
  context._tryOpenNodeFromHash(false);
  assert.equal(context.selectedNode.id, 'c');
  assert.equal(slots.get('graph-node-link-notice').innerHTML, '');
  context.NODES = nodes;
});

check('coverage reports unique source modules, omitted modules and omitted import edges', () => {
  const graph = { modules: ['PhysProof.One.Shared', 'PhysProof.Two.Shared', 'PhysProof.Elsewhere.Hidden'], edges: [
    { from: 'PhysProof.One.Shared', to: 'PhysProof.Two.Shared' },
    { from: 'PhysProof.One.Shared', to: 'PhysProof.Elsewhere.Hidden' },
  ] };
  const coverage = context.graphCoverageSummary([...nodes, { ...nodes[0], id: 'a2' }], graph);
  assert.deepEqual(JSON.parse(JSON.stringify(coverage)), { nodes: 5, mapped: 2, modules: 3, omittedModules: 1, edges: 2, coveredEdges: 1, omittedEdges: 1 });
  context.intelData = { module_graph: graph };
  context.renderGraphCoverage();
  assert.match(slots.get('graph-coverage').innerHTML, /2 \/ 3 source modules.*1 omitted.*1 \/ 2 extracted import edges.*1 omitted.*\/atlas/s);
  context.intelData = null;
  context.renderGraphCoverage();
  assert.match(slots.get('graph-coverage').innerHTML, /coverage unavailable/);
});

check('forward and reverse routes retain actual direction', () => {
  context.EDGES = [{ from: 'a', to: 'b' }, { from: 'b', to: 'c' }];
  assert.equal(context._computeGeodesicBFS('c', 'a', 'forward'), null);
  context.window.traceGeodesicPath('a', 'c');
  assert.equal(context.window._activeGeodesic.direction, 'forward');
  assert.match(slots.get('graph-geodesic-strip').innerHTML, /following arrows.*Not extracted Lean imports/s);
  context.window.traceGeodesicPath('c', 'a');
  assert.equal(context.window._activeGeodesic.direction, 'reverse');
  assert.match(slots.get('graph-geodesic-strip').innerHTML, /against arrows.*&larr;/s);
});
check('undirected fallback is disclosed and shows each actual edge arrow', () => {
  context.EDGES = [{ from: 'a', to: 'b' }, { from: 'c', to: 'b' }];
  assert.equal(context._computeGeodesicBFS('a', 'c', 'forward'), null);
  assert.equal(context._computeGeodesicBFS('a', 'c', 'reverse'), null);
  context.window.traceGeodesicPath('a', 'c');
  assert.equal(context.window._activeGeodesic.direction, 'undirected');
  assert.match(slots.get('graph-geodesic-strip').innerHTML, /direction ignored.*&rarr;.*&larr;/s);
});
check('excluded simulation edges cannot reverse the displayed ordinary-edge arrow', () => {
  context.EDGES = [{ from: 'a', to: 'b', simulation: true }, { from: 'b', to: 'a' }];
  context.window.traceGeodesicPath('a', 'b');
  assert.equal(context.window._activeGeodesic.direction, 'reverse');
  const html = slots.get('graph-geodesic-strip').innerHTML;
  assert.match(html, /title="Curated edge points backward">&larr;/);
  assert.doesNotMatch(html, /title="Curated edge points forward"/);
});
check('disconnected and absent endpoints never synthesize a hop or substitute other endpoints', () => {
  context.window.traceGeodesicPath('a', 'd');
  assert.equal(context.window._activeGeodesic.status, 'disconnected');
  assert.equal(context.window._activeGeodesic.path.length, 0);
  assert.match(slots.get('graph-geodesic-strip').innerHTML, /No route found/);
  assert.doesNotMatch(slots.get('graph-geodesic-strip').innerHTML, /class="geodesic-hop[" ]/);
  context.window.traceGeodesicPath('MISSING', 'd');
  assert.equal(context.window._activeGeodesic.fromId, 'MISSING');
  assert.equal(context.window._activeGeodesic.path.length, 0);
  assert.match(slots.get('graph-geodesic-strip').innerHTML, /Endpoint unavailable.*Unavailable: MISSING/s);
});
check('same-node route is zero hops and simulation-only edges are not ordinary routes', () => {
  context.window.traceGeodesicPath('a', 'a');
  assert.equal(context.window._activeGeodesic.path.length, 1);
  assert.match(slots.get('graph-geodesic-strip').innerHTML, /0 hops/);
  context.EDGES = [{ from: 'a', to: 'd', simulation: true }];
  context.window.traceGeodesicPath('a', 'd');
  assert.equal(context.window._activeGeodesic.status, 'disconnected');
});
check('historical Lighthouse closures preserve numbers without current-proof or breakthrough claims', () => {
  context.appData = { state: { sorry_db: { stats: { done: 650, open: 8 }, session: 1025, sorrys: [
    { name: 'opaque_record', file: 'PhysProof/Missing/Opaque.lean', status: 'done', proof_kind: 'specified', attempt_history: [{ result: 'success', session: 250 }] },
  ] } }, sessions: [] };
  context.window.renderLighthouse();
  const html = slots.get('living-lighthouse-slot').innerHTML;
  assert.match(html, /Recorded closure history.*s250.*opaque_record.*PhysProof\/Missing\/Opaque.lean.*current proof status requires evidence/s);
  assert.match(html, /650 tracked closures.*8 open/);
  assert.doesNotMatch(html, /Breakthrough|Proved <code>|650 proved|shortest formal dependency/);
});
check('graph labels and Yang–Mills description retain source and evidence boundaries', () => {
  assert.doesNotMatch(CLIENT_APP_JS, /✓ proven|✓ validated|Fully proved|All sorrys in this file have been replaced with genuine proofs|unconditional companion stays as a sorry/);
  assert.match(CLIENT_APP_JS, /No local sorry recorded.*dependency closure may contain additional assumptions/);
  assert.match(CLIENT_APP_JS, /Mapped records marked done/);
  assert.match(CLIENT_APP_JS, /conditional specification: it takes a Wightman theory/);
  assert.match(CLIENT_APP_JS, /unconditional companion is axiom-discharged and has no local sorry/);
  assert.doesNotMatch(CLIENT_APP_JS, /6 open sorrys in GUT track|1 open sorry in information track|Simulation correctness proof has 1 open sorry|The core theorems \(CHSH, Tsirelson\) are COMPLETE/);
  assert.match(CLIENT_APP_JS, /29 top-level nodes <= 95/);
  assert.match(CLIENT_APP_JS, /not the universal quantum CHSH upper bound/);
  assert.match(CLIENT_APP_JS, /Declaration evidence in Proof Atlas/);
  assert.doesNotMatch(CLIENT_APP_JS, /95-byte|95 bytes|Proves BF can compute anything computable|137 bytes of type theory|mass of every hadron/);
});
console.log(`${passed} truthfulness regressions passed.`);

if (process.argv.includes('--browser')) {
  const { default: puppeteer } = await import('puppeteer');
  const { buildSpaHtml } = await import('../dashboard/src/html/shell.js');
  const html = buildSpaHtml({});
  const origin = 'https://physproof.test';
  const browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] });
  try {
    const page = await browser.newPage();
    await page.setViewport({ width: 1400, height: 900 });
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    await page.setRequestInterception(true);
    page.on('request', request => {
      const url = new URL(request.url());
      if (url.origin !== origin) return request.abort();
      if (url.pathname === '/') return request.respond({ status: 200, contentType: 'text/html', body: html });
      if (url.pathname === '/api/state') return request.respond({ status: 200, contentType: 'application/json', body: JSON.stringify({ state: { sorry_db: { stats: {}, sorrys: [], nodes: [] } }, sessions: [], events: [], lastSync: '2026-11-01T00:00:00Z', sessionsSig: 'fixture' }) });
      return request.respond({ status: 404, contentType: 'application/json', body: '{}' });
    });
    await page.goto(origin, { waitUntil: 'load' });
    await page.waitForFunction(() => typeof resolveGraphNodeReference === 'function' && typeof traceGeodesicPath === 'function' && document.getElementById('graph-node-link-notice'));
    const result = await page.evaluate(fixture => {
      NODES = fixture;
      NODE_MAP = Object.fromEntries(NODES.map(n => [n.id, n]));
      EDGES = [{ from: 'a', to: 'b' }];
      location.hash = '#node:' + encodeURIComponent('PhysProof/Two/Shared.lean');
      _tryOpenNodeFromHash();
      const exact = selectedNode.id;
      location.hash = '#node:Shared';
      _tryOpenNodeFromHash();
      const ambiguous = document.getElementById('graph-node-link-notice').innerText;
      traceGeodesicPath('a', 'd');
      const disconnected = document.getElementById('graph-geodesic-strip').innerText;
      const hops = document.querySelectorAll('#graph-geodesic-strip .geodesic-hop').length;
      return { exact, ambiguous, disconnected, hops };
    }, nodes);
    assert.equal(result.exact, 'b');
    assert.match(result.ambiguous, /several curated nodes/);
    assert.match(result.disconnected, /No route found/i);
    assert.equal(result.hops, 0);
    await page.setViewport({ width: 390, height: 844 });
    const missing = await page.evaluate(() => {
      setGraphMode('list');
      location.hash = '#node:' + encodeURIComponent('PhysProof/Two/Shared.lean');
      _tryOpenNodeFromHash();
      const validOpens = document.getElementById('detail-drawer').classList.contains('open');
      location.hash = '#node:' + encodeURIComponent('PhysProof/Missing/Shared.lean');
      _tryOpenNodeFromHash();
      const notice = document.getElementById('list-node-link-notice');
      const coverage = document.getElementById('list-coverage');
      return { text: notice.innerText, visible: notice.getBoundingClientRect().height > 0, selected: selectedNode, validOpens, missingCloses: !document.getElementById('detail-drawer').classList.contains('open'), missingClears: !document.getElementById('detail-drawer-content').innerText.includes('Beta'), coverageVisible: coverage.getBoundingClientRect().height > 0 }; 
    });
    assert.equal(missing.validOpens, true);
    assert.equal(missing.missingCloses, true);
    assert.equal(missing.missingClears, true);
    assert.equal(missing.coverageVisible, true);
    assert.equal(missing.selected, null);
    assert.equal(missing.visible, true);
    assert.match(missing.text, /not represented/);
    assert.deepEqual(errors, []);
    console.log('PASS source-built browser: exact links, ambiguous links, disconnected route, phone drawer transitions and visible coverage/notices, no page errors');
  } finally { await browser.close(); }
}
