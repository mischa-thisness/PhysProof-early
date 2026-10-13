import assert from 'node:assert/strict';
import { webcrypto, createHash } from 'node:crypto';
import vm from 'node:vm';
import { handleApiRequest } from '../dashboard/src/api/routes.js';
import { CLIENT_APP_JS } from '../dashboard/src/html/client-app.js';
globalThis.crypto ||= webcrypto;
const sha = text => createHash('sha256').update(text).digest('hex');
const stored = new Map(); let writes = 0;
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(key, value) { writes++; stored.set(key, value); },
  async get(key, type) { const value = stored.get(key); return type === 'json' && value ? JSON.parse(value) : value || null; },
} };
async function request(path, body) {
  const url = new URL(path, 'https://example.test');
  const init = body === undefined ? {} : { method: 'POST', headers: { 'X-Sync-Key': 'test-only' }, body: JSON.stringify(body) };
  return handleApiRequest(new Request(url, init), env, url.pathname, url);
}
const path = 'PhysProof/Test.lean', route = '/api/paper?path=' + encodeURIComponent(path);
const html = '<p>Retained fixture draft.</p>', nonce = 'a'.repeat(32);
const row = { status: 'current', reasons: [], generated_at: '2026-10-13T20:00:00Z',
  cached_input_hash: 'b'.repeat(16), current_input_hash: 'b'.repeat(16),
  current_source_sha256: 'c'.repeat(64), paper_sha256: sha(html) };
const manifest = { schema_version: 1, publish_nonce: nonce, generated_at: '2026-10-13T20:01:00Z', files: { [path]: row } };
stored.set('paper:' + path, html);
assert.equal((await request(route)).status, 404, 'missing provenance cannot serve as current');
assert.equal((await request('/api/sync', { sorry_db: { publish: { nonce } }, paper_currentness: manifest })).status, 200);
let response = await request(route);
assert.equal(response.status, 200);
assert.equal(response.headers.get('X-Paper-Status'), 'current-inputs');
assert.ok((await response.text()).startsWith(html), 'valid draft preserved byte-for-byte before tooltip loader');

