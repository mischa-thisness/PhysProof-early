import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Refutation attempt for P-E1: is `pvmUnbOperator_isSelfAdjoint` really kernel-checked,
and does closedness of `pvmUnbOperator` follow in-house (the suggested NEW text says
"self-adjoint implies closed")? -/

open PhysProof PhysProof.ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

#check @pvmUnbOperator_isSelfAdjoint
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB
#print axioms PhysProof.BorelPVM.unbOperatorB_isSelfAdjoint
#print axioms PhysProof.pvmRepresentsC_iff_pvmRepresentsBorel

/-- Closedness of the all-sets unbounded calculus for a real symbol, one line from the
landed self-adjointness through the in-house `IsSelfAdjoint.isClosed`. -/
theorem lensPE1_pvmUnbOperator_isClosed (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) :
    (pvmUnbOperator E f hf).IsClosed :=
  (pvmUnbOperator_isSelfAdjoint E f hf hreal).isClosed

#print axioms lensPE1_pvmUnbOperator_isClosed
