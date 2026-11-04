import assert from 'node:assert/strict';
import vm from 'node:vm';
const { CLIENT_APP_JS } = await import(process.env.PHYSPROOF_CLIENT_MODULE || '../dashboard/src/html/client-app.js');

// Read the evaluated template exported to the browser, then exercise the real
// Live renderer and retained vitals renderer. Only unrelated panels are stubbed.
new vm.Script(CLIENT_APP_JS);
function functionSource(name) {
  const start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  assert.ok(start >= 0, 'Production function exists: ' + name);
  const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function /);
  return CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next);
}
const instant = Date.parse('2026-10-13T23:00:00Z');
const snapshot = {
  schema_version: 2, session_id: '955', session_state: 'active',
  session_started_at: '2026-10-13T22:50:00Z', session_ended_at: null,
  session_elapsed_min: 8, session_clock_source: 'dated-session-events',
  ts: '2026-10-13T22:58:00Z', received_at: '2026-10-13T22:59:30Z',
  session_proofs: 2, proof_velocity_h: 15, harness_metrics_status: 'unverified',
  active_agents: null, total_agents: null, build_status: 'clean', sorrys_open: 9,
};
function harness(changes = {}, options = {}) {
  let clock = instant;
  class FixedDate extends Date { static now() { return clock; } }
  const content = { innerHTML: '' }, elapsedSlot = { innerHTML: '' };
  const context = vm.createContext({
    appData: { state: { sorry_db: { session: options.current ?? 955, stats: {}, sorrys: [] } }, sessions: options.sessions || [], events: options.events || [], sessionVitals: { ...snapshot, ...changes } },
    SC: { session: options.selected || '', investigation: options.investigation || '', data: {} },
    _fullSessionIndex: [], Date: FixedDate, Number, console, intelData: {}, currentView: 'live',
    document: { getElementById: id => id === 'session-elapsed-vitals' ? elapsedSlot : content, querySelectorAll: () => [], addEventListener() {} }, window: {},
    esc: x => String(x).replaceAll('&', '&amp;').replaceAll('"', '&quot;').replaceAll('<', '&lt;'),
    refreshLiveActivity() {}, scCaptureReading() {}, scMergeEvents: x => x, scAttributeEvents: x => x, scFilterEvents: () => [],
    feedLensOf: () => 'all', rebuildTargetFileMaps() {}, renderTelemetryHeader: () => '', renderProgressSummary: () => '', renderRoadmapSummary: () => '',
    scControls: () => '', renderLiveSubnavHtml: () => '', scContextPanel: () => '', renderSvgGallery: () => '', renderProjectArt: () => '',
    scResearchContext: () => '', scResearchReflectionStatus: () => '',
    scFilterHeartbeats: () => [], heartbeatsData: null,
    _ensureFullSessionIndex() {}, scSessionAllowed: () => false, ppFeedLensPills: () => '', renderInverterWidget: () => '', renderSysmetricsWidget: () => '',
    scRenderEventGroups: () => '', ppThreadKey() {}, renderHeartbeatsPanel: () => '', ensureHeartbeats() {}, scRestoreReading() {}, scEnsureContinuity() {},
  });
  for (const name of ['ppVitalsSessionId', 'ppVitalsUtcMs', 'ppVitalsCurrentSession', 'ppSessionVitalsState', 'renderSessionElapsedVitals', 'renderJournalHeaderVitals', 'renderLiveView', 'refreshSessionElapsedVitals', 'updateRelativeTimes']) {
    vm.runInContext(functionSource(name), context);
  }
  return {
    context,
    advance(ms) { clock += ms; },
    live() { context.renderLiveView(); return content.innerHTML; },
    header() { return context.renderJournalHeaderVitals(); },
    tick() { context.updateRelativeTimes(); return elapsedSlot.innerHTML; },
  };
}
let passed = 0;
function check(name, fn) { fn(); passed++; console.log('PASS ' + name); }
function unavailable(changes, options) {
  const h = harness(changes, options), html = h.live();
  assert.match(html, /Elapsed unavailable/);
  assert.doesNotMatch(html, /NaN|Infinity|1387m|23h 7m/);
  assert.doesNotMatch(h.header(), /[0-9]+ recorded proof events|[0-9]+\.[0-9]+\/hr/);
}
check('Live displays numbered project elapsed from measurement/start, not receipt age', () => {
  const h = harness(); assert.match(h.live(), /Session 955/); assert.match(h.live(), />10m</);
  h.advance(60000); assert.match(h.live(), />11m</);
  assert.match(h.header(), /2 recorded proof events/); assert.match(h.header(), /15\.0\/hr/);
  assert.match(h.header(), /clean/); assert.match(h.header(), /9 open/);
});
check('completed session clock freezes', () => {
  const h = harness({session_state: 'completed', session_ended_at: '2026-10-13T22:57:00Z', session_elapsed_min: 7});
  assert.match(h.live(), />7m \(completed\)</); h.advance(300000); assert.match(h.live(), />7m \(completed\)</);
});
check('legacy conversation-age payload cannot appear as project elapsed', () => unavailable({schema_version: undefined, session_id: undefined, session_elapsed_min: 1387}));
check('missing and unknown clock remains unavailable', () => {
  unavailable({session_state:'unknown',session_started_at:null,session_elapsed_min:null,session_proofs:null,proof_velocity_h:null});
  unavailable({session_elapsed_min:null}); unavailable({session_clock_source:'transcript-mtime'});
});
check('fresh delivery does not renew queued old measurement', () => unavailable({session_started_at:'2026-10-13T21:50:00Z',session_elapsed_min:30,ts:'2026-10-13T22:20:00Z',received_at:'2026-10-13T22:59:59Z'}));
check('stale delivery is unavailable', () => unavailable({received_at:'2026-10-13T22:20:00Z'}));
check('future, malformed, non-UTC and impossible timestamps are unavailable', () => {
  for (const key of ['ts','received_at','session_started_at']) for (const value of [null,'invalid','2026-10-14T00:00:00Z','2026-10-13T22:58:00','2026-02-30T22:58:00Z','2026-10-13T16:58:00-06:00']) unavailable({[key]:value});
});
check('invalid elapsed and inconsistent clock states are unavailable', () => {
  for (const value of [null,-1,NaN,Infinity,'8',8.5,1387]) unavailable({session_elapsed_min:value});
  unavailable({session_state:'completed',session_ended_at:null});
  unavailable({session_state:'completed',session_ended_at:'2026-10-13T22:49:00Z'});
  unavailable({session_state:'completed',session_ended_at:'2026-10-13T22:59:00Z'});
  unavailable({session_ended_at:'2026-10-13T22:57:00Z'});
  unavailable({received_at:'2026-10-13T22:57:59Z'});
});
check('mismatched or missing published session cannot inherit timing/proofs', () => {
  unavailable({}, {current:954}); unavailable({}, {current:956}); unavailable({}, {current:0});
  for (const value of [null,'-1','955oops','0955',955,'9007199254740992']) unavailable({session_id:value});
});
check('fresh attributed start supplies current id before first journal push', () => {
  const e={type:'session_start',session_id:'955',target:'session_955',timestamp:'2026-10-13T22:50:00Z'};
  assert.match(harness({}, {current:954,events:[e]}).live(), />10m</);
  for (const changed of [{session_id:'954'},{target:'session_954'},{timestamp:'2026-10-14T00:00:00Z'},{timestamp:'bad'}]) unavailable({}, {current:954,events:[{...e,...changed}]});
});
check('journal index can establish current id; ghost start cannot supersede it', () => {
  assert.match(harness({}, {current:954,sessions:[{id:'955'}]}).live(), />10m</);
  const ghost={type:'session_start',session_id:'9999',target:'session_9999',timestamp:'2026-10-13T22:50:00Z'};
  assert.match(harness({}, {events:[ghost]}).live(), />10m</);
});
check('historical and investigation selection never inherit current metrics', () => {
  for (const options of [{selected:'954'},{investigation:'past-investigation'}]) {
    const h=harness({},options); assert.doesNotMatch(h.live(), /Session 955|Elapsed unavailable|>10m</); assert.equal(h.header(),'');
  }
  assert.match(harness({}, {selected:'955'}).live(), />10m</);
});
check('unverified harness fields cannot be presented as agents', () => {
  const h=harness({active_agents:4,total_agents:8}); assert.match(h.header(), /Agent metrics unavailable/); assert.doesNotMatch(h.header(), /4\/8 agents/);
});
check('known zero proofs differs from unknown count and rate', () => {
  const known=harness({session_proofs:0,proof_velocity_h:0}); assert.match(known.header(), /0 recorded proof events/); assert.match(known.header(), /0\.0\/hr/);
  for (const value of [null,-1,NaN,Infinity,'0']) {
    const h=harness({session_proofs:value,proof_velocity_h:value}); assert.match(h.header(),/Proof count unavailable/); assert.match(h.header(),/Rate unavailable/);
    assert.doesNotMatch(h.header(),/0 recorded proof events|0\.0\/hr|NaN|Infinity/);
  }
});
check('age ticker refreshes elapsed and completion without a full Live render', () => {
  const h=harness(); assert.match(h.live(), /id="session-elapsed-vitals"/);
  h.advance(60000); assert.match(h.tick(), />11m</);
  Object.assign(h.context.appData.sessionVitals, {session_state:'completed',session_ended_at:'2026-10-13T22:57:00Z',session_elapsed_min:7});
  assert.match(h.tick(), />7m \(completed\)</); h.advance(60000); assert.match(h.tick(), />7m \(completed\)</);
  h.advance(1800000); assert.match(h.tick(), /Elapsed unavailable/);
});
console.log(`${passed} session vitals UI checks passed`);
