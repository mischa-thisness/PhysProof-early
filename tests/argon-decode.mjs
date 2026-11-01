#!/usr/bin/env node
// Argon decode: the pure half of /argon (dashboard/src/argon/decode.js) against
// the PATL v2 contract. Offline, no build, no browser:
//   1. outside anchors: the Atlas's own status vocabulary (palette.js
//      STATUS_PLAIN, graph/traverse.js OPEN_LIKE) bounds the bucket choices;
//   2. synthetic rows, one per STATUS plus the flag, trust and empirical edge
//      cases, with hand-checked answers; then every display helper by what it
//      does: header counts and pills, filters, colours, body records and their
//      look, edges, layout angles and altitude, inspector rows;
//   3. the v2 fixtures (plain and --empirical) written by scripts/atlas_format.py,
//      loaded through loader.js exactly as Argon loads them;
//   4. a short source guard: app.js reads STAT/KIND/TRST/FLAG/EMP* only through
//      decode.js (no section, enum or string-table read; no byte off a record),
//      and wires each decode.js helper with the arguments pinned in WIRING;
//   5. a real atlas directory when one is given (argv[2]) or .proof-atlas sits
//      at the repo root, checked against the producer's own published counts;
//      a loaded atlas without those counts fails, it is never skipped.
//
//   node tests/argon-decode.mjs [atlasDir]
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  STATUS, STATUS_NAMES, KIND, KIND_NAMES, TRUST, FLAG,
  EMP_ROLE, EMP_ROLE_NAMES, EMP_KLASS, EMPQ, EMPX, NONE_U8, NONE_U16
} from '../dashboard/src/atlas/data/format.js';
import { buildAtlas } from '../dashboard/src/atlas/data/loader.js';
import { STATUS_PLAIN } from '../dashboard/src/atlas/palette.js';
import {
  classifyDecl, classifyAll, decodeEmpirical, empiricalRows, atlasTotals, headerCounts, hudMetrics, headerPills,
  sessionTag, BUCKETS, BUCKET_INFO, bucketLabel, TRUST_ORDER, trustLabel, LENS_FILTER, STAT_LENS,
  bucketFilter, trustFilter, regionFilter, phaseFilter, litSummary, litText, drawerLists, phaseCounts, graphNodesOf,
  HONESTY_PALETTE, bucketColor, TRUST_PALETTE, trustColor, trustAltitude, lensColor, lensVisible,
  bodySession, timelapseState, sessionMax, badgeClass, bucketBadgeCss, dockBadgeText,
  regionOf, regionColor, REGION_HEX, regionSectors, labelAngle, labelWorld, LABEL_RING, nodeAngle, depthNorm, planBodies,
  moduleIndex, atlasBody, nodeIsOpen, nodeRegion, graphNodeBody, starBody, bodyStyle, edgeTint, bodyOfAtlas,
  linkedBodies, bodyTarget, inspectorMetrics
} from '../dashboard/src/argon/decode.js';
import { stripComments, stripSelfTest } from './js-source.mjs';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
const scratchDirs = [];
const cleanup = () => { for (const dir of scratchDirs.splice(0)) rmSync(dir, { recursive: true, force: true }); };
process.on('exit', cleanup);
// A SIGINT or SIGTERM is honoured only between steps: the checks run
// synchronously, so one that arrives mid-run waits for the run to end, and one
// that kills the python child fails the run. The 'exit' hook removes the
// scratch dirs either way; a handler that does run exits 128 + the signal number.
for (const [sig, code] of [['SIGINT', 130], ['SIGTERM', 143]]) process.on(sig, () => { cleanup(); process.exit(code); });
let fails = 0, checks = 0;
const ok = (c, m) => { checks++; if (!c) { fails++; console.log('  FAIL ' + m); } };
const eq = (a, b, m) => ok(JSON.stringify(a) === JSON.stringify(b), m + ': got ' + JSON.stringify(a) + ', want ' + JSON.stringify(b));
const near = (a, b, m, tol = 1e-9) => ok(Math.abs(a - b) <= tol, m + ': got ' + a + ', want ' + b);
const byName = (obj, names) => names.map((n) => obj[n]);
const TAU = Math.PI * 2;
// a - b as an angle in [-pi, pi)
const angDiff = (a, b) => ((a - b + Math.PI) % TAU + TAU) % TAU - Math.PI;

// ---------------------------------------------------------------- the independent answer
// Written from the STATUS names, apart from decode.js's sets. A new STATUS must
// be added here before this test passes again: that is the point.
const BUCKET_OF_STATUS = {
  AXIOM: 'axiom', SORRY_OPEN: 'sorry', SORRY_PERMANENT: 'sorry', SORRY_TAINTED: 'sorry',
  VACUOUS: 'conditional', AXIOM_DISCHARGED: 'conditional', CONDITIONAL_FORM: 'conditional',
  CARRIES_AXIOM: 'carriesAxiom', COMPILER_TRUSTED: 'compilerTrusted', KERNEL_PURE: 'substantive',
  DEF: 'structural', STRUCTURE: 'structural', INSTANCE: 'structural', OPAQUE: 'structural', OTHER: 'structural',
  BEDROCK_STAR: 'structural', BEDROCK_PLATE: 'structural', UNCENSUSED: 'uncensused'
};
eq(Object.keys(BUCKET_OF_STATUS).sort(), STATUS_NAMES.slice().sort(), 'every STATUS has a bucket in the independent table');
eq(BUCKETS.slice().sort(), [...new Set(Object.values(BUCKET_OF_STATUS)), 'empirical', 'unknown'].sort(), 'decode.js BUCKETS are the independent buckets');
const SORRY_NAMES = ['SORRY_OPEN', 'SORRY_PERMANENT', 'SORRY_TAINTED'];
const PROVED_NAMES = ['KERNEL_PURE', 'CARRIES_AXIOM', 'COMPILER_TRUSTED'];
const QUIET_ROLE_NAMES = ['none', 'datum_record', 'framework'];
const L2_L5 = byName(TRUST, ['MATHLIB_DEBT', 'PHYSICS_STANDARD', 'PHYSICS_EXTENDED', 'PLACEHOLDER']);
function expectedBucket(S, i, hasEmpirical) {
  const name = STATUS_NAMES[S.STAT[i]];
  if (name === 'AXIOM' || KIND_NAMES[S.KIND[i]] === 'axiom') return 'axiom';
  if (SORRY_NAMES.includes(name) || S.TRST[i] === TRUST.SORRY) return 'sorry';
  const base = name === undefined ? 'unknown' : BUCKET_OF_STATUS[name];
  const lit = hasEmpirical && !QUIET_ROLE_NAMES.includes(EMP_ROLE_NAMES[S.EMPR[i]]);
  return lit && (base === 'substantive' || base === 'structural') ? 'empirical' : base;
}
function table(rows) {
  const n = rows.length, S = {};
  for (const tag of ['STAT', 'KIND', 'TRST', 'FLAG', 'EMPR', 'EMPQ', 'EMPP', 'EMPX']) S[tag] = new Uint8Array(n);
  rows.forEach((r, i) => {
    S.STAT[i] = r.st; S.KIND[i] = r.kind ?? KIND.theorem; S.TRST[i] = r.trust ?? TRUST.KERNEL_PURE; S.FLAG[i] = r.flag ?? 0;
    S.EMPR[i] = r.role ?? EMP_ROLE.none; S.EMPQ[i] = r.q ?? 0; S.EMPP[i] = r.p ?? NONE_U8; S.EMPX[i] = r.x ?? 0;
  });
  return S;
}
const T = TRUST, ST = STATUS, K = KIND, F = FLAG, R = EMP_ROLE, Q = EMPQ, KL = EMP_KLASS;

// ---------------------------------------------------------------- 1. outside anchors
// The Atlas words the statuses itself (palette.js STATUS_PLAIN): statuses it
// words differently among the proved ones must not share a bucket.
{
  const plain = PROVED_NAMES.map((n) => STATUS_PLAIN[n]);
  eq(new Set(plain).size, PROVED_NAMES.length, 'the Atlas words the three proved statuses differently');
  const s = table(PROVED_NAMES.map((n) => ({ st: ST[n] })));
  eq(new Set(PROVED_NAMES.map((_, i) => classifyDecl(s, i, true).honestyBucket)).size, PROVED_NAMES.length, 'so the three proved statuses get three buckets');
}
// graph/traverse.js computeFrontier: OPEN_LIKE statuses are open items, not
// done. None of them may be drawn as kernel-pure, structural or empirical.
{
  const src = readFileSync(join(ROOT, 'dashboard/src/atlas/graph/traverse.js'), 'utf8');
  const m = /const OPEN_LIKE = new Set\(\[([^\]]*)\]\)/.exec(src);
  ok(!!m, 'graph/traverse.js still declares OPEN_LIKE');
  const open = m ? [...m[1].matchAll(/STATUS\.(\w+)/g)].map((x) => x[1]) : [];
  ok(open.length >= 6 && open.every((n) => n in STATUS), 'OPEN_LIKE parsed to known statuses (' + open.join(',') + ')');
  const rows = [];
  for (const n of open) rows.push({ st: ST[n] }, { st: ST[n], role: R.prediction, q: KL.WEAK | Q.CONTAINED, p: 100 });
  const s = table(rows);
  const bad = rows.map((_, i) => [STATUS_NAMES[s.STAT[i]], classifyDecl(s, i, true).honestyBucket])
    .filter(([, b]) => b === 'substantive' || b === 'structural' || b === 'empirical');
  eq(bad, [], 'no Atlas open item lands in substantive, structural or empirical');
}

// ---------------------------------------------------------------- 2. synthetic rows
// [row, bucket, badge, extra fields to pin]
const CASES = [
  [{ st: ST.AXIOM, kind: K.axiom, trust: T.PHYSICS_STANDARD }, 'axiom', 'AXIOM · trust L3', { isAxiom: true, trustLabel: 'L3 physics standard', isProved: false }],
  // an axiom whose closure holds sorryAx is still an axiom (STAT=AXIOM is unconditional)
  [{ st: ST.AXIOM, kind: K.axiom, trust: T.SORRY }, 'axiom', 'AXIOM', { isAxiom: true, isSorry: false, sorryKind: null }],
  [{ st: ST.SORRY_OPEN, trust: T.SORRY, flag: F.HAS_SORRY_RECORD }, 'sorry', 'OPEN SORRY', { sorryKind: 'open', hasSorryRecord: true }],
  [{ st: ST.SORRY_PERMANENT, trust: T.SORRY }, 'sorry', 'PERMANENT SORRY', { sorryKind: 'permanent' }],
  [{ st: ST.SORRY_TAINTED, trust: T.SORRY }, 'sorry', 'SORRY-TAINTED', { sorryKind: 'tainted', isHeadline: false }],
  [{ st: ST.VACUOUS, flag: F.EXFALSO_VACUOUS }, 'conditional', 'VACUOUS', { qualifier: 'vacuous', isSorry: false, isProved: false }],
  [{ st: ST.AXIOM_DISCHARGED, trust: T.PHYSICS_EXTENDED, flag: F.AXIOM_DISCHARGED | F.HAS_SORRY_RECORD }, 'conditional', 'AXIOM-DISCHARGED', { qualifier: 'axiom-discharged', isAxiom: false, isSorry: false }],
  [{ st: ST.CONDITIONAL_FORM, flag: F.CONDITIONAL_FORM }, 'conditional', 'SPECIFIED', { qualifier: 'specified', isConditional: true }],
  [{ st: ST.CARRIES_AXIOM, trust: T.MATHLIB_DEBT }, 'carriesAxiom', 'PROVED · ON AXIOMS', { restsOnAxiom: true, trustLabel: 'L2 Mathlib debt', isProved: true }],
  [{ st: ST.COMPILER_TRUSTED, trust: T.COMPILER_TRUSTED }, 'compilerTrusted', 'COMPILER-TRUSTED', { restsOnAxiom: false, isProved: true }],
  // a lemma is a theorem kind, and a closed sorry-db record is not a sorry
  [{ st: ST.KERNEL_PURE, kind: K.lemma, flag: F.HAS_SORRY_RECORD }, 'substantive', 'PROVED · KERNEL-PURE', { isSorry: false, hasSorryRecord: true, isProved: true, kindName: 'lemma' }],
  // KIND 3 is abbrev, not axiom; KIND 5 is class, not an example
  [{ st: ST.DEF, kind: K.abbrev }, 'structural', 'DEF', { isAxiom: false, isProved: false, kindName: 'abbrev' }],
  [{ st: ST.STRUCTURE, kind: K.class }, 'structural', 'STRUCTURE', {}],
  [{ st: ST.INSTANCE, kind: K.instance }, 'structural', 'INSTANCE', {}],
  [{ st: ST.OPAQUE, kind: K.opaque }, 'structural', 'OPAQUE', {}],
  [{ st: ST.OTHER, kind: K.other, trust: T.UNCENSUSED }, 'structural', 'OTHER', { trustLabel: 'not matched to the axiom census' }],
  [{ st: ST.DEF, kind: K.inductive, trust: T.UNSTRATIFIED }, 'structural', 'DEF', { trustLabel: 'unstratified' }],
  [{ st: ST.UNCENSUSED, trust: T.UNCENSUSED }, 'uncensused', 'OUTSIDE THE CENSUS', { isProved: false }],
  [{ st: ST.KERNEL_PURE, flag: F.MILESTONE_FILE }, 'substantive', 'PROVED · KERNEL-PURE', { isHeadline: true }],
  [{ st: ST.BEDROCK_STAR, kind: K.star }, 'structural', 'BEDROCK', {}],
  [{ st: ST.BEDROCK_PLATE, kind: K.plate }, 'structural', 'BEDROCK', {}],
  // malformed rows fail closed: sorryAx in the closure is a sorry, an axiom KIND is an axiom
  [{ st: ST.KERNEL_PURE, trust: T.SORRY }, 'sorry', 'SORRY-TAINTED', { sorryKind: 'tainted', isProved: false }],
  [{ st: ST.DEF, kind: K.axiom }, 'axiom', 'AXIOM', { isAxiom: true }],
  // a STATUS byte this client does not know is claimed as nothing
  [{ st: 99 }, 'unknown', 'UNKNOWN STATUS', { statusName: 'unknown', isProved: false, isSorry: false }],
  // the empirical layer recolours a kernel-pure theorem or a definition, nothing else
  [{ st: ST.KERNEL_PURE, role: R.prediction, q: KL.DISCRIMINATING | Q.CONTAINED, p: 1 }, 'empirical', 'EMPIRICAL', { isEmp: true, isProved: true }],
  [{ st: ST.DEF, kind: K.def, role: R.anchored }, 'empirical', 'EMPIRICAL', { isEmp: true, isProved: false }],
  [{ st: ST.DEF, kind: K.def, role: R.datum_record }, 'structural', 'DEF', { isEmp: false }],
  [{ st: ST.STRUCTURE, kind: K.structure, role: R.framework }, 'structural', 'STRUCTURE', { isEmp: false }],
  [{ st: ST.CARRIES_AXIOM, trust: T.PHYSICS_STANDARD, role: R.falsifier, q: KL.NEGATED_CLAIM | Q.NEGATED, p: 254 }, 'carriesAxiom', 'PROVED · ON AXIOMS', { isEmp: true }],
  [{ st: ST.COMPILER_TRUSTED, trust: T.COMPILER_TRUSTED, role: R.anchored }, 'compilerTrusted', 'COMPILER-TRUSTED', { isEmp: true }],
  [{ st: ST.AXIOM, kind: K.axiom, trust: T.PHYSICS_EXTENDED, role: R.covered_axiom }, 'axiom', 'AXIOM · trust L4', { isEmp: true }],
  [{ st: ST.SORRY_OPEN, trust: T.SORRY, role: R.derived, q: KL.WEAK | Q.CONTAINED, p: 200 }, 'sorry', 'OPEN SORRY', { isEmp: true }],
  [{ st: ST.VACUOUS, role: R.prediction }, 'conditional', 'VACUOUS', {}],
  [{ st: ST.UNCENSUSED, role: R.prediction }, 'uncensused', 'OUTSIDE THE CENSUS', {}],
];
const synth = table(CASES.map((c) => c[0]));
const synthC = CASES.map((_, i) => classifyDecl(synth, i, true));
CASES.forEach(([row, bucket, badge, extra], i) => {
  const c = synthC[i];
  const label = 'synthetic #' + i + ' ' + (STATUS_NAMES[row.st] || row.st) + '/' + KIND_NAMES[row.kind ?? K.theorem];
  eq(c.honestyBucket, bucket, label + ' bucket');
  eq(c.honestyBucket, expectedBucket(synth, i, true), label + ' bucket vs independent');
  eq(c.badge, badge, label + ' badge');
  for (const [k, v] of Object.entries(extra)) eq(c[k], v, label + ' ' + k);
  eq(c.isSorry, bucket === 'sorry', label + ' isSorry iff the sorry bucket');
  eq(c.isProved, PROVED_NAMES.includes(STATUS_NAMES[row.st]) && bucket !== 'sorry' && bucket !== 'axiom', label + ' isProved iff a proved status, not sorry or axiom');
  // with the layer off (no EMP* sections or no manifest.validation) nothing is empirical
  const off = classifyDecl(synth, i, false);
  eq(off.emp === null && off.isEmp === false, true, label + ' layer off: no empirical record');
  eq(off.honestyBucket, expectedBucket(synth, i, false), label + ' layer off: bucket vs independent');
});
for (const b of BUCKETS) ok(BUCKET_INFO[b] && BUCKET_INFO[b].tag && BUCKET_INFO[b].label, 'bucket ' + b + ' has a drawer tag and label');
eq(BUCKET_INFO.substantive.label, 'Proved from the bedrock alone', 'substantive is worded as kernel-pure, not as every proved theorem');
eq([bucketLabel('carriesAxiom'), bucketLabel('milestone'), bucketLabel('bedrock'), bucketLabel('nonsense')],
  ['Proved, resting on project axioms', 'A closed sorry-db graph node (no proof kind recorded)', 'Bedrock: Mathlib & Lean core', 'Status this client does not know'], 'bucketLabel words every body kind, never echoes a raw key');

