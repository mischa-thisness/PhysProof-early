import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! identify lens, probe 03 (I3): the resolvent/Gram family of `PVMBridge.lean`
(`resolventAtI`, `gramResolvent`, `T_comp_gramResolvent_clm`) IS `offDiagOpB` of
`spectralBorelPVMUnbounded T hsa`, in a few lines from §11b B19 and the `offDiagOpB` algebra. -/

namespace PhysProof

open BoundedTransformLift

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The resolvent symbol at `z = i`. -/
noncomputable abbrev lensI_rsym : ℝ → ℂ := fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹

theorem lensI_I_im_ne : (Complex.I).im ≠ 0 := by simp

theorem lensI_rsym_measurable : Measurable lensI_rsym :=
  (resolventSymbol_uniformContinuous lensI_I_im_ne).continuous.measurable

theorem lensI_rsym_norm_le (t : ℝ) : ‖lensI_rsym t‖ ≤ 1 := by
  have h := resolventSymbol_norm_le lensI_I_im_ne t
  simpa using h

/-- **`resolventAtI` IS `∫ (t − i)⁻¹ dE_T`.** -/
theorem lensI_resolventAtI_eq_offDiagOpB [Nontrivial H] (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) :
    resolventAtI T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa) lensI_rsym
          lensI_rsym_measurable lensI_rsym_norm_le := by
  unfold resolventAtI
  rw [resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded T hsa Complex.I lensI_I_im_ne]
  exact BorelPVM.offDiagOpB_bound_irrel _ _ _ _ _ _

theorem lensI_rsym_sq_measurable :
    Measurable fun t : ℝ => (((‖lensI_rsym t‖ ^ 2 : ℝ)) : ℂ) :=
  Complex.continuous_ofReal.measurable.comp ((lensI_rsym_measurable.norm).pow_const 2)

theorem lensI_rsym_sq_norm_le (t : ℝ) : ‖(((‖lensI_rsym t‖ ^ 2 : ℝ)) : ℂ)‖ ≤ 1 := by
  rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_one₀ (norm_nonneg _) (lensI_rsym_norm_le t)

/-- **`gramResolvent = R(i)† R(i)` IS `∫ |t − i|⁻² dE_T`.** -/
theorem lensI_gramResolvent_eq_offDiagOpB [Nontrivial H] (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) :
    gramResolvent T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => (((‖lensI_rsym t‖ ^ 2 : ℝ)) : ℂ))
          lensI_rsym_sq_measurable lensI_rsym_sq_norm_le := by
  unfold gramResolvent
  rw [lensI_resolventAtI_eq_offDiagOpB, ContinuousLinearMap.star_eq_adjoint]
  exact BorelPVM.offDiagOpB_adjoint_comp_self _ _ _ _ _ _

theorem lensI_tcg_sym_measurable :
    Measurable fun t : ℝ => lensI_rsym t - Complex.I • (((‖lensI_rsym t‖ ^ 2 : ℝ)) : ℂ) :=
  lensI_rsym_measurable.sub (lensI_rsym_sq_measurable.const_smul Complex.I)

theorem lensI_tcg_sym_norm_le (t : ℝ) :
    ‖lensI_rsym t - Complex.I • (((‖lensI_rsym t‖ ^ 2 : ℝ)) : ℂ)‖ ≤ 2 := by
  calc ‖lensI_rsym t - Complex.I • (((‖lensI_rsym t‖ ^ 2 : ℝ)) : ℂ)‖
      ≤ ‖lensI_rsym t‖ + ‖Complex.I • (((‖lensI_rsym t‖ ^ 2 : ℝ)) : ℂ)‖ := norm_sub_le _ _
    _ ≤ 1 + 1 := by
        refine add_le_add (lensI_rsym_norm_le t) ?_
        rw [norm_smul, Complex.norm_I, one_mul]
        exact lensI_rsym_sq_norm_le t
    _ = 2 := by norm_num

/-- **`T_comp_gramResolvent_clm = R(i) − i·gram` IS `∫ ((t−i)⁻¹ − i|t−i|⁻²) dE_T`.** -/
theorem lensI_T_comp_gramResolvent_clm_eq_offDiagOpB [Nontrivial H] (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) :
    T_comp_gramResolvent_clm T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => lensI_rsym t - Complex.I • (((‖lensI_rsym t‖ ^ 2 : ℝ)) : ℂ))
          lensI_tcg_sym_measurable lensI_tcg_sym_norm_le := by
  unfold T_comp_gramResolvent_clm
  rw [lensI_resolventAtI_eq_offDiagOpB, lensI_gramResolvent_eq_offDiagOpB,
    ← BorelPVM.offDiagOpB_const_smul _ Complex.I _ lensI_rsym_sq_measurable lensI_rsym_sq_norm_le
      (lensI_rsym_sq_measurable.const_smul Complex.I)
      (fun t => by rw [norm_smul, Complex.norm_I, one_mul]; exact lensI_rsym_sq_norm_le t),
    ← BorelPVM.offDiagOpB_sub _ _ _ lensI_rsym_measurable lensI_rsym_norm_le _ _
      lensI_tcg_sym_measurable lensI_tcg_sym_norm_le]

#print axioms lensI_resolventAtI_eq_offDiagOpB
#print axioms lensI_gramResolvent_eq_offDiagOpB
#print axioms lensI_T_comp_gramResolvent_clm_eq_offDiagOpB

end PhysProof
