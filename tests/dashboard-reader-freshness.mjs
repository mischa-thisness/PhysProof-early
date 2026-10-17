// Exercise shipped browser functions across successive publications, including
// deliberately reordered responses. No server, credentials or generated stores.
import assert from 'node:assert/strict';
import vm from 'node:vm';
import { CLIENT_APP_JS } from '../dashboard/src/html/client-app.js';
import { LEAN_REFS_JS } from '../dashboard/src/lib/lean-refs.js';

function fn(name) {
  let start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  if (start < 0) start = CLIENT_APP_JS.indexOf('\nasync function ' + name + '(');
  assert.ok(start >= 0, name + ' exists');
  const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function /);
  return CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next);
}
const tick = () => new Promise(resolve => setImmediate(resolve));
function requests() {
  const pending = [];
  return { pending, fetch(url, options) {
    return new Promise((resolve, reject) => pending.push({url, options, reject,
      reply(data, ok = true) { resolve({ok, status: ok ? 200 : 503, json: async () => data}); }}));
  }};
}
let failures = 0;
async function test(name, run) {
  try { await run(); console.log('PASS ' + name); }
  catch (e) { failures++; console.error('FAIL ' + name + ': ' + e.stack); }
}
function context(extra = {}) {
  const timers = [];
  const c = vm.createContext({console, Promise, Date, AbortController,
    setTimeout(fn, ms) { timers.push({fn, ms}); return timers.length; }, clearTimeout() {},
    window: {}, document: {getElementById: () => null, querySelector: () => null,
      querySelectorAll: () => [], addEventListener() {}}, ...extra});
  return {c, timers};
}
function intelligence() {
  const net = requests(), paints = [];
  const {c, timers} = context({fetch: net.fetch, appData: {}, currentView: 'live',
    _mergeIntelTrustIntoNodes() {}, _mergeIntelFrontierIntoNodes() {},
    ppRerenderStatsRow() { paints.push(c.intelData.revision); }, refreshHardNowChip() {}});
  vm.runInContext(fn('loadIntelData') + '\n' + fn('_intelRetryOnce'), c);
  Object.assign(c, {intelData: null, _intelDataPromise: null, _intelRequestId: 0});
  return {c, net, paints, timers};
}
await test('late intelligence success cannot replace a newer publication', async () => {
  const {c, net, paints} = intelligence();
  const old = c.loadIntelData(), current = c.loadIntelData(true);
  net.pending[1].reply({revision: 'new'}); await current;
  net.pending[0].reply({revision: 'old'}); await old;
  assert.equal(c.intelData.revision, 'new'); assert.deepEqual(paints, ['new']);
});
await test('late intelligence failure cannot clear the current request or schedule a stale retry', async () => {
  const {c, net, timers} = intelligence();
  const old = c.loadIntelData(), current = c.loadIntelData(true);
  net.pending[1].reply({revision: 'new'}); await current;
  net.pending[0].reject(new Error('old request failed')); await old;
  assert.equal(c.intelData.revision, 'new');
  assert.equal(c._intelDataPromise, current); assert.equal(timers.length, 0);
});
await test('a scheduled intelligence retry expires when a newer request starts', async () => {
  const {c, net, timers} = intelligence();
  const old = c.loadIntelData(); net.pending[0].reject(new Error('offline')); await old;
  const current = c.loadIntelData(true); net.pending[1].reply({revision: 'new'}); await current;
  timers.find(t => t.ms === 5000).fn();
  assert.equal(net.pending.length, 2);
});
function state(sync) { return {lastSync: sync, sessionsSig: 'sessions', state: {sorry_db: {}},
  sessions: [], events: [], history: [{}]}; }
