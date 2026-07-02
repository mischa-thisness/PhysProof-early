# Session 413 — 2026-05-06

## Goal

Iter-13 through iter-15 of the autonomous loop. After iter-12 closed
the linearity properties of `bddPosPartExt`, the remaining work to
package it as a Mathlib-ready positive bounded linear functional was:

- **Iter-13: boundedness.** Show `|bddPosPartExt φ f| ≤ 2 ‖φ‖ ‖f‖`,
  needed as input for `LinearMap.mkContinuous`.
- **Iter-14: ContinuousLinearMap packaging.** Construct
  `bddPosPartExtCLM φ : C(K, ℝ) →L[ℝ] ℝ`.
- **Iter-15: positivity.** Verify the Hahn-Jordan-of-functional
  payoff: for nonneg `f`, `bddPosPartExtCLM φ f ≥ 0`.

This session closed all three iterations. `bddPosPartExtCLM φ` is now
a typed bounded ℝ-linear functional, provably positive — exactly
what Mathlib's `RealRMK.rieszMeasure` consumes.

## What we landed

Three commits in `PhysProof/Analysis/Measure/SignedRiesz.lean`:

### Iter-13 (commit `6080051c`, ~50 LOC, 3 lemmas)

**`posPart_norm_le`, `negPart_norm_le`**: pointwise argument
`(posPart f) x ≤ |f x|` (case-split on sign of `f x`) → `|f x| ≤ ‖f‖`
via `f.norm_coe_le_norm`. Lifted via `ContinuousMap.norm_le`.

**`bddPosPartExt_abs_le`**: `|bddPosPartExt φ f| ≤ 2 ‖φ‖ ‖f‖`. Proof:
the difference of two non-negative reals (each piece) is bounded by
their sum, each `≤ ‖φ‖ ‖f‖` via `bddPosPart_le_opNorm_mul_norm` +
the norm bounds. `linarith` closes.

### Iter-14 (commit `5627b2a5`, ~25 LOC, 3 declarations)

**`bddPosPartExtL`**: the `LinearMap` wrapper. Uses
`bddPosPartExt_add` for `map_add'` and `bddPosPartExt_smul` for
`map_smul'` (with a `change`/`rfl` bridge between `c * x` and `c • x`
on ℝ).

**`bddPosPartExtCLM`**: via `LinearMap.mkContinuous` with constant
`2 * ‖φ‖`, bound from `bddPosPartExt_abs_le`. Bridge `Real.norm_eq_abs`
between the `‖·‖` form expected by `mkContinuous` and the `|·|`
form of `_abs_le`.

**`bddPosPartExtCLM_apply`**: `@[simp]` lemma `(bddPosPartExtCLM φ) f
= bddPosPart φ f` for downstream rewriting.

### Iter-15 (commit `b5b4ff60`, ~50 LOC, 4 lemmas)

**`posPart_of_nonneg`, `negPart_of_nonneg`**: for nonneg `f`,
`posPart f = f` and `negPart f = 0`. Pointwise `sup_eq_left.mpr` /
`sup_eq_right.mpr` after `posPart_apply` / `negPart_apply`.

**`bddPosPart_zero`**: `bddPosPart φ 0 = 0`. Empty-cone identity:
the only admissible witness for the zero function is itself zero,
so the candidate set is `{0}` and `sSup = 0`.

**`bddPosPartExtCLM_nonneg`**: the headline. For nonneg `f`,
`bddPosPartExt φ f = bddPosPart φ f - bddPosPart φ 0 =
bddPosPart φ f - 0 = bddPosPart φ f ≥ 0` (via `bddPosPart_nonneg`).
~6 LOC after the helper lemmas.

## What we did NOT prove

- **Bridge to `RealRMK.rieszMeasure`**. The Mathlib API expects a
  positive functional on `C_c(X, ℝ)` (compactly supported continuous
  functions). On compact `K`, `C(K, ℝ) ≃ C_c(K, ℝ)`, so the bridge
  is short — likely 20-50 LOC. After this, `μ⁺ : Measure K` is in
  hand.

