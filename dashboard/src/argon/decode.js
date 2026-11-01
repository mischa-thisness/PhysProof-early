// PhysProof-Argon — the pure half of the client: what each Proof Atlas (PATL v2)
// declaration says, and every count, filter, colour, badge, body record and
// layout position Argon derives from that.
//
// Pure: functions of the loaded atlas (../atlas/data/loader.js), the /api/state
// and /api/intelligence payloads, plain numbers and plain records, so
// tests/argon-decode.mjs runs all of it in node with no DOM, WebGL or Wasm.
// Every byte is read through the named enums of ../atlas/data/format.js, the
// binary contract; nothing here compares a byte against a bare number, and
// app.js reads no atlas section at all: it draws the records built here.
//
// Readings the contract rules out:
//  - STAT is already resolved by the producer's fixed precedence
//    (scripts/build-proof-atlas.py), so the honesty bucket is a function of STAT,
//    with the empirical layer laid over kernel-pure and structural declarations
//    only. The three proved statuses stay apart, as the Atlas words them
//    (palette.js STATUS_PLAIN): KERNEL_PURE is "proved from the bedrock alone",
//    CARRIES_AXIOM rests on project assumptions, COMPILER_TRUSTED is checked by
//    the compiler and not the kernel (graph/traverse.js counts both as open).
//  - TRST is a numeric maximum over the axiom closure (UNSTRATIFIED outranks
//    SORRY), so a sorry is read from STAT. TRUST.SORRY is accepted too for a
//    non-axiom: the producer resolves sorryAx in the closure to a sorry STAT for
//    every non-axiom, so the union adds nothing on a well-formed atlas. Because
//    TRST is a maximum, restsOnAxiom is a lower bound: a statement whose closure
//    holds an L2..L5 axiom AND a sorry or a compiler-trusted step reads as the
//    larger value.
//  - FLAG.HAS_SORRY_RECORD means "joined to a sorry-db record", closed records
//    included, and EMPQ/EMPP/EMPX are bit fields and a band position, not
//    string-table indices. The quantity, band and datum text live in the detail
//    shard (shard.nodes[i].emp); empiricalRows() renders them beside the bits.
//  - Sentinels stay absent, never a number: DPTH/HGHT 255, LINE 0, BRTH 0 (file
//    origin unknown), PROV 0 (no sorry closed), MODL 65535, REGN 255.
//  - FANI counts what rests on a declaration (citing declarations for a star)
//    and FANO what it rests on (its ETGT row; /atlas words them "leans on it"
//    and "rests on"). Leverage is FANI: a hub is something many statements rest
//    on, never a statement that rests on many. Every body carries fanIn/fanOut
//    in that one direction, graph nodes and stars included.
import {
  STATUS, STATUS_NAMES, KIND, KIND_NAMES, TRUST, FLAG,
  EMP_ROLE, EMP_ROLE_NAMES, EMP_KLASS, EMP_KLASS_NAMES, EMPQ, EMPX, NONE_U8, NONE_U16
} from '../atlas/data/format.js';
import { empVerdict, VERDICT_LINE, NEGATION_NOTE, negationNote } from '../atlas/data/verdict.js';

const TWO_PI = Math.PI * 2;

// ---------------------------------------------------------------- buckets
// The honesty lens's buckets, in ledger order. 'unknown' holds a STATUS byte
// this client does not know, so a new status is never drawn as proved.
export const BUCKETS = [
  'substantive', 'carriesAxiom', 'compilerTrusted', 'structural', 'empirical',
  'conditional', 'uncensused', 'axiom', 'sorry', 'unknown'
];
// Drawer tag and label per bucket. The Atlas's own words where it has them.
export const BUCKET_INFO = {
  substantive:     { tag: 'KERNEL-PURE', label: 'Proved from the bedrock alone' },
  carriesAxiom:    { tag: 'ON AXIOMS',   label: 'Proved, resting on project axioms' },
  compilerTrusted: { tag: 'COMPILER',    label: 'Checked by the compiler, not the kernel' },
  structural:      { tag: 'STRUCTURAL',  label: 'Definitions & structural' },
  empirical:       { tag: 'EMPIRICAL',   label: 'Empirical, world-coupled (kernel-pure or definitional)' },
  conditional:     { tag: 'CONDITIONAL', label: 'Specified · axiom-discharged · vacuous' },
  uncensused:      { tag: 'UNCENSUSED',  label: 'Theorems outside the axiom census' },
  axiom:           { tag: 'AXIOM',       label: 'Project axioms' },
  sorry:           { tag: 'SORRY',       label: 'Sorry: open · permanent · tainted' },
  unknown:         { tag: 'UNKNOWN',     label: 'Status this client does not know' }
};
// The inspector's words for any body's bucket, graph nodes and stars included.
const OTHER_BUCKET_LABEL = {
  milestone: 'A closed sorry-db graph node (no proof kind recorded)',
  bedrock: 'Bedrock: Mathlib & Lean core'
};
export function bucketLabel(bucket) {
  return (BUCKET_INFO[bucket] && BUCKET_INFO[bucket].label) || OTHER_BUCKET_LABEL[bucket] || BUCKET_INFO.unknown.label;
}

const SORRY_KIND = new Map([
  [STATUS.SORRY_OPEN, 'open'],
  [STATUS.SORRY_PERMANENT, 'permanent'],
  [STATUS.SORRY_TAINTED, 'tainted']
]);
// Statuses the producer derives from proof-kind marks (PROTOCOLS.md honest
// count): specified and axiom-discharged stay in the headline, vacuous does not.
const QUALIFIER = new Map([
  [STATUS.VACUOUS, 'vacuous'],
  [STATUS.AXIOM_DISCHARGED, 'axiom-discharged'],
  [STATUS.CONDITIONAL_FORM, 'specified']
]);
// Theorem-like, in the axiom census, no sorry in the closure: a proved theorem.
const PROVED_BUCKET = new Map([
  [STATUS.KERNEL_PURE, 'substantive'],
  [STATUS.CARRIES_AXIOM, 'carriesAxiom'],
  [STATUS.COMPILER_TRUSTED, 'compilerTrusted']
]);
// The Atlas's scaffolding (graph/traverse.js), plus bedrock, which Argon draws
// as stars and never classifies.
const SCAFFOLD = new Set([
  STATUS.DEF, STATUS.STRUCTURE, STATUS.INSTANCE, STATUS.OPAQUE, STATUS.OTHER,
  STATUS.BEDROCK_STAR, STATUS.BEDROCK_PLATE
]);

// ---------------------------------------------------------------- empirical layer
// Roles the Atlas empirical lens leaves dark (gl/points.js): no role, a datum
// record with no benchmark row, and the framework that touches no datum.
const QUIET_ROLES = new Set([EMP_ROLE.none, EMP_ROLE.datum_record, EMP_ROLE.framework]);
// Roles that carry a declared band (ui/inspect.js isBand). falsifier_chain has
// no position (the producer writes NONE_U8) but earns the hypothesis verdict.
const BAND_ROLES = new Set([
  EMP_ROLE.prediction, EMP_ROLE.derived, EMP_ROLE.falsifier, EMP_ROLE.negation,
  EMP_ROLE.mutant_rejected, EMP_ROLE.falsifier_chain
]);
const BY_CONSTRUCTION = new Set([
  EMP_KLASS.UNFALSIFIABLE_BY_WIDTH, EMP_KLASS.SELF_BANDED_TAUTOLOGY, EMP_KLASS.UNDEFINED_ZERO_WIDTH
]);
// EMPP (format.js SECTIONS.EMPP): 0 below lo, 1..253 inside, 254 above hi,
// NONE_U8 not applicable. The producer writes 1 + round(frac * 252).
const BAND_BELOW = 0, BAND_FIRST = 1, BAND_LAST = 253, BAND_ABOVE = 254;

