// Conditional requests on the Worker's API routes. Cloudflare weakens every
// ETag it compresses (W/"..."), and browsers revalidate with that weak form,
// so each route must answer a weak match with a 304. A 304 is only safe if
// the ETag changes whenever the body could: for /api/state that means every
// writer of a key it serves, including the sysmetrics ticks that deliberately
// do not bump last-activity. Runs the real handlers over an in-memory KV.
// No network.
import assert from 'node:assert/strict';
import { etagMatches } from '../dashboard/src/lib/http.js';
import { handleApiRequest } from '../dashboard/src/api/routes.js';

let passed = 0;
function ok(name) { passed++; console.log('PASS ' + name); }

// 1. etagMatches: RFC 9110 weak comparison over a list, plus "*".
const T = '"hb10-abc"';
for (const [header, want] of [
  [null, false], ['', false], [T, true], ['W/' + T, true], ['  W/' + T + '  ', true],
  ['"x", W/' + T, true], ['W/"x",' + T + ',"y"', true], ['*', true], [' * ', true],
  ['"hb10-abd"', false], ['W/"hb10-abd"', false], [T.slice(1, -1), false], ['w/' + T, false],
  ['"x", "y"', false], ['W/W/' + T, false],
]) assert.equal(etagMatches(header, T), want, JSON.stringify(header));
// Only the listed tag loses its W/: a weak stored tag is never ours to match.
assert.equal(etagMatches('W/' + T, 'W/' + T), false);
ok('etagMatches: weak tags, lists and * match; near misses do not');

const stored = new Map();
const puts = [];
const reads = [];
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(k, v) { puts.push(k); stored.set(k, String(v)); },
  async get(k, type) { reads.push(k); const v = stored.has(k) ? stored.get(k) : null; return type === 'json' && v !== null ? JSON.parse(v) : v; },
  async delete(k) { puts.push('delete:' + k); stored.delete(k); },
} };
async function request(path, { inm, body, method } = {}) {
  const url = new URL(path, 'https://example.test');
  const headers = {};
  if (inm !== undefined) headers['If-None-Match'] = inm;
  if (body !== undefined) headers['X-Sync-Key'] = 'test-only';
  const init = { headers, method: method || (body !== undefined ? 'POST' : 'GET') };
  if (body !== undefined) init.body = typeof body === 'string' ? body : JSON.stringify(body);
  return handleApiRequest(new Request(url, init), env, url.pathname, url);
}
async function expect304(path, etag) {
  const r = await request(path, { inm: etag });
  assert.equal(r.status, 304, path + ' answers ' + etag + ' with 304');
  assert.equal(await r.text(), '', 'a 304 has no body');
  return r;
}

// 2. Stored-text routes: a weak, listed or exact tag gets a 304 with the same
// validators; a different body gets a new tag.
const routes = [
  ['/api/heartbeats', 'heartbeats', '{"entries":[{"label":"812"}],"count":1}', 'public, max-age=300, stale-while-revalidate=3600'],
  ['/api/lessons', 'lessons-index', '{"entries":[],"count":0,"generated":"2026-10-31"}', 'public, max-age=300, stale-while-revalidate=3600'],
  ['/api/references', 'references', '{"sources":[{"key":"a","title":"Ünïcode title"}]}', 'no-cache'],
  ['/api/narratives', 'narratives', '{"files":{"PhysProof/A.lean":"n"}}', 'no-cache'],
  ['/api/decl-index', 'decl-index', '{"f":["PhysProof/A.lean"],"o":[]}', 'public, max-age=300'],
];
for (const [path, key, text, cache] of routes) {
  stored.set(key, text);
  const r = await request(path);
  assert.equal(r.status, 200);
  assert.equal(await r.text(), text, path + ' serves the stored text verbatim');
  const etag = r.headers.get('ETag');
  assert.match(etag, /^"[a-z]{2}\d+-[0-9a-f]+"$/, path + ' carries a strong content ETag');
  assert.equal(r.headers.get('Cache-Control'), cache);
  assert.equal(r.headers.get('Access-Control-Allow-Origin'), 'https://physproof.thisness.us');
  for (const inm of [etag, 'W/' + etag, '"zz1-0", W/' + etag, '*']) {
    const n = await expect304(path, inm);
    assert.equal(n.headers.get('ETag'), etag);
    assert.equal(n.headers.get('Cache-Control'), cache);
  }
  const nearMiss = etag.slice(0, -2) + (etag.at(-2) === '0' ? '1' : '0') + '"';
  assert.equal((await request(path, { inm: 'W/' + nearMiss })).status, 200);
  // Every tag embeds the length, so only an edit that keeps it (a count going
  // from 812 to 813) tests the content hash. The text is served verbatim, so
  // one flipped letter will do.
  const at = text.search(/[a-z]/);
  const sameLength = text.slice(0, at) + (text[at] === 'q' ? 'r' : 'q') + text.slice(at + 1);
  for (const edited of [sameLength, text.replace('}', ',"n":1}')]) {
    stored.set(key, edited);
    const changed = await request(path, { inm: 'W/' + etag });
    assert.equal(changed.status, 200, path + ': a changed body of ' + (edited.length === text.length ? 'the same' : 'another') + ' length is not a 304');
    assert.equal(await changed.text(), edited);
    assert.notEqual(changed.headers.get('ETag'), etag);
  }
}
ok('heartbeats, lessons, references, narratives and decl-index revalidate weak tags to 304');

