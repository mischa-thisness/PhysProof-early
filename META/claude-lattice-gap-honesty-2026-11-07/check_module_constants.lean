import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
import PhysProof.Physics.QFT.Constructive.LatticeGapRung4Objects
import PhysProof.Targets.LatticeGapStatementAuditTargets
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  for m in [`PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit,
            `PhysProof.Physics.QFT.Constructive.LatticeGapRung4Objects,
            `PhysProof.Targets.LatticeGapStatementAuditTargets] do
    let some idx := env.getModuleIdx? m | throwError "module not found"
    let names := env.header.moduleData[idx.toNat]!.constNames
    let nonint := names.filter (fun n => !n.isInternalDetail)
    logInfo m!"{m}: raw {names.size}; non-internal {nonint.size}"
    logInfo m!"non-internal: {(nonint.qsort (fun a b => a.toString < b.toString)).toList}"
#print axioms PhysProof.latticeMassGap.congr_simp
#print axioms PhysProof.Constructive.RGFlow.mk.congr_simp
