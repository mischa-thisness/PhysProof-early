# Spatial Poisson Batch 1 — Lean 4.36.0-rc2 Compatibility

## Scope and Base
- **Task:** `lean436-poisson-spatial-2026-10-30`
- **Owner:** Gemini 4 Argon
- **Base commit:** `1f5cd4b37190a7696ff7f14e2a3adc7d012343c5` (`codex/lean436-rc2-candidate-2026-10-30`)
- **Owned Lean modules (Batch 1):**
  1. `PhysProof/Foundations/Pregeometry/PoissonSpatialLaw.lean`
  2. `PhysProof/Foundations/Pregeometry/PoissonSpatialIndependence.lean`
  3. `PhysProof/Foundations/Pregeometry/PoissonSpatialFiniteIndependence.lean`
  4. `PhysProof/Foundations/Pregeometry/PoissonSpatialCountingMeasure.lean`

## Exact Compatibility Edits
1. **`finset_sum` → `finsetSum` lemma renames in Mathlib v4.36.0-rc2:**
   - `PoissonSpatialLaw.lean`: `iIndepFun.charFun_map_fun_finset_sum_eq_prod` → `iIndepFun.charFun_map_fun_finsetSum_eq_prod`.
   - `PoissonSpatialIndependence.lean`: `iIndepFun.charFunDual_map_fun_finset_sum_eq_prod` → `iIndepFun.charFunDual_map_fun_finsetSum_eq_prod`.
   - `PoissonSpatialFiniteIndependence.lean`: `integrable_finset_sum` → `integrable_finsetSum`, `integral_finset_sum` → `integral_finsetSum`, `iIndepFun.charFunDual_map_fun_finset_sum_eq_prod` → `iIndepFun.charFunDual_map_fun_finsetSum_eq_prod`.
   - `PoissonSpatialCountingMeasure.lean`: `Measure.finset_sum_apply` → `Measure.finsetSum_apply`.
2. **`Measure.isProbabilityMeasure_map` replaced by unconditional `IsProbabilityMeasure (Measure.map f μ)` instance (`Mathlib/MeasureTheory/Measure/Typeclasses/Probability.lean:124`):**
   - Removed redundant `haveI : IsProbabilityMeasure (...map...) := Measure.isProbabilityMeasure_map ...` in `PoissonSpatialLaw.lean`, `PoissonSpatialIndependence.lean`, and `PoissonSpatialFiniteIndependence.lean`.
   - Updated `countingMeasureLaw_isProbabilityMeasure` in `PoissonSpatialCountingMeasure.lean` to `inferInstanceAs (IsProbabilityMeasure ((spatialLaw r μ).map sampleFiniteMeasure))`.
3. **`measurable_pi_lambda` → `Measurable.of_eval`:**
   - Updated the 3 calls in `PoissonSpatialFiniteIndependence.lean` and 1 call in `PoissonSpatialCountingMeasure.lean`.
4. **`PMF.uniformOfFintype (Fin 3)` → `PMF.ofFintype` in `PoissonSpatialFiniteIndependence.lean`:**
   - In Mathlib v4.36.0-rc2 (`Mathlib/Probability/Distributions/Uniform.lean`), `PMF.uniformOfFintype` was replaced by a deprecated alias to `Measure.uniformOfFinset`. Expressed `uniformThreePlacement` and `uniformThreePlacement_isProbabilityMeasure` via `(PMF.ofFintype (fun _ : Fin 3 => (1 / 3 : ℝ≥0∞)) (by simp [ENNReal.mul_inv_cancel])).toMeasure`, preserving the exact signature `Measure (Fin 3)` and all downstream theorems (`uniformThreePlacement_singleton`, `uniformThree_counts_law`, `uniformThree_all_one_pos`).

## Preservation and Validation
- All 5 definitions, 4 instances, 42 theorem statements, 29 `assert_pure_kernel` guards, `#check` lines, and `#print axioms` checks are preserved (`0` `sorry`, `0` `axiom`, standard kernel axioms `[propext, Classical.choice, Quot.sound]` only).
- Validated via `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Foundations.Pregeometry.PoissonSpatialCountingMeasure` (`6,479` jobs, exit `0`).