// References and narratives used to be parsed and re-serialized (Response.json).
// Served verbatim, the bytes are the same, because /api/sync stores them as
// JSON.stringify output, which re-stringifying reproduces exactly: written here
// through the real /api/sync with the cases that could differ (raw U+2028, a
// lone surrogate, integer-like keys, exponent numbers).
const tricky = JSON.parse('{"b":1,"2":"two","1":"\\ud800 lone","s":"line\\u2028sep ü","n":1e21,"m":-0}');
assert.equal((await request('/api/sync', { body: { sorry_db: { stats: {} }, git_hash: 'abcdef1', references: { sources: [tricky] }, narratives: { files: { x: tricky } } } })).status, 200);
for (const [path, key] of [['/api/references', 'references'], ['/api/narratives', 'narratives']]) {
  const served = await (await request(path)).text();
  assert.equal(served, stored.get(key));
  assert.equal(served, JSON.stringify(JSON.parse(stored.get(key))), path + ': verbatim equals the old parse + re-stringify');
}
ok('references and narratives written by /api/sync are served byte-identical to the old re-serialized body');

stored.delete('references'); stored.delete('narratives');
assert.equal(await (await request('/api/references')).text(), '{"sources":[]}');
assert.equal(await (await request('/api/narratives')).text(), '{"files":{}}');
stored.delete('decl-index');
assert.equal((await request('/api/decl-index')).status, 404);
ok('absent references, narratives and decl-index keep their fallbacks');

// 3. /api/state. Seed every key it serves.
const T0 = '2026-10-31T21:00:00.000Z';
const seed = {
  'last-sync': T0, 'last-activity': T0,
  'current-state': JSON.stringify({ sorry_db: { stats: { done: 650, total: 8 } }, synced_at: T0 }),
  'sessions': JSON.stringify([{ id: '1024', pushed_at: T0 }, { id: '1025', pushed_at: T0 }]),
  'history': JSON.stringify([{ timestamp: T0, done: 650 }]),
  'events': JSON.stringify([{ type: 'insight', message: 'm', received_at: T0, timestamp: T0 }]),
  'context-usage': JSON.stringify({ used: 1, total: 10, pct: 10, updated_at: T0 }),
  'usage-limits': JSON.stringify({ updated_at: T0, h5: { used: 1, total: 2, pct: 50 } }),
  'sysmetrics': JSON.stringify([{ sampled_at: T0, cpu_avg: 12, received_at: T0 }]),
  'session-vitals': JSON.stringify({ received_at: T0, tool_calls: 3 }),
  'inverter-state': JSON.stringify({ updated_at: T0, watts: 30 }),
  'universe-metrics': JSON.stringify({ n: 1 }),
  'mathlib-imports': JSON.stringify({ m: 1 }),
  'lean-file-index': JSON.stringify({ f: 1 }),
};
for (const [k, v] of Object.entries(seed)) stored.set(k, v);
const LIVE = '/api/state?include=sessions,events,sysmetrics';
const LITE = LIVE + '&lite=1';
async function stateTag(path) {
  const r = await request(path);
  assert.equal(r.status, 200);
  return { etag: r.headers.get('ETag'), body: await r.json() };
}

