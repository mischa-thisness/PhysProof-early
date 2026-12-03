// Response headers the Worker's API owes its readers: JSON error bodies say
// they are JSON and carry CORS (they used to default to text/plain, and one
// 413 had no headers at all), and the two HTML documents /api/paper serves
// carry the site security headers like every other HTML route. Runs the real
// handlers over an in-memory KV. No network.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { handleApiRequest } from '../dashboard/src/api/routes.js';
import { securityHeaders, paperSecurityHeaders, svgSecurityHeaders } from '../dashboard/src/lib/http.js';

const stored = new Map();
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(k, v) { stored.set(k, String(v)); },
  async get(k, type) { const v = stored.has(k) ? stored.get(k) : null; return type === 'json' && v !== null ? JSON.parse(v) : v; },
  async delete(k) { stored.delete(k); },
} };
async function request(path, { method = 'GET', body } = {}) {
  const url = new URL(path, 'https://example.test');
  const init = { method, headers: method === 'GET' ? {} : { 'X-Sync-Key': 'test-only' } };
  if (body !== undefined) init.body = body;
  return handleApiRequest(new Request(url, init), env, url.pathname, url);
}
const ORIGIN = 'https://physproof.thisness.us';
let passed = 0;
function ok(name) { passed++; console.log('PASS ' + name); }
async function jsonError(r, status, body) {
  assert.equal(r.status, status);
  assert.equal(r.headers.get('Content-Type'), 'application/json');
  assert.equal(r.headers.get('Access-Control-Allow-Origin'), ORIGIN);
  assert.equal(r.headers.get('Cache-Control'), 'no-cache, no-store');
  assert.deepEqual(await r.json(), body);
}

// 1. Every capped write route answers one unit over its cap with the same
// JSON 413. (/api/sync and /api/heartbeats have their own cap tests.)
const KiB = 1024, MiB = 1024 * 1024;
for (const [path, cap] of [['/api/universe-metrics', 512 * KiB], ['/api/event', 100 * KiB], ['/api/session', 2 * MiB],
  ['/api/claude-nature', 1 * MiB], ['/api/annotations', 2 * MiB], ['/api/reports', 8 * MiB], ['/api/diagrams', 4 * MiB]]) {
  const before = stored.size;
  await jsonError(await request(path, { method: 'POST', body: 'x'.repeat(cap + 1) }), 413, { error: 'Request too large' });
  assert.equal(stored.size, before, path + ' stores nothing');
}
ok('oversized writes get one JSON 413 shape, with CORS, on every capped route');

// 2. Missing sessions and a malformed annotations push are JSON too.
await jsonError(await request('/api/session/zz-not-a-session'), 404, { ok: false, error: 'Session not found' });
await jsonError(await request('/api/session/zz-not-a-session', { method: 'DELETE' }), 404, { ok: false, error: 'Session not found' });
await jsonError(await request('/api/annotations', { method: 'POST', body: '{"nope":1}' }), 400, { error: 'Expected { annotations: [...] }' });
ok('session 404s and the annotations 400 are application/json with CORS');

// Event APIs cannot silently fall back to an eventually consistent ring.
for (const path of ['/api/events', '/api/state?include=events', '/api/state?include=events&lite=1']) {
  await jsonError(await request(path), 503, { error: 'Live event storage is unavailable; retry this request.' });
}
await jsonError(await request('/api/event', { method: 'POST', body: JSON.stringify({ type: 'note', message: 'unavailable' }) }),
  503, { error: 'Live event storage is unavailable; retry this request.' });
assert.equal(stored.has('events'), false);
ok('unavailable live event storage returns JSON 503 with CORS and no cache');

// 3. /api/paper: the archived and current-inputs documents carry the site
// security headers (CSP, frame and sniffing protection); the JSON 404 stays
// as it was.
const file = 'PhysProof/Physics/Quantum/BellTheorem.lean';
const paper = '<h1>Bell</h1><p>Inline $x^2$ math.</p>';
const sha = createHash('sha256').update(paper).digest('hex');
const nonce = 'a'.repeat(32);
stored.set('paper:' + file, paper);
stored.set('sync-meta', JSON.stringify({ git_hash: 'abcdef1', nonce }));
const report = status => JSON.stringify({ schema_version: 1, publish_nonce: nonce, generated_at: '2026-10-31T00:00:00Z', files: { [file]: {
  status, generated_at: '2026-10-30T00:00:00Z', reasons: status === 'current' ? [] : ['inputs-changed'], paper_sha256: sha,
  cached_input_hash: '0123456789abcdef', current_input_hash: status === 'current' ? '0123456789abcdef' : 'fedcba9876543210',
  current_source_sha256: 'b'.repeat(64) } } });
