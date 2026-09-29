import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Three spellings of the hard truncation symbol: `symTrunc` (SpectralMeasure, live),
`truncFun` (PVMIntegration, legacy), `tfc` (SpectralTheorem, legacy). Are they identified? -/

open PhysProof

#check @PhysProof.ProjectionValuedMeasure.symTrunc
#check @PhysProof.ProjectionValuedMeasure.truncFun
#check @PhysProof.tfc

theorem tfc_eq_symTrunc : @tfc = @ProjectionValuedMeasure.symTrunc := rfl
theorem truncFun_eq_symTrunc : @ProjectionValuedMeasure.truncFun = @ProjectionValuedMeasure.symTrunc := rfl

#print axioms tfc_eq_symTrunc
#print axioms truncFun_eq_symTrunc
