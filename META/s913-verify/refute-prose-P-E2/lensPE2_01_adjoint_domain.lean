import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Refutation attempt for P-E2. Question: is the "genuine further theorem" named in the
SpectralMeasure.lean:4076-4079 caveat — the adjoint's domain is no larger than the
operator's — actually proved in the leaf, for THE operator `pvmUnbOp_symmetric` is about
(domain `pvmUnbDomain E f`, action `pvmUnbOp E f hf`)? -/

open PhysProof

namespace PE2

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The caveat's missing half, stated directly on the all-sets objects of `SpectralMeasure.lean`:
if `y` is in the adjoint domain of the truncation calculus, then `y ∈ pvmUnbDomain E f`. -/
theorem adjoint_domain_le_domain (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) {y : H}
    (hy : y ∈ (ProjectionValuedMeasure.pvmUnbOperator E f hf).adjointDomain) :
    y ∈ ProjectionValuedMeasure.pvmUnbDomain E f := by
  have hsa := ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint E f hf hreal
  have hD := hsa.1
  -- domain of pvmUnbOperator is pvmUnbDomain by definition
  have : y ∈ ((ProjectionValuedMeasure.pvmUnbOperator E f hf).domain : Set H) := by
    rw [hD]; exact hy
  exact this

/-- And the Borel-grade original, exactly as the finding cites it. -/
theorem adjoint_domain_le_domain_B (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) {y z : H}
    (hz : ∀ x : H, x ∈ BorelPVM.unbDomainB E f →
      @inner ℂ H _ y (BorelPVM.unbOpB E f hf x) = @inner ℂ H _ z x) :
    y ∈ BorelPVM.unbDomainB E f :=
  BorelPVM.mem_unbDomainB_of_adjoint E f hf hreal hz

end PE2

#print axioms PhysProof.BorelPVM.mem_unbDomainB_of_adjoint
#print axioms PhysProof.BorelPVM.unbOperatorB_isSelfAdjoint
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbOp_symmetric
#print axioms PE2.adjoint_domain_le_domain
#print axioms PE2.adjoint_domain_le_domain_B
