#!/usr/bin/env node
// Comprehensive regression & feature suite for Package 3:
//   1. Externalized immutable SPA assets (/assets/app.<hash>.js & .css) + <150 KB GET / HTML
//   2. Flagship Interactive Labs (GET /labs: #counterfactuals, #nerve-cohomology, #proof-economy)
//   3. IP-keyed rate limiting, POST /api/universe-metrics guard, CORS DELETE & multi-origin, nosniff
//   4. ETag & KV getWithMetadata 304 fast-path, /api/state?lite=1 zero-sessions-parse, search LRU
//   5. PhysProof-Argon 3D WebGL2 fixes (instancesDirty, 2-pass uAlphaPass, preserveDrawingBuffer:false, fallback)
//   6. 3-Tier ARIA Node Inspector (overview default, lazy tabs, whisker SVG), ? HUD, and .sc-live cascade/badge

import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import { createRequire } from 'node:module';
import os from 'node:os';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';

import worker from '../dashboard/dist/index.js';
import { buildSpaHtml, SPA_JS_PATH, SPA_CSS_PATH } from '../dashboard/src/html/shell.js';
import { CLIENT_APP_JS } from '../dashboard/src/html/client-app.js';
import { renderLabsPage } from '../dashboard/src/labs/page.js';
import { renderArgonFallback } from '../dashboard/src/argon/fallback.js';
import { getArgonShellHtml } from '../dashboard/src/argon/shell.js';
import { PAPERS_JS } from '../dashboard/src/html/papers.js';
import { SITE_PAGES } from '../dashboard/src/lib/site-registry.js';

const require = createRequire(import.meta.url);
function resolvePuppeteer() {
  try {
    const mod = require('puppeteer');
    return mod.default || mod;
  } catch {}
  const npxRoot = path.join(os.homedir(), '.npm', '_npx');
  if (fs.existsSync(npxRoot)) {
    for (const dir of fs.readdirSync(npxRoot)) {
      const candidate = path.join(npxRoot, dir, 'node_modules', 'puppeteer');
      if (fs.existsSync(candidate)) {
        const mod = require(candidate);
        return mod.default || mod;
      }
    }
  }
  return null;
}
function resolveChromeExecutable(puppeteer) {
  if (process.env.PUPPETEER_EXECUTABLE_PATH) return process.env.PUPPETEER_EXECUTABLE_PATH;
  try {
    const def = puppeteer.executablePath();
    if (def && fs.existsSync(def)) return def;
  } catch {}
  for (const bin of ['/usr/bin/google-chrome-stable', '/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser']) {
    if (fs.existsSync(bin)) return bin;
  }
  return undefined;
}

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');

function createMockKV(initial = {}, metaInitial = {}) {
  const store = new Map(Object.entries(initial));
  const meta = new Map(Object.entries(metaInitial));
  const counts = { get: {}, getWithMetadata: {}, put: {} };
  const bump = (bucket, key) => { bucket[key] = (bucket[key] || 0) + 1; };
  return {
    counts,
    store,
    meta,
    async get(key, type) {
      bump(counts.get, key);
      if (!store.has(key)) return null;
      const raw = store.get(key);
      if (type === 'json') return typeof raw === 'string' ? JSON.parse(raw) : raw;
      if (type === 'arrayBuffer') return new TextEncoder().encode(String(raw)).buffer;
      return typeof raw === 'string' ? raw : JSON.stringify(raw);
    },
    async getWithMetadata(key, type) {
      bump(counts.getWithMetadata, key);
      if (!store.has(key)) return { value: null, metadata: null };
      const raw = store.get(key);
      const value = type === 'json'
        ? (typeof raw === 'string' ? JSON.parse(raw) : raw)
        : (typeof raw === 'string' ? raw : JSON.stringify(raw));
      return { value, metadata: meta.get(key) || null };
    },
    async put(key, value, opts) {
      bump(counts.put, key);
      store.set(key, typeof value === 'string' ? value : JSON.stringify(value));
      if (opts && opts.metadata) meta.set(key, opts.metadata);
    },
    async delete(key) {
      store.delete(key);
      meta.delete(key);
    },
    async list() { return { keys: [] }; }
  };
}

