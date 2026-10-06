import PhysProof.Foundations.ComputableAnalysis.NeuralGapDetection
set_option autoImplicit false

open Lean Meta Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let nm := `PhysProof.hermitian_eigenvalues₀_continuous
  let some ci := env.find? nm | throwError "missing"
  let kind := match ci with
    | .axiomInfo _ => "axiom" | .thmInfo _ => "theorem" | _ => "other"
  IO.FS.writeFile "META/s919-scope/landing/eigen-check/type-olean.repr" (reprStr ci.type)
  logInfo m!"OLEAN TARGET KIND={kind} LPARAMS={ci.levelParams} TYPEHASH={ci.type.hash}"

set_option pp.all true in
#check @PhysProof.hermitian_eigenvalues₀_continuous
