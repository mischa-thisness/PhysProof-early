#!/usr/bin/env node
// The empirical verdict (dashboard/src/atlas/data/verdict.js) that the Atlas
// inspector, the Atlas hover line, the legend and Argon all print, against the
// producer's own tally. Offline, no build, no browser:
//   1. every EMPQ bit pattern on every role, against a rule written from the
//      enum names (own miss, mutant, a falsifier or negation role, CONTAINED,
//      NEGATED, falsifier chain), the negation note on every EMPX byte, and
//      every verdict word by value;
//   2. ui/inspect.js, main.js and Argon take the verdict and its words from
//      verdict.js and read no verdict bit themselves; the empirical lens colour
//      (gl/points.js), transcribed from its GLSL, paints the outside, own-miss
//      and mutant colours on exactly the rows the legend counts there, on
//      every role and byte, and the legend's outside row is verdict.js's;
//   3. the legend's accuracy tally (ui/legend.js accuracyTally), the v2
//      --empirical fixture and a real atlas (argv[2], or .proof-atlas at the
//      repo root) against manifest.validation.verdict; a loaded atlas without
//      that tally fails, it is never skipped.
//
//   node tests/atlas-verdict.mjs [atlasDir]
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { EMP_ROLE, EMP_ROLE_NAMES, EMP_KLASS_NAMES, EMPQ, EMPX } from '../dashboard/src/atlas/data/format.js';
import { buildAtlas } from '../dashboard/src/atlas/data/loader.js';
import { empVerdict, VERDICT_LINE, HOVER_WORD, NEGATION_NOTE, negationNote } from '../dashboard/src/atlas/data/verdict.js';
import { accuracyTally } from '../dashboard/src/atlas/ui/legend.js';
import { stripComments, stripSelfTest } from './js-source.mjs';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
const scratchDirs = [];
const cleanup = () => { for (const dir of scratchDirs.splice(0)) rmSync(dir, { recursive: true, force: true }); };
process.on('exit', cleanup);
// A SIGINT or SIGTERM is honoured only between steps: the checks run
// synchronously, so one that arrives mid-run waits for the run to end, and one
// that kills the python child fails the run. The 'exit' hook removes the
// scratch dir either way; a handler that does run exits 128 + the signal number.
for (const [sig, code] of [['SIGINT', 130], ['SIGTERM', 143]]) process.on(sig, () => { cleanup(); process.exit(code); });
let fails = 0, checks = 0;
const ok = (c, m) => { checks++; if (!c) { fails++; console.log('  FAIL ' + m); } };
const eq = (a, b, m) => ok(JSON.stringify(a) === JSON.stringify(b), m + ': got ' + JSON.stringify(a) + ', want ' + JSON.stringify(b));

