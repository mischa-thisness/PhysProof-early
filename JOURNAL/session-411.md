# Session 411 — 2026-05-06

## Goal

Iter-11 of the autonomous loop. Iter-10 set up the prerequisites
(decomposition well-definedness + posPart/negPart lifting). This
iteration defines the extended functional and proves the first half
of its linearity: additivity.

  bddPosPartExt φ f := bddPosPart φ (posPart f) - bddPosPart φ (negPart f)

The other half — scalar homogeneity for general c — needs a case-
split on sign of c (the c < 0 branch flips pos/neg parts) and lands
in iter-12.

## What we landed

One commit in `PhysProof/Analysis/Measure/SignedRiesz.lean`
(`acdbf860`, ~50 LOC):

1. **`bddPosPartExt` definition** (noncomputable). Standard pos-minus-
   neg-part construction.

2. **`bddPosPartExt_add`**. The full additivity theorem. Proof in
   four steps:

   a. **Two decompositions of `f + g`.** Both
      `posPart(f+g) - negPart(f+g)` and `(posPart f + posPart g) -
      (negPart f + negPart g)` equal `f + g`. The first is direct
      via `posPart_sub_negPart`. The second follows from rearranging
      the identities for `f` and `g`, lifted to function-level via
      `linear_combination`. Single tactic line:
      ```
      linear_combination hfg - hf - hg
      ```
      where `hfg, hf, hg` are the three pos-minus-neg identities.

   b. **Cross-decomposition equality at the φ⁺ level** via
      `bddPosPart_decomp_well_defined`. Both decompositions yield
      the same `φ⁺(·) - φ⁺(·)`, so:
      ```
      φ⁺((f+g)⁺) - φ⁺((f+g)⁻) = φ⁺(f⁺ + g⁺) - φ⁺(f⁻ + g⁻)
      ```

   c. **Cone additivity expansion** via `bddPosPart_add` applied to
      both sums on the right (each is a sum of nonnegatives):
      ```
      φ⁺(f⁺ + g⁺) = φ⁺(f⁺) + φ⁺(g⁺)
      φ⁺(f⁻ + g⁻) = φ⁺(f⁻) + φ⁺(g⁻)
      ```

   d. **Unfold + linarith.** The desired identity reads off via
      arithmetic in ℝ.

## What we did NOT prove

- **`bddPosPartExt_smul`** for general c. The c ≥ 0 case is direct
  from `bddPosPart_smul_nonneg` + `posPart_smul_nonneg` (a helper
  needed: `posPart (c • f) = c • posPart f` when `c ≥ 0`). The c < 0
  case requires the sign-flip lemma `posPart (-f) = negPart f` and
  its dual, then the homogeneity follows from a careful sign chase.
  Estimated ~80-120 LOC for both cases together.

- **The two scaffolding theorems** (`signed_riesz_representation`,
  `signed_riesz_nonzero_measure`) remain sorry'd. After scalar
  homogeneity + boundedness, `bddPosPartExt φ` packages as a
  `C(K, ℝ) →L[ℝ] ℝ` and the Riesz path opens up.

## Calibration

Predicted: 1 main theorem (`bddPosPartExt_add`). Actual: 1 def + 1
theorem (~50 LOC), typecheck-clean first try. The four-step proof
structure was already laid out in iter-10's "Open questions" section
— the journal-driven pre-planning paid off.

The `linear_combination hfg - hf - hg` line was the elegant
moment: rearranging three pos-minus-neg-equals-f identities to
get the desired decomposition equality is exactly what
`linear_combination` is built for. No `ring_nf`, no manual `add_sub`
chains, no functional extensionality dance — three named hypotheses
in, one line.

Calibration on target. The prerequisites from iter-10 (well-
definedness + decomposition identity) made the additivity proof
reduce to mechanical glue.

## Session audit

- `lake build PhysProof.Analysis.Measure.SignedRiesz`: clean (2470
  jobs, ~1.7s incremental).
- 0 errors. Same baseline warnings as iter-10 (5 unused-section-var
  + 2 expected sorrys on scaffolding theorems).
- Net effect on open-sorry count: 0 change (still 5 open).
- Net effect on done count: +2 genuine (def + theorem).

## Literature

- Folland, G.B. *Real Analysis*. Wiley, 2nd ed., 1999. §7.3, the
  step where the construction of the positive part of a functional
  extends from the cone to the whole space. Folland glosses
  additivity as "by linearity of the cone construction"; this
  formalization makes the well-definedness step that he leaves
  implicit fully explicit.
