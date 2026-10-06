-- refute-prose-PROSE-01 probe 01: is stones_theorem_unconditional pure kernel, and is
-- stones_theorem_bijection_nontrivial_axiom a theorem (not an axiom) with the finding's statement?
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

open PhysProof

#print axioms PhysProof.stones_theorem_unconditional
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#check @PhysProof.stones_theorem_bijection_nontrivial_axiom
#check @PhysProof.stones_theorem_unconditional
-- the fix cites these three by role: Borel-grade group, generator identity, uniqueness
#check @PhysProof.BorelPVM.stoneGroupB
#check @PhysProof.BorelPVM.generator_stoneGroupB
#check @PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
#check @PhysProof.stonesEquivB
