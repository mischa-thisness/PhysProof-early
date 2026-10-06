import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! RET-08 refuter: kernel anchor. The prose sites cited by RET-08 call
`stones_theorem_bijection_nontrivial_axiom` a Mathlib-debt AXIOM. This probe
checks (i) the declaration is a theorem, (ii) its axiom closure is pure kernel,
(iii) `stones_theorem_unconditional` is pure kernel too. -/

open PhysProof

#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stones_theorem_unconditional

-- (i) a theorem, not an axiom: `#print` prints the keyword.
#print PhysProof.stones_theorem_bijection_nontrivial_axiom

-- The statement is unchanged: it still has the property type.
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (hH : ¬ Subsingleton H) : StonesBijectionNontrivialProperty H hH :=
  stones_theorem_bijection_nontrivial_axiom hH
