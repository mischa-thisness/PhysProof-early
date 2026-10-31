#!/usr/bin/env node
// Proof Atlas contract round-trip: (1) the Python mirror (scripts/atlas_format.py)
// and the JS contract (dashboard/src/atlas/data/format.js) must agree exactly;
// (2) a fixture written by Python parses with the JS parser and satisfies the
// structural invariants; (3) rebuilding the fixture is byte-stable (same hash).
// Optional: pass a directory (e.g. .proof-atlas) to validate a real artefact.
//
//   node tests/atlas-format-roundtrip.mjs            # fixture only
//   node tests/atlas-format-roundtrip.mjs .proof-atlas
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { readFileSync, readdirSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseAtlasBin, contractSnapshot, makeStringTable, SECTIONS, STATUS, KIND, EMP_ROLE, crc32, ROW_BYTE_PLANE_SECTIONS, AtlasFormatError } from '../dashboard/src/atlas/data/format.js';
// Fixture directories are removed on exit, pass or fail, so `make test` does
// not leave them behind in the temp directory.
const scratchDirs = [];
const scratch = prefix => { const dir = mkdtempSync(join(tmpdir(), prefix)); scratchDirs.push(dir); return dir; };
process.on('exit', () => { for (const dir of scratchDirs) rmSync(dir, { recursive: true, force: true }); });

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
let fails = 0;
const ok = (c, m) => { if (c) console.log('  ok   ' + m); else { fails++; console.log('  FAIL ' + m); } };

// 1. mirror equality
const py = JSON.parse(execFileSync('python3', [join(ROOT, 'scripts/atlas_format.py'), '--snapshot'], { encoding: 'utf8' }));
const js = contractSnapshot();
const canon = (o) => JSON.stringify(o, Object.keys(flatten(o)).sort());
function flatten(o, p = '', out = {}) { for (const k of Object.keys(o)) { const v = o[k]; if (v && typeof v === 'object') flatten(v, p + k + '.', out); else out[p + k] = v; } return out; }
const fp = flatten(py), fj = flatten(js);
const keys = new Set([...Object.keys(fp), ...Object.keys(fj)]);
let diffs = 0;
for (const k of keys) if (fp[k] !== fj[k]) { diffs++; if (diffs < 15) console.log('  mirror diff ' + k + ': py=' + fp[k] + ' js=' + fj[k]); }
ok(diffs === 0, 'contract mirrors agree (' + keys.size + ' fields)');