// ---------------------------------------------------------------- 1. the rule, from the names
// scripts/build-proof-atlas.py: OWN_MISS and MUTANT ride only on a negated
// claim, CONTAINED is the primary claim's, NEGATED is set by ANY negation on
// the statement. So a falsifier or negation role (the producer's record of a
// proved negation, the Book's OUT column) reads outside whatever CONTAINED
// says, otherwise CONTAINED outranks NEGATED (the verdict tally counts a
// contained prediction or derived lock as inside), and a falsifier chain with
// neither bit is a hypothesis.
function expected(role, q) {
  const has = (name) => (q & EMPQ[name]) !== 0;
  if (has('OWN_MISS')) return 'own-miss';
  if (has('MUTANT')) return 'mutant';
  if (EMP_ROLE_NAMES[role] === 'falsifier' || EMP_ROLE_NAMES[role] === 'negation') return 'outside';
  if (has('CONTAINED')) return 'inside';
  if (has('NEGATED')) return 'outside';
  return EMP_ROLE_NAMES[role] === 'falsifier_chain' ? 'hypothesis' : null;
}
{
  let bad = 0;
  for (const role of Object.values(EMP_ROLE)) for (let q = 0; q < 256; q++) if (empVerdict(role, q) !== expected(role, q)) { if (bad++ < 5) console.log('  role ' + EMP_ROLE_NAMES[role] + ' q ' + q + ': ' + empVerdict(role, q)); }
  eq(bad, 0, 'empVerdict = the rule on every role and EMPQ byte');
  const R = EMP_ROLE, Q = EMPQ;
  eq([
    empVerdict(R.derived, Q.CONTAINED | Q.NEGATED), empVerdict(R.prediction, Q.CONTAINED | Q.NEGATED), empVerdict(R.falsifier, Q.NEGATED),
    empVerdict(R.falsifier, Q.NEGATED | Q.OWN_MISS), empVerdict(R.mutant_rejected, Q.CONTAINED | Q.NEGATED | Q.MUTANT),
    empVerdict(R.falsifier_chain, 0), empVerdict(R.falsifier_chain, Q.NEGATED), empVerdict(R.prediction, 0),
    empVerdict(R.falsifier, Q.CONTAINED | Q.NEGATED), empVerdict(R.negation, EMP_KLASS_NAMES.indexOf('HYPOTHESIS_POSITION') | Q.CONTAINED | Q.NEGATED),
    empVerdict(R.derived, Q.CONTAINED | Q.NEGATED | Q.OWN_MISS)
  ], ['inside', 'inside', 'outside', 'own-miss', 'mutant', 'hypothesis', 'outside', null, 'outside', 'outside', 'own-miss'],
  'named cases: a contained prediction or lock with a negation beside it reads inside, a contained falsifier or negation outside, an own miss outranks CONTAINED');
  // the note: ALSO_NEGATED says the statement carries a negated claim too;
  // otherwise a negation beside a claim that reads inside is noted, nothing else
  let badNote = 0;
  for (const role of Object.values(EMP_ROLE)) for (let q = 0; q < 256; q++) for (let x = 0; x < 256; x++) {
    const want = (x & EMPX.ALSO_NEGATED) ? 'also' : ((q & EMPQ.NEGATED) && expected(role, q) === 'inside') ? 'beside' : null;
    if (negationNote(role, q, x) !== (want && NEGATION_NOTE[want])) { if (badNote++ < 5) console.log('  role ' + EMP_ROLE_NAMES[role] + ' q ' + q + ' x ' + x + ': ' + negationNote(role, q, x)); }
  }
  eq(badNote, 0, 'negationNote = the rule on every role, EMPQ and EMPX byte');
  // every word by value: the Atlas inspector's verdict lines, the hover words, the notes
  eq(VERDICT_LINE, {
    'own-miss': '○ own miss — the project’s own prediction riding on this statement, proved outside its benchmark band (YAML pass: false, corroborated by a proved negation)',
    mutant: '○ outside — a planted error, rejected as it should be',
    outside: '○ outside — proved not inside the band',
    inside: '● inside its band',
    hypothesis: '△ hypothesis — if the datum sits inside, the theory is out'
  }, 'the verdict line for each verdict');
  eq(HOVER_WORD, { 'own-miss': 'our own miss, proved', mutant: 'mutant rejected', inside: 'inside its band', outside: 'outside the band' }, 'the hover word for each verdict (none for a hypothesis)');
  eq(NEGATION_NOTE, { also: 'this statement also carries a negated claim', beside: 'a proved negation also rides on this statement' }, 'the two negation notes');
}

