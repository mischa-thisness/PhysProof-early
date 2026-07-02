# Session 415 — 2026-05-06

## Goal

Iter-17 of the autonomous loop. After iter-16 closed the
Hahn-Jordan-of-functional decomposition `φ = bddPosPartExtCLM φ -
bddNegPartExtCLM φ`, the next step is to bridge from
`ContinuousLinearMap` to Mathlib's `PositiveLinearMap`, which is
the input type for `RealRMK.rieszMeasure`.

`PositiveLinearMap R E₁ E₂` extends `LinearMap` and `OrderHom`. Both
pieces (linearity + monotonicity) are already in hand:
  - linearity: `bddPosPartExtL` (LinearMap) and `(bddNegPartExtCLM φ).toLinearMap`.
  - monotonicity: `bddPosPartExtCLM_mono` (iter-16); the dual
    `bddNegPartExtCLM_mono` extracted in this iteration.

This iteration is the structural-glue step.

## What we landed

One commit (`81f11999`) in `PhysProof/Analysis/Measure/SignedRiesz.lean`
adding 5 sorry-free declarations, ~30 LOC plus the helper:

1. **`zero_le_iff_pointwise`** (private). `0 ≤ f ↔ ∀ x, 0 ≤ f x` for
   `f : C(K, ℝ)`. Bridge between the partial-order on the type and
   pointwise statements. Proof: `ContinuousMap.le_def` + `simp`.

2. **`bddPosPartExtPLM`**. `C(K, ℝ) →ₚ[ℝ] ℝ` constructed via
   `PositiveLinearMap.mk (bddPosPartExtL φ) <monotone proof>`, where
   the monotone proof unfolds via `ContinuousMap.le_def` to the
   pointwise hypothesis and then applies `bddPosPartExtCLM_mono`.

3. **`bddPosPartExtPLM_apply`** (`@[simp]` lemma): the application
   identity for downstream rewriting.

4. **`bddNegPartExtCLM_mono`**. Dual of `bddPosPartExtCLM_mono`.
   Same proof shape: `g - f ≥ 0 → bddNegPartExtCLM φ (g - f) ≥ 0`
   (positivity from iter-16) + `map_sub` + `linarith`.

5. **`bddNegPartExtPLM`**. The negative-part PositiveLinearMap.
   Same shape as `bddPosPartExtPLM` but using
   `(bddNegPartExtCLM φ).toLinearMap` and `bddNegPartExtCLM_mono`.

The Hahn-Jordan decomposition is now Mathlib-typed at both ends:
both `bddPosPartExtPLM φ` and `bddNegPartExtPLM φ` are
`C(K, ℝ) →ₚ[ℝ] ℝ`.

## What we did NOT prove

- **The `C(K, ℝ) ↔ C_c(K, ℝ)` bridge.** Mathlib's
  `RealRMK.rieszMeasure` takes `C_c(X, ℝ) →ₚ[ℝ] ℝ`. On compact `K`,
  every continuous function has compact support, so there's an
  isomorphism. The bridge lemmas: lifting a `C(K, ℝ) →ₚ[ℝ] ℝ` to a
  `C_c(K, ℝ) →ₚ[ℝ] ℝ` (composition with the `toContinuousMap`
  embedding). Estimated 30-50 LOC.

- **Application of `RealRMK.rieszMeasure`** to obtain
  `μ⁺, μ⁻ : Measure K`. ~10-20 LOC after the bridge.

- **The two scaffolding theorems** remain sorry'd.

## Calibration

Predicted: ~30-50 LOC. Actual: ~30 LOC, single iteration.

The build had one debug cycle: the original `bddNegPartExtPLM` proof
inlined the monotonicity argument inside the `PositiveLinearMap.mk`
call, but `linarith` could not bridge the CLM-coercion form
`bddNegPartExtCLM φ x` (in the hypotheses) with the LinearMap-toFun
form `(↑(bddNegPartExtCLM φ)).toFun x` (in the goal after linarith
negation). Lifting the proof out to a named `bddNegPartExtCLM_mono`
helper let the PLM construction reduce to `exact ... mono ... hfg`,
where the goal-type matching becomes a single rewrite rather than
a multi-step linarith.

