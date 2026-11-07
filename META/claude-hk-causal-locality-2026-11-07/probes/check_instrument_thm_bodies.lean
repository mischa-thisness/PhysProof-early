import PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
open Lean Meta Elab Command

elab "#probeval " id:ident : command => do
  let env ← getEnv
  let n := id.getId
  match env.find? n with
  | none => logInfo m!"{n}: not found"
  | some ci =>
    let mod := (env.getModuleIdxFor? n).map fun i => env.header.moduleNames[i.toNat]!
    let isThm := ci.isTheorem
    let v := ci.value?
    logInfo m!"{n}: module={mod} isThm={isThm} value?={v.isSome} used={(v.map (·.getUsedConstants.size)).getD 0}"
    match v with
    | some e => logInfo m!"  mentions lorentzInner_sub_self_comm: {e.getUsedConstants.contains `PhysProof.lorentzInner_sub_self_comm}"
    | none => pure ()

#probeval PhysProof.spacelikeSeparated_iff_lorentz
#probeval PhysProof.lorentzInner_sub_self_comm
#probeval PhysProof.subset_causalComplement_iff
