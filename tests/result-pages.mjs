#!/usr/bin/env node
// Offline contracts for the selected result pages. No build, network, or writes.
// Source checks use the exact Git revision cited by the catalogue, not a cache
// or the working tree. Browser interaction/layout lives in result-pages-browser.mjs.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { Script } from 'node:vm';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const read = file => readFileSync(path.join(ROOT, file), 'utf8');
const catalogue = JSON.parse(read('dashboard/src/results/catalogue.json'));
const { renderResultsPage, resultHref, atlasHref, sourceHref } = await import(
  pathToFileURL(path.join(ROOT, 'dashboard/src/results/page.js')));
const { classifyRegion, SUPPORTS, CLUSTER_SITES, clusterHtml, CLUSTER_JS } = await import(
  pathToFileURL(path.join(ROOT, 'dashboard/src/results/cluster.js')));
const { RESULTS_JS } = await import(pathToFileURL(path.join(ROOT, 'dashboard/src/results/runtime.js')));
const git = args => execFileSync('git', args, { cwd: ROOT, maxBuffer: 16 * 1024 * 1024 });
const pinnedFiles = new Map();
function source(file) {
  if (!pinnedFiles.has(file)) pinnedFiles.set(file, git(['show', catalogue.sourceRevision + ':' + file]));
  return pinnedFiles.get(file);
}
const params = declaration => new URLSearchParams({ declaration });
const detail = result => renderResultsPage(catalogue, params(result.declaration));
const scripts = html => [...html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script\s*>/gi)];
const unescapeHtml = text => text.replaceAll('&amp;', '&').replaceAll('&quot;', '"')
  .replaceAll('&#39;', "'").replaceAll('&lt;', '<').replaceAll('&gt;', '>');
let checks = 0;
function check(name, fn) { fn(); checks++; console.log('PASS ' + name); }
function present(value, context) {
  assert.equal(typeof value, 'string', context);
  assert.ok(value.trim().length > 0, context);
}
function parseInlineScripts(html) {
  for (const [, attributes, body] of scripts(html)) {
    if (/type="application\/json"/.test(attributes)) JSON.parse(body);
    else new Script(body, { filename: 'rendered-result-inline.js' });
  }
}
function fragmentTargetsExist(html) {
  const ids = new Set([...html.matchAll(/\bid="([^"]+)"/g)].map(m => m[1]));
  for (const [, fragment] of html.matchAll(/href="#([^"]+)"/g)) {
    assert.ok(ids.has(fragment), 'Missing in-page target #' + fragment);
  }
}

check('ten selected results use unique existing declaration names, without minted IDs', () => {
  assert.match(catalogue.sourceRevision, /^[a-f0-9]{40}$/);
  assert.equal(git(['rev-parse', catalogue.sourceRevision + '^{commit}']).toString().trim(), catalogue.sourceRevision);
  assert.equal(catalogue.results.length, 10);
  assert.equal(new Set(catalogue.results.map(r => r.declaration)).size, 10);
  function inspect(value, trail = '') {
    if (!value || typeof value !== 'object') return;
    for (const [key, child] of Object.entries(value)) {
      const existingExperimentId = key === 'id' && /^\.results\.\d+\.empirical\.rows\.\d+$/.test(trail);
      assert.ok(existingExperimentId || !/^(id|slug|tag|publicId|permanentId|resultId)$/i.test(key),
        'Unexpected minted identity field ' + trail + '.' + key);
      inspect(child, trail + '.' + key);
    }
  }
  inspect(catalogue);
  for (const result of catalogue.results) {
    present(result.declaration, 'primary declaration');
    assert.ok(result.declarations.some(d => d.name === result.declaration), result.declaration + ': missing primary source');
    assert.equal(new Set(result.declarations.map(d => d.name)).size, result.declarations.length);
  }
});