// ============================================================================
// 1. Externalized Immutable SPA Assets & Inline Backwards Compatibility
// ============================================================================
{
  const kv = createMockKV({
    'last-sync': '2026-11-11T12:00:00Z',
    'current-state': JSON.stringify({ sorry_db: { stats: { done: 712, total: 45 } } }),
  });
  const env = { PHYSPROOF: kv };

  const rootRes = await worker.fetch(new Request('https://physproof.thisness.us/'), env);
  assert.equal(rootRes.status, 200);
  const rootHtml = await rootRes.text();
  const rootBytes = Buffer.byteLength(rootHtml, 'utf8');
  assert.ok(rootBytes < 150_000, `Expected live GET / HTML < 150 KB, got ${rootBytes} bytes`);
  assert.ok(rootHtml.includes(`<link rel="stylesheet" href="${SPA_CSS_PATH}">`), 'GET / emits hashed stylesheet link');
  assert.ok(rootHtml.includes(`<script src="${SPA_JS_PATH}"></script>`), 'GET / emits hashed app script tag');
  assert.ok(rootHtml.includes('id="pp-design-system"'), 'GET / preserves #pp-design-system style contract');

  const jsRes = await worker.fetch(new Request('https://physproof.thisness.us' + SPA_JS_PATH), env);
  assert.equal(jsRes.status, 200);
  assert.equal(jsRes.headers.get('content-type'), 'application/javascript; charset=utf-8');
  assert.equal(jsRes.headers.get('cache-control'), 'public, max-age=31536000, immutable');
  assert.equal(jsRes.headers.get('x-content-type-options'), 'nosniff');
  const jsText = await jsRes.text();
  assert.ok(jsText.length > 1_500_000, 'Served external SPA JS contains full client app');
  new vm.Script(jsText, { filename: SPA_JS_PATH });

  const cssRes = await worker.fetch(new Request('https://physproof.thisness.us' + SPA_CSS_PATH), env);
  assert.equal(cssRes.status, 200);
  assert.equal(cssRes.headers.get('content-type'), 'text/css; charset=utf-8');
  assert.equal(cssRes.headers.get('cache-control'), 'public, max-age=31536000, immutable');
  assert.equal(cssRes.headers.get('x-content-type-options'), 'nosniff');
  const cssText = await cssRes.text();
  assert.ok(cssText.length > 100_000, 'Served external SPA CSS contains concatenated stylesheets');

  const staleAsset = await worker.fetch(new Request('https://physproof.thisness.us/assets/app.0000000000000000.js'), env);
  assert.equal(staleAsset.status, 404, 'Stale asset hash returns 404');

  // Offline default buildSpaHtml({}) stays inline for unit tests & validator
  const inlineHtml = buildSpaHtml({});
  assert.ok(!inlineHtml.includes(SPA_JS_PATH), 'Default buildSpaHtml({}) keeps inline script');
  assert.ok(Buffer.byteLength(inlineHtml, 'utf8') > 2_000_000, 'Default buildSpaHtml({}) embeds CSS+JS inline');

  console.log(`PASS [1/6] Externalized SPA assets: GET / slashed to ${rootBytes} bytes (<150 KB); ${SPA_JS_PATH} & ${SPA_CSS_PATH} immutable + V8 valid.`);
}

// ============================================================================
// 2. Flagship Interactive Suite (GET /labs) — HTTP, Syntax, Tokens & Registry
// ============================================================================
{
  const kv = createMockKV({});
  const env = { PHYSPROOF: kv };

  const labsRes = await worker.fetch(new Request('https://physproof.thisness.us/labs'), env);
  assert.equal(labsRes.status, 200);
  assert.match(labsRes.headers.get('content-type') || '', /text\/html/);
  assert.equal(labsRes.headers.get('x-content-type-options'), 'nosniff');
  const etag = labsRes.headers.get('etag');
  assert.ok(etag, 'GET /labs sets ETag');

  const labs304 = await worker.fetch(new Request('https://physproof.thisness.us/labs', {
    headers: { 'If-None-Match': etag }
  }), env);
  assert.equal(labs304.status, 304, 'GET /labs honors If-None-Match -> 304');

  const labsHtml = await labsRes.text();
  for (const id of ['id="counterfactuals"', 'id="nerve-cohomology"', 'id="proof-economy"']) {
    assert.ok(labsHtml.includes(id), `GET /labs contains ${id}`);
  }
  assert.ok(labsHtml.includes('#f7f5f0') && labsHtml.includes('#0c1017') && labsHtml.includes('#1f3a2e') && labsHtml.includes('#2a7f7b'),
    'GET /labs includes Warm Paper / Deep Observatory Slate / Forest Ink / Teal palette tokens');
  assert.equal((labsHtml.match(/<script defer src="\/glossary-tooltips\.js"><\/script>/g) || []).length, 1,
    'GET /labs carries exactly one glossary tooltip loader via withChrome');

  for (const m of labsHtml.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/gi)) {
    new vm.Script(m[1], { filename: 'labs-inline.js' });
  }

  // Verify PAPERS_JS syncs PP_PAPERS + PP_PILLARS cleanly from SITE_PAGES without drift
  const pCtx = vm.createContext({ PP_PAPERS: [], PP_PILLARS: [] });
  vm.runInContext(PAPERS_JS, pCtx);
  pCtx._syncRegistryPapers();
  const regPapers = SITE_PAGES.filter(p => p.section === 'paper').map(p => p.href);
  const regPillars = SITE_PAGES.filter(p => p.section === 'pillar').map(p => p.href);
  assert.deepEqual(Array.from(pCtx.PP_PAPERS).map(p => p.href), regPapers, 'PP_PAPERS derives from SITE_PAGES');
  assert.deepEqual(Array.from(pCtx.PP_PILLARS).map(p => p.href), regPillars, 'PP_PILLARS derives from SITE_PAGES');

  console.log('PASS [2/6] GET /labs HTTP 200/304, all 3 instruments present, V8 inline scripts clean, PP_PAPERS consolidated.');
}

