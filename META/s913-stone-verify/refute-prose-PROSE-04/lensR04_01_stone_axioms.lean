-- refute-prose-PROSE-04 / lensR04_01_stone_axioms.lean
-- Checks the suggested fix's two factual claims:
--   (a) `stones_theorem_bijection_nontrivial_axiom` is a THEOREM (not an axiom) with the
--       statement ¬ Subsingleton H → StonesBijectionNontrivialProperty H _hH;
--   (b) `stones_theorem_unconditional` is pure kernel.
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

open PhysProof

#check @stones_theorem_bijection_nontrivial_axiom
#print axioms stones_theorem_bijection_nontrivial_axiom
#print axioms stones_theorem_unconditional

-- (a'): the declaration is a theorem, not an axiom (a `theorem` has a value).
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  match env.find? ``PhysProof.stones_theorem_bijection_nontrivial_axiom with
  | some (.thmInfo _) => logInfo "stones_theorem_bijection_nontrivial_axiom: thmInfo (THEOREM)"
  | some (.axiomInfo _) => logInfo "stones_theorem_bijection_nontrivial_axiom: axiomInfo (AXIOM)"
  | some _ => logInfo "stones_theorem_bijection_nontrivial_axiom: other kind"
  | none => logInfo "stones_theorem_bijection_nontrivial_axiom: NOT FOUND"
  match env.find? ``PhysProof.stones_theorem_unconditional with
  | some (.thmInfo _) => logInfo "stones_theorem_unconditional: thmInfo (THEOREM)"
  | some _ => logInfo "stones_theorem_unconditional: other kind"
  | none => logInfo "stones_theorem_unconditional: NOT FOUND"