const stale = structuredClone(manifest);
stale.files[path].status = 'stale'; stale.files[path].reasons = ['inputs-changed'];
stale.files[path].current_input_hash = 'd'.repeat(16);
stored.set('paper-currentness', JSON.stringify(stale));
response = await request(route); assert.equal(response.status, 404);
const status = await response.json();
assert.equal(status.archive_available, true); assert.equal(status.generated_at, row.generated_at);
response = await request(route + '&archive=1');
assert.equal(response.headers.get('X-Paper-Status'), 'archived');
const archive = await response.text();
assert.ok(archive.includes('Archived generated draft') && archive.includes('obsolete claims'));
assert.ok(archive.includes(html), 'historical prose retained exactly');
assert.ok(archive.includes('/api/file?path=PhysProof%2FTest.lean'));
assert.ok(archive.startsWith('<!DOCTYPE html>') && archive.includes('name="viewport"'));
assert.ok(archive.includes('katex@0.16.21') && archive.includes('renderMathInElement'));
assert.ok(archive.includes('article code{overflow-wrap:anywhere}'), 'long historical inline names wrap within the archive reader');
// Execute the exact emitted inline script, including its JavaScript escaping.
// Only math handed to KaTeX is normalized; the retained HTML above stays exact.
const renderer = archive.match(/<script>(window\.addEventListener\("DOMContentLoaded"[\s\S]*?)<\/script>/)?.[1];
assert.ok(renderer, 'archive renderer is present');
let mathOptions;
const renderMath = (_, options) => { mathOptions = options; };
vm.runInNewContext(renderer, {
  window: { renderMathInElement: renderMath, addEventListener: (_, ready) => ready() },
  document: { querySelector: () => ({}) }, renderMathInElement: renderMath,
});
const smallMatrix = String.raw`A = \begin{psmallmatrix}0 & -1\\ 1 & 0\end{psmallmatrix}`;
const normalizedMatrix = String.raw`A = \left(\begin{smallmatrix}0 & -1\\ 1 & 0\end{smallmatrix}\right)`;
assert.equal(mathOptions.preProcess(smallMatrix), normalizedMatrix);
assert.equal(mathOptions.preProcess(smallMatrix + ' + ' + smallMatrix), normalizedMatrix + ' + ' + normalizedMatrix);
assert.equal(mathOptions.preProcess(String.raw`x^2 + \sin\theta`), String.raw`x^2 + \sin\theta`);
assert.equal(stored.get('paper:' + path), html, 'math display compatibility does not rewrite retained HTML');

stored.set('paper-currentness', JSON.stringify(manifest));
stored.set('sync-meta', JSON.stringify({ nonce: 'e'.repeat(32) }));
assert.deepEqual((await (await request(route)).json()).reasons, ['publication-unverified'], 'sync race fails closed');
stored.set('sync-meta', JSON.stringify({ nonce }));
stored.set('paper:' + path, html + 'changed');
response = await request(route); assert.equal(response.status, 404);
assert.equal((await response.json()).archive_available, false, 'changed bytes cannot borrow prior provenance');
assert.equal((await request(route + '&archive=1')).status, 404);
stored.set('paper:' + path, html);
stored.set('paper-currentness', '{malformed');
assert.equal((await request(route)).status, 404);
stored.set('paper-currentness', JSON.stringify(manifest));
assert.equal((await request('/api/sync', { git_hash: 'legacy-sync' })).status, 200);
assert.equal((await request(route)).status, 404, 'legacy sync without manifest invalidates old provenance through the changed nonce');
stored.set('sync-meta', JSON.stringify({ nonce }));
for (const bad of [null, { ...manifest, publish_nonce: 'bad' },
  { ...manifest, files: { '../bad': row } },
  { ...manifest, files: { [path]: { ...row, current_input_hash: 'f'.repeat(16) } } },
  { ...manifest, files: { [path]: { ...row, paper_sha256: null } } }]) {
  const before = writes;
  assert.equal((await request('/api/sync', { sorry_db: { publish: { nonce } }, paper_currentness: bad })).status, 400);
  assert.equal(writes, before, 'bad provenance never writes any sync key');
}
assert.equal((await request('/api/sync', { sorry_db: { publish: { nonce: 'f'.repeat(32) } }, paper_currentness: manifest })).status, 400);
assert.equal((await request('/api/paper?path=../private')).status, 400);

const source = { file: path, name: 'fixture source', text: 'fixture current source', type: 'source' };
const paper = { file: path, name: 'fixture paper', text: 'fixture generated paper', type: 'paper', paper_sha256: sha(html) };
stored.set('search-index', JSON.stringify([source, paper, { ...paper, name: 'fixture old paper', paper_sha256: '0'.repeat(64) }]));
assert.equal((await (await request('/api/search?q=fixture')).json()).results.length, 2);
stored.set('paper-currentness', JSON.stringify(stale));
assert.deepEqual((await (await request('/api/search?q=fixture')).json()).results.map(x => x.type), ['source']);
stored.set('paper-currentness', JSON.stringify(manifest)); stored.set('sync-meta', JSON.stringify({ nonce: 'f'.repeat(32) }));
assert.deepEqual((await (await request('/api/search?q=fixture')).json()).results.map(x => x.type), ['source']);
assert.equal(stored.get('paper:' + path), html, 'serving never mutates retained prose');

// Execute the shipped render functions with conflicting source/generated prose.
const ui = vm.createContext({
  refData: { files: { [path]: { narrative: 'Current source explanation', plain: { text: 'Source analogy' } } } },
  narrativeData: { files: { [path]: { narrative: 'Older generated explanation', plain: 'Older analogy', generated_at: '2026-05-29<script>' } } },
  esc: value => String(value).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;'),
  linkifyLeanProse: value => value, renderInline: value => value, renderMd: value => value,
  confidencePlgBadge: () => '', stripExperimentBlock: value => value, window: {},
});
for (const name of ['generatedNarrativeNotice', 'sec_plain', 'sec_combined_prose', '_renderPaperFallback']) {
  const start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  assert.ok(start >= 0, name + ' exists in shipped client');
  const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function /);
  vm.runInContext(CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next), ui);
}
const ctx = { n: { file: 'Test.lean' } }, panel = { innerHTML: '' };
let rendered = ui.sec_combined_prose(ctx);
assert.ok(rendered.includes('Current source explanation') && !rendered.includes('Older generated explanation'));
assert.ok(!rendered.includes('Generated explanation'), 'source prose is not mislabeled generated');
assert.ok(ui.sec_plain(ctx).includes('Source analogy') && !ui.sec_plain(ctx).includes('Generated analogy'));
ui._renderPaperFallback(panel, path, status);
assert.ok(panel.innerHTML.includes('Current source explanation') && !panel.innerHTML.includes('Older generated explanation'));
assert.ok(panel.innerHTML.includes('Read the current Lean source') && panel.innerHTML.includes('Read the archived draft'));
ui.refData = { files: {} };
for (const actual of [ui.sec_combined_prose(ctx), (ui._renderPaperFallback(panel, path, status), panel.innerHTML)]) {
  assert.ok(actual.includes('Older generated explanation') && actual.includes('Generated explanation'));
  assert.ok(actual.includes('2026-05-29&lt;script&gt;') && !actual.includes('<script>'));
  assert.ok(actual.includes('Not verified against the current Lean source'));
}
assert.ok(ui.sec_plain(ctx).includes('Generated analogy') && ui.sec_plain(ctx).includes('Older analogy'));
ui.narrativeData.files[path].generated_at = null;
assert.ok(ui.sec_combined_prose(ctx).includes('date not recorded'));
ui.narrativeData = { files: {} };
ui._renderPaperFallback(panel, path, {});
assert.ok(panel.innerHTML.includes('Read the current Lean source') && !panel.innerHTML.includes('Read the archived draft'));
console.log('PASS paper currentness: API manifests/sync races/exact archives/search filtering; source-first prose, dated generated fallback and analogy labels');
