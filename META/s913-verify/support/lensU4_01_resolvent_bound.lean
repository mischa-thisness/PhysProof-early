import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Unit 4 probe 01: the resolvent bound and the measure ↔ projection-zero helpers.
Pure kernel expected. -/

open MeasureTheory Filter

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace UnboundedOperator

/-- **The resolvent bound**: a point of the resolvent set gives `‖x‖ ≤ C ‖(T − z) x‖` on
the domain, with `C = ‖R‖` the norm of the bounded inverse. -/
theorem norm_le_of_mem_resolventSet (T : UnboundedOperator H) (z : ℂ)
    (hz : z ∈ T.resolventSet) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, ‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ := by
  obtain ⟨hbij, R, hR⟩ := hz
  refine ⟨‖R‖, norm_nonneg _, fun x => ?_⟩
  obtain ⟨x', hx'1, hx'2⟩ := hR (T.shiftByScalar z x)
  have hxx : x' = x := hbij.1 hx'1
  rw [hxx] at hx'2
  rw [← hx'2]
  exact R.le_opNorm _

end UnboundedOperator

namespace BorelPVM

/-- A zero spectral projection gives a zero scalar spectral measure of the set. -/
theorem scalarPVMMeasureB_eq_zero_of_proj_zero (E : BorelPVM H) {S : Set ℝ}
    (hS : MeasurableSet S) (h : E.proj S hS = OrthogonalProjection.zero) (x : H) :
    scalarPVMMeasureB E x S = 0 := by
  rw [scalarPVMMeasureB_apply E x S hS, h]
  simp [OrthogonalProjection.zero]

/-- Conversely, if every scalar spectral measure vanishes on `S`, the projection is zero. -/
theorem proj_eq_zero_of_forall_measure_zero (E : BorelPVM H) {S : Set ℝ}
    (hS : MeasurableSet S) (h : ∀ x : H, scalarPVMMeasureB E x S = 0) :
    E.proj S hS = OrthogonalProjection.zero := by
  have hclm : (E.proj S hS).toClm = 0 := by
    ext x
    have hx := h x
    rw [scalarPVMMeasureB_apply E x S hS] at hx
    have h0 : ‖(E.proj S hS).toClm x‖ * ‖(E.proj S hS).toClm x‖ ≤ 0 := by
      have := ENNReal.ofReal_eq_zero.mp hx
      exact this
    have hn : ‖(E.proj S hS).toClm x‖ = 0 := by
      nlinarith [norm_nonneg ((E.proj S hS).toClm x)]
    simpa using hn
  cases h_eq : E.proj S hS
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [h_eq] at hclm
  exact hclm

/-- A projection is zero iff it kills every vector. -/
theorem proj_eq_zero_of_forall_apply (E : BorelPVM H) {S : Set ℝ}
    (hS : MeasurableSet S) (h : ∀ x : H, (E.proj S hS).toClm x = 0) :
    E.proj S hS = OrthogonalProjection.zero := by
  refine proj_eq_zero_of_forall_measure_zero E hS (fun x => ?_)
  rw [scalarPVMMeasureB_apply E x S hS, h x]
  simp

end BorelPVM

end PhysProof

#print axioms PhysProof.UnboundedOperator.norm_le_of_mem_resolventSet
#print axioms PhysProof.BorelPVM.scalarPVMMeasureB_eq_zero_of_proj_zero
#print axioms PhysProof.BorelPVM.proj_eq_zero_of_forall_measure_zero
#print axioms PhysProof.BorelPVM.proj_eq_zero_of_forall_apply
