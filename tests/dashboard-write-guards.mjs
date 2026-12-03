// The guards in front of the Worker's KV writes, each of which had no test
// that could fail: the missing-SYNC_KEY refusal on every write route, the
// /api/sync body cap and its pair in scripts/push-dashboard.sh, the
// per-isolate rate limiter, and the retired /api/data/* routes (their
// unauthenticated refresh wrote KV and called third-party APIs). Runs the
// real handlers over an in-memory KV. No network.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { handleApiRequest } from '../dashboard/src/api/routes.js';

const ROUTES_SRC = readFileSync(new URL('../dashboard/src/api/routes.js', import.meta.url), 'utf8');
const PUSH_SRC = readFileSync(new URL('../scripts/push-dashboard.sh', import.meta.url), 'utf8');

const stored = new Map();
const ops = [];
function kv() {
  return {
    async put(k, v) { ops.push('put:' + k); stored.set(k, String(v)); },
    async get(k, type) { ops.push('get:' + k); const v = stored.has(k) ? stored.get(k) : null; return type === 'json' && v !== null ? JSON.parse(v) : v; },
    async delete(k) { ops.push('delete:' + k); stored.delete(k); },
    async list() { ops.push('list'); return { keys: [], list_complete: true }; },
  };
}
const env = { SYNC_KEY: 'test-only', PHYSPROOF: kv() };
async function request(path, { method = 'POST', body, key = 'test-only', target = env } = {}) {
  const url = new URL(path, 'https://example.test');
  const init = { method, headers: key ? { 'X-Sync-Key': key } : {} };
  if (body !== undefined) init.body = body;
  return handleApiRequest(new Request(url, init), target, url.pathname, url);
}
const puts = () => ops.filter(o => !o.startsWith('get:')).length;
let passed = 0;
function ok(name) { passed++; console.log('PASS ' + name); }

// 1. Without SYNC_KEY every write route refuses with 500 before touching KV.
// The routes are read from the router, so a new write route is covered too.
const writes = [...ROUTES_SRC.matchAll(/path === "(\/api\/[\w-]+)" && request\.method === "POST"/g)].map(m => ['POST', m[1]])
  .concat([...ROUTES_SRC.matchAll(/path\.startsWith\("(\/api\/[\w-]+\/)"\) && request\.method === "DELETE"/g)].map(m => ['DELETE', m[1] + '1']));
assert.ok(writes.length >= 12, 'found the write routes (' + writes.length + ')');
const unkeyed = { PHYSPROOF: kv() };
for (const [method, path] of writes) {
  ops.length = 0;
  const r = await request(path, { method, body: '{}', target: unkeyed });
  assert.equal(r.status, 500, method + ' ' + path + ' without SYNC_KEY');
  assert.match((await r.json()).error, /^SYNC_KEY not configured/);
  assert.equal(ops.length, 0, method + ' ' + path + ' touches no KV without SYNC_KEY');
}
ok('every write route (' + writes.length + ') answers 500 without SYNC_KEY and touches no KV');

// 2. /api/sync caps its body at 24 MiB of UTF-16 units, and push-dashboard.sh
// refuses the same 25,165,824 bytes before posting (bytes are never fewer
// than units, so the client refuses first). Both sides of the boundary,
// with the number taken from the script.
const pushCaps = [...PUSH_SRC.matchAll(/"\$PAYLOAD(?:_OUT)?_SIZE" -gt (\d+)/g)].map(m => Number(m[1]));
assert.ok(pushCaps.length >= 1, 'push-dashboard.sh compares the payload size');
assert.equal(new Set(pushCaps).size, 1, 'push-dashboard.sh uses one cap: ' + pushCaps.join(', '));
const SYNC_CAP = pushCaps[0];
assert.equal(SYNC_CAP, 24 * 1024 * 1024);
const head = '{"git_hash":"abcdef1","sorry_db":{"stats":{"done":1,"total":2}},"pad":"';
const syncBody = units => head + 'x'.repeat(units - head.length - 2) + '"}';
ops.length = 0;
let r = await request('/api/sync', { body: syncBody(SYNC_CAP + 1) });
assert.equal(r.status, 413, 'one unit over the cap is refused');
assert.equal(r.headers.get('Content-Type'), 'application/json');
assert.deepEqual(await r.json(), { error: 'Request too large' });
assert.equal(puts(), 0, 'a refused sync writes nothing');
r = await request('/api/sync', { body: syncBody(SYNC_CAP) });
assert.equal(r.status, 200, 'a body of exactly the cap is accepted');
assert.equal(JSON.parse(stored.get('current-state')).sorry_db.stats.done, 1);
ok('/api/sync refuses cap+1 units with 413 and no writes, accepts the cap, and matches push-dashboard.sh');

