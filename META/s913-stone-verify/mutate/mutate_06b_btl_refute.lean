import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
/-! M6 falsity controls at T = idOp on any nontrivial H, where the lifted Borel PVM is dirac 1
(spectral_uniqueBW). Also re-prints the axioms of the verbatim copy target. -/
namespace PhysProof
namespace BoundedTransformLift
open MeasureTheory
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

#print axioms boundedTransformClm_eq_offDiagOpB

theorem negSymbol_measurable : Measurable (fun t : ℝ => -((invBoundedTransformFun t : ℝ) : ℂ)) :=
  boundedTransformSymbol_measurable.neg
theorem norm_negSymbol_le_one (t : ℝ) : ‖-((invBoundedTransformFun t : ℝ) : ℂ)‖ ≤ 1 := by
  rw [norm_neg]; exact norm_boundedTransformSymbol_le_one t
theorem twoSymbol_measurable :
    Measurable (fun t : ℝ => ((invBoundedTransformFun (2 * t) : ℝ) : ℂ)) :=
  boundedTransformSymbol_measurable.comp (measurable_const.mul measurable_id)
theorem norm_twoSymbol_le_one (t : ℝ) : ‖((invBoundedTransformFun (2 * t) : ℝ) : ℂ)‖ ≤ 1 :=
  norm_boundedTransformSymbol_le_one (2 * t)

/-- the lifted Borel PVM of the identity is the Dirac PVM at 1 (uniqueness) -/
theorem spectralBorelPVMUnbounded_idOp_eq_dirac_one [Nontrivial H] :
    spectralBorelPVMUnbounded (UnboundedOperator.idOp (H := H))
      UnboundedOperator.idOp_isSelfAdjoint = BorelPVM.dirac 1 :=
  spectral_uniqueBW _ _ _ _ (representsBW_lift _ _) representsBW_dirac_one_idOp

theorem invBoundedTransformFun_one_pos : 0 < invBoundedTransformFun 1 := by
  unfold invBoundedTransformFun; positivity

theorem invBoundedTransformFun_two_ne_one : invBoundedTransformFun 2 ≠ invBoundedTransformFun 1 := by
  unfold invBoundedTransformFun
  intro h
  have h5 : Real.sqrt (1 + (2:ℝ)^2) = Real.sqrt 5 := by norm_num
  have h2 : Real.sqrt (1 + (1:ℝ)^2) = Real.sqrt 2 := by norm_num
  rw [h5, h2, div_eq_div_iff (by positivity) (by positivity)] at h
  have hsq := congrArg (fun r : ℝ => r ^ 2) h
  simp only [mul_pow, Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2), Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 5)] at hsq
  norm_num at hsq

/-- symbols of two Dirac calculi that agree as CLMs agree at the atom (against a state) -/
theorem symbol_eq_of_offDiagOpB_dirac_eq (a : ℝ) (f g : ℝ → ℂ) {C D : ℝ} (hf : Measurable f)
    (hfb : ∀ t, ‖f t‖ ≤ C) (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ D)
    (h : BorelPVM.offDiagOpB (BorelPVM.dirac (H := H) a) f hf hfb
        = BorelPVM.offDiagOpB (BorelPVM.dirac a) g hg hgb) (x : H) :
    f a * @inner ℂ H _ x x = g a * @inner ℂ H _ x x := by
  have e := congrArg (fun B : H →L[ℂ] H => @inner ℂ H _ x (B x)) h
  simp only at e
  rw [BorelPVM.offDiagOpB_inner, BorelPVM.offDiagOpB_inner, BorelPVM.offDiagIntegralB_dirac,
    BorelPVM.offDiagIntegralB_dirac] at e
  exact e

/-- M6a refuted -/
theorem m6a_refuted [Nontrivial H] :
    ¬ ∀ (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint),
      boundedTransformClm T hsa
        = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
            (fun t => -((invBoundedTransformFun t : ℝ) : ℂ)) negSymbol_measurable
            norm_negSymbol_le_one := by
  intro hm
  have h1 := hm UnboundedOperator.idOp UnboundedOperator.idOp_isSelfAdjoint
  have h2 := boundedTransformClm_eq_offDiagOpB UnboundedOperator.idOp
    UnboundedOperator.idOp_isSelfAdjoint (H := H)
  rw [spectralBorelPVMUnbounded_idOp_eq_dirac_one] at h1 h2
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have e := symbol_eq_of_offDiagOpB_dirac_eq 1 _ _ _ _ _ _ (h2.symm.trans h1) x
  simp only [neg_mul] at e
  have hψ : ((invBoundedTransformFun 1 : ℝ) : ℂ) ≠ 0 :=
    Complex.ofReal_ne_zero.mpr (ne_of_gt invBoundedTransformFun_one_pos)
  have h0 : ((invBoundedTransformFun 1 : ℝ) : ℂ) * @inner ℂ H _ x x = 0 := by
    linear_combination e / 2
  rcases mul_eq_zero.mp h0 with h | h
  · exact hψ h
  · exact hx0 (inner_self_eq_zero.mp h)

/-- M6b refuted -/
theorem m6b_refuted [Nontrivial H] :
    ¬ ∀ (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint),
      boundedTransformClm T hsa
        = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
            (fun t => ((invBoundedTransformFun (2 * t) : ℝ) : ℂ)) twoSymbol_measurable
            norm_twoSymbol_le_one := by
  intro hm
  have h1 := hm UnboundedOperator.idOp UnboundedOperator.idOp_isSelfAdjoint
  have h2 := boundedTransformClm_eq_offDiagOpB UnboundedOperator.idOp
    UnboundedOperator.idOp_isSelfAdjoint (H := H)
  rw [spectralBorelPVMUnbounded_idOp_eq_dirac_one] at h1 h2
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have e := symbol_eq_of_offDiagOpB_dirac_eq 1 _ _ _ _ _ _ (h2.symm.trans h1) x
  simp only [mul_one] at e
  have hne : ((invBoundedTransformFun 1 : ℝ) : ℂ) - ((invBoundedTransformFun 2 : ℝ) : ℂ) ≠ 0 := by
    intro h
    apply invBoundedTransformFun_two_ne_one
    exact_mod_cast (sub_eq_zero.mp h).symm
  have h0 : (((invBoundedTransformFun 1 : ℝ) : ℂ) - ((invBoundedTransformFun 2 : ℝ) : ℂ))
      * @inner ℂ H _ x x = 0 := by linear_combination e
  rcases mul_eq_zero.mp h0 with h | h
  · exact hne h
  · exact hx0 (inner_self_eq_zero.mp h)

#print axioms m6a_refuted
#print axioms m6b_refuted
end BoundedTransformLift
end PhysProof
