# Session 414 — 2026-05-06

## Goal

Iter-16 of the autonomous loop. After iter-15 closed positivity of
`bddPosPartExtCLM φ`, the next structural piece is the **Hahn-Jordan
decomposition of the functional**: write `φ = bddPosPartExtCLM φ -
bddNegPartExtCLM φ` where both pieces are positive bounded linear
functionals on `C(K, ℝ)`.

This iteration also adds two related cone-side helpers
(`phi_mem_bddPosPartSet`, `phi_le_bddPosPart`) needed for proving
positivity of the negative part, and a small monotonicity lemma
(`bddPosPartExtCLM_mono`) that derives from positivity + linearity.

## What we landed

One commit (`8b6e6504`) in `PhysProof/Analysis/Measure/SignedRiesz.lean`
adding 6 sorry-free declarations, ~80 LOC:

1. **`bddPosPartExtCLM_mono`**: `f ≤ g pointwise →
   bddPosPartExtCLM φ f ≤ bddPosPartExtCLM φ g`. Proof: `g - f ≥ 0`
   pointwise → `bddPosPartExtCLM φ (g - f) ≥ 0` (positivity from
   iter-15) + linearity (`map_sub` from `ContinuousLinearMap`)
   + `linarith`.

2. **`phi_mem_bddPosPartSet`**: for nonneg `f`,
   `φ f ∈ bddPosPartSet φ f`. Witness: `g := f` itself satisfies
   `0 ≤ g ≤ f` and `φ g = φ f`. ~1-line proof.

3. **`phi_le_bddPosPart`**: for nonneg `f`, `φ f ≤ bddPosPart φ f`.
   Direct `le_csSup` of `phi_mem_bddPosPartSet` against
   `bddPosPartSet_bddAbove`.

4. **`bddNegPartExtCLM`** (noncomputable def): `bddPosPartExtCLM φ -
   φ`. Constructed via `ContinuousLinearMap`'s `Sub` instance.

5. **`phi_eq_bddPosPartExtCLM_sub_bddNegPartExtCLM`**: the
   decomposition equation `φ = bddPosPartExtCLM φ - bddNegPartExtCLM φ`.
   1-line proof: `sub_sub_cancel` after `unfold bddNegPartExtCLM`.

6. **`bddNegPartExtCLM_nonneg`**: positivity of the negative part.
   For nonneg `f`, `bddNegPartExtCLM φ f = bddPosPart φ f - φ f`
   (using `posPart f = f`, `negPart f = 0`, `bddPosPart_zero`),
   which is `≥ 0` by `phi_le_bddPosPart`.

The Hahn-Jordan-of-functional decomposition is now structurally
complete:
  - `φ = φ⁺ - φ⁻` where both `φ⁺, φ⁻` are positive bounded ℝ-linear
    functionals on `C(K, ℝ)`.

## What we did NOT prove

- **Bridge to `RealRMK.rieszMeasure`.** Mathlib's API operates on
  `C_c(X, ℝ) →ₚ[ℝ] ℝ` (positive linear maps on compactly-supported
  continuous functions, with `[LocallyCompactSpace X]`). My functionals
  are on `C(K, ℝ) →L[ℝ] ℝ`. On compact `K`:
    - `C_c(K, ℝ) ≃ C(K, ℝ)` (every continuous function on compact has
      compact support).
    - `PositiveLinearMap` extends `LinearMap` + `OrderHom`. I have
      both pieces (`bddPosPartExtL` is the LinearMap;
      `bddPosPartExtCLM_mono` provides the OrderHom). The packaging
      step is straightforward but requires careful API matching.
  Estimated 50-100 LOC.

- **The two scaffolding theorems** (`signed_riesz_representation`,
  `signed_riesz_nonzero_measure`) remain sorry'd.

## Calibration

Predicted: 1 small lemma (monotonicity) as iter-16 capstone.
Actual: 6 declarations including the full Hahn-Jordan-of-functional
decomposition. ~80 LOC, single iteration, build clean first try.

The big surprise: `bddNegPartExtCLM_nonneg` reduced to `linarith`
after the `phi_le_bddPosPart` helper landed. The full chain:
  bddNegPartExtCLM φ f
    = bddPosPartExtCLM φ f - φ f          [ContinuousLinearMap.sub_apply]
    = bddPosPartExt φ f - φ f             [bddPosPartExtCLM_apply]
    = bddPosPart φ (posPart f) - bddPosPart φ (negPart f) - φ f
                                          [unfold bddPosPartExt]
    = bddPosPart φ f - 0 - φ f            [posPart_of_nonneg, negPart_of_nonneg, bddPosPart_zero]
    ≥ 0                                   [phi_le_bddPosPart]

Six rewrites + `linarith`. The compounding library paid out fully.

