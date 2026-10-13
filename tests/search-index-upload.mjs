import assert from 'node:assert/strict';
import fs from 'node:fs';
import { handleApiRequest } from '../dashboard/src/api/routes.js';

const stored = new Map([['search-index', '["previous index"]'], ['search-index-meta', '{"previous":true}']]);
let writes = 0;
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(key, value) { writes++; stored.set(key, value); },
  async get(key, type) { const value = stored.get(key); return type === 'json' && value ? JSON.parse(value) : value || null; },
} };
async function post(raw, key = 'test-only') {
  const url = new URL('https://example.test/api/search-index');
  return handleApiRequest(new Request(url, { method: 'POST', headers: { 'X-Sync-Key': key }, body: raw }), env, url.pathname, url);
}
const chunk = { file: 'PhysProof/Test.lean', name: 'unicode_identity', lineStart: 1, lineEnd: 3, text: '∀ x, 界 😀' };
for (const raw of ['{malformed', 'null', '{}', '{"chunks":{}}',
  ...[{ ...chunk, text: 42 }, { ...chunk, file: '../private' }, { ...chunk, lineStart: -1 },
      { ...chunk, lineEnd: 0 }, { ...chunk, lineStart: 1.5 }, { ...chunk, type: 'unknown' },
      { ...chunk, type: 'paper' }].map(bad => JSON.stringify({ chunks: [bad] }))]) {
  const snapshot = [...stored]; const before = writes;
  assert.equal((await post(raw)).status, 400);
  assert.equal(writes, before); assert.deepEqual([...stored], snapshot, 'invalid uploads retain both old keys');
}
assert.equal((await post(JSON.stringify({ chunks: [chunk] }), 'wrong')).status, 401);
assert.equal(writes, 0);

const large = process.env.PHYSPROOF_SEARCH_PAYLOAD_FIXTURE
  ? fs.readFileSync(process.env.PHYSPROOF_SEARCH_PAYLOAD_FIXTURE, 'utf8')
  : JSON.stringify({ chunks: [{ ...chunk, text: 'x'.repeat(11 * 1024 * 1024) + '∀ 界 😀' }] });
assert.ok(Buffer.byteLength(large) > 10 * 1024 * 1024, 'regression exceeds former cap');
let response = await post(large);
assert.equal(response.status, 200);
const receipt = await response.json();
const want = JSON.parse(large).chunks;
assert.equal(receipt.indexed, want.length);
assert.equal(stored.get('search-index'), JSON.stringify(want), 'no dropped or truncated chunks');
assert.equal(receipt.bytes, Buffer.byteLength(stored.get('search-index')));
assert.equal(JSON.parse(stored.get('search-index-meta')).bytes, receipt.bytes);

const tooLarge = JSON.stringify({ chunks: [{ ...chunk, text: '界'.repeat(8 * 1024 * 1024) }] });
assert.ok(tooLarge.length < 10 * 1024 * 1024, 'JS string length would incorrectly permit this upload');
assert.ok(Buffer.byteLength(tooLarge) > 24 * 1024 * 1024, 'actual UTF-8 exceeds storage budget');
const snapshot = [...stored]; const before = writes;
assert.equal((await post(tooLarge)).status, 413);
assert.equal(writes, before); assert.deepEqual([...stored], snapshot, 'oversize upload preserves previous valid index and metadata');
console.log(JSON.stringify({ pass: true, indexed: receipt.indexed, stored_bytes: receipt.bytes,
  controls: 'former-limit regression, exact chunks, Unicode byte ceiling, invalid/auth rejection, previous index preservation' }));
