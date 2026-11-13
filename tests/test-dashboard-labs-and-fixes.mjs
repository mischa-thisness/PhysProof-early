#!/usr/bin/env node
// Comprehensive regression & truthfulness suite for Dashboard Observatory, Results, Atlas & /labs:
//   1. Post-deploy Layer 2 inline <script> gate on GET / (>50 KB main script + node --check) & /assets/app.<hash>.js/.css
//   2. Flagship Interactive Labs (GET /labs: 4 verified sandboxes + hard Lean file & declaration existence gate)
//   3. IP-keyed rate limiting, POST /api/universe-metrics guard, CORS DELETE & multi-origin, nosniff
//   4. ETag & KV getWithMetadata 304 fast-path, /api/state?lite=1 zero-sessions-parse, search LRU
//   5. PhysProof-Argon 3D WebGL2 fixes (instancesDirty, 2-pass uAlphaPass, preserveDrawingBuffer:false, fallback)
//   6. Headless Chrome E2E: /labs 4 verified sandboxes + SPA 3-Tier ARIA Node Inspector, ? HUD & .sc-live cascade/badge
//   7. Epistemic Truthfulness Offline Unit Contracts (Honesty Prism, unrecorded X-Ray, Residual Whisker, s879 Nerve labels)
//   8. Multi-surface Headless Chrome E2E (/, /live, /progress, /growth, /axiom-simulator, /papers, /results/:slug, /atlas)

import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import { createRequire } from 'node:module';
import os from 'node:os';
import path from 'node:path';
import vm from 'node:vm';
import zlib from 'node:zlib';
import { fileURLToPath } from 'node:url';

import worker, { STATIC_PAGE_ROUTES } from '../dashboard/dist/index.js';
import { buildSpaHtml, SPA_JS_PATH, SPA_CSS_PATH } from '../dashboard/src/html/shell.js';
import { CLIENT_APP_JS } from '../dashboard/src/html/client-app.js';
import { renderLabsPage } from '../dashboard/src/labs/page.js';
import { renderArgonFallback } from '../dashboard/src/argon/fallback.js';
import { getArgonShellHtml } from '../dashboard/src/argon/shell.js';
import { PAPERS_JS } from '../dashboard/src/html/papers.js';
import { SITE_PAGES } from '../dashboard/src/lib/site-registry.js';
import { BUNDLED_DATA } from '../dashboard/src/lib/bundled-data.js';
import { FOUNDATION_CSS } from '../dashboard/src/styles/design-system.js';
import { GLYPH_LOOKUP_JS } from '../dashboard/src/results/glyphs.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');
const require = createRequire(import.meta.url);
const ALLOW_NO_BROWSER = process.argv.includes('--allow-no-browser');
let skippedBrowserGroups = 0;

function resolvePuppeteer() {
  const candidates = [];
  if (process.env.PUPPETEER_MODULE_PATH) {
    candidates.push(process.env.PUPPETEER_MODULE_PATH);
  }
  candidates.push(
    path.join(__dirname, 'node_modules', 'puppeteer'),
    path.join(rootDir, 'dashboard', 'node_modules', 'puppeteer')
  );
  for (const candidate of candidates) {
    if (!fs.existsSync(candidate)) continue;
    try {
      const mod = require(candidate);
      return mod.default || mod;
    } catch {}
  }
  return null;
}
function resolveChromeExecutable(puppeteer) {
  if (process.env.PUPPETEER_EXECUTABLE_PATH) {
    return fs.existsSync(process.env.PUPPETEER_EXECUTABLE_PATH) ? process.env.PUPPETEER_EXECUTABLE_PATH : undefined;
  }
  try {
    const def = puppeteer.executablePath();
    if (def && fs.existsSync(def)) return def;
  } catch {}
  for (const bin of ['/usr/bin/google-chrome-stable', '/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser']) {
    if (fs.existsSync(bin)) return bin;
  }
  return undefined;
}

function createMockKV(initial = {}, metaInitial = {}) {
  const store = new Map(Object.entries(initial));
  const meta = new Map(Object.entries(metaInitial));
  const counts = { get: {}, getWithMetadata: {}, put: {} };
  const bump = (bucket, key) => { bucket[key] = (bucket[key] || 0) + 1; };
  return {
    counts,
    store,
    meta,
    async get(key, type) {
      bump(counts.get, key);
      if (!store.has(key)) return null;
      const raw = store.get(key);
      if (type === 'json') return typeof raw === 'string' ? JSON.parse(raw) : raw;
      if (type === 'arrayBuffer') {
        if (raw instanceof ArrayBuffer) return raw;
        if (ArrayBuffer.isView(raw)) return raw.buffer.slice(raw.byteOffset, raw.byteOffset + raw.byteLength);
        return new TextEncoder().encode(String(raw)).buffer;
      }
      return typeof raw === 'string' ? raw : JSON.stringify(raw);
    },
    async getWithMetadata(key, type) {
      bump(counts.getWithMetadata, key);
      if (!store.has(key)) return { value: null, metadata: null };
      const raw = store.get(key);
      const value = type === 'json'
        ? (typeof raw === 'string' ? JSON.parse(raw) : raw)
        : (typeof raw === 'string' ? raw : JSON.stringify(raw));
      return { value, metadata: meta.get(key) || null };
    },
    async put(key, value, opts) {
      bump(counts.put, key);
      store.set(key, typeof value === 'string' ? value : JSON.stringify(value));
      if (opts && opts.metadata) meta.set(key, opts.metadata);
    },
    async delete(key) {
      store.delete(key);
      meta.delete(key);
    },
    async list() { return { keys: [] }; }
  };
}

function stripLeanComments(src) {
  let out = '';
  let i = 0;
  let blockDepth = 0;
  while (i < src.length) {
    if (blockDepth === 0 && src[i] === '-' && src[i + 1] === '-') {
      while (i < src.length && src[i] !== '\n') i++;
      continue;
    }
    if (src[i] === '/' && src[i + 1] === '-') {
      blockDepth++;
      i += 2;
      continue;
    }
    if (blockDepth > 0 && src[i] === '-' && src[i + 1] === '/') {
      blockDepth--;
      i += 2;
      continue;
    }
    if (blockDepth > 0) {
      if (src[i] === '\n') out += '\n';
      i++;
      continue;
    }
    out += src[i++];
  }
  return out;
}