// The Atlas inspector's trust words (ui/inspect.js): TRUST 1..4 are the
// stratifier's levels L2..L5, and UNCENSUSED is not UNSTRATIFIED.
export const TRUST_LABEL = {
  [TRUST.KERNEL_PURE]: 'kernel-pure',
  [TRUST.MATHLIB_DEBT]: 'L2 Mathlib debt',
  [TRUST.PHYSICS_STANDARD]: 'L3 physics standard',
  [TRUST.PHYSICS_EXTENDED]: 'L4 physics extended',
  [TRUST.PLACEHOLDER]: 'L5 placeholder',
  [TRUST.COMPILER_TRUSTED]: 'compiler-trusted',
  [TRUST.SORRY]: 'sorry',
  [TRUST.UNSTRATIFIED]: 'unstratified',
  [TRUST.UNCENSUSED]: 'not matched to the axiom census'
};
export const TRUST_ORDER = [
  TRUST.KERNEL_PURE, TRUST.MATHLIB_DEBT, TRUST.PHYSICS_STANDARD, TRUST.PHYSICS_EXTENDED, TRUST.PLACEHOLDER,
  TRUST.COMPILER_TRUSTED, TRUST.SORRY, TRUST.UNSTRATIFIED, TRUST.UNCENSUSED
];
const TRUST_TIER = {
  [TRUST.MATHLIB_DEBT]: 'L2', [TRUST.PHYSICS_STANDARD]: 'L3', [TRUST.PHYSICS_EXTENDED]: 'L4', [TRUST.PLACEHOLDER]: 'L5'
};
// The closure holds a stratified axiom (L2..L5): an axiom-cone member.
const AXIOM_CONE_TRUST = new Set([TRUST.MATHLIB_DEBT, TRUST.PHYSICS_STANDARD, TRUST.PHYSICS_EXTENDED, TRUST.PLACEHOLDER]);
export function trustLabel(trust) {
  if (trust === undefined || trust === null) return 'no trust data';
  return TRUST_LABEL[trust] || ('unknown trust ' + trust);
}

// Badge words, keyed by STATUS name.
const STATUS_BADGE = {
  AXIOM: 'AXIOM', SORRY_OPEN: 'OPEN SORRY', SORRY_PERMANENT: 'PERMANENT SORRY', SORRY_TAINTED: 'SORRY-TAINTED',
  VACUOUS: 'VACUOUS', AXIOM_DISCHARGED: 'AXIOM-DISCHARGED', CONDITIONAL_FORM: 'SPECIFIED',
  CARRIES_AXIOM: 'PROVED · ON AXIOMS', COMPILER_TRUSTED: 'COMPILER-TRUSTED', KERNEL_PURE: 'PROVED · KERNEL-PURE',
  DEF: 'DEF', STRUCTURE: 'STRUCTURE', INSTANCE: 'INSTANCE', OPAQUE: 'OPAQUE', OTHER: 'OTHER',
  BEDROCK_STAR: 'BEDROCK', BEDROCK_PLATE: 'BEDROCK', UNCENSUSED: 'OUTSIDE THE CENSUS'
};

// Words for the empirical layer, as the Atlas inspector words them
// (ui/legend.js ROLE_WORD, ui/inspect.js KLASS_WORD; the verdict lines and the
// negation note come from ../atlas/data/verdict.js itself).
const ROLE_WORD = {
  measurement: 'a cited datum record', datum_record: 'a Measurement record with no benchmark row',
  prediction: 'a prediction', falsifier: 'a claim proved outside a band', negation: 'a proved miss',
  falsifier_chain: 'a falsifier chain — if the datum sits inside, the theory is out',
  derived: 'named as a derived cross-reference', triangle: 'built from several cited measurements',
  anchored: 'mentions a cited datum', covered_axiom: 'an assumption a datum-bearing statement leans on',
  mutant_rejected: 'a planted error, rejected', framework: 'the instrument itself'
};
const KLASS_WORD = {
  DISCRIMINATING: 'discriminating — the test could plausibly have failed (no more than a decade of room)',
  WEAK: 'weak — one to six decades of room before the theorem would have broken',
  NON_DISCRIMINATING: 'non-discriminating — more than six decades of room',
  UNFALSIFIABLE_BY_WIDTH: 'unfalsifiable by width — the bound has no informative finite endpoint',
  SELF_BANDED_TAUTOLOGY: 'could not have failed by construction — the bound IS the measurement’s own ±σ window',
  UNDEFINED_ZERO_WIDTH: 'could not have failed by construction — a zero-width measurement',
  NEGATED_CLAIM: 'a negated claim — proved NOT inside the band',
  HYPOTHESIS_POSITION: 'a hypothesis — the containment is assumed, so the theory is refuted if the datum sits inside',
  unparsed: 'unparsed — the bound did not parse'
};
// EMPX bits, in contract order, with the note Argon prints for each.
const EMPX_NOTES = [
  ['openHigh', EMPX.OPEN_HIGH, 'the band is open above (∞)'],
  ['openLow', EMPX.OPEN_LOW, 'the band is open below (−∞)'],
  ['approxEndpoint', EMPX.APPROX_ENDPOINT, 'an endpoint is approximate; the exact bound is the Lean text'],
  ['edgeFromData', EMPX.EDGE_FROM_DATA, 'an edge of the band was set from the data itself'],
  ['viaInstance', EMPX.VIA_INSTANCE, 'the claim is inherited from an instance'],
  ['definitional', EMPX.DEFINITIONAL, 'declared definitional — the band was set by definition, not by a test'],
  ['derivedLockInFile', EMPX.DERIVED_LOCK_IN_FILE, 'a derived lock sits in this file'],
  ['alsoNegated', EMPX.ALSO_NEGATED, NEGATION_NOTE.also]
];

// The empirical bytes of declaration i, or null when it has no role. The
// caller checks atlas.hasEmpirical first: the EMP* sections are optional.
export function decodeEmpirical(S, i) {
  const role = S.EMPR[i];
  if (role === EMP_ROLE.none) return null;
  const q = S.EMPQ[i], pos = S.EMPP[i], x = S.EMPX[i];
  const roleName = EMP_ROLE_NAMES[role] || 'unknown';
  const klass = q & EMPQ.KLASS_MASK;
  const klassName = EMP_KLASS_NAMES[klass] || 'unscored';
  const band = BAND_ROLES.has(role);
  const contained = (q & EMPQ.CONTAINED) !== 0, negated = (q & EMPQ.NEGATED) !== 0;
  const ownMiss = (q & EMPQ.OWN_MISS) !== 0, mutant = (q & EMPQ.MUTANT) !== 0;
  const honesty = {}, notes = [];
  for (const [key, bit, note] of EMPX_NOTES) {
    honesty[key] = (x & bit) !== 0;
    if (honesty[key]) notes.push(note);
  }
  // The verdict, one reading shared with the Atlas (data/verdict.js: own miss,
  // mutant, a falsifier or negation role, then CONTAINED over NEGATED); only a
  // band role earns one. A negation beside a claim that reads inside is noted
  // as the Atlas notes it (ALSO_NEGATED's note is already in `notes`).
  const verdict = band ? empVerdict(role, q) : null;
  const negNote = band && !honesty.alsoNegated ? negationNote(role, q, x) : null;
  if (negNote) notes.push(negNote);
  // Where the datum sits along the declared band; percent from the low end. For
  // a negation the producer compares the proved-out literal with the
  // measurement's ±σ window instead.
  let bandSide = null, bandAlong = null, positionText = null;
  if (band && pos !== NONE_U8) {
    const what = role === EMP_ROLE.negation ? 'the proved-out literal lies ' : '';
    const where = role === EMP_ROLE.negation ? ' the measurement’s ±σ window' : ' the band';
    if (pos === BAND_BELOW) { bandSide = 'below'; positionText = what + 'below' + where; }
    else if (pos >= BAND_ABOVE) { bandSide = 'above'; positionText = what + 'above' + where; }
    else {
      bandSide = 'inside';
      bandAlong = Math.round((pos - BAND_FIRST) / (BAND_LAST - BAND_FIRST) * 100);
      positionText = bandAlong + '% of the way along the band from its low end';
    }
  }
  return {
    role, roleName, roleWord: ROLE_WORD[roleName] || roleName,
    band, klass, klassName,
    klassWord: band && klass !== EMP_KLASS.unscored ? (KLASS_WORD[klassName] || klassName) : null,
    byConstruction: BY_CONSTRUCTION.has(klass) || honesty.definitional,
    contained, negated, ownMiss, mutant,
    verdict, verdictText: verdict ? VERDICT_LINE[verdict] : null,
    bandPos: pos, bandSide, bandAlong, positionText,
    honesty, notes
  };
}

