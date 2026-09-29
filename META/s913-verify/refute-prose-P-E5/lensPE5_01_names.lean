import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! P-E5 refutation probe: the declarations the docstring at StonesTheorem.lean:2898-2902
names, and the declarations the prose lens's suggested replacement names. -/

open PhysProof

-- Clause (a): the docstring says `spectralGenerator_extends_borel` is "a sorry'd
-- dominated-convergence step". If it were, `#print axioms` would list sorryAx.
#check @spectralGenerator_extends_borel
#print axioms PhysProof.spectralGenerator_extends_borel
#print axioms PhysProof.spectralGenerator_extends_borel_unconditional
#print axioms PhysProof.stones_theorem_forward_borel
#print axioms PhysProof.stones_theorem_forward_borel_unconditional
#print axioms PhysProof.spectral_stone_quot_conv
#print axioms PhysProof.stone_quotient_tendsto

-- Clause (b): "the gap is Mathlib's lack of a BorelFunctionalCalculus for unbounded
-- operators". The in-house unbounded Borel calculus exists as of s913.
#check @BorelPVM.unbOperatorB
#check @BorelPVM.unbOperatorB_isSelfAdjoint
#check @BorelPVM.spectral_theoremB_operator
#check @BorelPVM.spectral_correspondenceB
#print axioms PhysProof.BorelPVM.unbOperatorB
#print axioms PhysProof.BorelPVM.unbOperatorB_isSelfAdjoint
#print axioms PhysProof.BorelPVM.spectral_theoremB_operator
#print axioms PhysProof.BorelPVM.spectral_correspondenceB

-- The prose lens's SUGGESTED FIX names `stones_theorem_forward_unconditional`.
-- StonesTheorem.lean:2265 says it was deleted at s905. `#check_failure` succeeds
-- only when elaboration fails, i.e. only when the name is absent.
#check_failure PhysProof.stones_theorem_forward_unconditional
#check_failure stones_theorem_forward_unconditional
#check_failure PhysProof.spectralGenerator_extends
#check_failure PhysProof.spectralGenerator_extends_unconditional

-- The axiom itself is live.
#check @stones_theorem_bijection_nontrivial_axiom
