import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Missing-link candidates in the diagonal family.
1. `diagGapOperator b lam M hM` (DiagonalMassGap, the HasMassGap witness operator, an
   `UnboundedOperator H` built from a Hilbert basis + bounded real symbol) vs the Borel
   calculus `unbOperatorB (diagPVM b lam).toBorelPVM idℂ`.
2. `diagOnBasis b (f ∘ lam)` (bounded) vs `offDiagOpB (diagPVM b lam).toBorelPVM f`.
3. `closure (diagOp lam)` vs `unbOperatorB (diagPVM stdHilbertBasis lam).toBorelPVM idℂ`. -/

open MeasureTheory PhysProof PhysProof.ProjectionValuedMeasure PhysProof.UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {ι : Type*} [Nonempty ι]

#check @diagGapOperator_representsC_raw
#check @diagPVM

/-- 1. The HasMassGap witness operator IS the Borel calculus of its diagonal PVM. -/
theorem diagGapOperator_eq_unbOperatorB (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) :
    diagGapOperator b lam M hM
      = BorelPVM.unbOperatorB (diagPVM b lam).toBorelPVM idℂ idℂ_measurable :=
  (eq_of_pvmRepresentsBorel _ _
    ((pvmRepresentsC_iff_pvmRepresentsBorel _ _).mp
      (diagGapOperator_representsC_raw b lam M hM))).trans
    (pvmUnbOperator_eq_unbOperatorB _ _ _)

/-- 2. The bounded diagonal operator with symbol `f ∘ lam` IS `offDiagOpB` of the diagonal
PVM at `f`, for continuous bounded `f`. -/
theorem diagOnBasis_eq_offDiagOpB (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) (f : ℝ → ℂ)
    (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (hfc : Continuous f) :
    diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i))
      = BorelPVM.offDiagOpB (diagPVM b lam).toBorelPVM f hfc.measurable hf := by
  rw [← integralBoundedContinuous_diagPVM b lam f C hf hfc,
    ← pvmBorelOp_eq_integralBoundedContinuous (diagPVM b lam) f hC hf hfc ⟨C, hf⟩,
    pvmBorelOp_eq_offDiagOpB]

#print axioms diagGapOperator_eq_unbOperatorB
#print axioms diagOnBasis_eq_offDiagOpB
