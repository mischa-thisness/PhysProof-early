#!/usr/bin/env node
// Offline regressions for the SPA client (dashboard/src/html/client-app.js),
// each run against the production function text in CLIENT_APP_JS:
//   - the artwork gallery collects the artwork the data carries (.svg, a
//     session's closing artwork inside a feed event, and the older journals
//     fetched on demand) and renders it sanitized; a session it does not hold
//     is fetched and shown, and newer heartbeats leave the shown artwork alone
//     once the user has moved;
//   - heartbeats revalidate (cache:'no-cache') so the Worker's 304s apply;
//   - the palette's inlined glossary keeps exactly the fields its reader uses,
//     and the real palette renders identical results from it and from the
//     full index; its rows carry ids and the input names the selected one as
//     its aria-activedescendant;
//   - the markdown modals render only a successful response and retry after
//     a failure, back under "Loading...";
//   - /api/state hydration across a sync (fetchData). /api/sync stamps
//     state.synced_at, last-sync and the newest history row with one instant,
//     and KV propagates each key on its own, so a full body can pair a new
//     lastSync with an older state or history; lite polls refetch the full
//     body only when lastSync or the sessions signature changes, so such a
//     pairing used to stay until the next sync. A full body whose stamps agree
//     hydrates the client; one whose stamps disagree keeps it unhydrated with
//     lite polls, and one full refetch follows after the edge's ~60 s copy
//     expires, past the HTTP cache, a bounded number of times per lastSync
//     (the give-up is reported). A new publication cancels a pending refetch,
//     and a full body is applied even when only the Live feed changed. End to
//     end, with the real Worker handler over an edge that caches each key for
//     60 s and a browser cache that revalidates by ETag: a second visitor's
//     read before a sync used to pin the new stamp over the old state.
import assert from 'node:assert/strict';
import vm from 'node:vm';
const { CLIENT_APP_JS } = await import(process.env.PHYSPROOF_CLIENT_MODULE || '../dashboard/src/html/client-app.js');
import { GLOSSARY_INDEX } from '../dashboard/src/lib/glossary-index.js';
import { handleApiRequest } from '../dashboard/src/api/routes.js';
import { createLiveEventFixture } from './live-event-store.mjs';

function functionSource(name) {
  let start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  if (start < 0) start = CLIENT_APP_JS.indexOf('\nasync function ' + name + '(');
  assert.ok(start >= 0, 'Production function exists: ' + name);
  const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function /);
  return CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next);
}
function sourceBetween(from, to) {
  const start = CLIENT_APP_JS.indexOf(from), end = CLIENT_APP_JS.indexOf(to, start);
  assert.ok(start >= 0 && end > start, 'Production source exists: ' + from.trim());
  return CLIENT_APP_JS.slice(start, end);
}
const esc = x => String(x || '').replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
let passed = 0;

