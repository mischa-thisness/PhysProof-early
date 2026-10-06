import PhysProof.Analysis.UnboundedOperator.StonesTheorem

-- Refuter probe for PROSE-03: the two facts the suggested fix would assert.
-- (1) stones_theorem_bijection_nontrivial_axiom is a THEOREM (not an axiom) and pure kernel.
-- (2) stones_theorem_unconditional is pure kernel.
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stones_theorem_unconditional
#check @PhysProof.stones_theorem_bijection_nontrivial_axiom
#check @PhysProof.stones_theorem_unconditional
