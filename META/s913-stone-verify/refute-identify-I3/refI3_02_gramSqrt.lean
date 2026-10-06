import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! refute-identify-I3, probe 02: is `gramSqrt` reachable, and by WHICH route?
The finding's fix says "§11's real-symbol CFC bridge at sqrt ∘ |t−i|⁻²". §11 speaks about the
RMK PVM of a BOUNDED operator, not about `E_T`; the route that actually exists in the tree is
B20's: `gramSqrt = cfc √(1−s²) (B)` (`gramSqrt_eq_cfcApply`), §11 at that symbol on `E_B`, then
the lift's pushforward diagonal identity (`integral_scalarPVMMeasureB_lift` + `inv_fwd_compose_eq_id`
off the null junk set), exactly as `boundedTransformClm_eq_offDiagOpB` does for `unitClip`. -/

namespace PhysProof

open BoundedTransformLift RMKSpectral BoundedSelfAdjoint MeasureTheory

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The symbol `√(1 − s²)` on the bounded side. -/
noncomputable def refI3_sqSym : C(ℝ, ℝ) := ⟨fun s => Real.sqrt (1 - s * s), by fun_prop⟩

theorem refI3_norm_sqSym_le_one (s : ℝ) : ‖((refI3_sqSym s : ℝ) : ℂ)‖ ≤ 1 := by
  simp only [refI3_sqSym, ContinuousMap.coe_mk, Complex.norm_real, Real.norm_eq_abs]
  rw [abs_of_nonneg (Real.sqrt_nonneg _)]
  calc Real.sqrt (1 - s * s) ≤ Real.sqrt 1 :=
        Real.sqrt_le_sqrt (by nlinarith [mul_self_nonneg s])
    _ = 1 := Real.sqrt_one

/-- The symbol on `E_T`: `√(1 − ψ(t)²)` with `ψ = invBoundedTransformFun`, i.e. `(1+t²)^{-1/2}`. -/
noncomputable abbrev refI3_gsym : ℝ → ℂ :=
  fun t : ℝ => ((Real.sqrt (1 - invBoundedTransformFun t * invBoundedTransformFun t) : ℝ) : ℂ)

theorem refI3_gsym_measurable : Measurable refI3_gsym :=
  Complex.continuous_ofReal.measurable.comp
    (Real.continuous_sqrt.measurable.comp
      ((measurable_const.sub (invBoundedTransformFun_measurable.mul invBoundedTransformFun_measurable))))

theorem refI3_gsym_norm_le (t : ℝ) : ‖refI3_gsym t‖ ≤ 1 := by
  simp only [refI3_gsym, Complex.norm_real, Real.norm_eq_abs]
  rw [abs_of_nonneg (Real.sqrt_nonneg _)]
  calc Real.sqrt (1 - invBoundedTransformFun t * invBoundedTransformFun t) ≤ Real.sqrt 1 :=
        Real.sqrt_le_sqrt (by nlinarith [mul_self_nonneg (invBoundedTransformFun t)])
    _ = 1 := Real.sqrt_one

/-- Diagonal identity behind the gramSqrt identification (the `unitClip` argument, verbatim). -/
theorem refI3_inner_offDiagOpB_sqSym (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] (v : H) :
    @inner ℂ H _ v (BorelPVM.offDiagOpB (spectralBorelPVM (boundedTransform T hsa))
        (fun s => ((refI3_sqSym s : ℝ) : ℂ))
        (Complex.continuous_ofReal.comp refI3_sqSym.continuous).measurable refI3_norm_sqSym_le_one v)
      = ∫ t, refI3_gsym t ∂(BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) v) := by
  rw [BorelPVM.offDiagOpB_inner, BorelPVM.offDiagIntegralB_self, integral_complex_ofReal,
    integral_complex_ofReal, integral_scalarPVMMeasureB_lift T hsa v
      (g := fun t => Real.sqrt (1 - invBoundedTransformFun t * invBoundedTransformFun t))
      (Real.continuous_sqrt.measurable.comp
        ((measurable_const.sub (invBoundedTransformFun_measurable.mul invBoundedTransformFun_measurable))))]
  congr 1
  refine integral_congr_ae ?_
  have hae : {t : ℝ | 1 ≤ |t|}ᶜ ∈ ae
      (BorelPVM.scalarPVMMeasureB (spectralBorelPVM (boundedTransform T hsa)) v) :=
    compl_mem_ae_iff.mpr (scalarPVMMeasureB_junk_eq_zero T hsa v)
  filter_upwards [hae] with s hs
  simp only [Set.mem_compl_iff, Set.mem_setOf_eq, not_le] at hs
  simp only [refI3_sqSym, ContinuousMap.coe_mk]
  rw [inv_fwd_compose_eq_id hs]

/-- **`gramSqrt = (1 + T²)^{-1/2}` IS `∫ (1+t²)^{-1/2} dE_T`** (stated as `√(1 − ψ(t)²)`). -/
theorem refI3_gramSqrt_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    gramSqrt T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa) refI3_gsym
          refI3_gsym_measurable refI3_gsym_norm_le := by
  rw [← gramSqrt_eq_cfcApply hsa]
  have h1 : ((boundedTransform T hsa).cfcApply (fun t => Real.sqrt (1 - t * t))).toClm
      = ((boundedTransform T hsa).cfcApply ⇑refI3_sqSym).toClm := rfl
  rw [h1, BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM (boundedTransform T hsa) refI3_sqSym
    refI3_norm_sqSym_le_one]
  exact BorelPVM.eq_offDiagOpB_of_inner _ _ _ _ _
    (BorelPVM.inner_eq_offDiagIntegralB_of_diag _ _ _ (refI3_inner_offDiagOpB_sqSym T hsa))

#print axioms refI3_gramSqrt_eq_offDiagOpB

end PhysProof