// 2. fixture round trip
function validate(dir, label) {
  const manifest = JSON.parse(readFileSync(join(dir, 'manifest.json'), 'utf8'));
  const binFile = readdirSync(dir).find(f => f === 'atlas-' + manifest.hash + '.bin');
  ok(!!binFile, label + ': bin for manifest hash present');
  if (!binFile) return;
  const buf = readFileSync(join(dir, binFile));
  const ab = buf.buffer.slice(buf.byteOffset, buf.byteOffset + buf.byteLength);
  let parsed;
  try { parsed = parseAtlasBin(ab); ok(true, label + ': parses (crc ok)'); } catch (e) { ok(false, label + ': parse threw ' + e.message); return; }
  const S = parsed.sections, m = parsed.meta;
  const N = m.POLR.count, nDecl = manifest.counts.decls;
  ok(N === manifest.counts.nodes, label + ': N=' + N + ' matches manifest');
  // optional node sections (the s888 EMP* layer) may be absent; when present they carry N rows like the rest
  for (const [tag, spec] of Object.entries(SECTIONS)) if (spec[3] === 'node' && (spec[2] || m[tag])) ok(m[tag] && m[tag].count === N, label + ': ' + tag + ' has N rows');
  ok(m.EOFF.count === N + 1 && m.SOFF.count === N + 1, label + ': CSR offsets length N+1');
  let mono = true; for (let i = 0; i < N; i++) if (S.EOFF[i + 1] < S.EOFF[i]) mono = false; ok(mono, label + ': EOFF monotone');
  ok(S.EOFF[N] === m.ETGT.count && S.SOFF[N] === m.STGT.count, label + ': CSR totals match target counts');
  let selfLoop = 0, badTgt = 0, unsorted = 0, starBad = 0;
  for (let i = 0; i < N; i++) {
    for (let j = S.EOFF[i]; j < S.EOFF[i + 1]; j++) {
      const t = S.ETGT[j]; if (t === i) selfLoop++; if (t >= nDecl) badTgt++; if (j > S.EOFF[i] && S.ETGT[j] < S.ETGT[j - 1]) unsorted++;
    }
    for (let j = S.SOFF[i]; j < S.SOFF[i + 1]; j++) if (S.STGT[j] < nDecl || S.STGT[j] >= N) starBad++;
  }
  ok(selfLoop === 0, label + ': no self-loops'); ok(badTgt === 0, label + ': internal edges target decls only'); ok(unsorted === 0, label + ': CSR rows sorted');
  ok(starBad === 0, label + ': star edges target stars/plates only');
  const str = makeStringTable(S);
  ok(S.STRO[S.STRO.length - 1] === S.STRB.length, label + ': STRO ends at STRB length');
  ok(str(S.NAME[0]).length > 0, label + ': first name decodes: ' + str(S.NAME[0]));
  const M = m.MNAM.count; ok(m.MOFF.count === M + 1 && S.MOFF[M] === nDecl, label + ': MOFF covers all decls (' + nDecl + ')');
  let modOk = true; for (let mi = 0; mi < M; mi++) for (let i = S.MOFF[mi]; i < S.MOFF[mi + 1]; i++) if (S.MODL[i] !== mi) modOk = false; ok(modOk, label + ': decls contiguous per module');
  const R = m.RNAM.count, C = m.CNAM.count; ok(m.ROFF.count === R + 1 && S.ROFF[R] === C, label + ': ROFF covers clusters'); ok(m.COFF.count === C + 1 && S.COFF[C] === M, label + ': COFF covers modules');
  ok(S.RING[S.RING.length - 1] <= manifest.world.R_MAX + 1e-3, label + ': RING ends at R_MAX');
  let statOk = true; for (let i = 0; i < N; i++) if (S.STAT[i] > 17 || S.KIND[i] > 12) statOk = false; ok(statOk, label + ': STAT/KIND within enums');
  for (let i = nDecl; i < N; i++) if (!(S.STAT[i] === STATUS.BEDROCK_STAR || S.STAT[i] === STATUS.BEDROCK_PLATE)) { statOk = false; break; } ok(statOk, label + ': bedrock rows flagged as star/plate');
  return parsed;
}
const legacy = validate(join(ROOT, 'tests/fixtures/atlas'), 'fixture');

// 3. byte stability
const tmp = scratch('atlas-fixture-');
execFileSync('python3', [join(ROOT, 'scripts/atlas_format.py'), '--write-fixture', tmp]);
const h1 = JSON.parse(readFileSync(join(ROOT, 'tests/fixtures/atlas/manifest.json'), 'utf8')).hash;
const h2 = JSON.parse(readFileSync(join(tmp, 'manifest.json'), 'utf8')).hash;
ok(h1 === h2, 'fixture rebuild is byte-stable (' + h1 + ')');

