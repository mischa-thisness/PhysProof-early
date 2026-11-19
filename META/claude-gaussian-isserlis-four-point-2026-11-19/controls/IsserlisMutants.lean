import PhysProof.Analysis.Measure.GaussianCylindricalIsserlis

open MeasureTheory ProbabilityTheory PhysProof PhysProof.CylindricalMeasure
  PhysProof.GaussianCylindricalIsserlis
open scoped NNReal

-- M1: coefficient 1 instead of 3 (real Gaussian, v = 1)
example : ∫ x, x ^ 4 ∂(gaussianReal 0 1) = 1 := by
  rw [integral_id_pow_four_gaussianReal]
  norm_num

-- M2: coefficient 1 instead of 3 on the weak dual (white noise, f = δ₀)
example {ν : Measure (WeakDual ℝ RapidDecrease)}
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ∫ ω, (ω (RapidDecrease.unitSeq 0)) ^ 4 ∂ν =
      (ell2Cov (RapidDecrease.unitSeq 0) (RapidDecrease.unitSeq 0)) ^ 2 := by
  rw [integral_eval_pow_four_of_extends_gaussian _ _ _ hν, ell2Cov_unitSeq]
  norm_num

-- M3: drop the third pairing (white noise, all four at δ₀)
example {ν : Measure (WeakDual ℝ RapidDecrease)}
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ∫ ω, ω (RapidDecrease.unitSeq 0) * ω (RapidDecrease.unitSeq 0) *
        ω (RapidDecrease.unitSeq 0) * ω (RapidDecrease.unitSeq 0) ∂ν =
      ell2Cov (RapidDecrease.unitSeq 0) (RapidDecrease.unitSeq 0) *
          ell2Cov (RapidDecrease.unitSeq 0) (RapidDecrease.unitSeq 0) +
        ell2Cov (RapidDecrease.unitSeq 0) (RapidDecrease.unitSeq 0) *
          ell2Cov (RapidDecrease.unitSeq 0) (RapidDecrease.unitSeq 0) := by
  rw [integral_eval_mul_four_whiteNoise hν]
  simp [ell2Cov_unitSeq]

-- M4: drop the Gaussian (Extends) hypothesis: the Rademacher law with the same two-point function
example : ∫ ω, (ω 1) ^ 4 ∂rademacherDual = 3 * (scaledMul 1 1 1) ^ 2 := by
  rw [integral_rademacherDual (fun x => x ^ 4) (by fun_prop), scaledMul_apply]
  norm_num

-- M5: drop the symmetry hypothesis of the bilinear polarization identity (asymmForm, e1 e1 e2 e2)
example :
    ∑ e : Bool × Bool × Bool × Bool, subsetSign e *
        (3 * (asymmForm (subsetSum e ((1 : ℝ), (0 : ℝ)) (1, 0) (0, 1) (0, 1))
          (subsetSum e ((1 : ℝ), (0 : ℝ)) (1, 0) (0, 1) (0, 1))) ^ 2) =
      24 * (asymmForm (1, 0) (1, 0) * asymmForm (0, 1) (0, 1) +
        asymmForm (1, 0) (0, 1) * asymmForm (1, 0) (0, 1) +
        asymmForm (1, 0) (0, 1) * asymmForm (1, 0) (0, 1)) := by
  simp only [Fintype.sum_prod_type, Fintype.sum_bool, subsetSign, subsetSum, ite_true,
    Bool.false_eq_true, ite_false, asymmForm_apply, Prod.fst_add, Prod.snd_add, Prod.fst_zero,
    Prod.snd_zero]
  norm_num

-- M6: three-point function nonzero (claim it equals B f f * B f f at f = δ₀ under white noise)
example {ν : Measure (WeakDual ℝ RapidDecrease)}
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ∫ ω, ω (RapidDecrease.unitSeq 0) * ω (RapidDecrease.unitSeq 0) *
        ω (RapidDecrease.unitSeq 0) ∂ν = 1 := by
  rw [integral_eval_mul_three_of_extends_gaussian _ _ _ hν]
  norm_num
