import PhysProof.Analysis.Measure.GaussianCylindricalMoments
open MeasureTheory ProbabilityTheory
namespace PhysProof.CylindricalMeasure
open RapidDecrease
-- Mutant M4: white-noise isometry for the stronger seminorm p₁ instead of p₀,
-- with the original proof script (weightLp 0 replaced by weightLp 1).
theorem mutant_norm_wienerMap_whiteNoise_p1 {ν : Measure (WeakDual ℝ RapidDecrease)}
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) (f : RapidDecrease) :
    ‖wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν f‖ = ‖weightLp 1 f‖ := by
  rw [norm_wienerMap, ell2Cov_self, rapidSeminorm_apply, Real.sqrt_sq (norm_nonneg _)]
end PhysProof.CylindricalMeasure