// 3a. An unchanged state is a 304 for the weak tag, in both modes, and the
// 304 reads only the stamps and the telemetry keys, never the bodies.
for (const path of [LIVE, LITE]) {
  const { etag } = await stateTag(path);
  reads.length = 0;
  const r = await expect304(path, 'W/' + etag);
  assert.equal(r.headers.get('ETag'), etag);
  assert.equal(r.headers.get('Cache-Control'), 'public, max-age=10, stale-while-revalidate=60');
  assert.deepEqual([...reads].sort(), ['context-usage', 'inverter-state', 'last-activity', 'last-sync', 'session-vitals', 'sysmetrics', 'usage-limits']);
}
assert.notEqual((await stateTag(LIVE)).etag, (await stateTag(LITE)).etag, 'lite and full never share a tag');
ok('/api/state answers its weak tag with a 304 that reads no body keys');

// 3b. Telemetry is folded in by content: changing any one telemetry key,
// with both stamps left alone, must turn the old tag into a 200 that carries
// the new value. This is the property that keeps the Live freshness badge
// honest behind a 304.
const telemetry = [
  ['context-usage', 'contextUsage', { used: 2, total: 10, pct: 20, updated_at: T0 }],
  ['usage-limits', 'usageLimits', { updated_at: T0, h5: { used: 2, total: 2, pct: 100 } }],
  ['sysmetrics', 'sysmetrics', [{ sampled_at: T0, cpu_avg: 12, received_at: T0 }, { sampled_at: '2026-10-31T21:00:31.000Z', cpu_avg: 40 }]],
  ['session-vitals', 'sessionVitals', { received_at: T0, tool_calls: 4 }],
  ['inverter-state', 'inverter', { updated_at: T0, watts: 31 }],
];
for (const [key, field, value] of telemetry) {
  for (const path of [LIVE, LITE]) {
    const before = await stateTag(path);
    const old = stored.get(key);
    stored.set(key, JSON.stringify(value));
    assert.equal(stored.get('last-sync'), T0); assert.equal(stored.get('last-activity'), T0);
    const r = await request(path, { inm: 'W/' + before.etag });
    assert.equal(r.status, 200, key + ' changed under unchanged stamps: no 304 (' + path + ')');
    assert.deepEqual((await r.json())[field], value, 'the 200 carries the new ' + key);
    stored.set(key, old);
    await expect304(path, 'W/' + before.etag);
  }
}
// The same text in the same order gives the same tag; a key that goes missing
// is a change too.
const sm = await stateTag(LIVE);
stored.delete('inverter-state');
assert.equal((await request(LIVE, { inm: sm.etag })).status, 200, 'a deleted telemetry key changes the tag');
stored.set('inverter-state', seed['inverter-state']);
// sysmetrics is read and folded only when the request includes it.
const noSm = await stateTag('/api/state?include=sessions,events&lite=1');
assert.equal(noSm.body.sysmetrics, null);
stored.set('sysmetrics', JSON.stringify([{ sampled_at: T0, cpu_avg: 99 }]));
await expect304('/api/state?include=sessions,events&lite=1', noSm.etag);
stored.set('sysmetrics', seed.sysmetrics);
ok('/api/state: every telemetry key is in the ETag by content, so a 304 never hides new telemetry');

