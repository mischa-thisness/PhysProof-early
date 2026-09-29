import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! `spectralUnitaryOp E t` (StonesTheorem) is a spelling of `∫ e^{iλt} dE` through
`integralBoundedContinuous`. Chain to the Borel calculus. -/

open MeasureTheory PhysProof PhysProof.ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}

#check @spectralUnitaryOp

theorem spectralUnitaryOp_eq_pvmBorelOp (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryOp E t
      = pvmBorelOp E.pvm (expFun t) (expFun_measurable t) (expFun_bdd t).choose_spec := by
  unfold spectralUnitaryOp
  rw [pvmBorelOp_eq_integralBoundedContinuous E.pvm (expFun t)
    (le_trans (norm_nonneg _) ((expFun_bdd t).choose_spec 0)) (expFun_bdd t).choose_spec
    (expFun_continuous t) (expFun_bdd t)]

theorem spectralUnitaryOp_eq_offDiagOpB (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryOp E t
      = BorelPVM.offDiagOpB E.pvm.toBorelPVM (expFun t) (expFun_measurable t)
          (expFun_bdd t).choose_spec := by
  rw [spectralUnitaryOp_eq_pvmBorelOp, pvmBorelOp_eq_offDiagOpB]

#print axioms spectralUnitaryOp_eq_pvmBorelOp
#print axioms spectralUnitaryOp_eq_offDiagOpB
