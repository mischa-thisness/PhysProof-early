import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
#synth ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint
#synth ContinuousFunctionalCalculus ℂ (H →L[ℂ] H) IsStarNormal
#synth CStarRing (H →L[ℂ] H)
#synth NormedAlgebra ℂ (H →L[ℂ] H)
#synth StarModule ℂ (H →L[ℂ] H)
#synth CompleteSpace (H →L[ℂ] H)
