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
import { readFileSync, readdirSync, mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseAtlasBin, contractSnapshot, makeStringTable, SECTIONS, STATUS, KIND, EMP_ROLE } from '../dashboard/src/atlas/data/format.js';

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
validate(join(ROOT, 'tests/fixtures/atlas'), 'fixture');

// 3. byte stability
const tmp = mkdtempSync(join(tmpdir(), 'atlas-fixture-'));
execFileSync('python3', [join(ROOT, 'scripts/atlas_format.py'), '--write-fixture', tmp]);
const h1 = JSON.parse(readFileSync(join(ROOT, 'tests/fixtures/atlas/manifest.json'), 'utf8')).hash;
const h2 = JSON.parse(readFileSync(join(tmp, 'manifest.json'), 'utf8')).hash;
ok(h1 === h2, 'fixture rebuild is byte-stable (' + h1 + ')');

// 3b. the optional empirical sections: a fixture written with --empirical must parse, carry the four
//     EMP* sections with N rows, stay within the role enum, keep bedrock rows role-free, and ship a
//     manifest.validation block — while the committed fixture (no --empirical) stays byte-identical (3.).
const tmpE = mkdtempSync(join(tmpdir(), 'atlas-fixture-emp-'));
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

// 4. optional real artefact
const extra = process.argv[2];
if (extra) validate(extra, 'artefact ' + extra);

console.log(fails ? ('FAILED ' + fails) : 'ALL OK');
process.exit(fails ? 1 : 0);