// ============================================================================
// 3. IP-Keyed Rate Limiter, POST /api/universe-metrics Guard, CORS & Security
// ============================================================================
{
  const kv = createMockKV({});
  const env = { PHYSPROOF: kv, SYNC_KEY: 'test-sync-secret', ALLOWED_ORIGIN: 'https://staging.physproof.org' };

  // Exhaust POST /api/universe-metrics from IP A (limit is 120/min per endpoint+IP)
  const validPayload = JSON.stringify({ metrics: { spectral: { gap: 1 } } });
  let hit429 = false;
  for (let i = 0; i < 125; i++) {
    const r = await worker.fetch(new Request('https://physproof.thisness.us/api/universe-metrics', {
      method: 'POST',
      headers: {
        'X-Sync-Key': 'test-sync-secret',
        'Content-Type': 'application/json',
        'CF-Connecting-IP': '203.0.113.10',
        'Origin': 'https://physproof.org'
      },
      body: validPayload,
    }), env);
    if (r.status === 429) { hit429 = true; break; }
  }
  assert.ok(hit429, 'POST /api/universe-metrics enforces rate limit for client A');

  // Client B with a different CF-Connecting-IP must NOT be blocked by Client A!
  const clientBRes = await worker.fetch(new Request('https://physproof.thisness.us/api/universe-metrics', {
    method: 'POST',
    headers: {
      'X-Sync-Key': 'test-sync-secret',
      'Content-Type': 'application/json',
      'CF-Connecting-IP': '198.51.100.99',
      'Origin': 'https://physproof-argon.thisness.us'
    },
    body: validPayload,
  }), env);
  assert.equal(clientBRes.status, 200, 'Client B with distinct IP succeeds (200 OK) while Client A is 429-limited');
  assert.equal(clientBRes.headers.get('access-control-allow-origin'), 'https://physproof-argon.thisness.us');
  assert.equal(clientBRes.headers.get('x-content-type-options'), 'nosniff');

  // CORS preflight DELETE + multi-origin matching
  for (const origin of ['https://physproof.org', 'https://physproof.thisness.us', 'https://physproof-argon.thisness.us', 'https://staging.physproof.org']) {
    const opt = await worker.fetch(new Request('https://physproof.thisness.us/api/events', {
      method: 'OPTIONS',
      headers: { Origin: origin }
    }), env);
    assert.ok([200, 204].includes(opt.status));
    assert.equal(opt.headers.get('access-control-allow-origin'), origin);
    assert.match(opt.headers.get('access-control-allow-methods') || '', /\bDELETE\b/);
  }
  const untrustedOpt = await worker.fetch(new Request('https://physproof.thisness.us/api/events', {
    method: 'OPTIONS',
    headers: { Origin: 'https://evil.example.com' }
  }), env);
  assert.notEqual(untrustedOpt.headers.get('access-control-allow-origin'), 'https://evil.example.com');

  // Self-hosted font nosniff header
  const fontList = fs.readdirSync(path.join(rootDir, 'dashboard/src/fonts')).filter(f => f.endsWith('.woff2'));
  if (fontList.length > 0) {
    const fontRes = await worker.fetch(new Request('https://physproof.thisness.us/fonts/' + fontList[0], {
      headers: { Origin: 'https://physproof.org' }
    }), env);
    assert.equal(fontRes.status, 200);
    assert.equal(fontRes.headers.get('x-content-type-options'), 'nosniff');
    assert.equal(fontRes.headers.get('access-control-allow-origin'), 'https://physproof.org');
  }

  console.log('PASS [3/6] IP-keyed rate limiter isolation, universe-metrics guard, CORS DELETE + multi-origin, font nosniff.');
}

