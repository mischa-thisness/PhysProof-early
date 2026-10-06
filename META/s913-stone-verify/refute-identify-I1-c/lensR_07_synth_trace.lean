import PhysProof.Analysis.UnboundedOperator.StonesTheorem
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
set_option trace.Meta.synthInstance true in
#synth ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint
example : ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint := IsSelfAdjoint.instContinuousFunctionalCalculus
