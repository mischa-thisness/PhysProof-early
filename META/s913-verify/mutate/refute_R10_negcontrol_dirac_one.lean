import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- m10's mutated statement (negative control retargeted at `dirac 1`) is FALSE:
it is refuted by the landed positive instance. -/
theorem m10_mutant_false :
    ¬ (UnboundedOperator.idOp (H := H) ≠ unbOperatorB (dirac 1) idℂ idℂ_measurable) :=
  fun h => h idOp_eq_unbOperatorB_dirac_one

#print axioms m10_mutant_false
