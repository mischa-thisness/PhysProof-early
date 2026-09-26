import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus

/-! s912 scout: the GRADE BRIDGE -- is the all-sets unbounded calculus the B-grade one of the
restriction? (Two spellings across grades.) If yes, every B-grade theorem (e.g. the
self-adjointness closed in UnbB_selfAdjoint.lean) transfers to `pvmUnbOperator`. -/

open MeasureTheory Filter

namespace PhysProof
namespace ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem scalarPVMMeasure_eq_toBorelPVM (E : ProjectionValuedMeasure H) (x : H) :
    scalarPVMMeasure E x = BorelPVM.scalarPVMMeasureB E.toBorelPVM x := by
  refine Measure.ext (fun S hS => ?_)
  rw [scalarPVMMeasure_apply E x S hS, BorelPVM.scalarPVMMeasureB_apply _ x S hS]
  rfl

theorem offDiagIntegral_eq_toBorelPVM (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegral E f x y = BorelPVM.offDiagIntegralB E.toBorelPVM f x y := by
  simp only [offDiagIntegral, BorelPVM.offDiagIntegralB, scalarPVMMeasure_eq_toBorelPVM]

/-- The all-sets bounded calculus IS the B-grade calculus of the restriction. -/
theorem pvmBorelOp_eq_offDiagOpB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    pvmBorelOp E f hm hb = BorelPVM.offDiagOpB E.toBorelPVM f hm hb :=
  BorelPVM.eq_offDiagOpB_of_inner _ f hm hb _ (fun x y => by
    rw [inner_pvmBorelOp, offDiagIntegral_eq_toBorelPVM])

theorem pvmUnbDomain_eq_toBorelPVM (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) :
    (pvmUnbDomain E f : Set H) = {x | Integrable (fun t => ‖f t‖ ^ 2)
      (BorelPVM.scalarPVMMeasureB E.toBorelPVM x)} := by
  ext x
  show Integrable _ (scalarPVMMeasure E x) ↔ _
  rw [scalarPVMMeasure_eq_toBorelPVM]
  rfl

/-- The all-sets unbounded calculus agrees pointwise with the limit of the B-grade
truncations of the restriction (same sequence, term by term). -/
theorem pvmUnbOp_eq_limUnder_offDiagOpB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H) :
    pvmUnbOp E f hf x = limUnder atTop (fun n : ℕ => (BorelPVM.offDiagOpB E.toBorelPVM
      (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x) := by
  unfold pvmUnbOp
  simp only [pvmBorelOp_eq_offDiagOpB]

end ProjectionValuedMeasure
end PhysProof

#print axioms PhysProof.ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOpB
#print axioms PhysProof.ProjectionValuedMeasure.pvmUnbOp_eq_limUnder_offDiagOpB