**Pattern observed:** when a tactic chain straddles two type-equal
but coercion-distinct forms (CLM vs LinearMap toFun), extracting the
shared content as a named lemma often beats inlining the whole proof.
The named lemma's signature pins the form expected by callers.

## Session audit

- `lake build`: clean (2470 jobs, ~1.7s incremental).
- 0 errors. 1 minor docstring style warning fixed inline.
- Net effect on open-sorry count: 0 change (still 5 open).
- Net effect on done count: +5 genuine.

## Literature

- Folland, G.B. *Real Analysis*. Wiley, 2nd ed., 1999. §7.3. The
  PositiveLinearMap packaging step doesn't appear explicitly in
  Folland (since classical analysis treats functionals abstractly);
  the formalization needs this step because Mathlib's
  `RealRMK.rieszMeasure` is typed against `PositiveLinearMap`.
- Mathlib v4.30:
  - `Mathlib.Algebra.Order.Module.PositiveLinearMap`: `PositiveLinearMap`
    structure, `→ₚ[]` notation, `PositiveLinearMap.mk`.
  - `Mathlib.Topology.ContinuousMap.Ordered`: `ContinuousMap.le_def`
    bridging the partial-order to pointwise statements.

## In plain language
Picture two pumps you have already built and bench-tested — a forward one and a reverse one — each proven to push water in exact proportion to what you feed in and to only ever raise the pressure as the input rises, never drop it. This session builds no new pump; it bolts a standardized flange onto each so they snap into the intake port of an off-the-shelf metering machine (Mathlib's measure-builder) that accepts only that exact fitting. A small gauge lemma is added on the side, confirming that 'the whole pump is non-negative' means the same thing as 'it never runs negative at any single point.'
Analogy confidence: 72/100

## Open questions

- **Mathlib's `C_c` API.** The exact name of the embedding
  `C_c(K, ℝ) → C(K, ℝ)` and its inverse on compact K. Likely
  `CompactlySupportedContinuousMap.toContinuousMap` for one
  direction; the inverse for compact K probably requires building
  `CompactlySupportedContinuousMap` by hand from a continuous map
  on compact K.

- **Composition vs equivalence.** For `RealRMK.rieszMeasure`, I
  could either (a) construct a fresh `C_c(K, ℝ) →ₚ[ℝ] ℝ` from
  scratch using my pointwise lemmas, or (b) compose
  `bddPosPartExtPLM φ` with the embedding `C_c(K, ℝ) → C(K, ℝ)`.
  Option (b) is shorter but requires the embedding to preserve
  `→ₚ` structure (it does, since the inclusion is order-monotone
  + linear).

- **`LocallyCompactSpace K` instance.** Compact T2 implies locally
  compact, so should be automatic. Need to verify the instance
  search resolves it.

## Strategic carry-forward

1. **Iter-18: C_c bridge.** Construct
   `bddPosPartExtPLMcs φ : C_c(K, ℝ) →ₚ[ℝ] ℝ` (and dual). Either
   via composition with the embedding or by direct construction.
   Estimated ~50-100 LOC depending on which path.

2. **Iter-19: apply `RealRMK.rieszMeasure`** to obtain
   `μ⁺, μ⁻ : Measure K`. ~10-20 LOC.

3. **Iter-20: combine into `SignedMeasure K`** via
   `JordanDecomposition.toSignedMeasure_sub`. ~30 LOC.

4. **Iter-21: close `signed_riesz_representation`**. The integral
   pairing follows from `RealRMK.integral_rieszMeasure` applied to
   each piece + the decomposition. Uniqueness: standard separation
   argument. ~50-80 LOC.

5. **Iter-22: close `signed_riesz_nonzero_measure`** as a one-line
   reduction. ~10 LOC.

6. **The home stretch is in sight.** 11 iterations done, ~510 LOC
   of in-house signed Riesz mathematics, ~5 iterations to go to
   close the headline theorem. After that:
   `multivariate_continuous_to_shallow_relu_uat_axiom` (Cybenko 1989
   universal approximation) becomes retirable via the PhysProof
   in-house proof, completing the charter Layer 3 build.