// 3b. the optional empirical sections: a fixture written with --empirical must parse, carry the four
//     EMP* sections with N rows, stay within the role enum, keep bedrock rows role-free, and ship a
//     manifest.validation block — while the committed fixture (no --empirical) stays byte-identical (3.).
const tmpE = scratch('atlas-fixture-emp-');
execFileSync('python3', [join(ROOT, 'scripts/atlas_format.py'), '--write-fixture', tmpE, '--empirical']);
const pe = validate(tmpE, 'empirical fixture');
if (pe) {
  const S = pe.sections, m = pe.meta;
  const man = JSON.parse(readFileSync(join(tmpE, 'manifest.json'), 'utf8'));
  const N = m.POLR.count, nDecl = man.counts.decls;
  ok(!!(m.EMPR && m.EMPQ && m.EMPP && m.EMPX) && m.EMPR.count === N && m.EMPX.count === N, 'empirical fixture: EMP* sections present with N rows');
  ok(man.validation && typeof man.validation === 'object' && man.validation.roles && man.validation.join, 'empirical fixture: manifest.validation present');
  const maxRole = Math.max(...Object.values(EMP_ROLE));
  let rOk = true, bOk = true, pOk = true;
  for (let i = 0; i < N; i++) { if (S.EMPR[i] > maxRole) rOk = false; if (i >= nDecl && S.EMPR[i] !== 0) bOk = false; if (S.EMPP[i] !== 255 && S.EMPR[i] === 0) pOk = false; }
  ok(rOk, 'empirical fixture: EMPR within the role enum'); ok(bOk, 'empirical fixture: bedrock rows carry no role'); ok(pOk, 'empirical fixture: a band position implies a role');
  const hist = {}; for (let i = 0; i < nDecl; i++) if (S.EMPR[i]) { const k = Object.keys(EMP_ROLE)[Object.values(EMP_ROLE).indexOf(S.EMPR[i])]; hist[k] = (hist[k] || 0) + 1; }
  const canonRoles = (o) => JSON.stringify(Object.keys(o).sort().map(k => [k, o[k]]));  // key order is not part of the contract
  ok(canonRoles(hist) === canonRoles(man.validation.roles), 'empirical fixture: manifest.validation.roles == bin histogram');
}
const fixtureNoEmp = parseAtlasBin((() => { const b = readFileSync(join(ROOT, 'tests/fixtures/atlas', readdirSync(join(ROOT, 'tests/fixtures/atlas')).find(f => f.startsWith('atlas-')))); return b.buffer.slice(b.byteOffset, b.byteOffset + b.byteLength); })());
ok(!fixtureNoEmp.sections.EMPR, 'committed fixture carries no EMP* sections (byte-identical to before s888)');

// 4. V2 must recover every logical byte, value and string from the v1 fixtures.
const asBuffer = a => Buffer.from(a.buffer, a.byteOffset, a.byteLength);
const asArrayBuffer = b => b.buffer.slice(b.byteOffset, b.byteOffset + b.byteLength);
function compareAll(a, b, label) {
  ok(JSON.stringify(a.meta) === JSON.stringify(b.meta), label + ': every section type/shape unchanged');
  let bytes = true, values = true, elements = 0;
  for (const tag of Object.keys(a.sections)) {
    const x = a.sections[tag], y = b.sections[tag];
    if (!y || !asBuffer(x).equals(asBuffer(y))) bytes = false;
    if (!y || x.length !== y.length) { values = false; continue; }
    for (let i = 0; i < x.length; i++) if (!Object.is(x[i], y[i])) values = false;
    if (tag !== 'STRB') elements += x.length;
  }
  ok(bytes, label + ': every decoded section byte unchanged');
  ok(values, label + ': all numeric elements unchanged (' + elements + ')');
  const sa = makeStringTable(a.sections), sb = makeStringTable(b.sections);
  let strings = true;
  for (let i = 0; i < a.sections.STRO.length - 1; i++) if (sa(i) !== sb(i)) strings = false;
  ok(strings, label + ': every string unchanged (' + (a.sections.STRO.length - 1) + ')');
}
function pythonAgrees(blob, parsed, label) {
  const program = `import sys,json,hashlib
sys.path.insert(0,sys.argv[1])
import atlas_format as a
v,s,m=a.parse_atlas_bin(sys.stdin.buffer.read())
print(json.dumps({t:hashlib.sha256(b).hexdigest() for t,b in s.items()}))`;
  const digests = JSON.parse(execFileSync('python3', ['-c', program, join(ROOT, 'scripts')], { input: blob }));
  const jsDigests = Object.fromEntries(Object.entries(parsed.sections).map(([t, a]) => [t, createHash('sha256').update(asBuffer(a)).digest('hex')]));
  ok(JSON.stringify(digests) === JSON.stringify(jsDigests), label + ': Python/JS logical CRC-validated bytes agree in every section');
}
let v2Blob;
for (const empirical of [false, true]) {
  const dir = scratch('atlas-fixture-v2-');
  execFileSync('python3', [join(ROOT, 'scripts/atlas_format.py'), '--write-fixture', dir, '--version', '2', ...(empirical ? ['--empirical'] : [])]);
  const parsed = validate(dir, 'v2 ' + (empirical ? 'empirical' : 'plain'));
  const man = JSON.parse(readFileSync(join(dir, 'manifest.json')));
  const blob = readFileSync(join(dir, 'atlas-' + man.hash + '.bin'));
  ok(man.version === 2 && parsed.version === 2, 'explicit v2 manifest/container version');
  compareAll(empirical ? pe : legacy, parsed, 'v1/v2 fixture');
  pythonAgrees(blob, parsed, 'v2 fixture');
  const shuffled = [];
  for (let i = 0; i < blob.readUInt32LE(8); i++) {
    const off = 16 + i * 24;
    if (blob.readUInt16LE(off + 6)) shuffled.push(blob.toString('ascii', off, off + 4).replace(/\0+$/, ''));
  }
  ok(JSON.stringify(shuffled.sort()) === JSON.stringify(ROW_BYTE_PLANE_SECTIONS), 'exactly five sections use row byte planes');
  v2Blob = blob;
}

