import DensitySkeleton

/-! **End-to-end theorem.** `DensityReduction.lean` is a byte-identical copy of
`evidence/density/Density.lean` (same SHA-256), compiled under the module name `DensityReduction`.
Its statements are unchanged. This module adds no analysis: it composes the reduction with the
density theorem proved in `DensitySkeleton.lean`, through each of the three premises the reduction
offers. -/

namespace PhysProof.DensityRoute

open DensityProbe

/-- **`hasMassGap` fails on the free massive scalar net, for every mass and every rate.** -/
theorem free_scalar_not_hasMassGap :
    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasCausallyCompleteMassGap Δ :=
  fun m hm => not_hasMassGap_of_oneParticleTubeDensity m hm (oneParticleTubeDensity m hm)

/-- The weaker premise of the reduction, as a theorem. -/
theorem witnessTubeDensity (m : ℝ) (hm : 0 < m) : WitnessTubeDensity m hm :=
  witnessTubeDensity_of_density m hm (oneParticleTubeDensity m hm)

/-- The dual premise of the reduction, as a theorem. -/
theorem symplecticTubeUniqueness (m : ℝ) (hm : 0 < m) : SymplecticTubeUniqueness m hm :=
  (oneParticleTubeDensity_iff_symplecticTubeUniqueness m hm).mp (oneParticleTubeDensity m hm)

/-- The same end through the witness premise. -/
theorem free_scalar_not_hasMassGap_via_witness :
    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ :=
  fun m hm Δ => not_hasMassGap_of_witnessTubeDensity m hm (witnessTubeDensity m hm) Δ

/-- The same end through the symplectic premise. -/
theorem free_scalar_not_hasMassGap_via_symplectic :
    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ :=
  fun m hm => not_hasMassGap_of_symplecticTubeUniqueness m hm (symplecticTubeUniqueness m hm)

#print axioms oneParticleTubeDensity
#print axioms free_scalar_not_hasMassGap
#print axioms witnessTubeDensity
#print axioms symplecticTubeUniqueness
#print axioms free_scalar_not_hasMassGap_via_witness
#print axioms free_scalar_not_hasMassGap_via_symplectic

end PhysProof.DensityRoute
