import PhysProof.Analysis.UnboundedOperator.StonesTheorem

open PhysProof

-- PROSE-08 refuter: is `stones_theorem_bijection_nontrivial_axiom` a THEOREM (not an axiom)
-- with the pre-s913 axiom's exact statement, and pure kernel?
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stones_theorem_unconditional
#check @PhysProof.stones_theorem_bijection_nontrivial_axiom

open Lean in
run_cmd do
  let env ← getEnv
  match env.find? ``PhysProof.stones_theorem_bijection_nontrivial_axiom with
  | some (.thmInfo _) => logInfo "stones_theorem_bijection_nontrivial_axiom : thmInfo (a theorem)"
  | some (.axiomInfo _) => throwError "still an axiom"
  | some _ => throwError "other constant kind"
  | none => throwError "not found"

-- statement re-typed verbatim from `git show 4ca183f9f:.../StonesTheorem.lean` lines 2987-2990
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH :=
  stones_theorem_bijection_nontrivial_axiom _hH
