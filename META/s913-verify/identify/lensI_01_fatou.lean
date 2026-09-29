import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! Task 4: the two Fatou lemmas (new module vs StonesTheorem) imply each other. -/

open MeasureTheory PhysProof PhysProof.ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

#check @PhysProof.integrable_sq_of_bddAbove_clampIntegrals
#check @PhysProof.ProjectionValuedMeasure.integrable_sq_of_mem_clampDomain

/-- New (BorelGradeUnbounded) ⇒ Stones. -/
theorem fatou_new_implies_stones (E : ProjectionValuedMeasure H) (x : H)
    (hx : BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))) :
    Integrable (fun s : ℝ => s ^ 2) (BorelPVM.scalarPVMMeasureB E.toBorelPVM x) := by
  rw [← scalarPVMMeasure_eq_toBorelPVM]
  exact integrable_sq_of_mem_clampDomain E hx

/-- Stones ⇒ New (BorelGradeUnbounded). -/
theorem fatou_stones_implies_new (E : ProjectionValuedMeasure H) {x : H}
    (hx : x ∈ clampDomain E) :
    Integrable (fun t : ℝ => t ^ 2) (scalarPVMMeasure E x) := by
  rw [scalarPVMMeasure_eq_toBorelPVM]
  exact PhysProof.integrable_sq_of_bddAbove_clampIntegrals E x hx

/-- The two statements are literally equivalent after rewriting the measure. -/
theorem fatou_iff (E : ProjectionValuedMeasure H) (x : H) :
    (x ∈ clampDomain E → Integrable (fun t : ℝ => t ^ 2) (scalarPVMMeasure E x)) ↔
    (BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖)) →
      Integrable (fun s : ℝ => s ^ 2) (BorelPVM.scalarPVMMeasureB E.toBorelPVM x)) := by
  rw [scalarPVMMeasure_eq_toBorelPVM]
  exact Iff.rfl

#print axioms fatou_new_implies_stones
#print axioms fatou_stones_implies_new
#print axioms fatou_iff
