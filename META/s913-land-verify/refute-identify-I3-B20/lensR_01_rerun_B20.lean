/-
lensX_04_B20_boundedTransform.lean — identify lens, s913-land-verify, I3 residual B20:
`boundedTransformClm T hsa` (PVMBridge.lean:1668) vs
`offDiagOpB (spectralBorelPVMUnbounded T hsa) ψ`, ψ(λ) = λ/√(1+λ²) = `invBoundedTransformFun`.
Route: B = cfc(clip)(B) (spectrum ⊆ [−1,1]) = offDiagOpB E_B clip (landed §11, CFC-01), and
offDiagOpB E_B clip = offDiagOpB (φ_* E_B) ψ by the diagonal + change of variables
(`integral_scalarPVMMeasureB_lift`) + ψ∘φ = id off the μ_B-null junk set {1 ≤ |s|}.
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I3-B20/lensR_01_rerun_B20.lean
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

namespace PhysProof

open MeasureTheory BoundedTransformLift RMKSpectral BoundedSelfAdjoint

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The clip `s ↦ max (−1) (min 1 s)`: continuous, bounded by 1, the identity on `[−1,1]`. -/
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

/-- The diagonal identity behind B20: `⟪v, (∫ clip dE_B) v⟫ = ∫ ψ dμ^{φ_*E_B}_v`. -/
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

/-- **B20 as an operator equality**: the bounded transform IS the Borel calculus of THE
spectral measure of `T` at the squash symbol `ψ(λ) = λ/√(1+λ²)`. -/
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

/-- The `BoundedSelfAdjoint` packaging (`boundedTransform`, PVMBridge.lean:2019) rides along. -/
theorem lensX_boundedTransform_toClm_eq_offDiagOpB (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    (boundedTransform T hsa).toClm
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) lensX_ψ_measurable lensX_ψ_bdd :=
  lensX_boundedTransformClm_eq_offDiagOpB T hsa

#print axioms lensX_diag
#print axioms lensX_boundedTransformClm_eq_offDiagOpB
#print axioms lensX_boundedTransform_toClm_eq_offDiagOpB

end PhysProof