// 3. The in-memory rate limiter: 120 POSTs per endpoint per minute per
// isolate, then 429 with nothing written; other endpoints keep their own
// budget, and the window slides.
const realNow = Date.now;
let now = realNow();
Date.now = () => now;
try {
  for (let i = 0; i < 120; i++) {
    r = await request('/api/claude-nature', { body: '{"content":"x"}' });
    assert.equal(r.status, 200, 'request ' + (i + 1) + ' of 120 is allowed');
  }
  ops.length = 0;
  r = await request('/api/claude-nature', { body: '{"content":"x"}' });
  assert.equal(r.status, 429, 'the 121st request in a minute is limited');
  assert.equal(r.headers.get('Content-Type'), 'application/json');
  assert.equal(r.headers.get('Access-Control-Allow-Origin'), 'https://physproof.thisness.us');
  assert.deepEqual(await r.json(), { error: 'Rate limit exceeded' });
  assert.equal(ops.length, 0, 'a limited request touches no KV');
  r = await request('/api/annotations', { body: '{"annotations":[]}' });
  assert.equal(r.status, 200, 'another endpoint has its own bucket');
  now += 59999;
  assert.equal((await request('/api/claude-nature', { body: '{"content":"x"}' })).status, 429, 'still limited inside the minute');
  now += 2;
  assert.equal((await request('/api/claude-nature', { body: '{"content":"x"}' })).status, 200, 'allowed once the oldest request is a minute old');
  // Unauthenticated requests are refused before they can spend the
  // endpoint budget, and failed keys are limited per address before any
  // key is compared: 30 failures a minute, then 429 for every write from
  // that address (a right key too) until the oldest failure is a minute old.
  now += 120000;
  for (let i = 0; i < 30; i++) assert.equal((await request('/api/diagrams', { body: '{}', key: 'wrong' })).status, 401);
  ops.length = 0;
  r = await request('/api/diagrams', { body: '{}', key: 'wrong' });
  assert.equal(r.status, 429, 'the 31st failure in a minute is limited');
  assert.deepEqual(await r.json(), { error: 'Rate limit exceeded' });
  assert.equal((await request('/api/sync', { body: '{}' })).status, 429, 'a limited address cannot write with a right key either');
  assert.equal(ops.length, 0, 'limited requests touch no KV');
  const otherIp = new Request('https://example.test/api/diagrams', { method: 'POST', headers: { 'X-Sync-Key': 'test-only', 'CF-Connecting-IP': '192.0.2.7' }, body: '{"diagrams":[]}' });
  assert.equal((await handleApiRequest(otherIp, env, '/api/diagrams', new URL(otherIp.url))).status, 200, 'other addresses are unaffected');
  now += 60001;
  assert.equal((await request('/api/diagrams', { body: '{"diagrams":[]}' })).status, 200, 'allowed again once the failures are a minute old');
} finally {
  Date.now = realNow;
}
ok('the rate limiter allows 120 per endpoint per minute, then 429s without writing, and slides; failed keys are limited per address');