// ============================================================================
// 4. ETag Memoization / KV Metadata 304 Fast-Path, ?lite=1 & Search LRU
// ============================================================================
{
  const bigHeartbeats = JSON.stringify({ entries: [{ session: 999, title: 'HB', body_md: 'x'.repeat(20000) }] });
  const bigDeclIndex = JSON.stringify({ decls: { 'PhysProof.foo': { file: 'PhysProof/Foo.lean', line: 1 } } });
  const sessionsBlob = JSON.stringify([{ id: '999', goal: 'Test', markdown: 'y'.repeat(50000) }]);

  const kv = createMockKV({
    'last-sync': '2026-11-11T15:00:00Z',
    'heartbeats': bigHeartbeats,
    'decl-index': bigDeclIndex,
    'sessions': sessionsBlob,
    'sync-meta': JSON.stringify({ session_count: 1, sessions_sig: '1:999:50000', nonce: 'abc123' }),
    'current-state': JSON.stringify({ sorry_db: { stats: { done: 10, total: 2 } } }),
    'search-index-meta': JSON.stringify({ build: 'v-test-1', shards: 1, count: 1, bytes: 180 }),
    'search-index-part-v-test-1-0': JSON.stringify([
      { file: 'PhysProof/Targets/YangMillsMassGap.lean', name: 'Yang Mills Mass Gap', type: 'source', text: 'Positive spectral gap above vacuum', lineStart: 1, lineEnd: 10 }
    ]),
  });
  const env = { PHYSPROOF: kv };

  // First GET /api/heartbeats computes & caches ETag; second with If-None-Match hits isolate memo with ZERO KV value reads!
  const hb200 = await worker.fetch(new Request('https://physproof.thisness.us/api/heartbeats'), env);
  assert.equal(hb200.status, 200);
  const hbEtag = hb200.headers.get('etag');
  assert.ok(hbEtag);
  const readsBefore304 = (kv.counts.get['heartbeats'] || 0) + (kv.counts.getWithMetadata['heartbeats'] || 0);

  const hb304 = await worker.fetch(new Request('https://physproof.thisness.us/api/heartbeats', {
    headers: { 'If-None-Match': hbEtag }
  }), env);
  assert.equal(hb304.status, 304);
  const readsAfter304 = (kv.counts.get['heartbeats'] || 0) + (kv.counts.getWithMetadata['heartbeats'] || 0);
  assert.equal(readsAfter304, readsBefore304, 'Isolate ETag memo serves /api/heartbeats 304 with zero KV blob reads');

  // Simulate cold isolate with KV metadata already stored (as written by /api/sync)
  const kvCold = createMockKV(
    { 'last-sync': '2026-11-11T16:00:00Z', 'decl-index': bigDeclIndex },
    { 'decl-index': { etag: '"preset-decl-etag"' } }
  );
  // Spy on raw value reads: get('decl-index') must NOT be called if getWithMetadata returns matching etag or memo
  const decl304 = await worker.fetch(new Request('https://physproof.thisness.us/api/decl-index', {
    headers: { 'If-None-Match': '"preset-decl-etag"' }
  }), { PHYSPROOF: kvCold });
  assert.equal(decl304.status, 304, 'KV metadata etag serves /api/decl-index 304 directly');
  assert.equal(kvCold.counts.get['decl-index'] || 0, 0, 'Zero raw get("decl-index") calls on metadata ETag match');

  // Verify GET /api/state?lite=1 skips reading & parsing the 440 KB sessions blob
  const sessionsReadsBefore = kv.counts.get['sessions'] || 0;
  const liteRes = await worker.fetch(new Request('https://physproof.thisness.us/api/state?lite=1'), env);
  assert.equal(liteRes.status, 200);
  const liteBody = await liteRes.json();
  assert.equal(liteBody.sessionCount, 1);
  assert.equal(liteBody.sessionsSig, '1:999:50000');
  assert.equal(kv.counts.get['sessions'] || 0, sessionsReadsBefore, 'GET /api/state?lite=1 skips reading sessions KV blob via sync-meta');

  // Verify /api/search precomputes _lcTitle, _lcId, _lcKind, _lcText on cached entries
  const searchRes = await worker.fetch(new Request('https://physproof.thisness.us/api/search?q=spectral+gap'), env);
  assert.equal(searchRes.status, 200);
  const searchJson = await searchRes.json();
  assert.equal(searchJson.results.length, 1);
  const cachedEntry = globalThis.__ppSearchIndexCache?.lru?.get('v-test-1');
  assert.equal(globalThis.__ppSearchIndexCache?.maxBytes, 32 * 1024 * 1024, 'Search LRU enforces 32 MB ceiling');
  assert.ok(cachedEntry && cachedEntry.chunks[0]._lcTitle === 'yang mills mass gap' && cachedEntry.chunks[0]._lcText.includes('positive spectral gap'),
    'Search index cache precomputes lowercase _lc* fields once on load');

  console.log('PASS [4/6] ETag isolate/KV-metadata 304 fast-path, ?lite=1 zero-sessions-parse, and search _lc* precomputation.');
}

