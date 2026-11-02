import assert from 'node:assert/strict';
import vm from 'node:vm';
import { GRAPH_RUNTIME_JS } from '../dashboard/src/html/graph-runtime.js';
import { CLIENT_APP_JS } from '../dashboard/src/html/client-app.js';

// Use --integrated after applying the separate client integration patch. The
// default covers this module in isolation; integrated mode also checks the
// parent-owned list, URL, search and timeline wiring.
const integrated = process.argv.includes('--integrated');
new vm.Script(CLIENT_APP_JS);
function fn(name) {
  const start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  assert.ok(start >= 0, name);
  const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function /);
  return CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next);
}
const slots = new Map();
const element = () => ({ innerHTML: '', textContent: '', hidden: true, contains: () => false,
  setAttribute(key, value) { this[key] = value; } });
slots.set('graph-controls', element());
slots.set('graph-search-count', element());
slots.set('graph-controls-options', element());
slots.set('graph-options-toggle', element());
let listWrites = 0, listBound = 0, coverageRendered = 0, noticesRendered = 0, timer;
const list = { set outerHTML(value) { this.html = value; listWrites++; } };
const ctx = vm.createContext({
  window: { matchMedia: () => ({ matches: false, addEventListener() {} }) },
  document: { getElementById: id => slots.get(id) || null, activeElement: null,
    querySelector: selector => selector === '.graph-list-view' ? list : null,
    querySelectorAll: () => [] },
  GRAPH_FILTERS: {}, GRAPH_SEARCH: '', GRAPH_LENS: 'phase', GRAPH_COLOR_MODE: 'status',
  GRAPH_OVERLAYS: {}, GRAPH_MOTION: false, showTimeline: false, selectedNode: null,
  NAMED_PATHWAYS: [{ id: 'bits', label: 'Bits & fields' }],
  NODES: [], NODE_MAP: {}, ADJ: {},
  PHASE_NAMES: { 0: 'Foundations', 1: 'Fields' }, LAYER_NAMES: {}, TRACK_NAMES: {}, PILLAR_NAMES: {},
  _TRACK_KEYS: { A: 101, V: 109 }, _PILLAR_KEYS: {}, _LAYER_KEYS: { 1: 301, 2: 302, 3: 303 },
  _LAYER_KEY_OFFSET: 300, _CLUSTER_KEY_OFFSET: 400, _CLUSTER_KEYS: null, _CLUSTER_NAMES: null,
  esc: value => String(value).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('"', '&quot;'),
  setTimeout(callback) { timer = callback; return 1; }, clearTimeout() { timer = null; },
  bindListViewHandlers() { listBound++; }, renderGraphCoverage() { coverageRendered++; },
  renderGraphNodeLinkNotice() { noticesRendered++; }, renderListView: () => '<div>list</div>',
  renderLegend() {}, renderGraphControls() { ctx.renderCompactGraphControls(); },
  getNodeStyle: () => ({ stroke: 'var(--green)' }),
  _applyGraphFilterOpacity() { ctx.updateGraphControlCount(); },
  _graphSearchTimer: null,
  URL, URLSearchParams, location: { href: 'https://physproof.test/', search: '', hash: '' },
  history: { replaceState(_state, _title, value) { ctx.location.href = value; ctx.location.search = new URL(value).search; } },
  _writeGraphStateToURL() {},
});
vm.runInContext(GRAPH_RUNTIME_JS, ctx);
for (const name of ['_ensureClusterKeys', '_bandKeyForLens', '_clusterLabel', '_bandLabel']) vm.runInContext(fn(name), ctx);
const nodes = [
  { id: 'done', label: 'Complete record', status: 'done', sorry: 0, phase: 0, file: 'A.lean', ref: 'source citation' },
  { id: 'open', label: 'Open target', status: 'open', sorry: 2, phase: 1, axiom_count: 1 },
  { id: 'ready', label: 'Ready target', status: 'ready', sorry: 1, phase: 1 },
  { id: 'tagged', label: 'Tagged record', status: 'done', sorry: 0, phase: 0, isFrontier: true },
  { id: 'context', label: 'One hop', status: 'done', sorry: 0, phase: 0 },
  { id: 'detached', label: 'Detached record', status: 'planned', sorry: 0, phase: 0 },
];
ctx.NODES = nodes;
ctx.NODE_MAP = Object.fromEntries(nodes.map(n => [n.id, n]));
ctx.ADJ = { open: { context: true }, context: { open: true } };
let passed = 0;
function check(label, run) { run(); passed++; console.log('PASS ' + label); }
const matches = () => nodes.filter(n => ctx.graphNodeMatchesControls(n)).map(n => n.id);