// 3b. Per-writer keys (SYNC_KEYS): each key writes only its scopes, a
// "metrics" key posts gauge events only, every accepted write logs its key
// id, and the legacy SYNC_KEY keeps working beside them.
{
  const scoped = { ...env, SYNC_KEYS: JSON.stringify({
    daemon: { key: 'daemon-key-0123456789', scopes: ['metrics'] },
    reporter: { key: 'reporter-key-0123456789', scopes: ['reports'] },
    short: { key: 'too-short', scopes: ['*'] },
  }) };
  const logs = [];
  const realLog = console.log;
  console.log = (...a) => { if (typeof a[0] === 'string' && a[0].startsWith('{"write"')) logs.push(JSON.parse(a[0])); else realLog(...a); };
  try {
    const ev = type => JSON.stringify({ type, message: type === 'context' ? '1/10' : 'x', session_id: 's1', timestamp: new Date().toISOString() });
    assert.equal((await request('/api/event', { body: ev('context'), key: 'daemon-key-0123456789', target: scoped })).status, 200, 'metrics key posts a gauge');
    ops.length = 0;
    r = await request('/api/event', { body: ev('insight'), key: 'daemon-key-0123456789', target: scoped });
    assert.equal(r.status, 403, 'metrics key cannot post feed content');
    assert.equal(puts(), 0);
    r = await request('/api/sync', { body: '{}', key: 'daemon-key-0123456789', target: scoped });
    assert.equal(r.status, 403, 'metrics key cannot sync');
    assert.match((await r.json()).error, /^forbidden/);
    assert.equal((await request('/api/diagrams', { body: '{"diagrams":[]}', key: 'reporter-key-0123456789', target: scoped })).status, 403, 'a key writes only its scopes');
    assert.equal((await request('/api/reports', { body: '{"reports":[]}', key: 'reporter-key-0123456789', target: scoped })).status !== 403, true, 'and may write its own');
    assert.equal((await request('/api/annotations', { body: '{"annotations":[]}', key: 'too-short', target: scoped })).status, 401, 'keys under 16 characters are ignored');
    assert.equal((await request('/api/annotations', { body: '{"annotations":[]}', target: scoped })).status, 200, 'the legacy SYNC_KEY still works');
    const keysOnly = { PHYSPROOF: env.PHYSPROOF, SYNC_KEYS: scoped.SYNC_KEYS };
    assert.equal((await request('/api/event', { body: ev('context'), key: 'daemon-key-0123456789', target: keysOnly })).status, 200, 'SYNC_KEYS works without SYNC_KEY');
    assert.equal((await request('/api/event', { body: ev('context'), target: keysOnly })).status, 401, 'and then the old key is gone');
  } finally { console.log = realLog; }
  assert.ok(logs.some(l => l.key_id === 'daemon' && l.write === 'event'), 'accepted writes log their key id');
  assert.ok(logs.some(l => l.key_id === 'legacy' && l.write === 'annotations'), 'the legacy key logs as legacy');
  assert.ok(logs.some(l => l.key_id === 'daemon' && l.write === 'forbidden' && l.scope === 'sync'), 'refused scopes are logged');
  assert.ok(!JSON.stringify(logs).includes('0123456789'), 'no key material is logged');
}
ok('SYNC_KEYS: per-writer keys are scoped per route, metrics keys post gauges only, and writes log the key id');

// 3c. Read routes that check a key (/api/briefing here) share the failure
// limit: wrong keys count, and a limited address reads as anonymous even
// with a right key, so a read route is no unlimited key oracle. Requests
// without a key are never counted.
{
  const realNow = Date.now;
  let now = realNow() + 7200000;
  Date.now = () => now;
  const brief = key => {
    const u = new URL('https://example.test/api/briefing');
    const headers = { 'CF-Connecting-IP': '198.51.100.9' };
    if (key) headers['X-Sync-Key'] = key;
    return handleApiRequest(new Request(u, { headers }), env, u.pathname, u);
  };
  try {
    for (let i = 0; i < 40; i++) assert.equal((await brief(null)).status, 401, 'no key is anonymous');
    assert.equal((await brief('test-only')).status, 200, 'keyless reads did not count as failures');
    for (let i = 0; i < 30; i++) assert.equal((await brief('wrong')).status, 401);
    assert.equal((await brief('test-only')).status, 401, 'a limited address reads as anonymous with a right key');
    now += 60001;
    assert.equal((await brief('test-only')).status, 200, 'and is served again once the failures are a minute old');
  } finally { Date.now = realNow; }
}
ok('read routes count wrong keys against the per-address failure limit');