// ---- Artwork gallery ------------------------------------------------------
{
  // Entry shapes as /api/heartbeats and /api/state carry them (2026-10-31).
  const art = (id, w, h) => '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ' + w + ' ' + h + '"><text>' + id + '</text></svg>';
  const heartbeats = { entries: [
    { n: 812, label: '812', subagent: '', date: '2026-10-31', time: '20:00', session: '1025', title: 'Latest', authorship: 'Claude', body_md: 'Body.', svg: art('hb812', 900, 300), haiku: 'a\nb\nc' },
    { n: 811, label: '811', date: '2026-10-31', session: '1024', title: 'No artwork', body_md: 'Prose only.' },
    { n: 760, label: '760', session: '1022', title: 'Same session as a feed artwork', svg: art('hb760', 900, 300) },
    { n: 700, label: '700', session: '900', title: 'Legacy', svg_variants: { grad: { desktop: art('hb700', 900, 300) } } },
  ] };
  const sessions = [{ id: '1024', goal: 'Session goal', svg: art('s1024', 900, 300) }, { id: '1023', goal: 'No art' }];
  // Older journals fetched through /api/session/:id when expanded.
  const fetchedSessions = { 880: { id: '880', goal: 'No art either' }, 900: { id: '900', goal: 'Older journal', svg: art('s900', 900, 300) } };
  const events = [
    { type: 'insight', target: 'session_01022', message: 'Closing art ' + art('ev1022', 900, 300) + ' tail' },
    { type: 'insight', target: 'session_1024', message: art('dup1024', 460, 820) },
    { type: 'insight', target: 'session_1021', message: '<svg viewBox="0 0 900 300"><text>cut' },
    { type: 'insight', target: 'session_1020', message: art('briefing', 900, 70) },
  ];
  const sanitized = [], requests = [];
  let heartbeatsArrive = null;
  const stage = { innerHTML: '', contains: () => false };
  const ctx = vm.createContext({
    heartbeatsData: heartbeats, appData: { sessions, events }, _fetchedSessions: fetchedSessions, window: {}, esc,
    scEventMessage: e => String(e.message || ''),
    ppSanitizeSvg: svg => { sanitized.push(svg); return '<!--clean-->' + svg; },
    ppFocusKey: () => null, ppRefocus() {}, visibleFocusable: () => [],
    document: { getElementById: id => (id === 'art-lightbox-backdrop' ? stage : null), addEventListener() {}, body: { appendChild() {} } },
    fetchHeartbeats(cb) { heartbeatsArrive = cb; },
    // /api/session/1021: the session whose feed emission was cut off.
    fetch: url => { requests.push(url); return Promise.resolve({ ok: true, json: async () => ({ session: { id: '1021', goal: 'Cut off in the feed', svg: art('s1021', 900, 300) } }) }); },
  });
  for (const name of ['ppResolveDesktop', 'ppIsSessionArtSvg', '_collectArtworkItems', '_fillArtGallery', '_focusArtGallery', '_renderArtGalleryModal']) vm.runInContext(functionSource(name), ctx);
  vm.runInContext(sourceBetween('\nfunction _refillArtGallery(', '\nwindow.closeSessionArtGallery'), ctx);
  // Array.from: the vm's arrays carry another realm's prototype.
  const items = Array.from(ctx._collectArtworkItems());
  assert.deepEqual(items.map(i => i.key), ['hb-812', 'hb-760', 'hb-700', 'sess-1024', 'sess-900', 'sess-1022'],
    'heartbeat .svg (and legacy variants), session .svg (last 30, then fetched journals), and complete session art from the feed; no duplicates, truncated or briefing SVGs');
  assert.ok(items[0].svg.includes('hb812') && items[2].svg.includes('hb700') && items[5].svg.includes('ev1022') && !items[5].svg.includes('tail'));
  assert.equal(items[3].svg.includes('s1024'), true, 'the session entry wins over its feed duplicate');
  ctx._fillArtGallery('sess-1022');
  assert.equal(ctx.window._artGalleryIdx, 5, "a session key opens on that session's own artwork, not its heartbeat");
  assert.deepEqual(sanitized, [items[5].svg], 'the shown artwork goes through ppSanitizeSvg');
  assert.ok(stage.innerHTML.includes('<div class="art-lightbox-stage"><!--clean-->'), 'the stage holds the sanitized artwork');
  ctx._fillArtGallery('sess-900');
  assert.equal(ctx.window._artGalleryItems[ctx.window._artGalleryIdx].key, 'sess-900', "an older journal's artwork opens on itself, not on a heartbeat from that session");
  ctx._fillArtGallery('sess-1025');
  assert.equal(ctx.window._artGalleryIdx, 0, 'without its own artwork, a session opens on one of its heartbeats');
  const shown = () => ctx.window._artGalleryItems[ctx.window._artGalleryIdx].key;
  const settle = () => new Promise(r => setTimeout(r, 0));
  ctx.window.openSessionArtGallery('sess-1021');
  assert.deepEqual(requests, ['/api/session/1021'], 'a session the page holds no artwork for is fetched');
  assert.equal(typeof heartbeatsArrive, 'function', 'opening the gallery asks for the heartbeat artwork too');
  await settle();
  assert.equal(shown(), 'sess-1021', 'and the open gallery moves onto its artwork when it arrives');
  ctx.window.openSessionArtGallery('sess-1021');
  ctx.window.openSessionArtGallery('sess-1024');
  assert.equal(requests.length, 1, 'a session already held is not fetched');
  ctx.window.stepSessionArtGallery(1);
  const moved = shown();
  ctx.heartbeatsData = { entries: [{ n: 813, label: '813', session: '1026', svg: art('hb813', 900, 300) }].concat(heartbeats.entries) };
  heartbeatsArrive(ctx.heartbeatsData);
  assert.equal(shown(), moved, 'newer heartbeats leave the artwork the user moved to on stage');
  passed++;
}

// ---- Heartbeat revalidation ---------------------------------------------
{
  const declarations = CLIENT_APP_JS.slice(CLIENT_APP_JS.indexOf('var heartbeatsData ='), CLIENT_APP_JS.indexOf('var heartbeatsRetryAt =') + 'var heartbeatsRetryAt = 0;'.length);
  let options;
  const ctx = vm.createContext({
    Date, AbortController, Promise, setTimeout: () => 1, clearTimeout() {}, console: { warn() {} }, refreshHeartbeatsPill() {},
    document: { getElementById: () => null },
    fetch: (url, o) => { options = o; return Promise.resolve({ ok: true, json: async () => ({ entries: [] }) }); },
  });
  vm.runInContext(declarations + '\n' + functionSource('fetchHeartbeats'), ctx);
  await ctx.fetchHeartbeats(() => {});
  assert.equal(options.cache, 'no-cache', 'heartbeats revalidate (If-None-Match) instead of bypassing the HTTP cache');
  passed++;
}

// ---- Palette glossary -----------------------------------------------------
{
  const m = CLIENT_APP_JS.match(/\nvar glossarySearchIndex = (\[.*\]);\n/);
  assert.ok(m, 'the palette glossary is inlined');
  const inlined = JSON.parse(m[1]);
  assert.deepEqual(inlined, GLOSSARY_INDEX.map(({ id, title, aliases, definition }) => ({ id, title, aliases, definition })),
    'the inlined palette glossary is the four-field projection of the full index');
  const results = { innerHTML: '', querySelectorAll: () => [] };
  const input = { attrs: {}, setAttribute(k, v) { this.attrs[k] = String(v); }, removeAttribute(k) { delete this.attrs[k]; } };
  function palette(index, query) {
    const ctx = vm.createContext({
      glossarySearchIndex: index, PP_MORE_ROUTES: [], PP_PAPERS: [], PP_DOCS: [], NODES: [], appData: null, window: {}, esc,
      // The slice also carries the top-level Cmd-K key binding after the function.
      document: { getElementById: id => (id === 'cmdk-results' ? results : id === 'cmdk-input' ? input : { id }), addEventListener() {} },
    });
    vm.runInContext(functionSource('renderCommandPaletteResults'), ctx);
    ctx.renderCommandPaletteResults(query);
    return results.innerHTML;
  }
  const queries = ['', 'a', 'sorry', 'sorry-db', 'spectral', 'gap', 'mass gap', 'lean', 'axiom', 'yang', 'mills', 'honest', 'witness',
    'kernel', 'proof', 'atlas', 'validation', 'entropy', 'bell', 'chsh', 'darwinism', 'quantum', 'operator', 'hilbert', 'gauge',
    'lattice', 'wilson', 'effort', 'trust', 'permanent', 'pillar', 'landauer', 'it from bit', 'admission', 'ledger', 'zz-no-match-zz'];
  let matched = 0;
  for (const q of queries) {
    const full = palette(GLOSSARY_INDEX, q);
    assert.equal(palette(inlined, q), full, 'palette results differ for ' + JSON.stringify(q));
    if (full.includes('data-href="/glossary#')) matched++;
  }
  assert.ok(matched >= 30, 'at least 30 queries reach glossary rows (' + matched + ')');
  // Focus stays in the input, so assistive tech follows the highlighted row
  // through the input's aria-activedescendant, which must name a real row.
  const rows = palette(GLOSSARY_INDEX, 'gap');
  const ids = [...rows.matchAll(/<div role="option" id="(cmdk-opt-\d+)"/g)].map(x => x[1]);
  assert.equal(new Set(ids).size, (rows.match(/role="option"/g) || []).length, 'every row has its own id');
  assert.match(rows, /^<div role="option" id="cmdk-opt-0" aria-selected="true"/, 'the first row starts selected');
  assert.equal(input.attrs['aria-activedescendant'], 'cmdk-opt-0', 'the input names the selected row');
  palette(GLOSSARY_INDEX, 'zz-no-match-zz');
  assert.equal(input.attrs['aria-activedescendant'], undefined, 'with no rows the input names none');
  console.log('  palette: ' + queries.length + ' queries identical, ' + matched + ' with glossary rows');
  passed++;
}

// ---- Markdown modal loader ------------------------------------------------
{
  const body = { innerHTML: 'Loading README.md...' };
  let replies = [], calls = 0;
  const ctx = vm.createContext({
    esc, renderMd: t => '<p>' + t + '</p>',
    document: { getElementById: id => (id === 'readme-body' ? body : null) },
    fetch: () => { calls++; const reply = replies.shift(); return reply ? reply() : Promise.reject(new Error('unexpected request')); },
  });
  vm.runInContext('var mdModalState = {};\n' + functionSource('loadMarkdownModal') + '\n' + functionSource('loadReadme'), ctx);
  const settle = () => new Promise(r => setTimeout(r, 0));
  replies.push(async () => ({ ok: false, status: 500, text: async () => 'Internal error' }));
  ctx.loadReadme(); ctx.loadReadme(); await settle();
  assert.equal(calls, 1, 'one request while loading');
  assert.match(body.innerHTML, /Could not load README\.md/, 'an error status is not rendered as the document');
  replies.push(async () => { throw new Error('offline'); });
  ctx.loadReadme();
  assert.equal(body.innerHTML, 'Loading README.md...', 'a retry replaces the failure note');
  await settle();
  assert.equal(calls, 2, 'reopening after a failure tries again');
  assert.match(body.innerHTML, /Could not load README\.md/);
  replies.push(async () => ({ ok: true, status: 200, text: async () => 'Hello' }));
  ctx.loadReadme(); await settle();
  assert.equal(body.innerHTML, '<p>Hello</p>');
  ctx.loadReadme(); await settle();
  assert.equal(calls, 3, 'a loaded document is not fetched again');
  passed++;
}

