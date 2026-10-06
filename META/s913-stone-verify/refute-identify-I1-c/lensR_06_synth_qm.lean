import PhysProof.Physics.Quantum.HilbertSpaceQM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
#synth ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint
