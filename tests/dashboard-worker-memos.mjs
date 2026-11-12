// The built Worker's per-isolate memos serve what the uncached code served,
// without the per-request cost: the og:description numbers parse the
// multi-MB current-state once per sync (last-sync is the version signal, with
// a 300 s bound), /atlas and /story pages hash their body once per memo
// refresh and still answer weak ETags with 304, bundled JSON is serialized
// once, and paper download tables are built only for their own paths.
// Needs a build: run after `npm run build` in dashboard/, or pass a bundle.
//   node tests/dashboard-worker-memos.mjs [dashboard/dist/index.js]
import assert from 'node:assert/strict';
import { readFileSync, copyFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const bundle = path.resolve(process.argv[2] || path.join(ROOT, 'dashboard/dist/index.js'));
// Import a copy with an .mjs name: dashboard/package.json has no "type".
const dir = mkdtempSync(path.join(tmpdir(), 'worker-memos-'));
copyFileSync(bundle, path.join(dir, 'worker.mjs'));
const worker = (await import(pathToFileURL(path.join(dir, 'worker.mjs')).href)).default;
rmSync(dir, { recursive: true, force: true });

const kv = new Map();
const reads = [];
let failing = new Set();
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async get(k, t) {
    reads.push(k);
    if (failing.has(k)) throw new Error('KV unavailable: ' + k);
    const v = kv.has(k) ? kv.get(k) : null;
    return v !== null && t === 'json' ? JSON.parse(v) : v;
  },
} };
async function get(p, headers = {}) {
  return worker.fetch(new Request('https://physproof.thisness.us' + p, { headers }), env, { waitUntil() {} });
}
const og = html => (html.match(/<meta property="og:description" content="([^"]*)"/) || [])[1];
const stateReads = () => reads.filter(k => k === 'current-state').length;
let passed = 0;
function ok(name) { passed++; console.log('PASS ' + name); }

// 1. og:description: one current-state parse per sync per isolate.
const realNow = Date.now;
let now = realNow();
Date.now = () => now;
try {
  kv.set('last-sync', '2026-10-31T21:00:00.000Z');
  kv.set('current-state', JSON.stringify({ sorry_db: { stats: { done: 650, open: 8, permanent: 26, total: 9 } } }));
  reads.length = 0;
  for (const p of ['/', '/live', '/papers', '/roadmap']) {
    assert.equal(og(await (await get(p)).text()), '650 tracked closures, 8 open, 26 permanent gaps \u2014 Formalizing Yang-Mills from first principles.', p);
  }
  const svg = await (await get('/og-image.svg')).text();
  assert.ok(svg.includes('650 tracked closures, 8 open, 26 permanent gaps'), '/og-image.svg shows the same numbers');
  assert.equal(stateReads(), 1, 'five requests, one current-state parse');
  // A sync moves last-sync: the next request reads the new numbers at once.
  kv.set('current-state', JSON.stringify({ sorry_db: { stats: { done: 651, open: 7, permanent: 26 } } }));
  assert.ok(og(await (await get('/')).text()).startsWith('650 tracked closures'), 'same last-sync, memo kept');
  kv.set('last-sync', '2026-10-31T22:00:00.000Z');
  assert.ok(og(await (await get('/')).text()).startsWith('651 tracked closures, 7 open, 26 permanent gaps'), 'a new last-sync is read at once');
  // The 300 s bound: a current-state that propagated after its last-sync is
  // picked up without another sync.
  kv.set('current-state', JSON.stringify({ sorry_db: { stats: { done: 652, open: 6, permanent: 26 } } }));
  now += 299000;
  assert.ok(og(await (await get('/')).text()).startsWith('651'), 'inside 300 s the memo holds');
  now += 2000;
  assert.ok(og(await (await get('/')).text()).startsWith('652 tracked closures, 6 open, 26 permanent gaps'), 'after 300 s it is re-read');
  // A failed read serves the default and memoises nothing, whether KV is
  // down or only the current-state read fails under a readable last-sync.
  for (const down of [['last-sync', 'current-state'], ['current-state']]) {
    kv.set('last-sync', '2026-10-31T23:00:00.000Z#' + down.length);
    failing = new Set(down);
    assert.equal(og(await (await get('/')).text()), 'Formalizing Yang-Mills from first principles in Lean4.');
    assert.ok((await (await get('/og-image.svg')).text()).includes('>0 tracked closures, 0 open, 0 permanent gaps<'));
    failing = new Set();
    assert.ok(og(await (await get('/')).text()).startsWith('652'), 'the next good read is served (' + down + ' failed)');
  }
  // No stats at all keeps the default description, as before.
  kv.set('last-sync', '2026-11-01T00:00:00.000Z');
  kv.set('current-state', JSON.stringify({ sorry_db: {} }));
  assert.equal(og(await (await get('/')).text()), 'Formalizing Yang-Mills from first principles in Lean4.');
} finally {
  Date.now = realNow;
}
ok('og:description parses current-state once per sync (300 s bound), and failures memoise nothing');

