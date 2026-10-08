// s920 W2 (META/s920-header-freshness/DESIGN.md §2.5): the header pill's
// heartbeats summary lives in its own small KV key, "heartbeats-summary",
// written by POST /api/heartbeats and by /api/sync, and GET /api/intelligence
// overlays it when it is newer content than the blob's own copy: a higher
// count, or an equal count with a newer `generated` stamp (the stamp alone is
// the extraction time, so a POST from a checkout that is behind must not roll
// the pill back).
// The ~1.4 MB intelligence blob itself is never rewritten by a heartbeat POST
// (a read-modify-write would race /api/sync). Runs the real worker handler
// over an in-memory KV. No network.
import assert from 'node:assert/strict';
import { handleApiRequest } from '../dashboard/src/api/routes.js';

const stored = new Map();
const puts = [];
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(k, v) { puts.push(k); stored.set(k, v); },
  async get(k, type) { const v = stored.get(k); return type === 'json' && v ? JSON.parse(v) : v || null; },
} };
async function request(path, { body, raw, key = 'test-only', method } = {}) {
  const url = new URL(path, 'https://example.test');
  const init = body === undefined && raw === undefined ? {} : {
    method: method || 'POST', headers: { 'X-Sync-Key': key }, body: raw !== undefined ? raw : JSON.stringify(body),
  };
  return handleApiRequest(new Request(url, init), env, url.pathname, url);
}
const kv = k => (stored.has(k) ? JSON.parse(stored.get(k)) : null);
let passed = 0;
function ok(name) { passed++; console.log('PASS ' + name); }

const T0 = '2026-10-07T00:32:13+00:00';
const T1 = '2026-10-07T01:40:00+00:00';
const T2 = '2026-10-07T02:55:00+00:00';
const heartbeats = (count, generated, label) => ({
  count, latest_label: label, generated,
  entries: [{ label: 'a', svg: '<svg/>' }, { label: 'b', svg: '   ' }, { label: 'c' }, { label: 'd', svg: '<svg></svg>' }],
});

// 1. Auth first: an unauthenticated heartbeat POST writes nothing.
let response = await request('/api/heartbeats', { body: heartbeats(4, T1, '689'), key: 'wrong' });
assert.equal(response.status, 401);
assert.equal(puts.length, 0, 'a rejected POST writes no key');
ok('unauthenticated heartbeat POST is refused and writes nothing');

// 2. POST /api/heartbeats stores the body verbatim and derives the summary.
const hbBody = JSON.stringify(heartbeats(4, T1, '689'));
response = await request('/api/heartbeats', { raw: hbBody });
assert.equal(response.status, 200);
const posted = await response.json();
assert.equal(stored.get('heartbeats'), hbBody, 'the heartbeats body is stored byte-for-byte');
const expected = { count: 4, svg_count: 2, latest_label: '689', generated: T1 };
assert.deepEqual(kv('heartbeats-summary'), expected, 'summary shape and rule match push-dashboard.sh');
assert.deepEqual(posted.summary, expected, 'the response reports the summary it wrote');
assert.ok(!stored.has('intelligence'), 'the intelligence blob is not touched by a heartbeat POST');
ok('POST /api/heartbeats writes heartbeats verbatim plus the {count, svg_count, latest_label, generated} summary');

// count falls back to the entry count, like push-dashboard.sh's heartbeats.get('count', len(entries)).
response = await request('/api/heartbeats', { body: { entries: [{ svg: 'x' }], latest_label: null, generated: T1 } });
assert.deepEqual(kv('heartbeats-summary'), { count: 1, svg_count: 1, latest_label: null, generated: T1 });
ok('a body without count uses the entry count');

// 3. A body that does not parse is still stored (as before) and leaves the summary alone.
const before = stored.get('heartbeats-summary');
response = await request('/api/heartbeats', { raw: '{"entries": [' });
assert.equal(response.status, 200);
assert.equal((await response.json()).summary, null);
assert.equal(stored.get('heartbeats'), '{"entries": [');
assert.equal(stored.get('heartbeats-summary'), before, 'an unparseable body yields no summary write');
ok('an unparseable heartbeat body is stored verbatim and writes no summary');
await request('/api/heartbeats', { raw: hbBody });

// 4. GET /api/intelligence overlays the key when it is NEWER, and never writes KV.
const intel = { trust_weighted: { trust_weighted_done: 599.8 }, heartbeats_summary: { count: 3, svg_count: 1, latest_label: '688', generated: T0 } };
stored.set('intelligence', JSON.stringify(intel));
const intelBefore = stored.get('intelligence');
puts.length = 0;
response = await request('/api/intelligence');
let body = await response.json();
assert.deepEqual(body.heartbeats_summary, expected, 'the newer heartbeat summary is served');
assert.equal(body.trust_weighted.trust_weighted_done, 599.8, 'every other intel field is served unchanged');
assert.equal(stored.get('intelligence'), intelBefore, 'the stored blob is unchanged');
assert.equal(puts.length, 0, 'a GET writes nothing');
ok('GET /api/intelligence overlays a newer heartbeats-summary without writing KV');

