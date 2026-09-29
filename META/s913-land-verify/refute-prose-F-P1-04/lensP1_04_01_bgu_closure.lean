import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Does the import closure of BorelGradeUnbounded reach StonesTheorem?
    Expect: the three Stones-only names are ABSENT, unbOperatorB PRESENT. -/
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  logInfo m!"BGU closure contains PhysProof.stones_theorem_reverse : {env.contains `PhysProof.stones_theorem_reverse}"
  logInfo m!"BGU closure contains PhysProof.StronglyContUnitaryGroup : {env.contains `PhysProof.StronglyContUnitaryGroup}"
  logInfo m!"BGU closure contains PhysProof.stones_theorem_bijection_nontrivial_axiom : {env.contains `PhysProof.stones_theorem_bijection_nontrivial_axiom}"
  logInfo m!"BGU closure contains PhysProof.BorelPVM.unbOperatorB : {env.contains `PhysProof.BorelPVM.unbOperatorB}"
  logInfo m!"BGU closure contains PhysProof.BorelPVM.offDiagOpB : {env.contains `PhysProof.BorelPVM.offDiagOpB}"
