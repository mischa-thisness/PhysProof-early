# Lean 4.36.0-rc2 Compatibility: `PoissonSpatial` Batch 2

- **Task ID:** `lean436-poisson-spatial-batch2-2026-10-30`
- **Owner:** `Gemini 4 Argon`
- **Worker Branch:** `gemini/lean436-poisson-spatial-batch2-2026-10-30`
- **Base Commit (Batch 1 Submitted SHA):** `2a67d84f9874636626da22555a56b3fd0c66b6b8`
- **Dependency Task:** `lean436-poisson-spatial-2026-10-30` (Batch 1 log SHA-256: `0016143ddfc62122633efad651b93ce2be309eb415e246f7c26149b2df16ef34`)
- **Shared RC2 Candidate:** `1f5cd4b37190a7696ff7f14e2a3adc7d012343c5` (`codex/lean436-rc2-candidate-2026-10-30`)
- **Main Cutoff:** `52e2b95502ea4ed8d87783169da5fb2cf707469a`
- **Toolchain:** `leanprover/lean4:v4.36.0-rc2`

## Owned Paths

1. `PhysProof/Foundations/Pregeometry/PoissonSpatialLaplace.lean`
2. `PhysProof/Foundations/Pregeometry/PoissonSpatialNoncollision.lean`
3. `PhysProof/Foundations/Pregeometry/PoissonSpatialRestriction.lean`
4. `META/lean436-poisson-spatial-batch2-2026-10-30/`

## RC2 Compatibility Edits

1. **`PhysProof/Foundations/Pregeometry/PoissonSpatialLaplace.lean`**
   - `sampleCountingMeasure_integrable`: updated `integrable_finset_sum_measure.2` to `integrable_finsetSum_measure.2`.
   - `sampleCountingMeasure_integral`: updated `integral_finset_sum_measure` to `integral_finsetSum_measure`.

2. **`PhysProof/Foundations/Pregeometry/PoissonSpatialNoncollision.lean`**
   - Updated the 5 `[NoAtoms μ]` typeclass binders (`positions_ae_ne`, `placementLaw_ae_injective`, `spatialLaw_ae_noCollisions`, `spatialLaw_ae_simple`, `probability_two_distinct`) to `[NullSingletonClass μ]`. In Mathlib 4.36 (`Mathlib/MeasureTheory/Measure/Typeclasses/NullSingletonClass.lean:35`), `MeasureTheory.NoAtoms` is `@[deprecated (since := "2026-06-09")] alias NoAtoms := NullSingletonClass` (a reducible `def` without `@[class]`), so `NoAtoms μ` and `NullSingletonClass μ` are definitionally equal (`rfl`) in the Lean kernel (`∀ x, μ {x} = 0`).

3. **`PhysProof/Foundations/Pregeometry/PoissonSpatialRestriction.lean`**
   - `finiteMeasureEvaluations_measurable`, `finiteMeasureLaw_ext_disjoint`, and `countingMeasureLaw_restrict_of_nonzero`: updated `measurable_pi_lambda _` / `apply measurable_pi_lambda` to `Measurable.of_eval` / `apply Measurable.of_eval`.
   - `finiteMeasure_restrict_measurable`: replaced `simpa only [Measure.restrict_apply hB, Function.comp_def] using (Measure.measurable_coe (hB.inter hA)).comp measurable_subtype_coe` with `simp only [Measure.restrict_apply hB]; exact (Measure.measurable_coe (hB.inter hA)).comp measurable_subtype_coe` so Lean 4.36 checks defeq of `FiniteMeasure.instMeasurableSpace` and `Subtype.instMeasurableSpace` at default transparency.
   - `countingMeasureLaw_restrict_of_nonzero`: replaced `letI` with `have` for `IsProbabilityMeasure μ[|A]` and removed redundant `letI : IsProbabilityMeasure (...map...) := Measure.isProbabilityMeasure_map hm.aemeasurable` (global instance in Mathlib 4.36).
   - `countingMeasureLaw_restrict_of_null`: added `Pi.zero_apply` to `simpa only` for `countIn A =ᵐ[spatialLaw r μ] 0`.

## Validation & Kernel Purity

- **Command:**
  ```sh
  LAKE_NO_EMIT=1 bash scripts/lake-build.sh \
    PhysProof.Foundations.Pregeometry.PoissonSpatialRestriction \
    PhysProof.Foundations.Pregeometry.PoissonSpatialNoncollision
  ```
- **Result:** Exit code `0` (`Build completed successfully (6497 jobs).`).
- **Retained Log:** `META/lean436-poisson-spatial-batch2-2026-10-30/build-batch2.log` (`477,850` bytes, SHA-256 `ac9673570258adcc5ce5a5dea51bc88b4dadefee1d9fb37acaabfe708c96878f`).
- **Kernel Purity:** `0` `sorry`, `0` `axiom`, all `27` `assert_pure_kernel` guards across all 3 modules verified (`[propext, Classical.choice, Quot.sound]`).