// ---- /api/state pairing across a sync ------------------------------------
{
  const step = name => console.log('  state pairing: ' + name);
  // fetchData in a vm whose timers and 5 s poll loop run on a virtual clock.
  // Every fetchData call is tracked, so a step ends only when the polls and
  // refetches it started have finished.
  function client(fetchImpl, { view = 'graph', extra = {} } = {}) {
    const sim = { now: 0, timers: [], seq: 0, pending: [], fetches: [], warns: [], errors: [] };
    const ctx = vm.createContext({
      window: { _svgPopupWired: true }, appData: null, currentView: view, selectedNode: null, Promise, Date,
      console: { log() {}, error: (...a) => sim.errors.push(a.join(' ')), warn: (...a) => sim.warns.push(a.join(' ')) },
      // 1000 ms is fetchData's wait before retrying a failed request: run it at
      // once, so an error surfaces in sim.errors instead of stalling the clock.
      setTimeout: (fn, ms) => { if (ms === 1000) { fn(); return 0; } const id = ++sim.seq; sim.timers.push({ id, at: sim.now + ms, ms, fn }); return id; },
      clearTimeout: id => { sim.timers = sim.timers.filter(t => t.id !== id); },
      fetch: (url, init) => { sim.fetches.push({ url, init, at: sim.now, lite: url.includes('&lite=1') }); return fetchImpl(url, init); },
      document: { querySelector: () => null, querySelectorAll: () => [], getElementById: () => null, addEventListener() {},
        createElement: () => ({ style: {}, setAttribute() {}, appendChild() {} }) },
      _clearStaleDataNotice() {}, _schedulePanelData() {}, loadPanelData() {}, _showStaleDataNotice: e => sim.errors.push(e.message),
      refreshTelemetry() {}, updateGaugeAgeLabels() {}, updateRelativeTimes() {}, scEnsureContinuity() {}, ensureHeartbeats() {},
      loadIntelData: () => Promise.resolve(), poLoad() {}, buildNodes() {}, _tryOpenNodeFromHash() {},
      renderHeader() {}, renderStats() {}, _svgGraphActive: () => false, renderCurrentView() {},
      updateToggleIcon() {}, renderLazyJournalContent() {},
      __track: p => sim.pending.push(p),
      ...extra,
    });
    vm.runInContext(functionSource('fetchData') + '\nvar __fetchData = fetchData;\nfetchData = function(r) { var p = __fetchData(r); __track(p); return p; };', ctx);
    async function drain() { while (sim.pending.length) await Promise.all(sim.pending.splice(0)); }
    return {
      sim, ctx,
      get window() { return ctx.window; }, get app() { return ctx.appData; },
      full: () => sim.fetches.filter(f => !f.lite),
      settleTimers: () => sim.timers.filter(t => t.ms >= 1000),
      async poll() { ctx.fetchData(); await drain(); },
      // Advance to `until` ms, firing due timers (first, on a tie) and a poll
      // every `every` ms (0: no poll loop).
      async run(until, every = 5000) {
        for (;;) {
          const nextPoll = every ? (Math.floor(sim.now / every) + 1) * every : Infinity;
          const timer = sim.timers.reduce((a, t) => (!a || t.at < a.at ? t : a), null);
          const at = Math.min(nextPoll, timer ? timer.at : Infinity);
          if (at > until) { sim.now = until; return; }
          sim.now = at;
          if (timer && timer.at === at) { sim.timers = sim.timers.filter(t => t !== timer); timer.fn(); } else ctx.fetchData();
          await drain();
        }
      },
    };
  }

  // A scripted Worker: full and lite bodies shaped as GET /api/state builds them.
  const L0 = '2026-11-01T11:00:00.000Z', L1 = '2026-11-01T12:01:50.000Z', L2 = '2026-11-01T12:30:00.000Z';
  function server(s) {
    s.events = s.events || [{ type: 'insight', timestamp: L0, received_at: L0 }];
    const fetch = async url => {
      const lite = url.includes('&lite=1');
      const body = lite
        ? { lite: true, lastSync: s.lastSync, lastActivity: L0, events: s.events, sessionsSig: 'sig' }
        : { lastSync: s.lastSync, lastActivity: L0, events: s.events, sessionsSig: 'sig', sessions: [],
            state: s.stateAt === undefined ? { sorry_db: {}, synced_at: null } : { sorry_db: { stats: { done: s.done || 0 } }, synced_at: s.stateAt },
            history: s.historyAt === undefined ? [] : [{ timestamp: L0 }, { timestamp: s.historyAt }] };
      return { ok: true, status: 200, json: async () => structuredClone(body) };
    };
    return { s, fetch };
  }
  const noCacheMode = f => !(f.init && f.init.cache);

  // 1. Agreeing stamps hydrate at once; the polls after go lite.
  {
    const { fetch } = server({ lastSync: L1, stateAt: L1, historyAt: L1 });
    const c = client(fetch);
    await c.poll();
    assert.equal(c.full().length, 1);
    assert.ok(noCacheMode(c.full()[0]), 'a first load uses the default cache mode');
    assert.equal(c.window._stateHydrated, true);
    assert.equal(c.settleTimers().length, 0, 'no refetch is scheduled');
    await c.run(60000);
    assert.equal(c.full().length, 1, 'every later poll is lite');
    assert.deepEqual(c.sim.errors, []); assert.deepEqual(c.sim.warns, []);
    // A namespace that never synced (no stamp, defaultState) and an empty
    // history are no disagreement either.
    for (const s of [{ lastSync: null }, { lastSync: L1, stateAt: L1 }]) {
      const c2 = client(server(s).fetch);
      await c2.poll();
      assert.equal(c2.window._stateHydrated, true, JSON.stringify(s));
      assert.equal(c2.settleTimers().length, 0);
    }
    step('a full body whose stamps agree hydrates the client and polls go lite');
  }

  // 2. state.synced_at or the newest history row behind lastSync: the body is
  // applied, the client stays unhydrated, polls stay lite (no 3 MB fetch every
  // 5 s), and one full refetch follows after about a minute, past the HTTP cache.
  for (const [what, init] of [['state', { stateAt: L0, historyAt: L1 }], ['history', { stateAt: L1, historyAt: L0 }]]) {
    const { s, fetch } = server({ lastSync: L1, done: 650, ...init });
    const c = client(fetch);
    await c.poll();
    assert.equal(c.window._stateHydrated, false, what + ' behind: not hydrated');
    assert.equal(c.app.lastSync, L1, what + ' behind: the newest body is still applied');
    const timers = c.settleTimers();
    assert.equal(timers.length, 1, what + ' behind: one refetch is scheduled');
    assert.ok(timers[0].ms >= 60000 && timers[0].ms <= 120000, what + ' behind: the refetch waits out a 60 s edge cache (' + timers[0].ms + ' ms)');
    await c.run(timers[0].at - 1);
    assert.equal(c.full().length, 1, what + ' behind: the polls while it waits are lite');
    assert.ok(c.sim.fetches.length > 10);
    assert.ok(c.sim.fetches.every(noCacheMode), what + ' behind: and keep their HTTP revalidation (304s)');
    Object.assign(s, { stateAt: L1, historyAt: L1, done: 651 });
    await c.run(timers[0].at);
    const full = c.full();
    assert.equal(full.length, 2, what + ' behind: one full refetch');
    assert.equal(full[1].at, timers[0].at);
    assert.equal(full[1].init && full[1].init.cache, 'reload', what + ' behind: the refetch bypasses the HTTP cache');
    assert.equal(c.window._stateHydrated, true, what + ' behind: hydrated once the stamps agree');
    assert.equal(c.app.state.synced_at, L1); assert.equal(c.app.state.sorry_db.stats.done, 651);
    await c.run(timers[0].at + 60000);
    assert.equal(c.full().length, 2, what + ' behind: lite again afterwards');
    assert.deepEqual(c.sim.errors, []); assert.deepEqual(c.sim.warns, []);
  }
  step('a full body whose state or history is behind lastSync is refetched once, ~65 s later, past the HTTP cache');

  // 3. A disagreement that never heals (a sync whose history append failed) is
  // refetched a bounded number of times per lastSync, then shown with a
  // warning; a new lastSync gets a budget of its own.
  {
    const { s, fetch } = server({ lastSync: L1, stateAt: L1, historyAt: L0 });
    const c = client(fetch);
    await c.poll();
    await c.run(15 * 60000);
    const tries = c.full().length - 1;
    assert.ok(tries >= 1 && tries <= 5, 'bounded refetches (' + tries + ')');
    assert.ok(c.full().slice(1).every(f => f.init && f.init.cache === 'reload'));
    assert.equal(c.window._stateHydrated, true, 'given up: polls go lite');
    assert.equal(c.settleTimers().length, 0, 'nothing left scheduled');
    assert.equal(c.sim.warns.length, 1, 'the give-up is reported once');
    assert.match(c.sim.warns[0], new RegExp('stamps still disagree after ' + tries + ' refetches \\(lastSync ' + L1.replaceAll('.', '\\.') + ', state\\.synced_at ' + L1.replaceAll('.', '\\.') + '\\)'));
    const before = c.full().length;
    s.lastSync = L2; s.stateAt = L2; // history still behind
    await c.run(c.sim.now + 15 * 60000);
    assert.equal(c.full().length - before, 1 + tries, 'a new lastSync: its own full fetch and its own refetches');
    assert.equal(c.sim.warns.length, 2);
    assert.deepEqual(c.sim.errors, []);
  }
  step('refetches are bounded per lastSync and the give-up is reported');

  // 4. A publication seen while a refetch waits cancels it: the 80 ms fetch it
  // triggers is a full one, not swallowed into a lite poll by the wait.
  {
    const { s, fetch } = server({ lastSync: L1, stateAt: L0, historyAt: L1 });
    const c = client(fetch);
    await c.poll();
    assert.equal(c.settleTimers().length, 1);
    Object.assign(s, { lastSync: L2, stateAt: L2, historyAt: L2 });
    await c.run(5000);
    assert.ok(c.sim.fetches.at(-1).lite, 'the poll that sees L2 is lite');
    assert.equal(c.settleTimers().length, 0, 'the pending refetch is cancelled');
    await c.run(5080, 0);
    assert.equal(c.full().length, 2, 'the follow-up 80 ms later is a full fetch');
    assert.equal(c.full()[1].at, 5080);
    assert.equal(c.window._stateHydrated, true);
    assert.equal(c.app.state.synced_at, L2);
    assert.deepEqual(c.sim.errors, []);
  }
  step('a new publication replaces a pending refetch with an immediate full fetch');

  // 5. On the Live view a feed change under an unchanged lastSync takes the
  // incremental event path. A full body must not: it would return before the
  // state it carries is applied.
  {
    const eventList = { scrollTop: 0, children: { length: 0 }, firstChild: null, insertBefore() {}, removeChild() {} };
    const extra = {
      ICONS: {}, TYPE_COLORS: {}, TYPE_LABELS: {}, esc: x => String(x), relTime: () => '', formatEventMessage: () => '',
      feedLensOf: () => null, eventPassesLens: () => true, triggerCascadeRipple() {}, refreshHardNowChip() {},
      heartbeatsData: {}, heartbeatsFetchedAt: 0, HEARTBEATS_TTL_MS: 1,
    };
    const { s, fetch } = server({ lastSync: L1, stateAt: L0, historyAt: L1, done: 650 });
    const c = client(fetch, { view: 'live', extra });
    c.ctx.document.getElementById = id => (id === 'event-list' ? eventList : null);
    c.ctx.document.createDocumentFragment = () => ({ appendChild() {} });
    await c.poll();
    const at = c.settleTimers()[0].at;
    s.events = s.events.concat([{ type: 'insight', timestamp: '2026-11-01T12:02:00.000Z' }]);
    await c.poll();
    assert.equal(c.app.events.length, 2, 'a lite feed change takes the incremental path');
    assert.equal(c.app.state.synced_at, L0);
    Object.assign(s, { stateAt: L1, done: 651, events: s.events.concat([{ type: 'insight', timestamp: '2026-11-01T12:03:00.000Z' }]) });
    await c.run(at, 0);
    assert.equal(c.full().length, 2);
    assert.equal(c.app.state.synced_at, L1, 'the refetched state is applied although only the feed changed');
    assert.equal(c.app.state.sorry_db.stats.done, 651);
    assert.equal(c.app.events.length, 3);
    assert.deepEqual(c.sim.errors, []);
  }
  step('a full body under an unchanged lastSync is applied on the Live view, not swallowed by the incremental feed path');

  // 6. End to end. The real GET /api/state over an edge that caches each KV key
  // for 60 s after reading it (the propagation routes.js describes), and a
  // browser cache that stores each ETagged 200 and revalidates it with
  // If-None-Match unless the request says otherwise. (A real browser can do
  // worse: inside stale-while-revalidate it serves the stored body unasked.)
  // Timeline: the client loads at 0 s and polls lite every 5 s; its edge last
  // read last-sync at 60 s. At 100 s a second visitor's full read caches the
  // old current-state and history at that edge until 160 s; the sync lands at
  // 110 s. At 120 s a lite poll sees the new last-sync; the full fetch 80 ms
  // later gets the old state.
  async function endToEnd({ secondVisitor }) {
    const BASE = Date.parse('2026-11-01T12:00:00.000Z');
    const SYNC = new Date(BASE + 110000).toISOString();
    const central = new Map(Object.entries({
      'last-sync': L0, 'last-activity': L0,
      'current-state': JSON.stringify({ sorry_db: { stats: { done: 650 } }, synced_at: L0 }),
      'history': JSON.stringify([{ timestamp: L0, done: 650 }]),
      'sessions': JSON.stringify([{ id: '1025', pushed_at: L0 }]),
      'events': JSON.stringify([{ type: 'insight', timestamp: L0, received_at: L0 }]),
    }));
    let c;
    const clock = () => BASE + c.sim.now;
    const cached = new Map();
    const env = { PHYSPROOF: {
      async get(k, type) {
        let e = cached.get(k);
        if (!e || e.exp <= clock()) { e = { v: central.has(k) ? central.get(k) : null, exp: clock() + 60000 }; cached.set(k, e); }
        return type === 'json' && e.v !== null ? JSON.parse(e.v) : e.v;
      },
    } };
    const worker = (path, headers = {}) => {
      const url = new URL(path, 'https://physproof.test');
      return handleApiRequest(new Request(url, { headers }), env, url.pathname, url);
    };
    const httpCache = new Map(), statuses = [];
    async function browserFetch(path, init) {
      const mode = (init && init.cache) || 'default';
      const held = mode === 'default' ? httpCache.get(path) : null;
      const r = await worker(path, held ? { 'If-None-Match': held.etag } : {});
      statuses.push({ at: c.sim.now, path, mode, status: r.status });
      let text;
      if (r.status === 304) text = held.text;
      else {
        assert.equal(r.status, 200);
        text = await r.text();
        if (mode !== 'no-store' && r.headers.get('ETag')) httpCache.set(path, { etag: r.headers.get('ETag'), text });
      }
      return { ok: true, status: 200, json: async () => JSON.parse(text) };
    }
    // Live events have their own authoritative store; only the remaining KV
    // keys participate in this fixture's simulated propagation lag.
    const liveEvents = await createLiveEventFixture(JSON.parse(central.get('events')));
    const realNow = Date.now;
    try {
      env.LIVE_EVENTS = liveEvents.namespace;
      c = client(browserFetch);
      Date.now = clock;
      await c.poll();
      await c.run(100000);
      if (secondVisitor) assert.equal((await worker('/api/state?include=sessions,events,sysmetrics')).status, 200);
      await c.run(110000);
      central.set('current-state', JSON.stringify({ sorry_db: { stats: { done: 651 } }, synced_at: SYNC }));
      central.set('history', JSON.stringify([{ timestamp: L0, done: 650 }, { timestamp: SYNC, done: 651 }]));
      central.set('last-sync', SYNC);
      await c.run(120080);
      const seen = { lastSync: c.app.lastSync, state: c.app.state.synced_at };
      await c.run(600000);
      return { c, seen, statuses, SYNC };
    } finally {
      Date.now = realNow;
      await liveEvents.dispose();
    }
  }
  {
    const lone = await endToEnd({ secondVisitor: false });
    assert.deepEqual(lone.seen, { lastSync: lone.SYNC, state: lone.SYNC }, 'control: alone on the edge, the first full fetch is already settled');
    assert.equal(lone.c.full().length, 2, 'control: the load and the one refetch for the sync');
    assert.deepEqual(lone.c.sim.warns, []);

    const { c, seen, statuses, SYNC } = await endToEnd({ secondVisitor: true });
    assert.deepEqual(seen, { lastSync: SYNC, state: L0 }, 'the full fetch at 120.08 s pairs the new stamp with the old state');
    assert.equal(c.app.lastSync, SYNC);
    assert.equal(c.app.state.synced_at, SYNC, 'ten minutes later the client holds the new state, not the old one under the new stamp');
    assert.equal(c.app.state.sorry_db.stats.done, 651);
    assert.equal(c.window._stateHydrated, true);
    const full = c.full();
    assert.equal(full.length, 3, 'the load, the refetch for the sync, and one settle refetch');
    assert.ok(full[2].at > 160000 && full[2].at <= 190000, 'the settle refetch comes after the edge copy expired (' + full[2].at + ' ms)');
    assert.ok(statuses.filter(x => x.at === full[2].at && x.mode === 'reload' && x.status === 200).length === 1, 'and reached the Worker as a 200');
    assert.deepEqual(c.sim.errors, []); assert.deepEqual(c.sim.warns, []);
  }
  step('end to end: a second visitor\'s read before a sync no longer pins the old state under the new stamp');
  passed++;
}

console.log('PASS spa client regressions (' + passed + ' groups): artwork gallery data and sanitizer, heartbeat revalidation, palette glossary projection and active descendant, markdown modal loader, /api/state pairing across a sync');