stored.set('paper-currentness', report('current'));
for (const [query, kind] of [['', 'current-inputs'], ['&archive=1', 'archived']]) {
  const r = await request('/api/paper?path=' + encodeURIComponent(file) + query);
  assert.equal(r.status, 200, kind);
  assert.equal(r.headers.get('X-Paper-Status'), kind);
  assert.equal(r.headers.get('Content-Type'), 'text/html; charset=utf-8');
  for (const [name, value] of Object.entries(paperSecurityHeaders('https://example.test'))) assert.equal(r.headers.get(name), value, kind + ' ' + name);
  const csp = r.headers.get('Content-Security-Policy');
  assert.match(csp, /frame-ancestors 'self'/);
  // LLM-generated HTML runs sandboxed: an opaque origin, no API reads, and
  // scripts only from the site and the pinned KaTeX path.
  assert.match(csp, /(^|; )sandbox allow-scripts allow-popups allow-popups-to-escape-sandbox$/);
  assert.match(csp, /(^|; )default-src 'none'/);
  assert.match(csp, /connect-src 'none'/);
  assert.match(csp, /script-src 'self' https:[/][/]example[.]test 'unsafe-inline' https:[/][/]cdn[.]jsdelivr[.]net[/]npm[/]katex@0[.]16[.]21[/];/);
  assert.equal(csp.includes('https://cdn.jsdelivr.net '), false, 'no blanket jsDelivr allowance');
  assert.equal(r.headers.get('Access-Control-Allow-Origin'), ORIGIN);
  const html = await r.text();
  assert.ok(html.includes(paper), kind + ' still carries the paper');
  assert.ok(html.includes('/glossary-tooltips.js'), kind + ' still loads the glossary reader');
  if (kind === 'archived') {
    for (const m of html.matchAll(/<(?:script|link)[^>]*cdn[.]jsdelivr[.]net[^>]*>/g)) assert.match(m[0], /integrity="sha384-[A-Za-z0-9+/=]+" crossorigin="anonymous"/, 'SRI on ' + m[0]);
  }
}
stored.set('paper-currentness', report('stale'));
const stale = await request('/api/paper?path=' + encodeURIComponent(file));
assert.equal(stale.status, 404);
assert.equal(stale.headers.get('Content-Security-Policy'), null, 'the JSON 404 is unchanged');
assert.equal((await stale.json()).archive_available, true);
ok('/api/paper HTML carries the site security headers; its JSON 404 is unchanged');

// 4. Stored SVG diagrams carry a CSP that lets nothing in them run.
stored.set('diagram:flow', '<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>');
{
  const r = await request('/api/diagram/flow');
  assert.equal(r.status, 200);
  assert.equal(r.headers.get('Content-Type'), 'image/svg+xml; charset=utf-8');
  for (const [name, value] of Object.entries(svgSecurityHeaders)) assert.equal(r.headers.get(name), value, 'diagram ' + name);
  assert.match(r.headers.get('Content-Security-Policy'), /^default-src 'none';.*; sandbox$/);
}
ok('/api/diagram/* is served under default-src none and sandbox');

// 5. The site CSP names exact jsDelivr package paths, never the whole CDN.
{
  const csp = securityHeaders['Content-Security-Policy'];
  assert.equal(/https:[/][/]cdn[.]jsdelivr[.]net(;| )/.test(csp), false, 'no blanket jsDelivr source');
  for (const pkg of ['katex@0.16.21', 'mathjax@3.2.2', 'dompurify@3.2.4', 'd3@7.9.0']) assert.ok(csp.includes('https://cdn.jsdelivr.net/npm/' + pkg + '/'), pkg);
  assert.match(csp, /script-src 'self' 'unsafe-inline' /, 'index.js variants still find their anchor');
}
ok('the site CSP allows only the pinned jsDelivr packages');

console.log('PASS dashboard API headers: ' + passed + ' cases');
