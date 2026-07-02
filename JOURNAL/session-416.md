# Session 416 — 2026-05-06

## Goal

Iter-18 through iter-20: bridge the in-house construction to
Mathlib's positive Riesz–Markov–Kakutani and assemble the signed
measure.

- **Iter-18: C_c bridge.** Lift `bddPosPartExtPLM` and `bddNegPartExtPLM`
  from `C(K, ℝ) →ₚ[ℝ] ℝ` to `C_c(K, ℝ) →ₚ[ℝ] ℝ` using
  `f.toContinuousMap` precomposition.
- **Iter-19: apply `RealRMK.rieszMeasure`.** Obtain `μ⁺, μ⁻ : Measure K`.
- **Iter-20: assemble the signed measure.**
  `signedRieszMeasure := μ⁺.toSignedMeasure - μ⁻.toSignedMeasure`.

## What we landed

Three commits, ~75 LOC sorry-free total:

### Iter-18 (commit `d4b684e3`, ~50 LOC, 2 declarations)

- **`bddPosPartExtPLMcs`**, **`bddNegPartExtPLMcs`**: PositiveLinearMaps
  on `C_c(K, ℝ)`. The construction:
  ```
  toFun f := bddPosPartExt φ f.toContinuousMap
  map_add' := by ext + rfl + bddPosPartExt_add
  map_smul' := by ext + rfl + bddPosPartExt_smul + rfl
  monotone' := by bddPosPartExtCLM_mono + hfg
  ```
  Both compiled first try using `change` + `ext x; rfl` for the
  `(f + g).toContinuousMap = f.toContinuousMap + g.toContinuousMap`
  and analogous smul identities.

- **Imports added**: `Mathlib.Topology.ContinuousMap.CompactlySupported`
  + `open scoped CompactlySupported`.

### Iter-19 (commit `5cced57d`, ~15 LOC, 2 declarations)

- **`signedRieszPosMeasure`**, **`signedRieszNegMeasure`**:
  `Measure K` from `RealRMK.rieszMeasure` applied to each PLMcs.
  Required `[LocallyCompactSpace K]` (introduced as a `variable`).

- **Build error / fix**: `MeasureTheory.RealRMK.rieszMeasure` →
  `RealRMK.rieszMeasure`. The Mathlib namespace is `RealRMK` (one
  level), not nested under `MeasureTheory`.

### Iter-20 (commit `0cdf60f2`, ~10 LOC, 1 declaration)

- **`signedRieszMeasure`**: `SignedMeasure K` from
  `μ⁺.toSignedMeasure - μ⁻.toSignedMeasure`.
  Takes `[IsFiniteMeasure (signedRieszPosMeasure φ)]` and
  `[IsFiniteMeasure (signedRieszNegMeasure φ)]` as instance
  parameters; iter-21+ establishes them.

## What we did NOT prove

- **`IsFiniteMeasure` instances.** On compact `K`, `rieszMeasure Λ`
  is finite (total mass `≤ Λ 1`). Mathlib has `regular_rieszMeasure`
  but not directly an `IsFiniteMeasure` instance. Need to prove or
  derive: `(signedRieszPosMeasure φ).real Set.univ < ∞` (using
  the Mathlib `le_rieszMeasure_tsupport_subset` machinery).

- **Integral pairing.** `φ f = ∫ f dμ⁺ - ∫ f dμ⁻` for
  `f ∈ C(K, ℝ)`. Uses `RealRMK.integral_rieszMeasure` on each piece
  + the Hahn-Jordan-of-functional decomposition equation
  (`phi_eq_bddPosPartExtCLM_sub_bddNegPartExtCLM`).

- **The two scaffolding theorems** remain sorry'd. After iter-21
  (finiteness) and iter-22 (integral pairing), `signed_riesz_representation`
  closes by direct construction. `signed_riesz_nonzero_measure`
  follows as a corollary.

## Calibration

Predicted: ~3-4 iterations to reach the SignedMeasure object.
Actual: 3 iterations (18, 19, 20), single session. ~75 LOC.

The `change + ext x; rfl` pattern in iter-18 was the day's nicest
discovery. `(f + g).toContinuousMap = f.toContinuousMap +
g.toContinuousMap` is true by definitional unfolding of how Mathlib
defines the `Add` instance on `CompactlySupportedContinuousMap`.
This makes the structural-preservation lemmas (additivity,
homogeneity, monotonicity) lift through the `toContinuousMap`
embedding with one `ext` invocation each.

The build error in iter-19 (`MeasureTheory.RealRMK.rieszMeasure` →
`RealRMK.rieszMeasure`) was a 5-second namespace fix. No deeper
issue.

