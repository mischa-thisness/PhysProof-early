#!/usr/bin/env node
// tests/search-index-shards.mjs — the Worker's sharded search index, end to end
// against an in-memory KV stub (no network). Requires a built Worker
// (dashboard/dist/index.js); run `cd dashboard && npm run build` first.
//
// Covers: the legacy single-key upload still works; a partial sharded upload
// never switches readers; the final part commits and searches span all parts;
// malformed descriptors and a missing earlier part are refused; no auth is 401;
// one previous generation is retained and the generation before it retired;
// the legacy key survives one sharded generation; a propagation window
// (newest parts not yet visible) falls back to the previous generation.
import { fileURLToPath } from 'node:url';
import { dirname, resolve } from 'node:path';
import { existsSync } from 'node:fs';

const here = dirname(fileURLToPath(import.meta.url));
const dist = resolve(here, '..', 'dashboard', 'dist', 'index.js');
if (!existsSync(dist)) {
  console.error('search-index-shards: dashboard/dist/index.js missing — build the Worker first (cd dashboard && npm run build)');
  process.exit(1);
}
const worker = await import(dist);

const kv = new Map();
const KV = {
  get: async (k, type) => { const v = kv.get(k); if (v === undefined) return null; return type === 'json' ? JSON.parse(v) : v; },
  put: async (k, v) => { kv.set(k, String(v)); },
  delete: async (k) => { kv.delete(k); },
  list: async () => ({ keys: [...kv.keys()].map((name) => ({ name })) }),
};
const env = new Proxy({ PHYSPROOF: KV, SYNC_KEY: 'test-key' }, { get: (t, k) => (k in t ? t[k] : (k === 'then' ? undefined : KV)) });
const ctx = { waitUntil() {}, passThroughOnException() {} };
const base = 'https://physproof.thisness.us';

let failures = 0;
const check = (cond, label) => { console.log(`  ${cond ? '✓' : '✗'} ${label}`); if (!cond) failures++; };
const mk = (i) => ({ text: `theorem gen_${i} : chunk ${i}`, file: `PhysProof/Test/M${i}.lean`, name: `gen_${i}`, lineStart: 1, lineEnd: 3 });
// Legacy fixtures use a distinct stem: the search is a substring match, so a
// legacy "gen_100" would answer a query for "gen_1".
const legacy = (s) => ({ text: `theorem old_${s} : legacy`, file: `PhysProof/Test/Old${s}.lean`, name: `old_${s}`, lineStart: 1, lineEnd: 3 });
const post = (path, body, auth = true) => worker.default.fetch(new Request(base + path, {
  method: 'POST', headers: auth ? { 'Content-Type': 'application/json', 'X-Sync-Key': 'test-key' } : { 'Content-Type': 'application/json' },
  body: JSON.stringify(body) }), env, ctx);
const search = async (q) => (await (await worker.default.fetch(new Request(base + '/api/search?q=' + q), env, ctx)).json()).results.map((r) => r.name).sort().join(',');
const partKeys = () => [...kv.keys()].filter((k) => /^search-index-part-[0-9a-f]+-\d+$/.test(k)).sort();
const resetCache = () => { globalThis.__ppSearchIndexCache = { build: null, index: null }; };

console.log('legacy single-key path');
let r = await post('/api/search-index', { chunks: [legacy('x'), legacy('y')] });
check(r.status === 200, 'legacy upload 200');
check((await search('old_x')) === 'old_x', 'legacy index searchable');

console.log('sharded upload, generation A');
r = await post('/api/search-index-shard', { build: 'a000000000000001', shard: 0, shards: 2, chunks: [mk(1)] });
check(r.status === 200 && (await r.json()).committed === false, 'part 0 stored, not committed');
check((await search('gen_1')) === '', 'readers still on the legacy index after part 0');
r = await post('/api/search-index-shard', { build: 'a000000000000001', shard: 1, shards: 2, chunks: [mk(2)] });
check(r.status === 200 && (await r.json()).committed === true, 'final part commits');
check((await search('gen_')) === 'gen_1,gen_2', 'search spans both parts');
check(kv.has('search-index'), 'legacy key retained for one generation');

console.log('refusals');
check((await post('/api/search-index-shard', { build: 'zz', shard: 0, shards: 2, chunks: [] })).status === 400, 'malformed build id → 400');
check((await post('/api/search-index-shard', { build: 'a000000000000001', shard: 5, shards: 2, chunks: [] })).status === 400, 'shard out of range → 400');
r = await post('/api/search-index-shard', { build: 'f000000000000009', shard: 1, shards: 2, chunks: [mk(9)] });
check(r.status === 409, 'final part without its earlier part → 409');
check((await search('gen_9')) === '', 'nothing switched after the 409');
check((await post('/api/search-index-shard', {}, false)).status === 401, 'no auth → 401');

console.log('generations B and C');
for (const [b, ids] of [['b000000000000002', [3, 4]], ['c000000000000003', [5, 6]]]) {
  await post('/api/search-index-shard', { build: b, shard: 0, shards: 2, chunks: [mk(ids[0])] });
  await post('/api/search-index-shard', { build: b, shard: 1, shards: 2, chunks: [mk(ids[1])] });
}
const meta = JSON.parse(kv.get('search-index-meta'));
check(meta.build === 'c000000000000003' && meta.previous && meta.previous.build === 'b000000000000002', 'meta names C with previous B');
check(!kv.has('search-index'), 'legacy key retired after a sharded generation served as previous');
check(partKeys().every((k) => !k.includes('a000000000000001')), 'generation A (two back) retired');
check(partKeys().filter((k) => k.includes('b000000000000002')).length === 2, 'generation B (previous) retained');
check((await search('gen_')) === 'gen_5,gen_6', 'search serves generation C');

console.log('propagation window');
for (let p = 0; p < 2; p++) kv.delete(`search-index-part-c000000000000003-${p}`);
resetCache();
check((await search('gen_')) === 'gen_3,gen_4', 'newest parts not visible → previous generation served');

console.log(failures ? `FAILED: ${failures} check(s)` : 'PASS: sharded search index');
process.exit(failures ? 1 : 0);
