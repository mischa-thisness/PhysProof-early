// The verdict an empirical claim earns from its role and EMPQ bits, and the
// words every surface prints for it: one reading for the Atlas inspector
// (ui/inspect.js), the hover line (main.js), the legend tally (ui/legend.js)
// and Argon (../../argon/decode.js); the empirical lens colour (gl/points.js)
// restates the outside rule in GLSL. tests/atlas-verdict.mjs pins every entry
// by value and runs the shader's rule against this one.
//
// The first match wins, in the order empVerdict tests them:
//  1. OWN_MISS: the project's own prediction riding on this statement, proved
//     outside its benchmark band (YAML pass: false and a proved negated claim,
//     scripts/build-proof-atlas.py stage 7b). The miss belongs to the negated
//     claim, so on a statement whose primary claim is CONTAINED it is not the
//     band drawn beside it; the producer counts that row in both
//     validation.verdict.inside and .ownMiss, the Book in its IN column and
//     its list of proved misses. Here it reads as the own miss.
//  2. MUTANT: a planted error, rejected.
//  3. A falsifier or negation role reads outside whatever CONTAINED says: the
//     role is the producer's record of a proved negation, the Book counts it
//     OUT and its mark is the bead outside the band. A CONTAINED bit on it
//     comes from a hypothesis claim riding beside the negation, and the
//     producer counts that row neither inside nor outside.
//  4. CONTAINED outranks NEGATED: the producer counts a prediction or derived
//     lock whose primary claim is CONTAINED as inside, because NEGATED is set
//     by any negated claim or kernel-checked negation riding on the
//     statement, not only by the primary claim.
//  5. NEGATED without CONTAINED reads outside.
//  6. A falsifier chain with neither bit is a hypothesis.
// So on prediction and derived rows 'inside' is the producer's verdict.inside
// and the Book's IN column less the rows carrying OWN_MISS or MUTANT.
import { EMP_ROLE, EMPQ, EMPX } from './format.js';

// 'own-miss' | 'mutant' | 'inside' | 'outside' | 'hypothesis' | null. The caller
// decides which roles earn a verdict (the inspector: band roles only).
export function empVerdict(role, q) {
  if (q & EMPQ.OWN_MISS) return 'own-miss';
  if (q & EMPQ.MUTANT) return 'mutant';
  if (role === EMP_ROLE.falsifier || role === EMP_ROLE.negation) return 'outside';
  if (q & EMPQ.CONTAINED) return 'inside';
  if (q & EMPQ.NEGATED) return 'outside';
  if (role === EMP_ROLE.falsifier_chain) return 'hypothesis';
  return null;
}

// The inspector's verdict line per verdict: icon + word, printed only beside
// the fact that earns it. The own miss names the benchmark band it missed,
// which need not be the band drawn beside it (1. above).
export const VERDICT_LINE = {
  'own-miss': '○ own miss — the project’s own prediction riding on this statement, proved outside its benchmark band (YAML pass: false, corroborated by a proved negation)',
  mutant: '○ outside — a planted error, rejected as it should be',
  outside: '○ outside — proved not inside the band',
  inside: '● inside its band',
  hypothesis: '△ hypothesis — if the datum sits inside, the theory is out'
};
// The hover line's word for the same verdicts; a hypothesis prints none there.
export const HOVER_WORD = { 'own-miss': 'our own miss, proved', mutant: 'mutant rejected', inside: 'inside its band', outside: 'outside the band' };

// The note beside a verdict when a negation rides on the statement: it also
// carries a negated claim (EMPX.ALSO_NEGATED), or a kernel-checked negation
// sits beside a claim that reads inside (NEGATED under CONTAINED). null when
// neither holds.
export const NEGATION_NOTE = {
  also: 'this statement also carries a negated claim',
  beside: 'a proved negation also rides on this statement'
};
export function negationNote(role, q, x) {
  if (x & EMPX.ALSO_NEGATED) return NEGATION_NOTE.also;
  if ((q & EMPQ.NEGATED) && empVerdict(role, q) === 'inside') return NEGATION_NOTE.beside;
  return null;
}