- Mathlib v4.30:
  - `Mathlib.Tactic.LinearCombination`: `linear_combination` —
    automated rearrangement of additive-group identities. Without
    it, the proof would need manual `add_sub_assoc`, `sub_eq_add_neg`,
    etc. acrobatics.
  - All other lemmas inherited from prior iterations
    (`bddPosPart_decomp_well_defined`, `bddPosPart_add`,
    `posPart_sub_negPart`, `posPart_nonneg`, `negPart_nonneg`).

## In plain language
Imagine an appraiser who only knows how to put a price on things of positive worth — assets. To let him handle a mixed ledger that also carries debts, you write every entry as what's owed to you minus what you owe, price the credit pile and the debit pile separately, and subtract. This session builds exactly that extension and proves that merging two ledgers is consistent: the appraised total of the combined book equals the sum of the two separate appraisals — even though merging lets some credits and debits cancel, because any way of splitting a balance into credit-minus-debit lands on the same appraised value.
Analogy confidence: 80/100

## Open questions

- **The sign-flip lemma** `posPart (-f) = negPart f`. Pointwise:
  `(-f) ⊔ 0 = (-f) x ⊔ 0`, and `negPart f x = (-f) x ⊔ 0`. So this
  is a `rfl`-proof at the pointwise level, lifting to function
  level via `ext`. Should land in <10 LOC.

- **`posPart_smul_nonneg`**: `posPart (c • f) = c • posPart f`
  when `c ≥ 0`. Pointwise: `(c * f x) ⊔ 0 = c * (f x ⊔ 0)`. The
  Mathlib lemma `mul_max_of_nonneg` (or `Monotone.map_sup` for
  `(c * ·)` monotone) closes. ~10 LOC.

- **Scalar homogeneity sign-chase.** For c < 0:
  ```
  bddPosPartExt φ (c • f)
   = bddPosPart φ (posPart (c • f)) - bddPosPart φ (negPart (c • f))
  ```
  and `posPart (c • f) = (-c) • negPart f`, `negPart (c • f) =
  (-c) • posPart f`. Using `bddPosPart_smul_nonneg` with `(-c) ≥ 0`:
  ```
   = (-c) * bddPosPart φ (negPart f) - (-c) * bddPosPart φ (posPart f)
   = -(-c) * (bddPosPart φ (posPart f) - bddPosPart φ (negPart f))
   = c * bddPosPartExt φ f
  ```
  The middle step needs `pos/negPart_smul_nonneg` for c < 0 framed
  via `(-c)`. Should be tractable.

## Strategic carry-forward

1. **Iter-12: scalar homogeneity.** Two helper lemmas
   (`posPart_smul_nonneg`, `negPart_smul_nonneg`), one sign-flip
   pair (`posPart_neg`, `negPart_neg`), then the headline
   `bddPosPartExt_smul`. Estimated ~80-120 LOC.

2. **Iter-13: boundedness.** `|bddPosPartExt φ f| ≤ ‖φ‖ · (‖posPart f‖ + ‖negPart f‖)`
   via the bound on each piece. The total is then bounded by
   `2 ‖φ‖ · ‖f‖` (since `‖posPart f‖, ‖negPart f‖ ≤ ‖f‖`). Estimated
   ~30-50 LOC.

3. **Iter-14: package as `C(K, ℝ) →L[ℝ] ℝ`.** Use the additivity +
   scalar-homogeneity + boundedness to construct the
   `ContinuousLinearMap` directly via `LinearMap.mkContinuous` or
   similar. Estimated ~30 LOC.

4. **Iter-15+: positive-functional bridge to `RealRMK`.** Verify
   `bddPosPartExt φ` is positive (acts non-negatively on
   nonnegative continuous functions), apply `RealRMK.rieszMeasure`
   to obtain `μ⁺ : Measure K`. Symmetrically construct
   `bddNegPartExt φ := bddPosPartExt φ - φ` and verify it is
   positive (this is the Hahn-Jordan-of-functional payoff).

5. **The pace is sustainable.** Iter-7 through iter-11 (5 loop
   iterations across 4 sessions) added ~24 sorry-free declarations
   to SignedRiesz. The Folland §7.3 construction has stabilized as
   a sequence of ~30-80 LOC iterations, each closing a coherent
   sub-property.
