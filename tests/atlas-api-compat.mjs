#!/usr/bin/env node
// Offline Worker API checks: the v2 manifest route and its revalidation, and
// the retired v1 route, which answers 404 and never reads its old KV key.
import assert from 'node:assert/strict';
import { handleAtlasApi } from '../dashboard/src/api/atlas.js';
import { ROUTES, KV_KEYS } from '../dashboard/src/atlas/data/format.js';
import { buildAtlasHtml } from '../dashboard/src/atlas/shell.js';

// The v1 Atlas was retired on 2026-10-31. Its frozen KV data was left in place,
// so the store below still holds it: the Worker must neither serve nor read it.
const RETIRED_ROUTE = '/api/atlas/manifest', RETIRED_KEY = 'atlas:manifest';
const v1 = JSON.stringify({ schema: 'proof-atlas-v1', version: 1, hash: '111111111111' });
const v2 = JSON.stringify({ schema: 'proof-atlas-v1', version: 2, hash: '222222222222' });
const store = new Map([[RETIRED_KEY, v1], [KV_KEYS.manifest, v2]]);
const reads = [];
const env = { PHYSPROOF: { get: async key => { reads.push(key); return store.get(key) ?? null; } } };
async function request(path, headers = {}) {
  const url = new URL(path, 'https://atlas.example');
  return handleAtlasApi(new Request(url, { headers }), env, url.pathname, url);
}
assert.equal(ROUTES.manifest, '/api/atlas/manifest/v2');
assert.equal(KV_KEYS.manifest, 'atlas:manifest:v2');
assert.ok(!Object.values(ROUTES).includes(RETIRED_ROUTE), 'the retired v1 route is gone from the contract');
assert.ok(!Object.values(KV_KEYS).includes(RETIRED_KEY), 'the retired v1 key is gone from the contract');
const retired = await request(RETIRED_ROUTE);
assert.equal(retired.status, 404);
assert.deepEqual(await retired.json(), { error: 'not found' });
assert.equal(retired.headers.get('Cache-Control'), 'no-cache, no-store');
assert.equal((await request(RETIRED_ROUTE + '/')).status, 404);
assert.deepEqual(reads, [], 'the retired route reads no KV key');
const fresh = await request(ROUTES.manifest);
assert.equal(fresh.status, 200);
assert.equal(await fresh.text(), v2);
assert.deepEqual(reads, [KV_KEYS.manifest]);
const etag = fresh.headers.get('ETag');
assert.equal((await request(ROUTES.manifest, { 'If-None-Match': etag })).status, 304);
// Production revalidations carry the tag Cloudflare weakened on compression.
const weak = await request(ROUTES.manifest, { 'If-None-Match': 'W/' + etag });
assert.equal(weak.status, 304);
assert.equal(weak.headers.get('ETag'), etag);
assert.equal(weak.headers.get('Cache-Control'), fresh.headers.get('Cache-Control'));
assert.equal((await request(ROUTES.manifest, { 'If-None-Match': '"atlas0-0", W/' + etag })).status, 304);
assert.equal((await request(ROUTES.manifest, { 'If-None-Match': '*' })).status, 304);
assert.equal((await request(ROUTES.manifest, { 'If-None-Match': 'W/"atlas0-0"' })).status, 200);
assert.equal((await request(ROUTES.manifest, { 'If-None-Match': etag.slice(0, -1) + '0"' })).status, 200);
assert.equal((await request('/api/atlas/manifest/v3')).status, 404);
store.delete(KV_KEYS.manifest);
assert.deepEqual(await (await request(ROUTES.manifest)).json(), { published: false });
assert.equal((await request(RETIRED_ROUTE)).status, 404);
store.set(KV_KEYS.manifest, v1);
assert.equal((await request(ROUTES.manifest)).status, 503);
store.set(KV_KEYS.manifest, '{broken');
assert.equal((await request(ROUTES.manifest)).status, 503);
assert.ok(!reads.includes(RETIRED_KEY), 'nothing ever read the retired v1 key');
const html = buildAtlasHtml({ scriptSrc: '/atlas/atlas.123456789abc.js' });
assert.ok(html.includes('href="/api/atlas/manifest/v2" as="fetch" crossorigin>'));
assert.ok(!html.includes('href="/api/atlas/manifest" as="fetch"'));
// fetch() defaults to mode cors + credentials same-origin; a fetch preload
// without crossorigin is no-cors + include, which Chrome refuses to reuse.
assert.ok(buildAtlasHtml({ binHash: 'f469d9bfb670' }).includes('href="/api/atlas/bin/f469d9bfb670" as="fetch" crossorigin>'));
// The script preload must NOT carry it: the <script defer> it serves has none.
assert.ok(html.includes('href="/atlas/atlas.123456789abc.js" as="script">'));
console.log('ALL OK: retired v1 route 404s without a KV read, v2 manifest route, weak/list/* If-None-Match, missing/version/corruption handling, v2 + bin preloads match fetch()');
