import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! P-E7 refutation probe: does the s913 landing actually supply the
"Borel functional calculus for unbounded self-adjoint operators" that
the axiom's retirement-path prose says only Mathlib could ship?  -/

open PhysProof BorelPVM

#check @spectral_theoremB_operator
#check @spectral_correspondenceB
#check @unbOperatorB
#check @unbOperatorB_isSelfAdjoint
#check @inner_unbOpB
#check @eq_unbOperatorB_of_representsBW

#print axioms spectral_theoremB_operator
#print axioms spectral_correspondenceB
#print axioms unbOperatorB_isSelfAdjoint
#print axioms unbOperatorB
#print axioms eq_unbOperatorB_of_representsBW

-- the axiom in question
#check @stones_theorem_bijection_nontrivial_axiom
#print axioms stones_theorem_bijection_nontrivial_axiom
#check @StonesBijectionNontrivialProperty
#print StonesBijectionNontrivialProperty

-- names the suggested fix cites
#check @stones_theorem_reverse
#check @stones_theorem_forward_borel
#print axioms stones_theorem_reverse
