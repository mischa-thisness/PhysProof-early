/-
lensR_02_vacuity_mutant.lean — refute-identify-I3-B20, s913-land-verify.
(1) Reproduce lensX_04 (B20) verbatim; (2) NON-VACUITY: instantiate it on the whole
`ofContinuousLinearMap f` family and at H = ℂ, T = id; (3) FALSITY CONTROL: the zero-symbol
mutant of B20 is kernel-REFUTED at H = ℂ, T = id, via boundedTransformClm_apply (rfl) and
norm_sq_energy. Run:
cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I3-B20/lensR_02_vacuity_mutant.lean
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

namespace PhysProof

open MeasureTheory BoundedTransformLift RMKSpectral BoundedSelfAdjoint

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- ===== (1) lensX_04 verbatim =====
noncomputable def lensX_clip : C(ℝ, ℝ) := ⟨fun s => max (-1) (min 1 s), by fun_prop⟩

theorem lensX_clip_eq {s : ℝ} (hs : |s| ≤ 1) : lensX_clip s = s := by
  simp only [lensX_clip, ContinuousMap.coe_mk]
  rw [abs_le] at hs
  rw [min_eq_right hs.2, max_eq_right hs.1]

theorem lensX_clip_bdd (s : ℝ) : ‖((lensX_clip s : ℝ) : ℂ)‖ ≤ 1 := by
  simp only [lensX_clip, ContinuousMap.coe_mk, Complex.norm_real, Real.norm_eq_abs]
  rw [abs_le]
  exact ⟨le_max_left _ _, max_le (by norm_num) (min_le_left _ _)⟩

theorem lensX_inv_measurable : Measurable invBoundedTransformFun := by
  unfold invBoundedTransformFun
  fun_prop

theorem lensX_ψ_measurable : Measurable (fun t : ℝ => ((invBoundedTransformFun t : ℝ) : ℂ)) :=
  Complex.continuous_ofReal.measurable.comp lensX_inv_measurable

theorem lensX_ψ_bdd (t : ℝ) : ‖((invBoundedTransformFun t : ℝ) : ℂ)‖ ≤ 1 := by
  rw [Complex.norm_real, Real.norm_eq_abs]
  exact (BorelPVM.abs_boundedTransformSymbol_lt_one t).le

theorem lensX_diag (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] (v : H) :
    @inner ℂ H _ v (BorelPVM.offDiagOpB (spectralBorelPVM (boundedTransform T hsa))
        (fun s => ((lensX_clip s : ℝ) : ℂ))
        (Complex.continuous_ofReal.comp lensX_clip.continuous).measurable lensX_clip_bdd v)
      = ∫ t, ((invBoundedTransformFun t : ℝ) : ℂ)
          ∂(BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) v) := by
  rw [BorelPVM.offDiagOpB_inner, BorelPVM.offDiagIntegralB_self, integral_complex_ofReal,
    integral_complex_ofReal, integral_scalarPVMMeasureB_lift T hsa v lensX_inv_measurable]
  congr 1
  refine integral_congr_ae ?_
  have hae : {t : ℝ | 1 ≤ |t|}ᶜ ∈ ae
      (BorelPVM.scalarPVMMeasureB (spectralBorelPVM (boundedTransform T hsa)) v) :=
    compl_mem_ae_iff.mpr (scalarPVMMeasureB_junk_eq_zero T hsa v)
  filter_upwards [hae] with s hs
  simp only [Set.mem_compl_iff, Set.mem_setOf_eq, not_le] at hs
  rw [inv_fwd_compose_eq_id hs, lensX_clip_eq hs.le]

theorem lensX_boundedTransformClm_eq_offDiagOpB (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    boundedTransformClm T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) lensX_ψ_measurable lensX_ψ_bdd := by
  have h1 : boundedTransformClm T hsa = ((boundedTransform T hsa).cfcApply ⇑lensX_clip).toClm := by
    show (boundedTransform T hsa).toClm = _
    rw [← cfcApply_id (boundedTransform T hsa)]
    exact cfcApply_congr (boundedTransform T hsa)
      (fun t ht => (lensX_clip_eq (abs_le_one_of_mem_spectrum_boundedTransform hsa ht)).symm)
  rw [h1, BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM (boundedTransform T hsa) lensX_clip
    lensX_clip_bdd]
  exact BorelPVM.eq_offDiagOpB_of_inner _ _ _ _ _
    (BorelPVM.inner_eq_offDiagIntegralB_of_diag _ _ _ (lensX_diag T hsa))

-- ===== (2) NON-VACUITY: the hypothesis class is inhabited; B20 specialises =====
/-- Every bounded self-adjoint `f`, viewed as an unbounded operator, is an instance. -/
theorem lensR_instance_bounded [Nontrivial H] (f : H →L[ℂ] H) (hf : _root_.IsSelfAdjoint f) :
    boundedTransformClm (UnboundedOperator.ofContinuousLinearMap f)
        (UnboundedOperator.ofContinuousLinearMap_isSelfAdjoint hf)
      = BorelPVM.offDiagOpB
          (spectralBorelPVMUnbounded (UnboundedOperator.ofContinuousLinearMap f)
            (UnboundedOperator.ofContinuousLinearMap_isSelfAdjoint hf))
          (fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) lensX_ψ_measurable lensX_ψ_bdd :=
  lensX_boundedTransformClm_eq_offDiagOpB _ _

theorem lensR_id_selfAdjoint : (UnboundedOperator.ofContinuousLinearMap (1 : ℂ →L[ℂ] ℂ)).IsSelfAdjoint :=
  UnboundedOperator.ofContinuousLinearMap_isSelfAdjoint (show _root_.IsSelfAdjoint (1 : ℂ →L[ℂ] ℂ) from star_one _)

/-- Concrete point: `H = ℂ`, `T = id`. -/
theorem lensR_instance_id :
    boundedTransformClm _ lensR_id_selfAdjoint
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded _ lensR_id_selfAdjoint)
          (fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) lensX_ψ_measurable lensX_ψ_bdd :=
  lensX_boundedTransformClm_eq_offDiagOpB _ _

-- ===== (3) FALSITY CONTROL: the zero-symbol mutant is FALSE =====
theorem lensR_zero_bdd : ∀ _t : ℝ, ‖(0 : ℂ)‖ ≤ (1 : ℝ) := fun _ => by simp

/-- Mutant of B20 with symbol `ψ ↦ 0`, quantified over all self-adjoint `T` on `ℂ`: REFUTED. -/
theorem lensR_mutant_zero_symbol_refuted :
    ¬ (∀ (T : UnboundedOperator ℂ) (hsa : T.IsSelfAdjoint),
        boundedTransformClm T hsa
          = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa) (fun _ => (0 : ℂ))
              measurable_const lensR_zero_bdd) := by
  intro hM
  have h := hM _ lensR_id_selfAdjoint
  rw [BorelPVM.offDiagOpB_zero] at h
  have h1 : boundedTransformClm _ lensR_id_selfAdjoint (1 : ℂ) = 0 := by
    rw [h]; rfl
  have h2 : gramSqrt _ lensR_id_selfAdjoint (1 : ℂ) = 0 := by
    rw [boundedTransformClm_apply] at h1
    exact h1
  have h3 := norm_sq_energy lensR_id_selfAdjoint (1 : ℂ)
  rw [h1, h2] at h3
  simp at h3

#print axioms lensX_boundedTransformClm_eq_offDiagOpB
#print axioms lensR_instance_bounded
#print axioms lensR_instance_id
#print axioms lensR_mutant_zero_symbol_refuted

end PhysProof
