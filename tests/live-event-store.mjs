// Exercise the production SQLite Durable Object in workerd, through Miniflare.
// No deployed service, credentials, or fake SQL implementation is involved.
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { resolve } from 'node:path';
import { handleApiRequest } from '../dashboard/src/api/routes.js';
import { eventIdentityFingerprint, LIVE_EVENT_OBJECT_NAME, LIVE_EVENT_MAX_BYTES, LIVE_EVENT_RING_MAX_BYTES, readLiveEventSnapshot } from '../dashboard/src/api/event-client.js';

const root = fileURLToPath(new URL('../', import.meta.url));
const require = createRequire(new URL('../dashboard/package.json', import.meta.url));
let workerScript;

// Shared with the API regressions: real DO storage, with their existing fake
// KV retained only for unrelated dashboard data and deliberate KV failures.
export async function createLiveEventFixture(legacyEvents = []) {
  const { build } = require('esbuild');
  const { Miniflare, Log, LogLevel } = require('miniflare');
  workerScript ||= build({
    stdin: { contents: "export { PhysProofEventStore } from './dashboard/src/api/event-store.js'; export default { fetch() { return new Response('fixture'); } };", resolveDir: root },
    bundle: true, format: 'esm', platform: 'neutral', write: false,
  }).then(result => result.outputFiles[0].text);
  const options = {
    modules: true, script: await workerScript, compatibilityDate: '2025-12-01',
    kvNamespaces: ['PHYSPROOF'],
    durableObjects: { LIVE_EVENTS: { className: 'PhysProofEventStore', useSQLite: true } },
    log: new Log(LogLevel.NONE),
  };
  const mf = new Miniflare(options);
  try {
    const kv = await mf.getKVNamespace('PHYSPROOF');
    if (legacyEvents !== null) await kv.put('events', JSON.stringify(legacyEvents));
    const namespace = await mf.getDurableObjectNamespace('LIVE_EVENTS');
    return { namespace, kv, dispose: () => mf.dispose(), async restart() {
      // Changing the script replaces workerd, preserving this Miniflare
      // instance's storage. The next request constructs a fresh DO instance.
      await mf.setOptions({ ...options, script: options.script + '\n// restart fixture' });
      this.kv = await mf.getKVNamespace('PHYSPROOF');
      this.namespace = await mf.getDurableObjectNamespace('LIVE_EVENTS');
      return this.namespace;
    } };
  } catch (error) {
    await mf.dispose();
    throw error;
  }
}

function apiHarness(namespace) {
  const stored = new Map(), puts = [], failPuts = new Set();
  const env = { SYNC_KEY: 'test-only', LIVE_EVENTS: namespace, PHYSPROOF: {
    async get(key, type) { const v = stored.get(key) ?? null; return type === 'json' && v !== null ? JSON.parse(v) : v; },
    async put(key, value) { if (failPuts.has(key)) throw new Error('injected KV failure'); puts.push(key); stored.set(key, value); },
  } };
  const request = (path, body, headers = {}) => {
    const url = new URL(path, 'https://example.test');
    return handleApiRequest(new Request(url, body === undefined ? { headers } : {
      method: 'POST', headers: { 'X-Sync-Key': 'test-only', ...headers }, body: JSON.stringify(body),
    }), env, url.pathname, url);
  };
  return { env, stored, puts, failPuts, request, snapshot: () => readLiveEventSnapshot(env) };
}

const stamp = '2026-11-02T19:00:00.000Z';
const event = (id, message = 'Observed evidence') => ({
  event_id: id, session_id: '1028', investigation_id: 'atomic-live-events', agent: 'Codex test',
  timestamp: stamp, type: 'insight', target: 'concurrency', message,
});
async function prepared(input) {
  return { ...input, received_at: stamp, ...(input.event_id ? { _identity_sha256: await eventIdentityFingerprint(input) } : {}) };
}
async function appendPrepared(namespace, input) {
  const stub = namespace.get(namespace.idFromName(LIVE_EVENT_OBJECT_NAME));
  return stub.fetch('https://live-events.internal/append', {
    method: 'POST', body: JSON.stringify(await prepared(input)),
  });
}