// ...and keeps the blob's own copy when the key is OLDER (a heartbeat POST from
// a stale checkout must not roll the pill back past a full push).
stored.set('intelligence', JSON.stringify({ ...intel, heartbeats_summary: { count: 5, svg_count: 3, latest_label: '690', generated: T2 } }));
body = await (await request('/api/intelligence')).json();
assert.equal(body.heartbeats_summary.count, 5, 'an older key does not override newer intel');
// A higher count in the blob wins even at the same stamp.
stored.set('intelligence', JSON.stringify({ ...intel, heartbeats_summary: { count: 9, svg_count: 0, latest_label: 'x', generated: T1 } }));
body = await (await request('/api/intelligence')).json();
assert.equal(body.heartbeats_summary.count, 9, 'a higher blob count keeps the blob');
// A blob without a summary (older pusher) gets the key's.
stored.set('intelligence', JSON.stringify({ trust_weighted: {} }));
body = await (await request('/api/intelligence')).json();
assert.deepEqual(body.heartbeats_summary, expected, 'a blob without a summary is overlaid');
ok('the overlay is newer-wins, and fills a blob that has no summary');

// Content orders before the stamp.
// (a) A POST from a checkout that is behind: newer stamp, LOWER count. The
//     blob keeps its fuller summary (the stamp is extraction time, not content).
stored.set('heartbeats-summary', JSON.stringify({ count: 4, svg_count: 2, latest_label: '689', generated: T2 }));
stored.set('intelligence', JSON.stringify({ ...intel, heartbeats_summary: { count: 5, svg_count: 3, latest_label: '690', generated: T1 } }));
body = await (await request('/api/intelligence')).json();
assert.equal(body.heartbeats_summary.count, 5, 'a newer-stamped key with a lower count does not roll the pill back');
// (b) A higher count overlays even when its stamp is older.
stored.set('heartbeats-summary', JSON.stringify({ count: 6, svg_count: 2, latest_label: '691', generated: T0 }));
body = await (await request('/api/intelligence')).json();
assert.equal(body.heartbeats_summary.count, 6, 'a higher key count overlays whatever its stamp');
// (c) Equal counts: the newer stamp wins (an SVG added to an existing entry).
stored.set('heartbeats-summary', JSON.stringify({ count: 5, svg_count: 4, latest_label: '690', generated: T2 }));
body = await (await request('/api/intelligence')).json();
assert.equal(body.heartbeats_summary.svg_count, 4, 'equal counts: the newer stamp overlays');
// (d) Equal counts and equal stamps: the blob is kept.
stored.set('heartbeats-summary', JSON.stringify({ count: 5, svg_count: 9, latest_label: '690', generated: T1 }));
body = await (await request('/api/intelligence')).json();
assert.equal(body.heartbeats_summary.svg_count, 3, 'equal counts and stamps keep the blob');
stored.set('heartbeats-summary', JSON.stringify(expected));
ok('the overlay orders by count first and by the generated stamp only on a tie');

// An empty or missing blob stays {}: the overlay never fabricates a partial intel payload.
stored.set('intelligence', '{}');
assert.deepEqual(await (await request('/api/intelligence')).json(), {});
stored.delete('intelligence');
assert.deepEqual(await (await request('/api/intelligence')).json(), {});
ok('an empty or missing intelligence blob is served as {} (the client then retries)');

// A malformed key is ignored rather than served.
stored.set('intelligence', JSON.stringify(intel));
stored.set('heartbeats-summary', JSON.stringify({ count: 'many', generated: T2 }));
body = await (await request('/api/intelligence')).json();
assert.equal(body.heartbeats_summary.count, 3, 'a summary without a numeric count is not served');
stored.set('heartbeats-summary', '[1,2]');
body = await (await request('/api/intelligence')).json();
assert.equal(body.heartbeats_summary.count, 3, 'an array is not a summary');
ok('a malformed heartbeats-summary key is ignored');

// 5. /api/sync keeps the key in step with the heartbeats it carries.
const syncSummary = { count: 6, svg_count: 4, latest_label: '691', generated: T2 };
response = await request('/api/sync', { body: { sorry_db: { stats: {} }, git_hash: 'abcdef123', intelligence: { heartbeats_summary: syncSummary }, heartbeats: heartbeats(4, T1, '689') } });
assert.equal(response.status, 200);
assert.deepEqual(kv('heartbeats-summary'), syncSummary, "the push's own summary is written");
response = await request('/api/sync', { body: { sorry_db: { stats: {} }, git_hash: 'abcdef123', intelligence: {}, heartbeats: heartbeats(4, T1, '689') } });
assert.equal(response.status, 200);
assert.deepEqual(kv('heartbeats-summary'), expected, 'without one, it is derived from body.heartbeats');
stored.set('heartbeats-summary', JSON.stringify(syncSummary));
response = await request('/api/sync', { body: { sorry_db: { stats: {} }, git_hash: 'abcdef123' } });
assert.equal(response.status, 200);
assert.deepEqual(kv('heartbeats-summary'), syncSummary, 'a sync that carries no heartbeats leaves the key alone');
ok('/api/sync writes heartbeats-summary from intelligence.heartbeats_summary, else from body.heartbeats');

console.log('PASS heartbeats summary (W2): ' + passed + ' cases');
