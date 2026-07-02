# Session 412 — 2026-05-06

## Goal

Iter-12 of the autonomous loop. Iter-11 closed additivity for the
extended functional `bddPosPartExt`. The remaining half of linearity
is scalar homogeneity for *any* `c : ℝ` (not just `c ≥ 0`):

  bddPosPartExt φ (c • f) = c * bddPosPartExt φ f

The plan: case-split on sign. The `c ≥ 0` branch reduces to cone-
homogeneity (`bddPosPart_smul_nonneg` from iter-8) + the lifting
lemma `posPart (c • f) = c • posPart f`. The `c < 0` branch needs
the sign-flip lemma `posPart (-f) = negPart f` to swap pos↔neg
parts after negation, then reduces to the `c ≥ 0` case via `c = -d`.

## What we landed

One commit in `PhysProof/Analysis/Measure/SignedRiesz.lean`
(`c7e57f47`, ~80 LOC):

**Five helper lemmas:**

1. `posPart_neg : posPart (-f) = negPart f`. Pure `rfl` —
   `posPart g := g ⊔ 0` instantiated at `g = -f` is exactly
   `negPart f`.

2. `negPart_neg : negPart (-f) = posPart f`. Via `ext + neg_neg`.

3. `mul_sup_zero_of_nonneg` (private). Pointwise lemma:
   `c ≥ 0 → c * (a ⊔ 0) = (c * a) ⊔ 0`. Case-split on `0 ≤ a`:
   each branch uses `sup_eq_left.mpr` / `sup_eq_right.mpr` then
   the matching multiplication-sign lemma.

4. `posPart_smul_nonneg : c ≥ 0 → posPart (c • f) = c • posPart f`.
   Lifts (3) via `ext + change`.

5. `negPart_smul_nonneg : c ≥ 0 → negPart (c • f) = c • negPart f`.
   Same shape; the negation is absorbed via `mul_neg`.

**Headline:**

6. `bddPosPartExt_smul : bddPosPartExt φ (c • f) = c * bddPosPartExt φ f`
   for any `c : ℝ`. Proof:

   - **`c ≥ 0` branch.** Apply `posPart_smul_nonneg` and
     `negPart_smul_nonneg` to identify `posPart (c • f) = c •
     posPart f` and `negPart (c • f) = c • negPart f`. Then
     `bddPosPart_smul_nonneg` (iter-8) factors `c` out of each
     piece. `ring` closes the extension definition.

   - **`c < 0` branch.** Set `d := -c` (so `d > 0`), and
     `c • f = -(d • f)`. The sign-flip pair plus
     `negPart_smul_nonneg`/`posPart_smul_nonneg` yields
     ```
     posPart (c • f) = posPart (-(d • f)) = negPart (d • f) = d • negPart f
     negPart (c • f) = negPart (-(d • f)) = posPart (d • f) = d • posPart f
     ```
     (the pos/neg parts swap). Apply `bddPosPart_smul_nonneg` with
     `d ≥ 0` on each side, substitute `c = -d`, `ring` closes.

## What we did NOT prove

- **Boundedness of `bddPosPartExt`.** A bound like `|bddPosPartExt φ f|
  ≤ C · ‖f‖` for some `C ≥ 0` (likely `C = 2 ‖φ‖` or `‖φ‖` with a
  tighter argument). This is iter-13.

- **Packaging as `C(K, ℝ) →L[ℝ] ℝ`.** Linearity (additivity +
  homogeneity) is now in hand; bounding gives the continuity needed
  for `LinearMap.mkContinuous`. Once packaged, `bddPosPartExt φ`
  becomes a positive bounded linear functional, ready for
  `RealRMK.rieszMeasure`.

- **The two scaffolding theorems** remain sorry'd.

## Calibration

Predicted: ~80-120 LOC, possibly multiple iterations. Actual: 80
LOC, single iteration, build clean first try.

The `c < 0` branch was easier than expected. I had budgeted for a
careful sign-chase computation; in practice, after the helper
lemmas were named, the case split reduced to four `rw` lines + `ring`
in each branch. The structural payoff: the sign-flip lemmas
(`posPart_neg`, `negPart_neg`) compress the symmetry into rfl-level
facts, so the `c < 0` argument is essentially the same as `c ≥ 0`
with a final `ring` rearrangement.

The `mul_sup_zero_of_nonneg` private helper was load-bearing — I
considered using a Mathlib search for `mul_max_of_nonneg` but the
direct case-split was 5 LOC and pulled in nothing extra. Sometimes
"prove the small thing inline" beats "search for the named API."

Calibration: easier than predicted.

## Session audit

- `lake build PhysProof.Analysis.Measure.SignedRiesz`: clean (2470
  jobs, ~1.7s incremental).
