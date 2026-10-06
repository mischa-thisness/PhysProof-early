// Worker contract for the roadmap: authenticated sync with input validation,
// exact read-back, and the build-time fallback before any sync. No network.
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
const rev = 'abcdef0123456789abcdef0123456789abcdef01';

// 1. Nothing synced, nothing bundled: unavailable, never an empty success.
delete globalThis.__PP_BUNDLED_ROADMAP__;
let response = await request('/api/roadmap');
assert.equal(response.status, 503);
const unavailable = await response.json();
assert.equal(unavailable.status, 'unavailable');
assert.match(unavailable.error, /not been synced/);

// 2. Before the first sync after a deploy: the copy bundled at build time.
globalThis.__PP_BUNDLED_ROADMAP__ = { schema_version: 1, markdown: '# Roadmap\n\nBundled text.\n', revision: rev, uncommitted: false };
response = await request('/api/roadmap');
assert.equal(response.status, 200);
let body = await response.json();
assert.equal(body.source, 'bundled', 'fallback is labelled as the bundled copy');
assert.equal(body.markdown, '# Roadmap\n\nBundled text.\n');
assert.equal(body.revision, rev);
assert.equal(body.synced_at, null, 'the bundled copy has no sync time');
assert.match(response.headers.get('content-type'), /application\/json/);
assert.match(response.headers.get('cache-control'), /no-store/);

// 3. Sync validation: auth first, then shape; a rejected sync writes nothing.
const roadmap = { schema_version: 1, markdown: '# Roadmap\n\n0. **Item** (`s917-example`).\n', revision: rev, uncommitted: true };
response = await request('/api/sync', { roadmap }, 'wrong');
assert.equal(response.status, 401);
assert.equal(stored.has('roadmap'), false);
for (const invalid of [
  null, 'text', [], {},
  { ...roadmap, schema_version: 2 },
  { ...roadmap, markdown: '' },
  { ...roadmap, markdown: '   \n' },
  { ...roadmap, markdown: 42 },
  { ...roadmap, markdown: 'x'.repeat(256 * 1024 + 1) },
  { ...roadmap, revision: 'HEAD' },
  { ...roadmap, revision: 'javascript:alert(1)' },
  { ...roadmap, uncommitted: 'yes' },
  { ...roadmap, synced_at: '2026-01-01T00:00:00Z' },
  { ...roadmap, extra: 1 },
]) {
  response = await request('/api/sync', { git_hash: 'x', roadmap: invalid });
  assert.equal(response.status, 400, 'reject ' + JSON.stringify(invalid)?.slice(0, 60));
  assert.equal(stored.has('roadmap'), false, 'an invalid roadmap is not stored');
  assert.equal(stored.has('current-state'), false, 'an invalid roadmap rejects the whole sync before any write');
}
response = await request('/api/sync', { roadmap: { ...roadmap, markdown: 'x'.repeat(256 * 1024) } });
assert.equal(response.status, 200, 'the size limit is inclusive');

// 4. A valid sync is stored and served exactly, replacing the bundled copy.
const before = Date.now();
response = await request('/api/sync', { roadmap });
assert.equal(response.status, 200);
const kv = JSON.parse(stored.get('roadmap'));
assert.equal(kv.markdown, roadmap.markdown);
assert.ok(Date.parse(kv.synced_at) >= before - 1000, 'the Worker stamps its own sync time');
response = await request('/api/roadmap');
body = await response.json();
assert.equal(response.status, 200);
assert.equal(body.source, 'sync');
assert.equal(body.markdown, roadmap.markdown, 'markdown is served byte for byte');
assert.equal(body.revision, rev);
assert.equal(body.uncommitted, true);
assert.equal(body.synced_at, kv.synced_at);
assert.equal(body.schema_version, 1);

// 5. A sync without the field keeps the stored roadmap.
await request('/api/sync', { git_hash: 'legacy-client' });
assert.equal(JSON.parse(stored.get('roadmap')).markdown, roadmap.markdown, 'a legacy sync preserves the roadmap');

// 6. A null revision is accepted and served as null.
response = await request('/api/sync', { roadmap: { schema_version: 1, markdown: 'Plain text.', revision: null, uncommitted: null } });
assert.equal(response.status, 200);
body = await (await request('/api/roadmap')).json();
assert.equal(body.revision, null);
assert.equal(body.uncommitted, null);

// 7. Corrupt or unsupported stored data falls back to the bundled copy, then to 503.
stored.set('roadmap', '{invalid JSON');
body = await (await request('/api/roadmap')).json();
assert.equal(body.source, 'bundled', 'corrupt stored text is not served');
stored.set('roadmap', JSON.stringify({ schema_version: 9, markdown: 'future' }));
body = await (await request('/api/roadmap')).json();
assert.equal(body.source, 'bundled', 'an unsupported stored schema is not served');
globalThis.__PP_BUNDLED_ROADMAP__ = null;
assert.equal((await request('/api/roadmap')).status, 503, 'no valid copy anywhere is unavailable');
delete globalThis.__PP_BUNDLED_ROADMAP__;

console.log('PASS roadmap API: unavailable state, bundled fallback, authenticated validated sync, exact read-back, legacy preservation');
