import assert from 'node:assert/strict';
import { handleApiRequest } from '../dashboard/src/api/routes.js';

const stored = new Map();
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(k, v) { stored.set(k, v); },
  async get(k, type) { const v = stored.get(k); return type === 'json' && v ? JSON.parse(v) : v || null; },
} };
const universe = { energy: { total_proofs: 0, est_joules_per_proof: 0 }, computed_at: 'fixture' };
const url = new URL('https://example.test/api/sync');
const response = await handleApiRequest(new Request(url, { method: 'POST', headers: { 'X-Sync-Key': 'test-only' }, body: JSON.stringify({ sorry_db: { stats: { done: 0 } }, universe_metrics: universe }) }), env, url.pathname, url);
assert.equal(response.status, 200);
assert.deepEqual(JSON.parse(stored.get('universe-metrics') || 'null'), universe);
console.log('PASS /api/sync stores the universe snapshot with state, including zero values');

// s920 W1 (META/s920-header-freshness/DESIGN.md §2.5): compare-and-swap on
// the published revision, enforced only when the body carries
// expected_git_hash; force: true bypasses; a pusher that predates the field is
// unaffected. Same in-memory KV, fresh keys.
async function sync(body, key = 'test-only') {
  const u = new URL('https://example.test/api/sync');
  return handleApiRequest(new Request(u, { method: 'POST', headers: { 'X-Sync-Key': key }, body: JSON.stringify({ sorry_db: { stats: { done: 1 } }, ...body }) }), env, u.pathname, u);
}
const kvJson = k => (stored.get(k) ? JSON.parse(stored.get(k)) : null);
for (const k of [...stored.keys()]) stored.delete(k);
const A = 'aaaaaaa11', B = 'bbbbbbb22', C = 'ccccccc33';

// First sync after the deploy: nothing stored, so nothing to conflict with.
let r = await sync({ git_hash: A, expected_git_hash: '', sorry_db: { stats: { done: 1 }, publish: { nonce: 'n-a' } } });
assert.equal(r.status, 200);
const metaA = kvJson('sync-meta');
assert.equal(metaA.git_hash, A);
assert.equal(metaA.nonce, 'n-a', 'the push nonce is recorded beside the revision');
assert.equal(metaA.synced_at, kvJson('current-state').synced_at, 'one stamp per sync: sync-meta = state.synced_at');
assert.equal(metaA.synced_at, stored.get('last-sync'), 'one stamp per sync: sync-meta = last-sync');
assert.equal(kvJson('history').at(-1).timestamp, metaA.synced_at, 'one stamp per sync: history row');
console.log('PASS W1: sync-meta records {git_hash, synced_at, nonce} with the same stamp as last-sync');

// A pusher that saw the stored revision advances it.
r = await sync({ git_hash: B, expected_git_hash: A });
assert.equal(r.status, 200);
assert.equal(kvJson('sync-meta').git_hash, B);
console.log('PASS W1: expected == stored passes');

// A pusher that checked before another publisher wrote is refused, and writes nothing.
const snapshot = new Map(stored);
r = await sync({ git_hash: C, expected_git_hash: A });
assert.equal(r.status, 409);
const conflict = await r.json();
assert.equal(conflict.code, 'revision_conflict');
assert.equal(conflict.live_git_hash, B);
assert.deepEqual([...stored.entries()], [...snapshot.entries()], 'a refused sync changes no key');
console.log('PASS W1: a stale expected_git_hash is refused with 409 and no write');

// force: true bypasses only for a key holding the "sync:force" scope; the
// legacy shared SYNC_KEY and "*" keys cannot force. Re-pushing the stored
// revision always passes.
r = await sync({ git_hash: B, expected_git_hash: A });
assert.equal(r.status, 200, 're-pushing the stored revision passes');
r = await sync({ git_hash: C, expected_git_hash: A, force: true });
assert.equal(r.status, 409, 'the legacy shared key cannot force');
env.SYNC_KEYS = JSON.stringify({ seat: { key: 'seat-key-0123456789', scopes: ['*'] }, release: { key: 'release-key-0123456789', scopes: ['sync', 'sync:force'] } });
r = await sync({ git_hash: C, expected_git_hash: A, force: true }, 'seat-key-0123456789');
assert.equal(r.status, 409, 'a "*" key cannot force');
r = await sync({ git_hash: C, expected_git_hash: A, force: true }, 'release-key-0123456789');
assert.equal(r.status, 200, 'a sync:force key bypasses');
assert.equal(kvJson('sync-meta').git_hash, C);
delete env.SYNC_KEYS;
console.log('PASS W1: force: true bypasses only with the sync:force scope; re-pushing the stored revision passes');

// Old pushers (no expected_git_hash) are unaffected, even when divergent.
r = await sync({ git_hash: A });
assert.equal(r.status, 200);
assert.equal(kvJson('sync-meta').git_hash, A);
console.log('PASS W1: a body without expected_git_hash is never refused');

// Abbreviation lengths may differ between seats.
r = await sync({ git_hash: B, expected_git_hash: 'aaaaaab11f00d' });
assert.equal(r.status, 409, 'a different revision of another length conflicts');
r = await sync({ git_hash: A, expected_git_hash: A }); // restore A as stored
r = await sync({ git_hash: B, expected_git_hash: A + 'f00d' });
assert.equal(r.status, 200, 'a longer hash that extends the stored abbreviation matches');
r = await sync({ git_hash: A, expected_git_hash: B.slice(0, 7) });
assert.equal(r.status, 200, 'a 7-digit prefix of the stored revision matches');
r = await sync({ git_hash: C, expected_git_hash: A.slice(0, 6) }); // stored is A here
assert.equal(r.status, 409, 'fewer than 7 digits never matches by prefix');
console.log('PASS W1: revisions match exactly or by a >= 7-digit prefix');

// Before sync-meta exists, the newest history row names the stored revision.
stored.delete('sync-meta');
stored.set('history', JSON.stringify([{ git_hash: A }, { git_hash: B }]));
r = await sync({ git_hash: C, expected_git_hash: A });
assert.equal(r.status, 409, 'history fallback detects the conflict');
r = await sync({ git_hash: C, expected_git_hash: B });
assert.equal(r.status, 200);
console.log('PASS W1: with no sync-meta yet, the newest history row is the stored revision');
