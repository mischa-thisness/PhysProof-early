/- M2 falsity control for m12 (expFun t → expFun (−t)): the point PVM at π/2 on ℂ,
   U(1) = i but ∫ e^{−iλ} dδ_{π/2} = −i. -/
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.DyadicAveragedSampling

open MeasureTheory
namespace PhysProof
open BorelPVM ProjectionValuedMeasure

theorem pointPVM_toBorelPVM (θ : ℝ) : (pointPVM θ).toBorelPVM = dirac θ := by
  refine BorelPVM.ext (fun S hS => ?_)
  by_cases hθ : θ ∈ S <;> simp [pointPVM, dirac, hθ]

theorem offDiagOpB_dirac_C (a : ℝ) (g : ℝ → ℂ) {C : ℝ} (hm : Measurable g)
    (hb : ∀ t, ‖g t‖ ≤ C) :
    offDiagOpB (dirac (H := ℂ) a) g hm hb = g a • (1 : ℂ →L[ℂ] ℂ) := by
  symm
  refine eq_offDiagOpB_of_inner _ _ hm hb _ (fun x y => ?_)
  rw [offDiagIntegralB_dirac]
  simp [inner_smul_right, mul_assoc]

theorem expFun_one_pi_div_two : expFun 1 (Real.pi / 2) = Complex.I := by
  simp only [expFun]
  rw [show Complex.I * ((1 : ℝ) : ℂ) * ((Real.pi / 2 : ℝ) : ℂ)
      = ((Real.pi / 2 : ℝ) : ℂ) * Complex.I by push_cast; ring, Complex.exp_mul_I]
  push_cast
  rw [Complex.cos_pi_div_two, Complex.sin_pi_div_two]
  simp

theorem expFun_neg_one_pi_div_two : expFun (-1) (Real.pi / 2) = -Complex.I := by
  simp only [expFun]
  rw [show Complex.I * ((-1 : ℝ) : ℂ) * ((Real.pi / 2 : ℝ) : ℂ)
      = (-((Real.pi / 2 : ℝ) : ℂ)) * Complex.I by push_cast; ring, Complex.exp_mul_I,
    Complex.cos_neg, Complex.sin_neg]
  push_cast
  rw [Complex.cos_pi_div_two, Complex.sin_pi_div_two]
  simp

theorem R12_stone_neg_t_FALSE :
    ¬ (∀ (A : UnboundedOperator ℂ) (hsa : A.IsSelfAdjoint) (E : SpectralMeasure A hsa) (t : ℝ),
        spectralUnitaryOp E t
          = pvmBorelOp E.pvm (expFun (-t)) (expFun_measurable (-t))
              (expFun_bdd (-t)).choose_spec) := by
  intro h
  have h1 := h _ _ (SpectralMeasure.ofBorelCalculus (pointPVM (Real.pi / 2))) 1
  rw [spectralUnitaryOp_eq_pvmBorelOp, SpectralMeasure.ofBorelCalculus_pvm,
    pvmBorelOp_eq_offDiagOpB, pvmBorelOp_eq_offDiagOpB, pointPVM_toBorelPVM,
    offDiagOpB_dirac_C, offDiagOpB_dirac_C] at h1
  have h2 := congrArg (fun L : ℂ →L[ℂ] ℂ => L 1) h1
  simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply, smul_eq_mul,
    mul_one] at h2
  rw [expFun_one_pi_div_two, expFun_neg_one_pi_div_two] at h2
  exact Complex.I_ne_zero (by linear_combination (1/2 : ℂ) * h2)

end PhysProof

#print axioms PhysProof.R12_stone_neg_t_FALSE