async function main() {
  let passed = 0;
  const ok = label => { passed++; console.log('PASS ' + label); };
  const fixture = await createLiveEventFixture(null);
  try {
    const h = apiHarness(fixture.namespace);
    // Four collision classes: distinct IDs, exact retries, conflicting IDs,
    // and old callers without IDs. All overlap at the actual DO boundary.
    const distinct = Array.from({ length: 24 }, (_, i) => event('distinct-' + i));
    const responses = await Promise.all(distinct.map(e => h.request('/api/event', e)));
    assert.ok(responses.every(r => r.status === 200));
    let snapshot = await h.snapshot();
    assert.equal(snapshot.events.length, 24);
    assert.deepEqual(new Set(snapshot.events.map(e => e.event_id)), new Set(distinct.map(e => e.event_id)));
    assert.equal(snapshot.revision, 24);
    ok('concurrent distinct IDs all survive their successful acknowledgements');

    const identical = await Promise.all(Array.from({ length: 8 }, () => h.request('/api/event', event('retry'))));
    assert.ok(identical.every(r => r.status === 200));
    const replies = await Promise.all(identical.map(r => r.json()));
    assert.equal(replies.filter(r => r.duplicate).length, 7);
    snapshot = await h.snapshot();
    assert.equal(snapshot.events.filter(e => e.event_id === 'retry').length, 1);
    assert.equal(snapshot.revision, 25);
    ok('concurrent exact retries commit once and preserve revision');

    const conflicts = await Promise.all(['first', 'second'].map(m => h.request('/api/event', event('conflict', m))));
    assert.deepEqual(conflicts.map(r => r.status).sort(), [200, 409]);
    const winner = conflicts.findIndex(r => r.status === 200);
    snapshot = await h.snapshot();
    assert.equal(snapshot.events.find(e => e.event_id === 'conflict').message, ['first', 'second'][winner]);
    assert.equal(snapshot.revision, 26);
    ok('concurrent conflicting identities reject the loser without replacing the winner');

    const legacy = { type: 'note', target: 'legacy', message: 'same legacy text', session_id: '1028' };
    const oldCallers = await Promise.all(Array.from({ length: 8 }, () => h.request('/api/event', legacy)));
    assert.ok(oldCallers.every(r => r.status === 200));
    snapshot = await h.snapshot();
    assert.equal(snapshot.events.filter(e => e.target === 'legacy').length, 1);
    assert.equal(snapshot.revision, 34, 'legacy retries still refresh activity, as before');
    assert.equal(h.puts.includes('events'), false, 'the legacy ring is never rewritten');
    ok('concurrent legacy text retries retain one row without rewriting KV');

    const mixed = event('mixed-identity', 'identified and legacy coexist');
    assert.equal((await h.request('/api/event', mixed)).status, 200);
    const { event_id, ...idless } = mixed;
    assert.equal((await h.request('/api/event', idless)).status, 200);
    assert.equal((await h.request('/api/event', idless)).status, 200);
    assert.equal((await h.snapshot()).events.filter(e => e.message === mixed.message).length, 2);
    ok('identified and legacy rows with matching text stay distinct; legacy retries deduplicate');

    const promoted = event('promoted', '[hypothesis]Candidate mechanism');
    assert.equal((await h.request('/api/event', promoted)).status, 200);
    assert.equal((await h.request('/api/event', promoted)).status, 200);
    assert.equal((await h.request('/api/event', { ...promoted, type: 'hypothesis', message: 'Candidate mechanism' })).status, 409);
    const row = (await h.snapshot()).events.find(e => e.event_id === 'promoted');
    assert.equal(row.type, 'hypothesis'); assert.equal(row.message, 'Candidate mechanism');
    assert.equal(row.agent, promoted.agent); assert.equal(row.timestamp, stamp);
    assert.ok(Number.isFinite(Date.parse(row.received_at)));
    assert.equal((await h.request('/api/event', event('unauthorized'), { 'X-Sync-Key': 'wrong' })).status, 401);
    assert.equal((await h.request('/api/event', { ...event('../invalid') })).status, 400);
    ok('authentication, identity validation, attribution and transformations precede storage');

    const explanation = { ...event('explanation', '<svg viewBox="0 0 1 1"><title>Evidence</title></svg>'),
      type: 'explain', channel: 'cognition', body: { reasoning: 'x'.repeat(14000), uncertainty: ['unmeasured'] },
      details: { received_at: 'nested author field', ordered: [1, 2] }, received_at: '1900-01-01T00:00:00Z' };
    assert.equal((await h.request('/api/event', explanation)).status, 200);
    const explained = (await (await h.request('/api/events?channel=cognition&type=explain')).json())[0];
    assert.deepEqual(explained.body, explanation.body); assert.deepEqual(explained.details, explanation.details);
    assert.equal(explained.message, explanation.message); assert.equal(explained.channel, 'cognition');
    assert.notEqual(explained.received_at, explanation.received_at);
    assert.equal(explained._identity_sha256, await eventIdentityFingerprint(explanation));
    ok('explanation, channel, SVG message and structured body survive authoritative readback');

    // Freeze all activity stamps and fail the compatibility KV stamp. Only
    // the transaction's revision can invalidate these previously cached bodies.
    h.failPuts.add('last-activity');
    h.stored.set('last-activity', '2099-01-01T00:00:00Z');
    for (const mode of ['', '&lite=1']) {
      const path = '/api/state?include=events' + mode;
      const before = await h.request(path), tag = before.headers.get('ETag');
      assert.equal(before.status, 200);
      assert.equal((await h.request(path, undefined, { 'If-None-Match': 'W/' + tag })).status, 304);
      const id = mode ? 'etag-lite' : 'etag-full';
      assert.equal((await h.request('/api/event', event(id))).status, 200, 'committed event survives compatibility stamp failure');
      const after = await h.request(path, undefined, { 'If-None-Match': tag });
      assert.equal(after.status, 200); assert.notEqual(after.headers.get('ETag'), tag);
      assert.ok((await after.json()).events.some(e => e.event_id === id));
    }
    ok('full and lite state tags use the committed event revision even with stale or failing KV');

    // Force an append between the snapshot and KV reads. Its response must
    // use the original snapshot/tag pair; the next request then sees the append.
    const before = await h.request('/api/state?include=events');
    const beforeBody = await before.json(), beforeTag = before.headers.get('ETag');
    const get = h.env.PHYSPROOF.get;
    let inserted = false;
    h.env.PHYSPROOF.get = async (...args) => {
      if (!inserted) { inserted = true; assert.equal((await appendPrepared(fixture.namespace, event('during-read'))).status, 200); }
      return get(...args);
    };
    const racing = await h.request('/api/state?include=events');
    h.env.PHYSPROOF.get = get;
    assert.equal(racing.headers.get('ETag'), beforeTag);
    assert.deepEqual((await racing.json()).events, beforeBody.events);
    assert.equal((await h.request('/api/state?include=events', undefined, { 'If-None-Match': beforeTag })).status, 200);
    ok('one coherent snapshot supplies both the state body and its event revision');

    // Bypass only the HTTP rate limiter for a retention-sized storage workload.
    // Each individual event stays below the public 100 KiB cap, while the ring
    // is much larger than the Durable Object KV 128 KiB per-value limit.
    for (let start = 0; start < 1005; start += 50) {
      const batch = Array.from({ length: Math.min(50, 1005 - start) }, (_, offset) => event('retained-' + (start + offset), 'x'.repeat(400)));
      assert.ok((await Promise.all(batch.map(e => appendPrepared(fixture.namespace, e)))).every(r => r.status === 200));
    }
    snapshot = await h.snapshot();
    assert.equal(snapshot.events.length, 1000);
    assert.equal(snapshot.events.some(e => e.event_id === 'distinct-0'), false);
    assert.ok(JSON.stringify(snapshot.events).length > 128 * 1024);
    assert.equal((await appendPrepared(fixture.namespace, event('retained-1004'))).status, 409);
    assert.equal((await appendPrepared(fixture.namespace, event('distinct-0'))).status, 200, 'identity retention remains bounded by the retained ring');
    assert.equal((await h.request('/api/events?limit=not-a-number')).status, 200);
    assert.equal((await (await h.request('/api/events?limit=not-a-number')).json()).length, 50);
    assert.equal((await (await h.request('/api/events?limit=10000')).json()).length, 1000);
    assert.equal((await (await h.request('/api/state?include=events')).json()).events.length, 400);
    assert.ok((await (await h.request('/api/events?channel=cognition&limit=1000')).json()).every(e => e.type === 'insight'));
    assert.deepEqual(await (await h.request('/api/events?channel=build')).json(), []);
    ok('SQL rows retain 1000 events above 128 KiB; public tails and filters remain compatible');
  } finally { await fixture.dispose(); }

  const imported = await prepared(event('imported'));
  const migration = await createLiveEventFixture([imported, { ...imported }, { type: 'note', message: 'old without identity', timestamp: stamp }]);
  try {
    const h = apiHarness(migration.namespace);
    const initial = await h.snapshot();
    assert.equal(initial.events.length, 2); assert.equal(initial.revision, 2);
    assert.deepEqual(initial.events[0], imported); assert.equal(initial.lastActivity, stamp);
    assert.equal((await h.request('/api/event', event('imported'))).status, 200);
    assert.equal((await h.request('/api/event', event('imported', 'changed'))).status, 409);
    await migration.kv.put('events', JSON.stringify([event('late-legacy-write')]));
    assert.deepEqual(await h.snapshot(), initial, 'legacy KV imports only once');
    h.env.LIVE_EVENTS = await migration.restart();
    assert.deepEqual(await h.snapshot(), initial, 'a fresh constructor preserves SQL state and never reimports changed KV');
    assert.deepEqual(await migration.kv.get('events', 'json'), [event('late-legacy-write')], 'migration never rewrites KV');
    ok('legacy migration preserves payloads, deduplicates IDs, and runs once across runtime restart');
  } finally { await migration.dispose(); }

  const conflictingImport = await createLiveEventFixture([event('ambiguous', 'a'), event('ambiguous', 'b')]);
  try {
    const h = apiHarness(conflictingImport.namespace);
    assert.equal((await h.request('/api/events')).status, 503);
    assert.equal((await h.request('/api/event', event('after-bad-import'))).status, 503);
    assert.equal(h.puts.length, 0);
    assert.equal((await conflictingImport.kv.get('events', 'json')).length, 2);
    ok('conflicting legacy identities fail closed without choosing or erasing evidence');
  } finally { await conflictingImport.dispose(); }

  const boundary = await createLiveEventFixture(null);
  try {
    const h = apiHarness(boundary.namespace);
    const old = { type: 'note', target: 'dedup-window', message: 'at the boundary' };
    assert.equal((await appendPrepared(boundary.namespace, old)).status, 200);
    for (let start = 0; start < 499; start += 50) {
      const replies = await Promise.all(Array.from({ length: Math.min(50, 499 - start) }, (_, i) =>
        appendPrepared(boundary.namespace, event('window-' + (start + i)))));
      assert.ok(replies.every(r => r.status === 200));
    }
    assert.equal((await appendPrepared(boundary.namespace, old)).status, 200);
    assert.equal((await h.snapshot()).events.filter(e => e.target === old.target).length, 1, '499 newer ID rows leave legacy row in dedup window');
    assert.equal((await appendPrepared(boundary.namespace, event('window-499'))).status, 200);
    assert.equal((await appendPrepared(boundary.namespace, old)).status, 200);
    assert.equal((await h.snapshot()).events.filter(e => e.target === old.target).length, 2, '500 newer ID rows age legacy row out of dedup window');
    ok('legacy dedup window counts all rows and preserves the exact 499/500 boundary');
  } finally { await boundary.dispose(); }

  // A full ring of maximum-sized stored events checks actual UTF-8
  // accounting (lambda is two bytes), acknowledgement and failure atomicity.
  const largeRing = Array.from({ length: 1000 }, (_, i) => ({ ...event('capacity-' + i),
    body: 'λ'.repeat(3900), received_at: stamp, _identity_sha256: '0'.repeat(64) }));
  for (let i = 0; i < largeRing.length; i++) {
    largeRing[i].body += 'x'.repeat(LIVE_EVENT_MAX_BYTES - Buffer.byteLength(JSON.stringify(largeRing[i])));
    largeRing[i]._identity_sha256 = await eventIdentityFingerprint(largeRing[i]);
    assert.equal(Buffer.byteLength(JSON.stringify(largeRing[i])), LIVE_EVENT_MAX_BYTES);
  }
  assert.equal(Buffer.byteLength(JSON.stringify(largeRing)), LIVE_EVENT_MAX_BYTES * 1000 + 1001);
  assert.ok(Buffer.byteLength(JSON.stringify(largeRing)) <= LIVE_EVENT_RING_MAX_BYTES);
  const capacity = await createLiveEventFixture(largeRing);
  try {
    const h = apiHarness(capacity.namespace);
    const initial = await h.snapshot();
    assert.equal(initial.events.length, 1000);
    assert.equal((await h.request('/api/event', largeRing[0])).status, 200, 'capacity cannot break exact retry');
    assert.equal((await h.request('/api/event', { ...largeRing[0], message: 'changed' })).status, 409);
    const overflow = await h.request('/api/event', { ...event('capacity-overflow'), body: 'λ'.repeat(45000) });
    assert.equal(overflow.status, 413);
    assert.deepEqual(await overflow.json(), { error: 'Prepared live event exceeds the 16 KiB stored event limit; event was not stored.' });
    assert.equal(overflow.headers.get('Content-Type'), 'application/json');
    assert.equal(overflow.headers.get('Access-Control-Allow-Origin'), 'https://physproof.thisness.us');
    assert.equal(h.puts.length, 0, 'capacity rejection does not write the compatibility stamp');
    assert.deepEqual(await h.snapshot(), initial, 'overflow leaves content, activity and revision unchanged');
    const maximum = await prepared({ ...event('capacity-maximum'), body: 'λ'.repeat(3900) });
    maximum.body += 'x'.repeat(LIVE_EVENT_MAX_BYTES - Buffer.byteLength(JSON.stringify(maximum)));
    maximum._identity_sha256 = await eventIdentityFingerprint(maximum);
    assert.equal((await h.request('/api/event', maximum)).status, 200, 'a full ring always admits another within-cap record');
    assert.equal(Buffer.byteLength(JSON.stringify((await h.snapshot()).events)), LIVE_EVENT_MAX_BYTES * 1000 + 1001);
    assert.equal((await h.request('/api/event', event('capacity-small'))).status, 200);
    const after = await h.snapshot();
    assert.equal(after.events.length, 1000); assert.equal(after.revision, initial.revision + 2);
    assert.equal(after.events.some(e => e.event_id === 'capacity-0'), false);
    assert.ok(after.events.some(e => e.event_id === 'capacity-small'));
    assert.ok(Buffer.byteLength(JSON.stringify(after.events)) < LIVE_EVENT_RING_MAX_BYTES);
    ok('1000 maximum-sized records remain readable; oversized records get atomic 413 and valid replacements always fit');
  } finally { await capacity.dispose(); }
  const oversizedLegacy = await createLiveEventFixture([...largeRing, { ...event('oversized-import'), body: 'x'.repeat(2 * 1024 * 1024) }]);
  try {
    const h = apiHarness(oversizedLegacy.namespace);
    assert.equal((await h.request('/api/events')).status, 503);
    assert.equal((await h.request('/api/event', event('after-oversized-import'))).status, 503);
    assert.equal(h.puts.length, 0);
    assert.equal((await oversizedLegacy.kv.get('events', 'json')).length, 1001);
    ok('oversized legacy bootstrap fails closed and preserves the original KV snapshot');
  } finally { await oversizedLegacy.dispose(); }
  const expandingLegacy = await createLiveEventFixture(null);
  try {
    const numbers = '[' + Array(800).fill('1e20').join(',') + ']';
    const compact = '[' + Array.from({ length: 1000 }, (_, i) =>
      '{"type":"note","message":"numeric-' + i + '","body":' + numbers + '}').join(',') + ']';
    assert.ok(Buffer.byteLength(compact) < LIVE_EVENT_RING_MAX_BYTES);
    assert.ok(Buffer.byteLength(JSON.stringify(JSON.parse(compact))) > LIVE_EVENT_RING_MAX_BYTES);
    await expandingLegacy.kv.put('events', compact);
    const h = apiHarness(expandingLegacy.namespace);
    assert.equal((await h.request('/api/events')).status, 503, 'capacity applies to serialized SQL rows, not just raw KV bytes');
    assert.equal(await expandingLegacy.kv.get('events'), compact);
    ok('legacy numeric expansion cannot bypass the serialized ring capacity invariant');
  } finally { await expandingLegacy.dispose(); }

  for (const namespace of [undefined, { idFromName: () => 'id', get: () => ({ fetch: async () => { throw new Error('unreachable'); } }) }]) {
    const h = apiHarness(namespace);
    for (const path of ['/api/events', '/api/state?include=events', '/api/state?include=events&lite=1']) {
      assert.equal((await h.request(path)).status, 503);
    }
    assert.equal((await h.request('/api/event', event('unavailable'))).status, 503);
    assert.equal(h.puts.length, 0);
    assert.equal((await h.request('/api/state?include=sessions')).status, 200);
    assert.equal((await h.request('/api/event', { type: 'context', message: '1/2' })).status, 200);
  }
  ok('missing or unreachable bindings fail closed while unrelated state and gauges remain available');
  console.log('PASS live event store: ' + passed + ' cases using production SQLite storage in Miniflare');
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) await main();