// ---------------------------------------------------------------- one declaration
// Everything Argon derives from the bin for declaration i. `hasEmpirical`
// must be atlas.hasEmpirical, the one predicate that turns the layer on.
export function classifyDecl(S, i, hasEmpirical) {
  const status = S.STAT[i], kind = S.KIND[i], trust = S.TRST[i], flags = S.FLAG[i];
  const statusName = STATUS_NAMES[status] || 'unknown';
  // The producer sets STAT=AXIOM for every axiom, whatever its closure holds.
  const isAxiom = status === STATUS.AXIOM || kind === KIND.axiom;
  const sorryKind = isAxiom ? null : (SORRY_KIND.get(status) || (trust === TRUST.SORRY ? 'tainted' : null));
  const isSorry = sorryKind !== null;
  const qualifier = QUALIFIER.get(status) || null;
  const isConditional = qualifier !== null;
  const isProved = !isAxiom && !isSorry && PROVED_BUCKET.has(status);
  const emp = hasEmpirical ? decodeEmpirical(S, i) : null;
  const isEmp = emp !== null && !QUIET_ROLES.has(emp.role);

  // First match wins; every honesty qualifier outranks the empirical layer, as
  // the Atlas's honesty glyphs outrank its marks, so the layer only recolours a
  // kernel-pure theorem or a definition.
  let honestyBucket;
  if (isAxiom) honestyBucket = 'axiom';
  else if (isSorry) honestyBucket = 'sorry';
  else if (isConditional) honestyBucket = 'conditional';
  else if (status === STATUS.UNCENSUSED) honestyBucket = 'uncensused';
  else if (status === STATUS.KERNEL_PURE) honestyBucket = isEmp ? 'empirical' : 'substantive';
  else if (PROVED_BUCKET.has(status)) honestyBucket = PROVED_BUCKET.get(status);
  else if (SCAFFOLD.has(status)) honestyBucket = isEmp ? 'empirical' : 'structural';
  else honestyBucket = 'unknown';

  // TRST is the closure maximum, not the axiom's own level, so it is worded as trust.
  let badge;
  if (isAxiom) badge = TRUST_TIER[trust] ? 'AXIOM · trust ' + TRUST_TIER[trust] : 'AXIOM';
  else if (isSorry) badge = SORRY_KIND.has(status) ? STATUS_BADGE[statusName] : STATUS_BADGE.SORRY_TAINTED;
  else if (honestyBucket === 'empirical') badge = 'EMPIRICAL';
  else if (honestyBucket === 'unknown') badge = 'UNKNOWN STATUS';
  else badge = STATUS_BADGE[statusName];

  return {
    status, statusName, kind, kindName: KIND_NAMES[kind] || 'unknown',
    honestyBucket, badge,
    isSorry, sorryKind, isAxiom, isConditional, qualifier, isProved, isEmp, emp,
    isHeadline: (flags & FLAG.MILESTONE_FILE) !== 0,
    restsOnAxiom: AXIOM_CONE_TRUST.has(trust),
    hasSorryRecord: (flags & FLAG.HAS_SORRY_RECORD) !== 0,
    trust, trustLabel: trustLabel(trust)
  };
}

// Every declaration of a loaded atlas, classified once.
export function classifyAll(atlas) {
  const out = new Array(atlas.nDecl);
  for (let i = 0; i < atlas.nDecl; i++) out[i] = classifyDecl(atlas.S, i, atlas.hasEmpirical);
  return out;
}

// Atlas-wide counts over every declaration, drawn or not: the drawer and the
// header pills read these, never the drawn bodies. `hasEmpirical` must be
// atlas.hasEmpirical: without the layer the empirical and derived counts and
// the empirical bucket are unknown, so they are null (a dash), never 0.
export function atlasTotals(classified, hasEmpirical) {
  const buckets = Object.fromEntries(BUCKETS.map((b) => [b, 0]));
  const sorryKinds = { open: 0, permanent: 0, tainted: 0 };
  const trust = {};
  let axioms = 0, proved = 0, emp = 0, derived = 0, restsOnAxiom = 0;
  for (const c of classified) {
    buckets[c.honestyBucket] = (buckets[c.honestyBucket] || 0) + 1;
    if (c.isSorry) sorryKinds[c.sorryKind]++;
    if (c.isAxiom) axioms++;
    if (c.isProved) proved++;
    if (c.isEmp) emp++;
    if (c.restsOnAxiom) restsOnAxiom++;
    if (c.emp && c.emp.role === EMP_ROLE.derived) derived++;
    trust[c.trust] = (trust[c.trust] || 0) + 1;
  }
  if (!hasEmpirical) buckets.empirical = null;
  return {
    nDecl: classified.length, buckets, sorryKinds, trust, axioms, proved,
    emp: hasEmpirical ? emp : null, derived: hasEmpirical ? derived : null, restsOnAxiom
  };
}

// ---------------------------------------------------------------- the header
const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : null);
const firstNum = (...vs) => { for (const v of vs) if (num(v) !== null) return v; return null; };
export function fmtNum(n) {
  if (n == null || Number.isNaN(Number(n))) return '—';
  return Number(n).toLocaleString('en-US');
}
// 's1026' for a session number (or its digits as a string), else a dash.
export function sessionTag(s) {
  const n = typeof s === 'string' && /^\d+$/.test(s) ? Number(s) : num(s);
  return n !== null && n > 0 ? 's' + n : '—';
}

// The header's counts, each with the unit it counts. sorry-db stats win where
// the pill is a sorry-db fact (PROVED is its done count, FRONTIER its open and
// ready counts); otherwise the atlas totals, under their own unit word. No
// invented fallbacks: an absent value is null and prints as a dash, and so do
// the empirical and derived-role counts of an atlas without the empirical layer
// (atlasTotals holds them as null). stats.done is the present count
// (scripts/_sorry_stats.py): closed, not vacuous, the declaration still in the
// source; stale closures sit in done_historical.
export function headerCounts(totals, sdb) {
  const stats = (sdb && sdb.stats) || {};
  const db = sdb && sdb.derived_bounds;
  const t = totals || null;
  const done = num(stats.done), open = num(stats.open), ready = num(stats.ready);
  const derived = db ? num(db.count) : null;
  return {
    proved: done !== null ? done : (t ? t.proved : null),
    provedUnit: done !== null ? 'closed sorrys still in source' : 'proved atlas theorems',
    openSorrys: open !== null ? open : (t ? t.sorryKinds.open : null),
    openSource: open !== null ? 'sorry-db' : 'atlas',
    // FRONTIER's second figure names what it is: sorry-db 'ready', or without
    // stats the atlas's permanent admissions, never one under the other's word.
    frontierSecond: ready !== null ? ready : (t ? t.sorryKinds.permanent : null),
    frontierSecondUnit: ready !== null ? 'ready' : 'permanent',
    axiomCount: t ? t.axioms : null,
    empCount: t ? t.emp : null,
    derivedCount: derived !== null ? derived : (t ? t.derived : null),
    derivedUnit: derived !== null ? 'derived bounds (sorry-db)' : 'derived-role declarations',
    honestyScore: done !== null ? done + ' / ' + (done + (num(stats.vacuous) || 0)) : null
  };
}

// Instrument readings for the HUD pills, or null where the payload has none:
// the session from the sorry-db, context use, the dependency graph's λ₂ (the
// producer's spectral_gap, compute-universe-metrics.py) and gzip ratio, and the
// rigor suite's actionable findings (critical + high, the number its caveat
// says to read) over its detector count.
export function hudMetrics(stateData, intelData) {
  const s = stateData || {};
  const sdb = (s.state || s).sorry_db || {};
  const um = s.universeMetrics || {};
  const sp = um.spectral || {};
  const ratio = num(um.kolmogorov && um.kolmogorov.overall_ratio);
  const ctx = s.contextUsage || {};
  const rg = (intelData && intelData.rigor_suite) || {};
  return {
    session: num(sdb.session),
    contextPct: firstNum(ctx.percent, ctx.pct),
    lambda2: firstNum(sp.lambda2, sp.algebraic_connectivity, sp.spectral_gap),
    gzipRatio: ratio !== null && ratio > 0 ? 1 / ratio : null,
    rigorActionable: num(rg.actionable),
    rigorDetectors: num(rg.detector_count)
  };
}

