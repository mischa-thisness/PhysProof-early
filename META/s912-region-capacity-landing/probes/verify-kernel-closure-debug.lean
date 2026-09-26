import PhysProof.Foundations.QuantumDarwinism.RegionCapacity
open Lean Elab Command
run_cmd do
  let env ← getEnv
  match env.find? `PhysProof.QuantumDarwinism.hBek_dualRail with
  | none => logInfo "not found"
  | some ci =>
    let k := match ci with | .thmInfo _ => "thm" | .defnInfo _ => "defn" | _ => "other"
    logInfo m!"kind={k} value?={ci.value?.isSome} value?(opaque)={(ci.value? (allowOpaque := true)).isSome}"
    match ci with
    | .thmInfo v => logInfo m!"thm value consts: {v.value.getUsedConstants.filter (fun n => (`PhysProof).isPrefixOf n)}"
    | _ => pure ()
