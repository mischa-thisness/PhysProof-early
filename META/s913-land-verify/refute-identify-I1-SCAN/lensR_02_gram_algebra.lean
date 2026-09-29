/-
lensR_02_gram_algebra.lean — refute-identify-I1-SCAN, s913-land-verify.
Tests the finding's SUGGESTED FIX: "derive resolventAtI/gramResolvent/T_comp_gramResolvent_clm
identifications by the offDiagOpB algebra" — using exactly the tree lemmas
offDiagOpB_adjoint_comp_self (BorelGradeCalculus.lean:1837), offDiagOpB_const_smul (:772),
offDiagOpB_sub (:795), offDiagOpB_congr (:1389), on top of the lensX_03 route (copied in).
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I1-SCAN/lensR_02_gram_algebra.lean
-/
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open BoundedTransformLift in
theorem lensR_resolvent_eq_integralBoundedB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ) (hz : z.im ≠ 0)
    (hres : z ∈ T.resolventSet)
    (hC : (0 : ℝ) ≤ 1 / |z.im|)
    (hf : ∀ t : ℝ, ‖((t : ℂ) - z)⁻¹‖ ≤ 1 / |z.im|)
    (huc : UniformContinuous (fun t : ℝ => ((t : ℂ) - z)⁻¹)) :
    T.resolvent z hres
      = BorelPVM.integralBoundedB E (fun t : ℝ => ((t : ℂ) - z)⁻¹) (1 / |z.im|) hC hf huc := by
  ext y
  obtain ⟨x, hx1, hx2⟩ := hres.2.choose_spec y
  have hR : T.resolvent z hres y = (x : H) := hx2
  rw [hR, ← hx1]
  exact (resolvent_left_inverse_of_representsBW T hsa E hbw z hz hC hf huc x).symm

open BoundedTransformLift in
theorem lensR_resolvent_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ) (hz : z.im ≠ 0)
    (hres : z ∈ T.resolventSet) :
    T.resolvent z hres
      = BorelPVM.offDiagOpB E (fun t : ℝ => ((t : ℂ) - z)⁻¹)
          (resolventSymbol_uniformContinuous hz).continuous.measurable
          (resolventSymbol_norm_le hz) := by
  rw [lensR_resolvent_eq_integralBoundedB T hsa E hbw z hz hres (by positivity)
    (resolventSymbol_norm_le hz) (resolventSymbol_uniformContinuous hz),
    BorelPVM.integralBoundedB_eq_offDiagOpB]

open BoundedTransformLift in
theorem lensR_resolventAtI_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    resolventAtI T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹)
          (resolventSymbol_uniformContinuous (z := Complex.I) (by simp)).continuous.measurable
          (resolventSymbol_norm_le (z := Complex.I) (by simp)) :=
  lensR_resolvent_eq_offDiagOpB T hsa _ (representsBW_lift T hsa) Complex.I (by simp) _

/-! ### symbol bookkeeping for the Gram operator -/

open BoundedTransformLift in
theorem lensR_hc1 : Continuous (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹) :=
  (resolventSymbol_uniformContinuous (z := Complex.I) (by simp)).continuous

open BoundedTransformLift in
theorem lensR_hb1 : ∀ t : ℝ, ‖((t : ℂ) - Complex.I)⁻¹‖ ≤ 1 := by
  intro t
  have h := resolventSymbol_norm_le (z := Complex.I) (by simp) t
  simpa using h

theorem lensR_hmp :
    Measurable (fun t : ℝ => (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)) :=
  (Complex.continuous_ofReal.comp (lensR_hc1.norm.pow 2)).measurable

theorem lensR_hbp :
    ∀ t : ℝ, ‖(((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)‖ ≤ 1 := by
  intro t
  rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_one₀ (norm_nonneg _) (lensR_hb1 t)

open BoundedTransformLift in
/-- **gramResolvent by the offDiagOpB algebra**: `star R(i) * R(i)` is
`offDiagOpB (‖(t − i)⁻¹‖²)` through `offDiagOpB_adjoint_comp_self`. -/
theorem lensR_gramResolvent_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    gramResolvent T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)) lensR_hmp lensR_hbp := by
  unfold gramResolvent
  rw [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.mul_def,
    lensR_resolventAtI_eq_offDiagOpB T hsa]
  exact BorelPVM.offDiagOpB_adjoint_comp_self _ _ _ _ lensR_hmp lensR_hbp