// The eleven header pills; every value says what it counts in `sub`, and
// `title` says where it comes from. m: { counts: headerCounts(), hud:
// hudMetrics(), atlasCount, drawnDecl, msCount }.
export function headerPills(m) {
  const c = m.counts, h = m.hud;
  const capped = m.atlasCount !== null && m.drawnDecl < m.atlasCount;
  const dash = (v, f) => (v === null || v === undefined ? '—' : f(v));
  return [
    { id: 'atlas', label: 'ATLAS + GRAPH', val: `${fmtNum(m.atlasCount)} + ${fmtNum(m.msCount)}`,
      sub: capped ? `${fmtNum(m.drawnDecl)} of ${fmtNum(m.atlasCount)} drawn` : 'declarations + graph nodes', cls: 'st-cyan',
      title: 'Proof Atlas declarations + sorry-db dependency graph nodes' },
    { id: 'proved', label: 'PROVED', val: fmtNum(c.proved), sub: c.provedUnit, cls: 'st-emerald',
      title: c.provedUnit === 'closed sorrys still in source'
        ? 'Closed sorry-db records whose declaration is still in the source, vacuous ones left out (sorry_db.stats.done; stale closures are in done_historical). The lens lights proved atlas theorems and closed graph nodes, a different count.'
        : 'Proved atlas theorems (kernel-pure, on project axioms, compiler-trusted): no sorry-db stats were loaded.' },
    { id: 'frontier', label: 'FRONTIER', val: `${fmtNum(c.openSorrys)} open`, sub: `${fmtNum(c.frontierSecond)} ${c.frontierSecondUnit}`, cls: 'st-rose',
      title: c.openSource === 'sorry-db'
        ? 'Open and ready sorry-db records (sorry_db.stats). The lens lights every sorry declaration and open graph node.'
        : 'Open and permanent sorry declarations in the atlas: no sorry-db stats were loaded.' },
    { id: 'axioms', label: 'AXIOMS', val: fmtNum(c.axiomCount), sub: 'project axioms', cls: 'st-violet',
      title: 'Atlas declarations that are axioms. The lens also lights the statements resting on L2–L5 axioms and the graph nodes with a sorry-db axiom count.' },
    { id: 'empirical', label: 'EMPIRICAL', val: fmtNum(c.empCount), sub: 'world-coupled declarations', cls: 'st-gold',
      title: 'Atlas declarations with a lit empirical role (no datum_record or framework)' },
    { id: 'derived', label: 'DERIVED', val: fmtNum(c.derivedCount), sub: c.derivedUnit, cls: 'st-teal',
      title: c.derivedUnit === 'derived bounds (sorry-db)' ? 'sorry_db.derived_bounds.count' : 'Atlas declarations with the derived empirical role' },
    { id: 'honesty', label: 'HONESTY', val: c.honestyScore === null ? '—' : c.honestyScore, sub: 'closed / closed + vacuous', cls: 'st-emerald',
      title: 'Closed sorrys still in source over those plus the vacuous closures (sorry_db.stats.done and .vacuous)' },
    { id: 'rigor', label: 'RIGOR', val: fmtNum(h.rigorActionable), sub: h.rigorDetectors === null ? 'actionable findings' : `actionable · ${fmtNum(h.rigorDetectors)} detectors`, cls: 'st-sky',
      title: 'Rigor suite findings rated critical or high (/api/intelligence rigor_suite.actionable)' },
    { id: 'structure', label: 'STRUCTURE', val: `λ₂ ${dash(h.lambda2, (v) => v.toFixed(3))}`, sub: `Gzip ${dash(h.gzipRatio, (v) => v.toFixed(2) + 'x')}`, cls: 'st-indigo',
      title: 'λ₂: spectral gap of the sorry-db dependency graph (0 while the graph is disconnected); Gzip: compression ratio of the Lean sources (universeMetrics)' },
    { id: 'resources', label: 'TELEMETRY', val: sessionTag(h.session), sub: `Ctx ${dash(h.contextPct, (v) => v + '%')}`, cls: 'st-amber',
      title: 'sorry-db session and context use (contextUsage)' },
    { id: 'roadmap', label: 'ROADMAP', val: 'Phases 0–11', sub: 'Millennium Arc', cls: 'st-cyan',
      title: 'The sorry-db dependency graph by phase' }
  ];
}

// ---------------------------------------------------------------- filters on body records
// A body record carries the classifyDecl fields it was built from (atlasBody
// copies them verbatim); graph nodes and stars set the same fields themselves.
export const LENS_FILTER = {
  proved: (b) => b.isProved === true,
  frontier: (b) => b.isSorry === true,
  axioms: (b) => b.isAxiom === true || b.restsOnAxiom === true,
  empirical: (b) => b.isEmp === true,
  derived: (b) => !!b.emp && b.emp.role === EMP_ROLE.derived,
  structure: (b) => (b.fanIn || 0) >= 8 || b.type === 'milestone',
  roadmap: (b) => b.type === 'milestone' || b.isHeadline === true
};
// Drawer and continent clicks. Bucket and trust counts are atlas counts, so
// those clicks light atlas declarations only.
export const bucketFilter = (bk) => (b) => b.type === 'atlas' && b.honestyBucket === bk;
export const trustFilter = (t) => (b) => b.type === 'atlas' && b.trust === t;
export const regionFilter = (r) => (b) => b.region === r;
export const phaseFilter = (ph) => (b) => b.type === 'milestone' && b.phase === ph;

// What each header pill's click does: a filter, its words, and the lens or
// geometry it switches to. The filter chip adds what is lit (litText), so the
// lens's own count and unit sit beside its name, apart from the pill's.
export const STAT_LENS = {
  atlas: { filter: null, label: '', lens: 'pillars' },
  proved: { filter: LENS_FILTER.proved, label: 'Proved theorems (kernel-pure · on project axioms · compiler-trusted) & closed graph nodes', lens: 'honesty' },
  frontier: { filter: LENS_FILTER.frontier, label: 'Sorry declarations (open · permanent · tainted) & open graph nodes', lens: 'frontier' },
  axioms: { filter: LENS_FILTER.axioms, label: 'Axioms & the statements resting on them (trust L2–L5) & graph nodes with a sorry-db axiom count', lens: 'trust' },
  empirical: { filter: LENS_FILTER.empirical, label: 'Empirical world-coupled declarations', lens: 'empirical' },
  derived: { filter: LENS_FILTER.derived, label: 'Derived bounds (declarations named _matches_derived)', lens: 'pillars' },
  honesty: { filter: null, label: '', lens: 'honesty' },
  rigor: { filter: null, label: '', lens: 'honesty' },
  structure: { filter: LENS_FILTER.structure, label: 'High-leverage hubs (8 or more statements rest on each) & graph nodes', lens: 'frontier' },
  roadmap: { filter: LENS_FILTER.roadmap, label: 'Phases 0–11 node dependency graph & milestone-file declarations', geometry: 'bridge' }
};

// How many bodies of each kind a filter lights.
export function litSummary(bodies, pred) {
  const out = { atlas: 0, milestone: 0, star: 0 };
  if (!pred) return out;
  for (const b of bodies) if (pred(b)) out[b.type] = (out[b.type] || 0) + 1;
  return out;
}
const LIT_UNIT = [['atlas', 'atlas declaration', 'atlas declarations'], ['milestone', 'graph node', 'graph nodes'], ['star', 'bedrock star', 'bedrock stars']];
export function litText(summary) {
  const parts = LIT_UNIT.filter(([k]) => summary[k] > 0).map(([k, one, many]) => fmtNum(summary[k]) + ' ' + (summary[k] === 1 ? one : many));
  return 'lit: ' + (parts.length ? parts.join(' + ') : 'nothing');
}