// 3c. Every writer of a key /api/state serves rotates the tag, driven through
// the real handlers. The stamps are ISO times with millisecond resolution, so
// two stamped writes inside one millisecond share a stamp (the next write
// rotates it); each write here starts in a fresh millisecond, as writes from
// the host's scripts do.
async function rotates(name, write) {
  const before = await stateTag(LIVE);
  const beforeLite = await stateTag(LITE);
  const t = Date.now();
  while (Date.now() === t) { /* next millisecond */ }
  await write();
  for (const [path, b] of [[LIVE, before], [LITE, beforeLite]]) {
    const r = await request(path, { inm: 'W/' + b.etag });
    assert.equal(r.status, 200, name + ' rotates the ' + (path === LITE ? 'lite' : 'full') + ' tag');
  }
}
const ev = (type, message) => ({ type, message, session_id: 's1025', timestamp: new Date().toISOString() });
await rotates('a feed event', async () => assert.equal((await request('/api/event', { body: ev('insight', 'a new thought') })).status, 200));
await rotates('a context gauge', async () => assert.equal((await request('/api/event', { body: ev('context', '500/1000') })).status, 200));
await rotates('a limits gauge', async () => assert.equal((await request('/api/event', { body: ev('limits', '5h:3/4/60') })).status, 200));
await rotates('a sysmetrics tick (no last-activity bump)', async () => {
  const activity = stored.get('last-activity');
  assert.equal((await request('/api/event', { body: ev('sysmetrics', JSON.stringify({ sampled_at: new Date().toISOString(), cpu_avg: 7 })) })).status, 200);
  assert.equal(stored.get('last-activity'), activity, 'sysmetrics still does not bump last-activity');
});
await rotates('a vitals snapshot', async () => assert.equal((await request('/api/event', { body: ev('vitals', '{"tool_calls":9}') })).status, 200));
await rotates('an inverter reading', async () => assert.equal((await request('/api/event', { body: ev('inverter', '{"watts":12}') })).status, 200));
await rotates('a session push', async () => assert.equal((await request('/api/session', { body: { session_id: '1026', goal: 'g' } })).status, 200));
await rotates('a session delete', async () => assert.equal((await request('/api/session/1026', { method: 'DELETE', body: '' })).status, 200));
await rotates('a universe-metrics push', async () => assert.equal((await request('/api/universe-metrics', { body: { n: 2 } })).status, 200));
await rotates('a sync', async () => assert.equal((await request('/api/sync', { body: { sorry_db: { stats: { done: 651, total: 7 } }, git_hash: 'abcdef1' } })).status, 200));
ok('/api/state: events, gauges, sysmetrics, sessions, universe-metrics and syncs all rotate the tag');

// 3d. Each version stamp is written after the data it versions, so a reader
// that sees the new stamp at the writing location sees the new data too.
function after(stamp, keys) {
  const at = puts.lastIndexOf(stamp);
  assert.ok(at >= 0, stamp + ' was written');
  for (const k of keys) assert.ok(puts.lastIndexOf(k) >= 0 && puts.lastIndexOf(k) < at, stamp + ' is written after ' + k);
}
puts.length = 0;
await request('/api/sync', { body: { sorry_db: { stats: { done: 652, total: 6 } }, git_hash: 'abcdef1', universe_metrics: { n: 3 }, mathlib_imports: { m: 2 }, lean_file_index: { f: 2 } } });
after('last-sync', ['current-state', 'history', 'universe-metrics', 'mathlib-imports', 'lean-file-index']);
puts.length = 0;
await request('/api/event', { body: ev('insight', 'another thought') });
after('last-activity', ['events']);
puts.length = 0;
await request('/api/session', { body: { session_id: '1027', goal: 'g' } });
after('last-activity', ['sessions']);
puts.length = 0;
await request('/api/universe-metrics', { body: { n: 4 } });
after('last-activity', ['universe-metrics']);
ok('last-sync and last-activity are written after the keys they version');

// 3e. A tag minted within 5 minutes of the newest stamp, when a distant edge
// may still pair that stamp with an older value, must not be honoured after
// the window, even if nothing is written again; a tag minted after it must
// stay valid indefinitely, or idle polls would lose their 304s.
const realNow = Date.now;
try {
  const W = Date.parse('2026-11-01T00:00:00.000Z');
  stored.set('last-sync', T0);
  stored.set('last-activity', new Date(W).toISOString());
  const at = ms => { Date.now = () => W + ms; };
  for (const path of [LIVE, LITE]) {
    at(299_000);
    const fresh = await stateTag(path);
    await expect304(path, 'W/' + fresh.etag);
    at(3_600_000);
    const later = await request(path, { inm: 'W/' + fresh.etag });
    assert.equal(later.status, 200, 'a tag minted 299 s after the write is not honoured an hour later (' + path + ')');
    at(301_000);
    const settled = await stateTag(path);
    assert.equal(settled.etag, later.headers.get('ETag'), 'once settled, the tag no longer depends on the time');
    at(86_400_000);
    await expect304(path, 'W/' + settled.etag);
  }
  // A namespace without stamps still revalidates.
  stored.delete('last-sync'); stored.delete('last-activity');
  at(0);
  const bare = await stateTag(LITE);
  at(86_400_000);
  await expect304(LITE, 'W/' + bare.etag);
} finally {
  Date.now = realNow;
}
ok('/api/state: tags minted while the stamps settle expire 5 minutes after the write; settled tags do not');

console.log('PASS dashboard ETag revalidation: ' + passed + ' cases');