/-- The symbol is `(1 + t²)⁻¹`, as the finding says. -/
theorem lensR_gram_symbol :
    (fun t : ℝ => (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ))
      = fun t : ℝ => (1 + (t : ℂ) ^ 2)⁻¹ := by
  funext t
  rw [norm_inv, inv_pow, Complex.sq_norm, Complex.normSq_apply]
  simp only [Complex.sub_re, Complex.ofReal_re, Complex.I_re, sub_zero,
    Complex.sub_im, Complex.ofReal_im, Complex.I_im, zero_sub, mul_neg, neg_neg, mul_one]
  push_cast
  ring_nf

theorem lensR_hmp' : Measurable (fun t : ℝ => (1 + (t : ℂ) ^ 2)⁻¹) := by
  rw [← lensR_gram_symbol]; exact lensR_hmp

theorem lensR_hbp' : ∀ t : ℝ, ‖(1 + (t : ℂ) ^ 2)⁻¹‖ ≤ 1 := by
  intro t
  have h := lensR_hbp t
  have e := congrFun lensR_gram_symbol t
  simp only at e
  rwa [e] at h

open BoundedTransformLift in
theorem lensR_gramResolvent_eq_offDiagOpB' (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    gramResolvent T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => (1 + (t : ℂ) ^ 2)⁻¹) lensR_hmp' lensR_hbp' := by
  rw [lensR_gramResolvent_eq_offDiagOpB T hsa]
  exact BorelPVM.offDiagOpB_congr _ lensR_gram_symbol _ _ _ _

/-! ### T ∘ S = R(i) − i·S by `offDiagOpB_const_smul` + `offDiagOpB_sub` -/

theorem lensR_hms2 :
    Measurable (fun t : ℝ => Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)) := by
  have h := lensR_hmp.const_mul Complex.I
  simpa only [smul_eq_mul] using h

theorem lensR_hbs2 :
    ∀ t : ℝ, ‖Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)‖ ≤ 1 := by
  intro t
  rw [norm_smul, Complex.norm_I, one_mul]
  exact lensR_hbp t

theorem lensR_hms :
    Measurable (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹
      - Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)) :=
  lensR_hc1.measurable.sub lensR_hms2

theorem lensR_hbs :
    ∀ t : ℝ, ‖((t : ℂ) - Complex.I)⁻¹
      - Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)‖ ≤ 2 := by
  intro t
  calc ‖((t : ℂ) - Complex.I)⁻¹ - Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)‖
      ≤ ‖((t : ℂ) - Complex.I)⁻¹‖
        + ‖Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)‖ := norm_sub_le _ _
    _ ≤ 1 + 1 := add_le_add (lensR_hb1 t) (lensR_hbs2 t)
    _ = 2 := by norm_num

open BoundedTransformLift in
theorem lensR_T_comp_gramResolvent_clm_eq_offDiagOpB (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    T_comp_gramResolvent_clm T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹
            - Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ))
          lensR_hms lensR_hbs := by
  unfold T_comp_gramResolvent_clm
  rw [lensR_resolventAtI_eq_offDiagOpB T hsa, lensR_gramResolvent_eq_offDiagOpB T hsa,
    ← BorelPVM.offDiagOpB_const_smul _ Complex.I _ lensR_hmp lensR_hbp lensR_hms2 lensR_hbs2,
    ← BorelPVM.offDiagOpB_sub _ _ _ _ _ _ _ lensR_hms lensR_hbs]

#print axioms lensR_gramResolvent_eq_offDiagOpB
#print axioms lensR_gramResolvent_eq_offDiagOpB'
#print axioms lensR_T_comp_gramResolvent_clm_eq_offDiagOpB

end PhysProof