- 0 errors. Same baseline warnings + 3 new unused-section-var
  warnings on the helper lemmas (they don't use the K topological
  structure beyond what's implicit in `C(K, ℝ)`). Same pattern as
  iter-7's two flagged lemmas.
- Net effect on open-sorry count: 0 change (still 5 open).
- Net effect on done count: +6 genuine (5 helpers + headline).

## Literature

- Folland, G.B. *Real Analysis*. Wiley, 2nd ed., 1999. §7.3.
  The scalar homogeneity is the Folland-§7.3 step where the
  positive-part-of-functional construction is verified to extend
  to a `ℝ`-linear map. Folland glosses this as "by linearity
  of the cone construction"; the formalization makes the case-split
  on sign explicit, which is the hidden subtlety.
- Mathlib v4.30:
  - `Mathlib.Algebra.Order.Group.Lattice`: `sup_eq_left`,
    `sup_eq_right`, `mul_nonneg`.
  - `Mathlib.Algebra.Order.Ring.Defs`: `mul_nonpos_of_nonneg_of_nonpos`.
  - `Mathlib.Tactic.Ring`: `ring`, used in both branches to
    finalize the algebraic rearrangement.

## In plain language
Picture sorting a bank statement into two piles — money-in and money-out — and running a meter over each pile to tally its size. This session proved that if you multiply every entry by the same factor, the meter's overall total scales by exactly that factor. The delicate case is a negative factor: flipping every credit into a debit and every debit into a credit makes the two piles trade places, yet because the meter treats the piles symmetrically, the tally still scales cleanly by the size of the factor with the minus sign carried through — the pile-swap under negation is the whole trick.
Analogy confidence: 80/100

## Open questions

- **Tighter boundedness bound.** The naive bound is `|bddPosPartExt φ f|
  ≤ ‖φ‖ · ‖posPart f‖ + ‖φ‖ · ‖negPart f‖ = ‖φ‖ · (‖posPart f‖ +
  ‖negPart f‖)`. Since `posPart f` and `negPart f` are pointwise
  ≤ |f|, we have `‖posPart f‖ ≤ ‖f‖` and `‖negPart f‖ ≤ ‖f‖`, so
  the total is `≤ 2 ‖φ‖ · ‖f‖`. The constant `2` is loose — for
  the standard signed Riesz, the bound is `‖φ‖`. The tightening
  comes from using `‖posPart f‖ + ‖negPart f‖ = ‖|f|‖ = ‖f‖` (the
  identity for absolute value norm), which in `C(K, ℝ)` is
  `‖f ⊔ 0‖_∞ + ‖(-f) ⊔ 0‖_∞ = ‖f‖_∞` ONLY at boundary points
  separately. Actually no — pointwise, `(f ⊔ 0) x + ((-f) ⊔ 0) x
  = max(f x, 0) + max(-f x, 0) = |f x|`, and `‖|f|‖_∞ = ‖f‖_∞`.
  So `‖posPart f + negPart f‖_∞ = ‖f‖_∞`, giving
  `‖posPart f‖_∞ + ‖negPart f‖_∞ ≥ ‖f‖_∞` (not equality in
  general). The standard tight bound `‖bddPosPartExt φ‖ = ‖posPart of φ‖`
  needs careful handling. For the iter-13 packaging, `2 ‖φ‖`
  suffices; the tighter bound is a refinement.

- **Positivity of `bddPosPartExt φ` on the cone.** For nonneg `f`,
  `posPart f = f` and `negPart f = 0`, so `bddPosPartExt φ f =
  bddPosPart φ f - bddPosPart φ 0 = bddPosPart φ f - 0 =
  bddPosPart φ f ≥ 0`. The lemma to write: `bddPosPart φ 0 = 0`
  (the empty-cone identity) + `bddPosPartExt φ f = bddPosPart φ f`
  for nonneg `f`. ~10 LOC.

## Strategic carry-forward

1. **Iter-13: boundedness.** Show `|bddPosPartExt φ f| ≤ 2 ‖φ‖ · ‖f‖`
   (or tighter). Two pieces: `‖posPart f‖, ‖negPart f‖ ≤ ‖f‖`
   (pointwise: `(posPart f) x = max(f x, 0) ≤ |f x| ≤ ‖f‖`), then
   apply `bddPosPart_le_opNorm_mul_norm` (iter-8) twice. ~30-50 LOC.

2. **Iter-14: package as `C(K, ℝ) →L[ℝ] ℝ`.** Use
   `LinearMap.mkContinuous` with the bound from iter-13. The
   linearity is `bddPosPartExt_add` + `bddPosPartExt_smul`. The
   norm of the resulting `ContinuousLinearMap` is bounded by the
   `2 ‖φ‖` constant. ~30 LOC.

3. **Iter-15: positivity verification.** Show that the packaged
   `bddPosPartExt φ` is *positive* (sends nonneg functions to
   nonneg reals). This is the Hahn-Jordan-of-functional payoff.
   ~20 LOC.

4. **Iter-16+: bridge to `RealRMK`.** Apply `RealRMK.rieszMeasure`
   to obtain the positive Borel measure `μ⁺`. Construct
   `bddNegPartExt φ := bddPosPartExt φ - φ`, verify positive,
   apply `RealRMK.rieszMeasure` again for `μ⁻`. Combine via
   `JordanDecomposition.toSignedMeasure_sub`. Then
   `signed_riesz_representation` follows by direct construction.

5. **The pace remains healthy.** Six loop iterations across five
   sessions have added 30+ sorry-free declarations to SignedRiesz.
   The construction is on a clear runway: iter-13 (boundedness) →
   iter-14 (package) → iter-15 (positivity) → iter-16+ (Riesz
   bridge) ≈ 4-5 more iterations to close the headline theorem.
