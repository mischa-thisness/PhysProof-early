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
//     a failure, back under "Loading...".
import assert from 'node:assert/strict';
import vm from 'node:vm';
const { CLIENT_APP_JS } = await import(process.env.PHYSPROOF_CLIENT_MODULE || '../dashboard/src/html/client-app.js');
import { GLOSSARY_INDEX } from '../dashboard/src/lib/glossary-index.js';

function functionSource(name) {
  const start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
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

console.log('PASS spa client regressions (' + passed + ' groups): artwork gallery data and sanitizer, heartbeat revalidation, palette glossary projection and active descendant, markdown modal loader');