// The drawer's chip lists, by the same filters the stat lenses use: open graph
// nodes first (the sorry-db's queue), then sorry declarations (open, permanent,
// tainted); and lit empirical declarations. Each keeps its full count, so the
// drawer can say how many it shows.
export function drawerLists(bodies, limit) {
  const sorry = bodies.filter(LENS_FILTER.frontier);
  const open = sorry.filter((b) => b.type === 'milestone').concat(sorry.filter((b) => b.type !== 'milestone'));
  const empirical = bodies.filter(LENS_FILTER.empirical);
  return { open: open.slice(0, limit), openTotal: open.length, empirical: empirical.slice(0, limit), empiricalTotal: empirical.length };
}
// Graph nodes per phase 0..11; a node with no phase on record is counted nowhere.
// null (no graph arrived) counts nothing: twelve nulls, each printed as a dash.
export function phaseCounts(milestones) {
  if (milestones === null) return new Array(12).fill(null);
  const out = new Array(12).fill(0);
  for (const b of milestones) if (Number.isInteger(b.phase) && b.phase >= 0 && b.phase <= 11) out[b.phase]++;
  return out;
}
// The sorry-db dependency graph's nodes from an /api/state payload
// (state.sorry_db.nodes, or a top-level nodes list), or null when the payload
// carries no node list: a graph that never arrived is unknown, not empty.
export function graphNodesOf(stateData) {
  const s = stateData || {};
  const sdb = (s.state || s).sorry_db || {};
  if (Array.isArray(sdb.nodes)) return sdb.nodes;
  return Array.isArray(s.nodes) ? s.nodes : null;
}

// ---------------------------------------------------------------- colours, tiers, badges
const UNKNOWN_RGB = [0.46, 0.47, 0.52];
// Pairwise CIEDE2000 >= 20 between buckets, the closed graph node and the
// bedrock star (tests/argon-decode.mjs measures it). Stars keep the bedrock
// colour in every lens, so it also stays >= 20 from every trust colour.
export const HONESTY_PALETTE = {
  substantive:     [0.20, 0.84, 0.60], // emerald
  carriesAxiom:    [0.98, 0.56, 0.20], // orange
  compilerTrusted: [0.72, 0.92, 0.30], // lime
  structural:      [0.28, 0.52, 0.86], // slate blue
  empirical:       [0.98, 0.78, 0.16], // gold
  conditional:     [0.30, 0.86, 0.98], // cyan
  uncensused:      [1.00, 0.50, 0.78], // pink
  axiom:           [0.72, 0.40, 1.00], // violet
  sorry:           [0.98, 0.24, 0.32], // crimson
  unknown:         UNKNOWN_RGB,        // grey
  milestone:       [0.90, 0.92, 0.96], // a closed sorry-db node: no proof kind to colour by
  bedrock:         [1.00, 0.72, 0.68]  // pale rose: Mathlib and Lean core (stars)
};
export function bucketColor(bucket) {
  return HONESTY_PALETTE[bucket] || UNKNOWN_RGB;
}
// Keyed by TRUST value; an unknown or absent value is grey, never kernel-pure.
// Every value can occur beside every other, so all of them and the grey are
// pairwise CIEDE2000 >= 20 apart (tests/argon-decode.mjs measures it).
export const TRUST_PALETTE = {
  [TRUST.KERNEL_PURE]:      [0.22, 0.78, 0.98], // sky
  [TRUST.MATHLIB_DEBT]:     [0.30, 0.36, 0.98], // deep blue
  [TRUST.PHYSICS_STANDARD]: [0.20, 0.85, 0.50], // green
  [TRUST.PHYSICS_EXTENDED]: [0.98, 0.76, 0.22], // amber
  [TRUST.PLACEHOLDER]:      [0.80, 0.42, 0.98], // violet
  [TRUST.COMPILER_TRUSTED]: [0.78, 0.98, 0.30], // lime
  [TRUST.SORRY]:            [0.98, 0.24, 0.32], // crimson
  [TRUST.UNSTRATIFIED]:     [0.94, 0.94, 0.96], // white
  [TRUST.UNCENSUSED]:       [0.70, 0.50, 0.28]  // brown
};
export function trustColor(trust) {
  return (trust !== undefined && trust !== null && TRUST_PALETTE[trust]) || UNKNOWN_RGB;
}
// Strata altitude tier: the TRUST ladder, with UNCENSUSED and anything unknown
// on the top, no-evidence tier beside UNSTRATIFIED, never on the sorry tier.
const TRUST_ALTITUDE = new Map(TRUST_ORDER.map((t, k) => [t, Math.min(k, TRUST_ORDER.indexOf(TRUST.UNSTRATIFIED))]));
const TOP_TIER = TRUST_ORDER.indexOf(TRUST.UNSTRATIFIED);
export function trustAltitude(trust) {
  return TRUST_ALTITUDE.has(trust) ? TRUST_ALTITUDE.get(trust) : TOP_TIER;
}
// One class per bucket (and per non-atlas body kind), styled from the palette
// by bucketBadgeCss(), so a badge is always the colour its bucket is drawn in.
const BADGE_KEYS = BUCKETS.concat(['milestone', 'bedrock']);
export function badgeClass(bucket) {
  return 'hb hb-' + (BADGE_KEYS.includes(bucket) ? bucket : 'unknown');
}
export function bucketBadgeCss() {
  const css = (rgb, a) => 'rgba(' + rgb.map((v) => Math.round(v * 255)).join(', ') + ', ' + a + ')';
  return BADGE_KEYS.map((k) => '.hb-' + k + ' { background: ' + css(bucketColor(k), 0.2) + '; color: ' + css(bucketColor(k), 1) + '; }').join('\n') +
    '\n.hb-trust { background: rgba(148, 163, 184, 0.16); color: rgb(203, 213, 225); }';
}
// The source dock's gutter badge: proved and structural lines say how many
// statements they rest on (FANO), in the Atlas inspector's words, so the
// number is never read as leverage (that is fan-in).
const RESTS_ON_BUCKETS = new Set(['substantive', 'carriesAxiom', 'compilerTrusted', 'structural']);
export function dockBadgeText(rec) {
  return RESTS_ON_BUCKETS.has(rec.honestyBucket) ? rec.badge + ' · rests on ' + rec.fanOut : rec.badge;
}

// The colour of body b under each lens. ctx: { nRegions, session }.
const LENS_RGB = {
  plain: [0.35, 0.65, 0.95], empLit: [0.98, 0.82, 0.20], empSorry: [0.92, 0.32, 0.46], empDim: [0.18, 0.30, 0.48],
  ready: [0.18, 0.96, 0.58], open: [0.98, 0.32, 0.45], hub: [0.98, 0.78, 0.22], frontierDim: [0.18, 0.38, 0.58],
  justBorn: [1.0, 0.92, 0.38], unborn: [0.12, 0.16, 0.26]
};
export function lensColor(mode, b, ctx) {
  if (b.type === 'star') return bucketColor('bedrock');
  if (mode === 'honesty') return bucketColor(b.honestyBucket);
  if (mode === 'trust') return trustColor(b.trust);
  if (mode === 'empirical') return b.isEmp ? LENS_RGB.empLit : (b.isSorry ? LENS_RGB.empSorry : LENS_RGB.empDim);
  if (mode === 'frontier') {
    if (b.isSorry) return b.nodeStatus === 'ready' ? LENS_RGB.ready : LENS_RGB.open;
    return (b.fanIn || 0) >= 15 ? LENS_RGB.hub : LENS_RGB.frontierDim;
  }
  if (mode === 'pillars') return regionColor(b.region, ctx.nRegions);
  if (mode === 'timelapse') {
    const st = timelapseState(b, ctx.session);
    if (st === 'new') return LENS_RGB.justBorn;
    if (st === 'unborn') return LENS_RGB.unborn;
    return regionColor(b.region, ctx.nRegions);
  }
  return LENS_RGB.plain;
}
// The timelapse hides what was not yet born; every other lens hides nothing.
export function lensVisible(mode, b, ctx) {
  return mode !== 'timelapse' || b.type === 'star' || timelapseState(b, ctx.session) !== 'unborn';
}
// A body's session on record: the session its sorry closed (PROV), else its
// file-origin estimate (BRTH); null when neither is known.
export function bodySession(b) {
  return b.sorryClosed || b.birth || null;
}
// 'undated' (no session on record: shown, never flashed as new), 'unborn',
// 'new' (born within the last 18 sessions) or 'born', at timelapse session t.
export function timelapseState(b, t) {
  const s = bodySession(b);
  if (s === null) return 'undated';
  if (s > t) return 'unborn';
  return t - s <= 18 ? 'new' : 'born';
}
// The newest session any body or the sorry-db records, or null.
export function sessionMax(bodies, sdbSession) {
  let best = num(sdbSession);
  for (const b of bodies) {
    const s = bodySession(b);
    if (s !== null && (best === null || s > best)) best = s;
  }
  return best;
}

