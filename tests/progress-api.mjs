import assert from 'node:assert/strict';
import { handleApiRequest } from '../dashboard/src/api/routes.js';

const stored = new Map();
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(k, v) { stored.set(k, v); },
  async get(k, type) { const v = stored.get(k); return type === 'json' && v ? JSON.parse(v) : v || null; },
} };
async function request(path, body, key = 'test-only') {
  const url = new URL(path, 'https://example.test');
  const init = body === undefined ? {} : {
    method: 'POST', headers: { 'X-Sync-Key': key }, body: JSON.stringify(body),
  };
  return handleApiRequest(new Request(url, init), env, url.pathname, url);
}

let response = await request('/api/progress');
assert.equal(response.status, 503, 'missing measurement is unavailable, never an empty success');
assert.equal((await response.json()).status, 'unavailable');
const report = {
  schema_version: 1, generated_at: '2026-10-04T00:00:00Z', source_revision: 'a'.repeat(40),
  dividends: { status: 'available', items: [{ id: 'control', newly_pure: [], retired_axioms: [] }] },
  landmarks: { status: 'partial', items: [{ id: 'unknown', assumption_count: null }] },
  scope_gains: { status: 'available', items: [] }, reuse: { status: 'unavailable', items: [] },
  frontier: { status: 'partial', items: [] }, dead_ends: { status: 'available', items: [] },
  evidence: { replay: { status: 'unavailable', revision: null } }, methodology: {},
};
response = await request('/api/sync', { progress: report }, 'wrong');
assert.equal(response.status, 401);
assert.equal(stored.has('progress-observatory'), false);
response = await request('/api/sync', { progress: report });
assert.equal(response.status, 200);
assert.deepEqual(JSON.parse(stored.get('progress-observatory')), report);
response = await request('/api/progress');
assert.equal(response.status, 200);
assert.deepEqual(await response.json(), report, 'preserve nulls, statuses, and source revisions');
assert.match(response.headers.get('content-type'), /application\/json/);
response = await request('/api/sync', { progress: { schema_version: 999 } });
assert.equal(response.status, 400, 'reject unsupported reports before overwriting data');
assert.deepEqual(JSON.parse(stored.get('progress-observatory')), report);
await request('/api/sync', { git_hash: 'legacy-client' });
assert.deepEqual(JSON.parse(stored.get('progress-observatory')), report, 'legacy sync preserves separate report');
stored.set('progress-observatory', JSON.stringify({ schema_version: 999 }));
response = await request('/api/progress');
assert.equal(response.status, 503, 'an unreadable schema does not claim valid progress');
for (const invalid of [null, { schema_version: 1 }, { ...report, reuse: { status: 'available', items: null } }]) {
  stored.set('progress-observatory', JSON.stringify(report));
  response = await request('/api/sync', { progress: invalid });
  assert.equal(response.status, 400, 'incomplete reports cannot replace valid evidence');
  assert.deepEqual(JSON.parse(stored.get('progress-observatory')), report);
}
stored.set('progress-observatory', '{invalid JSON');
assert.equal((await request('/api/progress')).status, 503, 'corrupt stored evidence is unavailable');
console.log('PASS progress API: availability, authenticated sync, exact data, schema gate, legacy preservation');
