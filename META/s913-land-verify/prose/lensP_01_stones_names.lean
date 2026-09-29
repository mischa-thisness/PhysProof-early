import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

-- P3: every declaration the rewritten Stone docstring / s336 postmortem cites, fully qualified.
#check @PhysProof.stones_theorem_forward_borel_unconditional
#check @PhysProof.spectral_stone_quot_conv
#check @PhysProof.stone_quotient_tendsto
#check @PhysProof.spectralGenerator_extends_borel_unconditional
#check @PhysProof.StronglyContUnitaryGroup.generator_domain_invariant
#check @PhysProof.StronglyContUnitaryGroup.generator_commutes_value
#check @PhysProof.BorelPVM.offDiagOpB_mul
#check @PhysProof.BorelPVM.offDiagOpB_adjoint
#check @PhysProof.BorelPVM.unbOperatorB
#check @PhysProof.BorelPVM.spectral_theoremB_operator
#check @PhysProof.BorelPVM.spectral_correspondenceB
#check @PhysProof.stones_theorem_reverse
#check @PhysProof.spectralUnitaryOp_eq_pvmBorelOp
#check @PhysProof.stones_theorem_bijection_nontrivial_axiom
#check @not_subsingleton_iff_nontrivial
-- the docstring's "sorry-free" claims
#print axioms PhysProof.stones_theorem_forward_borel_unconditional
#print axioms PhysProof.spectral_stone_quot_conv
#print axioms PhysProof.spectralGenerator_extends_borel_unconditional
#print axioms PhysProof.stones_theorem_reverse
#print axioms PhysProof.spectralUnitaryOp_eq_pvmBorelOp
#print axioms PhysProof.BorelPVM.spectral_correspondenceB
