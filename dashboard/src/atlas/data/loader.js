// Proof Atlas — data loader: manifest → bin → parsed atlas object.
//
// load() resolves to the `atlas` runtime object documented in ../README.md.
// Failure modes are typed so main.js can route them to fallback.js:
//   AtlasDataUnavailable  — manifest is {} / {published:false} / unreachable
//   AtlasFormatError      — bad magic / version / crc (from format.js) → the
//                           "Atlas updated — reload" state
import { parseAtlasBin, makeStringTable, AtlasFormatError, ROUTES, HASH_RE, MANIFEST_SCHEMA, WORLD, NONE_U8, NONE_U16 } from './format.js';

export class AtlasDataUnavailable extends Error {
  constructor(msg, code) { super(msg); this.name = 'AtlasDataUnavailable'; this.code = code || 'unpublished'; }
}
export { AtlasFormatError };

async function fetchJson(url, opts) {
  const r = await fetch(url, opts);
  if (!r.ok) throw new AtlasDataUnavailable('HTTP ' + r.status + ' for ' + url, 'http');
  return r.json();
}

// Reverse CSR from a forward CSR (off: N+1, tgt: E) — counting sort, < 5 ms
// at 40k edges. Targets that fall outside [0,N) are ignored defensively.
export function reverseCSR(off, tgt, N) {
  const cnt = new Uint32Array(N + 1);
  const E = tgt.length;
  for (let j = 0; j < E; j++) { const t = tgt[j]; if (t < N) cnt[t + 1]++; }
  for (let i = 0; i < N; i++) cnt[i + 1] += cnt[i];
  const roff = new Uint32Array(N + 1); roff.set(cnt);
  const fill = new Uint32Array(N); // per-row cursor
  const rtgt = new Uint32Array(E);
  for (let s = 0; s < N; s++) {
    for (let j = off[s]; j < off[s + 1]; j++) {
      const t = tgt[j]; if (t >= N) continue;
      rtgt[roff[t] + fill[t]++] = s;
    }
  }
  return { off: roff, tgt: rtgt };
}

export function validateManifest(m) {
  if (!m || typeof m !== 'object') throw new AtlasDataUnavailable('empty manifest', 'unpublished');
  if (m.published === false) throw new AtlasDataUnavailable('atlas not published', 'unpublished');
  if (m.schema !== MANIFEST_SCHEMA) throw new AtlasFormatError('unexpected manifest schema ' + m.schema, 'schema');
  if (typeof m.hash !== 'string' || !HASH_RE.test(m.hash)) throw new AtlasFormatError('manifest hash missing', 'hash');
  if (!m.bin || typeof m.bin.url !== 'string') throw new AtlasFormatError('manifest bin url missing', 'bin');
  if (!m.counts || typeof m.counts.nodes !== 'number') throw new AtlasFormatError('manifest counts missing', 'counts');
  return m;
}