// ---------------------------------------------------------------- regions, angles and the body budget
// REGN: a region index below atlas.R, or NONE_U8 for bedrock. -1 means none.
export function regionOf(raw, R) {
  return raw === NONE_U8 || !(raw >= 0 && raw < R) ? -1 : raw;
}
// The Atlas's own continent colours (styles/theme.js --atlas-region-0..12, the
// dark half /atlas draws on its galaxy stage), so a continent is one colour on
// /atlas and /argon; angular neighbours stay CIEDE2000 >= 15 apart. An atlas
// with more regions than tokens gets R evenly spaced hues. No region is grey.
export const REGION_HEX = ['#5b8fd6', '#3fa9b1', '#8f78d8', '#cf74bd', '#5fae7f', '#b3a04a', '#4c9bd1', '#62b8a5', '#8080d0', '#45b5b5', '#b56ea3', '#8a9ad0', '#8c8c8c'];
const REGION_RGB = REGION_HEX.map((h) => [1, 3, 5].map((k) => parseInt(h.slice(k, k + 2), 16) / 255));
export function regionColor(r, R) {
  if (!(r >= 0 && r < R)) return UNKNOWN_RGB;
  if (R <= REGION_RGB.length) return REGION_RGB[r];
  const h = r / R, s = 0.72, l = 0.60;
  const q = l < 0.5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q;
  const ch = (t) => {
    t = ((t % 1) + 1) % 1;
    if (t < 1 / 6) return p + (q - p) * 6 * t;
    if (t < 1 / 2) return q;
    if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6;
    return p;
  };
  return [ch(h + 1 / 3), ch(h), ch(h - 1 / 3)];
}
const normAngle = (a) => { a %= TWO_PI; return a < 0 ? a + TWO_PI : a; };
// Each region's sector [a0, a1) and mid-angle, in the frame atlas.polar() and
// atlas.modulePolar() use: RANG's start, normalised as zones.js does, so widths
// are unequal and region 0 starts where RANG starts. The producer writes each
// pair as start, start + width (scripts/build-proof-atlas.py stage9_layout), so
// the width is the raw difference. Comparing the two normalised ends instead
// widens an empty region (equal ends) to a full turn, and float32 can leave a
// full turn's ends a few 1e-8 apart, a sliver. A pair written across the wrap
// (end below start) adds a turn. Without an atlas, n even sectors from angle 0
// (the filename regions of a graph-only view).
export function regionSectors(atlas, n) {
  const out = [];
  if (atlas && atlas.S && atlas.S.RANG && atlas.R) {
    for (let r = 0; r < atlas.R; r++) {
      const start = atlas.S.RANG[2 * r], end = atlas.S.RANG[2 * r + 1];
      const width = Math.min(TWO_PI, end < start ? end - start + TWO_PI : end - start);
      const a0 = normAngle(start);
      out.push({ a0, a1: a0 + width, mid: a0 + width / 2 });
    }
    return out;
  }
  for (let r = 0; r < n; r++) out.push({ a0: r / n * TWO_PI, a1: (r + 1) / n * TWO_PI, mid: (r + 0.5) / n * TWO_PI });
  return out;
}
// The continent label's angle: the middle of its sector, or null.
export function labelAngle(sectors, r) {
  return sectors[r] ? sectors[r].mid : null;
}
// Where the continent label is drawn, [x, y, z], or null: its angle in the
// frame bodyTarget lays bodies out in (angle θ at x = cos θ, z = sin θ), just
// past the outer ring, below the disc on the bridge and on it elsewhere.
export const LABEL_RING = 1.12;
export function labelWorld(sectors, r, geometry) {
  const ang = labelAngle(sectors, r);
  if (ang === null) return null;
  return [Math.cos(ang) * LABEL_RING, geometry === 'bridge' ? -0.34 : 0.02, Math.sin(ang) * LABEL_RING];
}
// theta moved into sector s (the nearer edge when it falls outside).
function intoSector(theta, s) {
  let t = theta;
  while (t < s.a0) t += TWO_PI;
  while (t >= s.a0 + TWO_PI) t -= TWO_PI;
  if (t < s.a1) return t;
  const pad = Math.min(0.01, (s.a1 - s.a0) / 4);
  return t - s.a1 < s.a0 + TWO_PI - t ? s.a1 - pad : s.a0 + pad;
}
// A graph node's angle: its own module's polar angle when the atlas has the
// module, so the node sits over its file's declarations; else its region's
// middle spread over the sector; else (no region) round the circle. frac in
// [0, 1) spreads nodes of one file; the result stays inside the sector.
const NODE_SPREAD = 0.06;
export function nodeAngle(b, sectors, frac) {
  const s = b.region >= 0 ? sectors[b.region] : null;
  if (!s) return frac * TWO_PI;
  const onModule = typeof b.moduleTheta === 'number';
  const spread = onModule ? NODE_SPREAD : (s.a1 - s.a0) * 0.8;
  return intoSector((onModule ? b.moduleTheta : s.mid) + (frac - 0.5) * spread, s);
}
// Dependency depth as a fraction of the atlas's deepest ring (atlas.maxDepth);
// n/a depth sits on the floor.
export function depthNorm(depth, maxDepth) {
  if (depth === null || depth === undefined) return 0;
  return Math.min(1, depth / Math.max(1, maxDepth || 0));
}
// How many declarations, graph nodes and stars get a body. Declarations come
// first; graph nodes keep a reserve of up to 1,024 and stars up to 1,024, so a
// growing atlas squeezes declarations last. capped says whether anything was left out.
export const STAR_CAP = 1024, MILESTONE_RESERVE = 1024;
export function planBodies(nDecl, nMilestones, nStars, maxBodies) {
  const stars = Math.min(nStars, STAR_CAP);
  const decl = Math.max(0, Math.min(nDecl, maxBodies - Math.min(nMilestones, MILESTONE_RESERVE) - stars));
  const milestones = Math.max(0, Math.min(nMilestones, maxBodies - decl - stars));
  const starsDrawn = Math.max(0, Math.min(stars, maxBodies - decl - milestones));
  return { decl, milestones, stars: starsDrawn, capped: decl < nDecl || milestones < nMilestones || starsDrawn < nStars };
}