function poll() {
  const calls = {intel: [], progress: [], panel: [], refs: [], detail: 0, errors: []};
  const {c, timers} = context({appData: state('S1'), currentView: 'graph', selectedNode: null,
    window: {_stateHydrated: true, _svgPopupWired: true,
      PPLeanRefs: {refresh(cb) { calls.refs.push(true); if (cb) cb(true); }}},
    fetch: async () => ({ok: true, json: async () => c.response}),
    _clearStaleDataNotice() {}, _showStaleDataNotice(e) { calls.errors.push(e.message); },
    _schedulePanelData() {}, loadPanelData(force) { calls.panel.push(force); },
    loadIntelData(force) { calls.intel.push(force); return new Promise(() => {}); },
    poLoad(force) { calls.progress.push(force); }, refreshTelemetry() {}, updateGaugeAgeLabels() {},
    updateRelativeTimes() {}, syncAPP() {}, buildNodes() {}, _tryOpenNodeFromHash() {},
    renderHeader() {}, renderStats() {}, _svgGraphActive: () => false, renderCurrentView() {},
    updateToggleIcon() {}, renderLazyJournalContent() {},
    refreshSelectedDetail() { calls.detail++; }});
  vm.runInContext(fn('fetchData'), c);
  return {c, calls, timers};
}
await test('both lite and full publication changes invalidate auxiliary readers; idle polls do not', async () => {
  const {c, calls} = poll();
  c.response = {...state('S2'), lite: true}; await c.fetchData();
  c.response = state('S3'); await c.fetchData();
  c.response = {...state('S3'), lite: true}; await c.fetchData();
  assert.deepEqual(calls.errors, []);
  assert.deepEqual(calls.intel, [true, true]); assert.deepEqual(calls.progress, [true, true]);
  assert.deepEqual(calls.panel, [true, true]); assert.deepEqual(calls.refs, [true, true]);
});
await test('desktop selected detail refreshes when graph geometry is unchanged', async () => {
  const {c, calls} = poll();
  const graph = {scrollLeft: 1, scrollTop: 2};
  c.document.querySelector = s => s === '.graph-wrap' ? graph : null;
  c._svgGraphActive = () => true; c._graphDataSignature = () => 'unchanged';
  c.window._lastGraphSig = 'unchanged'; c.selectedNode = {id: 'A'};
  c.response = state('S1'); await c.fetchData();
  assert.deepEqual(calls.errors, []); assert.equal(calls.detail, 1);
});
await test('rebuilding nodes rebinds selection to current metadata and clears removed nodes', () => {
  const {c} = context({FALLBACK_NODES: [], NODE_LAYOUT: {}, VALIDATION_PHASE_MAP: {}, selectedNode: {id: 'A', label: 'old'},
    deriveSemanticAxes: () => ({}), inlineMd() {}, appData: null,
    CRITICAL_PATH: [], CRITICAL_PATH_ITFROMBIT: [], CRITICAL_PATH_SPECTRAL_BRIDGE: [],
    _computeGraphDerivedScalars() {}});
  const start = CLIENT_APP_JS.indexOf('\nfunction buildNodes(');
  vm.runInContext(CLIENT_APP_JS.slice(start, CLIENT_APP_JS.indexOf('\n// Critical path definitions', start)), c);
  c.buildNodes([{id: 'A', label: 'new', status: 'done'}], []);
  assert.equal(c.selectedNode, c.NODE_MAP.A); assert.equal(c.selectedNode.label, 'new');
  c.buildNodes([{id: 'B', label: 'other'}], []); assert.equal(c.selectedNode, null);
});
function panel() {
  const net = requests(); let paints = 0;
  const {c, timers} = context({fetch: net.fetch, selectedNode: {id: 'A'},
    renderDetail() { paints++; }, refreshSelectedDetail() { paints++; }});
  vm.runInContext(fn('_schedulePanelData') + '\n' + fn('loadPanelData'), c);
  Object.assign(c, {_panelDataInFlight: null, _panelDataScheduled: false, _panelRequestId: 0,
    _panelRefreshNeeded: false, _panelRetryAt: 0,
    refData: {revision: 'old'}, narrativeData: {revision: 'old'}});
  return {c, net, timers, paints: () => paints};
}
await test('published node references and narratives refresh without clearing last good data', async () => {
  const {c, net} = panel();
  c.loadPanelData(true);
  assert.equal(c.refData.revision, 'old'); assert.equal(net.pending.length, 2);
  net.pending.forEach(r => r.reply({revision: 'new'})); await tick();
  assert.equal(c.refData.revision, 'new'); assert.equal(c.narrativeData.revision, 'new');
  c.loadPanelData(); assert.equal(net.pending.length, 2, 'ordinary calls use the cache');
});
await test('older panel responses cannot overwrite a later refresh', async () => {
  const {c, net} = panel();
  c.loadPanelData(true); c.loadPanelData(true);
  assert.equal(net.pending.length, 4);
  net.pending.slice(2).forEach(r => r.reply({revision: 'new'})); await tick();
  net.pending.slice(0, 2).forEach(r => r.reply({revision: 'stale'})); await tick();
  assert.equal(c.refData.revision, 'new'); assert.equal(c.narrativeData.revision, 'new');
});
await test('failed panel refresh retains data and retries after backoff', async () => {
  const {c, net} = panel(); c.loadPanelData(true);
  assert.equal(net.pending.length, 2);
  net.pending.forEach(r => r.reject(new Error('offline'))); await tick();
  assert.equal(c.refData.revision, 'old'); assert.equal(c.narrativeData.revision, 'old');
  c.loadPanelData(); assert.equal(net.pending.length, 2);
  c._panelRetryAt = 0; c.loadPanelData();
  assert.equal(net.pending.length, 4, 'failed refresh stays pending even with a populated cache');
});
function refsHarness() {
  const net = requests();
  const {c, timers} = context({fetch: net.fetch, document: {readyState: 'loading',
    body: {querySelectorAll: () => []}, addEventListener() {}}});
  vm.runInContext(LEAN_REFS_JS, c);
  return {refs: c.window.PPLeanRefs, net, timers};
}
const idx = line => ({f: ['PhysProof/A.lean'], ns: ['A'], o: [[[line, 't', 'result', 0]]]});
await test('declaration index refresh updates source locations and rejects late responses', async () => {
  const {refs, net} = refsHarness();
  refs.load(); net.pending[0].reply(idx(10)); await tick();
  assert.equal(refs.resolveDecl('A.result').line, 10);
  refs.refresh(); refs.refresh();
  assert.equal(refs.resolveDecl('A.result').line, 10, 'old index remains usable during refresh');
  net.pending[2].reply(idx(30)); await tick();
  net.pending[1].reply(idx(20)); await tick();
  assert.equal(refs.resolveDecl('A.result').line, 30);
});
await test('declaration index recovers from first-load failure on publication refresh', async () => {
  const {refs, net} = refsHarness();
  refs.load(); net.pending[0].reply({}, false); await tick(); assert.equal(refs.isReady(), false);
  refs.refresh(); net.pending[1].reply(idx(40)); await tick();
  assert.equal(refs.resolveDecl('A.result').line, 40);
});
await test('malformed index keeps the old lookup maps; bounded retry repaints the waiting reader', async () => {
  const {refs, net, timers} = refsHarness(), notifications = [];
  refs.load(); net.pending[0].reply(idx(10)); await tick();
  refs.refresh(ok => notifications.push(ok));
  net.pending[1].reply({f: ['PhysProof/A.lean'], o: [null]}); await tick();
  assert.equal(refs.resolveDecl('A.result').line, 10);
  assert.equal(refs.index().o[0][0][0], 10);
  timers.find(t => t.ms === 5000).fn();
  net.pending[2].reply(idx(20)); await tick();
  assert.equal(refs.resolveDecl('A.result').line, 20); assert.deepEqual(notifications, [true]);
});
await test('declaration retry is bounded and an older retry cannot supersede a new publication', async () => {
  const {refs, net, timers} = refsHarness(), notifications = [];
  refs.refresh(ok => notifications.push(ok)); net.pending[0].reply({}, false); await tick();
  timers.find(t => t.ms === 5000).fn();
  net.pending[1].reply({}, false); await tick();
  assert.equal(timers.filter(t => t.ms === 5000).length, 1); assert.deepEqual(notifications, [false]);
  refs.refresh(); net.pending[2].reply({}, false); await tick();
  refs.refresh(); net.pending[3].reply(idx(50)); await tick();
  timers.filter(t => t.ms === 5000).at(-1).fn(); assert.equal(net.pending.length, 4);
});
await test('detail refresh preserves the outer phone drawer scroll and clears a removed selection', () => {
  const panel = {scrollTop: 70, innerHTML: 'old'}, drawer = {scrollTop: 90}, content = {innerHTML: 'old', scrollTop: 0};
  const els = {'detail-panel': panel, 'detail-drawer': drawer, 'detail-drawer-content': content};
  const {c} = context({selectedNode: {id: 'A'}, document: {
    getElementById: id => els[id], querySelector: () => drawer},
    renderDetail() { panel.innerHTML = c.selectedNode ? 'new' : 'empty'; panel.scrollTop = 0; },
    renderDetailInDrawer() { content.innerHTML = panel.innerHTML; drawer.scrollTop = 0; }});
  vm.runInContext(fn('refreshSelectedDetail'), c); c.refreshSelectedDetail();
  assert.equal(panel.scrollTop, 70); assert.equal(drawer.scrollTop, 90); assert.equal(content.innerHTML, 'new');
  c.selectedNode = null; c.refreshSelectedDetail(); assert.equal(content.innerHTML, 'empty');
});