// TRUST: every value labelled, ordered, and the axiom cone named from the enum names
eq(TRUST_ORDER.slice().sort((a, b) => a - b), Object.values(TRUST).sort((a, b) => a - b), 'TRUST_ORDER covers every TRUST value');
eq(TRUST_ORDER.map(trustLabel), ['kernel-pure', 'L2 Mathlib debt', 'L3 physics standard', 'L4 physics extended', 'L5 placeholder',
  'compiler-trusted', 'sorry', 'unstratified', 'not matched to the axiom census'], 'trust labels, one per TRUST value');
eq([trustLabel(undefined), trustLabel(99)], ['no trust data', 'unknown trust 99'], 'absent and unknown trust are named as such');
{
  const tr = table(TRUST_ORDER.map((t) => ({ st: ST.KERNEL_PURE, trust: t })));
  TRUST_ORDER.forEach((t, i) => eq(classifyDecl(tr, i, true).restsOnAxiom, L2_L5.includes(t), 'restsOnAxiom for ' + trustLabel(t)));
}

// EMPQ / EMPP / EMPX, one decode each. [row, fields to pin]
// worded as the Atlas inspector words it (ui/inspect.js), with no bit name
const SECONDARY = 'a proved negation also rides on this statement';
const EMP_CASES = [
  [{ role: R.prediction, q: KL.DISCRIMINATING | Q.CONTAINED, p: 1 }, { klassName: 'DISCRIMINATING', contained: true, verdict: 'inside', bandSide: 'inside', bandAlong: 0 }],
  [{ role: R.prediction, q: KL.WEAK | Q.CONTAINED, p: 253 }, { klassName: 'WEAK', verdict: 'inside', bandSide: 'inside', bandAlong: 100 }],
  [{ role: R.prediction, q: KL.NON_DISCRIMINATING | Q.CONTAINED, p: 127 }, { bandAlong: 50, positionText: '50% of the way along the band from its low end' }],
  [{ role: R.derived, q: KL.WEAK | Q.CONTAINED, p: 200 }, { bandAlong: 79, verdict: 'inside' }],
  // positions where reading EMPP from 0, or 254 as the last inside value, would round differently
  [{ role: R.prediction, q: KL.WEAK | Q.CONTAINED, p: 2 }, { bandAlong: 0 }],
  [{ role: R.prediction, q: KL.WEAK | Q.CONTAINED, p: 133 }, { bandAlong: 52 }],
  [{ role: R.prediction, q: KL.WEAK | Q.CONTAINED, p: 30 }, { bandAlong: 12 }],
  // CONTAINED outranks NEGATED (the producer's verdict tally); the negation becomes a note
  [{ role: R.derived, q: KL.WEAK | Q.CONTAINED | Q.NEGATED, p: 120 }, { verdict: 'inside', negated: true, notes: [SECONDARY] }],
  [{ role: R.derived, q: KL.WEAK | Q.CONTAINED | Q.NEGATED, p: 120, x: EMPX.ALSO_NEGATED }, { verdict: 'inside', notes: ['this statement also carries a negated claim'] }],
  [{ role: R.falsifier, q: KL.NEGATED_CLAIM | Q.NEGATED | Q.OWN_MISS, p: 254 }, { klassName: 'NEGATED_CLAIM', negated: true, ownMiss: true, verdict: 'own-miss', bandSide: 'above', bandAlong: null, positionText: 'above the band' }],
  // an own miss or a mutant outranks CONTAINED, so no negation is noted beside it (as the Atlas inspector)
  [{ role: R.prediction, q: KL.WEAK | Q.CONTAINED | Q.NEGATED | Q.OWN_MISS, p: 100 }, { verdict: 'own-miss', notes: [] }],
  [{ role: R.mutant_rejected, q: KL.NEGATED_CLAIM | Q.CONTAINED | Q.NEGATED | Q.MUTANT, p: 0 }, { mutant: true, ownMiss: false, verdict: 'mutant', bandSide: 'below', positionText: 'below the band', notes: [] }],
  [{ role: R.falsifier, q: KL.NEGATED_CLAIM | Q.NEGATED, p: 254 }, { verdict: 'outside' }],
  [{ role: R.negation, q: Q.NEGATED, p: NONE_U8 }, { verdict: 'outside', bandSide: null, positionText: null, klassWord: null }],
  // a negation's EMPP places the proved-out literal against the measurement's ±σ window
  [{ role: R.negation, q: Q.NEGATED, p: 254 }, { bandSide: 'above', positionText: 'the proved-out literal lies above the measurement’s ±σ window' }],
  [{ role: R.negation, q: Q.NEGATED, p: 0 }, { bandSide: 'below', positionText: 'the proved-out literal lies below the measurement’s ±σ window' }],
  // a falsifier or negation reads outside whatever CONTAINED says (the producer's
  // record of a proved negation, the Book's OUT column), so nothing is noted beside it
  [{ role: R.falsifier, q: KL.WEAK | Q.CONTAINED | Q.NEGATED, p: 120 }, { contained: true, negated: true, verdict: 'outside', notes: [] }],
  [{ role: R.negation, q: KL.HYPOTHESIS_POSITION | Q.CONTAINED | Q.NEGATED, p: NONE_U8 }, { contained: true, verdict: 'outside', notes: [] }],
  [{ role: R.falsifier_chain, q: KL.HYPOTHESIS_POSITION }, { klassName: 'HYPOTHESIS_POSITION', verdict: 'hypothesis' }],
  [{ role: R.prediction, q: KL.SELF_BANDED_TAUTOLOGY | Q.CONTAINED, p: 127 }, { byConstruction: true }],
  [{ role: R.prediction, q: KL.UNDEFINED_ZERO_WIDTH | Q.CONTAINED, p: 127 }, { byConstruction: true }],
  [{ role: R.prediction, q: KL.UNFALSIFIABLE_BY_WIDTH | Q.CONTAINED, p: 127 }, { byConstruction: true }],
  [{ role: R.prediction, q: KL.DISCRIMINATING | Q.CONTAINED, p: 127 }, { byConstruction: false }],
  // no band: no verdict, no position, no class, whatever q bits ride along
  [{ role: R.measurement, q: 0, p: NONE_U8 }, { roleName: 'measurement', roleWord: 'a cited datum record', band: false, verdict: null, bandSide: null, klassWord: null }],
  [{ role: R.triangle, q: Q.CONTAINED, p: 127 }, { band: false, verdict: null, bandSide: null }],
  [{ role: R.anchored, q: KL.HYPOTHESIS_POSITION | Q.CONTAINED, p: NONE_U8 }, { band: false, verdict: null, klassWord: null }],
  [{ role: R.anchored, q: KL.WEAK | Q.CONTAINED | Q.NEGATED, p: 100 }, { band: false, verdict: null, bandSide: null, notes: [] }],
  [{ role: R.covered_axiom, q: KL.WEAK | Q.CONTAINED, p: 100 }, { band: false, verdict: null, bandSide: null }],
];
// the verdict line every verdict prints, written out here (the Atlas inspector's words)
const VERDICT_WORDS = {
  'own-miss': '○ own miss — the project’s own prediction riding on this statement, proved outside its benchmark band (YAML pass: false, corroborated by a proved negation)',
  mutant: '○ outside — a planted error, rejected as it should be',
  outside: '○ outside — proved not inside the band',
  inside: '● inside its band',
  hypothesis: '△ hypothesis — if the datum sits inside, the theory is out'
};
const empTable = table(EMP_CASES.map(([r]) => ({ st: ST.KERNEL_PURE, ...r })));
const verdictsSeen = new Set();
EMP_CASES.forEach(([row, want], i) => {
  const e = decodeEmpirical(empTable, i);
  for (const [k, v] of Object.entries(want)) eq(e[k], v, 'EMPQ/EMPP #' + i + ' ' + EMP_ROLE_NAMES[row.role] + ' ' + k);
  eq(e.verdictText, e.verdict === null ? null : VERDICT_WORDS[e.verdict], 'EMPQ/EMPP #' + i + ' ' + EMP_ROLE_NAMES[row.role] + ' verdict line');
  verdictsSeen.add(e.verdict);
});
eq([...verdictsSeen].filter((v) => v !== null).sort(), Object.keys(VERDICT_WORDS).sort(), 'the cases print every verdict line');
ok(decodeEmpirical(table([{ st: ST.KERNEL_PURE }]), 0) === null, 'EMPR none decodes to null');
const EMPX_KEYS = { OPEN_HIGH: 'openHigh', OPEN_LOW: 'openLow', APPROX_ENDPOINT: 'approxEndpoint', EDGE_FROM_DATA: 'edgeFromData',
  VIA_INSTANCE: 'viaInstance', DEFINITIONAL: 'definitional', DERIVED_LOCK_IN_FILE: 'derivedLockInFile', ALSO_NEGATED: 'alsoNegated' };
eq(Object.keys(EMPX_KEYS).sort(), Object.keys(EMPX).sort(), 'every EMPX bit has a pinned decode');
const xRows = table(Object.keys(EMPX).map((name) => ({ st: ST.KERNEL_PURE, role: R.prediction, q: KL.WEAK | Q.CONTAINED, p: 127, x: EMPX[name] })));
Object.keys(EMPX).forEach((name, i) => {
  const e = decodeEmpirical(xRows, i);
  const set = Object.keys(e.honesty).filter((k) => e.honesty[k]);
  eq(set, [EMPX_KEYS[name]], 'EMPX.' + name + ' sets exactly its own flag');
  eq(e.notes.length, 1, 'EMPX.' + name + ' prints one note');
  eq(e.byConstruction, name === 'DEFINITIONAL', 'EMPX.' + name + ' by-construction only when DEFINITIONAL');
});
// inspector rows with every shard key the producer writes
{
  const pred = decodeEmpirical(table([{ st: ST.KERNEL_PURE, role: R.prediction, q: KL.WEAK | Q.CONTAINED, p: 127, x: EMPX.OPEN_HIGH }]), 0);
  const rec = { dn: 'LEP', l_experimentName: 'ignored', v: '501/4', u: '17/100', un: 'GeV', braw: 'Set.Icc 100 200', mv: '91.1876', mu: '0.0021',
    m: 1.86789, meas: [3, 4], l_source: 'PDG', l_year: 2024, cite: 'ignored', y: 1999 };
  eq(empiricalRows(pred, rec), [
    ['Role', 'a prediction', false],
    ['Class', 'weak — one to six decades of room before the theorem would have broken', false],
    ['Verdict', '● inside its band', false],
    ['Position', '50% of the way along the band from its low end', false],
    ['Experiment', 'LEP', false],
    ['Value', '125.25 (exact 501/4) ± 0.17 (exact 17/100) GeV', true],
    ['Bound (Lean)', 'Set.Icc 100 200', true],
    ['Measured', '91.1876 ± 0.0021', true],
    ['Margin', '1.87 decades of room', false],
    ['Built from', '2 cited measurements', false],
    ['Source', 'PDG (2024)', false],
    ['Note', 'the band is open above (∞)', false]
  ], 'empiricalRows: every shard key, in order');
  const neg = decodeEmpirical(table([{ st: ST.KERNEL_PURE, role: R.negation, q: Q.NEGATED, p: 254 }]), 0);
  eq(empiricalRows(neg, { lit: '3', l_experimentName: 'LEP Nν', l_source: 'ALEPH', l_year: 2006 }).map((r) => r[0] + '=' + r[1]),
    ['Role=a proved miss', 'Verdict=○ outside — proved not inside the band', 'Position=the proved-out literal lies above the measurement’s ±σ window',
      'Experiment=LEP Nν', 'Proves=3 ∉ the interval', 'Source=ALEPH (2006)'], 'empiricalRows: a negation names its literal');
  eq(empiricalRows(null, rec), [], 'no empirical record, no rows');
}

