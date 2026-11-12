import PhysProof.Physics.QFT.FreeField.TubeDensity.Density
/-! **`HKTheory.hasMassGap` fails on the free massive scalar net.** This module adds no analysis. It
composes the reduction in `TubeDensity.Reduction` with the density theorem of `TubeDensity.Density`,
through each of the three premises the reduction offers. The review record is
`META/claude-project/hasmassgap-vacuity-2026-11-01.md`. -/

namespace PhysProof.TubeDensity

open TubeDensityReduction

/-- **`hasMassGap` fails on the free massive scalar net, for every mass and every rate.** -/
theorem free_scalar_not_hasMassGap :
    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ :=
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

assert_pure_kernel free_scalar_not_hasMassGap
assert_pure_kernel oneParticleTubeDensity
assert_pure_kernel witnessTubeDensity
assert_pure_kernel symplecticTubeUniqueness
assert_pure_kernel regularizedCoefficient_transmutation
assert_pure_kernel unique_continuation_of_transmutation
assert_pure_kernel TubeDensityReduction.not_hasMassGap_of_oneParticleTubeDensity
assert_pure_kernel TubeDensityReduction.oneParticleTubeDensity_iff_symplecticTubeUniqueness

end PhysProof.TubeDensity
