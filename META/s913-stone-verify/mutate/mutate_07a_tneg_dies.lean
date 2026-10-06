import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! M7: spectralUnitaryGroup_eq_stoneUnitaryB — verbatim _m + t ↦ -t / t ↦ 2t mutants with the
ORIGINAL proof. Expected: _m compiles (kernel three); mutants error INSIDE their declarations. -/
namespace PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}

theorem spectralUnitaryGroup_eq_stoneUnitaryB_m (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryGroup E t = BorelPVM.stoneUnitaryB E.pvm.toBorelPVM t := by
  apply UnitaryOp.ext'
  show spectralUnitaryOp E t = BorelPVM.stoneOpB E.pvm.toBorelPVM t
  rw [spectralUnitaryOp_eq_offDiagOpB,
    BorelPVM.stoneOpB_eq_offDiagOpB E.pvm.toBorelPVM t (expFun_measurable t)
      (expFun_bdd t).choose_spec]
#print axioms spectralUnitaryGroup_eq_stoneUnitaryB_m

/-- M7a: t ↦ -t on the Borel side -/
theorem m7a_dies (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryGroup E t = BorelPVM.stoneUnitaryB E.pvm.toBorelPVM (-t) := by
  apply UnitaryOp.ext'
  show spectralUnitaryOp E t = BorelPVM.stoneOpB E.pvm.toBorelPVM t
  rw [spectralUnitaryOp_eq_offDiagOpB,
    BorelPVM.stoneOpB_eq_offDiagOpB E.pvm.toBorelPVM t (expFun_measurable t)
      (expFun_bdd t).choose_spec]

/-- M7b: t ↦ 2t on the Borel side -/
theorem m7b_dies (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryGroup E t = BorelPVM.stoneUnitaryB E.pvm.toBorelPVM (2 * t) := by
  apply UnitaryOp.ext'
  show spectralUnitaryOp E t = BorelPVM.stoneOpB E.pvm.toBorelPVM t
  rw [spectralUnitaryOp_eq_offDiagOpB,
    BorelPVM.stoneOpB_eq_offDiagOpB E.pvm.toBorelPVM t (expFun_measurable t)
      (expFun_bdd t).choose_spec]

end PhysProof
