import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
/-! M6: BoundedTransformLift.boundedTransformClm_eq_offDiagOpB — verbatim _m + symbol mutants with
the ORIGINAL proof. Expected: _m compiles (kernel three); mutants error INSIDE their declarations. -/
namespace PhysProof
namespace BoundedTransformLift
open MeasureTheory
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open RMKSpectral BoundedSelfAdjoint in
theorem boundedTransformClm_eq_offDiagOpB_m (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    boundedTransformClm T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) boundedTransformSymbol_measurable
          norm_boundedTransformSymbol_le_one := by
  have h1 : boundedTransformClm T hsa = ((boundedTransform T hsa).cfcApply ⇑unitClip).toClm := by
    show (boundedTransform T hsa).toClm = _
    rw [← cfcApply_id (boundedTransform T hsa)]
    exact cfcApply_congr (boundedTransform T hsa)
      (fun t ht => (unitClip_apply_of_abs_le_one
        (abs_le_one_of_mem_spectrum_boundedTransform hsa ht)).symm)
  rw [h1, BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM (boundedTransform T hsa) unitClip
    norm_unitClip_le_one]
  exact BorelPVM.eq_offDiagOpB_of_inner _ _ _ _ _
    (BorelPVM.inner_eq_offDiagIntegralB_of_diag _ _ _ (inner_offDiagOpB_unitClip T hsa))
#print axioms boundedTransformClm_eq_offDiagOpB_m

/-- negated squash symbol -/
theorem negSymbol_measurable : Measurable (fun t : ℝ => -((invBoundedTransformFun t : ℝ) : ℂ)) :=
  boundedTransformSymbol_measurable.neg
theorem norm_negSymbol_le_one (t : ℝ) : ‖-((invBoundedTransformFun t : ℝ) : ℂ)‖ ≤ 1 := by
  rw [norm_neg]; exact norm_boundedTransformSymbol_le_one t
/-- rescaled squash symbol ψ(2t) -/
theorem twoSymbol_measurable :
    Measurable (fun t : ℝ => ((invBoundedTransformFun (2 * t) : ℝ) : ℂ)) :=
  boundedTransformSymbol_measurable.comp (measurable_const.mul measurable_id)
theorem norm_twoSymbol_le_one (t : ℝ) : ‖((invBoundedTransformFun (2 * t) : ℝ) : ℂ)‖ ≤ 1 :=
  norm_boundedTransformSymbol_le_one (2 * t)

open RMKSpectral BoundedSelfAdjoint in
/-- M6a: symbol ψ → -ψ -/
theorem m6a_dies (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    boundedTransformClm T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => -((invBoundedTransformFun t : ℝ) : ℂ)) negSymbol_measurable
          norm_negSymbol_le_one := by
  have h1 : boundedTransformClm T hsa = ((boundedTransform T hsa).cfcApply ⇑unitClip).toClm := by
    show (boundedTransform T hsa).toClm = _
    rw [← cfcApply_id (boundedTransform T hsa)]
    exact cfcApply_congr (boundedTransform T hsa)
      (fun t ht => (unitClip_apply_of_abs_le_one
        (abs_le_one_of_mem_spectrum_boundedTransform hsa ht)).symm)
  rw [h1, BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM (boundedTransform T hsa) unitClip
    norm_unitClip_le_one]
  exact BorelPVM.eq_offDiagOpB_of_inner _ _ _ _ _
    (BorelPVM.inner_eq_offDiagIntegralB_of_diag _ _ _ (inner_offDiagOpB_unitClip T hsa))

open RMKSpectral BoundedSelfAdjoint in
/-- M6b: symbol ψ(t) → ψ(2t) -/
theorem m6b_dies (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    boundedTransformClm T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => ((invBoundedTransformFun (2 * t) : ℝ) : ℂ)) twoSymbol_measurable
          norm_twoSymbol_le_one := by
  have h1 : boundedTransformClm T hsa = ((boundedTransform T hsa).cfcApply ⇑unitClip).toClm := by
    show (boundedTransform T hsa).toClm = _
    rw [← cfcApply_id (boundedTransform T hsa)]
    exact cfcApply_congr (boundedTransform T hsa)
      (fun t ht => (unitClip_apply_of_abs_le_one
        (abs_le_one_of_mem_spectrum_boundedTransform hsa ht)).symm)
  rw [h1, BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM (boundedTransform T hsa) unitClip
    norm_unitClip_le_one]
  exact BorelPVM.eq_offDiagOpB_of_inner _ _ _ _ _
    (BorelPVM.inner_eq_offDiagIntegralB_of_diag _ _ _ (inner_offDiagOpB_unitClip T hsa))

end BoundedTransformLift
end PhysProof
