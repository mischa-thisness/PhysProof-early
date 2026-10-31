// Proof Atlas — binary contract ("PATL" v1/v2) and shared enums.
//
// THIS FILE IS THE CONTRACT between scripts/build-proof-atlas.py (producer,
// via scripts/atlas_format.py which mirrors these tables) and the browser
// client. Change it only together with the Python mirror and bump VERSION;
// tests/atlas-format-roundtrip.mjs asserts the two mirrors are identical.
//
// Container layout (little-endian):
//   0   'PATL'            4 bytes magic
//   4   u16 version       (1 or 2)
//   6   u16 headerLen     (=16)
//   8   u32 sectionCount
//   12  u32 reserved      (0)
//   16  table             sectionCount × 24 bytes:
//         tag char[4] | dtype u8 | cols u8 | encoding u16 | count u32 | byteOffset u32 | byteLength u32 | crc32 u32
//   ... sections, each 8-byte aligned, at their byteOffset (absolute).
// v1 requires encoding=0 (raw). v2 also accepts 1 (row byte planes): with
// n rows of width dtypeSize*cols bytes, encoded[j*n+i] = logical[i*width+j].
// The CRC always covers logical bytes, after reversing the byte permutation.
// No numeric values, including floating-point bits, change in this encoding.
//
// A reader must tolerate unknown tags (skip) and missing optional tags — the
// EMP* sections (s888) are the first optional ones; parseAtlasBin stores them
// when present and nothing reads them unless manifest.validation is present too.
// dtype codes: 0 u8, 1 u16, 2 u32, 3 f32, 4 i16.

export const MAGIC = 'PATL';
export const VERSION = 2;
export const SUPPORTED_VERSIONS = [1, 2];
export const ENCODING = { RAW: 0, ROW_BYTE_PLANE: 1 };
export const ROW_BYTE_PLANE_SECTIONS = ['BRTH', 'CLUS', 'EOFF', 'ETGT', 'FANI', 'FANO', 'LINE', 'LOC', 'MCNT', 'MEOF', 'METG', 'MEWT', 'MFIL', 'MNAM', 'MODL', 'MOFF', 'MPOS', 'NAME', 'POLR', 'PROV', 'SOFF', 'STGT', 'STRO'];
export const HEADER_LEN = 16;
export const TABLE_ROW = 24;

export const DTYPE = { u8: 0, u16: 1, u32: 2, f32: 3, i16: 4 };
const DTYPE_CTOR = [Uint8Array, Uint16Array, Uint32Array, Float32Array, Int16Array];
const DTYPE_SIZE = [1, 2, 4, 4, 2];

