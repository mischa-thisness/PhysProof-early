#!/usr/bin/env node
// Offline Worker API checks: v1-only clients never receive the v2 manifest.
import assert from 'node:assert/strict';
import { handleAtlasApi } from '../dashboard/src/api/atlas.js';
import { ROUTES, KV_KEYS } from '../dashboard/src/atlas/data/format.js';
import { buildAtlasHtml } from '../dashboard/src/atlas/shell.js';

const v1 = JSON.stringify({ schema: 'proof-atlas-v1', version: 1, hash: '111111111111' });
const v2 = JSON.stringify({ schema: 'proof-atlas-v1', version: 2, hash: '222222222222' });
const store = new Map([[KV_KEYS.legacyManifest, v1], [KV_KEYS.manifest, v2]]);
const reads = [];
const env = { PHYSPROOF: { get: async key => { reads.push(key); return store.get(key) ?? null; } } };
async function request(path, headers = {}) {
  const url = new URL(path, 'https://atlas.example');
  return handleAtlasApi(new Request(url, { headers }), env, url.pathname, url);
}
assert.equal(ROUTES.legacyManifest, '/api/atlas/manifest');
assert.equal(ROUTES.manifest, '/api/atlas/manifest/v2');
assert.equal(KV_KEYS.legacyManifest, 'atlas:manifest');
assert.equal(KV_KEYS.manifest, 'atlas:manifest:v2');
let old = await request(ROUTES.legacyManifest), fresh = await request(ROUTES.manifest);
assert.equal(await old.text(), v1);
assert.equal(await fresh.text(), v2);
assert.deepEqual(reads, [KV_KEYS.legacyManifest, KV_KEYS.manifest]);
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
assert.equal(await (await request(ROUTES.legacyManifest)).text(), v1);
store.set(KV_KEYS.manifest, v1);
assert.equal((await request(ROUTES.manifest)).status, 503);
store.set(KV_KEYS.legacyManifest, v2);
assert.equal((await request(ROUTES.legacyManifest)).status, 503);
store.set(KV_KEYS.legacyManifest, '{broken');
assert.equal((await request(ROUTES.legacyManifest)).status, 503);
const html = buildAtlasHtml({ scriptSrc: '/atlas/atlas.123456789abc.js' });
assert.ok(html.includes('href="/api/atlas/manifest/v2" as="fetch" crossorigin>'));
assert.ok(!html.includes('href="/api/atlas/manifest" as="fetch"'));
// fetch() defaults to mode cors + credentials same-origin; a fetch preload
// without crossorigin is no-cors + include, which Chrome refuses to reuse.
assert.ok(buildAtlasHtml({ binHash: 'f469d9bfb670' }).includes('href="/api/atlas/bin/f469d9bfb670" as="fetch" crossorigin>'));
// The script preload must NOT carry it: the <script defer> it serves has none.
assert.ok(html.includes('href="/atlas/atlas.123456789abc.js" as="script">'));
console.log('ALL OK: isolated v1/v2 manifest keys/routes, weak/list/* If-None-Match, missing/version/corruption handling, v2 + bin preloads match fetch()');
