# Session 913 — 2026-09-25 and 2026-09-29 — Stone's theorem pure kernel, both halves of σ = supp E, and two lines that proved the same thing

## Goal

Session 913 opened on 2026-09-25 as loop iteration 3 and ended without closing. Its
conversation landed the unbounded Borel calculus at Borel grade (commit 000be0c94, Units 0–3
of `META/s912-unbounded-scope/PLAN.md`) and sent a verification fleet against it: five lenses
and thirteen refuters (`META/s913-verify/`). It stopped before landing any finding. This
conversation resumed it on 2026-09-29. The plan, stated at resume, was:

- land the fleet's kernel-checked output;
- retire `mathlib_debt_spectralMeasure_vanishes_off_spectrum` at its own statement (Unit 4);
- land the verified identification and honesty fixes and the refute-corrected prose;
- scope Unit 5, a Borel-grade Stone port plus group-from-generator uniqueness.

**Outcome.** More than the plan. Two Mathlib-debt axioms became theorems of the same name and
statement. Both are pure kernel and pinned from the root by `assert_axiom_retired` and
`assert_pure_kernel`:

- `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (axiom since s258), supp(E) ⊆ σ(T).
  The Mac-seat line had retired it first, on 2026-09-27, by another route; see the merge
  below.
- `stones_theorem_bijection_nontrivial_axiom` (axiom since s250), the nontrivial branch of
  Stone's theorem. `stones_theorem_unconditional`, the full bijection between self-adjoint
  operators and strongly continuous one-parameter unitary groups, is now pure kernel. This
  retirement exists only on this line.

Also landed:

- the converse, σ(∫λ dE) ⊆ supp E. So `SpectralMeasureSupportsSpectrum`, carried as a
  hypothesis by eight bridge theorems since s85, is a theorem of every spectral measure at
  both grades;
- the two residual identifications of the s913 sweep, the resolvent and the bounded
  transform;
- repairs to four instruments and three published surfaces that the verification fleets
  found. One defect was mine.

At close, main and the Mac line merged. The Mac line had built the same unbounded calculus and
retired the same support axiom two days earlier.

## What we proved

(landing commits: 460a785f1, b17079352; the merge; the follow-up fixes)
...

## What we advanced but didn't complete

## What worked / what didn't

## Proof patterns discovered

## Difficulty calibration

## Literature

## Formalization insights

## In plain language

## How this connects to the mass gap

## What should happen next

### Previous predictions

### Predictions for next session

## Open questions

---

## Sorry status changes

## Session audit (22 dimensions)

## Files modified

## Activity log highlights