// 4. /api/data/* is retired: the normal API 404, no KV access, no upstream fetch.
const realFetch = globalThis.fetch;
let fetched = 0;
globalThis.fetch = async () => { fetched++; throw new Error('no network in this test'); };
try {
  for (const [method, path] of [['GET', '/api/data/pdg'], ['GET', '/api/data/'], ['POST', '/api/data/pdg/refresh'], ['POST', '/api/data/hepdata/refresh']]) {
    ops.length = 0;
    r = await request(path, { method, key: method === 'POST' ? undefined : null });
    assert.equal(r.status, 404, method + ' ' + path);
    assert.equal(await r.text(), 'Not found');
    assert.equal(r.headers.get('Cache-Control'), 'no-cache, no-store');
    assert.equal(ops.length, 0, method + ' ' + path + ' touches no KV');
  }
  assert.equal(fetched, 0, 'nothing is fetched upstream');
} finally {
  globalThis.fetch = realFetch;
}
assert.ok(!/["'`]\/api\/data\/|handleDataRequest/.test(ROUTES_SRC.replace(/\/\/.*$/gm, '')), 'the router no longer dispatches /api/data/');
ok('/api/data/* answers the normal 404 and touches neither KV nor the network');

// 5. /api/analytics is public, so its upstream queries are bounded: only
// days 7/30/90, bots 0/1 and the three views are accepted (400 otherwise,
// before KV or the network), a failed upstream answer is cached for a
// minute, and cache misses are limited to 10 a minute per address.
{
  const aEnv = { ...env, CF_ANALYTICS_TOKEN: 'test', CF_ACCOUNT_TAG: 'test', CF_SITE_TAG: 'test', PHYSPROOF: kv() };
  const realFetch = globalThis.fetch;
  const realNow = Date.now;
  let now = realNow() + 3600000;
  Date.now = () => now;
  let upstream = 0;
  globalThis.fetch = async () => { upstream++; return Response.json({ data: { viewer: { accounts: [] } } }); };
  try {
    for (const q of ['days=1', 'days=89', 'days=abc', 'days=30&view=other', 'days=30&bots=2']) {
      ops.length = 0;
      r = await request('/api/analytics?' + q, { method: 'GET', key: null, target: aEnv });
      assert.equal(r.status, 400, q);
      assert.equal(ops.length, 0, q + ' touches no KV');
    }
    assert.equal(upstream, 0, 'refused parameters never reach Cloudflare');
    r = await request('/api/analytics?days=30', { method: 'GET', key: null, target: aEnv });
    assert.equal(r.status, 502);
    const after = upstream;
    r = await request('/api/analytics?days=30', { method: 'GET', key: null, target: aEnv });
    assert.equal(r.status, 502, 'the cached failure is served');
    assert.equal(upstream, after, 'a failed answer is not re-queried within a minute');
    now += 60001;
    await request('/api/analytics?days=30', { method: 'GET', key: null, target: aEnv });
    assert.ok(upstream > after, 'and is retried after it');
    now += 120000;
    const misses = ['reach', 'experience', 'service'].flatMap(v => [7, 30, 90].flatMap(d => ['0', '1'].map(b => 'days=' + d + '&view=' + v + '&bots=' + b)));
    assert.equal(misses.length, 18);
    const statuses = [];
    for (const q of misses.slice(0, 11)) statuses.push((await request('/api/analytics?' + q, { method: 'GET', key: null, target: aEnv })).status);
    assert.ok(statuses.slice(0, 10).every(s => s !== 429), 'ten misses a minute are allowed');
    assert.equal(statuses[10], 429, 'the eleventh miss in a minute is limited');
    r = await request('/api/analytics?days=30', { method: 'GET', key: null, target: aEnv });
    assert.notEqual(r.status, 429, 'a cached answer is still served to a limited address');
  } finally {
    globalThis.fetch = realFetch;
    Date.now = realNow;
  }
}
ok('/api/analytics accepts a fixed parameter set, caches failures and limits cache misses');

console.log('PASS dashboard write guards: ' + passed + ' cases');