// ---------------------------------------------------------------- 2. every surface asks verdict.js
// Comments stripped by a scanner that keeps string, template and regex literals
// whole (tests/js-source.mjs), so a comment can neither satisfy nor trip a
// check; the shader source in gl/points.js has its GLSL comments stripped too.
eq(stripSelfTest(), [], 'the comment stripper keeps the code after a string holding //, a regex or a template');
const read = (f, opts) => stripComments(readFileSync(join(ROOT, f), 'utf8'), opts);
const inspect = read('dashboard/src/atlas/ui/inspect.js');
const main = read('dashboard/src/atlas/main.js');
const decode = read('dashboard/src/argon/decode.js');
const legend = read('dashboard/src/atlas/ui/legend.js');
const points = read('dashboard/src/atlas/gl/points.js', { templates: 'glsl' });
const count = (src, s) => src.split(s).length - 1;
const between = (src, from, to) => { const a = src.indexOf(from); return a < 0 ? '' : src.slice(a, src.indexOf(to, a + from.length)); };
ok(/import \{ empVerdict, VERDICT_LINE, negationNote \} from '\.\.\/data\/verdict\.js';/.test(inspect), 'ui/inspect.js imports the verdict, its lines and the negation note');
ok(/import \{ empVerdict, HOVER_WORD \} from '\.\/data\/verdict\.js';/.test(main), 'main.js imports the verdict and its hover words');
ok(/import \{ empVerdict, VERDICT_LINE, NEGATION_NOTE, negationNote \} from '\.\.\/atlas\/data\/verdict\.js';/.test(decode), 'Argon decode.js imports the verdict, its lines and the negation notes');
{
  // the inspector: EMPQ is read once, whole, and its verdict bits only through verdict.js
  const fn = between(inspect, 'function touchesTheWorld(', '\n  }\n');
  const band = between(fn, 'if (isBand) {', 'if (Array.isArray(em.ds)');
  ok(fn.length > 0 && band.length > 0, 'inspector: touchesTheWorld and its band block are found');
  eq([count(fn, 'const q = S.EMPQ[i], x = S.EMPX[i];'), (fn.match(/\bq\s*=(?!=)/g) || []).length], [1, 1], 'inspector: EMPQ read once, whole, never reassigned');
  eq((fn.match(/~|&\s*\d/g) || []), [], 'inspector: no bare-number mask or bit flip on the empirical bytes');
  eq((band.match(/EMPQ\.|\bq\s*&/g) || []), [], 'inspector band block: no EMPQ bit read of its own (verdict.js reads them)');
  eq([count(band, 'const vk = empVerdict(role, q);'), count(band, "if (VERDICT_LINE[vk]) kv('verdict', VERDICT_LINE[vk]);"), count(band, 'const negNote = negationNote(role, q, x);'), count(band, "if (negNote) kv('note', negNote);")],
    [1, 1, 1, 1], 'inspector: the verdict, its line and the negation note come from verdict.js');
  ok(/const beadCol = vk === 'own-miss' \? [^:]+ : vk === 'mutant' \? [^:]+ : vk === 'outside' \? /.test(band), 'inspector: the bead colour follows the verdict');
  // the hover line: the same, with the hover words
  const line = between(main, 'export function empiricalLine(', '\n}\n');
  ok(line.length > 0, 'hover line: empiricalLine is found');
  eq([count(line, 'const q = S.EMPQ[i];'), (line.match(/\bq\s*=(?!=)/g) || []).length], [1, 1], 'hover line: EMPQ read once, whole, never reassigned');
  eq((line.match(/~|&\s*\d|EMPQ\.(?:NEGATED|CONTAINED|OWN_MISS|MUTANT)/g) || []), [], 'hover line: no bare-number mask, bit flip or verdict bit of its own');
  eq(count(line, "const verdict = HOVER_WORD[empVerdict(role, q)] || '';"), 1, 'hover line: the verdict and its word come from verdict.js');
  ok(/decodeEmpirical[\s\S]*const verdict = band \? empVerdict\(role, q\) : null;/.test(decode) && /verdictText: verdict \? VERDICT_LINE\[verdict\] : null/.test(decode) && /negationNote\(role, q, x\)/.test(decode),
    'Argon: the verdict on band roles only, its line and the negation note from verdict.js');
  // no surface keeps a copy of the words: they live in verdict.js alone
  const words = Object.values(VERDICT_LINE).concat(Object.values(NEGATION_NOTE));
  eq([inspect, main, decode, legend].map((src) => words.filter((w) => src.includes(w))), [[], [], [], []], 'no verdict line or negation note is written out on a surface');
  eq(Object.values(HOVER_WORD).filter((w) => new RegExp('[\'"`]' + w + '[\'"`]').test(main)), [], 'no hover word is written out in main.js');
  // the legend tallies through accuracyTally (section 3 runs it), nowhere inline
  eq([count(legend, 'const accCount = accuracyTally(S, hasEmp ? atlas.nDecl : 0);'), (legend.match(/accCount\.\w+(?:\[[^\]]*\])?\s*(?:\+\+|\+=|=(?!=))/g) || []).length], [1, 0], 'legend: the accuracy group is accuracyTally, never tallied inline');
  // The empirical lens colour, transcribed from the GLSL: the lens-5 branch of
  // gl/points.js run in JS on (role, q, x) for its LUT slot (GLSL reads &, ==,
  // &&, || and ?: as JS does). Slots: 15 bedrock, 63 dim, 65 datum, 66 lock,
  // 67 own miss, 68 outside, 69 mutant, 70 base, 72..75 the ramp.
  const LENS5 = '} else if (u_lens == 5) {';
  const lens5 = between(points, LENS5, '} else {').slice(LENS5.length);
  const lens5Js = lens5.replace(/\bint (\w+) =/g, 'let $1 =').replace(/\bbool (\w+) =/g, 'let $1 =').replace(/u_lut\[(\d+)\]/g, '$1');
  let slotOf = null;
  try { slotOf = new Function('empRole', 'empQ', 'empX', 'bedrock', 'let col = -1;\n' + lens5Js + '\nreturn col;'); } catch (e) { console.log('  lens 5: ' + e.message); }
  ok(!!slotOf && /u_lut\[68\]/.test(lens5) && !/[{}]/.test(lens5), 'empirical lens: its branch in gl/points.js is found whole and transcribes');
  if (slotOf) {
    const R = EMP_ROLE, Q = EMPQ, K = Object.fromEntries(EMP_KLASS_NAMES.map((n, k) => [n, k]));
    eq([slotOf(R.measurement, 0, 0, false), slotOf(R.derived, Q.CONTAINED | Q.NEGATED, 0, false), slotOf(R.mutant_rejected, Q.NEGATED | Q.MUTANT, 0, false),
      slotOf(R.falsifier, Q.NEGATED | Q.OWN_MISS, 0, false), slotOf(R.falsifier, Q.NEGATED, 0, false), slotOf(R.prediction, K.DISCRIMINATING | Q.CONTAINED | Q.NEGATED, 0, false),
      slotOf(R.prediction, K.WEAK | Q.CONTAINED, EMPX.DEFINITIONAL, false), slotOf(R.anchored, Q.NEGATED, 0, false), slotOf(R.none, Q.NEGATED, 0, false), slotOf(R.prediction, 0, 0, true)],
    [65, 66, 69, 67, 68, 72, 75, 68, 63, 15], 'empirical lens: the transcribed branch paints named rows their slots');
    // every role and byte: the verdict colours sit on exactly the rows the legend
    // counts under the same verdict, and the legend's outside row is verdict.js's
    // 'outside' on every role it lights past the datum, lock and mutant rows
    const SLOT = { outside: 68, ownMiss: 67, mutant: 69 };
    const PAST = ['none', 'datum_record', 'framework', 'measurement', 'derived', 'mutant_rejected'];
    let badSlot = 0, badVerdict = 0;
    for (const role of Object.values(EMP_ROLE)) for (let q = 0; q < 256; q++) for (const x of [0, EMPX.DEFINITIONAL]) {
      const t = accuracyTally({ EMPR: Uint8Array.of(role), EMPQ: Uint8Array.of(q), EMPX: Uint8Array.of(x) }, 1), slot = slotOf(role, q, x, false);
      const at = 'role ' + EMP_ROLE_NAMES[role] + ' q ' + q + ' x ' + x;
      for (const [k, sl] of Object.entries(SLOT)) if ((t[k] === 1) !== (slot === sl)) { if (badSlot++ < 5) console.log('  ' + at + ': legend ' + k + ' ' + t[k] + ', lens slot ' + slot); }
      const wantOut = !PAST.includes(EMP_ROLE_NAMES[role]) && empVerdict(role, q) === 'outside';
      if ((t.outside === 1) !== wantOut) { if (badVerdict++ < 5) console.log('  ' + at + ': legend outside ' + t.outside + ', verdict ' + empVerdict(role, q)); }
    }
    eq(badSlot, 0, 'empirical lens: the outside, own-miss and mutant colours sit on exactly the legend rows of that verdict (every role, EMPQ byte, DEFINITIONAL or not)');
    eq(badVerdict, 0, 'legend: every row it counts outside reads outside in verdict.js, and every row it lights that verdict.js reads outside is counted there');
  }
}

