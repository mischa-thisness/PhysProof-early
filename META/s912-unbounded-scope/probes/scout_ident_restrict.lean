import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus

/-! s912 scout probe: is the Borel-grade bounded calculus of a RESTRICTED all-sets PVM
the all-sets calculus?  (identification, not construction) -/

open PhysProof

namespace PhysProof.ScoutProbe

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem scalarPVMMeasureB_toBorelPVM (E : ProjectionValuedMeasure H) (x : H) :
    BorelPVM.scalarPVMMeasureB E.toBorelPVM x = ProjectionValuedMeasure.scalarPVMMeasure E x := by
  ext S hS
  rw [BorelPVM.scalarPVMMeasureB_apply _ x S hS,
    ProjectionValuedMeasure.scalarPVMMeasure_apply E x S hS]
  rfl

theorem offDiagIntegralB_toBorelPVM (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x y : H) :
    BorelPVM.offDiagIntegralB E.toBorelPVM f x y = ProjectionValuedMeasure.offDiagIntegral E f x y := by
  unfold BorelPVM.offDiagIntegralB ProjectionValuedMeasure.offDiagIntegral
  simp only [scalarPVMMeasureB_toBorelPVM]

theorem offDiagOpB_toBorelPVM (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ProjectionValuedMeasure.pvmBorelOp E f hf_meas hf_bdd
      = BorelPVM.offDiagOpB E.toBorelPVM f hf_meas hf_bdd :=
  BorelPVM.eq_offDiagOpB_of_inner _ f hf_meas hf_bdd _ fun x y => by
    rw [ProjectionValuedMeasure.inner_pvmBorelOp, offDiagIntegralB_toBorelPVM]

#print axioms offDiagOpB_toBorelPVM

end PhysProof.ScoutProbe