// Section catalogue: tag -> [dtype, cols, required, group, meaning]
// group: node (count = N nodes), edge, star, module (count = M), cluster,
// region, ring, string, misc.
export const SECTIONS = {
  // ---- per node (N = decls + stars + plates; decls first, then stars, then plates)
  POLR: ['u16', 2, true,  'node',   'polar position: r/R_MAX*65535, theta/(2pi)*65535'],
  DPTH: ['u8',  1, true,  'node',   'dependency depth above bedrock (255 = n/a)'],
  HGHT: ['u8',  1, true,  'node',   'height (longest path to a leaf) (255 = n/a)'],
  REGN: ['u8',  1, true,  'node',   'region index (255 = bedrock)'],
  CLUS: ['u16', 1, true,  'node',   'cluster index (65535 = none)'],
  MODL: ['u16', 1, true,  'node',   'module index (65535 = none)'],
  KIND: ['u8',  1, true,  'node',   'KIND enum'],
  STAT: ['u8',  1, true,  'node',   'STATUS enum'],
  TRST: ['u8',  1, true,  'node',   'TRUST enum'],
  FLAG: ['u8',  1, true,  'node',   'FLAG bits'],
  LOC:  ['u16', 1, true,  'node',   'source lines spanned by the declaration'],
  FANI: ['u16', 1, true,  'node',   'internal fan-in (decls) / citing decls (stars, plates)'],
  FANO: ['u16', 1, true,  'node',   'internal fan-out'],
  BRTH: ['u16', 1, true,  'node',   'birth session (file first commit; 0 = unknown)'],
  PROV: ['u16', 1, true,  'node',   'session the sorry was closed (0 = none)'],
  LINE: ['u16', 1, true,  'node',   '1-based keyword line (0 = n/a)'],
  NAME: ['u32', 1, true,  'node',   'string index of full name'],
  // ---- the empirical layer (s888) — OPTIONAL: absent on an atlas built without
  // data/experiment-benchmark.json; a client must hide the layer, never throw.
  EMPR: ['u8',  1, false, 'node',   'EMP_ROLE enum: how the statement touches the world (0 = none)'],
  EMPQ: ['u8',  1, false, 'node',   'bits 0-3 EMP_KLASS of the primary claim; 16 CONTAINED, 32 NEGATED, 64 OWN_MISS, 128 MUTANT'],
  EMPP: ['u8',  1, false, 'node',   'bead position of the datum along its declared band: 0 below lo, 1..253 inside, 254 above hi, 255 n/a'],
  EMPX: ['u8',  1, false, 'node',   'honesty bits: OPEN_HIGH OPEN_LOW APPROX_ENDPOINT EDGE_FROM_DATA VIA_INSTANCE DEFINITIONAL DERIVED_LOCK_IN_FILE ALSO_NEGATED'],
  // ---- internal dependency edges (CSR over nodes; only decl rows non-empty)
  EOFF: ['u32', 1, true,  'edge',   'CSR row offsets, length N+1'],
  ETGT: ['u16', 1, true,  'edge',   'CSR targets (node index), sorted within row'],
  // ---- bedrock edges (decl -> star or plate node)
  SOFF: ['u32', 1, true,  'star',   'CSR row offsets, length N+1'],
  STGT: ['u16', 1, true,  'star',   'CSR targets (node index >= nDecl)'],
  // ---- modules (M); decl node indices are contiguous per module: [MOFF[m], MOFF[m+1])
  MNAM: ['u32', 1, true,  'module', 'string index of dotted module name'],
  MFIL: ['u32', 1, true,  'module', 'string index of repo-relative file path'],
  MREG: ['u8',  1, true,  'module', 'region index'],
  MCLU: ['u16', 1, true,  'module', 'cluster index'],
  MPOS: ['u16', 2, true,  'module', 'polar centroid, same quantisation as POLR'],
  MCNT: ['u16', 1, true,  'module', 'declaration count'],
  MTIR: ['u8',  1, true,  'module', 'kernel trust tier: 0 pure,1 compiler-transitive,2 compiler-direct,255 unknown'],
  MPHS: ['u8',  1, true,  'module', 'dashboard phase 0-11 (255 = none)'],
  MBRT: ['u16', 1, true,  'module', 'first-commit session'],
  MLST: ['u16', 1, true,  'module', 'newest-commit session'],
  MOFF: ['u32', 1, true,  'module', 'decl node index range offsets, length M+1'],
  MEOF: ['u32', 1, true,  'module', 'module-edge CSR offsets, length M+1'],
  METG: ['u16', 1, true,  'module', 'module-edge targets (module index)'],
  MEWT: ['u16', 1, true,  'module', 'module-edge weights (decl edges aggregated)'],
  // ---- clusters (C); modules contiguous per cluster: [COFF[c], COFF[c+1])
  CNAM: ['u32', 1, true,  'cluster', 'string index of cluster id'],
  CREG: ['u8',  1, true,  'cluster', 'region index'],
  CANG: ['f32', 2, true,  'cluster', 'angular sector [start,end) radians'],
  CCNT: ['u16', 1, true,  'cluster', 'declaration count'],
  COFF: ['u16', 1, true,  'cluster', 'module index range offsets, length C+1'],
  // ---- regions (R = continents); clusters contiguous per region: [ROFF[r], ROFF[r+1])
  RNAM: ['u32', 1, true,  'region', 'string index of display name'],
  RSLG: ['u32', 1, true,  'region', 'string index of slug'],
  RGLS: ['u32', 1, true,  'region', 'string index of one-line gloss'],
  RANG: ['f32', 2, true,  'region', 'angular sector [start,end) radians'],
  RCNT: ['u16', 1, true,  'region', 'declaration count'],
  ROFF: ['u16', 1, true,  'region', 'cluster index range offsets, length R+1'],
  // ---- rings: inner radius of depth ring d (world units); length maxDepth+2
  RING: ['f32', 1, true,  'ring',   'RING[d] = inner radius of depth d; RING[last] = R_MAX'],
  // ---- strings
  STRB: ['u8',  1, true,  'string', 'utf-8 bytes of all strings concatenated'],
  STRO: ['u32', 1, true,  'string', 'string offsets, length S+1'],
};

