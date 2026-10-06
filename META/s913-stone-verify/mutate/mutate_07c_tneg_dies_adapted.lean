import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! M7 kill quality: adapt the `show` line to the mutant so the death is located at the actual
mathematical step (the rewrite chain closes e^{itλ} against e^{itλ}, not e^{-itλ}). -/
namespace PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}

theorem m7a_dies_adapted (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryGroup E t = BorelPVM.stoneUnitaryB E.pvm.toBorelPVM (-t) := by
  apply UnitaryOp.ext'
  show spectralUnitaryOp E t = BorelPVM.stoneOpB E.pvm.toBorelPVM (-t)
  rw [spectralUnitaryOp_eq_offDiagOpB,
    BorelPVM.stoneOpB_eq_offDiagOpB E.pvm.toBorelPVM (-t) (expFun_measurable (-t))
      (expFun_bdd (-t)).choose_spec]
end PhysProof