Calibration: on target. The Mathlib bridge phase is moving at the
same pace as the cone construction phase did.

## Session audit

- `lake build`: clean (2470 jobs, ~1.7s incremental) at end of all
  three iterations.
- 0 errors. Recurring unused-section-var warnings (same pattern).
- Net effect on open-sorry count: 0 change (still 5 open).
- Net effect on done count: +5 genuine.

## Literature

- Folland, G.B. *Real Analysis*. Wiley, 2nd ed., 1999. §7.3.
- Mathlib v4.30:
  - `Mathlib.Topology.ContinuousMap.CompactlySupported`:
    `CompactlySupportedContinuousMap`, `C_c(α, β)` notation,
    `f.toContinuousMap`, `coe_toContinuousMap`,
    `continuousMapEquiv` (the C(α, β) ≃ C_c(α, β) for compact α,
    not directly used but available).
  - `Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real`:
    `RealRMK.rieszMeasure`, `RealRMK.integral_rieszMeasure`
    (deferred to iter-22).
  - `Mathlib.MeasureTheory.VectorMeasure.Basic`:
    `Measure.toSignedMeasure`, signed-measure subtraction.

## In plain language
Picture a rule that reads any smooth landscape laid over a region and hands back a single number. This session does the accountant's work of turning that rule into an actual map of stuff sitting on the terrain: it first fits an adapter so the rule will accept the exact shape a standard measuring tool demands (functions that fade to zero outside a bounded patch), then runs that tool twice to build two separate ledgers — a deposits pile and a withdrawals pile, each assigning a definite nonnegative amount to every sub-region — and finally subtracts the withdrawals map from the deposits map to get one net ledger that can read positive over some places and negative over others.
Analogy confidence: 80/100

## Open questions

- **The IsFiniteMeasure derivation.** Standard fact: on compact K,
  `(rieszMeasure Λ) Set.univ = ∫⁻ x, 1 ∂rieszMeasure Λ`, which
  equals `Λ 1` (by `integral_rieszMeasure`-style argument applied
  to the constant-1 function, viewed as `C_c(K, ℝ)` via compact-K).
  Then `Λ 1 ≤ ‖Λ‖`, finite. But assembling this in Lean: each step
  is its own ~10-20 LOC piece. Estimated 50-80 LOC for the
  finiteness instances.

- **The integral pairing.** Need to show:
  ```
  ∫ x, f x ∂μ⁺ = bddPosPartExtCLM φ f
  ```
  for `f ∈ C(K, ℝ)`. By `RealRMK.integral_rieszMeasure` applied to
  `f.toCompactlySupported` (or however we phrase the C ↔ C_c
  bridge), this equals `bddPosPartExtPLMcs φ (f.toCompactlySupported) =
  bddPosPartExt φ f`. Similarly for the negative part. Then the
  Hahn-Jordan decomposition equation closes:
  ```
  ∫ f dμ⁺ - ∫ f dμ⁻ = bddPosPartExt φ f - bddNegPartExtCLM φ f
                    = (bddPosPartExtCLM - bddNegPartExtCLM) φ f
                    = φ f
  ```

## Strategic carry-forward

1. **Iter-21: IsFiniteMeasure instances.** Establish that
   `signedRieszPosMeasure φ` and `signedRieszNegMeasure φ` are
   finite on compact K. ~30-50 LOC.

2. **Iter-22: integral pairing lemma.** Prove
   `∫ f dμ⁺ = bddPosPartExt φ f` (and dual) for `f ∈ C(K, ℝ)`.
   ~40-60 LOC including the `C(K, ℝ) → C_c(K, ℝ)` compactly-supported
   wrapping.

3. **Iter-23: close `signed_riesz_representation`.** Existence:
   the constructed `signedRieszMeasure φ` satisfies the integral
   pairing. Uniqueness: standard separation argument (any two
   signed measures with the same integrals against `C(K, ℝ)`
   coincide). ~60-100 LOC.

4. **Iter-24: close `signed_riesz_nonzero_measure`** as a one-line
   corollary. ~10 LOC.

5. **The arc shape.** 14 iterations done (iter-7..20), ~600+ LOC
   of in-house signed Riesz mathematics, ~50+ sorry-free
   declarations. ~3-4 iterations remaining to close the headline
   theorem. After that, the charter Layer 3 retirement is on the
   table:
   `multivariate_continuous_to_shallow_relu_uat_axiom` (Cybenko 1989
   universal approximation) becomes retirable via the PhysProof
   in-house signed Riesz, completing the charter Layer 3 build
   target named in iter-2's audit (session 404).