Calibration: massively over-delivered against prediction. Continue
naming and proving small helpers — they aggregate.

## Session audit

- `lake build`: clean (2470 jobs, ~1.7s incremental).
- 0 errors. Same baseline + one new unused-section-var on
  `phi_mem_bddPosPartSet`. Recurring pattern; not a regression.
- Net effect on open-sorry count: 0 change (still 5 open).
- Net effect on done count: +6 genuine.

## Literature

- Folland, G.B. *Real Analysis*. Wiley, 2nd ed., 1999. §7.3, the
  step where the Hahn-Jordan decomposition of the functional is
  established prior to applying positive Riesz. Folland calls this
  "the analogue of the Jordan decomposition of a signed measure for
  bounded linear functionals on `C(K)`."
- Mathlib v4.30:
  - `Mathlib.LinearAlgebra.Basic`: `map_sub` for arbitrary linear
    maps (used in `bddPosPartExtCLM_mono`).
  - `Mathlib.Topology.Algebra.Module.Basic`:
    `ContinuousLinearMap.sub_apply`, `ContinuousLinearMap.Sub`
    instance (the algebraic structure on `E →L[𝕜] F` that makes
    `bddPosPartExtCLM φ - φ` a `ContinuousLinearMap` directly).

## In plain language
Picture a scoring machine that rates any item and can hand back either credits or penalties. This session splits it cleanly into two machines that only ever return non-negative scores: a best-credit machine that, for any item, keeps whichever portion earns the most and reports that amount, and a leftover-penalty machine that captures the rest. The work shows that subtracting the second from the first rebuilds the original scorer exactly, that neither new machine can ever return a negative number, and that feeding a bigger item into the credit machine never lowers its reading.
Analogy confidence: 80/100

## Open questions

- **The PositiveLinearMap bridge.** Mathlib's
  `Mathlib.Algebra.Order.Module.PositiveLinearMap` defines
  `PositiveLinearMap R E₁ E₂` extending `E₁ →ₗ[R] E₂` and `E₁ →o E₂`.
  For our `bddPosPartExtCLM φ`, the `LinearMap` underlying is
  `(bddPosPartExtCLM φ).toLinearMap`. The order-hom (monotone) part
  is `bddPosPartExtCLM_mono`. Composing into `PositiveLinearMap ℝ
  C(K, ℝ) ℝ` needs a coercion / mkPositiveLinearMap-style construction.

- **The C(K, ℝ) ↔ C_c(K, ℝ) bridge.** On compact `K`, every
  continuous function has compact support. Mathlib has
  `CompactlySupportedContinuousMap` (or `C_c(X, β)`); for compact
  `X`, the embedding `C_c(X, β) ↪ C(X, β)` is an equivalence. The
  exact API: probably
  `CompactlySupportedContinuousMap.toContinuousMap` for one direction
  and `ContinuousMap.toCompactlySupported` (if it exists for compact
  domain) for the other.

- **`LocallyCompactSpace K` instance.** RealRMK requires
  `[LocallyCompactSpace X]`. Compact T2 implies locally compact, so
  this should follow from existing instances.

## Strategic carry-forward

1. **Iter-17: PositiveLinearMap packaging.** Construct
   `bddPosPartExtPLM φ : C(K, ℝ) →ₚ[ℝ] ℝ` via `PositiveLinearMap.mk`
   with toLinearMap = `bddPosPartExtL φ`, monotone' = lifted from
   `bddPosPartExtCLM_mono`. Similarly for the negative part.
   Estimated ~30-50 LOC.

2. **Iter-18: C(K, ℝ) → C_c(K, ℝ) bridge.** Compose with the
   embedding to obtain `C_c(K, ℝ) →ₚ[ℝ] ℝ` for both functionals.
   Estimated ~30-50 LOC.

3. **Iter-19: apply `RealRMK.rieszMeasure`** to obtain `μ⁺, μ⁻ :
   Measure K`. ~10-20 LOC.

4. **Iter-20: combine via `JordanDecomposition.toSignedMeasure_sub`**
   into a `SignedMeasure K`. ~30 LOC.

5. **Iter-21: close `signed_riesz_representation`**. The integral
   pairing `φ f = ∫ f dμ` follows from `RealRMK.integral_rieszMeasure`
   applied to each piece; uniqueness via standard separation argument.
   Estimated ~50-80 LOC.

6. **Iter-22: close `signed_riesz_nonzero_measure`**. Direct
   reduction to `signed_riesz_representation`. ~10 LOC.

7. **The construction is on a clearer runway than ever.** With the
   Hahn-Jordan-of-functional decomposition in hand, the remaining
   work is wiring: convert linear-map structures to Mathlib's
   expected types, apply the positive Riesz at each component,
   recombine. 5-6 more iterations to close the headline theorem.