export const STATUS = {
  AXIOM: 0, SORRY_OPEN: 1, SORRY_PERMANENT: 2, SORRY_TAINTED: 3, VACUOUS: 4,
  AXIOM_DISCHARGED: 5, CONDITIONAL_FORM: 6, CARRIES_AXIOM: 7, COMPILER_TRUSTED: 8,
  KERNEL_PURE: 9, DEF: 10, STRUCTURE: 11, INSTANCE: 12, OPAQUE: 13, OTHER: 14,
  BEDROCK_STAR: 15, BEDROCK_PLATE: 16, UNCENSUSED: 17,
};
export const STATUS_NAMES = Object.keys(STATUS);

export const KIND = {
  theorem: 0, lemma: 1, def: 2, abbrev: 3, structure: 4, class: 5, instance: 6,
  axiom: 7, inductive: 8, opaque: 9, other: 10, star: 11, plate: 12,
};
export const KIND_NAMES = Object.keys(KIND);

export const TRUST = {
  KERNEL_PURE: 0, MATHLIB_DEBT: 1, PHYSICS_STANDARD: 2, PHYSICS_EXTENDED: 3,
  PLACEHOLDER: 4, COMPILER_TRUSTED: 5, SORRY: 6, UNSTRATIFIED: 7, UNCENSUSED: 255,
};

export const FLAG = {
  CONDITIONAL_FORM: 1, AXIOM_DISCHARGED: 2, EXFALSO_VACUOUS: 4, UNUSED_HYP: 8,
  HAS_DOC: 16, HAS_SORRY_RECORD: 32, MILESTONE_FILE: 64, PRIVATE: 128,
};

// The empirical layer (s888): how a statement touches the world. Every value is a
// build-time JOIN of existing artefacts (experiment benchmark, empirical-slack
// report, kernel closures, ilean edges) — nothing authored. Mirror of atlas_format.py.
export const EMP_ROLE = {
  none: 0, measurement: 1, datum_record: 2, prediction: 3, falsifier: 4, negation: 5,
  falsifier_chain: 6, derived: 7, triangle: 8, anchored: 9, covered_axiom: 10,
  mutant_rejected: 11, framework: 12,
};
export const EMP_ROLE_NAMES = Object.keys(EMP_ROLE);
export const EMP_KLASS = {
  unscored: 0, DISCRIMINATING: 1, WEAK: 2, NON_DISCRIMINATING: 3, UNFALSIFIABLE_BY_WIDTH: 4,
  SELF_BANDED_TAUTOLOGY: 5, UNDEFINED_ZERO_WIDTH: 6, NEGATED_CLAIM: 7, HYPOTHESIS_POSITION: 8,
  unparsed: 9,
};
export const EMP_KLASS_NAMES = Object.keys(EMP_KLASS);
export const EMPQ = { KLASS_MASK: 15, CONTAINED: 16, NEGATED: 32, OWN_MISS: 64, MUTANT: 128 };
export const EMPX = {
  OPEN_HIGH: 1, OPEN_LOW: 2, APPROX_ENDPOINT: 4, EDGE_FROM_DATA: 8, VIA_INSTANCE: 16,
  DEFINITIONAL: 32, DERIVED_LOCK_IN_FILE: 64, ALSO_NEGATED: 128,
};