// ---------------------------------------------------------------- 3. against the producer's tally
function loadDir(dir) {
  const manifest = JSON.parse(readFileSync(join(dir, 'manifest.json'), 'utf8'));
  const bin = join(dir, 'atlas-' + manifest.hash + '.bin');
  if (!existsSync(bin)) return null;
  const buf = readFileSync(bin);
  return { manifest, atlas: buildAtlas(manifest, buf.buffer.slice(buf.byteOffset, buf.byteOffset + buf.byteLength)) };
}
// The legend's accuracy group, written from the names: the first match wins;
// the roles the lens leaves dark count nowhere; a row is outside with no own
// miss or mutant and either a falsifier or negation role (CONTAINED or not) or
// NEGATED without CONTAINED.
function expectedTally(S, nDecl) {
  const t = { ramp: [0, 0, 0, 0], datum: 0, lock: 0, outside: 0, ownMiss: 0, mutant: 0, mentions: 0 };
  const RAMP = { DISCRIMINATING: 0, WEAK: 1, NON_DISCRIMINATING: 2 };
  const BY_CONSTRUCTION = ['UNFALSIFIABLE_BY_WIDTH', 'SELF_BANDED_TAUTOLOGY', 'UNDEFINED_ZERO_WIDTH'];
  for (let i = 0; i < nDecl; i++) {
    const role = EMP_ROLE_NAMES[S.EMPR[i]], q = S.EMPQ[i], klass = EMP_KLASS_NAMES[q & EMPQ.KLASS_MASK];
    const has = (name) => (q & EMPQ[name]) !== 0;
    if (role === 'none' || role === 'datum_record' || role === 'framework') continue;
    const byC = BY_CONSTRUCTION.includes(klass) || (S.EMPX[i] & EMPX.DEFINITIONAL) !== 0;
    if (role === 'measurement') t.datum++;
    else if (role === 'derived') t.lock++;
    else if (role === 'mutant_rejected') t.mutant++;
    else if (has('OWN_MISS')) t.ownMiss++;
    else if (!has('MUTANT') && (role === 'falsifier' || role === 'negation' || (has('NEGATED') && !has('CONTAINED')))) t.outside++;
    else if (role === 'prediction' || role === 'falsifier_chain') t.ramp[byC || !(klass in RAMP) ? 3 : RAMP[klass]]++;
    else if (role === 'triangle' || role === 'anchored' || role === 'covered_axiom') t.mentions++;
  }
  return t;
}
// The legend tally on one row per branch, counted by hand: the first match wins
// (datum, lock, mutant, own miss, outside, ramp, mentions); CONTAINED keeps a
// NEGATED prediction on the ramp but not a falsifier or negation, which count
// outside; DEFINITIONAL or a by-construction class puts it at the ramp's end;
// datum records, the framework and no role count nowhere, NEGATED or not.
{
  const R = EMP_ROLE, Q = EMPQ, K = Object.fromEntries(EMP_KLASS_NAMES.map((n, k) => [n, k]));
  const rows = [
    [R.measurement, 0], [R.datum_record, 0], [R.framework, 0], [R.derived, Q.CONTAINED | Q.NEGATED | Q.OWN_MISS],
    [R.mutant_rejected, Q.CONTAINED | Q.NEGATED | Q.MUTANT], [R.falsifier, Q.NEGATED | Q.OWN_MISS], [R.prediction, Q.CONTAINED | Q.NEGATED | Q.OWN_MISS],
    [R.falsifier, Q.NEGATED], [R.negation, Q.NEGATED], [R.prediction, Q.NEGATED], [R.prediction, K.DISCRIMINATING | Q.CONTAINED | Q.NEGATED],
    [R.prediction, K.WEAK | Q.CONTAINED], [R.prediction, K.NON_DISCRIMINATING | Q.CONTAINED], [R.prediction, K.SELF_BANDED_TAUTOLOGY | Q.CONTAINED],
    [R.prediction, K.WEAK | Q.CONTAINED, EMPX.DEFINITIONAL], [R.prediction, Q.CONTAINED], [R.falsifier_chain, K.HYPOTHESIS_POSITION], [R.falsifier_chain, K.DISCRIMINATING],
    [R.triangle, 0], [R.anchored, Q.CONTAINED | Q.NEGATED], [R.covered_axiom, 0], [R.anchored, Q.NEGATED], [R.none, Q.NEGATED],
    [R.falsifier, K.WEAK | Q.CONTAINED | Q.NEGATED], [R.negation, K.HYPOTHESIS_POSITION | Q.CONTAINED | Q.NEGATED], [R.framework, Q.NEGATED]
  ];
  const S = { EMPR: Uint8Array.from(rows, (r) => r[0]), EMPQ: Uint8Array.from(rows, (r) => r[1]), EMPX: Uint8Array.from(rows, (r) => r[2] || 0) };
  const t = accuracyTally(S, rows.length);
  const want = { ramp: [2, 1, 1, 4], datum: 1, lock: 1, outside: 6, ownMiss: 2, mutant: 1, mentions: 3 };
  // the row the legend counts outside reads outside wherever a verdict is printed
  eq(rows.slice(-3, -1).map(([role, q]) => empVerdict(role, q)), ['outside', 'outside'], 'a contained falsifier or negation, counted outside by the legend, reads outside on the inspector, the hover and Argon');
  eq({ ...t, ramp: Array.from(t.ramp) }, want, 'legend accuracy tally, one row per branch, counted by hand');
  eq(expectedTally(S, rows.length), want, 'the names-written tally agrees on the same rows');
}
// The producer's tally (build-proof-atlas.py): inside = a prediction or derived
// lock with CONTAINED; outside = NEGATED without CONTAINED on a falsifier,
// negation or rejected mutant. The Book's IN column counts the first.
function agree(atlas, label) {
  const S = atlas.S, V = atlas.validation && atlas.validation.verdict;
  ok(atlas.hasEmpirical && !!V, label + ': the empirical layer and manifest.validation.verdict are published');
  if (!atlas.hasEmpirical || !V) return '';
  const name = (i) => EMP_ROLE_NAMES[S.EMPR[i]];
  let inside = 0, insideAs = {}, outside = 0, outsideAs = {}, ownMiss = 0, mutant = 0, negatedFirst = 0, bookOut = 0, bookOutAs = {};
  for (let i = 0; i < atlas.nDecl; i++) {
    const q = S.EMPQ[i], v = empVerdict(S.EMPR[i], q), role = name(i);
    if ((role === 'prediction' || role === 'derived') && (q & EMPQ.CONTAINED)) { inside++; insideAs[v] = (insideAs[v] || 0) + 1; }
    if ((role === 'falsifier' || role === 'negation' || role === 'mutant_rejected') && (q & EMPQ.NEGATED) && !(q & EMPQ.CONTAINED)) { outside++; outsideAs[v] = (outsideAs[v] || 0) + 1; }
    // the Book's OUT column: every falsifier, negation and rejected mutant, by role
    if (role === 'falsifier' || role === 'negation' || role === 'mutant_rejected') { bookOut++; bookOutAs[v] = (bookOutAs[v] || 0) + 1; }
    if (v === 'own-miss') ownMiss++;
    if (v === 'mutant') mutant++;
    // the reading every surface printed before: NEGATED tested first
    if ((role === 'prediction' || role === 'derived') && (q & EMPQ.CONTAINED) && (q & EMPQ.NEGATED) && !(q & (EMPQ.OWN_MISS | EMPQ.MUTANT))) negatedFirst++;
  }
  eq([inside, outside, ownMiss, mutant], [V.inside, V.outside, V.ownMiss, V.mutant], label + ': inside, outside, own-miss and mutant rows = manifest.validation.verdict');
  eq(Object.keys(insideAs).filter((v) => v !== 'inside' && v !== 'own-miss' && v !== 'mutant'), [], label + ': every row the producer counts inside reads inside, or own miss or mutant, which outrank CONTAINED (' + JSON.stringify(insideAs) + ')');
  eq(Object.keys(outsideAs).filter((v) => v !== 'outside' && v !== 'own-miss' && v !== 'mutant'), [], label + ': every row the producer counts outside reads outside, own miss or mutant (' + JSON.stringify(outsideAs) + ')');
  eq(Object.keys(bookOutAs).filter((v) => v !== 'outside' && v !== 'own-miss' && v !== 'mutant'), [], label + ': every row in the Book\'s OUT column (' + bookOut + ') reads outside, own miss or mutant (' + JSON.stringify(bookOutAs) + ')');
  // the legend: its accuracy group by value, and its own-miss row holds every own miss outside the datum, lock and mutant rows
  const tally = accuracyTally(S, atlas.nDecl);
  eq({ ...tally, ramp: Array.from(tally.ramp) }, expectedTally(S, atlas.nDecl), label + ': legend accuracy tally = the names-written tally');
  let ownMissElsewhere = 0;
  for (let i = 0; i < atlas.nDecl; i++) if ((S.EMPQ[i] & EMPQ.OWN_MISS) && ['measurement', 'derived', 'mutant_rejected'].includes(name(i))) ownMissElsewhere++;
  ok(tally.ownMiss > 0 && tally.ownMiss + ownMissElsewhere === V.ownMiss, label + ': legend own-miss row (' + tally.ownMiss + ') + own misses on datum, lock or mutant rows (' + ownMissElsewhere + ') = manifest verdict.ownMiss');
  return label + ': inside ' + inside + ', outside ' + outside + ', own miss ' + ownMiss + ', mutant ' + mutant + '; ' + negatedFirst + ' contained rows a NEGATED-first reading called outside; legend ' + JSON.stringify({ ...tally, ramp: Array.from(tally.ramp) });
}
{
  const dir = mkdtempSync(join(tmpdir(), 'atlas-verdict-'));
  scratchDirs.push(dir);
  execFileSync('python3', [join(ROOT, 'scripts/atlas_format.py'), '--write-fixture', dir, '--version', '2', '--empirical'], { stdio: ['ignore', 'ignore', 'inherit'] });
  const fx = loadDir(dir);
  agree(fx.atlas, 'v2 empirical fixture');
}
const explicit = process.argv[2];
const realDir = explicit || join(ROOT, '.proof-atlas');
let realLine = null;
const skip = (why) => { realLine = (explicit ? 'real atlas: FAILED' : 'WARN real atlas skipped') + ' (' + why + ')'; if (explicit) ok(false, 'real atlas ' + realDir + ': ' + why); };
if (!existsSync(join(realDir, 'manifest.json'))) skip('no ' + join(realDir, 'manifest.json'));
else {
  // An explicit directory must load; the implicit .proof-atlas may be mid-rebuild.
  let real = null;
  try { real = loadDir(realDir); if (!real) skip(realDir + ': no bin for the manifest hash'); } catch (e) { skip(realDir + ': ' + e.message); }
  if (real) realLine = agree(real.atlas, 'real ' + real.atlas.hash);
}

console.log(realLine);
console.log(fails ? ('atlas-verdict: FAILED ' + fails + ' of ' + checks) : ('atlas-verdict: ok (' + checks + ' checks)'));
process.exit(fails ? 1 : 0);
