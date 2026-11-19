import PhysProof.Analysis.Measure.GaussianCylindricalMoments
open MeasureTheory ProbabilityTheory
open scoped ENNReal
namespace PhysProof.CylindricalMeasure
open RapidDecrease

-- R1: the mutant M1 (L^∞ for every Gaussian extension) is false: white noise, f = δ₀.
theorem refute_M1 : ¬ ∀ (ν : Measure (WeakDual ℝ RapidDecrease))
    (_ : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)),
    MemLp (fun ω : WeakDual ℝ RapidDecrease => ω (unitSeq 0)) ∞ ν := by
  intro h
  obtain ⟨ν, -, hν, -⟩ := RapidDecreaseWhiteNoise.whiteNoise_exists
  exact not_memLp_eval_top_of_extends_gaussian _ _ _ hν
    (by rw [ell2Cov_unitSeq]; norm_num) (h ν hν)

-- R2: the mutant M2 (‖W f‖ = B f f) is false: ℝ, variance 4, x = 1.
theorem refute_M2 : ¬ ∀ (ν : Measure (WeakDual ℝ ℝ))
    (hν : Extends ν (gaussian (scaledMul 4) (scaledMul_symm 4) (scaledMul_nonneg (by norm_num)))),
    ‖wienerMap _ _ _ hν 1‖ = scaledMul 4 1 1 := by
  intro h
  obtain ⟨ν, -, hν, -, -⟩ := minlos_gaussian_real (c := 4) (by norm_num)
  exact (norm_wienerMap_real_four hν).2 (h ν hν)

-- R3: the mutant M3 (second moment = B for every probability measure) is false: δ₀.
theorem refute_M3 : ¬ ∀ (ν : Measure (WeakDual ℝ ℝ)) [IsProbabilityMeasure ν],
    ∫ ω, ω 1 * ω 1 ∂ν = scaledMul 1 1 1 := by
  intro h
  exact integral_eval_mul_eval_dirac_ne (h (Measure.dirac 0))

-- R4: the mutant M4 (isometry for p₁) is false: white noise, f = δ₁.
theorem refute_M4 : ¬ ∀ (ν : Measure (WeakDual ℝ RapidDecrease))
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) (f : RapidDecrease),
    ‖wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν f‖ = ‖weightLp 1 f‖ := by
  intro h
  obtain ⟨ν, -, hν, -⟩ := RapidDecreaseWhiteNoise.whiteNoise_exists
  exact norm_wienerMap_unitSeq_ne_rapidSeminorm_one hν (h ν hν (unitSeq 1))

#print axioms refute_M1
#print axioms refute_M2
#print axioms refute_M3
#print axioms refute_M4
end PhysProof.CylindricalMeasure
