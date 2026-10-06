import PhysProof.Analysis.UnboundedOperator.StonesTheorem

open PhysProof

-- Refuter probe for PROSE-05: is the retired name a theorem, and are the two headline
-- declarations pure kernel (propext, Classical.choice, Quot.sound)?
#print axioms PhysProof.stones_theorem_unconditional
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stonesEquivB

-- constant kind of the retired name
open Lean in
run_cmd do
  let env ← getEnv
  match env.find? ``PhysProof.stones_theorem_bijection_nontrivial_axiom with
  | some (.thmInfo _) => logInfo "stones_theorem_bijection_nontrivial_axiom : thmInfo (a theorem)"
  | some (.axiomInfo _) => throwError "still an axiom"
  | some _ => throwError "other constant kind"
  | none => throwError "not found"

-- the pre-s913 axiom statement, re-typed from git show 4ca183f9f, inhabited by the theorem
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH :=
  stones_theorem_bijection_nontrivial_axiom _hH

-- the conditional-form `stones_theorem` (if still live) and the unconditional one
#check @PhysProof.stones_theorem_unconditional
