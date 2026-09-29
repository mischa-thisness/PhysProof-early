import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-!
P-E9 refutation probe. Question: is the unbounded Borel functional calculus that the
StonesTheorem.lean prose calls "the Mathlib gap" in fact in-house, pure kernel, on the
same operator type the Stone axiom quantifies over?
-/

namespace PhysProof
open BorelPVM

section
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

#check @BorelPVM.unbOperatorB
#check @BorelPVM.inner_unbOpB
#check @BorelPVM.unbOperatorB_isSelfAdjoint
#check @BorelPVM.spectral_theoremB_operator
#check @BorelPVM.spectral_correspondenceB
#check @stones_theorem_bijection_nontrivial_axiom

/-- The subtype `spectral_correspondenceB` is bijective onto is literally the subtype
the Stone axiom's `Φ` has as its domain. -/
example : ({T : UnboundedOperator H // T.IsSelfAdjoint}) =
    ({A : UnboundedOperator H // A.IsSelfAdjoint}) := rfl

/-- The Stone axiom's nontriviality gate implies the `[Nontrivial H]` the
correspondence needs, so the calculus is available on exactly the axiom's regime. -/
example (hH : ¬ Subsingleton H) : Nontrivial H := not_subsingleton_iff_nontrivial.mp hH

/-- Under the axiom's own gate, the operator-form spectral theorem is available. -/
example (hH : ¬ Subsingleton H) (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    ∃! E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧
      T = unbOperatorB E idℂ idℂ_measurable :=
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp hH
  spectral_theoremB_operator T hsa

end
end PhysProof

#print axioms PhysProof.BorelPVM.unbOperatorB
#print axioms PhysProof.BorelPVM.inner_unbOpB
#print axioms PhysProof.BorelPVM.unbOperatorB_isSelfAdjoint
#print axioms PhysProof.BorelPVM.spectral_theoremB_operator
#print axioms PhysProof.BorelPVM.spectral_correspondenceB
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
