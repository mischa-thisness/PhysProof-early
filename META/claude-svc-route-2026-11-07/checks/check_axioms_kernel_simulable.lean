import PhysProof.Targets.DigitalPhysicsBootstrap
open PhysProof
-- Backs the corrected module-doc sentence in Soundness.lean: kernel_simulable_by_bf
-- is proved (no sorryAx in its trace), by a program that ignores `computation`.
#print axioms PhysProof.kernel_simulable_by_bf
-- Its statement does not mention typeCheck (so the old "so" link to the stub was wrong).
open Lean Meta Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let some ci := env.find? ``PhysProof.kernel_simulable_by_bf | throwError "missing"
  let t := ci.type.getUsedConstants.contains ``PhysProof.Metatheory.typeCheck
  logInfo m!"kernel_simulable_by_bf type mentions typeCheck: {t}"
