import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! Does the import closure of StonesTheorem reach BorelGradeUnbounded / BorelGradeCalculus?
    Expect: the Borel-grade names are ABSENT, stones_theorem_reverse PRESENT.
    Also: axioms of stones_theorem_reverse (the port builds Φ from it). -/
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  logInfo m!"Stones closure contains PhysProof.BorelPVM.unbOperatorB : {env.contains `PhysProof.BorelPVM.unbOperatorB}"
  logInfo m!"Stones closure contains PhysProof.BorelPVM.offDiagOpB : {env.contains `PhysProof.BorelPVM.offDiagOpB}"
  logInfo m!"Stones closure contains PhysProof.stones_theorem_reverse : {env.contains `PhysProof.stones_theorem_reverse}"
  logInfo m!"Stones closure contains PhysProof.StronglyContUnitaryGroup : {env.contains `PhysProof.StronglyContUnitaryGroup}"

#print axioms PhysProof.stones_theorem_reverse