// World geometry (world units). RING is authoritative for radii; these are the
// producer's constants, echoed in the manifest as `world`.
export const WORLD = { R_MAX: 1000, R_CORE: 90, R_PLATES: 100, R_MIN: 110 };
export const NONE_U8 = 255, NONE_U16 = 65535;

// Serving contract.
export const ROUTES = {
  manifest: '/api/atlas/manifest/v2',
  legacyManifest: '/api/atlas/manifest',
  bin: (hash) => '/api/atlas/bin/' + hash,
  detail: (hash, k) => '/api/atlas/detail/' + hash + '/' + k,
};
export const KV_KEYS = {
  manifest: 'atlas:manifest:v2',
  legacyManifest: 'atlas:manifest',
  bin: (hash) => 'atlas:bin:' + hash,
  detail: (hash, k) => 'atlas:detail:' + hash + ':' + k,
};
export const HASH_RE = /^[0-9a-f]{12}$/;
export const MANIFEST_SCHEMA = 'proof-atlas-v1';

// ---------------------------------------------------------------- crc32
let CRC_TABLE = null;
export function crc32(bytes) {
  if (!CRC_TABLE) {
    CRC_TABLE = new Uint32Array(256);
    for (let n = 0; n < 256; n++) {
      let c = n;
      for (let k = 0; k < 8; k++) c = (c & 1) ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);
      CRC_TABLE[n] = c >>> 0;
    }
  }
  let crc = 0xFFFFFFFF;
  for (let i = 0; i < bytes.length; i++) crc = CRC_TABLE[(crc ^ bytes[i]) & 0xFF] ^ (crc >>> 8);
  return (crc ^ 0xFFFFFFFF) >>> 0;
}

export class AtlasFormatError extends Error {
  constructor(msg, code) { super(msg); this.name = 'AtlasFormatError'; this.code = code || 'format'; }
}