function scanLeanDeclarationsInFile(absFile) {
  const raw = fs.readFileSync(absFile, 'utf8');
  const clean = stripLeanComments(raw);
  const lines = clean.split('\n');
  const scopeStack = [];
  const decls = new Map(); // fqn -> { kind, line, header }

  const curNamespace = () => {
    const parts = [];
    for (const s of scopeStack) {
      if (s.type === 'namespace' && s.name) parts.push(s.name);
    }
    return parts.join('.');
  };

  const declRe = /^\s*(?:@[A-Za-z0-9_.,\s[\]]+\s+)*(?:noncomputable\s+|private\s+|protected\s+|unsafe\s+|partial\s+)*(theorem|lemma|def|abbrev|structure|inductive|class|axiom)\s+([A-Za-z0-9_'.]+)/;
  const nsRe = /^\s*namespace\s+([A-Za-z0-9_'.]+)/;
  const secRe = /^\s*section(?:\s+([A-Za-z0-9_'.]+))?\s*$/;
  const endRe = /^\s*end(?:\s+([A-Za-z0-9_'.]+))?\s*$/;

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const mNs = line.match(nsRe);
    if (mNs) {
      scopeStack.push({ type: 'namespace', name: mNs[1] });
      continue;
    }
    const mSec = line.match(secRe);
    if (mSec) {
      scopeStack.push({ type: 'section', name: mSec[1] || '' });
      continue;
    }
    const mEnd = line.match(endRe);
    if (mEnd) {
      const target = mEnd[1] || '';
      if (!target) {
        scopeStack.pop();
      } else {
        while (scopeStack.length > 0) {
          const popped = scopeStack.pop();
          if (popped.name === target || target.endsWith('.' + popped.name)) break;
        }
      }
      continue;
    }
    const mDecl = line.match(declRe);
    if (mDecl) {
      const kind = mDecl[1];
      const rawName = mDecl[2];
      const ns = curNamespace();
      const fqn = ns ? `${ns}.${rawName}` : rawName;
      const header = lines.slice(i, Math.min(lines.length, i + 12)).join(' ');
      decls.set(fqn, { kind, line: i + 1, header });
      decls.set(rawName, { kind, line: i + 1, header });
    }
  }
  return decls;
}

// ============================================================================
// 1. Post-Deploy Layer 2 Inline <script> Gate on GET / & Immutable /assets/*
// ============================================================================
{
  const kv = createMockKV({
    'last-sync': '2026-11-11T12:00:00Z',
    'current-state': JSON.stringify({ sorry_db: { stats: { done: 650, open: 8, permanent: 3, total: 662 } } }),
  });
  const env = { PHYSPROOF: kv };

  const rootRes = await worker.fetch(new Request('https://physproof.thisness.us/'), env);
  assert.equal(rootRes.status, 200);
  const rootHtml = await rootRes.text();
  assert.ok(rootHtml.includes('id="pp-design-system"'), 'GET / preserves #pp-design-system style contract');

  // Exact mirror of scripts/deploy-dashboard.sh Layer 2 check:
  //   scripts = re.findall(r'<script>(.*?)</script>', html, re.DOTALL)
  //   main = max(scripts, key=len)
  const bareScripts = [...rootHtml.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
  const mainScript = bareScripts.reduce((best, cur) => (cur.length > best.length ? cur : best), '');
  assert.ok(
    mainScript.length > 50_000 && mainScript.length > 1_500_000,
    `Expected GET / largest bare <script>...</script> to be the full SPA bundle (>1.5 MB, not the ~21 KB helper), got ${mainScript.length} chars`
  );
  new vm.Script(mainScript, { filename: 'deploy-layer2-main.js' });

  // Also run real `node --check` subprocess on the extracted script, matching deploy-dashboard.sh Layer 2
  const tmpJs = path.join(os.tmpdir(), `pp-layer2-check-${process.pid}.js`);
  try {
    fs.writeFileSync(tmpJs, mainScript, 'utf8');
    execFileSync(process.execPath, ['--check', tmpJs], { stdio: 'pipe' });
  } finally {
    try { fs.unlinkSync(tmpJs); } catch {}
  }

  // Immutable hashed asset routes remain available for opted-in consumers / cache verification
  const jsRes = await worker.fetch(new Request('https://physproof.thisness.us' + SPA_JS_PATH), env);
  assert.equal(jsRes.status, 200);
  assert.equal(jsRes.headers.get('content-type'), 'application/javascript; charset=utf-8');
  assert.equal(jsRes.headers.get('cache-control'), 'public, max-age=31536000, immutable');
  assert.equal(jsRes.headers.get('x-content-type-options'), 'nosniff');
  const jsText = await jsRes.text();
  assert.ok(jsText.length > 1_500_000, 'Served /assets/app.<hash>.js contains full client app');
  new vm.Script(jsText, { filename: SPA_JS_PATH });

  const cssRes = await worker.fetch(new Request('https://physproof.thisness.us' + SPA_CSS_PATH), env);
  assert.equal(cssRes.status, 200);
  assert.equal(cssRes.headers.get('content-type'), 'text/css; charset=utf-8');
  assert.equal(cssRes.headers.get('cache-control'), 'public, max-age=31536000, immutable');
  assert.equal(cssRes.headers.get('x-content-type-options'), 'nosniff');
  const cssText = await cssRes.text();
  assert.ok(cssText.length > 100_000, 'Served /assets/app.<hash>.css contains concatenated stylesheets');

  const staleAsset = await worker.fetch(new Request('https://physproof.thisness.us/assets/app.0000000000000000.js'), env);
  assert.equal(staleAsset.status, 404, 'Stale asset hash returns 404');

  const extOptInHtml = buildSpaHtml({ externalAssets: true });
  assert.ok(extOptInHtml.includes(`<script src="${SPA_JS_PATH}"></script>`), 'buildSpaHtml({ externalAssets: true }) remains supported');

  // Verify build-time SPA_JS_HASH & SPA_CSS_HASH injection in dist/index.js (no cold-start pure-JS SHA-256)
  const distWorkerSrc = fs.readFileSync(path.join(rootDir, 'dashboard/dist/index.js'), 'utf8');
  const expectedJsHash = SPA_JS_PATH.replace(/^\/assets\/app\.|\.js$/g, '');
  const expectedCssHash = SPA_CSS_PATH.replace(/^\/assets\/app\.|\.css$/g, '');
  assert.ok(
    distWorkerSrc.includes(expectedJsHash) && distWorkerSrc.includes(expectedCssHash),
    'dist/index.js embeds build-time precomputed SPA_JS_HASH and SPA_CSS_HASH literals'
  );
  assert.ok(
    !distWorkerSrc.includes('1116352408') && !distWorkerSrc.includes('_pureAssetHash16'),
    'dist/index.js tree-shakes pure-JS hash helpers & round constants out of Worker cold-start bundle'
  );

  console.log(`PASS [1/8] Post-deploy Layer 2 inline script gate: GET / main <script> is ${mainScript.length.toLocaleString()} chars (node --check OK); ${SPA_JS_PATH} & ${SPA_CSS_PATH} 200 immutable (build-time hashed).`);
}

// ============================================================================
// 2. Flagship Interactive Labs (GET /labs) + Hard Lean Declaration & File Gate
// ============================================================================
{
  const kv = createMockKV({});
  const env = { PHYSPROOF: kv };

  const labsRes = await worker.fetch(new Request('https://physproof.thisness.us/labs'), env);
  assert.equal(labsRes.status, 200);
  assert.match(labsRes.headers.get('content-type') || '', /text\/html/);
  assert.equal(labsRes.headers.get('x-content-type-options'), 'nosniff');
  const etag = labsRes.headers.get('etag');
  assert.ok(etag, 'GET /labs sets ETag');

  const labs304 = await worker.fetch(new Request('https://physproof.thisness.us/labs', {
    headers: { 'If-None-Match': etag }
  }), env);
  assert.equal(labs304.status, 304, 'GET /labs honors If-None-Match -> 304');

  const labsHtml = await labsRes.text();
  for (const id of ['id="wilson-plaquette"', 'id="pauli-jordan-lightcone"', 'id="quantum-darwinism"', 'id="grid-isoperimetry"']) {
    assert.ok(labsHtml.includes(id), `GET /labs contains ${id}`);
  }
  assert.ok(labsHtml.includes('class="labs-honesty-banner"') && /browser JavaScript|client-side/i.test(labsHtml) && /not executed by the Lean 4 kernel/i.test(labsHtml),
    'GET /labs prominently labels interactive curves as browser/client-side JS illustrations (not kernel-executed)');
  assert.ok(
    labsHtml.includes('PhysProof.GridAreaLaw.uniform_area_law_unconditional') && /OPEN[\s\S]{0,60}sorry/i.test(labsHtml),
    'GET /labs explicitly discloses PhysProof.GridAreaLaw.uniform_area_law_unconditional as OPEN (sorry)'
  );
  assert.equal((labsHtml.match(/<script defer src="\/glossary-tooltips\.js"><\/script>/g) || []).length, 1,
    'GET /labs carries exactly one glossary tooltip loader via withChrome');

  // Hard ban on non-existent files, fake D_KL, vacuous 0 <= 0 / quantumDiscord_nonneg, field projections,
  // stale unsharded GridIsoperimetry.lean path, and false "frustration-free" claim in labs/page.js & /labs
  const labsSrc = fs.readFileSync(path.join(rootDir, 'dashboard/src/labs/page.js'), 'utf8');
  for (const banned of [
    '0 <= 0',
    '0 ≤ 0',
    'quantumDiscord_nonneg',
    'sbs_characterization',
    'SpectrumBroadcastStructure',
    'PhysProof/Targets/GridIsoperimetry.lean',
    'frustration-free',
    'D_KL',
    'ExpositionChannel',
    'Pipeline.lean',
    'RedBlueTeam',
    'OSTheoryCollapse',
    'SchwartzPositiveControls',
    'HorizontalLiftChoice',
    '3,018',
    'tactic-cardiogram'
  ]) {
    assert.ok(!labsSrc.includes(banned) && !labsHtml.includes(banned), `GET /labs and page.js contain zero "${banned}"`);
  }

  for (const m of labsHtml.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/gi)) {
    new vm.Script(m[1], { filename: 'labs-inline.js' });
  }

  // HARD REGRESSION GATE: Parse EVERY PhysProof/.../*.lean path and EVERY Lean declaration
  // cited in dashboard/src/labs/page.js, verify each .lean file exists on disk, verify each
  // <li class="labs-decl-item">'s declarations exist in THAT item's exact .lean file, and
  // fail closed if any "Proved" pill cites a non-theorem, projection, vacuous, conditional,
  // or impure-axiom-closure declaration!
  const citedPaths = new Set(
    [...labsSrc.matchAll(/PhysProof\/[A-Za-z0-9_/]+\.lean/g)].map(m => m[0])
  );
  assert.ok(citedPaths.size >= 10, `Expected >= 10 PhysProof/*.lean paths in labs/page.js, found ${citedPaths.size}`);
  assert.ok(citedPaths.has('PhysProof/Targets/GridIsoperimetry/Core.lean'), 'labs/page.js cites sharded PhysProof/Targets/GridIsoperimetry/Core.lean');

  // Also check any bare FooBar.lean mention in labsSrc resolves to one of the cited PhysProof paths
  for (const m of labsSrc.matchAll(/\b([A-Z][A-Za-z0-9_]*\.lean)\b/g)) {
    const bare = m[1];
    const matchedFull = [...citedPaths].some(p => p.endsWith('/' + bare));
    assert.ok(matchedFull, `Bare Lean filename "${bare}" in labs/page.js must correspond to an explicit verified PhysProof/.../${bare} path`);
  }

  const perFileDecls = new Map();
  const allCitedFileDecls = new Map();
  for (const relPath of citedPaths) {
    const absPath = path.join(rootDir, relPath);
    assert.ok(fs.existsSync(absPath), `Cited Lean file must exist on disk: ${relPath}`);
    const fileDecls = scanLeanDeclarationsInFile(absPath);
    perFileDecls.set(relPath, fileDecls);
    for (const [k, v] of fileDecls.entries()) {
      allCitedFileDecls.set(k, { ...v, file: relPath });
    }
  }

  const sorryDb = JSON.parse(fs.readFileSync(path.join(rootDir, '.sorry-db'), 'utf8'));
  const pkSummary = JSON.parse(fs.readFileSync(path.join(rootDir, '.proof-kind-summary.json'), 'utf8'));
  const cfReport = JSON.parse(fs.readFileSync(path.join(rootDir, '.conditional-form-report.json'), 'utf8'));
  const axCensus = JSON.parse(fs.readFileSync(path.join(rootDir, '.axiom-closure-census.json'), 'utf8'));
  const impureFqns = new Set(Object.keys(axCensus.impure || {}));
  const flaggedPairs = new Set();
  for (const s of (sorryDb.sorrys || [])) {
    const nf = s.file?.startsWith('PhysProof/') ? s.file : `PhysProof/${s.file}`;
    if (s.vacuous === true || (s.status && s.status !== 'done')) {
      flaggedPairs.add(`${nf}::${s.name}`);
      flaggedPairs.add(`${nf}::${String(s.name).split('.').pop()}`);
    }
  }
  for (const key of ['vacuous_detail', 'warrant_empty_detail', 'inhabitation_only_detail', 'vacuous_undisclosed']) {
    for (const it of (pkSummary[key] || [])) {
      const nf = it.file?.startsWith('PhysProof/') ? it.file : `PhysProof/${it.file}`;
      flaggedPairs.add(`${nf}::${it.name}`);
      flaggedPairs.add(`${nf}::${String(it.name).split('.').pop()}`);
    }
  }
  for (const key of ['conditional_form', 'tautological', 'undisclosed']) {
    for (const it of (cfReport[key] || [])) {
      const nf = it.file?.startsWith('PhysProof/') ? it.file : `PhysProof/${it.file}`;
      const nm = it.theorem || it.name;
      flaggedPairs.add(`${nf}::${nm}`);
      flaggedPairs.add(`${nf}::${String(nm).split('.').pop()}`);
    }
  }

  for (const lm of labsSrc.matchAll(/<li class="labs-decl-item">([\s\S]*?)<\/li>/g)) {
    const liHtml = lm[1];
    const itemFile = liHtml.match(/<span>(PhysProof\/[A-Za-z0-9_/]+\.lean)<\/span>/)?.[1];
    const pillKind = liHtml.match(/class="labs-status-pill\s+(proved|open)"/)?.[1];
    const itemFqns = [...liHtml.matchAll(/<code class="decl-fqn">([^<]+)<\/code>/g)].map(m => m[1].trim());
    assert.ok(itemFile && pillKind && itemFqns.length > 0, `Valid labs-decl-item metadata required: ${liHtml}`);
    const fmap = perFileDecls.get(itemFile);
    assert.ok(fmap, `File map loaded for ${itemFile}`);
    for (const fqn of itemFqns) {
      const found = fmap.get(fqn);
      assert.ok(found, `Declaration "${fqn}" MUST exist in its exact cited file ${itemFile}!`);
      if (pillKind === 'proved') {
        assert.ok(found.kind === 'theorem' || found.kind === 'lemma', `"Proved" pill declaration "${fqn}" in ${itemFile} must be theorem/lemma, got ${found.kind}`);
        assert.ok(!impureFqns.has(fqn), `"Proved" pill declaration "${fqn}" must be pure-kernel (not in .axiom-closure-census.json impure)`);
        const shortName = fqn.split('.').pop();
        assert.ok(!flaggedPairs.has(`${itemFile}::${fqn}`) && !flaggedPairs.has(`${itemFile}::${shortName}`),
          `"Proved" pill declaration "${fqn}" in ${itemFile} must not be vacuous, open, conditional, or tautological`);
      }
    }
  }

  const citedDecls = new Set([
    ...[...labsSrc.matchAll(/<code class="decl-fqn">([^<]+)<\/code>/g)].map(m => m[1].trim()),
    ...[...labsSrc.matchAll(/data-lean-decl="([^"]+)"/g)].map(m => m[1].trim()),
    ...[...labsSrc.matchAll(/\b(PhysProof\.[A-Za-z0-9_'.]+)\b/g)].map(m => m[1].trim()),
  ]);
  assert.ok(citedDecls.size >= 25, `Expected >= 25 Lean declaration identifiers in labs/page.js, found ${citedDecls.size}`);

  for (const declId of citedDecls) {
    const found = allCitedFileDecls.get(declId);
    assert.ok(found, `Lean declaration "${declId}" cited in dashboard/src/labs/page.js does NOT exist in cited PhysProof/*.lean files!`);
    assert.ok(
      !/:\s*True\s*:=/.test(found.header) && !/0\s*(?:<=|≤)\s*0/.test(found.header),
      `Lean declaration "${declId}" in ${found.file}:${found.line} has a vacuous/placeholder header: ${found.header}`
    );
  }

  // Verify EVERY [data-lean-decl] pin across spectral-gap.html, chsh.js, and darwinism.js resolves on disk
  const satelliteBackingFiles = [
    'PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean',
    'PhysProof/Analysis/UnboundedOperator/DiagonalMassGap.lean',
    'PhysProof/Physics/Quantum/BellTheorem.lean',
    'PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean',
    'PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean',
    'PhysProof/Foundations/QuantumDarwinism/BroadcastCircuit.lean',
    'PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean',
    'PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean',
    'PhysProof/Validation/CollectiveComputationTest.lean',
  ];
  const satDecls = new Map();
  for (const rel of satelliteBackingFiles) {
    const abs = path.join(rootDir, rel);
    assert.ok(fs.existsSync(abs), `Satellite Lean backing file must exist: ${rel}`);
    for (const [k, v] of scanLeanDeclarationsInFile(abs).entries()) {
      satDecls.set(k, { ...v, file: rel });
    }
  }
  const spectralGapSrc = fs.readFileSync(path.join(rootDir, 'dashboard/src/html/spectral-gap.html'), 'utf8');
  for (const absent of ['compressed_window_pair', 'spectral_support_gap', 'form_margin_certificate']) {
    assert.ok(!spectralGapSrc.includes(absent), `spectral-gap.html contains zero absent "${absent}" pins`);
  }
  const winScene = spectralGapSrc.match(/<section[^>]*id="window-scene"[\s\S]*?<\/section>/);
  assert.ok(winScene && !/data-lean-decl=/.test(winScene[0]), 'spectral-gap.html #window-scene System A/B unformalized plots omit data-lean-decl');
  for (const satRel of [
    'dashboard/src/html/spectral-gap.html',
    'dashboard/src/html/chsh.js',
    'dashboard/src/html/darwinism.js',
  ]) {
    const src = fs.readFileSync(path.join(rootDir, satRel), 'utf8');
    const pins = [...new Set([...src.matchAll(/data-lean-decl="([^"]+)"/g)].map(m => m[1].trim()))];
    assert.ok(pins.length >= 4, `Expected >= 4 [data-lean-decl] pins in ${satRel}, found ${pins.length}`);
    for (const pin of pins) {
      assert.ok(satDecls.has(pin), `[data-lean-decl="${pin}"] in ${satRel} does NOT exist in backing PhysProof/*.lean files!`);
    }
  }

  // Verify PAPERS_JS syncs PP_PAPERS + PP_PILLARS cleanly from SITE_PAGES without drift
  const pCtx = vm.createContext({ PP_PAPERS: [], PP_PILLARS: [] });
  vm.runInContext(PAPERS_JS, pCtx);
  pCtx._syncRegistryPapers();
  const regPapers = SITE_PAGES.filter(p => p.section === 'paper').map(p => p.href);
  const regPillars = SITE_PAGES.filter(p => p.section === 'pillar').map(p => p.href);
  assert.deepEqual(Array.from(pCtx.PP_PAPERS).map(p => p.href), regPapers, 'PP_PAPERS derives from SITE_PAGES');
  assert.deepEqual(Array.from(pCtx.PP_PILLARS).map(p => p.href), regPillars, 'PP_PILLARS derives from SITE_PAGES');

  void renderLabsPage;
  console.log(`PASS [2/8] GET /labs verified: 4 sandboxes, ${citedPaths.size} .lean files & ${citedDecls.size} declarations verified verbatim on disk, zero vacuous claims.`);
}

// ============================================================================
// 3. IP-Keyed Rate Limiter, POST /api/universe-metrics Guard, CORS & Security
// ============================================================================
{
  const kv = createMockKV({});
  const env = { PHYSPROOF: kv, SYNC_KEY: 'test-sync-secret', ALLOWED_ORIGIN: 'https://staging.physproof.org' };

  const validPayload = JSON.stringify({ metrics: { spectral: { gap: 1 } } });
  let hit429 = false;
  for (let i = 0; i < 125; i++) {
    const r = await worker.fetch(new Request('https://physproof.thisness.us/api/universe-metrics', {
      method: 'POST',
      headers: {
        'X-Sync-Key': 'test-sync-secret',
        'Content-Type': 'application/json',
        'CF-Connecting-IP': '203.0.113.10',
        'Origin': 'https://physproof.thisness.us'
      },
      body: validPayload,
    }), env);
    if (r.status === 429) { hit429 = true; break; }
  }
  assert.ok(hit429, 'POST /api/universe-metrics enforces rate limit for client A');

  const clientBRes = await worker.fetch(new Request('https://physproof.thisness.us/api/universe-metrics', {
    method: 'POST',
    headers: {
      'X-Sync-Key': 'test-sync-secret',
      'Content-Type': 'application/json',
      'CF-Connecting-IP': '198.51.100.99',
      'Origin': 'https://physproof-argon.thisness.us'
    },
    body: validPayload,
  }), env);
  assert.equal(clientBRes.status, 200, 'Client B with distinct IP succeeds (200 OK) while Client A is 429-limited');
  assert.equal(clientBRes.headers.get('access-control-allow-origin'), 'https://physproof-argon.thisness.us');
  assert.equal(clientBRes.headers.get('x-content-type-options'), 'nosniff');

  for (const origin of ['https://physproof.thisness.us', 'https://physproof-argon.thisness.us', 'https://staging.physproof.org']) {
    const opt = await worker.fetch(new Request('https://physproof.thisness.us/api/events', {
      method: 'OPTIONS',
      headers: { Origin: origin }
    }), env);
    assert.ok([200, 204].includes(opt.status));
    assert.equal(opt.headers.get('access-control-allow-origin'), origin);
    assert.match(opt.headers.get('access-control-allow-methods') || '', /\bDELETE\b/);
  }
  for (const untrusted of ['https://evil.example.com', 'https://physproof.org']) {
    const untrustedOpt = await worker.fetch(new Request('https://physproof.thisness.us/api/events', {
      method: 'OPTIONS',
      headers: { Origin: untrusted }
    }), env);
    assert.notEqual(untrustedOpt.headers.get('access-control-allow-origin'), untrusted, `${untrusted} is not in ALLOWED_ORIGINS`);
  }

  const fontList = fs.readdirSync(path.join(rootDir, 'dashboard/src/fonts')).filter(f => f.endsWith('.woff2'));
  if (fontList.length > 0) {
    const fontRes = await worker.fetch(new Request('https://physproof.thisness.us/fonts/' + fontList[0], {
      headers: { Origin: 'https://physproof.thisness.us' }
    }), env);
    assert.equal(fontRes.status, 200);
    assert.equal(fontRes.headers.get('x-content-type-options'), 'nosniff');
    assert.equal(fontRes.headers.get('access-control-allow-origin'), 'https://physproof.thisness.us');
  }

  console.log('PASS [3/8] IP-keyed rate limiter isolation, universe-metrics guard, CORS DELETE + multi-origin, font nosniff.');
}

// ============================================================================
// 4. ETag Memoization / KV Metadata 304 Fast-Path, ?lite=1 & Search LRU
// ============================================================================
{
  const bigHeartbeats = JSON.stringify({ entries: [{ session: 999, title: 'HB', body_md: 'x'.repeat(20000) }] });
  const bigDeclIndex = JSON.stringify({ decls: { 'PhysProof.foo': { file: 'PhysProof/Foo.lean', line: 1 } } });
  const sessionsBlob = JSON.stringify([{ id: '999', goal: 'Test', markdown: 'y'.repeat(50000) }]);

  const kv = createMockKV({
    'last-sync': '2026-11-11T15:00:00Z',
    'heartbeats': bigHeartbeats,
    'decl-index': bigDeclIndex,
    'sessions': sessionsBlob,
    'sync-meta': JSON.stringify({ session_count: 1, sessions_sig: '1:999:50000', nonce: 'abc123' }),
    'current-state': JSON.stringify({ sorry_db: { stats: { done: 10, total: 2 } } }),
    'search-index-meta': JSON.stringify({ build: 'v-test-1', shards: 1, count: 1, bytes: 180 }),
    'search-index-part-v-test-1-0': JSON.stringify([
      { file: 'PhysProof/Targets/YangMillsMassGap.lean', name: 'Yang Mills Mass Gap', type: 'source', text: 'Positive spectral gap above vacuum', lineStart: 1, lineEnd: 10 }
    ]),
  });
  const env = { PHYSPROOF: kv };

  const hb200 = await worker.fetch(new Request('https://physproof.thisness.us/api/heartbeats'), env);
  assert.equal(hb200.status, 200);
  const hbEtag = hb200.headers.get('etag');
  assert.ok(hbEtag);
  const readsBefore304 = (kv.counts.get['heartbeats'] || 0) + (kv.counts.getWithMetadata['heartbeats'] || 0);

  const hb304 = await worker.fetch(new Request('https://physproof.thisness.us/api/heartbeats', {
    headers: { 'If-None-Match': hbEtag }
  }), env);
  assert.equal(hb304.status, 304);
  const readsAfter304 = (kv.counts.get['heartbeats'] || 0) + (kv.counts.getWithMetadata['heartbeats'] || 0);
  assert.equal(readsAfter304, readsBefore304, 'Isolate ETag memo serves /api/heartbeats 304 with zero KV blob reads');

  // Verify 60_000 ms (60 s) max-age bound evicts _routeEtagMemo so KV eventual consistency cannot pin stale tags
  const origDateNow = Date.now;
  try {
    const futureNow = origDateNow() + 61_000;
    Date.now = () => futureNow;
    const hbExpired = await worker.fetch(new Request('https://physproof.thisness.us/api/heartbeats', {
      headers: { 'If-None-Match': hbEtag }
    }), env);
    assert.equal(hbExpired.status, 304);
    const readsAfterExpiry = (kv.counts.get['heartbeats'] || 0) + (kv.counts.getWithMetadata['heartbeats'] || 0);
    assert.equal(readsAfterExpiry, readsAfter304 + 1, 'After 60 s max-age, _routeEtagMemo expires and revalidates against KV');
  } finally {
    Date.now = origDateNow;
  }

  const kvCold = createMockKV(
    { 'last-sync': '2026-11-11T16:00:00Z', 'decl-index': bigDeclIndex },
    { 'decl-index': { etag: '"preset-decl-etag"' } }
  );
  const decl304 = await worker.fetch(new Request('https://physproof.thisness.us/api/decl-index', {
    headers: { 'If-None-Match': '"preset-decl-etag"' }
  }), { PHYSPROOF: kvCold });
  assert.equal(decl304.status, 304, 'KV metadata etag serves /api/decl-index 304 directly');
  assert.equal(kvCold.counts.get['decl-index'] || 0, 0, 'Zero raw get("decl-index") calls on metadata ETag match');

  const sessionsReadsBefore = kv.counts.get['sessions'] || 0;
  const liteRes = await worker.fetch(new Request('https://physproof.thisness.us/api/state?lite=1'), env);
  assert.equal(liteRes.status, 200);
  const liteBody = await liteRes.json();
  assert.equal(liteBody.sessionCount, 1);
  assert.equal(liteBody.sessionsSig, '1:999:50000');
  assert.equal(kv.counts.get['sessions'] || 0, sessionsReadsBefore, 'GET /api/state?lite=1 skips reading sessions KV blob via sync-meta');

  const searchRes = await worker.fetch(new Request('https://physproof.thisness.us/api/search?q=spectral+gap'), env);
  assert.equal(searchRes.status, 200);
  const searchJson = await searchRes.json();
  assert.equal(searchJson.results.length, 1);
  const cachedEntry = globalThis.__ppSearchIndexCache?.lru?.get('v-test-1');
  assert.equal(globalThis.__ppSearchIndexCache?.maxBytes, 32 * 1024 * 1024, 'Search LRU enforces 32 MB ceiling');
  assert.ok(cachedEntry && cachedEntry.chunks[0]._lcTitle === 'yang mills mass gap' && cachedEntry.chunks[0]._lcText.includes('positive spectral gap'),
    'Search index cache precomputes lowercase _lc* fields once on load');

  console.log('PASS [4/8] ETag isolate/KV-metadata 304 fast-path, ?lite=1 zero-sessions-parse, and search _lc* precomputation.');
}

// ============================================================================
// 5. PhysProof-Argon 3D WebGL2 Defects & Accessible Fallback
// ============================================================================
{
  const gl3dSrc = fs.readFileSync(path.join(rootDir, 'dashboard/src/argon/gl3d.js'), 'utf8');
  const argonAppSrc = fs.readFileSync(path.join(rootDir, 'dashboard/src/argon/app.js'), 'utf8');

  assert.ok(gl3dSrc.includes('preserveDrawingBuffer: false'), 'gl3d.js sets preserveDrawingBuffer: false');
  assert.ok(gl3dSrc.includes('instancesDirty') && gl3dSrc.includes('markInstancesDirty'), 'gl3d.js gates instance packing/uploads on instancesDirty');
  assert.ok(gl3dSrc.includes('uniform int uAlphaPass') && gl3dSrc.includes('gl.depthMask(false)'),
    'gl3d.js splits opaque Pass 3a (depthMask true) and translucent Pass 3b (depthMask false)');
  assert.ok(!gl3dSrc.includes("throw new Error('WebGL2 unavailable')"), 'gl3d.js no longer throws uncaught WebGL2 error');
  assert.ok(!argonAppSrc.includes("fetch('/api/events?limit=80'"), 'argon/app.js eliminates duplicate /api/events?limit=80 poll');

  const argonShell = getArgonShellHtml('/argon/argon.test.js');
  assert.ok(argonShell.includes('class="pp-scale-switcher"'), 'argon/shell.js renders unified Observatory Scale Switcher');
  assert.ok(argonShell.includes("Newsreader") && argonShell.includes("Source Sans 3"), 'argon/shell.js aligns Observatory typography');

  const fakeContainer = {
    hidden: true,
    innerHTML: '',
    querySelector() { return null; },
    querySelectorAll() { return []; }
  };
  renderArgonFallback(fakeContainer, {
    stateData: {
      sorry_db: {
        nodes: [
          { id: 'yang_mills_gap', file: 'PhysProof/Targets/YangMillsMassGap.lean' },
          { id: 'hasGap', file: 'PhysProof/Foundations/ItFromBit/ItFromBit.lean' },
        ]
      }
    },
    reason: 'nogl'
  });
  assert.equal(fakeContainer.hidden, false);
  assert.ok(fakeContainer.innerHTML.includes('href="/atlas"') && fakeContainer.innerHTML.includes('href="/results"') && fakeContainer.innerHTML.includes('href="/labs"'),
    'Argon WebGL2 fallback links to /atlas, /results, and /labs');
  assert.ok(fakeContainer.innerHTML.includes('Yang–Mills') && fakeContainer.innerHTML.includes('yang_mills_gap'),
    'Argon WebGL2 fallback groups declarations by domain');

  // Verify Argon fallback truncates kernel-pure percentage to 1 decimal (996/1000 -> 99.6%, never rounded to 100%)
  const fakeAtlasHost = { hidden: true, innerHTML: '', querySelector() { return null; }, querySelectorAll() { return []; } };
  const stat996 = new Uint8Array(1000);
  stat996.fill(9, 0, 996); // STATUS.KERNEL_PURE === 9
  stat996.fill(1, 996, 1000);
  renderArgonFallback(fakeAtlasHost, {
    atlas: {
      R: 1, M: 1, nDecl: 1000,
      regionName: () => 'Yang–Mills',
      moduleFile: () => 'PhysProof/Targets/YangMillsMassGap.lean',
      S: {
        REGN: new Uint8Array(1000),
        KIND: new Uint8Array(1000), // KIND.theorem === 0
        STAT: stat996,
        MREG: new Uint8Array([0]),
        MCNT: new Uint32Array([1000]),
        MOFF: new Uint32Array([0, 1000]),
        DPTH: new Uint8Array(1000),
      }
    },
    reason: 'nogl'
  });
  assert.ok(
    fakeAtlasHost.innerHTML.includes('99.6% of theorems kernel-pure') && !fakeAtlasHost.innerHTML.includes('100% of theorems kernel-pure'),
    'Argon fallback formats 996/1000 as 99.6% (never rounded to 100%)'
  );

  console.log('PASS [5/8] Argon 3D WebGL2 fixes: instancesDirty, 2-pass uAlphaPass depthMask, preserveDrawingBuffer:false, fallback & single poll.');
}

// ============================================================================
// 6. Real Browser E2E: /labs 4 Verified Sandboxes + SPA 3-Tier ARIA Inspector,
//    Residual Whisker SVG, ? Shortcut HUD & .sc-live Cascade/Badge
// ============================================================================
{
  const SYNC_TS = '2026-11-11T10:00:00Z';
  const fixtureState = {
    state: {
      synced_at: SYNC_TS,
      sorry_db: {
        stats: { done: 650, open: 8, permanent: 3, total: 662 },
        sorrys: [],
        nodes: [],
        edges: []
      }
    },
    history: [{ timestamp: SYNC_TS, done: 650, sorry: 8 }],
    sessions: [{ id: '960', goal: 'Test session', timestamp: SYNC_TS, pushed_at: SYNC_TS, markdown: '# Session 960\n\nKernel check.', svg: '' }],
    events: [
      { id: 'ev-1', type: 'session_start', session: 960, timestamp: SYNC_TS, message: 'Started s960' }
    ],
    lastSync: SYNC_TS,
    sessionCount: 1,
    sessionsSig: `${SYNC_TS}#1`
  };

  let liveEvents = [...fixtureState.events];
  const kv = createMockKV({
    'last-sync': SYNC_TS,
    'current-state': JSON.stringify(fixtureState.state),
    'sessions': JSON.stringify(fixtureState.sessions),
    'sync-meta': JSON.stringify({ session_count: 1, sessions_sig: `${SYNC_TS}#1`, nonce: 'n1' }),
    'heartbeats': JSON.stringify({ entries: [] }),
    'session-continuity': JSON.stringify({ schema_version: 1, generated_at: SYNC_TS, source_revision: 'abc1234', sessions: {}, investigations: [], events: [], followups: [], decisions: [], warnings: [] }),
  });

  const server = http.createServer(async (req, res) => {
    try {
      const url = 'http://127.0.0.1' + req.url;
      if (req.url.startsWith('/api/state')) {
        const isLite = req.url.includes('lite=1');
        const lastActivity = liveEvents[liveEvents.length - 1]?.timestamp || SYNC_TS;
        res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
        if (isLite) {
          res.end(JSON.stringify({
            lite: true,
            events: liveEvents,
            lastSync: SYNC_TS,
            lastActivity,
            sessionCount: 1,
            sessionsSig: `${SYNC_TS}#1`
          }));
        } else {
          res.end(JSON.stringify({
            ...fixtureState,
            events: liveEvents,
            lastSync: SYNC_TS,
            lastActivity
          }));
        }
        return;
      }
      const headers = new Headers();
      for (const [k, v] of Object.entries(req.headers)) {
        if (typeof v === 'string') headers.set(k, v);
      }
      const wRes = await worker.fetch(new Request(url, { method: req.method, headers }), { PHYSPROOF: kv });
      const respHeaders = {};
      wRes.headers.forEach((v, k) => { respHeaders[k] = v; });
      res.writeHead(wRes.status, respHeaders);
      const buf = Buffer.from(await wRes.arrayBuffer());
      res.end(buf);
    } catch (err) {
      res.writeHead(500);
      res.end(String(err));
    }
  });

  assert.equal((CLIENT_APP_JS.match(/function renderLighthouse\s*\(/g) || []).length, 0,
    'Dead shadowed function renderLighthouse() removed');
  assert.equal((CLIENT_APP_JS.match(/window\.renderLighthouse\s*=\s*function/g) || []).length, 1,
    'Exactly one active window.renderLighthouse implementation remains');
  assert.equal((CLIENT_APP_JS.match(/window\.triggerCascadeRipple\s*=\s*function/g) || []).length, 1,
    'Duplicate triggerCascadeRipple merged into one canonical culling-safe implementation');
  assert.ok(!CLIENT_APP_JS.includes("!document.querySelector('.sc-live')"),
    'Unreachable legacy !document.querySelector(\'.sc-live\') branch removed from fetchData()');
  assert.ok(CLIENT_APP_JS.includes("var curTab = window._detailTab || 'overview';"),
    'Node Inspector defaults curTab to overview');
  assert.ok(CLIENT_APP_JS.includes('role="tablist"') && CLIENT_APP_JS.includes('aria-controls="detail-tabpanel"'),
    'Node Inspector emits WAI-ARIA tablist + aria-controls semantics');

  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const base = `http://127.0.0.1:${server.address().port}`;

  const puppeteer = resolvePuppeteer();
  const executablePath = puppeteer ? resolveChromeExecutable(puppeteer) : undefined;
  if (!puppeteer || !executablePath) {
    server.close();
    if (!ALLOW_NO_BROWSER) {
      console.error('FAIL [browser-required] [6/8] Headless Chrome / Puppeteer unavailable. Install Chrome/Puppeteer or pass --allow-no-browser explicitly.');
      process.exit(1);
    }
    skippedBrowserGroups++;
    console.log('SKIP [browser] [6/8] Headless Chrome E2E skipped (--allow-no-browser passed).');
  } else {
    const browser = await puppeteer.launch({
      headless: true,
      executablePath,
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader']
    });
    try {
      // --- 6A: Exercise all 4 verified /labs sandboxes in headless Chrome ---
      const labsPage = await browser.newPage();
      const labsErrors = [];
      labsPage.on('pageerror', e => labsErrors.push(e.message));
      await labsPage.setViewport({ width: 1360, height: 900 });
      await labsPage.goto(base + '/labs', { waitUntil: 'domcontentloaded' });

      // Lab 1: Wilson SU(N) Lattice Plaquette
      assert.equal(await labsPage.$eval('#wilson-plaquette', el => el.hidden), false);
      await labsPage.click('[data-wp-preset="centerflip"]');
      assert.equal(await labsPage.$eval('#wp-ro-sp', el => el.textContent), '2.0000', 'Center-flip -I gives plaqAction s_p = 2.0000');
      assert.equal(await labsPage.$eval('#wp-ro-prob', el => el.textContent), '0.0000', 'Center-flip -I gives activationProb = 0.0000');

      // Lab 2: Pauli–Jordan Causal Lightcone via ArrowRight
      await labsPage.focus('#tab-wilson-plaquette');
      await labsPage.keyboard.press('ArrowRight');
      assert.equal(await labsPage.$eval('#pauli-jordan-lightcone', el => el.hidden), false, 'ArrowRight activates #pauli-jordan-lightcone');
      assert.match(await labsPage.$eval('#pj-ro-regime', el => el.textContent), /Spacelike/i, 'Initial separation is Spacelike');
      assert.equal(await labsPage.$eval('#pj-ro-comm', el => el.textContent), '[φ(f), φ(g)]ψ = 0');
      await labsPage.click('[data-pj-preset="timelike"]');
      assert.match(await labsPage.$eval('#pj-ro-regime', el => el.textContent), /Timelike/i, 'Timelike preset updates causal regime');

      // Lab 3: Quantum Darwinism Redundancy Plateau via ArrowRight (cas, ghz2, bell2, synergy)
      await labsPage.focus('#tab-pauli-jordan-lightcone');
      await labsPage.keyboard.press('ArrowRight');
      assert.equal(await labsPage.$eval('#quantum-darwinism', el => el.hidden), false, 'ArrowRight activates #quantum-darwinism');
      assert.match(await labsPage.$eval('#qd-ro-r', el => el.textContent), /^12\b/, 'Classical broadcast at N=12 has redundancy R_delta = 12');
      assert.match(await labsPage.$eval('#qd-ro-gap', el => el.textContent), /Zero discord plateau/i, 'Classical broadcast reports zero discord plateau');

      await labsPage.click('[data-qd-mode="ghz2"]');
      assert.equal(await labsPage.$eval('#qd-n', el => el.disabled), true, 'GHZ N=2 mode locks #qd-n slider to proved N=2');
      assert.match(await labsPage.$eval('#qd-n-out', el => el.textContent), /^2\b.*fixed in Lean/i, 'GHZ N=2 mode displays N=2 (fixed in Lean)');
      assert.match(await labsPage.$eval('#qd-delta-out', el => el.textContent), /^0\.50\b/, 'GHZ N=2 mode locks delta = 0.50');
      assert.match(await labsPage.$eval('#qd-ro-r', el => el.textContent), /^2\b/, 'GHZ N=2 witness has redundancy R_{1/2} = 2');
      assert.equal(await labsPage.$eval('#qd-ro-qceil', el => el.textContent), '8.00', 'GHZ N=2, delta=0.5, L=1.0S gives quantum ceiling 8.00');
      assert.equal(await labsPage.$eval('#qd-ro-cceil', el => el.textContent), '4.00', 'GHZ N=2, delta=0.5, L=1.0S gives classical ceiling 4.00');

      await labsPage.click('[data-qd-mode="bell2"]');
      assert.equal(await labsPage.$eval('#qd-n', el => el.disabled), true, 'Bell N=2 witness locks #qd-n slider to proved N=2');
      assert.match(await labsPage.$eval('#qd-delta-out', el => el.textContent), /^0\.00\b/, 'Bell N=2 witness locks delta = 0.00');
      assert.match(await labsPage.$eval('#qd-cap-out', el => el.textContent), /^0\.50\b/, 'Bell N=2 witness locks L = 0.50 S(rho_S)');
      assert.match(await labsPage.$eval('#qd-ro-r', el => el.textContent), /^2\b/, 'Bell N=2 witness saturates R_0 = 2');
      assert.equal(await labsPage.$eval('#qd-ro-qceil', el => el.textContent), '2.00', 'Bell N=2, delta=0, L=0.5S gives sharp quantum ceiling 2.00');
      assert.equal(await labsPage.$eval('#qd-ro-cceil', el => el.textContent), '1.00', 'Bell N=2, delta=0, L=0.5S exceeds classical ceiling 1.00');

      await labsPage.click('[data-qd-mode="synergy"]');
      assert.equal(await labsPage.$eval('#qd-n', el => el.disabled), false, 'General-N XOR synergy re-enables #qd-n slider');
      assert.match(await labsPage.$eval('#qd-ro-r', el => el.textContent), /^1\b/, 'XOR synergy has redundancy R_delta = 1');

      // Lab 4: 2D Grid Isoperimetry & Entanglement Cut via ArrowRight
      await labsPage.focus('#tab-quantum-darwinism');
      await labsPage.keyboard.press('ArrowRight');
      assert.equal(await labsPage.$eval('#grid-isoperimetry', el => el.hidden), false, 'ArrowRight activates #grid-isoperimetry');
      await labsPage.click('[data-iso-preset="sharp2x2"]');
      assert.equal(
        await labsPage.$eval('#iso-ro-iso', el => el.textContent),
        '4 ≤ 4 (sharp!)',
        'L=2 row {(0,0),(0,1)} hits exact 4 <= 4 equality (isoperimetry_equality_two_by_two)'
      );
      assert.deepEqual(labsErrors, [], 'Zero pageerrors on /labs');
      await labsPage.close();

      // --- 6B: Exercise SPA 3-Tier ARIA Node Inspector, Whisker SVG, ? HUD & .sc-live ---
      const spaPage = await browser.newPage();
      const spaErrors = [];
      spaPage.on('pageerror', e => spaErrors.push(e.message));
      await spaPage.setRequestInterception(true);
      spaPage.on('request', req => {
        const u = new URL(req.url());
        if (u.origin === base || ['data:', 'blob:'].includes(u.protocol)) return req.continue();
        const rt = req.resourceType();
        if (rt === 'script') return req.respond({ status: 200, contentType: 'application/javascript', body: '' });
        if (rt === 'stylesheet') return req.respond({ status: 200, contentType: 'text/css', body: '' });
        return req.abort('blockedbyclient');
      });
      await spaPage.evaluateOnNewDocument(() => {
        localStorage.setItem('physproof.welcome.dismissed.v1', '1');
        localStorage.setItem('physproof_welcome_dismissed', '1');
      });
      await spaPage.setViewport({ width: 1360, height: 900 });
      await spaPage.goto(base + '/', { waitUntil: 'domcontentloaded' });
      await spaPage.waitForFunction(
        () => typeof renderDetail === 'function' && typeof NODES !== 'undefined' && Array.isArray(NODES) && NODES.length > 0 && !!document.getElementById('detail-panel'),
        { timeout: 15000 }
      );

      // Trigger ? Shortcut HUD
      await spaPage.keyboard.press('?');
      assert.equal(
        await spaPage.$eval('#shortcut-hud-modal', el => el.classList.contains('open') || el.style.display === 'flex'),
        true,
        '? opens #shortcut-hud-modal'
      );
      await spaPage.keyboard.press('Escape');
      assert.equal(
        await spaPage.$eval('#shortcut-hud-modal', el => el.classList.contains('open') || el.style.display === 'flex'),
        false,
        'Escape closes #shortcut-hud-modal'
      );

      // Open Node Inspector
      await spaPage.evaluate(() => {
        window._detailTab = undefined;
        const target = NODES.find(n => {
          try {
            const c = buildDetailCtx(n);
            return (c.grounding && c.grounding.length > 0) || (c.bodyExperiments && c.bodyExperiments.length > 0);
          } catch { return false; }
        }) || NODES[0];
        if (target && typeof target.integrity !== 'number') target.integrity = 100;
        selectedNode = target;
        renderDetail();
      });

      const inspectorCheck = await spaPage.evaluate(() => {
        const panel = document.getElementById('detail-panel');
        const activeTab = document.querySelector('#detail-panel .detail-tabs-bar [role="tab"][aria-selected="true"]');
        const masthead = document.querySelector('#detail-panel .detail-pinned-masthead');
        const trustStrip = document.querySelector('#detail-panel .epistemic-trust-strip');
        const tabpanel = document.querySelector('#detail-panel #detail-tabpanel');
        const diagPane = document.querySelector('#detail-panel [data-tab-pane="diagnostics"]');
        return {
          defaultTab: activeTab?.getAttribute('data-tab'),
          hasMasthead: !!masthead,
          trustAxes: trustStrip ? trustStrip.querySelectorAll('.epistemic-pill').length : 0,
          tabpanelRole: tabpanel?.getAttribute('role'),
          hasDiagCollapseInDom: (panel?.innerHTML || '').includes('Diagnostics &amp; metrics') || (panel?.innerHTML || '').includes('Diagnostics & metrics'),
          diagHiddenOnOverview: diagPane?.style.display === 'none',
          lazyStats: window._detailLazyStats
        };
      });
      assert.equal(inspectorCheck.defaultTab, 'overview', 'Node Inspector defaults curTab to overview');
      assert.equal(inspectorCheck.hasMasthead, true, 'Pinned masthead renders above tablist');
      assert.equal(inspectorCheck.trustAxes, 4, '4-axis Epistemic Trust Strip renders [Axioms, Kind, Witness, Review]');
      assert.equal(inspectorCheck.tabpanelRole, 'tabpanel');
      assert.equal(inspectorCheck.hasDiagCollapseInDom, true, 'Diagnostics & metrics collapse stays mounted in #detail-panel DOM on overview');
      assert.equal(inspectorCheck.diagHiddenOnOverview, true, 'Diagnostics tab pane has style="display:none" while overview is active');
      assert.deepEqual(inspectorCheck.lazyStats?.lastEvaluatedGroups, ['context'],
        'Tab group tracker reports overview (context) group on initial open');

      // Switch to 'proofs' tab via keyboard ArrowRight and verify Theory-Bound Interval Strip contract
      await spaPage.evaluate(() => {
        const tab = document.querySelector('#detail-panel #detail-tab-overview');
        if (tab) {
          tab.focus();
          tab.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true, cancelable: true }));
        }
      });
      const proofTabCheck = await spaPage.evaluate(() => ({
        active: document.querySelector('#detail-panel .detail-tabs-bar [role="tab"][aria-selected="true"]')?.getAttribute('data-tab'),
        evaluatedGroups: window._detailLazyStats?.lastEvaluatedGroups,
        finiteWhiskerSvg: typeof renderResidualWhiskerSvg === 'function'
          ? renderResidualWhiskerSvg({ value: 2.70, uncertainty: 0.015, theory_bound: '[0, 2*sqrt(2)]', pass: true })
          : '',
        missingRefWhisker: typeof renderResidualWhiskerSvg === 'function'
          ? renderResidualWhiskerSvg({ value: 2.70, uncertainty: 0.015 })
          : 'UNDEF'
      }));
      assert.equal(proofTabCheck.active, 'proofs', 'Keyboard ArrowRight navigates ARIA tabs to proofs');
      assert.deepEqual(proofTabCheck.evaluatedGroups, ['state'], 'Proofs tab tracks state group');
      assert.ok(
        proofTabCheck.finiteWhiskerSvg.includes('class="emp-whisker-svg emp-bound-strip"'),
        'Finite theory_bound interval renders emp-bound-strip SVG'
      );
      assert.equal(proofTabCheck.missingRefWhisker, '',
        'Missing theory_bound returns empty string cleanly without false "No experimental reference" or z=0.00');

      // Verify .sc-live new-events badge & triggerCascadeRipple wiring on scrolled live view
      await spaPage.goto(base + '/live', { waitUntil: 'domcontentloaded' });
      await spaPage.waitForFunction(
        () => !!document.querySelector('.sc-live') && typeof fetchData === 'function' && typeof appData !== 'undefined' && !!appData,
        { timeout: 15000 }
      );
      liveEvents.push({
        id: 'ev-proved-2',
        type: 'proved',
        target: 'YangMillsMassGap',
        session: 960,
        timestamp: '2026-11-11T10:05:00Z',
        message: 'Proved helper lemma'
      });
      const cascadeAndBadge = await spaPage.evaluate(async () => {
        let cascadedTarget = null;
        const origCascade = window.triggerCascadeRipple;
        window.triggerCascadeRipple = function (t) {
          cascadedTarget = t;
          return origCascade ? origCascade.apply(this, arguments) : undefined;
        };
        Object.defineProperty(window, 'scrollY', { value: 420, configurable: true });
        await fetchData();
        const badge = document.getElementById('new-events-badge');
        return {
          cascadedTarget,
          badgeText: badge ? badge.textContent : '',
          badgeDisplay: badge ? badge.style.display : ''
        };
      });
      assert.equal(cascadeAndBadge.cascadedTarget, 'YangMillsMassGap', '.sc-live proved event fires triggerCascadeRipple');
      assert.match(cascadeAndBadge.badgeText, /1 new event/, '.sc-live updates #new-events-badge when scrolled down');
      assert.deepEqual(spaErrors, [], 'Zero pageerrors on SPA');
      await spaPage.close();
    } finally {
      await browser.close();
      server.close();
    }

    console.log('PASS [6/8] Headless Chrome E2E: /labs 4 verified sandboxes, 3-tier ARIA Node Inspector, lazy tabs, whisker contract, ? HUD & .sc-live.');
  }
}

// ============================================================================
// 7. Epistemic Truthfulness Offline Unit Contracts:
//    - Result pages: real Honesty Prism ONLY (zero D_KL, zero Tactic Cardiogram)
//    - Epistemic X-Ray: missing axioms/kind/review -> "unrecorded" (never Pure|Genuine|Verified)
//    - Residual whisker: missing/null/empty reference or sigma <= 0 -> "No experimental reference"
//    - Nerve panels: loaded snapshot counts vs labeled "Historical s879 import-nerve study (not live graph)"
// ============================================================================
{
  assert.ok(
    CLIENT_APP_JS.includes('The Yang-Mills target (the $1M Clay problem)') && CLIENT_APP_JS.includes('not proved'),
    'Phase 5 subtitle states target is not proved'
  );
  assert.ok(!CLIENT_APP_JS.includes('the \\u20ac1M theorem') && !CLIENT_APP_JS.includes('the \u20ac1M theorem'),
    'Legacy Phase 5 €1M theorem claim removed');
  assert.ok(
    CLIENT_APP_JS.includes("tracked records closed") && CLIENT_APP_JS.includes("var statusIcon = isPhaseFive ? ''"),
    'Phase 5 omits completion checkmark and shows tracked records closed'
  );

  // Link preview / OG stats read proofStats.open & proofStats.permanent
  const kvOg = createMockKV({
    'last-sync': '2026-11-12T00:00:00Z',
    'current-state': JSON.stringify({ sorry_db: { stats: { done: 650, open: 8, permanent: 3, total: 662 } } })
  });
  const ogRoot = await worker.fetch(new Request('https://physproof.thisness.us/'), { PHYSPROOF: kvOg });
  const ogHtml = await ogRoot.text();
  assert.ok(
    ogHtml.includes('650 tracked closures, 8 open, 3 permanent gaps'),
    'SPA OG description reports tracked closures, open, and permanent gaps'
  );
  const ogSvgRes = await worker.fetch(new Request('https://physproof.thisness.us/og-image.svg'), { PHYSPROOF: kvOg });
  const ogSvg = await ogSvgRes.text();
  assert.ok(ogSvg.includes('650 tracked closures, 8 open, 3 permanent gaps'),
    '/og-image.svg matches tracked closures, open, and permanent gaps');

  // Atlas inspect & main: strict kernel-purity + unrecorded fallback + labeled s879 historical nerve study
  const inspectSrc = fs.readFileSync(path.join(rootDir, 'dashboard/src/atlas/ui/inspect.js'), 'utf8');
  assert.ok(
    inspectSrc.includes("pure === th ? '100' : (Math.floor(1000 * pure / th) / 10).toFixed(1)"),
    'atlas/ui/inspect.js prints 100 only when pure === th, otherwise floors to 1 decimal'
  );
  assert.ok(
    inspectSrc.includes("st === STATUS.KERNEL_PURE && trust === TRUST.KERNEL_PURE") &&
    inspectSrc.includes("Axioms: unrecorded") &&
    inspectSrc.includes("Proof kind: unrecorded"),
    'atlas/ui/inspect.js requires both STATUS.KERNEL_PURE & TRUST.KERNEL_PURE and renders unrecorded when absent'
  );

  const atlasMainSrc = fs.readFileSync(path.join(rootDir, 'dashboard/src/atlas/main.js'), 'utf8');
  assert.ok(atlasMainSrc.includes('Frontier — review candidates (feasibility unchecked)'),
    'atlas/main.js carries updated Frontier review candidates label');
  assert.ok(
    atlasMainSrc.includes('Loaded Atlas snapshot') &&
    atlasMainSrc.includes('Historical s879 import-nerve study (not live graph)') &&
    atlasMainSrc.includes('PhysProof.Analysis.Measure.Cylindrical') &&
    atlasMainSrc.includes('PhysProof.Foundations.ConstructorTheory.InformationMedium') &&
    atlasMainSrc.includes('PhysProof.Wheeler.Discreteness') &&
    atlasMainSrc.includes('PhysProof.Linter') &&
    atlasMainSrc.includes('PhysProof.Util.AssertPureKernel') &&
    atlasMainSrc.includes('PhysProof.Foundations.ItFromBit.Brainfuck') &&
    atlasMainSrc.includes('mn === item.mod || mfile === item.file') &&
    !atlasMainSrc.includes('6 hub modules') &&
    !atlasMainSrc.includes('atlas-btn-untwist') &&
    !atlasMainSrc.includes('387 Lean modules') &&
    !atlasMainSrc.includes('3,018'),
    'atlas/main.js matches exact canonical s879 modules (3 roots + 3 pairwise overlaps) and labels s879 nerve study as historical'
  );
  assert.ok(
    CLIENT_APP_JS.includes('Historical s879 capacity snapshot (not live graph)'),
    'client-app.js labels open-road s879 note as a historical snapshot (not live graph)'
  );
  assert.ok(
    !CLIENT_APP_JS.includes('34 downstream') && !CLIENT_APP_JS.includes('axsim-mutation-preview'),
    'client-app.js removes hardcoded "34 downstream" and fake axiom mutation preview'
  );

  // Bundled K(hasGap)<=95 status='specified' & exact note
  const allBundledEntries = Object.values(BUNDLED_DATA).flatMap(d => d.entries || []);
  const kEntry = allBundledEntries.find(b => String(b.name).includes('K(hasGap)'));
  assert.ok(kEntry, 'Found K(hasGap)<=95 entry in BUNDLED_DATA');
  assert.equal(kEntry.status, 'specified');

  // Declarative STATIC_PAGE_ROUTES & /results/:slug truthful Honesty Prism (zero D_KL / zero Tactic Cardiogram)
  assert.ok(Array.isArray(STATIC_PAGE_ROUTES) && STATIC_PAGE_ROUTES.length >= 40,
    `STATIC_PAGE_ROUTES declarative table exported (${STATIC_PAGE_ROUTES.length} routes)`);
  for (const p of ['/chsh', '/darwinism', '/growth', '/explain/spectral-gap', '/labs']) {
    const r = await worker.fetch(new Request('https://physproof.thisness.us' + p), { PHYSPROOF: kvOg });
    assert.equal(r.status, 200, `Declarative static route ${p} returns 200`);
  }
  const cat = JSON.parse(fs.readFileSync(path.join(rootDir, 'dashboard/src/results/catalogue.json'), 'utf8'));
  const firstDecl = cat.results[0].declaration;
  const resSlug = await worker.fetch(new Request('https://physproof.thisness.us/results/' + encodeURIComponent(firstDecl)), { PHYSPROOF: kvOg });
  assert.equal(resSlug.status, 200, '/results/:slug returns 200 OK');
  const resSlugHtml = await resSlug.text();
  for (const token of ['id="honesty-prism"', 'id="result-xray-btn"', 'data-lean-decl=']) {
    assert.ok(resSlugHtml.includes(token), `/results/:slug includes ${token}`);
  }
  for (const removed of ['result-dkl-strip', 'Proof-Friction Divergence', 'tactic-cardiogram', 'Tactic cardiogram', 'ExpositionChannel']) {
    assert.ok(!resSlugHtml.includes(removed), `/results/:slug omits removed fake widget "${removed}"`);
  }

  // Unit-test _isStdLeanAxiom + classifyNodeEpistemicAxes directly in VM
  const xrayMatch = CLIENT_APP_JS.match(/function _isStdLeanAxiom\(ax\)[\s\S]*?function classifyNodeEpistemicAxes\(n\)\s*\{[\s\S]*?\n\}/);
  assert.ok(xrayMatch, 'Located _isStdLeanAxiom + classifyNodeEpistemicAxes in CLIENT_APP_JS');
  const xrayCtx = vm.createContext({ appData: {} });
  vm.runInContext(xrayMatch[0], xrayCtx);

  const unrecAxes = xrayCtx.classifyNodeEpistemicAxes({ id: 'node_missing_meta', status: 'done', sorry: 0 });
  assert.equal(unrecAxes.tcb, 'Axioms: unrecorded', 'Missing axioms renders "Axioms: unrecorded" (never Pure)');
  assert.equal(unrecAxes.kind, 'Proof kind: unrecorded', 'Missing proof_kind renders "Proof kind: unrecorded" (never Genuine)');
  assert.equal(unrecAxes.witness, 'Witness: unrecorded', 'Missing witness renders "Witness: unrecorded"');
  assert.equal(unrecAxes.tension, 'Review: unrecorded', 'Missing review renders "Review: unrecorded" (never Verified)');
  assert.equal(unrecAxes.grade, 'unrecorded');
  const unrecSummary = `${unrecAxes.tcb} | ${unrecAxes.kind} | ${unrecAxes.witness} | ${unrecAxes.tension}`;
  assert.ok(!/Pure|Genuine|Verified/i.test(unrecSummary), `Unrecorded node summary must not claim Pure/Genuine/Verified: ${unrecSummary}`);

  const pureAxes = xrayCtx.classifyNodeEpistemicAxes({
    id: 'node_kernel_pure',
    status: 'done',
    sorry: 0,
    axioms: ['propext', 'Classical.choice'],
    proof_kind: 'genuine',
    review_status: 'Reviewed'
  });
  assert.equal(pureAxes.tcb, 'Kernel-Pure');
  assert.equal(pureAxes.kind, 'genuine');
  assert.equal(pureAxes.tension, 'Reviewed');
  assert.equal(pureAxes.grade, 'genuine');

  const customAxAxes = xrayCtx.classifyNodeEpistemicAxes({
    id: 'node_custom_axiom',
    status: 'done',
    sorry: 0,
    axioms: ['propext', 'osterwalder_schrader_reconstruction_axiom'],
    proof_kind: 'axiom_discharged'
  });
  assert.match(customAxAxes.tcb, /Axiom/);
  assert.equal(customAxAxes.grade, 'axiom');

  // Unit-test _finiteWhiskerNum..renderResidualWhiskerSvg directly in VM + replay ALL 373 rows of data/experiment-benchmark.json
  const whiskerMatch = CLIENT_APP_JS.match(/function _finiteWhiskerNum\(v\)\s*\{[\s\S]*?function renderResidualWhiskerSvg\(e\)\s*\{[\s\S]*?\n\}/);
  assert.ok(whiskerMatch, 'Located _finiteWhiskerNum + renderResidualWhiskerSvg in CLIENT_APP_JS');
  const wCtx = vm.createContext({ esc: s => String(s) });
  vm.runInContext(whiskerMatch[0], wCtx);

  for (const [label, sample] of [
    ['empty object', {}],
    ['missing theory_bound (value+uncertainty only)', { value: 1.25, uncertainty: 0.05 }],
    ['null theory_bound', { value: 1.25, uncertainty: 0.05, theory_bound: null }],
    ['empty theory_bound', { value: 1.25, uncertainty: 0.05, theory_bound: '' }],
    ['prose theory_bound', { value: 1.25, uncertainty: 0.05, theory_bound: 'control measurement — no bound claimed' }],
    ['missing value', { uncertainty: 0.05, theory_bound: '[0, 2]' }],
  ]) {
    const out = wCtx.renderResidualWhiskerSvg(sample);
    assert.equal(out, '', `Whisker (${label}) returns clean empty string '' (zero false "No experimental reference" or z=0.00)`);
  }

  const finBand = wCtx.renderResidualWhiskerSvg({ value: 1.25, uncertainty: 0.05, theory_bound: '[1.0, 1.5]', pass: true });
  assert.ok(finBand.includes('class="emp-whisker-svg emp-bound-strip"') && finBand.includes('[1.0, 1.5]'), `Finite interval strip renders SVG band: ${finBand}`);
  const tsirelsonBand = wCtx.renderResidualWhiskerSvg({ value: 2.70, uncertainty: 0.02, theory_bound: '(2, 2*sqrt(2)]', pass: true });
  assert.ok(tsirelsonBand.includes('class="emp-whisker-svg emp-bound-strip"'), 'Symbolic 2*sqrt(2) interval endpoint parses cleanly');
  const semiInfBand = wCtx.renderResidualWhiskerSvg({ value: 500, uncertainty: 20, theory_bound: '(200, inf)', pass: true });
  assert.ok(semiInfBand.includes('class="emp-whisker-svg emp-bound-strip"'), 'Semi-infinite (200, inf) interval renders SVG strip');

  const benchRaw = JSON.parse(fs.readFileSync(path.join(rootDir, 'data/experiment-benchmark.json'), 'utf8'));
  const benchRows = Array.isArray(benchRaw) ? benchRaw : (benchRaw.experiments || benchRaw.measurements || benchRaw.rows || []);
  assert.ok(benchRows.length >= 373, `Expected >= 373 rows in data/experiment-benchmark.json, got ${benchRows.length}`);
  let renderedStrips = 0, cleanEmptyProse = 0, falseNoRef = 0, fakeZZero = 0;
  for (const row of benchRows) {
    const out = wCtx.renderResidualWhiskerSvg(row);
    if (out.includes('No experimental reference')) falseNoRef++;
    if (out.includes('z=0.00')) fakeZZero++;
    if (out.includes('class="emp-whisker-svg emp-bound-strip"')) renderedStrips++;
    else if (out === '') cleanEmptyProse++;
    else assert.fail(`Unexpected output on benchmark row ${row.name}: ${out}`);
  }
  assert.equal(falseNoRef, 0, '0/373 rows print "No experimental reference"');
  assert.equal(fakeZZero, 0, '0/373 rows print invented z=0.00');
  assert.ok(renderedStrips >= 370, `Expected >= 370 interval strips rendered across ${benchRows.length} rows, got ${renderedStrips}`);
  assert.equal(renderedStrips + cleanEmptyProse, benchRows.length);

  // @layer tokens & 11px Typography Floor across base.js, design-system.js, responsive.js, results/style.js
  assert.ok(FOUNDATION_CSS.includes('@layer tokens, base, components, utilities;') && FOUNDATION_CSS.includes('--pp-font-floor: 0.6875rem'),
    'FOUNDATION_CSS declares @layer order and --pp-font-floor token');
  const fsRe = /(?:^|[;{])\s*font-size\s*:\s*(?<![0-9.])(?:0|[0-9](?:\.[0-9]+)?|10(?:\.[0-9]+)?)px\b/;
  const fnRe = /(?:^|[;{])\s*font\s*:[^;}]*?(?<![0-9.])(?:0|[0-9](?:\.[0-9]+)?|10(?:\.[0-9]+)?)px\b/;
  for (const rel of ['dashboard/src/styles/base.js', 'dashboard/src/styles/design-system.js', 'dashboard/src/styles/responsive.js', 'dashboard/src/results/style.js']) {
    const raw = fs.readFileSync(path.join(rootDir, rel), 'utf8').replace(/\/\*[\s\S]*?\*\//g, m => m.replace(/[^\n]/g, ' '));
    raw.split('\n').forEach((line, idx) => {
      if (/^\s*\/\//.test(line)) return;
      const cleaned = line.replace(/\[style\*=[^\]]+\]/g, '');
      assert.ok(!fsRe.test(cleaned) && !fnRe.test(cleaned), `${rel}:${idx + 1} has no sub-11px declaration`);
    });
  }

  // Verify research-explainers.js documents GridIsoperimetry shard layout while keeping live path valid
  const explainersSrc = fs.readFileSync(path.join(rootDir, 'dashboard/src/html/research-explainers.js'), 'utf8');
  assert.ok(
    explainersSrc.includes('PerturbationStability.lean') && explainersSrc.includes('AbsorptionAndTests.lean'),
    'research-explainers.js annotates GridIsoperimetry shard mapping (Core / PerturbationStability / AbsorptionAndTests)'
  );

  // Authored 80x80 SVG micro-glyph lookup
  const gCtx = vm.createContext({});
  vm.runInContext(GLYPH_LOOKUP_JS, gCtx);
  for (const q of ['YangMillsMassGap', 'BellTheorem CHSH', 'Brainfuck GapDetector', 'Awareness', 'ClusterAreaLaw']) {
    const svg = gCtx.resolveMicroGlyphSvg(q, '');
    assert.ok(svg.includes('viewBox="0 0 80 80"'), `resolveMicroGlyphSvg("${q}") emits 80x80 SVG`);
  }

  console.log('PASS [7/8] Epistemic truthfulness offline unit contracts: Honesty Prism, unrecorded X-Ray, Residual Whisker, s879 nerve labels & >=11px floor.');
}

// ============================================================================
// 8. Multi-Surface Headless Chrome E2E: Epistemic X-Ray, Recorded Event Timeline,
//    Truthful Result Pages, Satellite Equation Pinning & Atlas Nerve / Light-Cone
// ============================================================================
{
  const puppeteer = resolvePuppeteer();
  const executablePath = puppeteer ? resolveChromeExecutable(puppeteer) : undefined;
  if (!puppeteer || !executablePath) {
    if (!ALLOW_NO_BROWSER) {
      console.error('FAIL [browser-required] [8/8] Headless Chrome / Puppeteer unavailable. Install Chrome/Puppeteer or pass --allow-no-browser explicitly.');
      process.exit(1);
    }
    skippedBrowserGroups++;
    console.log('SKIP [browser] [8/8] Multi-surface Headless Chrome E2E skipped (--allow-no-browser passed).');
  } else {
    const SYNC_TS = '2026-11-12T01:00:00Z';
    const atlasFixDir = path.join(rootDir, 'tests/fixtures/atlas');
    const atlasManifestRaw = fs.readFileSync(path.join(atlasFixDir, 'manifest.json'), 'utf8');
    const atlasManifestObj = { ...JSON.parse(atlasManifestRaw), version: 2, commit: '5ff027049786', session: 963 };
    const atlasManifestV2 = JSON.stringify(atlasManifestObj);
    const atlasHash = atlasManifestObj.hash || String((atlasManifestObj.bin || {}).url || '').split('/').pop();
    const atlasBinGz = zlib.gzipSync(fs.readFileSync(path.join(atlasFixDir, `atlas-${atlasHash}.bin`)));
    const atlasD0 = fs.readFileSync(path.join(atlasFixDir, `detail-${atlasHash}-d0.json`), 'utf8');
    const atlasD1 = fs.readFileSync(path.join(atlasFixDir, `detail-${atlasHash}-d1.json`), 'utf8');
    const cat = JSON.parse(fs.readFileSync(path.join(rootDir, 'dashboard/src/results/catalogue.json'), 'utf8'));
    const resultSlug = cat.results[0].declaration;

    const e2eState = {
      state: {
        synced_at: SYNC_TS,
        sorry_db: { stats: { done: 650, open: 8, permanent: 3, total: 662 }, sorrys: [], nodes: [], edges: [] }
      },
      history: [{ timestamp: SYNC_TS, done: 650, sorry: 8 }],
      sessions: [{ id: '962', goal: 'Verification session', timestamp: SYNC_TS, pushed_at: SYNC_TS, markdown: '# Session 962\n\nVerified.', svg: '' }],
      events: [
        { id: 'ev-cg-1', type: 'goal_state', target: 'GapDetectorCorrect', session_id: 962, timestamp: '2026-11-12T00:50:00Z', message: 'prog : Prog ⊢ Halts prog ↔ hasGap' },
        { id: 'ev-cg-2', type: 'pivot', target: 'GapDetectorCorrect', session_id: 962, timestamp: '2026-11-12T00:55:00Z', message: 'Switched fuel induction to bounded step witness' },
        { id: 'ev-cg-3', type: 'proved', target: 'GapDetectorCorrect', session_id: 962, timestamp: '2026-11-12T00:59:00Z', message: 'Closed gap_iff_halt cleanly' }
      ],
      lastSync: SYNC_TS,
      sessionCount: 1,
      sessionsSig: `${SYNC_TS}#1`
    };

    const kv = createMockKV({
      'last-sync': SYNC_TS,
      'current-state': JSON.stringify(e2eState.state),
      'sessions': JSON.stringify(e2eState.sessions),
      'sync-meta': JSON.stringify({ session_count: 1, sessions_sig: `${SYNC_TS}#1`, nonce: 'w4' }),
      'heartbeats': JSON.stringify({ entries: [] }),
      'decl-index': JSON.stringify({ decls: {} }),
      'references': JSON.stringify({}),
      'narratives': JSON.stringify({}),
      'lessons': JSON.stringify([]),
      'unified-validation': JSON.stringify({ rows: [] }),
      'universe-metrics': JSON.stringify({}),
      'roadmap': JSON.stringify({ items: [], phases: [] }),
      'sessions-index': JSON.stringify([]),
      'surface-trust-receipt': JSON.stringify({ verified: true }),
      'contradiction-registry': JSON.stringify({ items: [] }),
      'intelligence': JSON.stringify({
        axiom_stratification: [{ name: 'osterwalder_schrader_reconstruction_axiom', level: 3, dependents: ['YangMillsMassGap'], dependents_total: 1, dependents_source: 'collectAxioms' }],
        axiom_carriers_meta: { generated: SYNC_TS, attached: 1 }
      }),
      'session-continuity': JSON.stringify({ schema_version: 1, generated_at: SYNC_TS, source_revision: 'abc1234', sessions: {}, investigations: [], events: [], followups: [], decisions: [], warnings: [] }),
      'progress-observatory': JSON.stringify({ generated_at: SYNC_TS, methodology: {}, sections: {}, recent_sessions: [] }),
      'atlas:manifest:v2': atlasManifestV2,
      [`atlas:bin:${atlasHash}`]: atlasBinGz,
      [`atlas:detail:${atlasHash}:d0`]: atlasD0,
      [`atlas:detail:${atlasHash}:d1`]: atlasD1,
    });

    const server = http.createServer(async (req, res) => {
      try {
        const url = 'http://127.0.0.1' + req.url;
        if (req.url === '/favicon.ico') {
          res.writeHead(204);
          res.end();
          return;
        }
        if (req.url.startsWith('/api/state')) {
          res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
          res.end(JSON.stringify(e2eState));
          return;
        }
        const headers = new Headers();
        for (const [k, v] of Object.entries(req.headers)) {
          if (typeof v === 'string') headers.set(k, v);
        }
        const wRes = await worker.fetch(new Request(url, { method: req.method, headers }), { PHYSPROOF: kv });
        if (wRes.status === 503) {
          res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
          res.end('{}');
          return;
        }
        const respHeaders = {};
        wRes.headers.forEach((v, k) => { respHeaders[k] = v; });
        res.writeHead(wRes.status, respHeaders);
        const buf = Buffer.from(await wRes.arrayBuffer());
        res.end(buf);
      } catch (err) {
        res.writeHead(500);
        res.end(String(err));
      }
    });

    await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
    const base = `http://127.0.0.1:${server.address().port}`;
    const browser = await puppeteer.launch({
      headless: true,
      executablePath,
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--enable-webgl', '--ignore-gpu-blocklist', '--use-gl=angle', '--use-angle=swiftshader']
    });

    try {
      const page = await browser.newPage();
      const pageErrors = [];
      const consoleErrors = [];
      page.on('pageerror', e => pageErrors.push(`${page.url()}: ${e.message}`));
      page.on('console', msg => {
        if (msg.type() === 'error') {
          const txt = msg.text();
          if (
            !txt.includes('BlockedByClient') &&
            !txt.includes('ERR_BLOCKED_BY_CLIENT') &&
            !txt.includes("Failed to find a valid digest in the 'integrity' attribute for resource 'https://cdn.jsdelivr.net/")
          ) {
            consoleErrors.push(`${page.url()}: ${txt}`);
          }
        }
      });
      await page.setRequestInterception(true);
      page.on('request', req => {
        const u = new URL(req.url());
        if (u.origin === base || ['data:', 'blob:'].includes(u.protocol)) return req.continue();
        const rt = req.resourceType();
        const corsHdr = { 'Access-Control-Allow-Origin': '*' };
        if (rt === 'script') return req.respond({ status: 200, headers: corsHdr, contentType: 'application/javascript', body: '' });
        if (rt === 'stylesheet') return req.respond({ status: 200, headers: corsHdr, contentType: 'text/css', body: '' });
        return req.respond({ status: 204, headers: corsHdr, body: '' });
      });
      await page.evaluateOnNewDocument(() => {
        localStorage.setItem('physproof.welcome.dismissed.v1', '1');
        localStorage.setItem('physproof_welcome_dismissed', '1');
      });

      // 8A: SPA / — Epistemic X-Ray ('x' shortcut + legend + SVG badges) + 80x80 glyphs in Cmd-K & Masthead
      await page.setViewport({ width: 1360, height: 900 });
      await page.goto(base + '/', { waitUntil: 'domcontentloaded' });
      await page.waitForFunction(() => typeof NODES !== 'undefined' && NODES.length > 0 && !!document.getElementById('observatory-xray-btn'), { timeout: 15000 });

      await page.keyboard.press('x');
      const xrayOn = await page.evaluate(() => ({
        bodyClass: document.body.classList.contains('epistemic-xray'),
        stored: sessionStorage.getItem('pp.epistemicXray'),
        btnPressed: document.getElementById('observatory-xray-btn')?.getAttribute('aria-pressed'),
        legendVisible: !!document.getElementById('epistemic-xray-legend') && !document.getElementById('epistemic-xray-legend').hidden,
        svgBadges: document.querySelectorAll('svg .xray-prism-badge').length
      }));
      assert.equal(xrayOn.bodyClass, true, 'x shortcut activates body.epistemic-xray');
      assert.equal(xrayOn.stored, '1', 'sessionStorage persists pp.epistemicXray=1');
      assert.equal(xrayOn.btnPressed, 'true', '#observatory-xray-btn reflects aria-pressed=true');
      assert.equal(xrayOn.legendVisible, true, '#epistemic-xray-legend floats visibly');
      assert.ok(xrayOn.svgBadges > 0, 'SVG milestone nodes render .xray-prism-badge');
      await page.keyboard.press('x');
      assert.equal(await page.evaluate(() => document.body.classList.contains('epistemic-xray')), false, 'Second x toggles Epistemic X-Ray off');

      // Cmd-K & Node Inspector 80x80 micro-glyphs
      const glyphCounts = await page.evaluate(() => {
        selectedNode = NODES[0];
        renderDetail();
        if (typeof openCommandPalette === 'function') openCommandPalette();
        if (typeof renderCommandPaletteResults === 'function') renderCommandPaletteResults('Yang');
        const mastheadGlyph = !!document.querySelector('#detail-panel .detail-masthead-glyph svg[viewBox="0 0 80 80"]');
        const cmdkGlyphs = document.querySelectorAll('.cmdk-glyph svg[viewBox="0 0 80 80"]').length;
        if (typeof closeCommandPalette === 'function') closeCommandPalette();
        return { mastheadGlyph, cmdkGlyphs };
      });
      assert.equal(glyphCounts.mastheadGlyph, true, 'Node Inspector masthead displays 80x80 SVG micro-glyph');
      assert.ok(glyphCounts.cmdkGlyphs > 0, 'Cmd-K hits display 80x80 SVG micro-glyphs');

      // Mobile Snap-Drawer (40vh / 85vh toggle)
      await page.setViewport({ width: 390, height: 844 });
      const snapCheck = await page.evaluate(() => {
        openDrawer();
        const drawer = document.getElementById('detail-drawer');
        const initialSnap = drawer?.getAttribute('data-snap');
        window.toggleDrawerSnap();
        const expandedSnap = drawer?.getAttribute('data-snap');
        const btnPressed = document.getElementById('detail-drawer-snap-btn')?.getAttribute('aria-pressed');
        closeDrawer();
        return { initialSnap, expandedSnap, btnPressed };
      });
      assert.equal(snapCheck.initialSnap, 'half', 'Mobile drawer starts at half (40vh) snap');
      assert.equal(snapCheck.expandedSnap, 'full', 'toggleDrawerSnap switches drawer to full (85vh) snap');
      assert.equal(snapCheck.btnPressed, 'true', '#detail-drawer-snap-btn updates aria-pressed');
      await page.setViewport({ width: 1360, height: 900 });

      // 8B: /live Recorded Event Timeline Scrubber (flat 1D chronological timeline, zero fake cardiogram waveform)
      await page.goto(base + '/live', { waitUntil: 'domcontentloaded' });
      await page.waitForSelector('#live-event-timeline', { timeout: 15000 });
      const liveEv = await page.evaluate(() => {
        window.scrubRecordedEventTimeline(1);
        return {
          readout: document.getElementById('live-event-readout')?.textContent || '',
          hasPolyline: !!document.querySelector('#live-event-timeline polyline'),
          hasLegacyId: !!document.getElementById('live-tactic-cardiogram')
        };
      });
      assert.match(liveEv.readout, /Event 2 \/ 3.*pivot.*s962.*Switched fuel induction/i, '/live Recorded Event Timeline scrubs verbatim recorded event');
      assert.equal(liveEv.hasPolyline, false, '/live Recorded Event Timeline draws flat 1D axis with zero invented waveform polyline');
      assert.equal(liveEv.hasLegacyId, false, '/live removes legacy #live-tactic-cardiogram ID');

      // 8C: /progress, /axiom-simulator & /papers (truthful, zero fake pipeline or hardcoded 34 downstream)
      await page.goto(base + '/progress', { waitUntil: 'domcontentloaded' });
      await page.waitForSelector('.pp-observatory', { timeout: 15000 });
      assert.equal(await page.$('#tao-pipeline-widget'), null, '/progress omits removed Pipeline.lean widget');

      await page.goto(base + '/axiom-simulator', { waitUntil: 'domcontentloaded' });
      await page.waitForFunction(() => document.body.textContent.includes('Axiom'), { timeout: 15000 });
      assert.equal(await page.$('#axsim-mutation-preview'), null, '/axiom-simulator omits removed mutation preview');
      assert.equal(await page.evaluate(() => document.body.textContent.includes('34 downstream')), false, '/axiom-simulator contains zero hardcoded "34 downstream"');

      await page.goto(base + '/papers', { waitUntil: 'domcontentloaded' });
      await page.waitForSelector('.pp-paper-glyph svg[viewBox="0 0 80 80"]', { timeout: 15000 });

      // 8D: /results/:slug — Truthful Honesty Prism, X-Ray & Equation Pinning (zero D_KL, zero Cardiogram)
      await page.goto(base + '/results/' + encodeURIComponent(resultSlug), { waitUntil: 'domcontentloaded' });
      await page.waitForSelector('#honesty-prism', { timeout: 15000 });
      const resCheck = await page.evaluate(() => {
        document.getElementById('result-xray-btn')?.click();
        const xrayActive = document.body.classList.contains('epistemic-xray');
        const declEl = document.querySelector('[data-lean-decl]');
        const declName = declEl?.getAttribute('data-lean-decl') || '';
        if (declEl) declEl.dispatchEvent(new MouseEvent('mouseenter', { bubbles: true }));
        const pinnedCount = declName ? document.querySelectorAll(`[data-lean-decl="${CSS.escape(declName)}"].is-lean-pinned`).length : 0;
        return {
          xrayActive,
          prismText: document.getElementById('honesty-prism')?.textContent || '',
          hasDkl: !!document.querySelector('.result-dkl-strip'),
          hasCardiogram: !!document.getElementById('tactic-cardiogram'),
          pinnedCount
        };
      });
      assert.equal(resCheck.xrayActive, true, '/results/:slug X-Ray button toggles body.epistemic-xray');
      assert.ok(
        resCheck.prismText.includes('Role & domain') &&
        resCheck.prismText.includes('Scope & non-claims') &&
        resCheck.prismText.includes('Status & review') &&
        resCheck.prismText.includes('Source & empirical') &&
        !resCheck.prismText.includes('Axiom list in catalogue JSON: unrecorded'),
        '/results/:slug Honesty Prism displays genuine catalogue fields without universal unrecorded noise'
      );
      assert.equal(resCheck.hasDkl, false, '/results/:slug omits removed .result-dkl-strip');
      assert.equal(resCheck.hasCardiogram, false, '/results/:slug omits removed #tactic-cardiogram');
      assert.ok(resCheck.pinnedCount >= 1, '/results/:slug [data-lean-decl] hover pins matching terms');

      // 8E: Satellite pages — /chsh, /darwinism, /explain/spectral-gap equation pinning & /growth
      for (const satPath of ['/chsh', '/darwinism', '/explain/spectral-gap']) {
        await page.goto(base + satPath, { waitUntil: 'domcontentloaded' });
        const pinned = await page.evaluate(() => {
          const el = document.querySelector('[data-lean-decl]');
          if (!el) return 0;
          const d = el.getAttribute('data-lean-decl');
          el.dispatchEvent(new MouseEvent('mouseover', { bubbles: true }));
          return document.querySelectorAll(`[data-lean-decl="${CSS.escape(d)}"].is-lean-pinned`).length;
        });
        assert.ok(pinned >= 2, `${satPath} bidirectionally pins >=2 matching [data-lean-decl] elements`);
      }

      await page.goto(base + '/growth', { waitUntil: 'domcontentloaded' });
      assert.equal(await page.$('#tao-pipeline-widget'), null, '/growth omits removed Pipeline.lean widget');

      // 8F: /atlas — Epistemic X-Ray HUD (with Axioms: unrecorded) & Snapshot-stamped Nerve Panel
      await page.goto(base + '/atlas', { waitUntil: 'domcontentloaded' });
      await page.waitForFunction(() => {
        const b = document.getElementById('atlas-btn-xray');
        const h = document.getElementById('atlas-xray-hud');
        return !!b && !!h && !!window.__atlas && !!window.__atlas.ready;
      }, { timeout: 15000 });
      await page.evaluate(() => window.__atlas.ready);
      assert.equal(await page.$eval('#atlas-xray-hud', el => el.hidden), false, '/atlas inherits active Epistemic X-Ray state from sessionStorage');
      assert.match(await page.$eval('#atlas-xray-hud', el => el.textContent), /Axioms: unrecorded/, '/atlas X-Ray HUD exposes explicit Axioms: unrecorded bucket');
      await page.click('#atlas-btn-xray');
      assert.equal(await page.$eval('#atlas-xray-hud', el => el.hidden), true, '/atlas X-Ray button toggles #atlas-xray-hud off');
      await page.click('#atlas-btn-xray');
      assert.equal(await page.$eval('#atlas-xray-hud', el => el.hidden), false, '/atlas X-Ray button toggles #atlas-xray-hud back on');

      await page.click('#atlas-btn-nerve');
      const nerveInfo = await page.evaluate(() => {
        const panel = document.getElementById('atlas-nerve-panel');
        const lcBtn = document.getElementById('atlas-btn-lightcone');
        if (lcBtn) lcBtn.click();
        return {
          hidden: panel ? panel.hidden : true,
          text: panel ? panel.textContent : '',
          hasUntwist: !!document.getElementById('atlas-btn-untwist'),
          hasLabsLink: !!panel?.querySelector('a[href="/labs#pauli-jordan-lightcone"]')
        };
      });
      assert.equal(nerveInfo.hidden, false, '/atlas Import Nerve button opens #atlas-nerve-panel');
      assert.equal(nerveInfo.hasUntwist, false, '/atlas Import Nerve panel omits fake Untwist Globally toggle');
      assert.ok(nerveInfo.hasLabsLink, '/atlas Import Nerve panel links to /labs#pauli-jordan-lightcone');
      assert.match(nerveInfo.text, /Loaded Atlas snapshot/i, '/atlas Import Nerve panel reports loaded snapshot counts');
      assert.match(nerveInfo.text, /Historical s879 import-nerve study \(not live graph\)/i, '/atlas Import Nerve panel explicitly labels s879 motif as historical');

      assert.deepEqual(pageErrors, [], `Expected 0 pageerrors across all routes, got: ${pageErrors.join(' | ')}`);
      assert.deepEqual(consoleErrors, [], `Expected 0 console.errors across all routes, got: ${consoleErrors.join(' | ')}`);
      await page.close();
    } finally {
      await browser.close();
      server.close();
    }

    console.log('PASS [8/8] Multi-surface Headless Chrome E2E: /, /live, /progress, /growth, /axiom-simulator, /papers, /results/:slug, /chsh, /darwinism, /explain/spectral-gap & /atlas (0 console/page errors).');
  }
}

if (skippedBrowserGroups > 0) {
  console.log(`\nDASHBOARD TRUTHFULNESS & LABS OFFLINE GROUPS PASSED (${8 - skippedBrowserGroups}/8 executed; ${skippedBrowserGroups} browser group(s) SKIP [browser]).`);
} else {
  console.log('\nALL 8 DASHBOARD TRUTHFULNESS & LABS TEST GROUPS PASSED.');
}