// CRCs describe logical bytes, and malformed headers/directories must fail
// before allocating sections from untrusted counts. Validate both languages.
function rejected(blob, label, code) {
  let error;
  try { parseAtlasBin(asArrayBuffer(blob)); } catch (e) { error = e; }
  ok(error instanceof AtlasFormatError && (!code || error.code === code), label + ': JS rejects malformed PATL');
  const program = `import sys
sys.path.insert(0,sys.argv[1])
import atlas_format as a
try: a.parse_atlas_bin(sys.stdin.buffer.read())
except ValueError: sys.exit(0)
sys.exit(1)`;
  let rejectedPy = true;
  try { execFileSync('python3', ['-c', program, join(ROOT, 'scripts')], { input: blob }); } catch { rejectedPy = false; }
  ok(rejectedPy, label + ': Python rejects malformed PATL');
}
function changed(edit) { const b = Buffer.from(v2Blob); edit(b); return b; }
rejected(v2Blob.subarray(0, 8), 'truncated header', 'short');
rejected(v2Blob.subarray(0, 25), 'truncated table', 'header');
rejected(changed(b => b.writeUInt16LE(3, 4)), 'unknown version', 'version');
rejected(changed(b => b.writeUInt32LE(0xffffffff, 8)), 'excessive section count', 'header');
rejected(changed(b => b.writeUInt32LE(1, 12)), 'nonzero reserved header', 'header');
rejected(changed(b => b.writeUInt16LE(2, 22)), 'unknown encoding', 'encoding');
rejected(changed(b => b.writeUInt16LE(1, 4)), 'v1 forbids byte-plane flag', 'encoding');
rejected(changed(b => b.writeUInt32LE(0xffffffff, 24)), 'excessive row count', 'length');
rejected(changed(b => b.writeUInt32LE(0, 28)), 'section inside table', 'bounds');
rejected(changed(b => b.writeUInt32LE(0xffffffff, 32)), 'excessive section length', 'bounds');
rejected(changed(b => b.writeUInt32LE(b.readUInt32LE(28), 52)), 'overlapping sections', 'bounds');
rejected(changed(b => b.copy(b, 40, 16, 20)), 'duplicate tag', 'tag');
rejected(changed(b => { b[b.readUInt32LE(28)] ^= 1; }), 'corrupt encoded bytes', 'crc');
rejected(changed(b => { b[36] ^= 1; }), 'corrupt logical CRC', 'crc');
rejected(v2Blob.subarray(0, v2Blob.length - 1), 'truncated payload', 'bounds');

