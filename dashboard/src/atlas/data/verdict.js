// The verdict an empirical claim earns from its EMPQ bits, and the words every
// surface prints for it: one reading for the Atlas inspector (ui/inspect.js),
// the hover line (main.js), the legend tally (ui/legend.js) and Argon
// (../../argon/decode.js), matching the producer's own tally and the Book's IN
// column. tests/atlas-verdict.mjs pins every entry by value.
//
// CONTAINED outranks NEGATED. scripts/build-proof-atlas.py counts a prediction or
// derived lock whose primary claim is CONTAINED as inside (manifest
// validation.verdict.inside) and counts as outside only NEGATED without
// CONTAINED, because NEGATED is set by any negated claim or kernel-checked
// negation riding on the statement, not only by the primary claim.
import { EMP_ROLE, EMPQ, EMPX } from './format.js';

// 'own-miss' | 'mutant' | 'inside' | 'outside' | 'hypothesis' | null. The caller
// decides which roles earn a verdict (the inspector: band roles only).
export function empVerdict(role, q) {
  if (q & EMPQ.OWN_MISS) return 'own-miss';
  if (q & EMPQ.MUTANT) return 'mutant';
  if (q & EMPQ.CONTAINED) return 'inside';
  if (q & EMPQ.NEGATED) return 'outside';
  if (role === EMP_ROLE.falsifier_chain) return 'hypothesis';
  return null;
}

// The inspector's verdict line per verdict: icon + word, printed only beside
// the fact that earns it.
export const VERDICT_LINE = {
  'own-miss': '○ outside — the project’s own prediction proved outside its band (YAML pass: false, corroborated by this proved negation)',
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