- **The negative-part functional `bddNegPartExtCLM φ := bddPosPartExtCLM φ - φ`.**
  Need to verify positivity: for nonneg `f`,
  `bddPosPartExtCLM φ f ≥ φ f` (the standard "φ⁻ = φ⁺ - φ is a
  positive functional"). This requires showing
  `bddPosPart φ f ≥ φ f` for nonneg f, which follows since
  `f ∈ bddPosPartSet φ f` (taking `g := f`).

- **Combining `μ⁺, μ⁻` into a `SignedMeasure`** via
  `JordanDecomposition.toSignedMeasure_sub`. Then
  `signed_riesz_representation` follows.

## Calibration

Predicted: 3 iterations across 1-2 sessions, ~120-150 LOC total.
Actual: 3 iterations within session 413, ~125 LOC total.

The pattern that paid off across all three iterations: **prove the
small helper lemmas first, even when their content is "obvious."**
- iter-13's `posPart_norm_le` and `negPart_norm_le` were 20 LOC each
  but unblocked the 30-LOC headline `bddPosPartExt_abs_le`.
- iter-14's `bddPosPartExtL` (LinearMap) was a 1-line wrapper that
  enabled `mkContinuous` cleanly.
- iter-15's `posPart_of_nonneg`, `negPart_of_nonneg`, `bddPosPart_zero`
  (5+5+15 LOC) reduced the headline `bddPosPartExtCLM_nonneg` to 6 LOC.

Once-named, oft-applied helpers are the loop's compounding asset.

Calibration: exactly on target. Iter-13 had one debug cycle (the
unsolved `0 ≤ f x` in `negPart_norm_le` after a chain of rewrites —
needed explicit `exact h_fx_nn`). Iter-14 had two `show` →
`change` linter fixups. Iter-15 typecheck-clean first try.

## Session audit

- `lake build PhysProof.Analysis.Measure.SignedRiesz`: clean (2470
  jobs, ~1.7s incremental).
- 0 errors. Same baseline + a handful of unused-section-var warnings
  on helper lemmas (recurring pattern; not a regression).
- Net effect on open-sorry count: 0 change (still 5 open).
- Net effect on done count: +10 genuine across the three iterations.

## Literature

- Folland, G.B. *Real Analysis*. Wiley, 2nd ed., 1999. §7.3. The
  positivity verification is the Folland-§7.3 step where the
  extended construction is shown to satisfy the Riesz hypothesis
  (positive linear functional on `C(K)`). Folland glosses this in
  one paragraph; the formalization needed 4 lemmas (3 helpers + 1
  headline) but each is short.
- Rudin, W. *Functional Analysis*. McGraw-Hill, 2nd ed., 1991. §6.
- Mathlib v4.30:
  - `Mathlib.Topology.ContinuousMap.Compact`: `ContinuousMap.norm_le`,
    `ContinuousMap.norm_coe_le_norm`.
  - `Mathlib.LinearAlgebra.Span` / `Mathlib.Topology.MetricSpace.Algebra`:
    `LinearMap.mkContinuous`.
  - `Mathlib.Analysis.Normed.Group.Basic`: `Real.norm_eq_abs`,
    `abs_le.mpr` (the bridge from `|x| ≤ M` to two-sided bounds).

## In plain language
Think of the original functional as a bank statement that folds deposits and withdrawals into one net figure. This session builds the deposits-only tally — the largest running credit you can squeeze out of any shape of activity — and certifies three things about it: it can never balloon past roughly twice the account's overall sensitivity times the size of what you feed it (boundedness), it adds up honestly, so the deposits of two activities combined equal the deposits of the combined activity (a certified linear adder), and it never reports a negative total when every entry you hand it is itself an inflow (positivity). Those three checks turn the deposits column into a genuine, well-behaved meter — the first half of cleanly splitting a signed account into its separate plus and minus parts.
Analogy confidence: 80/100

## Open questions

- **Operator-norm tightening.** The current bound `2 * ‖φ‖` is loose
  by a factor of 2. The standard tight bound is `‖φ‖` itself (since
  `‖bddPosPartExtCLM φ‖ ≤ ‖φ‖` for the Hahn-Jordan-of-functional).
  Improving this requires `‖posPart f‖_∞ + ‖negPart f‖_∞ ≤ ‖f‖_∞`
  with equality at the supremum points, which doesn't always hold
  pointwise. The looseness doesn't affect the Riesz argument; the
  tightening can be deferred.

- **The actual bridge to `RealRMK`.** Mathlib's `RealRMK.rieszMeasure`
  takes a `WeakDual.toNNReal`-like positive functional. The exact
  type signature needs careful matching. May require constructing
  a `C(K, ℝ) →ₚ[ℝ] ℝ` (positively-linear-only-on-cone) intermediate.

## Strategic carry-forward

1. **Iter-16: bridge to `RealRMK.rieszMeasure`** to obtain
   `μ⁺ : Measure K`. Need to match Mathlib's exact input type
   (positive functional in some specific framing) — possibly 20-60
   LOC depending on whether direct application or an intermediate
   wrapper is needed.

2. **Iter-17: define `bddNegPartExtCLM`** as
   `bddPosPartExtCLM φ - φ`. Verify positivity: for nonneg `f`,
   `bddPosPartExtCLM φ f ≥ φ f`. This requires the lemma that
   `f ∈ bddPosPartSet φ f` (so `φ f ≤ bddPosPart φ f`), which is
   essentially `le_csSup` applied to the trivial decomposition.
   ~20-40 LOC.

3. **Iter-18: apply `RealRMK.rieszMeasure` again** to obtain
   `μ⁻ : Measure K` from `bddNegPartExtCLM φ`.

4. **Iter-19: combine into a SignedMeasure** via
   `JordanDecomposition.toSignedMeasure_sub`. Verify the integral
   pairing identity — this is the body of the headline theorem.

5. **Iter-20: close `signed_riesz_representation`**. The existence
   part is direct; the uniqueness part is a separation argument
   (any two signed measures with the same integrals against `C(K, ℝ)`
   coincide, via Riesz uniqueness on each Jordan part).

6. **Iter-21: close `signed_riesz_nonzero_measure`** as a corollary
   (one `simp` + a contradiction argument).

7. **The arc shape is now visible.** Iter-7 (candidate set) through
   iter-15 (positivity) is the *cone construction phase*, ~9
   iterations, ~250+ LOC. Iter-16 through iter-21 is the *Mathlib
   bridge phase*, estimated ~6 iterations and ~150-200 LOC. Total
   in-house construction estimate at iter-7's start: ~400 LOC. So
   far we're ~250 LOC in, with the second half on a clearer runway.
