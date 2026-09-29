import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! P-E7 probe 2: (a) the axiom's `¬ Subsingleton H` gate is the leaf's `[Nontrivial H]`;
(b) the forward-direction pieces the docstring calls "sorry'd" are sorry-free;
(c) at the axiom's own gate, the leaf's spectral theorem is available. -/

open PhysProof BorelPVM

-- (a) gate match, both directions
example {H : Type*} (h : ¬ Subsingleton H) : Nontrivial H := not_subsingleton_iff_nontrivial.mp h
example {H : Type*} [Nontrivial H] : ¬ Subsingleton H := not_subsingleton_iff_nontrivial.mpr inferInstance

-- (c) under the axiom's gate, every self-adjoint T is ∫ λ dE for a unique Borel PVM E
theorem e7_spectral_at_axiom_gate {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (hH : ¬ Subsingleton H) (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    ∃! E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧
      T = unbOperatorB E idℂ idℂ_measurable := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp hH
  exact spectral_theoremB_operator T hsa

#print axioms e7_spectral_at_axiom_gate

-- (b) the docstring's "sorry'd dominated-convergence step"
#print axioms spectralGenerator_extends_borel
#print axioms spectralGenerator_extends_borel_unconditional
#print axioms stones_theorem_forward_borel
#print axioms stones_theorem_forward_borel_unconditional
-- bounded Borel-grade pieces the suggested fix names for the Stone port
#check @offDiagOpB_mul
#check @offDiagOpB_adjoint
#print axioms offDiagOpB_mul
#print axioms offDiagOpB_adjoint