// ---------------------------------------------------------------- parser
// Returns { version, sections: {TAG: TypedArray}, meta: {TAG: {dtype, cols, count}} }.
// Throws AtlasFormatError on bad magic / version / bounds / crc.
export function parseAtlasBin(buffer, opts) {
  opts = opts || {};
  if (buffer.byteLength < HEADER_LEN) throw new AtlasFormatError('too short', 'short');
  const dv = new DataView(buffer);
  const magic = String.fromCharCode(dv.getUint8(0), dv.getUint8(1), dv.getUint8(2), dv.getUint8(3));
  if (magic !== MAGIC) throw new AtlasFormatError('bad magic ' + JSON.stringify(magic), 'magic');
  const version = dv.getUint16(4, true);
  if (!SUPPORTED_VERSIONS.includes(version)) throw new AtlasFormatError('unsupported version ' + version, 'version');
  const headerLen = dv.getUint16(6, true);
  const count = dv.getUint32(8, true);
  if (headerLen !== HEADER_LEN || dv.getUint32(12, true) !== 0 || headerLen + count * TABLE_ROW > buffer.byteLength) {
    throw new AtlasFormatError('bad header', 'header');
  }
  // Check every directory row before allocating decoded arrays. Lengths are
  // bounded by the supplied buffer, including for unknown optional tags.
  const rows = [], seen = new Set();
  let previousEnd = headerLen + count * TABLE_ROW;
  const u8all = new Uint8Array(buffer);
  for (let i = 0; i < count; i++) {
    const o = headerLen + i * TABLE_ROW;
    const tag = String.fromCharCode(dv.getUint8(o), dv.getUint8(o + 1), dv.getUint8(o + 2), dv.getUint8(o + 3)).replace(/\0+$/, '');
    if (!tag || /[^\x00-\x7f]/.test(tag) || seen.has(tag)) throw new AtlasFormatError('bad or duplicate section ' + tag, 'tag');
    const dtype = dv.getUint8(o + 4), cols = dv.getUint8(o + 5);
    const encoding = dv.getUint16(o + 6, true);
    const n = dv.getUint32(o + 8, true);
    const off = dv.getUint32(o + 12, true), len = dv.getUint32(o + 16, true);
    const crc = dv.getUint32(o + 20, true);
    if (dtype >= DTYPE_CTOR.length) throw new AtlasFormatError('bad dtype for ' + tag, 'dtype');
    if (encoding !== ENCODING.RAW && (version === 1 || encoding !== ENCODING.ROW_BYTE_PLANE)) throw new AtlasFormatError('unsupported encoding for ' + tag, 'encoding');
    const spec = SECTIONS[tag];
    if (spec && (dtype !== DTYPE[spec[0]] || cols !== spec[1])) throw new AtlasFormatError('section schema mismatch ' + tag, 'schema');
    if (off < previousEnd || off + len > buffer.byteLength) throw new AtlasFormatError('section ' + tag + ' out of bounds/overlapping', 'bounds');
    if (!cols || len !== n * cols * DTYPE_SIZE[dtype]) throw new AtlasFormatError('section ' + tag + ' length mismatch', 'length');
    if (off % 8 !== 0) throw new AtlasFormatError('section ' + tag + ' misaligned', 'align');
    rows.push({ tag, dtype, cols, encoding, n, off, len, crc });
    seen.add(tag);
    previousEnd = off + len;
  }
  for (const tag of Object.keys(SECTIONS)) {
    if (SECTIONS[tag][2] && !seen.has(tag)) throw new AtlasFormatError('missing required section ' + tag, 'missing');
  }
  const sections = {}, meta = {};
  for (const { tag, dtype, cols, encoding, n, off, len, crc } of rows) {
    let bytes = u8all.subarray(off, off + len);
    if (encoding === ENCODING.ROW_BYTE_PLANE) {
      const decoded = new Uint8Array(len), width = DTYPE_SIZE[dtype] * cols;
      for (let j = 0; j < width; j++) {
        for (let i = 0; i < n; i++) decoded[i * width + j] = bytes[j * n + i];
      }
      bytes = decoded;
    }
    if (!opts.skipCrc) {
      const got = crc32(bytes);
      if (got !== crc) throw new AtlasFormatError('section ' + tag + ' crc mismatch', 'crc');
    }
    sections[tag] = new DTYPE_CTOR[dtype](bytes.buffer, bytes.byteOffset, n * cols);
    meta[tag] = { dtype, cols, count: n };
  }
  return { version, sections, meta };
}

// Convenience string accessor over STRB/STRO.
export function makeStringTable(sections) {
  const strb = sections.STRB, stro = sections.STRO;
  const dec = new TextDecoder();
  const cache = new Map();
  return function str(i) {
    if (i === undefined || i === null || i >= stro.length - 1) return '';
    let s = cache.get(i);
    if (s === undefined) {
      s = dec.decode(strb.subarray(stro[i], stro[i + 1]));
      if (cache.size < 20000) cache.set(i, s);
    }
    return s;
  };
}

// Dequantise POLR to (r, theta) in world units / radians.
export function polar(sections, i, rMax) {
  const p = sections.POLR;
  return [p[2 * i] / 65535 * rMax, p[2 * i + 1] / 65535 * Math.PI * 2];
}

// A JSON-serialisable snapshot of the contract, used by the round-trip test to
// assert the Python mirror agrees byte-for-byte.
export function contractSnapshot() {
  const secs = {};
  for (const [tag, v] of Object.entries(SECTIONS)) secs[tag] = { dtype: DTYPE[v[0]], cols: v[1], required: v[2], group: v[3] };
  return { magic: MAGIC, version: VERSION, headerLen: HEADER_LEN, tableRow: TABLE_ROW,
    supportedVersions: SUPPORTED_VERSIONS, encoding: ENCODING, rowBytePlaneSections: ROW_BYTE_PLANE_SECTIONS,
    sections: secs, STATUS, KIND, TRUST, FLAG, EMP_ROLE, EMP_KLASS, EMPQ, EMPX, WORLD, manifestSchema: MANIFEST_SCHEMA,
    manifestPath: ROUTES.manifest, manifestKey: KV_KEYS.manifest };
}