export function buildAtlas(manifest, buffer, opts) {
  opts = opts || {};
  const parsed = parseAtlasBin(buffer, { skipCrc: !!opts.skipCrc });
  const S = parsed.sections, meta = parsed.meta;
  const N = meta.POLR.count;
  const nDecl = manifest.counts.decls | 0;
  const nStar = manifest.counts.stars | 0;
  const nPlate = manifest.counts.plates | 0;
  if (N !== manifest.counts.nodes) throw new AtlasFormatError('node count mismatch: bin ' + N + ' vs manifest ' + manifest.counts.nodes, 'counts');
  if (nDecl + nStar + nPlate !== N) throw new AtlasFormatError('decl+star+plate != N', 'counts');
  const M = meta.MNAM.count, C = meta.CNAM.count, R = meta.RNAM.count;
  const str = makeStringTable(S);
  const world = Object.assign({}, WORLD, manifest.world || {});
  const R_MAX = world.R_MAX;
  const ring = S.RING;
  const maxDepth = Math.max(0, ring.length - 2);

  const rev = reverseCSR(S.EOFF, S.ETGT, N);
  const srev = reverseCSR(S.SOFF, S.STGT, N);

  const byName = new Map();
  for (let i = 0; i < N; i++) byName.set(str(S.NAME[i]), i);
  const moduleByName = new Map();
  for (let m = 0; m < M; m++) moduleByName.set(str(S.MNAM[m]), m);
  const regionBySlug = new Map();
  for (let r = 0; r < R; r++) regionBySlug.set(str(S.RSLG[r]), r);

  const TWO_PI = Math.PI * 2;
  function polar(i) { return [S.POLR[2 * i] / 65535 * R_MAX, S.POLR[2 * i + 1] / 65535 * TWO_PI]; }
  function sunXY(i) { const p = polar(i); return [p[0] * Math.cos(p[1]), p[0] * Math.sin(p[1])]; }
  // Fixed pure function of (r, theta) — the GPU holds both layouts in one texture.
  // strata x: seam at 12 o'clock (theta = -pi/2) — must match gl/textures.js, gl/rings.js, labels.js
  function strataX(th) { return ((((th + Math.PI / 2) % TWO_PI) + TWO_PI) % TWO_PI / TWO_PI - 0.5) * 2 * R_MAX; }
  function strataXY(i) { const p = polar(i); return [strataX(p[1]), -p[0]]; }
  function modulePolar(m) { return [S.MPOS[2 * m] / 65535 * R_MAX, S.MPOS[2 * m + 1] / 65535 * TWO_PI]; }

  const detailCache = new Map();
  const detailByRegion = new Map();
  for (const d of (manifest.detail || [])) detailByRegion.set(d.region, d);
  async function detail(regionIdx) {
    if (regionIdx === NONE_U8 || regionIdx === undefined || regionIdx === null) return { nodes: {}, modules: {} };
    if (detailCache.has(regionIdx)) return detailCache.get(regionIdx);
    const d = detailByRegion.get(regionIdx);
    const url = d && d.url ? d.url : ROUTES.detail(manifest.hash, 'd' + regionIdx);
    // hash-checked: the shard URL must carry the manifest hash
    if (url.indexOf(manifest.hash) < 0) throw new AtlasFormatError('detail shard hash mismatch', 'hash');
    const p = (opts.fetchDetail ? opts.fetchDetail(url) : fetchJson(url)).then((j) => (j && typeof j === 'object') ? j : { nodes: {}, modules: {} });
    detailCache.set(regionIdx, p);
    p.catch(() => detailCache.delete(regionIdx));
    return p;
  }

  return {
    manifest, hash: manifest.hash, N, nDecl, nStar, nPlate, M, C, R, maxDepth,
    S, meta, str,
    // The empirical layer (s888): four OPTIONAL PATL node sections (EMPR/EMPQ/EMPP/EMPX) plus
    // manifest.validation. hasEmpirical is the ONE hiding predicate every surface that draws or
    // narrates the layer reads (lens, legend group, margin row, note, guide copy, menu entry, Book
    // ledger, stat line); a bin or manifest built before s888 turns the whole layer off, never half.
    validation: (manifest.validation && typeof manifest.validation === 'object') ? manifest.validation : null,
    hasEmpirical: !!(S.EMPR && S.EMPQ && S.EMPP && S.EMPX && manifest.validation && typeof manifest.validation === 'object'),
    name: (i) => str(S.NAME[i]),
    rev, srev, byName, moduleByName, regionBySlug,
    moduleName: (m) => str(S.MNAM[m]),
    moduleFile: (m) => str(S.MFIL[m]),
    regionName: (r) => (r === NONE_U8 || r >= R) ? 'Mathematical Bedrock' : str(S.RNAM[r]),
    regionSlug: (r) => (r === NONE_U8 || r >= R) ? 'bedrock' : str(S.RSLG[r]),
    regionGloss: (r) => (r === NONE_U8 || r >= R) ? 'Mathlib and Lean core: the mathematics the project takes as given' : str(S.RGLS[r]),
    clusterName: (c) => (c === NONE_U16 || c >= C) ? '' : str(S.CNAM[c]),
    polar, sunXY, strataXY, modulePolar,
    detail,
    world, ring,
    isDecl: (i) => i >= 0 && i < nDecl,
    isStar: (i) => i >= nDecl && i < nDecl + nStar,
    isPlate: (i) => i >= nDecl + nStar && i < N,
    // Convenience for the inspect panel: how many nodes rest on / are rested on.
    outDeg: (i) => S.EOFF[i + 1] - S.EOFF[i],
    inDeg: (i) => rev.off[i + 1] - rev.off[i],
    starDeg: (i) => S.SOFF[i + 1] - S.SOFF[i],
    citers: (i) => srev.off[i + 1] - srev.off[i],
  };
}

// Load-path attribution: every stage stamps performance.mark()s so the boot
// waterfall can be read from debug.stats().load instead of guessed. mark() is
// a no-op where the Performance API is missing (tests, workers).
export const mark = (n) => { try { performance.mark(n); } catch (e) { /* absent API */ } };

// load({fetchManifest, fetchBin, fetchDetail}) — injectable for tests.
export async function load(opts) {
  opts = opts || {};
  let manifest;
  mark('atlas:manifest:start');
  try {
    // Default cache mode, deliberately: (1) it lets the <link rel=preload>
    // the Worker injects be REUSED (a cache-mode mismatch silently double-
    // fetches); (2) worst-case staleness is the API's max-age=300, and the
    // deploy keeps superseded bin/detail blobs alive for 180 days, so a
    // ≤5-minute-old manifest still resolves; (3) a genuinely torn read hits
    // the AtlasFormatError → "reload to fetch the matching client" path.
    manifest = opts.fetchManifest ? await opts.fetchManifest() : await fetchJson(ROUTES.manifest);
  } catch (e) {
    if (e instanceof AtlasDataUnavailable || e instanceof AtlasFormatError) throw e;
    throw new AtlasDataUnavailable('manifest fetch failed: ' + (e && e.message), 'network');
  }
  mark('atlas:manifest:end');
  validateManifest(manifest);
  let buffer;
  mark('atlas:bin:start');
  try {
    if (opts.fetchBin) buffer = await opts.fetchBin(manifest.bin.url, manifest);
    else {
      const r = await fetch(manifest.bin.url);
      if (!r.ok) throw new AtlasDataUnavailable('HTTP ' + r.status + ' for bin', 'http');
      buffer = await r.arrayBuffer();
    }
  } catch (e) {
    if (e instanceof AtlasDataUnavailable) throw e;
    throw new AtlasDataUnavailable('bin fetch failed: ' + (e && e.message), 'network');
  }
  mark('atlas:bin:end');
  mark('atlas:parse:start');
  const atlas = buildAtlas(manifest, buffer, opts);
  mark('atlas:parse:end');
  return atlas;
}