// Unknown optional tags remain readable; zero/one-row encoded sections do not
// divide by zero, lose byte positions, or allocate from the wrong row count.
const future = changed(b => {
  for (let i = 0; i < b.readUInt32LE(8); i++) {
    const o = 16 + i * 24;
    if (b.toString('ascii', o, o + 4) === 'EMPR') b.write('NEXT', o, 'ascii');
  }
});
const futureParsed = parseAtlasBin(asArrayBuffer(future));
ok(!!futureParsed.sections.NEXT && !futureParsed.sections.EMPR, 'unknown optional tag accepted');
pythonAgrees(future, futureParsed, 'unknown optional tag');
for (const n of [0, 1]) {
  const logical = Buffer.from([0x34, 0x12, 0x78, 0x56].slice(0, 4 * n));
  const small = changed(b => {
    b.writeUInt32LE(n, 24); b.writeUInt32LE(logical.length, 32);
    b.writeUInt32LE(crc32(logical), 36); logical.copy(b, b.readUInt32LE(28));
  });
  const parsed = parseAtlasBin(asArrayBuffer(small));
  ok(asBuffer(parsed.sections.POLR).equals(logical), n + '-row byte-plane section preserved');
  pythonAgrees(small, parsed, n + '-row byte-plane section');
}

// Exercise generic v2 row decoding on floating-point bit patterns, including a
// NaN payload and negative zero. A numeric read/repack would risk losing bits.
const special = Buffer.from(v2Blob);
for (let i = 0; i < special.readUInt32LE(8); i++) {
  const o = 16 + i * 24;
  if (special.toString('ascii', o, o + 4) !== 'CANG') continue;
  const off = special.readUInt32LE(o + 12), len = special.readUInt32LE(o + 16);
  const logical = Buffer.alloc(len);
  [0x7fc01234, 0x80000000, 0x7f800000, 0xff800000].forEach((bits, i) => logical.writeUInt32LE(bits, i * 4));
  const width = 8, n = len / width;
  for (let j = 0; j < width; j++) for (let k = 0; k < n; k++) special[off + j * n + k] = logical[k * width + j];
  special.writeUInt16LE(1, o + 6);
  special.writeUInt32LE(crc32(logical), o + 20);
  const parsed = parseAtlasBin(asArrayBuffer(special));
  ok(asBuffer(parsed.sections.CANG).equals(logical), 'float row decoding preserves NaN payload / negative zero / infinities');
  pythonAgrees(special, parsed, 'floating-point bit patterns');
}

// Optional frozen full graph: compare all fields, then reconstruct the ENTIRE
// v1 container from v2 decoded bytes (including retained padding and directory).
if (process.env.PHYSPROOF_ATLAS_REFERENCE_BLOB && process.env.PHYSPROOF_ATLAS_COMPRESSION_BLOB) {
  const old = readFileSync(process.env.PHYSPROOF_ATLAS_REFERENCE_BLOB);
  const encoded = readFileSync(process.env.PHYSPROOF_ATLAS_COMPRESSION_BLOB);
  const a = parseAtlasBin(asArrayBuffer(old)), b = parseAtlasBin(asArrayBuffer(encoded));
  compareAll(a, b, 'full graph v1/v2');
  pythonAgrees(encoded, b, 'full graph v2');
  const restored = Buffer.from(encoded);
  restored.writeUInt16LE(1, 4);
  for (let i = 0; i < restored.readUInt32LE(8); i++) {
    const o = 16 + i * 24;
    const tag = restored.toString('ascii', o, o + 4).replace(/\0+$/, '');
    restored.writeUInt16LE(0, o + 6);
    asBuffer(b.sections[tag]).copy(restored, restored.readUInt32LE(o + 12));
  }
  ok(restored.equals(old), 'full graph: entire v1 container reconstructed byte-for-byte');
}

// 5. optional real artefact

const extra = process.argv[2];
if (extra) validate(extra, 'artefact ' + extra);

console.log(fails ? ('FAILED ' + fails) : 'ALL OK');
process.exit(fails ? 1 : 0);