// ---- the header: counts, instrument readings, pills (every number with its unit)
// Shaped like the live /api/state and /api/intelligence payloads (scripts/_sorry_stats.py,
// scripts/push-dashboard.sh), every sibling field included, with a distinct value in each
// field a pill could read by mistake: done vs done_historical, done_scanner_raw and the
// provenance census; open vs total, total_sorry_tokens and orphaned; ready vs open;
// stats.vacuous vs meta.vacuous_count. Live, ready equals open and total equals
// total_sorry_tokens; here they differ, so a pill reading the wrong one changes value.
const LIVE_SDB = {
  generated: '2026-10-31T20:01:33', session: 1026, meta: { vacuous_count: 0 },
  stats: {
    total: 9, open: 8, orphaned: 1, total_sorry_tokens: 11, done: 650, done_historical: 822,
    provenance_census: { present: 667, axiomatized: 2, vanished: 133, missing: 23, unverifiable: 0 },
    vacuous: 3, ready: 7, blocked: 4, stuck: 5, permanent: 32, in_progress: 6,
    phases: { 0: { open: 0, done: 58, open_tokens: 0, done_tokens: 58 }, 10: { open: 30, done: 14, open_tokens: 30, done_tokens: 14 } },
    done_scanner_raw: 664, done_source: 'classify-proof-kind.py'
  },
  derived_bounds: { count: 2389, items: [], files_with: 139, files_total: 142, core_count: 561, wave_w_count: 970, wave_s_count: 858, wave_count: 1828 }
};
const TOTALS = { nDecl: 100, proved: 70, axioms: 5, emp: 9, derived: 4, sorryKinds: { open: 2, permanent: 3, tainted: 1 } };
{
  eq(headerCounts(TOTALS, LIVE_SDB),
    { proved: 650, provedUnit: 'closed sorrys still in source', openSorrys: 8, openSource: 'sorry-db', frontierSecond: 7, frontierSecondUnit: 'ready',
      axiomCount: 5, empCount: 9, derivedCount: 2389, derivedUnit: 'derived bounds (sorry-db)', honestyScore: '650 / 653' },
    'header counts with the live sorry-db stats (derived = derived_bounds.count, not its key count)');
  eq(headerCounts(TOTALS, {}),
    { proved: 70, provedUnit: 'proved atlas theorems', openSorrys: 2, openSource: 'atlas', frontierSecond: 3, frontierSecondUnit: 'permanent',
      axiomCount: 5, empCount: 9, derivedCount: 4, derivedUnit: 'derived-role declarations', honestyScore: null },
    'header counts without stats: proved theorems, open (not all) sorries, permanent named as permanent, the derived role');
  const mixed = headerCounts(TOTALS, { stats: { done: 650, open: 8 } });
  eq([mixed.frontierSecond, mixed.frontierSecondUnit], [3, 'permanent'], 'FRONTIER without stats.ready shows the atlas permanent count under its own word');
  eq(headerCounts({ ...TOTALS, axioms: 0 }, { derived_bounds: { items: [] } }).axiomCount, 0, 'zero axioms reads 0, no fallback');
  eq(headerCounts({ ...TOTALS }, { derived_bounds: { items: [] } }).derivedCount, 4, 'derived_bounds without a count falls back to the derived role');
  eq(headerCounts(null, null), { proved: null, provedUnit: 'proved atlas theorems', openSorrys: null, openSource: 'atlas', frontierSecond: null, frontierSecondUnit: 'permanent',
    axiomCount: null, empCount: null, derivedCount: null, derivedUnit: 'derived-role declarations', honestyScore: null }, 'no atlas, no state: nothing invented');
  // an atlas without the empirical layer: atlasTotals holds emp and derived as null
  const noLayer = headerCounts({ ...TOTALS, emp: null, derived: null }, { stats: { done: 650, open: 8, ready: 7, vacuous: 3 } });
  eq([noLayer.empCount, noLayer.derivedCount, noLayer.derivedUnit, noLayer.axiomCount], [null, null, 'derived-role declarations', 5], 'no empirical layer: the empirical and derived-role counts are null, never 0');
}
const LIVE_STATE = { sessionCount: 100, contextUsage: { used: 7, total: 10, pct: 75, updated_at: '2026-11-01T03:16:09Z' }, state: { sorry_db: LIVE_SDB },
  universeMetrics: {
    spectral: { spectral_gap: 0, first_positive_eigenvalue: 0.0104, largest_component_gap: 0.0207, von_neumann_ratio: 0.912, node_count: 621 },
    kolmogorov: { overall_ratio: 0.25, avg_density: 469.7, total_raw: 32441999, total_compressed: 8324783, weighted_density: 324.8 }
  } };
// distinct values where two fields could be confused: detector_count vs
// reports_present (equal live), actionable vs total_findings, the payload's own
// caveat says to read actionable
const LIVE_INTEL = { rigor_suite: {
  generated: '2026-11-01T01:51:24Z', detector_count: 9, reports_present: 7,
  by_severity: { critical: 3, high: 129, medium: 250, low: 236, informational: 490 },
  total_findings: 1108, actionable: 132, families: { physics: 81, honesty: 51 }, selftests_passed: null, selftests_total: null,
  caveat: 'total_findings sums heterogeneous detectors and is not a quality score; `actionable` (critical + high) is the number to read.'
} };
{
  eq(hudMetrics(LIVE_STATE, LIVE_INTEL), { session: 1026, contextPct: 75, lambda2: 0, gzipRatio: 4, rigorActionable: 132, rigorDetectors: 9 },
    'HUD readings from the payloads (λ₂ is the producer spectral_gap, the session is the sorry-db one, not sessionCount)');
  eq(hudMetrics({ universeMetrics: { spectral: { lambda2: 0.25, spectral_gap: 0 } }, contextUsage: { percent: 12, pct: 75 } }, {}).lambda2, 0.25, 'a published lambda2 wins over spectral_gap');
  eq(hudMetrics({ contextUsage: { percent: 12, pct: 75 } }, {}).contextPct, 12, 'context: percent wins over pct');
  eq(hudMetrics({ universeMetrics: { spectral: { algebraic_connectivity: 0.5, spectral_gap: 0 } } }, {}).lambda2, 0.5, 'λ₂: algebraic_connectivity wins over spectral_gap');
  eq([hudMetrics({ sorry_db: { session: 900 } }, null).session, hudMetrics({ state: { sorry_db: { session: 901 } }, sorry_db: { session: 900 } }, null).session], [900, 901], 'the session from a top-level sorry_db, or the nested state one when both are there');
  eq(hudMetrics(null, null), { session: null, contextPct: null, lambda2: null, gzipRatio: null, rigorActionable: null, rigorDetectors: null }, 'no payload, no readings');
  eq(hudMetrics({ universeMetrics: { kolmogorov: { overall_ratio: 0 } } }, { rigorLadder: { activeDetectors: '9/9' } }), { session: null, contextPct: null, lambda2: null, gzipRatio: null, rigorActionable: null, rigorDetectors: null }, 'a zero ratio and an unknown rigor field read as nothing');
  eq([1026, '1011', '', null, undefined, 0, 'abc', 's12', -3].map(sessionTag), ['s1026', 's1011', '—', '—', '—', '—', '—', '—', '—'], 'sessionTag: a session number or a dash');
  const pill = (pills, id) => pills.find((p) => p.id === id);
  const live = headerPills({ counts: headerCounts(TOTALS, LIVE_SDB), hud: hudMetrics(LIVE_STATE, LIVE_INTEL), atlasCount: 31252, drawnDecl: 31252, msCount: 621 });
  eq(live.map((p) => p.id), ['atlas', 'proved', 'frontier', 'axioms', 'empirical', 'derived', 'honesty', 'rigor', 'structure', 'resources', 'roadmap'], 'eleven pills, in order');
  eq(live.map((p) => [p.val, p.sub]), [
    ['31,252 + 621', 'declarations + graph nodes'], ['650', 'closed sorrys still in source'], ['8 open', '7 ready'], ['5', 'project axioms'],
    ['9', 'world-coupled declarations'], ['2,389', 'derived bounds (sorry-db)'], ['650 / 653', 'closed / closed + vacuous'],
    ['132', 'actionable · 9 detectors'], ['λ₂ 0.000', 'Gzip 4.00x'], ['s1026', 'Ctx 75%'], ['Phases 0–11', 'Millennium Arc']
  ], 'pill values and the unit each counts (live-shaped payloads)');
  for (const p of live) ok(typeof p.title === 'string' && p.title.length > 10, 'pill ' + p.id + ' says where its number comes from');
  // stats.done is the present count (scripts/_sorry_stats.py), not every closed record
  ok(/still in the source/.test(pill(live, 'proved').title) && /done_historical/.test(pill(live, 'proved').title), 'PROVED title: closed sorrys whose declaration is still in the source, stale ones elsewhere');
  ok(/sorry-db dependency graph/.test(pill(live, 'structure').title) && /Lean sources/.test(pill(live, 'structure').title), 'STRUCTURE title names the graph λ₂ is taken over and what is gzipped');
  // each title names the source its number came from, on both branches
  const statless = headerPills({ counts: headerCounts(TOTALS, {}), hud: hudMetrics(null, null), atlasCount: 31252, drawnDecl: 31252, msCount: 621 });
  const SOURCE = { proved: [/sorry_db\.stats\.done/, /no sorry-db stats were loaded/], frontier: [/\(sorry_db\.stats\)/, /no sorry-db stats were loaded/],
    derived: [/sorry_db\.derived_bounds\.count/, /derived empirical role/] };
  for (const [id, [withStats, without]] of Object.entries(SOURCE)) {
    ok(withStats.test(pill(live, id).title) && !without.test(pill(live, id).title), id + ' title with sorry-db stats names them: ' + pill(live, id).title);
    ok(without.test(pill(statless, id).title) && !withStats.test(pill(statless, id).title), id + ' title without stats says so: ' + pill(statless, id).title);
  }
  ok(/rigor_suite\.actionable/.test(pill(live, 'rigor').title) && /contextUsage/.test(pill(live, 'resources').title) && /sorry_db\.stats\.done and \.vacuous/.test(pill(live, 'honesty').title), 'RIGOR, TELEMETRY and HONESTY titles name their fields');
  const bare = headerPills({ counts: headerCounts(null, null), hud: hudMetrics(null, null), atlasCount: null, drawnDecl: 0, msCount: null });
  eq(bare.map((p) => [p.val, p.sub]), [
    ['— + —', 'declarations + graph nodes'], ['—', 'proved atlas theorems'], ['— open', '— permanent'], ['—', 'project axioms'],
    ['—', 'world-coupled declarations'], ['—', 'derived-role declarations'], ['—', 'closed / closed + vacuous'],
    ['—', 'actionable findings'], ['λ₂ —', 'Gzip —'], ['—', 'Ctx —'], ['Phases 0–11', 'Millennium Arc']
  ], 'with no data every pill shows a dash, never an invented number');
  const bareText = JSON.stringify(bare.map((p) => [p.val, p.sub]));
  for (const invented of ['9/9', '0.418', '3.77', '34%', '1001', '652', '1549', '21,747', '580']) ok(!bareText.includes(invented), 'no invented fallback ' + invented + ' in the pills');
  eq(pill(headerPills({ counts: headerCounts(TOTALS, {}), hud: hudMetrics(null, null), atlasCount: 31252, drawnDecl: 29455, msCount: 621 }), 'atlas').sub, '29,455 of 31,252 drawn', 'a capped view says how many are drawn');
  // a degraded boot: the atlas without a graph, an empty graph, a layer-less atlas
  const noGraph = headerPills({ counts: headerCounts(TOTALS, {}), hud: hudMetrics(null, null), atlasCount: 31252, drawnDecl: 31252, msCount: null });
  eq([pill(noGraph, 'atlas').val, pill(headerPills({ counts: headerCounts(TOTALS, {}), hud: hudMetrics(null, null), atlasCount: 31252, drawnDecl: 31252, msCount: 0 }), 'atlas').val],
    ['31,252 + —', '31,252 + 0'], 'no graph arrived prints a dash; a graph that arrived empty prints 0');
  const layerless = headerPills({ counts: headerCounts({ ...TOTALS, emp: null, derived: null }, {}), hud: hudMetrics(null, null), atlasCount: 100, drawnDecl: 100, msCount: 621 });
  eq(['empirical', 'derived'].map((id) => [pill(layerless, id).val, pill(layerless, id).sub]), [['—', 'world-coupled declarations'], ['—', 'derived-role declarations']], 'an atlas without the empirical layer: EMPIRICAL and DERIVED print a dash');
}