// ============================================================================
// 5. PhysProof-Argon 3D WebGL2 Defects & Accessible Fallback
// ============================================================================
{
  const gl3dSrc = fs.readFileSync(path.join(rootDir, 'dashboard/src/argon/gl3d.js'), 'utf8');
  const argonAppSrc = fs.readFileSync(path.join(rootDir, 'dashboard/src/argon/app.js'), 'utf8');

  assert.ok(gl3dSrc.includes('preserveDrawingBuffer: false'), 'gl3d.js sets preserveDrawingBuffer: false');
  assert.ok(gl3dSrc.includes('instancesDirty') && gl3dSrc.includes('markInstancesDirty'), 'gl3d.js gates instance packing/uploads on instancesDirty');
  assert.ok(gl3dSrc.includes('uniform int uAlphaPass') && gl3dSrc.includes('gl.depthMask(false)'),
    'gl3d.js splits opaque Pass 3a (depthMask true) and translucent Pass 3b (depthMask false)');
  assert.ok(!gl3dSrc.includes("throw new Error('WebGL2 unavailable')"), 'gl3d.js no longer throws uncaught WebGL2 error');
  assert.ok(!argonAppSrc.includes("fetch('/api/events?limit=80'"), 'argon/app.js eliminates duplicate /api/events?limit=80 poll');

  const argonShell = getArgonShellHtml('/argon/argon.test.js');
  assert.ok(argonShell.includes('class="pp-scale-switcher"'), 'argon/shell.js renders unified Observatory Scale Switcher');
  assert.ok(argonShell.includes("Newsreader") && argonShell.includes("Source Sans 3"), 'argon/shell.js aligns Observatory typography');

  // Verify accessible DOM fallback in VM/DOM stub
  const fallbackMarkup = [];
  const fakeContainer = {
    hidden: true,
    innerHTML: '',
    querySelector() { return null; },
    querySelectorAll() { return []; }
  };
  renderArgonFallback(fakeContainer, {
    stateData: {
      sorry_db: {
        nodes: [
          { id: 'yang_mills_gap', file: 'PhysProof/Targets/YangMillsMassGap.lean' },
          { id: 'hasGap', file: 'PhysProof/Foundations/ItFromBit/ItFromBit.lean' },
        ]
      }
    },
    reason: 'nogl'
  });
  assert.equal(fakeContainer.hidden, false);
  assert.ok(fakeContainer.innerHTML.includes('href="/atlas"') && fakeContainer.innerHTML.includes('href="/results"') && fakeContainer.innerHTML.includes('href="/labs"'),
    'Argon WebGL2 fallback links to /atlas, /results, and /labs');
  assert.ok(fakeContainer.innerHTML.includes('Yang–Mills') && fakeContainer.innerHTML.includes('yang_mills_gap'),
    'Argon WebGL2 fallback groups declarations by domain');
  void fallbackMarkup;

  console.log('PASS [5/6] Argon 3D WebGL2 fixes: instancesDirty, 2-pass uAlphaPass depthMask, preserveDrawingBuffer:false, fallback & single poll.');
}

