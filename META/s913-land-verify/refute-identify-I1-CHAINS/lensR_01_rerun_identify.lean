/-
lensX_01_landed_ids.lean — identify lens, s913-land-verify.
I1: kernel-check that every identification the landing claims EXISTS at HEAD with the
stated shape, and close the two rows the table still lists as "chain" (A6, B16) plus the
Borel half of B12 in one line each from landed theorems.
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I1-CHAINS/lensR_01_rerun_identify.lean
-/
import PhysProof.Targets.ItFromBitBridge
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum

open PhysProof

-- A7 (was MISSING)
#check @PhysProof.diagGapOperator_eq_unbOperatorB
-- A8 (was MISSING), both grades
#check @PhysProof.BorelPVM.unbOperatorB_eq_ofContinuousLinearMap
#check @PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_ofContinuousLinearMap
-- B3 (was MISSING)
#check @PhysProof.BorelPVM.offDiagOpB_simpleSymbol
#check @PhysProof.BorelPVM.stepApprox_eq_offDiagOpB
-- B12 (was chain): all-sets half landed
#check @PhysProof.spectralUnitaryOp_eq_pvmBorelOp
-- B13 (was chain)
#check @PhysProof.diagOnBasis_eq_offDiagOpB
-- B15 (was MISSING)
#check @PhysProof.BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM
-- C (was rfl-only)
#check @PhysProof.tfc_eq_symTrunc
#check @PhysProof.truncFun_eq_symTrunc
-- §8 export + the retired axiom
#check @PhysProof.eq_unbOperatorB_of_spectralMeasure
#check @PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum

#print axioms PhysProof.diagGapOperator_eq_unbOperatorB
#print axioms PhysProof.BorelPVM.unbOperatorB_eq_ofContinuousLinearMap
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_ofContinuousLinearMap
#print axioms PhysProof.BorelPVM.offDiagOpB_simpleSymbol
#print axioms PhysProof.BorelPVM.stepApprox_eq_offDiagOpB
#print axioms PhysProof.spectralUnitaryOp_eq_pvmBorelOp
#print axioms PhysProof.diagOnBasis_eq_offDiagOpB
#print axioms PhysProof.BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM
#print axioms PhysProof.tfc_eq_symTrunc
#print axioms PhysProof.truncFun_eq_symTrunc
#print axioms PhysProof.eq_unbOperatorB_of_spectralMeasure
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- B12, Borel half (the StonesTheorem docstring says it "follows by
`pvmBorelOp_eq_offDiagOpB`"): one rewrite. -/
theorem lensX_spectralUnitaryOp_eq_offDiagOpB {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}
    (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryOp E t
      = BorelPVM.offDiagOpB E.pvm.toBorelPVM (expFun t) (expFun_measurable t)
          (expFun_bdd t).choose_spec := by
  rw [spectralUnitaryOp_eq_pvmBorelOp, ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOpB]

/-- A6 (still "chain" in the table): the closure of the core diagonal operator is the Borel
calculus, by `closure_diagOp_eq_diagOpMax` + `diagOpMax_eq_unbOperatorB`. -/
theorem lensX_closure_diagOp_eq_unbOperatorB (lam : ℕ → ℝ) :
    (UnboundedOperator.diagOp lam).closure
      = BorelPVM.unbOperatorB (UnboundedOperator.diagPVM UnboundedOperator.stdHilbertBasis lam).toBorelPVM
          idℂ idℂ_measurable := by
  rw [UnboundedOperator.closure_diagOp_eq_diagOpMax, diagOpMax_eq_unbOperatorB]

#print axioms lensX_spectralUnitaryOp_eq_offDiagOpB
#print axioms lensX_closure_diagOp_eq_unbOperatorB

end PhysProof
