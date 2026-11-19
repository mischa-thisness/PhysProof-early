import PhysProof.Physics.QFT.Axioms.Reconstruction
set_option autoImplicit false
-- Does the loaded BorelGradeCalculus olean contain the decl added by merge 998a1ea5b (2026-10-05)?
open Lean in
#eval show CoreM Unit from do
  let env ← getEnv
  IO.println s!"HAS offDiagOpB_tendsto_strong: {env.contains `PhysProof.BorelPVM.offDiagOpB_tendsto_strong}"
  IO.println s!"HAS offDiagIntegralB_zero_left: {env.contains `PhysProof.BorelPVM.offDiagIntegralB_zero_left}"
