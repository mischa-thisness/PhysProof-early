import PhysProof.Analysis.UnboundedOperator.StonesTheorem

open PhysProof

-- P4: "stones_theorem_unconditional is pure kernel" + the retired name is a theorem of the
-- stated type.
#print axioms PhysProof.stones_theorem_unconditional
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stonesEquivB
#print axioms PhysProof.BorelPVM.generator_stoneGroupB
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
#print axioms PhysProof.spectralUnitaryGroup_eq_stoneUnitaryB
#print axioms PhysProof.BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff
#print axioms PhysProof.BoundedTransformLift.boundedTransformClm_eq_offDiagOpB
#print axioms PhysProof.BoundedTransformLift.resolvent_eq_offDiagOpB_of_representsBW

-- the live type of the retired name
#check @PhysProof.stones_theorem_bijection_nontrivial_axiom

-- it is a theorem, not an axiom
open Lean in
run_cmd do
  let env ← getEnv
  match env.find? ``PhysProof.stones_theorem_bijection_nontrivial_axiom with
  | some (.thmInfo _) => logInfo "stones_theorem_bijection_nontrivial_axiom : thmInfo (a theorem)"
  | some (.axiomInfo _) => throwError "still an axiom"
  | some _ => throwError "other constant kind"
  | none => throwError "not found"

-- the statement, re-typed from the pre-s913 axiom text (git show 4ca183f9f), must be
-- inhabited by the theorem exactly
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH :=
  stones_theorem_bijection_nontrivial_axiom _hH
