import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Missing-link candidate: at a BOUNDED symbol the unbounded calculus, as an
`UnboundedOperator`, IS the bounded calculus lifted by `ofContinuousLinearMap`.
The tree has only the value-level `unbOpB_eq_offDiagOpB` / `pvmUnbOp_eq_pvmBorelOp`. -/

open MeasureTheory PhysProof PhysProof.BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem unbDomainB_eq_top_of_bounded (E : BorelPVM H) {f : ℝ → ℂ} {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) : unbDomainB E f = ⊤ :=
  Submodule.eq_top_iff'.mpr (mem_unbDomainB_of_bounded E hf hb)

/-- B grade: `∫ f dE` (unbounded packaging) = lift of `offDiagOpB E f` for bounded `f`. -/
theorem unbOperatorB_eq_ofContinuousLinearMap (E : BorelPVM H) (f : ℝ → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    unbOperatorB E f hf = UnboundedOperator.ofContinuousLinearMap (offDiagOpB E f hf hb) := by
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, Submodule.mem_top⟩, ?_⟩
    rw [← hxy]
    show (x, offDiagOpB E f hf hb x) = (x, unbOpB E f hf x)
    rw [unbOpB_eq_offDiagOpB E f hf hb x]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_unbDomainB_of_bounded E hf hb x⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E f hf x) = (x, offDiagOpB E f hf hb x)
    rw [unbOpB_eq_offDiagOpB E f hf hb x]

/-- All-sets grade: `pvmUnbOperator E f` = lift of `pvmBorelOp E f` for bounded `f`,
by transfer through the landed §7 bridge. -/
theorem pvmUnbOperator_eq_ofContinuousLinearMap (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    ProjectionValuedMeasure.pvmUnbOperator E f hf
      = UnboundedOperator.ofContinuousLinearMap (ProjectionValuedMeasure.pvmBorelOp E f hf hb) := by
  rw [ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB,
    unbOperatorB_eq_ofContinuousLinearMap _ f hf hb,
    ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOpB]

#print axioms unbOperatorB_eq_ofContinuousLinearMap
#print axioms pvmUnbOperator_eq_ofContinuousLinearMap