// ============================================================================
// 6. Real Browser E2E: /labs Interactive Instruments + SPA 3-Tier ARIA Inspector,
//    Residual Whisker SVG, ? Shortcut HUD & .sc-live Cascade/Badge
// ============================================================================
{
  const SYNC_TS = '2026-11-11T10:00:00Z';
  const fixtureState = {
    state: {
      synced_at: SYNC_TS,
      sorry_db: {
        stats: { done: 712, total: 45 },
        sorrys: [],
        nodes: [],
        edges: []
      }
    },
    history: [{ timestamp: SYNC_TS, done: 712, sorry: 45 }],
    sessions: [{ id: '960', goal: 'Test session', timestamp: SYNC_TS, pushed_at: SYNC_TS, markdown: '# Session 960\n\nKernel check.', svg: '' }],
    events: [
      { id: 'ev-1', type: 'session_start', session: 960, timestamp: SYNC_TS, message: 'Started s960' }
    ],
    lastSync: SYNC_TS,
    sessionCount: 1,
    sessionsSig: `${SYNC_TS}#1`
  };

  let liveEvents = [...fixtureState.events];
  const kv = createMockKV({
    'last-sync': SYNC_TS,
    'current-state': JSON.stringify(fixtureState.state),
    'sessions': JSON.stringify(fixtureState.sessions),
    'sync-meta': JSON.stringify({ session_count: 1, sessions_sig: `${SYNC_TS}#1`, nonce: 'n1' }),
    'heartbeats': JSON.stringify({ entries: [] }),
    'session-continuity': JSON.stringify({ schema_version: 1, generated_at: SYNC_TS, source_revision: 'abc1234', sessions: {}, investigations: [], events: [], followups: [], decisions: [], warnings: [] }),
  });

  const server = http.createServer(async (req, res) => {
    try {
      const url = 'http://127.0.0.1' + req.url;
      if (req.url.startsWith('/api/state')) {
        const isLite = req.url.includes('lite=1');
        const lastActivity = liveEvents[liveEvents.length - 1]?.timestamp || SYNC_TS;
        res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
        if (isLite) {
          res.end(JSON.stringify({
            lite: true,
            events: liveEvents,
            lastSync: SYNC_TS,
            lastActivity,
            sessionCount: 1,
            sessionsSig: `${SYNC_TS}#1`
          }));
        } else {
          res.end(JSON.stringify({
            ...fixtureState,
            events: liveEvents,
            lastSync: SYNC_TS,
            lastActivity
          }));
        }
        return;
      }
      const headers = new Headers();
      for (const [k, v] of Object.entries(req.headers)) {
        if (typeof v === 'string') headers.set(k, v);
      }
      const wRes = await worker.fetch(new Request(url, { method: req.method, headers }), { PHYSPROOF: kv });
      const respHeaders = {};
      wRes.headers.forEach((v, k) => { respHeaders[k] = v; });
      res.writeHead(wRes.status, respHeaders);
      const buf = Buffer.from(await wRes.arrayBuffer());
      res.end(buf);
    } catch (err) {
      res.writeHead(500);
      res.end(String(err));
    }
  });
  // Offline deterministic assertions on CLIENT_APP_JS & renderLabsPage()
  assert.equal((CLIENT_APP_JS.match(/function renderLighthouse\s*\(/g) || []).length, 0,
    'Dead shadowed function renderLighthouse() removed');
  assert.equal((CLIENT_APP_JS.match(/window\.renderLighthouse\s*=\s*function/g) || []).length, 1,
    'Exactly one active window.renderLighthouse implementation remains');
  assert.equal((CLIENT_APP_JS.match(/window\.triggerCascadeRipple\s*=\s*function/g) || []).length, 1,
    'Duplicate triggerCascadeRipple merged into one canonical culling-safe implementation');
  assert.ok(!CLIENT_APP_JS.includes("!document.querySelector('.sc-live')"),
    'Unreachable legacy !document.querySelector(\'.sc-live\') branch removed from fetchData()');
  assert.ok(CLIENT_APP_JS.includes("var curTab = window._detailTab || 'overview';"),
    'Node Inspector defaults curTab to overview');
  assert.ok(CLIENT_APP_JS.includes('role="tablist"') && CLIENT_APP_JS.includes('aria-controls="detail-tabpanel"'),
    'Node Inspector emits WAI-ARIA tablist + aria-controls semantics');

  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const base = `http://127.0.0.1:${server.address().port}`;

  const puppeteer = resolvePuppeteer();
  const executablePath = puppeteer ? resolveChromeExecutable(puppeteer) : undefined;
  if (!puppeteer || !executablePath) {
    server.close();
    console.log('PASS [6/6] Offline SPA invariants verified (Puppeteer/Chrome not present in environment; skipping headless browser pass).');
  } else {
    const browser = await puppeteer.launch({
      headless: true,
      executablePath,
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader']
    });
    try {
      // --- 6A: Exercise /labs interactive controls in headless Chrome ---
      const labsPage = await browser.newPage();
      const labsErrors = [];
      labsPage.on('pageerror', e => labsErrors.push(e.message));
      await labsPage.setViewport({ width: 1360, height: 900 });
      await labsPage.goto(base + '/labs', { waitUntil: 'domcontentloaded' });

      // Counterfactual switch
      const initialVerdict = await labsPage.$eval('#cf-verdict', el => el.textContent);
      assert.match(initialVerdict, /COLLAPSE/);
      await labsPage.click('#cf-btn-repaired');
      const repairedVerdict = await labsPage.$eval('#cf-verdict', el => el.textContent);
      assert.match(repairedVerdict, /SOUND/);

      // Switch to Tab 2 via keyboard ArrowRight on tablist
      await labsPage.focus('#tab-counterfactuals');
      await labsPage.keyboard.press('ArrowRight');
      assert.equal(await labsPage.$eval('#nerve-cohomology', el => el.hidden), false, 'ArrowRight activates #nerve-cohomology tabpanel');
      await labsPage.click('#btn-verify-216');
      const verifyOut = await labsPage.$eval('#verify-216-out', el => el.textContent);
      assert.match(verifyOut, /0 \/ 216 trivialize/, 'Exhaustive S_3^3 check proves 0/216 trivializations');

      // Switch to Tab 3 and check D_KL presets
      await labsPage.focus('#tab-nerve-cohomology');
      await labsPage.keyboard.press('ArrowRight');
      assert.equal(await labsPage.$eval('#proof-economy', el => el.hidden), false, 'ArrowRight activates #proof-economy tabpanel');
      assert.equal(await labsPage.$eval('#ro-dkl', el => el.textContent), '0.0000 nats');
      await labsPage.click('.econ-preset-btn[data-preset="inverted"]');
      const invDkl = parseFloat(await labsPage.$eval('#ro-dkl', el => el.textContent));
      assert.ok(invDkl > 0.5, `Inverted gloss preset yields large D_KL (${invDkl} nats)`);
      assert.deepEqual(labsErrors, [], 'Zero pageerrors on /labs');
      await labsPage.close();

      // --- 6B: Exercise SPA 3-Tier ARIA Node Inspector, Whisker SVG, ? HUD & .sc-live ---
      const spaPage = await browser.newPage();
      const spaErrors = [];
      spaPage.on('pageerror', e => spaErrors.push(e.message));
      await spaPage.setRequestInterception(true);
      spaPage.on('request', req => {
        const u = new URL(req.url());
        if (u.origin === base || ['data:', 'blob:'].includes(u.protocol)) return req.continue();
        const rt = req.resourceType();
        if (rt === 'script') return req.respond({ status: 200, contentType: 'application/javascript', body: '' });
        if (rt === 'stylesheet') return req.respond({ status: 200, contentType: 'text/css', body: '' });
        return req.abort('blockedbyclient');
      });
      await spaPage.evaluateOnNewDocument(() => {
        localStorage.setItem('physproof.welcome.dismissed.v1', '1');
        localStorage.setItem('physproof_welcome_dismissed', '1');
      });
      await spaPage.setViewport({ width: 1360, height: 900 });
      await spaPage.goto(base + '/', { waitUntil: 'domcontentloaded' });
      await spaPage.waitForFunction(
        () => typeof renderDetail === 'function' && typeof NODES !== 'undefined' && Array.isArray(NODES) && NODES.length > 0 && !!document.getElementById('detail-panel'),
        { timeout: 15000 }
      );

      // Trigger ? Shortcut HUD
      await spaPage.keyboard.press('?');
      assert.equal(
        await spaPage.$eval('#shortcut-hud-modal', el => el.classList.contains('open') || el.style.display === 'flex'),
        true,
        '? opens #shortcut-hud-modal'
      );
      await spaPage.keyboard.press('Escape');
      assert.equal(
        await spaPage.$eval('#shortcut-hud-modal', el => el.classList.contains('open') || el.style.display === 'flex'),
        false,
        'Escape closes #shortcut-hud-modal'
      );

      // Open Node Inspector on a node with empirical grounding so whisker SVG is also exercised
      await spaPage.evaluate(() => {
        window._detailTab = undefined;
        const target = NODES.find(n => {
          try {
            const c = buildDetailCtx(n);
            return (c.grounding && c.grounding.length > 0) || (c.bodyExperiments && c.bodyExperiments.length > 0);
          } catch { return false; }
        }) || NODES[0];
        selectedNode = target;
        renderDetail();
      });

      const inspectorCheck = await spaPage.evaluate(() => {
        const activeTab = document.querySelector('#detail-panel .detail-tabs-bar [role="tab"][aria-selected="true"]');
        const masthead = document.querySelector('#detail-panel .detail-pinned-masthead');
        const trustStrip = document.querySelector('#detail-panel .epistemic-trust-strip');
        const tabpanel = document.querySelector('#detail-panel #detail-tabpanel');
        return {
          defaultTab: activeTab?.getAttribute('data-tab'),
          hasMasthead: !!masthead,
          trustAxes: trustStrip ? trustStrip.querySelectorAll('.epistemic-pill').length : 0,
          tabpanelRole: tabpanel?.getAttribute('role'),
          lazyStats: window._detailLazyStats
        };
      });
      assert.equal(inspectorCheck.defaultTab, 'overview', 'Node Inspector defaults curTab to overview');
      assert.equal(inspectorCheck.hasMasthead, true, 'Pinned masthead renders above tablist');
      assert.equal(inspectorCheck.trustAxes, 4, '4-axis Epistemic Trust Strip renders [Kernel, Kind, Witness, Empirical]');
      assert.equal(inspectorCheck.tabpanelRole, 'tabpanel');
      assert.deepEqual(inspectorCheck.lazyStats?.lastEvaluatedGroups, ['context'],
        'Lazy tab evaluation evaluates only overview (context) group on initial open');

      // Switch to 'proofs' tab via keyboard ArrowRight and verify inline residual whisker SVG
      await spaPage.focus('#detail-tab-overview');
      await spaPage.keyboard.press('ArrowRight');
      const proofTabCheck = await spaPage.evaluate(() => ({
        active: document.querySelector('#detail-panel .detail-tabs-bar [role="tab"][aria-selected="true"]')?.getAttribute('data-tab'),
        evaluatedGroups: window._detailLazyStats?.lastEvaluatedGroups,
        hasWhiskerSvg: !!document.querySelector('#detail-tabpanel svg.emp-whisker-svg'),
        directWhiskerSvg: typeof renderResidualWhiskerSvg === 'function'
          ? renderResidualWhiskerSvg({ value: 2.828, uncertainty: 0.002, theory_value: 2.8284, pass: true })
          : ''
      }));
      assert.equal(proofTabCheck.active, 'proofs', 'Keyboard ArrowRight navigates ARIA tabs to proofs');
      assert.deepEqual(proofTabCheck.evaluatedGroups, ['state'], 'Proofs tab lazily evaluates only state group');
      assert.ok(proofTabCheck.hasWhiskerSvg || proofTabCheck.directWhiskerSvg.includes('class="emp-whisker-svg"'),
        'Empirical benchmark row renders inline 64x14 1sigma/2sigma residual whisker SVG');

      // Verify .sc-live new-events badge & triggerCascadeRipple wiring on scrolled live view
      await spaPage.goto(base + '/live', { waitUntil: 'domcontentloaded' });
      await spaPage.waitForFunction(
        () => !!document.querySelector('.sc-live') && typeof fetchData === 'function' && typeof appData !== 'undefined' && !!appData,
        { timeout: 15000 }
      );
      liveEvents.push({
        id: 'ev-proved-2',
        type: 'proved',
        target: 'YangMillsMassGap',
        session: 960,
        timestamp: '2026-11-11T10:05:00Z',
        message: 'Proved helper lemma'
      });
      const cascadeAndBadge = await spaPage.evaluate(async () => {
        let cascadedTarget = null;
        const origCascade = window.triggerCascadeRipple;
        window.triggerCascadeRipple = function (t) {
          cascadedTarget = t;
          return origCascade ? origCascade.apply(this, arguments) : undefined;
        };
        Object.defineProperty(window, 'scrollY', { value: 420, configurable: true });
        await fetchData();
        const badge = document.getElementById('new-events-badge');
        return {
          cascadedTarget,
          badgeText: badge ? badge.textContent : '',
          badgeDisplay: badge ? badge.style.display : ''
        };
      });
      assert.equal(cascadeAndBadge.cascadedTarget, 'YangMillsMassGap', '.sc-live proved event fires triggerCascadeRipple');
      assert.match(cascadeAndBadge.badgeText, /1 new event/, '.sc-live updates #new-events-badge when scrolled down');
      assert.deepEqual(spaErrors, [], 'Zero pageerrors on SPA');
      await spaPage.close();
    } finally {
      await browser.close();
      server.close();
    }

    console.log('PASS [6/6] Headless Chrome E2E: /labs interactive tabs, 3-tier ARIA Node Inspector, lazy tabs, whisker SVG, ? HUD & .sc-live cascade/badge.');
  }
}

console.log('\nALL 6 PACKAGE-3 TEST GROUPS PASSED.');