// Reuse the repository's comment-aware Lean source scanner. Calling scan_file
// with supplied Git blobs neither emits an index nor reads current Lean files.
const SCAN = String.raw`
import importlib.util, json, pathlib, sys
sys.dont_write_bytecode = True
root = pathlib.Path.cwd()
sys.path.insert(0, str(root / 'scripts'))
spec = importlib.util.spec_from_file_location('result_decl_scan', root / 'scripts/build-decl-index.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
out = {}
for file, text in json.load(sys.stdin).items():
    out[file] = [{"line": line, "name": (prefix + '.' if prefix else '') + name}
                 for line, kind, name, prefix in module.scan_file(file, file, text)]
print(json.dumps(out))
`;
check('all source hashes, complete Lean names, lines, and excerpts match pinned Git blobs', () => {
  for (const result of catalogue.results) for (const d of result.declarations) {
    assert.match(d.file, /^PhysProof\/[\w/-]+\.lean$/);
    assert.ok(Number.isInteger(d.line) && d.line > 0, d.name + ': positive source line');
    assert.match(d.sourceSha256, /^[a-f0-9]{64}$/);
    assert.equal(createHash('sha256').update(source(d.file)).digest('hex'), d.sourceSha256, d.name + ': source hash');
    present(d.statement, d.name + ': source excerpt');
    const lines = source(d.file).toString('utf8').split('\n');
    assert.ok(lines.slice(d.line - 1).join('\n').startsWith(d.statement), d.name + ': excerpt starts at cited line');
  }
  const declarations = JSON.parse(execFileSync('python3', ['-c', SCAN], {
    cwd: ROOT, input: JSON.stringify(Object.fromEntries([...pinnedFiles].map(([file, bytes]) => [file, bytes.toString('utf8')]))),
    maxBuffer: 8 * 1024 * 1024,
  }));
  for (const result of catalogue.results) for (const d of result.declarations) {
    assert.ok(declarations[d.file].some(row => row.line === d.line && row.name.replace(/^_root_\./, '') === d.name),
      d.name + ': exact qualified declaration at ' + d.file + ':' + d.line);
  }
});

check('six evidence dimensions remain separate, explicit, and visible on every page', () => {
  for (const result of catalogue.results) {
    for (const key of ['title', 'summary', 'domain', 'role']) present(result[key], result.declaration + ':' + key);
    for (const key of ['scope', 'nonClaims', 'explanation']) {
      assert.ok(Array.isArray(result[key]) && result[key].length > 0, result.declaration + ':' + key);
      result[key].forEach(value => present(value, key));
    }
    for (const key of ['machineEvidence', 'semanticReview', 'empirical', 'workflow']) {
      present(result[key]?.status, result.declaration + ':' + key + '.status');
      present(result[key]?.text, result.declaration + ':' + key + '.text');
    }
    const { status, html } = detail(result);
    assert.equal(status, 200);
    assert.deepEqual([...html.matchAll(/data-dimension="([^"]+)"/g)].map(m => m[1]),
      ['role', 'scope', 'machine', 'review', 'empirical', 'workflow']);
    for (const key of ['machineEvidence', 'semanticReview', 'empirical', 'workflow']) {
      assert.ok(unescapeHtml(html).includes(result[key].text), result.declaration + ': visible ' + key);
    }
    fragmentTargetsExist(html);
    parseInlineScripts(html);
  }
  // Different axes must survive independently; one label must not overwrite another.
  const probe = structuredClone(catalogue);
  ['machineEvidence', 'semanticReview', 'empirical', 'workflow'].forEach((key, i) => {
    probe.results[0][key].status = 'independent_axis_' + i;
  });
  const html = renderResultsPage(probe, params(probe.results[0].declaration)).html;
  for (let i = 0; i < 4; i++) assert.ok(html.includes('independent axis ' + i));
});

check('source, Atlas, and empirical links identify real current Validation rows', () => {
  const validation = JSON.parse(read('dashboard/src/data/unified-validation.json'));
  const byId = new Map(validation.rows.map(row => [row.id, row]));
  let empiricalLinks = 0;
  for (const result of catalogue.results) {
    const html = unescapeHtml(detail(result).html);
    for (const d of result.declarations) {
      assert.ok(html.includes('href="' + atlasHref(d.name) + '"'), d.name + ': Atlas link');
      assert.ok(html.includes('href="' + sourceHref(catalogue.sourceRevision, d.file, d.line) + '"'), d.name + ': pinned source link');
      assert.ok(html.includes('href="/?file=' + encodeURIComponent(d.file) + '#L' + d.line + '"'), d.name + ': current source link');
    }
    for (const row of result.empirical.rows || []) {
      const actual = byId.get(row.id);
      assert.ok(actual, 'Unknown empirical row ' + row.id);
      assert.match(actual.source_path, /^PhysProof\/Validation\/.+\.lean$/);
      assert.ok(source(actual.source_path).length > 0, row.id + ': existing Validation source');
      assert.ok(html.includes('href="/validation?experiment=' + encodeURIComponent(row.id) + '"'));
      empiricalLinks++;
    }
  }
  assert.ok(empiricalLinks > 0, 'The curated selection must include its experimental comparisons');
});