if (process.argv.includes('--browser')) await test('browser prose links move, disappear and appear after a declaration refresh', async () => {
  const {default: puppeteer} = await import('puppeteer');
  const browser = await puppeteer.launch({headless: true, args: ['--no-sandbox', '--disable-dev-shm-usage',
    '--disable-gpu', '--use-gl=swiftshader']});
  try {
    const page = await browser.newPage();
    await page.setContent('<p><code id="moved" title="Authored hint">A.result</code> '
      + '<code id="gone" title="Original" tabindex="7">A.removed</code> <code id="added">A.added</code></p>');
    await page.evaluate(() => {
      window.indexData = {f: ['PhysProof/A.lean'], ns: ['A'], o: [[[10, 't', 'result', 0], [11, 't', 'removed', 0]]]};
      window.fetch = async () => ({ok: true, json: async () => window.indexData});
    });
    await page.addScriptTag({content: LEAN_REFS_JS});
    await page.evaluate(() => new Promise(resolve => window.PPLeanRefs.load(resolve)));
    await page.evaluate(() => {
      window.PPLeanRefs.enhance(document.body);
      window.indexData = {f: ['PhysProof/A.lean'], ns: ['A'], o: [[[30, 't', 'result', 0], [40, 't', 'added', 0]]]};
      return new Promise(resolve => window.PPLeanRefs.refresh(resolve));
    });
    const actual = await page.evaluate(() => ['moved','gone','added'].map(id => {
      const e = document.getElementById(id); return {id, linked: e.classList.contains('lean-ref'),
        line: e.getAttribute('data-lean-line'), title: e.title, tab: e.getAttribute('tabindex')};
    }));
    assert.equal(actual[0].line, '30'); assert.equal(actual[2].line, '40');
    assert.equal(actual[1].linked, false); assert.equal(actual[1].line, null);
    assert.equal(actual[1].title, 'Original'); assert.equal(actual[1].tab, '7');
  } finally { await browser.close(); }
});
process.exitCode = failures ? 1 : 0;