// ---- filters, the stat lenses and what they light
const BODY = {
  atlasProved: { type: 'atlas', isProved: true, isSorry: false, isAxiom: false, restsOnAxiom: false, isEmp: false, emp: null, honestyBucket: 'substantive', trust: T.KERNEL_PURE, region: 2, fanIn: 3, fanOut: 30, isHeadline: false },
  atlasSorry: { type: 'atlas', isProved: false, isSorry: true, isAxiom: false, restsOnAxiom: false, isEmp: false, emp: null, honestyBucket: 'sorry', trust: T.SORRY, region: 0, fanIn: 20, fanOut: 0, isHeadline: true },
  atlasAxiom: { type: 'atlas', isProved: false, isSorry: false, isAxiom: true, restsOnAxiom: true, isEmp: false, emp: null, honestyBucket: 'axiom', trust: T.PHYSICS_STANDARD, region: 1, fanIn: 9, fanOut: 2, isHeadline: false },
  atlasEmp: { type: 'atlas', isProved: true, isSorry: false, isAxiom: false, restsOnAxiom: false, isEmp: true, emp: { role: R.derived }, honestyBucket: 'empirical', trust: T.KERNEL_PURE, region: 1, fanIn: 0, fanOut: 12, isHeadline: false },
  atlasQuiet: { type: 'atlas', isProved: false, isSorry: false, isAxiom: false, restsOnAxiom: false, isEmp: false, emp: { role: R.datum_record }, honestyBucket: 'structural', trust: T.UNCENSUSED, region: 1, fanIn: 1, fanOut: 1, isHeadline: false },
  nodeReady: { type: 'milestone', isProved: false, isSorry: true, isAxiom: false, restsOnAxiom: true, isEmp: false, emp: undefined, honestyBucket: 'sorry', trust: undefined, region: 2, fanIn: 2, fanOut: 2, isHeadline: true, nodeStatus: 'ready', statusName: 'ready', phase: 3 },
  nodeDone: { type: 'milestone', isProved: true, isSorry: false, isAxiom: false, restsOnAxiom: false, isEmp: false, emp: undefined, honestyBucket: 'milestone', trust: undefined, region: 0, fanIn: 16, fanOut: 1, isHeadline: true, nodeStatus: 'done', statusName: 'done', phase: 3 },
  star: { type: 'star', isProved: false, isSorry: false, isAxiom: false, restsOnAxiom: false, isEmp: false, honestyBucket: 'bedrock', trust: undefined, region: -1, fanIn: 40, fanOut: 0, isHeadline: false }
};
const BODIES = Object.values(BODY);
const lit = (f) => Object.keys(BODY).filter((k) => f(BODY[k]));
{
  const pick = (f) => synthC.map((c, i) => [i, f(c)]).filter(([, v]) => v).map(([i]) => i);
  const want = (pred) => CASES.map((c, i) => [i, pred(c[0], c[1])]).filter(([, v]) => v).map(([i]) => i);
  eq(pick(LENS_FILTER.proved), want((r, bucket) => PROVED_NAMES.includes(STATUS_NAMES[r.st]) && bucket !== 'sorry'), 'PROVED lens lights proved statuses only (no axiom, definition, vacuous, tainted or unknown)');
  eq(pick(LENS_FILTER.frontier), want((r) => SORRY_NAMES.includes(STATUS_NAMES[r.st]) || (r.trust === T.SORRY && r.st !== ST.AXIOM)), 'FRONTIER lens lights sorries');
  eq(pick(LENS_FILTER.axioms), want((r) => r.st === ST.AXIOM || r.kind === K.axiom || L2_L5.includes(r.trust ?? T.KERNEL_PURE)), 'AXIOMS lens lights axioms and the L2..L5 cone');
  eq(pick(LENS_FILTER.empirical), want((r) => r.role !== undefined && !QUIET_ROLE_NAMES.includes(EMP_ROLE_NAMES[r.role])), 'EMPIRICAL lens lights lit roles, never datum_record or framework');
  eq(pick(LENS_FILTER.derived), want((r) => r.role === R.derived), 'DERIVED lens lights the derived role only');
  eq(LENS_FILTER.axioms({ isAxiom: false, restsOnAxiom: false, trust: T.PHYSICS_STANDARD }), false, 'AXIOMS lens reads restsOnAxiom, not raw trust');
  eq(lit(LENS_FILTER.proved), ['atlasProved', 'atlasEmp', 'nodeDone'], 'PROVED lens on bodies: proved declarations and closed graph nodes, never stars');
  eq(lit(LENS_FILTER.frontier), ['atlasSorry', 'nodeReady'], 'FRONTIER lens on bodies');
  eq(lit(LENS_FILTER.axioms), ['atlasAxiom', 'nodeReady'], 'AXIOMS lens on bodies');
  eq(lit(LENS_FILTER.empirical), ['atlasEmp'], 'EMPIRICAL lens on bodies: a quiet role is not lit');
  eq(lit(LENS_FILTER.structure), ['atlasSorry', 'atlasAxiom', 'nodeReady', 'nodeDone', 'star'], 'structure lens: fan-in >= 8 (what rests on it, never what it rests on) or a graph node');
  ok(/rest on each/.test(STAT_LENS.structure.label) && !/fan-out/i.test(STAT_LENS.structure.label), 'the structure lens names its unit: statements resting on each hub');
  ok(/graph nodes with a sorry-db axiom count/.test(STAT_LENS.axioms.label), 'the AXIOMS lens names the graph nodes it lights by their sorry-db axiom count');
  eq(lit(LENS_FILTER.roadmap), ['atlasSorry', 'nodeReady', 'nodeDone'], 'roadmap lens: graph nodes and milestone-file declarations');
  eq(lit(bucketFilter('sorry')), ['atlasSorry'], 'bucket click lights atlas declarations only (the drawer counts are atlas counts)');
  eq(lit(trustFilter(T.KERNEL_PURE)), ['atlasProved', 'atlasEmp'], 'trust click lights atlas declarations only, never trust-less nodes or stars');
  eq(lit(trustFilter(T.UNCENSUSED)), ['atlasQuiet'], 'trust click on 255 lights 255, not unstratified');
  eq(lit(regionFilter(0)), ['atlasSorry', 'nodeDone'], 'continent click lights its region; stars have none');
  eq(lit(phaseFilter(3)), ['nodeReady', 'nodeDone'], 'phase click lights graph nodes of that phase');
  eq(lit(phaseFilter(0)), [], 'phase 0 lights no body without a phase');
  for (const k of ['proved', 'frontier', 'axioms', 'empirical', 'derived', 'structure', 'roadmap']) ok(STAT_LENS[k].filter === LENS_FILTER[k], 'pill ' + k + ' opens LENS_FILTER.' + k);
  eq(['atlas', 'proved', 'frontier', 'axioms', 'empirical', 'derived', 'honesty', 'rigor', 'structure', 'roadmap'].map((k) => STAT_LENS[k].lens || STAT_LENS[k].geometry),
    ['pillars', 'honesty', 'frontier', 'trust', 'empirical', 'pillars', 'honesty', 'honesty', 'frontier', 'bridge'], 'each pill switches to its lens (roadmap to the bridge geometry)');
  eq(['atlas', 'honesty', 'rigor'].map((k) => [STAT_LENS[k].filter, STAT_LENS[k].label]), [[null, ''], [null, ''], [null, '']], 'unfiltered pills clear the filter');
  ok(/theorems/.test(STAT_LENS.proved.label) && /graph nodes/.test(STAT_LENS.proved.label) && !/\d/.test(STAT_LENS.proved.label), 'the PROVED lens names its unit (theorems and graph nodes), not the pill count');
  eq(litSummary(BODIES, LENS_FILTER.proved), { atlas: 2, milestone: 1, star: 0 }, 'litSummary counts each body kind');
  eq(litText(litSummary(BODIES, LENS_FILTER.proved)), 'lit: 2 atlas declarations + 1 graph node', 'litText: the lens names its own count and unit');
  eq(litText(litSummary(BODIES, LENS_FILTER.structure)), 'lit: 2 atlas declarations + 2 graph nodes + 1 bedrock star', 'litText names stars too');
  eq([litText(litSummary(BODIES, () => false)), litSummary(BODIES, null)], ['lit: nothing', { atlas: 0, milestone: 0, star: 0 }], 'nothing lit, no filter');
  const dl = drawerLists(BODIES, 1);
  eq([dl.open.map((b) => b === BODY.nodeReady), dl.openTotal, dl.empirical.map((b) => b === BODY.atlasEmp), dl.empiricalTotal], [[true], 2, [true], 1], 'drawer chips: open graph nodes first, limited, with the full counts');
  const all = drawerLists(BODIES, 32);
  eq([all.open.map((b) => Object.keys(BODY).find((k) => BODY[k] === b)), all.openTotal, all.empirical.length, all.empiricalTotal], [['nodeReady', 'atlasSorry'], 2, 1, 1], 'drawer chips: open graph nodes, then sorry declarations, never closed nodes; a quiet role is no empirical chip');
  eq(phaseCounts([{ phase: 0 }, { phase: 3 }, { phase: 3 }, { phase: null }, { phase: 12 }, { phase: 11 }]), [1, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 1], 'phase strip: a node with no phase is counted nowhere');
  eq([phaseCounts(null), phaseCounts([])], [new Array(12).fill(null), new Array(12).fill(0)], 'phase strip: no graph counts nothing (dashes), an empty graph counts zeros');
  // where the graph comes from: the nested sorry-db, a top-level sorry-db, a top-level list, or nowhere
  const nodesA = [{ id: 'a' }], nodesB = [{ id: 'b' }];
  eq([graphNodesOf({ state: { sorry_db: { nodes: nodesA } }, nodes: nodesB }), graphNodesOf({ sorry_db: { nodes: nodesA } }), graphNodesOf({ nodes: nodesB }), graphNodesOf({ state: { sorry_db: { nodes: [] } } })],
    [nodesA, nodesA, nodesB, []], 'graphNodesOf: state.sorry_db.nodes first, else a top-level list; an empty list is a graph with no nodes');
  eq([graphNodesOf(null), graphNodesOf({}), graphNodesOf({ state: { sorry_db: { stats: { open: 8 } } } }), graphNodesOf({ nodes: { 0: { id: 'a' } } }), graphNodesOf({ lite: true, events: [] })],
    [null, null, null, null, null], 'graphNodesOf: no node list (no state, no sorry_db.nodes, a non-array, a lite payload) is null, never an empty graph');
}