check('frontier aliases agree, and unknown/planned records are not silently active', () => {
  for (const n of [{ is_frontier: true }, { isFrontier: true }, { status: 'ready' }, { status: 'stuck' }]) assert.equal(ctx.graphNodeIsFrontier(n), true);
  for (const n of [null, {}, { status: 'planned' }, { status: 'done' }]) assert.equal(ctx.graphNodeIsFrontier(n), false);
});
check('filters combine by intersection and preserve done records with remaining holes', () => {
  ctx.GRAPH_FILTERS = { hideProved: true };
  assert.deepEqual(matches(), ['open', 'ready', 'detached']);
  assert.equal(ctx.graphNodeMatchesControls({ status: 'done', sorry: 1 }), true);
  ctx.GRAPH_FILTERS = { onlyFrontier: true, axiomOnly: true };
  assert.deepEqual(matches(), ['open']);
});
check('search shares source-reference, file and case-insensitive matching', () => {
  ctx.GRAPH_FILTERS = {};
  for (const term of ['SOURCE CITATION', 'a.LEAN', 'complete']) {
    ctx.GRAPH_SEARCH = term;
    assert.deepEqual(matches(), ['done']);
  }
});
check('counts use only the selected lens and show zero honestly', () => {
  ctx.GRAPH_LENS = 'frontier'; ctx.GRAPH_SEARCH = '';
  assert.deepEqual(JSON.parse(JSON.stringify(ctx.graphControlCounts())), { total: 4, matches: 4 });
  ctx.GRAPH_FILTERS = { onlyFrontier: true };
  assert.deepEqual(JSON.parse(JSON.stringify(ctx.graphControlCounts())), { total: 4, matches: 3 });
  ctx.GRAPH_SEARCH = 'absent';
  ctx.updateGraphControlCount();
  assert.equal(slots.get('graph-search-count').textContent, '0 / 4 nodes');
});
check('compact controls label selectors, escape search, and disclose secondary options', () => {
  ctx.GRAPH_SEARCH = '"><img onerror="x">';
  ctx.renderCompactGraphControls();
  const html = slots.get('graph-controls').innerHTML;
  assert.match(html, /for="graph-lens".*<select id="graph-lens"/s);
  assert.match(html, /graph-controls-options" class="graph-controls-options" hidden/);
  assert.match(html, /&quot;&gt;|&quot;>/);
  assert.doesNotMatch(html, /<img|Hide proved|Critical<|Stickbug/);
  assert.match(html, /Fade completed.*Declares axioms.*Lean imports/s);
  ctx.toggleGraphOptions();
  assert.equal(slots.get('graph-controls-options').hidden, false);
  assert.equal(slots.get('graph-options-toggle')['aria-expanded'], 'true');
});
check('list refresh restores handlers, coverage and node-link notices', () => {
  ctx.refreshGraphList();
  assert.deepEqual([listWrites, listBound, coverageRendered, noticesRendered], [1, 1, 1, 1]);
});
check('reset clears all filters and search, retaining the chosen lens and overlays', () => {
  ctx.GRAPH_FILTERS = { axiomOnly: true }; ctx.GRAPH_SEARCH = 'open'; ctx.GRAPH_OVERLAYS.imports = true;
  ctx.resetGraphFilters();
  assert.deepEqual(Object.keys(ctx.GRAPH_FILTERS), []);
  assert.equal(ctx.GRAPH_SEARCH, '');
  assert.equal(ctx.GRAPH_LENS, 'frontier');
  assert.equal(ctx.GRAPH_OVERLAYS.imports, true);
});

if (integrated) {
  for (const name of ['_readGraphStateFromURL', '_writeGraphStateToURL', 'renderListView', 'onGraphSearchInput', 'clearGraphSearch', 'toggleGraphFilter', 'toggleTimeline']) vm.runInContext(fn(name), ctx);
  check('filters and search round-trip through the actual URL without losing other query state', () => {
    ctx.location.href = 'https://physproof.test/?unrelated=kept';
    ctx.GRAPH_FILTERS = { hideProved: true, axiomOnly: true }; ctx.GRAPH_SEARCH = 'a & b';
    ctx._writeGraphStateToURL();
    ctx.GRAPH_FILTERS = {}; ctx.GRAPH_SEARCH = '';
    ctx._readGraphStateFromURL();
    assert.equal(ctx.GRAPH_FILTERS.hideProved, true);
    assert.equal(ctx.GRAPH_FILTERS.axiomOnly, true);
    assert.equal(ctx.GRAPH_SEARCH, 'a & b');
    assert.equal(new URL(ctx.location.href).searchParams.get('unrelated'), 'kept');
  });
  check('actual list shares frontier membership, one-hop context and source-reference search', () => {
    ctx.GRAPH_FILTERS = {}; ctx.GRAPH_SEARCH = ''; ctx.GRAPH_LENS = 'frontier';
    const html = ctx.renderListView();
    assert.match(html, /data-node="tagged"/);
    assert.match(html, /data-node="context"/);
    assert.doesNotMatch(html, /data-node="detached"|data-node="done"/);
    ctx.GRAPH_LENS = 'phase'; ctx.GRAPH_SEARCH = 'source citation';
    assert.match(ctx.renderListView(), /data-node="done"/);
    assert.doesNotMatch(ctx.renderListView(), /data-node="open"/);
  });
  check('actual search and filter handlers refresh the compact list, and clear cancels debounce', () => {
    const before = listWrites;
    ctx.onGraphSearchInput('ready'); timer();
    assert.equal(listWrites, before + 1);
    assert.match(list.html, /data-node="ready"/);
    ctx.toggleGraphFilter('axiomOnly');
    assert.equal(listWrites, before + 2);
    assert.doesNotMatch(list.html, /data-node="ready"/);
    ctx.clearGraphSearch();
    assert.equal(timer, null);
    assert.match(list.html, /data-node="open"/);
    assert.equal(new URL(ctx.location.href).searchParams.has('graph-search'), false);
  });
  check('timeline toggle updates its permalink immediately', () => {
    ctx.renderProofTimeline = () => {};
    ctx.showTimeline = false; ctx.toggleTimeline();
    assert.equal(new URL(ctx.location.href).searchParams.get('timeline'), '1');
    ctx.toggleTimeline();
    assert.equal(new URL(ctx.location.href).searchParams.has('timeline'), false);
  });
}
console.log(passed + ' graph control checks passed' + (integrated ? ' (integrated client)' : ' (module; run --integrated after client patch)'));