// 2. /atlas and /story: a stable ETag per memo, and weak revalidation to 304.
const tags = {};
for (const p of ['/atlas', '/story/fun100']) {
  if (p.startsWith('/story')) kv.set('fun100-done', '# Fun\n\nA story.');
  const a = await get(p), b = await get(p);
  assert.equal(a.status, 200, p);
  const etag = a.headers.get('ETag');
  assert.ok(etag && etag === b.headers.get('ETag'), p + ' keeps one ETag across requests');
  assert.equal(await a.text(), await b.text());
  const n = await get(p, { 'If-None-Match': 'W/' + etag });
  assert.equal(n.status, 304, p + ' answers its weak tag with 304');
  assert.equal(n.headers.get('ETag'), etag);
  tags[p] = etag;
}
kv.set('fun100-done', '# Fun\n\nA longer story now.');
const story = await get('/story/fun100', { 'If-None-Match': 'W/' + tags['/story/fun100'] });
assert.equal(story.status, 200, 'an edited story is not a 304');
assert.notEqual(story.headers.get('ETag'), tags['/story/fun100']);
assert.ok((await story.text()).includes('A longer story now.'), 'an edited story is re-rendered');
ok('/atlas and /story hash once per memo and revalidate weak tags to 304');

// 3. Bundled JSON is the same bytes it always was, request after request.
for (const [p, file] of [['/api/unified-validation', 'dashboard/src/data/unified-validation.json'], ['/api/openai-math', 'dashboard/src/data/openai-math.json']]) {
  const want = JSON.stringify(JSON.parse(readFileSync(path.join(ROOT, file), 'utf8')));
  for (let i = 0; i < 2; i++) {
    const r = await get(p);
    assert.equal(r.headers.get('Content-Type'), 'application/json; charset=utf-8');
    assert.equal(await r.text(), want, p + ' request ' + (i + 1));
  }
}
ok('bundled validation and openai-math JSON are served byte-identical on every request');

// 4. Download tables answer their own paths, and nothing else.
const audit = await get('/stochastic-superoptimization/claim-audit.json');
assert.equal(audit.status, 200);
assert.equal(await audit.text(), JSON.stringify(JSON.parse(readFileSync(path.join(ROOT, 'Papers/stochastic-superoptimization/claim-audit.json'), 'utf8')), null, 2) + '\n');
assert.equal(audit.headers.get('Content-Disposition'), 'attachment; filename="let-search-wander-claim-audit.json"');
assert.equal((await get('/compassionate-intelligence/refs.bib')).status, 200);
for (const p of ['/stochastic-superoptimization/nope', '/compassionate-intelligence/nope']) assert.equal((await get(p)).status, 404, p);
ok('paper download routes are unchanged and unknown paths under them still 404');

console.log('PASS dashboard worker memos: ' + passed + ' cases');