// ---- colours, altitude, badges
function de2000(c1, c2) {
  const lin = (c) => (c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4));
  const lab = ([r, g, b]) => {
    r = lin(r); g = lin(g); b = lin(b);
    const f = (t) => (t > 216 / 24389 ? Math.cbrt(t) : (24389 / 27 * t + 16) / 116);
    const x = f((0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047), y = f(0.2126 * r + 0.7152 * g + 0.0722 * b), z = f((0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883);
    return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
  };
  const [L1, a1, b1] = lab(c1), [L2, a2, b2] = lab(c2), rad = Math.PI / 180, p7 = (v) => Math.pow(v, 7);
  const Cb = (Math.hypot(a1, b1) + Math.hypot(a2, b2)) / 2, G = 0.5 * (1 - Math.sqrt(p7(Cb) / (p7(Cb) + p7(25))));
  const a1p = (1 + G) * a1, a2p = (1 + G) * a2, C1p = Math.hypot(a1p, b1), C2p = Math.hypot(a2p, b2);
  const hue = (a, b) => (a === 0 && b === 0 ? 0 : ((Math.atan2(b, a) / rad) + 360) % 360);
  const h1 = hue(a1p, b1), h2 = hue(a2p, b2);
  let dh = 0; if (C1p * C2p !== 0) { dh = h2 - h1; if (dh > 180) dh -= 360; else if (dh < -180) dh += 360; }
  const dH = 2 * Math.sqrt(C1p * C2p) * Math.sin(dh * rad / 2), Lb = (L1 + L2) / 2, Cbp = (C1p + C2p) / 2;
  let hb = h1 + h2; if (C1p * C2p !== 0) { if (Math.abs(h1 - h2) > 180) hb += (h1 + h2 < 360) ? 360 : -360; hb /= 2; }
  const Tt = 1 - 0.17 * Math.cos((hb - 30) * rad) + 0.24 * Math.cos(2 * hb * rad) + 0.32 * Math.cos((3 * hb + 6) * rad) - 0.20 * Math.cos((4 * hb - 63) * rad);
  const Rt = -Math.sin(2 * 30 * Math.exp(-Math.pow((hb - 275) / 25, 2)) * rad) * 2 * Math.sqrt(p7(Cbp) / (p7(Cbp) + p7(25)));
  const Sl = 1 + 0.015 * Math.pow(Lb - 50, 2) / Math.sqrt(20 + Math.pow(Lb - 50, 2)), Sc = 1 + 0.045 * Cbp, Sh = 1 + 0.015 * Cbp * Tt;
  return Math.sqrt(Math.pow((L2 - L1) / Sl, 2) + Math.pow((C2p - C1p) / Sc, 2) + Math.pow(dH / Sh, 2) + Rt * ((C2p - C1p) / Sc) * (dH / Sh));
}
function closest(cols) {
  let worst = [Infinity];
  for (let a = 0; a < cols.length; a++) for (let b = a + 1; b < cols.length; b++) {
    const d = de2000(cols[a][1], cols[b][1]);
    if (d < worst[0]) worst = [d, cols[a][0], cols[b][0]];
  }
  return worst;
}
{
  ok(Math.abs(de2000([0.20, 0.84, 0.60], [0.18, 0.83, 0.75]) - 10.8) < 0.1, 'CIEDE2000 reproduces the reviewed 10.8 (old emerald vs old teal)');
  ok(Math.abs(de2000([0.22, 0.78, 0.98], [0.45, 0.82, 0.92]) - 7.1) < 0.1, 'CIEDE2000 reproduces the reviewed 7.1 (old kernel-pure vs old compiler-trusted)');
  // every body kind can sit beside every other in the honesty lens: buckets, closed graph nodes, bedrock stars
  const keys = BUCKETS.concat(['milestone', 'bedrock']);
  for (const k of keys) ok(Array.isArray(HONESTY_PALETTE[k]), 'bucket ' + k + ' has a colour');
  const wb = closest(keys.map((k) => [k, bucketColor(k)]));
  ok(wb[0] >= 20, 'bucket, graph-node and star colours pairwise CIEDE2000 >= 20 (closest ' + wb[1] + '/' + wb[2] + ' ' + wb[0].toFixed(1) + ')');
  eq(bucketColor('no-such-bucket'), bucketColor('unknown'), 'an unknown bucket draws grey');
  for (const t of TRUST_ORDER) ok(Array.isArray(TRUST_PALETTE[t]), 'TRUST ' + trustLabel(t) + ' has a colour');
  // every TRUST value can sit beside every other in the trust lens, beside the
  // grey of a graph node (no trust data) and beside a bedrock star (stars keep
  // their colour in every lens): all of them pairwise >= 20
  const wt = closest(TRUST_ORDER.map((t) => [trustLabel(t), trustColor(t)]).concat([['no trust data', trustColor(undefined)], ['bedrock star', lensColor('trust', { type: 'star' }, {})]]));
  ok(wt[0] >= 20, 'trust colours, the no-trust grey and the star colour pairwise CIEDE2000 >= 20 (closest ' + wt[1] + '/' + wt[2] + ' ' + wt[0].toFixed(1) + ')');
  for (const t of [undefined, null, 99]) {
    eq(trustColor(t), bucketColor('unknown'), 'trust ' + t + ' draws unknown grey');
    ok(trustColor(t).join() !== trustColor(T.KERNEL_PURE).join(), 'trust ' + t + ' never draws as kernel-pure');
  }
  eq(TRUST_ORDER.map(trustAltitude), [0, 1, 2, 3, 4, 5, 6, 7, 7], 'strata tiers: the trust ladder, UNCENSUSED beside UNSTRATIFIED');
  eq([trustAltitude(undefined), trustAltitude(99)], [7, 7], 'absent or unknown trust sits on the no-evidence tier, not kernel-pure or sorry');
  const css = bucketBadgeCss();
  for (const k of BUCKETS.concat(['milestone', 'bedrock'])) {
    eq(badgeClass(k), 'hb hb-' + k, 'badge class for ' + k);
    const rgb = bucketColor(k).map((v) => Math.round(v * 255)).join(', ');
    ok(css.includes('.hb-' + k + ' { background: rgba(' + rgb + ', 0.2); color: rgba(' + rgb + ', 1); }'), 'badge CSS for ' + k + ' is its bucket colour');
  }
  eq(badgeClass('nonsense'), 'hb hb-unknown', 'an unknown bucket gets the unknown badge');
  ok(/\.hb-trust \{/.test(css), 'the trust badge has its own neutral class');
  eq(['substantive', 'carriesAxiom', 'compilerTrusted', 'structural', 'empirical', 'sorry', 'axiom', 'conditional', 'uncensused']
    .map((b) => dockBadgeText({ honestyBucket: b, badge: 'B', fanOut: 3, fanIn: 9 })),
  ['B · rests on 3', 'B · rests on 3', 'B · rests on 3', 'B · rests on 3', 'B', 'B', 'B', 'B', 'B'], 'dock badge says what proved and structural lines rest on (fan-out, in the Atlas\'s words), nothing else');
}
// ---- lens colours, the timelapse
{
  const ctx = { nRegions: 13, session: 500 };
  const col = (mode, k) => lensColor(mode, BODY[k], ctx).join();
  for (const mode of ['honesty', 'trust', 'empirical', 'frontier', 'pillars', 'timelapse', 'other']) eq(col(mode, 'star'), bucketColor('bedrock').join(), 'a star draws bedrock in the ' + mode + ' lens');
  for (const k of ['atlasProved', 'atlasSorry', 'atlasAxiom', 'atlasEmp', 'atlasQuiet', 'nodeReady', 'nodeDone']) {
    eq(col('honesty', k), bucketColor(BODY[k].honestyBucket).join(), 'honesty lens colours ' + k + ' by its bucket');
    eq(col('trust', k), trustColor(BODY[k].trust).join(), 'trust lens colours ' + k + ' by its trust');
    eq(col('pillars', k), regionColor(BODY[k].region, 13).join(), 'pillars lens colours ' + k + ' by its region over the atlas region count');
  }
  eq(col('trust', 'nodeDone'), bucketColor('unknown').join(), 'a graph node has no trust: grey in the trust lens');
  eq([lensColor('pillars', { type: 'atlas', region: 10 }, ctx).join(), lensColor('pillars', { type: 'atlas', region: 1 }, ctx).join()], [regionColor(10, 13).join(), regionColor(1, 13).join()], 'pillars lens: region 10 of 13 is its own continent colour, not region 1');
  const EMP_GOLD = '0.98,0.82,0.2', EMP_SORRY = '0.92,0.32,0.46', EMP_DIM = '0.18,0.3,0.48';
  eq(['atlasEmp', 'atlasSorry', 'atlasQuiet', 'atlasProved', 'nodeReady'].map((k) => col('empirical', k)), [EMP_GOLD, EMP_SORRY, EMP_DIM, EMP_DIM, EMP_SORRY], 'empirical lens: lit roles gold, sorries crimson, a quiet role dim');
  const READY = '0.18,0.96,0.58', OPEN = '0.98,0.32,0.45', HUB = '0.98,0.78,0.22', DIM = '0.18,0.38,0.58';
  eq(['nodeReady', 'atlasSorry', 'nodeDone', 'atlasProved', 'atlasAxiom'].map((k) => col('frontier', k)), [READY, OPEN, HUB, DIM, DIM], 'frontier lens: a ready node green, other sorries crimson, hubs (fan-in >= 15) gold');
  eq(lensColor('frontier', { ...BODY.atlasSorry, statusName: 'ready', nodeStatus: undefined }, ctx).join(), OPEN, 'frontier lens reads the graph-node status, not statusName');
  eq(lensColor('other', BODY.atlasProved, ctx), [0.35, 0.65, 0.95], 'a lens Argon does not know draws the plain colour');
  eq([bodySession({ sorryClosed: 900, birth: 100 }), bodySession({ sorryClosed: null, birth: 100 }), bodySession({ sorryClosed: null, birth: null })], [900, 100, null], 'a body is dated by its closed sorry, else its file origin');
  eq([{ birth: 600 }, { birth: 490 }, { birth: 482 }, { birth: 400 }, {}].map((b) => timelapseState(b, 500)), ['unborn', 'new', 'new', 'born', 'undated'], 'timelapse states at session 500');
  const tl = (b) => [lensColor('timelapse', { type: 'atlas', region: 3, ...b }, ctx).join(), lensVisible('timelapse', { type: 'atlas', ...b }, ctx)];
  eq([tl({ birth: 600 }), tl({ birth: 490 }), tl({ birth: 100 }), tl({})], [
    ['0.12,0.16,0.26', false], ['1,0.92,0.38', true], [regionColor(3, 13).join(), true], [regionColor(3, 13).join(), true]
  ], 'timelapse: unborn hidden, just born yellow, born and undated in their region colour');
  eq([lensVisible('honesty', { type: 'atlas', birth: 900 }, ctx), lensVisible('timelapse', { type: 'star' }, ctx), lensVisible('timelapse', { type: 'star', birth: 900 }, ctx)], [true, true, true], 'only the timelapse hides, and never a star');
  eq([sessionMax([{ birth: 100 }, { sorryClosed: 900, birth: 50 }, {}], 1026), sessionMax([{ birth: 100 }], undefined), sessionMax([{}], null)], [1026, 100, null], 'the newest session on record, or none');
}

// ---- regions, sectors, angles, altitude, the body budget
{
  eq([regionOf(0, 13), regionOf(12, 13), regionOf(13, 13), regionOf(NONE_U8, 13), regionOf(9, 9)], [0, 12, -1, -1, -1], 'regionOf: below R, else none');
  const cols = Array.from({ length: 13 }, (_, r) => regionColor(r, 13).map((v) => v.toFixed(3)).join());
  eq(new Set(cols).size, 13, '13 regions get 13 colours (no wrap at 9)');
  ok(regionColor(9, 13).join() !== regionColor(0, 13).join(), 'region 9 is not drawn as region 0');
  eq(regionColor(-1, 13), bucketColor('unknown'), 'no region draws grey');
  // a continent is the colour /atlas draws it: the dark half of --atlas-region-N
  const theme = readFileSync(join(ROOT, 'dashboard/src/styles/theme.js'), 'utf8');
  const atlasHex = Array.from({ length: 13 }, (_, r) => { const m = new RegExp('--atlas-region-' + r + ':\\s*light-dark\\(#[0-9a-f]{6},\\s*(#[0-9a-f]{6})\\)', 'i').exec(theme); return m ? m[1].toLowerCase() : null; });
  eq(REGION_HEX, atlasHex, 'region colours are /atlas\'s --atlas-region-0..12 (dark half)');
  const hex = (rgb) => '#' + rgb.map((v) => Math.round(v * 255).toString(16).padStart(2, '0')).join('');
  eq(Array.from({ length: 13 }, (_, r) => hex(regionColor(r, 13))), REGION_HEX, 'regionColor draws those tokens for a 13-region atlas');
  // regions are laid out in index order round the circle, so r and r + 1 (and 12 and 0) touch
  const adj = Array.from({ length: 13 }, (_, r) => [r, (r + 1) % 13, de2000(regionColor(r, 13), regionColor((r + 1) % 13, 13))]).sort((a, b) => a[2] - b[2])[0];
  ok(adj[2] >= 15, 'neighbouring continents CIEDE2000 >= 15 apart (closest ' + adj[0] + '/' + adj[1] + ' ' + adj[2].toFixed(1) + ')');
  eq(new Set(Array.from({ length: 14 }, (_, r) => regionColor(r, 14).map((v) => v.toFixed(3)).join())).size, 14, 'more regions than tokens: R distinct hues');
  eq(regionColor(0, 14).map((v) => +v.toFixed(3)), [0.888, 0.312, 0.312], 'the fallback hue wheel: saturation 0.72, lightness 0.60');
  // RANG in the atlas's frame: unequal widths, region 0 starting at 12 o'clock (-pi/2)
  const fake = { R: 3, S: { RANG: new Float32Array([-Math.PI / 2, 0.2, 0.2, 2.5, 2.5, -Math.PI / 2 + TAU]) } };
  const sec = regionSectors(fake, 9);
  eq(sec.map((s) => [s.a0, s.a1, s.mid].map((v) => +v.toFixed(4))), [[4.7124, 6.4832, 5.5978], [0.2, 2.5, 1.35], [2.5, 4.7124, 3.6062]], 'regionSectors: RANG sectors, normalised, unequal, starting where RANG starts');
  eq(regionSectors(null, 4).map((s) => +s.mid.toFixed(4)), [0.7854, 2.3562, 3.927, 5.4978], 'without an atlas, even sectors');
  // the producer writes start, start + width: a full turn (in float32, as the bin holds it), an empty region, a pair across the wrap
  const one = regionSectors({ R: 1, S: { RANG: new Float32Array([-Math.PI / 2, 3 * Math.PI / 2]) } }, 1)[0];
  near(one.a1 - one.a0, TAU, 'a single region spanning the full circle keeps a full turn', 1e-6);
  const empty = regionSectors({ R: 1, S: { RANG: new Float32Array([1, 1]) } }, 1)[0];
  eq([empty.a1 - empty.a0, +empty.mid.toFixed(4)], [0, 1], 'an empty region keeps zero width; its label sits where it starts');
  const wrapped = regionSectors({ R: 1, S: { RANG: [5.5, 0.5] } }, 1)[0];
  near(wrapped.a1 - wrapped.a0, TAU - 5, 'a pair written across the wrap adds a turn');
  const over = regionSectors({ R: 1, S: { RANG: [0, 7] } }, 1)[0];
  near(over.a1 - over.a0, TAU, 'a span past a full turn is drawn as one turn');
  eq([labelAngle(sec, 1), labelAngle(sec, 3), labelAngle(sec, -1)], [sec[1].mid, null, null], 'a continent label sits at its sector middle');
  // where app.js draws it (labelWorld): that angle in the bodies' frame, x = cos, z = sin
  for (const geometry of ['cosmos', 'strata', 'nebula', 'bridge']) {
    const ws = sec.map((_, r) => labelWorld(sec, r, geometry));
    eq(ws.map((w, r) => [+angDiff(Math.atan2(w[2], w[0]), sec[r].mid).toFixed(9), +Math.hypot(w[0], w[2]).toFixed(9), w[1]]),
      sec.map(() => [0, LABEL_RING, geometry === 'bridge' ? -0.34 : 0.02]), geometry + ': every continent label is drawn at its sector middle, LABEL_RING out, at its height');
  }
  eq([labelWorld(sec, 3, 'cosmos'), labelWorld(sec, -1, 'bridge'), LABEL_RING], [null, null, 1.12], 'no sector, no label position; the label ring');
  const inSec = (theta, s) => { let t = ((theta % TAU) + TAU) % TAU; if (t < s.a0) t += TAU; return t >= s.a0 && t < s.a1; };
  near(nodeAngle({ region: 1, moduleTheta: 1.0 }, sec, 0.5), 1.0, 'a graph node sits on its module angle');
  ok(Math.abs(nodeAngle({ region: 1, moduleTheta: 1.0 }, sec, 0.99) - 1.0) <= 0.03 + 1e-9, 'graph nodes of one file stay within 0.03 rad of its module');
  for (const frac of [0, 0.25, 0.5, 0.75, 0.999]) {
    ok(inSec(nodeAngle({ region: 1, moduleTheta: 3.3 }, sec, frac), sec[1]), 'a module angle outside the sector is pulled inside (frac ' + frac + ')');
    ok(inSec(nodeAngle({ region: 2, moduleTheta: null }, sec, frac), sec[2]), 'with no module angle a node spreads inside its sector (frac ' + frac + ')');
    ok(inSec(nodeAngle({ region: 0, moduleTheta: 0.05 }, sec, frac), sec[0]), 'a sector across 2pi keeps its nodes (frac ' + frac + ')');
  }
  near(nodeAngle({ region: 2, moduleTheta: null }, sec, 0.5), sec[2].mid, 'with no module angle the spread centres on the sector middle');
  near(nodeAngle({ region: 2, moduleTheta: null }, sec, 0.25) - sec[2].mid, -0.25 * 0.8 * (sec[2].a1 - sec[2].a0), 'with no module angle the spread is 80% of the sector width');
  near(nodeAngle({ region: -1 }, sec, 0.25), TAU / 4, 'a node with no region spreads round the circle, claiming none');
  eq([depthNorm(4, 4), depthNorm(2, 4), depthNorm(null, 4), depthNorm(undefined, 4), depthNorm(40, 77), depthNorm(77, 77), depthNorm(100, 77), depthNorm(3, 0)], [1, 0.5, 0, 0, 40 / 77, 1, 1, 1], 'depthNorm: depth over atlas.maxDepth');
  eq(planBodies(31252, 621, 192, 32768), { decl: 31252, milestones: 621, stars: 192, capped: false }, 'live counts (31,252 + 621 + 192) all fit');
  eq(planBodies(40000, 621, 192, 32768), { decl: 31955, milestones: 621, stars: 192, capped: true }, 'an atlas past the budget squeezes declarations only');
  eq(planBodies(32000, 2000, 192, 32768), { decl: 31552, milestones: 1024, stars: 192, capped: true }, 'graph nodes keep a 1,024 reserve');
  eq(planBodies(0, 621, 0, 32768), { decl: 0, milestones: 621, stars: 0, capped: false }, 'no atlas: graph nodes only, no invented stars');
  eq(planBodies(100, 3000, 2000, 32768), { decl: 100, milestones: 3000, stars: 1024, capped: true }, 'stars stop at 1,024 (STAR_CAP), and that counts as capped');
  eq(planBodies(0, 5000, 0, 32768).milestones, 5000, 'graph nodes take the room declarations leave, past the 1,024 reserve');
  eq(planBodies(10, 0, 1500, 32768).capped, true, 'stars left out make the view capped');
  for (const [d, m, s] of [[40000, 3000, 2000], [100, 100000, 5000], [32768, 0, 0]]) {
    const p = planBodies(d, m, s, 32768);
    ok(p.decl + p.milestones + p.stars <= 32768, 'budget never exceeds MAX_BODIES for ' + [d, m, s]);
  }
}

// ---- body records, their look, edges and layout
// A two-declaration atlas with every sentinel: decl 0 a sorry closed in session
// 1020 with no module, line or depth; decl 1 a headline theorem in module 0.
const MINI = {
  nDecl: 2, N: 3, R: 2, M: 1, world: { R_MAX: 1000 },
  S: { MODL: new Uint16Array([NONE_U16, 0, NONE_U16]), REGN: new Uint8Array([1, 0, NONE_U8]), DPTH: new Uint8Array([NONE_U8, 6, NONE_U8]),
    HGHT: new Uint8Array([NONE_U8, 2, NONE_U8]), FANI: new Uint16Array([0, 4, 9]), FANO: new Uint16Array([7, 0, 0]),
    BRTH: new Uint16Array([0, 300, 0]), PROV: new Uint16Array([1020, 0, 0]), LINE: new Uint16Array([0, 12, 0]), MREG: new Uint8Array([0]),
    RANG: new Float32Array([0, Math.PI, Math.PI, TAU]) },
  name: (i) => ['A.closed', 'B.thm', 'Real'][i], moduleFile: () => 'PhysProof/B/Mod.lean', regionName: (r) => ['North', 'South'][r] || 'Mathematical Bedrock',
  polar: (i) => [[500, 4.0], [250, 1.0], [10, 0]][i], modulePolar: () => [400, 1.2], citers: (i) => (i === 2 ? 9 : 0)
};
{
  const cs = [{ ...synthC[3], trust: T.SORRY, trustLabel: 'sorry' }, synthC[18]];
  const b0 = atlasBody(MINI, 0, cs[0]), b1 = atlasBody(MINI, 1, cs[1]);
  const COPIED = ['isSorry', 'sorryKind', 'isAxiom', 'restsOnAxiom', 'isProved', 'isEmp', 'isHeadline', 'honestyBucket', 'badge', 'emp', 'trust', 'kindName', 'statusName'];
  for (const [b, c, n] of [[b0, cs[0], 0], [b1, cs[1], 1]]) {
    for (const f of COPIED) eq(b[f], c[f], 'atlasBody #' + n + ' copies ' + f + ' from classifyDecl');
    eq(b.trustName, c.trustLabel, 'atlasBody #' + n + ' trustName is the classification trust label');
    for (const f of ['status', 'kind', 'flags', 'hasSorryRecord']) ok(!(f in b), 'atlasBody #' + n + ' carries no raw ' + f + ' byte');
  }
  eq([b0.modIdx, b0.modulePath, b0.line, b0.depth, b0.height, b0.sorryClosed, b0.birth, b0.region, b0.regionName, b0.fanOut],
    [-1, 'PhysProof.lean', null, null, null, 1020, null, 1, 'South', 7], 'atlasBody: sentinels stay null; PROV is the sorry-closed session');
  eq([b1.modIdx, b1.modulePath, b1.line, b1.depth, b1.height, b1.sorryClosed, b1.birth, b1.region, b1.polarR, b1.polarTheta, b1.atlasIdx, b1.type],
    [0, 'PhysProof/B/Mod.lean', 12, 6, 2, null, 300, 0, 0.25, 1.0, 1, 'atlas'], 'atlasBody: module, line, depth, BRTH as the file-origin estimate, polar');
  // every synthetic classification, copied verbatim onto a record
  synthC.forEach((c, n) => {
    const b = atlasBody(MINI, 1, c);
    ok(COPIED.every((f) => JSON.stringify(b[f]) === JSON.stringify(c[f])) && b.trustName === c.trustLabel, 'atlasBody copies synthetic #' + n + ' (' + c.statusName + ') verbatim');
  });
  // REGN beyond 9 and REGN 255 on a 13-region atlas
  const MINI13 = { ...MINI, R: 13, S: { ...MINI.S, REGN: new Uint8Array([10, NONE_U8, NONE_U8]) }, regionName: (r) => (r < 13 ? 'R' + r : 'Mathematical Bedrock') };
  eq([atlasBody(MINI13, 0, cs[0]).region, atlasBody(MINI13, 0, cs[0]).regionName, atlasBody(MINI13, 1, cs[1]).region], [10, 'R10', -1], 'atlasBody region: no wrap at 9, REGN 255 is no region');
  const mods = moduleIndex(MINI);
  eq([...mods.entries()], [['PhysProof/B/Mod.lean', { modIdx: 0, region: 0, theta: 1.2 }]], 'moduleIndex: file -> module, its region and angle');
  const nd = (o) => ({ file: 'PhysProof/B/Mod.lean', id: 'n', phase: 4, ...o });
  eq([nd({ status: 'done', sorry_count: 3 }), nd({ status: 'proved' }), nd({ status: 'ready', sorry_count: 1 }), nd({ status: 'open' }), nd({ sorry_count: 2 }), nd({})].map(nodeIsOpen),
    [false, false, true, true, true, false], 'a graph node is open by its status; a closed node\'s sorry_count is history');
  const closed = graphNodeBody(nd({ status: 'done', sorry_count: 3, axiom_count: 2, blocks: ['x', 'y'], blockedBy: ['z'] }), 5, mods, ['North', 'South']);
  eq([closed.isSorry, closed.isProved, closed.honestyBucket, closed.badge, closed.statusName, closed.restsOnAxiom],
    [false, true, 'milestone', 'DONE', 'done', true], 'a closed node with sorry_count > 0 is not a sorry');
  eq([closed.fanIn, closed.fanOut], [2, 1], 'a graph node: fan-in = the nodes it blocks, fan-out = the nodes it is blocked by (the FANI/FANO direction)');
  eq([closed.trust, closed.isAxiom, closed.isEmp, closed.depth, closed.height, closed.sorryClosed, closed.birth, closed.trustName],
    [undefined, false, false, null, null, null, null, 'no trust data (sorry-db node)'], 'a graph node claims no trust, axiom, empirical role, depth or session');
  eq([closed.region, closed.regionName, closed.moduleTheta, closed.milestoneIdx, closed.type], [0, 'North', 1.2, 5, 'milestone'], 'a graph node takes its module\'s region and angle');
  const ready = graphNodeBody(nd({ status: 'ready', sorry_count: 1 }), 0, mods, ['North', 'South']);
  eq([ready.isSorry, ready.honestyBucket, ready.badge, ready.nodeStatus, ready.fanIn, ready.fanOut], [true, 'sorry', 'READY', 'ready', 0, 0], 'a ready node is open: READY; blocks nothing, fan-in 0');
  const val = graphNodeBody(nd({ file: 'PhysProof/Validation/V.lean', track: 'V', status: 'done' }), 1, mods, ['North', 'South']);
  eq([val.isEmp, val.trust, val.isAxiom], [false, undefined, false], 'a Validation-track node claims no empirical role either');
  eq([edgeTint(ready), edgeTint(closed)], [{ r: 0.96, g: 0.42, b: 0.55 }, { r: 0.24, g: 0.72, b: 0.96 }], 'a graph edge into an open node pulls red');
  eq(graphNodeBody(nd({ sorry_count: 2 }), 0, mods, []).badge, 'OPEN SORRY', 'with no status, a node counting sorries is an open sorry');
  const stray = graphNodeBody(nd({ file: 'PhysProof/Nowhere.lean', status: 'done' }), 0, mods, ['North', 'South']);
  eq([stray.region, stray.regionName, stray.moduleTheta], [-1, 'No atlas module', null], 'a node whose file is no atlas module claims no continent');
  eq(['PhysProof/Validation/X.lean', 'PhysProof/Quantum/Y.lean', 'PhysProof/Other.lean'].map((file) => nodeRegion({ file }, null)), [8, 4, 0], 'without an atlas the filename guess picks a default region');
  eq(nodeRegion({ file: 'PhysProof/Validation/X.lean' }, mods), -1, 'with an atlas, never the filename guess');
  const star = starBody(MINI, 0);
  eq([star.type, star.atlasIdx, star.name, star.region, star.honestyBucket, star.trust, star.fanIn, star.fanOut, star.isProved, star.badge],
    ['star', 2, 'Real', -1, 'bedrock', undefined, 9, 0, false, 'BEDROCK'], 'a star: bedrock, no continent, no trust, fan-in = its citing declarations, fan-out its FANO');
  // the look: hubs (fan-in) and milestone files grow, sorries grow, open graph nodes pulse
  const rad = (o) => bodyStyle({ type: 'atlas', region: 2, fanIn: 0, fanOut: 0, isHeadline: false, isSorry: false, ...o }).radius;
  near(rad({}), 0.004, 'a plain declaration radius');
  near(rad({ isSorry: true }) - rad({}), 0.004, 'a sorry declaration is 0.004 larger');
  near(rad({ isHeadline: true }) - rad({}), 0.0032, 'a milestone-file declaration is 0.0032 larger');
  near(rad({ fanIn: 3 }) - rad({}), 0.003, 'fan-in grows the radius by log2(1 + fan-in)');
  near(rad({ fanIn: 1e6 }) - rad({}), 0.011, 'fan-in growth is capped');
  near(rad({ fanOut: 499 }) - rad({}), 0, 'fan-out (what a declaration rests on) does not size it');
  near(rad({ isProved: false, restsOnAxiom: true, isAxiom: true, isEmp: true }), 0.004, 'only sorry, headline and fan-in size a declaration');
  eq(bodyStyle({ type: 'atlas', region: -1, fanOut: 0 }), { radius: 0.004, visible: 1, energy: 0, typeCode: 0, layer: 0 }, 'a declaration body');
  eq([bodyStyle({ type: 'milestone', region: 4, isSorry: true }), bodyStyle({ type: 'milestone', region: 4, isSorry: false })],
    [{ radius: 0.019, visible: 1, energy: 0.25, typeCode: 1, layer: 4 }, { radius: 0.0145, visible: 1, energy: 0, typeCode: 1, layer: 4 }], 'open graph nodes are larger and pulse');
  eq(bodyStyle({ type: 'star', region: -1 }), { radius: 0.0034, visible: 0.85, energy: 0, typeCode: 2, layer: 0 }, 'a star body');
  // layout
  const ctx = { sectors: regionSectors(MINI, 9), nStars: 1, maxDepth: 6, R_MAX: 1000, modulePolar: MINI.modulePolar, nMilestones: 1, targetOf: (k) => (k === 1 ? [0.5, 0.1, -0.2] : null) };
  for (const mode of ['cosmos', 'strata', 'nebula', 'bridge']) {
    ok(bodyTarget(mode, star, 31444, ctx).every(Number.isFinite), mode + ': star 0 (body 31,444) has a finite position');
    for (const [b, n] of [[b0, 'decl 0'], [b1, 'decl 1'], [closed, 'node']]) ok(bodyTarget(mode, { ...b, linkedAtlasIdxs: [1] }, 3, ctx).every(Number.isFinite), mode + ': ' + n + ' has a finite position');
  }
  near(bodyTarget('cosmos', star, 31444, ctx)[1], 0, 'cosmos: the only star sits on the equator (laid out over the drawn star count)');
  const ang = (p) => Math.atan2(p[2], p[0]);
  near(ang(bodyTarget('cosmos', b1, 1, ctx)), 1.0, 'cosmos: a declaration sits at its polar angle');
  near(ang(bodyTarget('cosmos', { ...b0, polarTheta: 0 }, 0, ctx)), 0, 'cosmos: polar angle 0 is an angle, not a missing one');
  near(ang(bodyTarget('bridge', { ...b0, polarTheta: 0 }, 0, ctx)), 0, 'bridge: polar angle 0 is an angle');
  // a continent label lines up with a declaration at its sector middle (the same frame)
  for (const mode of ['cosmos', 'bridge']) {
    eq(ctx.sectors.map((s, r) => +angDiff(ang(labelWorld(ctx.sectors, r, mode)), ang(bodyTarget(mode, { ...b1, polarTheta: s.mid }, 1, ctx))).toFixed(9)), ctx.sectors.map(() => 0),
      mode + ': each continent label sits on the angle of a declaration at its sector middle');
  }
  for (const mode of ['cosmos', 'bridge']) {
    const a = ang(bodyTarget(mode, closed, 4, ctx));
    ok(Math.abs(a - 1.2) <= 0.03 + 1e-9, mode + ': a graph node sits by its module angle (got ' + a.toFixed(3) + ')');
    ok(inSecAngle(a, ctx.sectors[0]), mode + ': and inside its region sector');
  }
  const ys = (depth, maxDepth) => bodyTarget('cosmos', { ...b1, depth }, 1, { ...ctx, maxDepth })[1];
  near(ys(6, 6) - ys(0, 6), 0.55, 'cosmos altitude spans 0.55 from the floor to atlas.maxDepth');
  near(ys(40, 77) - ys(0, 77), 0.55 * 40 / 77, 'cosmos altitude scales by atlas.maxDepth (depth 40 of 77), not a fixed 36');
  near(bodyTarget('cosmos', { ...b1, isSorry: true }, 1, ctx)[1] - bodyTarget('cosmos', b1, 1, ctx)[1], 0.14, 'cosmos: a sorry floats 0.14 higher');
  const bs = (depth, maxDepth) => bodyTarget('bridge', { ...b1, depth }, 1, { ...ctx, maxDepth })[1];
  near(bs(77, 77) - bs(0, 77), 0.12, 'bridge altitude spans 0.12 to atlas.maxDepth');
  near(bs(40, 77) - bs(0, 77), 0.12 * 40 / 77, 'bridge altitude scales by atlas.maxDepth');
  const sy = (b, maxDepth) => bodyTarget('strata', b, 1, { ...ctx, maxDepth })[1];
  near(sy({ ...b1, trust: T.PHYSICS_STANDARD, depth: 0 }, 77) - sy({ ...b1, trust: T.KERNEL_PURE, depth: 0 }, 77), 2 * 0.14, 'strata: the trust ladder sets the tier');
  near(sy({ ...b1, depth: 40 }, 77) - sy({ ...b1, depth: 0 }, 77), 0.22 * 40 / 77, 'strata altitude scales by atlas.maxDepth');
  near(sy({ ...closed }, 77) - sy({ ...b1, trust: T.UNSTRATIFIED, depth: null, type: 'atlas' }, 77), 0.08, 'strata: a graph node sits on the no-evidence tier, lifted 0.08');
  const sc = bodyTarget('strata', b1, 7, ctx), mid0 = ctx.sectors[0].mid;
  ok(Math.hypot(sc[0] - Math.cos(mid0) * 0.62, sc[2] - Math.sin(mid0) * 0.62) <= 0.22 + 1e-9, 'strata: a body clusters round its sector middle');
  eq(bodyTarget('nebula', { ...closed, linkedAtlasIdxs: [1] }, 3, ctx).map((v) => +v.toFixed(6)), [0.5, 0.19, -0.2], 'nebula: a graph node rides 0.09 above its first module declaration');
  eq(bodyTarget('unknown', b1, 1, ctx), [0, 0, 0], 'an unknown geometry places at the origin');
  // edges through the atlas-to-body map
  const map = new Int32Array([7, -1, 9]);
  eq([bodyOfAtlas(map, 0), bodyOfAtlas(map, 1), bodyOfAtlas(map, 2), bodyOfAtlas(map, 3), bodyOfAtlas(map, -1), bodyOfAtlas(null, 0)], [7, -1, 9, -1, -1, -1], 'bodyOfAtlas: mapped, undrawn, out of range');
  const edgeAtlas = { S: { EOFF: new Uint32Array([0, 3, 3, 3]), ETGT: new Uint16Array([2, 1, 0]) }, rev: { off: new Uint32Array([0, 0, 1, 2]), tgt: new Uint16Array([0, 0]) } };
  eq(linkedBodies(edgeAtlas, map, 0, 'up', 40), [9, 7], 'premises go through the map; an undrawn target is skipped, never read as a body index');
  eq(linkedBodies(edgeAtlas, map, 0, 'up', 1), [9], 'premises: only the first `limit` edges');
  eq([linkedBodies(edgeAtlas, map, 2, 'down', 20), linkedBodies(edgeAtlas, map, 1, 'down', 20)], [[7], [7]], 'dependents through the reverse CSR');
  // inspector boxes
  eq(inspectorMetrics(b0), [['Continent', 'South'], ['Kind', 'theorem'], ['Depth / Height', 'D:— · H:—'], ['Fan-In / Fan-Out', '0 → 7'],
    ['Sorry closed', 'session 1020'], ['File origin estimate', '—'], ['Honest Bucket', 'Sorry: open · permanent · tainted']], 'inspector: PROV is the sorry-closed session, absent numbers are dashes');
  eq(inspectorMetrics(b1).slice(2, 6), [['Depth / Height', 'D:6 · H:2'], ['Fan-In / Fan-Out', '4 → 0'], ['Sorry closed', '—'], ['File origin estimate', 'session 300']], 'inspector: BRTH is the file-origin estimate');
  eq(inspectorMetrics(closed).slice(2, 7), [['Depth / Height', 'D:— · H:—'], ['Fan-In / Fan-Out', '2 → 1'], ['Sorry closed', '—'], ['File origin estimate', '—'], ['Honest Bucket', 'A closed sorry-db graph node (no proof kind recorded)']], 'inspector: a graph node shows no invented depth or session');
}
function inSecAngle(theta, s) { let t = ((theta % TAU) + TAU) % TAU; if (t < s.a0) t += TAU; return t >= s.a0 && t < s.a1; }

// ---------------------------------------------------------------- 3. v2 fixtures
function loadDir(dir) {
  const manifest = JSON.parse(readFileSync(join(dir, 'manifest.json'), 'utf8'));
  const bin = join(dir, 'atlas-' + manifest.hash + '.bin');
  if (!existsSync(bin)) return null;
  const buf = readFileSync(bin);
  const atlas = buildAtlas(manifest, buf.buffer.slice(buf.byteOffset, buf.byteOffset + buf.byteLength));
  const shard = (r) => { const f = join(dir, 'detail-' + manifest.hash + '-d' + r + '.json'); return existsSync(f) ? JSON.parse(readFileSync(f, 'utf8')) : null; };
  return { manifest, atlas, shard };
}
function tally(list) { const t = {}; for (const k of list) t[k] = (t[k] || 0) + 1; return t; }
// atlasTotals against counts taken straight from the bytes and the enum names
function checkTotals(atlas, totals, label) {
  const S = atlas.S;
  let axioms = 0, proved = 0, emp = 0, derived = 0, empBucket = 0;
  const trust = {}, sorryKinds = { open: 0, permanent: 0, tainted: 0 };
  for (let i = 0; i < atlas.nDecl; i++) {
    if (expectedBucket(S, i, atlas.hasEmpirical) === 'empirical') empBucket++;
    const st = STATUS_NAMES[S.STAT[i]], ax = st === 'AXIOM' || KIND_NAMES[S.KIND[i]] === 'axiom';
    if (ax) axioms++;
    if (!ax && PROVED_NAMES.includes(st)) proved++;
    if (atlas.hasEmpirical && !QUIET_ROLE_NAMES.includes(EMP_ROLE_NAMES[S.EMPR[i]])) emp++;
    if (atlas.hasEmpirical && EMP_ROLE_NAMES[S.EMPR[i]] === 'derived') derived++;
    trust[S.TRST[i]] = (trust[S.TRST[i]] || 0) + 1;
    if (!ax && SORRY_NAMES.includes(st)) sorryKinds[{ SORRY_OPEN: 'open', SORRY_PERMANENT: 'permanent', SORRY_TAINTED: 'tainted' }[st]]++;
    else if (!ax && S.TRST[i] === TRUST.SORRY) sorryKinds.tainted++;
  }
  // without the empirical layer the empirical and derived counts are unknown: null, never 0
  const layer = (n) => (atlas.hasEmpirical ? n : null);
  eq([totals.nDecl, totals.axioms, totals.proved, totals.emp, totals.derived], [atlas.nDecl, axioms, proved, layer(emp), layer(derived)], label + ': atlasTotals nDecl/axioms/proved/emp/derived from the bytes');
  eq(totals.trust, trust, label + ': atlasTotals trust histogram = TRST histogram');
  eq(totals.sorryKinds, sorryKinds, label + ': atlasTotals sorry kinds');
  eq(Object.values(totals.buckets).reduce((a, b) => a + b, 0), atlas.nDecl, label + ': atlasTotals buckets partition the declarations');
  eq(totals.buckets.empirical, layer(empBucket), label + ': the empirical bucket from the bytes, null without the layer');
}
// Hand-checked against scripts/atlas_format.py write_fixture: decls are Toy.Op (structure,
// framework), Toy.Op.selfAdj (def, measurement), Toy.op_spectrum (kernel-pure theorem,
// prediction), Toy.op_gap_axiom (axiom, covered_axiom), Toy.Q.state (def, datum_record),
// Toy.Q.gap (carries an L3 axiom, falsifier), Toy.Q.open_claim (sorry open, derived).
const FIXTURE_BUCKETS = {
  plain: ['structural', 'structural', 'substantive', 'axiom', 'structural', 'carriesAxiom', 'sorry'],
  empirical: ['structural', 'empirical', 'empirical', 'axiom', 'structural', 'carriesAxiom', 'sorry'],
};
for (const variant of ['plain', 'empirical']) {
  const dir = mkdtempSync(join(tmpdir(), 'argon-decode-'));
  scratchDirs.push(dir);
  execFileSync('python3', [join(ROOT, 'scripts/atlas_format.py'), '--write-fixture', dir, '--version', '2', ...(variant === 'empirical' ? ['--empirical'] : [])], { stdio: ['ignore', 'ignore', 'inherit'] });
  const { atlas, shard, manifest } = loadDir(dir);
  const label = 'v2 ' + variant + ' fixture';
  eq(atlas.hasEmpirical, variant === 'empirical', label + ' hasEmpirical');
  const cs = classifyAll(atlas);
  eq(cs.map((c) => c.honestyBucket), FIXTURE_BUCKETS[variant], label + ' buckets (hand-checked)');
  eq(cs.map((c) => c.honestyBucket), cs.map((_, i) => expectedBucket(atlas.S, i, atlas.hasEmpirical)), label + ' buckets vs independent');
  eq(cs.map((c) => c.isAxiom), [false, false, false, true, false, false, false], label + ' isAxiom only on the axiom');
  eq(cs.map((c) => c.isSorry), [false, false, false, false, false, false, true], label + ' isSorry only on the open claim');
  eq(cs.map((c) => c.isProved), [false, false, true, false, false, true, false], label + ' isProved on the two proved theorems');
  eq(cs.map((c) => c.restsOnAxiom), [false, false, false, true, false, true, false], label + ' restsOnAxiom on the L3 axiom and the statement carrying it');
  eq(cs.map((c) => c.isHeadline), [false, false, false, false, false, false, false], label + ' no milestone-file headline');
  const totals = atlasTotals(cs, atlas.hasEmpirical);
  checkTotals(atlas, totals, label);
  // the header over this atlas with no sorry-db stats: no figure for a layer the atlas lacks
  const fxPills = headerPills({ counts: headerCounts(totals, {}), hud: hudMetrics(null, null), atlasCount: totals.nDecl, drawnDecl: totals.nDecl, msCount: null });
  eq(['atlas', 'empirical', 'derived'].map((id) => fxPills.find((p) => p.id === id).val), variant === 'empirical' ? ['7 + —', '5', '1'] : ['7 + —', '—', '—'], label + ': ATLAS + GRAPH, EMPIRICAL and DERIVED pills');
  eq(atlas.R, 2, label + ' declares 2 regions');
  // body records over the real loader: verbatim classification, the sections, the edges
  const bodies = cs.map((c, i) => atlasBody(atlas, i, c));
  eq(bodies.map((b) => [b.honestyBucket, b.isSorry, b.isProved, b.badge]), cs.map((c) => [c.honestyBucket, c.isSorry, c.isProved, c.badge]), label + ' atlasBody keeps the classification');
  eq(bodies.map((b) => [b.region, b.depth, b.birth, b.sorryClosed, b.line, b.modulePath]), [
    [0, 0, 100, null, 10, 'PhysProof/Toy/Analysis/Op.lean'], [0, 1, 110, null, 20, 'PhysProof/Toy/Analysis/Op.lean'], [0, 2, 120, null, 30, 'PhysProof/Toy/Analysis/Op.lean'],
    [0, 0, 130, null, 50, 'PhysProof/Toy/Analysis/Op.lean'], [1, 1, 140, null, 8, 'PhysProof/Toy/Physics/Q.lean'], [1, 3, 150, null, 20, 'PhysProof/Toy/Physics/Q.lean'],
    [1, 4, 160, null, 40, 'PhysProof/Toy/Physics/Q.lean']], label + ' atlasBody region, depth, file origin, line and path from the sections');
  eq([starBody(atlas, 0).name, starBody(atlas, 0).fanIn, starBody(atlas, 0).fanOut, starBody(atlas, 1).name, starBody(atlas, 1).atlasIdx], ['Real', 5, 0, 'Complex', 8], label + ' stars from the star rows; fan-in = citing declarations');
  const full = new Int32Array(atlas.N).fill(-1);
  for (let i = 0; i < atlas.N; i++) full[i] = i + 100;
  eq(linkedBodies(atlas, full, 5, 'up', 40), [102, 103, 104], label + ' premises of Toy.Q.gap are its ETGT row');
  eq(linkedBodies(atlas, full, 0, 'down', 40), [101, 102, 104], label + ' dependents of Toy.Op from the reverse CSR');
  const sec = regionSectors(atlas, 9);
  eq(sec.map((s) => [s.a0, s.a1].map((v) => +v.toFixed(4))), [[4.7124, 7.854], [1.5708, 4.7124]], label + ' sectors from RANG');
  for (let i = 0; i < atlas.nDecl; i++) ok(inSecAngle(atlas.polar(i)[1], sec[bodies[i].region]), label + ' decl ' + i + ' lies inside its region sector');
  eq(atlas.maxDepth, 4, label + ' maxDepth');
  if (variant === 'plain') {
    eq(cs.map((c) => c.emp), [null, null, null, null, null, null, null], label + ' no empirical record without the layer');
    continue;
  }
  eq(cs.map((c) => c.isEmp), [false, true, true, true, false, true, true], label + ' isEmp: framework and datum_record stay dark');
  const e2 = cs[2].emp, e5 = cs[5].emp, e6 = cs[6].emp;
  eq([e2.roleName, e2.klassName, e2.contained, e2.verdict, e2.bandSide, e2.bandAlong], ['prediction', 'DISCRIMINATING', true, 'inside', 'inside', 47], label + ' #2 EMPQ 17 / EMPP 120');
  eq([e5.roleName, e5.klassName, e5.negated, e5.ownMiss, e5.mutant, e5.verdict, e5.bandSide], ['falsifier', 'NEGATED_CLAIM', true, true, false, 'own-miss', 'above'], label + ' #5 EMPQ 103 / EMPP 254');
  eq([e6.roleName, e6.klassName, e6.verdict, e6.bandAlong, e6.honesty.derivedLockInFile, e6.notes], ['derived', 'WEAK', 'inside', 79, true, ['a derived lock sits in this file']], label + ' #6 EMPQ 18 / EMPP 200 / EMPX 64');
  eq([cs[0].emp.roleName, cs[0].emp.band, cs[4].emp.roleName], ['framework', false, 'datum_record'], label + ' quiet roles still decode');
  eq(cs.filter((c) => c.emp && c.emp.verdict === 'inside' && (c.emp.roleName === 'prediction' || c.emp.roleName === 'derived')).length, manifest.validation.verdict.inside, label + ' inside verdicts = manifest.validation.verdict.inside');
  // inspector rows: bits from the bin, text from the detail shard
  const d0 = shard(0);
  eq(empiricalRows(cs[1].emp, d0.nodes['1'].emp), [['Role', 'a cited datum record', false], ['Value', '2.42 (exact 121/50) ± 0.2 (exact 1/5)', true]], label + ' #1 inspector rows');
  eq(empiricalRows(cs[2].emp, d0.nodes['2'].emp).map((r) => r[0]), ['Role', 'Class', 'Verdict', 'Position', 'Margin'], label + ' #2 inspector row labels');
  eq(empiricalRows(cs[2].emp, undefined).map((r) => r[0]), ['Role', 'Class', 'Verdict', 'Position'], label + ' #2 rows before the shard arrives');
}

// ---------------------------------------------------------------- 4. app.js reads STAT/KIND/TRST/FLAG/EMP* only through decode.js
// Comments are stripped first by a scanner that keeps string, template and
// regex literals whole (tests/js-source.mjs), so a comment can neither satisfy
// nor trip a check and a '//' inside a string cannot hide the rest of its line.
eq(stripSelfTest(), [], 'the comment stripper keeps the code after a string holding //, a regex or a template');
const appSrc = stripComments(readFileSync(join(ROOT, 'dashboard/src/argon/app.js'), 'utf8'));
const decodeSrc = stripComments(readFileSync(join(ROOT, 'dashboard/src/argon/decode.js'), 'utf8'));
const lines = (src) => src.split('\n');
const lineOf = (src, re) => lines(src).map((l, n) => [l, n + 1]).filter(([l]) => re.test(l)).map(([, n]) => n);
eq(lineOf(decodeSrc, /\b(?:status|kind|trust|flags|role|pos|klass)\s*(?:===|!==|==|!=|>=|<=|>|<)\s*\d/), [], 'decode.js: no STAT/KIND/TRST/FLAG/EMP* byte compared against a bare number (lines)');
eq(lineOf(decodeSrc, /\b[qx]\s*&\s*\d/), [], 'decode.js: EMPQ/EMPX masks are named (lines)');
eq(lineOf(appSrc, /from\s*'\.\.\/atlas\/data\/(?:format|verdict)\.js'/), [], 'app.js: does not import the binary contract; decode.js reads it');
eq(lineOf(appSrc, /\.S\b|\.rev\b|\b(?:STAT|KIND|TRST|FLAG|EMP[RQPX])\b|\.str\(/), [], 'app.js: reads no atlas section, reverse CSR or string table (lines)');
eq(lineOf(appSrc, /\b(?:STATUS|KIND|TRUST|FLAG|EMP_ROLE|EMP_KLASS|EMPQ|EMPX)\.\w|\b(?:STATUS_NAMES|KIND_NAMES|EMP_ROLE_NAMES|EMP_KLASS_NAMES|NONE_U8|NONE_U16|classifyDecl|decodeEmpirical)\b/), [], 'app.js: no contract enum, no per-declaration decode of its own (lines)');
// the bytes a record carries (status, kind, flags, trust) and the sorry-record
// flag stay in decode.js: app.js never reads them off anything, in any spelling
const BYTE_FIELD = /\.(?:status|kind|flags|trust|hasSorryRecord)\b|\[\s*['"`](?:status|kind|flags|trust|hasSorryRecord)['"`]\s*\]|[{,]\s*(?:status|kind|flags|trust|hasSorryRecord)\s*[:,}]/;
const NOT_A_BYTE = /^\s*if \((?:atlas|state|intel|events|s|e)Res\.status === 'fulfilled' && \w+Res\.value\) \{$|^\s*if \(!r\.ok\) throw new Error\('HTTP ' \+ r\.status\);$|`<strong>\$\{fmtNum\(totals\.trust\[lvl\] \|\| 0\)\}<\/strong>` \+$/;
eq(lineOf(appSrc, BYTE_FIELD).filter((n) => !NOT_A_BYTE.test(lines(appSrc)[n - 1])), [], 'app.js: never reads a status, kind, flag or trust byte, or the sorry-record flag (lines)');
eq(lineOf(appSrc, /\b(?:kindName|statusName|trustName)\s*(?:===|!==|==|!=)|(?:===|!==|==|!=)\s*\w+\.(?:kindName|statusName|trustName)\b|includes\(\s*\w+\.(?:kindName|statusName|trustName)\b/), [], 'app.js: never compares a kind, status or trust name (lines)');
// what decode.js read reaches the screen unaltered: app.js sets no classification field
const CLASS_FIELD = '(?:isSorry|sorryKind|isAxiom|restsOnAxiom|isProved|isEmp|isHeadline|honestyBucket|badge|emp|trust|trustName|kindName|statusName)';
eq(lineOf(appSrc, new RegExp('\\.' + CLASS_FIELD + '\\s*(?:\\|\\||&&|\\?\\?)?=(?!=)|[{,]\\s*' + CLASS_FIELD + '\\s*:')), [], 'app.js: never sets a classification field on a record (lines)');
// app.js decides nothing from the classification: no predicate on a record's
// classification fields; it only hands them to decode.js helpers or prints them
const HANDED_ON = ['badgeClass(decl.honestyBucket)', 'badgeClass(b.honestyBucket)', 'esc(b.badge)', 'empiricalRows(b.emp, b.neighborhood && b.neighborhood.emp)'];
eq(lineOf(HANDED_ON.reduce((src, u) => src.split(u).join(''), appSrc), /\.(?:isSorry|isAxiom|isEmp|isProved|restsOnAxiom|isHeadline|sorryKind|honestyBucket|badge|emp|nodeStatus)\b/), [], 'app.js: no predicate on a classification field, only hand-offs to decode.js (lines)');
// the classification reaches a body only through decode.js
const CLASSIFIED_USES = ['const classified = hasAtlas ? classifyAll(atlas) : [];', 'atlasTotals(classified, atlas.hasEmpirical)', 'planBodies(classified.length, rawNodes.length, ', 'atlasBody(atlas, i, classified[i])'];
eq([(appSrc.match(/\bclassified\b/g) || []).length, (appSrc.match(/\bclassifyAll\(/g) || []).length, CLASSIFIED_USES.map((u) => appSrc.split(u).length - 1)],
  [CLASSIFIED_USES.length, 1, CLASSIFIED_USES.map(() => 1)], 'app.js: classifies once and passes the result only to atlasTotals, planBodies and atlasBody');
// a member name is never built from pieces (rec['honesty' + 'Bucket']): that
// would slip past every field check above
eq(lineOf(appSrc, /\[\s*(['"`])[^'"`\n]*\1\s*\+|\+\s*(['"`])[^'"`\n]*\2\s*\]|\[\s*`[^`\n]*\$\{/), [], 'app.js: no computed member name built from strings (lines)');
// How app.js wires decode.js. Each helper is right by itself (sections 2, 3 and
// 5); these lines are where app.js hands it the atlas, the payloads and the
// body list, and where the records it returns are mapped and counted. Each
// appears whole, as often as pinned (once unless a count is given), and no
// other line calls a helper named here, so a hand-off of null, a fixed number,
// a short budget or a sliced list fails.
const WIRING = [
  'appState.sectors = regionSectors(appState.atlas, appState.regionNames.length);',
  ['const atlas = appState.atlas;', 5],
  'const nestedState = (appState.stateData && appState.stateData.state) || appState.stateData || {};',
  'const sorryDb = nestedState.sorry_db || {};',
  'const graphNodes = graphNodesOf(appState.stateData);',
  'appState.graphLoaded = graphNodes !== null;',
  'const rawNodes = graphNodes || [];',
  'const hasAtlas = !!(atlas && atlas.nDecl);',
  'appState.atlasTotals = hasAtlas ? atlasTotals(classified, atlas.hasEmpirical) : null;',
  'const plan = planBodies(classified.length, rawNodes.length, hasAtlas ? atlas.nStar : 0, MAX_BODIES);',
  'appState.drawnDecl = plan.decl;',
  'const atlasToBody = new Int32Array(hasAtlas ? atlas.N : 0).fill(-1);',
  'appState.atlasToBody = atlasToBody;',
  'const modules = hasAtlas ? moduleIndex(atlas) : null;',
  'const look = bodyStyle(rec);',
  'for (let i = 0; i < plan.decl; i++) {',
  'const rec = atlasBody(atlas, i, classified[i]);',
  'atlasToBody[i] = bodyIdx;',
  'for (let m = 0; m < plan.milestones; m++) {',
  'const rec = graphNodeBody(rawNodes[m], m, modules, appState.regionNames);',
  'for (let s = 0; s < plan.stars; s++) {',
  'const rec = starBody(atlas, s);',
  'atlasToBody[rec.atlasIdx] = addBody(rec);',
  'appState.starCount = plan.stars;',
  'appState.bodies = bodies;',
  'appState.maxSession = sessionMax(bodies, sorryDb.session);',
  ['const bodies = appState.bodies;', 2],
  'sectors: appState.sectors,',
  'nStars: appState.starCount,',
  'maxDepth: atlas ? atlas.maxDepth : 0,',
  'R_MAX: (atlas && atlas.world && atlas.world.R_MAX) || 1.0,',
  'modulePolar: atlas ? atlas.modulePolar : null,',
  'nMilestones: appState.milestoneBodies.length,',
  'const [tx, ty, tz] = bodyTarget(geomMode, bodies[i], i, ctx);',
  'const ctx = { nRegions: appState.regionNames.length, session: appState.timelapseSession };',
  'const rgb = lensColor(lensMode, b, ctx);',
  'let pass = lensVisible(lensMode, b, ctx);',
  'const s = appState.stateData || {};',
  'const nested = s.state || s;',
  ['const totals = appState.atlasTotals;', 2],
  'counts: headerCounts(totals, nested.sorry_db || {}),',
  'hud: hudMetrics(appState.stateData, appState.intelData),',
  'atlasCount: totals ? totals.nDecl : null,',
  'drawnDecl: appState.drawnDecl,',
  'msCount: appState.graphLoaded ? appState.milestoneBodies.length : null',
  'const pills = headerPills(getHeaderMetrics());',
  'const sl = STAT_LENS[statId];',
  'appState.filterPredicate = sl ? sl.filter : null;',
  "appState.filterLabel = sl ? sl.label : '';",
  'const lit = litText(litSummary(appState.bodies, appState.filterPredicate));',
  'const phases = phaseCounts(appState.graphLoaded ? appState.milestoneBodies : null);',
  'const lists = drawerLists(appState.bodies, 32);',
  // the drawer: a note where no atlas loaded, a dash for a count with no source
  'const drawnNote = totals && appState.drawnDecl < totals.nDecl',
  ': `<div class="argon-sec-title">DECLARATION CLASSES · NO ATLAS LOADED</div>` +',
  '`<strong>${fmtNum(totals.buckets[key])}</strong>` +',
  '`<span>P${ph}</span><strong>${fmtNum(cnt)}</strong>` +',
  // where each continent tag is drawn: its own name, its own sector, the screen point of that angle
  'const btn = continentTagEls[r];',
  'btn.textContent = rNames[r];',
  'const w = labelWorld(appState.sectors, r, appState.geometry);',
  'const scr = glEngine.projectToScreen(w[0], w[1], w[2]);',
  'btn.style.transform = `translate3d(${scr.x.toFixed(1)}px,${scr.y.toFixed(1)}px,0)`;',
  'appState.filterPredicate = bucketFilter(bk);',
  'appState.filterPredicate = trustFilter(lvl);',
  'appState.filterPredicate = phaseFilter(ph);',
  'appState.filterPredicate = regionFilter(rg);'
].map((w) => (Array.isArray(w) ? w : [w, 1]));
const PINNED_CALL = /\b(?:regionSectors|atlasTotals|planBodies|moduleIndex|bodyStyle|atlasBody|graphNodeBody|starBody|sessionMax|bodyTarget|lensColor|lensVisible|headerCounts|hudMetrics|headerPills|litSummary|phaseCounts|graphNodesOf|drawerLists|labelAngle|labelWorld|bucketFilter|trustFilter|phaseFilter|regionFilter)\(/;
const appLines = lines(appSrc).map((l) => l.trim());
eq(WIRING.filter(([w, n]) => appLines.filter((l) => l === w).length !== n).map(([w]) => w), [], 'app.js: every decode.js hand-off in WIRING appears whole, as often as pinned');
eq(appLines.map((l, n) => [l, n + 1]).filter(([l]) => PINNED_CALL.test(l) && !WIRING.some(([w]) => w === l)).map(([, n]) => n), [], 'app.js: no other line calls a helper WIRING pins (lines)');

// ---------------------------------------------------------------- 5. a real atlas, when there is one
const explicit = process.argv[2];
const realDir = explicit || join(ROOT, '.proof-atlas');
let realLine = null;
const skip = (why) => { realLine = (explicit ? 'real atlas: FAILED' : 'WARN real atlas skipped') + ' (' + why + ')'; if (explicit) ok(false, 'real atlas ' + realDir + ': ' + why); };
if (!existsSync(join(realDir, 'manifest.json'))) {
  skip('no ' + join(realDir, 'manifest.json'));
} else {
  // An explicit directory must load; the implicit .proof-atlas may be mid-rebuild.
  let real = null;
  try { real = loadDir(realDir); if (!real) skip(realDir + ': no bin for the manifest hash'); } catch (e) { skip(realDir + ': ' + e.message); }
  if (real) {
    const { atlas, manifest } = real, S = atlas.S, label = 'real ' + atlas.hash;
    const cs = classifyAll(atlas);
    let mismatch = 0, recordOnlySorry = 0, badBand = 0, badRegion = 0, containedNotInside = 0, negationNotOutside = 0;
    for (let i = 0; i < atlas.nDecl; i++) {
      const c = cs[i];
      if (c.honestyBucket !== expectedBucket(S, i, atlas.hasEmpirical)) { if (mismatch++ < 5) console.log('  mismatch #' + i + ' ' + atlas.name(i) + ' ' + c.honestyBucket); }
      const stSorry = SORRY_NAMES.includes(STATUS_NAMES[S.STAT[i]]);
      if (c.isSorry && !stSorry && S.TRST[i] !== TRUST.SORRY) recordOnlySorry++;
      if (c.emp && (c.emp.bandSide !== null) !== (c.emp.band && S.EMPP[i] !== NONE_U8)) badBand++;
      const negRole = c.emp && (c.emp.roleName === 'falsifier' || c.emp.roleName === 'negation');
      if (c.emp && c.emp.band && c.emp.contained && !c.emp.ownMiss && !c.emp.mutant && !negRole && c.emp.verdict !== 'inside') containedNotInside++;
      if (negRole && c.emp.verdict !== (c.emp.ownMiss ? 'own-miss' : c.emp.mutant ? 'mutant' : 'outside')) negationNotOutside++;
      const r = regionOf(S.REGN[i], atlas.R);
      if (r !== S.REGN[i] || r >= (manifest.regions || []).length) badRegion++;
    }
    const totals = atlasTotals(cs, atlas.hasEmpirical);
    eq(mismatch, 0, label + ': every bucket agrees with the independent computation');
    checkTotals(atlas, totals, label);
    eq(cs.filter((c) => c.isAxiom && c.kindName === 'abbrev').length, 0, label + ': no abbrev counted as an axiom');
    eq(recordOnlySorry, 0, label + ': no sorry from a sorry-db record alone');
    eq(badBand, 0, label + ': a band position only on a band role with EMPP set');
    eq(badRegion, 0, label + ': every declaration region is one of manifest.regions (no wrap)');
    eq(atlas.R, (manifest.regions || []).length, label + ': R = manifest.regions');
    // the producer's own published counts; a loaded atlas without them fails
    const hist = manifest.report && manifest.report.statusHistogram;
    ok(!!hist, label + ': manifest.report.statusHistogram is published (the producer cross-check needs it)');
    if (hist) {
      eq(totals.buckets.sorry, SORRY_NAMES.reduce((a, n) => a + (hist[n] || 0), 0), label + ': sorry count = producer statusHistogram');
      eq(totals.axioms, hist.AXIOM || 0, label + ': axiom count = producer statusHistogram');
      eq(totals.proved, PROVED_NAMES.reduce((a, n) => a + (hist[n] || 0), 0), label + ': proved count = producer statusHistogram');
    }
    const V = atlas.validation && atlas.validation.verdict;
    ok(atlas.hasEmpirical && !!(atlas.validation && atlas.validation.roles) && !!V, label + ': the empirical layer, validation.roles and validation.verdict are published (the producer cross-check needs them)');
    if (atlas.hasEmpirical && atlas.validation && atlas.validation.roles) {
      const sorted = (o) => Object.entries(o).filter(([, n]) => n > 0).sort();
      eq(sorted(tally(cs.filter((c) => c.emp).map((c) => c.emp.roleName))), sorted(atlas.validation.roles), label + ': decoded roles = manifest.validation.roles');
      eq(totals.derived, atlas.validation.roles.derived || 0, label + ': derived = manifest.validation.roles.derived');
    }
    if (atlas.hasEmpirical && V) {
      const pd = (c) => c.emp && (c.emp.roleName === 'prediction' || c.emp.roleName === 'derived');
      eq(cs.filter((c) => pd(c) && c.emp.contained).length, V.inside, label + ': contained predictions and derived locks = manifest verdict.inside (CONTAINED counts as inside)');
      eq(containedNotInside, 0, label + ': every contained band claim without own-miss or mutant, save a falsifier or negation, reads inside');
      eq(negationNotOutside, 0, label + ': every falsifier and negation reads outside (or own miss, or mutant)');
      eq([cs.filter((c) => c.emp && c.emp.ownMiss).length, cs.filter((c) => c.emp && c.emp.mutant).length], [V.ownMiss, V.mutant], label + ': own-miss and mutant counts = manifest verdict');
    }
    // leverage is what rests on a declaration (FANI), never what it rests on (FANO)
    const recs = cs.map((c, i) => atlasBody(atlas, i, c));
    let fanInHubs = 0, fanOutOnly = 0, fanOutOnlyLit = 0;
    for (let i = 0; i < atlas.nDecl; i++) {
      if (S.FANI[i] >= 8) fanInHubs++;
      if (S.FANO[i] >= 8 && S.FANI[i] < 8) { fanOutOnly++; if (LENS_FILTER.structure(recs[i])) fanOutOnlyLit++; }
    }
    eq(recs.filter(LENS_FILTER.structure).length, fanInHubs, label + ': the structure lens lights the declarations 8 or more statements rest on (FANI)');
    ok(fanOutOnly > 0 && fanOutOnlyLit === 0, label + ': none of the ' + fanOutOnly + ' declarations that only rest on 8 or more others is lit as a hub');
    // where things are drawn: the atlas's own sectors, its own depth scale
    const sec = regionSectors(atlas, atlas.R);
    let outOfSector = 0, nodeOff = 0, nodeOut = 0, labelOff = 0, topAltitude = 0, atMaxDepth = 0;
    for (let i = 0; i < atlas.nDecl; i++) {
      if (!inSecAngle(atlas.polar(i)[1], sec[S.REGN[i]])) outOfSector++;
      if (depthNorm(S.DPTH[i] === NONE_U8 ? null : S.DPTH[i], atlas.maxDepth) === 1) topAltitude++;
      if (S.DPTH[i] === atlas.maxDepth) atMaxDepth++;
    }
    for (const [file, mod] of moduleIndex(atlas)) {
      for (const frac of [0, 0.5, 0.999]) {
        const a = nodeAngle({ region: mod.region, moduleTheta: mod.theta }, sec, frac);
        if (!inSecAngle(a, sec[mod.region])) { if (nodeOut++ < 3) console.log('  node outside its sector: ' + file); }
        if (Math.abs(((a - mod.theta + Math.PI) % TAU + TAU) % TAU - Math.PI) > 0.03 + 1e-9) nodeOff++;
      }
    }
    // a label, at the angle app.js draws it (labelWorld), sits over its own
    // continent's declarations: every declaration within the window of it is
    // of that region, and a region that has
    // declarations has one there (at a sector's start, or at the old even
    // angle, a neighbour's are there too). The window is 0.1 rad, or half the
    // sector when that is narrower, so a continent that shrinks or empties in
    // future data cannot fail this check while the label is still right.
    const angDist = (a, b) => Math.abs(((a - b + Math.PI) % TAU + TAU) % TAU - Math.PI);
    const regionSize = new Array(atlas.R).fill(0);
    for (let i = 0; i < atlas.nDecl; i++) if (S.REGN[i] < atlas.R) regionSize[S.REGN[i]]++;
    for (let r = 0; r < atlas.R; r++) {
      const w = labelWorld(sec, r, 'cosmos');
      const a = Math.atan2(w[2], w[0]);
      const win = Math.min(0.1, (sec[r].a1 - sec[r].a0) / 2);
      let own = 0, other = 0;
      for (let i = 0; i < atlas.nDecl; i++) if (angDist(atlas.polar(i)[1], a) <= win) { if (S.REGN[i] === r) own++; else other++; }
      if (other > 0 || (regionSize[r] > 0 && own === 0)) { if (labelOff++ < 3) console.log('  label ' + atlas.regionName(r) + ': ' + own + ' own and ' + other + ' other declarations within ' + win.toFixed(3) + ' rad'); }
    }
    // neighbouring continents, in the atlas's own angular order, stay apart in the Continents lens
    const order = sec.map((s, r) => [s.a0, r]).sort((a, b) => a[0] - b[0]).map(([, r]) => r);
    const closestPair = order.map((r, k) => [r, order[(k + 1) % order.length]]).map(([a, b]) => [atlas.regionName(a), atlas.regionName(b), de2000(regionColor(a, atlas.R), regionColor(b, atlas.R))]).sort((x, y) => x[2] - y[2])[0];
    ok(closestPair[2] >= 15, label + ': neighbouring continents CIEDE2000 >= 15 apart (closest ' + closestPair[0] + ' / ' + closestPair[1] + ' ' + closestPair[2].toFixed(1) + ')');
    eq(outOfSector, 0, label + ': every declaration lies inside its region RANG sector');
    eq([nodeOut, nodeOff], [0, 0], label + ': a graph node of every module sits inside its region sector, within 0.03 rad of its module');
    eq(labelOff, 0, label + ': every continent label sits over its own region');
    eq(topAltitude, atMaxDepth, label + ': only declarations at atlas.maxDepth reach the top altitude');
    const plan = planBodies(atlas.nDecl, 0, atlas.nStar, 32768);
    eq(plan.decl, Math.min(atlas.nDecl, 32768 - atlas.nStar), label + ': the body budget draws every declaration it can');
    realLine = label + ': ' + atlas.nDecl + ' decls, buckets ' + JSON.stringify(totals.buckets) + ', sorry ' + JSON.stringify(totals.sorryKinds) +
      ', axioms ' + totals.axioms + ', proved ' + totals.proved + ', empirical ' + totals.emp + ', derived ' + totals.derived + ', restsOnAxiom ' + totals.restsOnAxiom +
      ', maxDepth ' + atlas.maxDepth + ' (' + atMaxDepth + ' at the top)';
  }
}

console.log(realLine);
console.log(fails ? ('argon-decode: FAILED ' + fails + ' of ' + checks) : ('argon-decode: ok (' + checks + ' checks)'));
process.exit(fails ? 1 : 0);