// ---------------------------------------------------------------- body records
// Module file -> { region, modIdx, theta } for every atlas module, so a graph
// node can take its file's continent and angle.
export function moduleIndex(atlas) {
  const out = new Map();
  for (let m = 0; m < atlas.M; m++) {
    out.set(atlas.moduleFile(m), { modIdx: m, region: regionOf(atlas.S.MREG[m], atlas.R), theta: atlas.modulePolar(m)[1] });
  }
  return out;
}
// The repo path Argon opens for a module file.
function leanPath(modFile) {
  if (!modFile) return 'PhysProof.lean';
  return modFile.startsWith('PhysProof') ? modFile : 'PhysProof/' + modFile.replace(/\.lean$/, '') + '.lean';
}
// The record Argon draws for declaration i: the classification fields copied
// verbatim from classifyDecl (c), the rest read from the sections.
export function atlasBody(atlas, i, c) {
  const S = atlas.S;
  const modIdx = S.MODL[i] === NONE_U16 ? -1 : S.MODL[i];
  const rawRegion = S.REGN[i];
  const name = atlas.name(i);
  const [pr, ptheta] = atlas.polar(i);
  const R_MAX = (atlas.world && atlas.world.R_MAX) || 1.0;
  return {
    type: 'atlas', atlasIdx: i, id: name, name,
    modulePath: leanPath(modIdx >= 0 ? atlas.moduleFile(modIdx) : ''), modIdx,
    line: S.LINE[i] || null,
    region: regionOf(rawRegion, atlas.R), rawRegion, regionName: atlas.regionName(rawRegion),
    kindName: c.kindName, statusName: c.statusName, trust: c.trust, trustName: c.trustLabel,
    depth: S.DPTH[i] === NONE_U8 ? null : S.DPTH[i],
    height: S.HGHT[i] === NONE_U8 ? null : S.HGHT[i],
    fanIn: S.FANI[i], fanOut: S.FANO[i],
    // PROV: the session a sorry was closed; BRTH: the file-origin estimate
    sorryClosed: S.PROV[i] || null, birth: S.BRTH[i] || null,
    isSorry: c.isSorry, sorryKind: c.sorryKind, isAxiom: c.isAxiom, restsOnAxiom: c.restsOnAxiom, isProved: c.isProved,
    isEmp: c.isEmp, isHeadline: c.isHeadline, honestyBucket: c.honestyBucket, badge: c.badge, emp: c.emp,
    polarR: pr / Math.max(0.001, R_MAX), polarTheta: ptheta
  };
}
// A sorry-db graph node is open while its status says so; with no status on
// record, while it still counts sorries. A closed node's sorry_count is history.
const CLOSED_NODE_STATUS = new Set(['done', 'proved']);
export function nodeIsOpen(nd) {
  if (typeof nd.status === 'string' && nd.status) return !CLOSED_NODE_STATUS.has(nd.status);
  return (nd.sorry_count || 0) > 0;
}
// A graph node's continent: its file's atlas module region; without an atlas,
// the filename guess over the default nine regions.
export function nodeRegion(nd, modules) {
  const file = nd.file || 'PhysProof.lean';
  if (modules) return modules.has(file) ? modules.get(file).region : -1;
  if (/Information|Computation|Awareness|Complexity|Wheeler|ItFromBit|Metatheory/i.test(file)) return 1;
  if (/GUT|StandardModel/i.test(file)) return 2;
  if (/Gravity|Cosmology|Pregeometry/i.test(file)) return 3;
  if (/Quantum/i.test(file)) return 4;
  if (/CondensedMatter|Astrophysics/i.test(file)) return 5;
  if (/Thermodynamics|Fluid/i.test(file)) return 6;
  if (/Algebra|Analysis|Measure|Category|Topology|Combinatorics/i.test(file)) return 7;
  if (nd.track === 'V' || /Validation/i.test(file)) return 8;
  return 0;
}
// The record for sorry-db graph node nd (index m). A node carries no proof
// kind, trust level or empirical role, so it claims none; numbers it does not
// carry (depth, sessions) stay null. Fan-in counts the nodes it blocks (they
// rest on it), fan-out the nodes it is blocked by, as FANI/FANO do.
export function graphNodeBody(nd, m, modules, regionNames) {
  const file = nd.file || 'PhysProof.lean';
  const open = nodeIsOpen(nd);
  const region = nodeRegion(nd, modules);
  const mod = modules && modules.get(file);
  const deps = nd.blockedBy || nd.deps || [];
  const blocks = nd.blocks || [];
  return {
    type: 'milestone', milestoneIdx: m,
    id: nd.id || nd.name || ('milestone_' + m),
    name: nd.label || nd.name || nd.id || ('milestone_' + m),
    modulePath: file, line: nd.line || null,
    region, regionName: region >= 0 ? (regionNames[region] || 'Physics') : 'No atlas module',
    moduleTheta: mod ? mod.theta : null,
    phase: typeof nd.phase === 'number' ? nd.phase : null,
    pillar: nd.pillar || null, track: nd.track || null,
    nodeStatus: nd.status || null,
    statusName: open ? (nd.status || 'open') : 'done',
    kindName: 'dependency-node',
    trust: undefined, trustName: 'no trust data (sorry-db node)',
    depth: null, height: null,
    fanIn: blocks.length, fanOut: deps.length,
    sorryClosed: null, birth: null,
    isSorry: open, isAxiom: false, restsOnAxiom: (nd.axiom_count || 0) > 0, isProved: !open,
    isEmp: false, isHeadline: true,
    honestyBucket: open ? 'sorry' : 'milestone',
    badge: open ? (nd.status === 'ready' ? 'READY' : 'OPEN SORRY') : 'DONE',
    deps, blocks, dependents: [], linkedAtlasIdxs: [],
    priorityScore: nd.contagion ? Number(nd.contagion) : 0,
    notes: nd.desc || nd.relevance || nd.notes || '',
    relevance: nd.relevance || '',
    bodyMd: nd.body || '',
    extLinks: nd.links || [],
    axiomCount: nd.axiom_count || 0,
    sorryCount: nd.sorry_count || 0
  };
}
// The record for bedrock star s (atlas node nDecl + s): no continent, no
// project trust level. Its fan-in is its citing declarations (what FANI
// holds for a star), its fan-out its FANO (nothing in the project).
export function starBody(atlas, s) {
  const rawIdx = atlas.nDecl + s;
  const name = atlas.name(rawIdx);
  return {
    type: 'star', starIdx: s, atlasIdx: rawIdx, id: name, name,
    modulePath: 'Mathlib/Core', line: null,
    region: -1, regionName: 'Mathematical Bedrock (Mathlib & Lean core)',
    kindName: 'bedrock-star', statusName: 'bedrock',
    trust: undefined, trustName: 'bedrock: Mathlib & Lean core',
    depth: null, height: null, fanIn: atlas.citers(rawIdx), fanOut: atlas.S.FANO[rawIdx],
    sorryClosed: null, birth: null,
    isSorry: false, isAxiom: false, restsOnAxiom: false, isProved: false, isEmp: false, isHeadline: false,
    honestyBucket: 'bedrock', badge: 'BEDROCK'
  };
}
// Size, brightness, pulse and GPU type of a body: hubs (fan-in) and milestone
// files grow, sorries grow and open graph nodes pulse.
export function bodyStyle(b) {
  if (b.type === 'star') return { radius: 0.0034, visible: 0.85, energy: 0.0, typeCode: 2, layer: 0 };
  if (b.type === 'milestone') return { radius: b.isSorry ? 0.019 : 0.0145, visible: 1.0, energy: b.isSorry ? 0.25 : 0.0, typeCode: 1, layer: Math.max(0, b.region) };
  const radius = 0.0040 + Math.min(0.011, Math.log2(1 + (b.fanIn || 0)) * 0.0015) + (b.isHeadline ? 0.0032 : 0) + (b.isSorry ? 0.004 : 0);
  return { radius, visible: 1.0, energy: 0.0, typeCode: 0, layer: Math.max(0, b.region) };
}
// The tint of a dependency-graph edge into graph node b: open nodes pull red.
export function edgeTint(b) {
  return b.isSorry ? { r: 0.96, g: 0.42, b: 0.55 } : { r: 0.24, g: 0.72, b: 0.96 };
}
// An atlas node index (an ETGT or reverse-CSR target) as a body index, or -1
// when that node has no body: never read an atlas index as a body index.
export function bodyOfAtlas(atlasToBody, t) {
  return atlasToBody && t >= 0 && t < atlasToBody.length ? atlasToBody[t] : -1;
}
// The bodies declaration i rests on ('up': its ETGT row) or that rest on it
// ('down': the reverse CSR), from the first `limit` edges, undrawn ones skipped.
export function linkedBodies(atlas, atlasToBody, i, dir, limit) {
  const off = dir === 'up' ? atlas.S.EOFF : atlas.rev.off;
  const tgt = dir === 'up' ? atlas.S.ETGT : atlas.rev.tgt;
  const out = [];
  for (let k = off[i]; k < Math.min(off[i + 1], off[i] + limit); k++) {
    const b = bodyOfAtlas(atlasToBody, tgt[k]);
    if (b >= 0) out.push(b);
  }
  return out;
}

