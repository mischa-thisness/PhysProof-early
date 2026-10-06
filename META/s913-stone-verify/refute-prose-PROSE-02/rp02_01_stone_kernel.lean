import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! rp02_01: kernel status of the retired Stone axiom and the full bijection at HEAD.
    Establishes the finding's premise (the axiom IS retired) and the fix's claim
    ("a theorem of the same name and statement; stones_theorem_unconditional is pure kernel"). -/

open PhysProof

#check @stones_theorem_bijection_nontrivial_axiom
#print axioms stones_theorem_bijection_nontrivial_axiom

#check @stones_theorem_unconditional
#print axioms stones_theorem_unconditional