check('malformed and unknown selections return a useful 404; source names round-trip', () => {
  for (const name of ['', 'not.a.declaration', '../PhysProof.lean', '<script>alert(1)</script>', '\u0000', '%ZZ']) {
    const response = renderResultsPage(catalogue, params(name));
    assert.equal(response.status, 404, JSON.stringify(name));
    assert.match(response.html, /Result not found/);
    assert.ok(response.html.includes('href="/results"'));
    parseInlineScripts(response.html);
  }
  for (const result of catalogue.results) {
    const href = new URL(resultHref(result.declaration), 'https://physproof.test');
    assert.equal(href.searchParams.get('declaration'), result.declaration);
    assert.equal(renderResultsPage(catalogue, href.searchParams).status, 200);
  }
  const index = renderResultsPage(catalogue);
  assert.equal(index.status, 200);
  assert.equal((index.html.match(/<article\b[^>]*\bdata-result-card\b/g) || []).length, 10);
  fragmentTargetsExist(index.html);
  parseInlineScripts(index.html);
});

check('search and area filters work in the server HTML without JavaScript', () => {
  function visibleNames(query) {
    const html = renderResultsPage(catalogue, new URLSearchParams(query)).html;
    const cards = [...html.matchAll(/<article\b([^>]*\bdata-result-card\b[^>]*)>([\s\S]*?)<\/article>/g)];
    const names = cards.filter(([, attributes]) => !/(?:^|\s)hidden(?:\s|$)/.test(attributes))
      .map(([, , body]) => new URL(unescapeHtml(body.match(/href="([^"]+)"/)[1]), 'https://physproof.test')
        .searchParams.get('declaration'));
    assert.match(html, new RegExp(names.length + ' of 10 results'));
    return names;
  }
  assert.equal(visibleNames({}).length, 10);
  assert.deepEqual(visibleNames({ q: catalogue.results[0].declaration }), [catalogue.results[0].declaration]);
  assert.deepEqual(visibleNames({ q: 'result-page-nonexistent-6d31fb51' }), []);
  const domain = catalogue.results[0].domain;
  assert.deepEqual(visibleNames({ domain }), catalogue.results.filter(r => r.domain === domain).map(r => r.declaration));
  assert.deepEqual(visibleNames({ domain, q: 'result-page-nonexistent-6d31fb51' }), []);
  assert.equal(visibleNames({ q: '   ' }).length, 10);
});

check('untrusted catalogue and query strings cannot create HTML or script nodes', () => {
  const payload = '\"><img src=x onerror="globalThis.RESULT_XSS=1"></script><script>globalThis.RESULT_XSS=1</script>&';
  const probe = structuredClone(catalogue), result = probe.results[0];
  for (const key of ['title', 'summary', 'domain', 'role']) result[key] = payload;
  for (const key of ['scope', 'nonClaims', 'explanation']) result[key] = [payload];
  for (const key of ['machineEvidence', 'semanticReview', 'empirical', 'workflow']) {
    result[key].status = payload; result[key].text = payload;
  }
  probe.author = payload; probe.authoredAt = payload;
  result.analogy = { text: payload, breaks: payload, confidence: payload };
  result.empirical.rows = [{ id: payload, label: payload }];
  result.declarations[0] = { ...result.declarations[0], relation: payload, statement: payload, contextNote: payload,
    file: payload, line: payload, sourceSha256: payload };
  const html = renderResultsPage(probe, params(result.declaration)).html;
  assert.ok(!html.includes('<img'), 'unescaped HTML node');
  assert.ok(!html.includes('<script>globalThis.RESULT_XSS'), 'script breakout');
  assert.equal(scripts(html).length, scripts(detail(catalogue.results[0]).html).length);
  const sourceRecord = scripts(html).find(([, attributes]) => attributes.includes('id="result-source-record"'));
  assert.ok(sourceRecord, 'embedded source record');
  assert.equal(JSON.parse(sourceRecord[2])[0].file, payload, 'JSON text round-trip');
  parseInlineScripts(html);
  const index = renderResultsPage(probe, new URLSearchParams({ q: payload, domain: payload })).html;
  assert.ok(!index.includes('<img'));
  parseInlineScripts(index);
});

check('the finite explorer agrees on all 512 regions, 416 eligible and 96 ineligible', () => {
  const interactive = catalogue.results.filter(r => r.interactive === 'cluster');
  assert.equal(interactive.length, 1);
  assert.equal(interactive[0].declaration, 'PhysProof.GridAreaLaw.threeBoxClusterCoherent_full_information_iff');
  assert.deepEqual(SUPPORTS, { F: 32, G: 16, H: 2, K: 1, HK: 3 });
  const states = Array.from({ length: 512 }, (_, mask) => classifyRegion(mask));
  assert.equal(states.filter(s => s.eligible).length, 416);
  assert.equal(states.filter(s => !s.eligible).length, 96);
  // Independent 4-site truth table, extended through all 32 spectator choices.
  const activeMasks = [0, 1, 2, 3, 16, 17, 18, 19, 32, 33, 34, 35, 48, 49, 50, 51];
  const spectatorBits = [4, 8, 64, 128, 256];
  for (const [index, active] of activeMasks.entries()) for (let choice = 0; choice < 32; choice++) {
    const spectators = spectatorBits.reduce((mask, bit, i) => mask | (choice & (1 << i) ? bit : 0), 0);
    assert.equal(states[active | spectators].eligible, index >= 3, 'region ' + (active | spectators));
    assert.deepEqual(states[active | spectators].witnesses, states[active].witnesses, 'spectator changed a witness');
  }
  for (const state of states) {
    assert.equal(state.selected.length, state.mask.toString(2).replaceAll('0', '').length);
    assert.equal(new Set(state.selected.map(([r, c]) => 3 * r + c)).size, state.selected.length);
    for (const [row, column] of state.selected) assert.ok(state.mask & (1 << (3 * row + column)));
  }
  assert.deepEqual(classifyRegion(32).witnesses, ['F']);
  assert.deepEqual(classifyRegion(16).witnesses, ['G']);
  assert.deepEqual(classifyRegion(3).witnesses, ['HK']);
  assert.deepEqual(classifyRegion(511).witnesses, ['F', 'G', 'HK']);
  assert.equal(classifyRegion(461).eligible, false);
  assert.equal(classifyRegion(461).selected.length, 6);
  assert.deepEqual(CLUSTER_SITES.filter(s => s.label).map(s => [s.label, s.row, s.column]),
    [['K', 0, 0], ['H', 0, 1], ['G', 1, 1], ['F', 1, 2]]);
  for (const bad of [-1, 512, 1.5, NaN, Infinity, '3', null]) assert.throws(() => classifyRegion(bad), RangeError);
});

check('cluster controls and explanatory scope survive server rendering and JS parsing', () => {
  const html = clusterHtml();
  assert.equal((html.match(/data-cluster-bit=/g) || []).length, 9);
  assert.equal((html.match(/data-spectator="true"/g) || []).length, 5);
  assert.match(html, /uniform binary label/);
  assert.match(html, /Other measurements on that same region can still be uninformative/);
  assert.match(html, /does not rerun Lean/);
  assert.match(html, /<noscript>/);
  for (const mask of [0, 511, 32, 16, 2, 1, 3, 461]) assert.ok(html.includes('data-cluster-preset="' + mask + '"'));
  new Script(RESULTS_JS, { filename: 'result-runtime.js' });
  new Script(CLUSTER_JS, { filename: 'cluster-runtime.js' });
});

console.log(`Result-page offline contracts passed: ${checks} groups, ${catalogue.results.length} results, 512 regions.`);