// ---------------------------------------------------------------- layout
// Where body b (index i) sits in each geometry, as [x, y, z]. ctx: { sectors
// (regionSectors), nStars, maxDepth, R_MAX, modulePolar (m -> [r, theta]) or
// null, nMilestones, targetOf (body index -> [x, y, z]) }. Angles are the
// atlas's own, so a declaration, its graph node and its continent label line up.
export function bodyTarget(mode, b, i, ctx) {
  const sector = b.region >= 0 ? ctx.sectors[b.region] : null;
  const nStars = Math.max(1, ctx.nStars);
  if (mode === 'cosmos') {
    if (b.type === 'star') {
      const idx = b.starIdx;
      const phi = Math.acos(1 - 2 * ((idx + 0.5) / nStars));
      const theta = Math.PI * (1 + Math.sqrt(5)) * idx;
      const r = 0.06 + (idx % 7) * 0.022;
      return [r * Math.sin(phi) * Math.cos(theta), r * Math.cos(phi) * 0.85, r * Math.sin(phi) * Math.sin(theta)];
    }
    if (b.type === 'atlas') {
      const r = 0.25 + (b.polarR || 0.5) * 0.82;
      const theta = b.polarTheta;
      const wave = Math.sin(theta * 3 + r * 6) * 0.04;
      return [Math.cos(theta) * r, (depthNorm(b.depth, ctx.maxDepth) - 0.35) * 0.55 + wave + (b.isSorry ? 0.14 : 0), Math.sin(theta) * r];
    }
    const phaseFrac = (b.phase || 0) / 11;
    const r = 0.34 + phaseFrac * 0.72;
    const theta = nodeAngle(b, ctx.sectors, (b.milestoneIdx * 0.6180339) % 1);
    return [Math.cos(theta) * r, 0.24 + phaseFrac * 0.34 + (b.isSorry ? 0.08 : 0), Math.sin(theta) * r];
  }
  if (mode === 'strata') {
    if (b.type === 'star') {
      const ang = (b.starIdx / nStars) * TWO_PI * 5;
      const r = 0.08 + (b.starIdx / nStars) * 0.65;
      return [Math.cos(ang) * r, -0.52, Math.sin(ang) * r];
    }
    const cx = sector ? Math.cos(sector.mid) * 0.62 : 0;
    const cz = sector ? Math.sin(sector.mid) * 0.62 : 0;
    const localHash = (i * 2654435761) >>> 0;
    const localAng = ((localHash & 0xfff) / 4096) * TWO_PI;
    const localRad = (((localHash >>> 12) & 0xfff) / 4096) * 0.22;
    // trustAltitude: uncensused, unknown and absent trust share the top
    // (no-evidence) tier with unstratified, never the sorry or kernel-pure tier
    const ty = -0.38 + trustAltitude(b.trust) * 0.14 + 0.22 * depthNorm(b.depth, ctx.maxDepth) + (b.type === 'milestone' ? 0.08 : 0);
    return [cx + Math.cos(localAng) * localRad, ty, cz + Math.sin(localAng) * localRad];
  }
  if (mode === 'nebula') {
    if (b.type === 'star') {
      const phi = Math.acos(1 - 2 * ((b.starIdx + 0.5) / nStars));
      const theta = Math.PI * (1 + Math.sqrt(5)) * b.starIdx;
      return [0.14 * Math.sin(phi) * Math.cos(theta), 0.14 * Math.cos(phi), 0.14 * Math.sin(phi) * Math.sin(theta)];
    }
    if (b.type === 'atlas' && ctx.modulePolar && b.modIdx >= 0) {
      const m = b.modIdx;
      const [mRadRaw, mt] = ctx.modulePolar(m);
      const mr = 0.28 + (mRadRaw / Math.max(0.001, ctx.R_MAX)) * 0.85;
      const h = (i * 1597334677) >>> 0;
      const oTheta = ((h & 0xfff) / 4096) * TWO_PI;
      const oPhi = (((h >>> 12) & 0xfff) / 4096 - 0.5) * Math.PI;
      const oR = 0.015 + (((h >>> 24) & 0xff) / 255) * 0.055;
      return [Math.cos(mt) * mr + Math.cos(oPhi) * Math.cos(oTheta) * oR, ((m % 17) / 17 - 0.5) * 0.55 + Math.sin(oPhi) * oR, Math.sin(mt) * mr + Math.cos(oPhi) * Math.sin(oTheta) * oR];
    }
    const linked = b.linkedAtlasIdxs && b.linkedAtlasIdxs[0];
    const at = linked !== undefined ? ctx.targetOf(linked) : null;
    if (at) return [at[0], at[1] + 0.09, at[2]];
    const ang = ((b.milestoneIdx || 0) / Math.max(1, ctx.nMilestones)) * TWO_PI;
    // no phase on record: the middle of 0..11
    return [Math.cos(ang) * 0.65, ((typeof b.phase === 'number' ? b.phase : 5.5) / 11 - 0.5) * 0.6, Math.sin(ang) * 0.65];
  }
  if (mode === 'bridge') {
    if (b.type === 'star') {
      const ang = (b.starIdx / nStars) * TWO_PI;
      const r = 0.05 + (b.starIdx % 16) * 0.011;
      return [Math.cos(ang) * r, -0.38, Math.sin(ang) * r];
    }
    if (b.type === 'atlas') {
      const r = 0.22 + (b.polarR || 0.5) * 0.88;
      return [Math.cos(b.polarTheta) * r, -0.36 + 0.12 * depthNorm(b.depth, ctx.maxDepth), Math.sin(b.polarTheta) * r];
    }
    const phaseFrac = (b.phase || 0) / 11;
    const r = 0.22 + phaseFrac * 0.82;
    const theta = nodeAngle(b, ctx.sectors, (b.milestoneIdx * 0.381966) % 1);
    return [Math.cos(theta) * r, 0.34 + (b.isSorry ? 0.08 : 0), Math.sin(theta) * r];
  }
  return [0, 0, 0];
}

// ---------------------------------------------------------------- inspector rows
// The inspector's metric boxes [label, value]; provenance is named as the Atlas
// inspector names it, and a number the record does not carry is a dash.
export function inspectorMetrics(b) {
  const dash = (v) => (v === null || v === undefined ? '—' : String(v));
  return [
    ['Continent', b.regionName],
    ['Kind', b.kindName],
    ['Depth / Height', 'D:' + dash(b.depth) + ' · H:' + dash(b.height)],
    ['Fan-In / Fan-Out', dash(b.fanIn) + ' → ' + dash(b.fanOut)],
    ['Sorry closed', b.sorryClosed ? 'session ' + b.sorryClosed : '—'],
    ['File origin estimate', b.birth ? 'session ' + b.birth : '—'],
    ['Honest Bucket', bucketLabel(b.honestyBucket)]
  ];
}

function measure(v, u, unit) {
  return fracText(v) + (u != null && u !== '' ? ' ± ' + fracText(u) : '') + (unit ? ' ' + unit : '');
}
// '501/4' reads as 125.25, with the exact fraction kept beside it.
function fracText(s) {
  const m = /^(-?\d+)\/(\d+)$/.exec(String(s));
  if (!m || Number(m[2]) === 0) return String(s);
  const v = Number(m[1]) / Number(m[2]);
  return String(Number(v.toPrecision(6))) + ' (exact ' + s + ')';
}

// Inspector rows [label, value, isCode] for a decoded empirical record and
// its detail-shard entry (`rec` = shard.nodes[i].emp, or undefined before the
// shard arrives). Values are plain text; the caller escapes them.
export function empiricalRows(emp, rec) {
  if (!emp) return [];
  const rows = [['Role', emp.roleWord, false]];
  if (emp.klassWord) rows.push(['Class', emp.klassWord, false]);
  if (emp.verdictText) rows.push(['Verdict', emp.verdictText, false]);
  if (emp.positionText) rows.push(['Position', emp.positionText, false]);
  if (rec && typeof rec === 'object') {
    const experiment = rec.dn || rec.l_experimentName;
    if (experiment) rows.push(['Experiment', experiment, false]);
    if (rec.v != null) rows.push(['Value', measure(rec.v, rec.u, rec.un), true]);
    if (rec.braw) rows.push(['Bound (Lean)', rec.braw, true]);
    if (rec.mv != null) rows.push(['Measured', measure(rec.mv, rec.mu), true]);
    if (rec.lit != null && emp.role === EMP_ROLE.negation) rows.push(['Proves', rec.lit + ' ∉ the interval', true]);
    if (typeof rec.m === 'number' && Number.isFinite(rec.m)) rows.push(['Margin', rec.m.toFixed(2) + ' decades of room', false]);
    if (Array.isArray(rec.meas) && rec.meas.length) rows.push(['Built from', rec.meas.length + ' cited measurement' + (rec.meas.length === 1 ? '' : 's'), false]);
    const source = rec.l_source || rec.cite;
    const year = rec.l_year || rec.y;
    if (source) rows.push(['Source', source + (year ? ' (' + year + ')' : ''), false]);
  }
  for (const note of emp.notes) rows.push(['Note', note, false]);
  return rows;
}
