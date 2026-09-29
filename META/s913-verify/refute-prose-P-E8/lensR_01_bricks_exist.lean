import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! Refute-P-E8: do the two bricks the finding cites exist, with the intertwining
    statement A U(s) = U(s) A on D(A), and are they pure kernel? -/
open PhysProof
#check @StronglyContUnitaryGroup.generator_domain_invariant
#check @StronglyContUnitaryGroup.generator_commutes_value
#print axioms StronglyContUnitaryGroup.generator_domain_invariant
#print axioms StronglyContUnitaryGroup.generator_commutes_value
#check @stones_theorem_reverse
#print axioms stones_theorem_reverse
