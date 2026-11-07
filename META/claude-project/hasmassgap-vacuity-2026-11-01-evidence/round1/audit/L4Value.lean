import PhysProof.Physics.QFT.Axioms.HaagKastler
open Lean Elab Command
-- Does ConstantInfo.value? return theorem bodies? (the original census relies on it)
elab "#value_check" : command => do
  let env ← getEnv
  for n in [`PhysProof.borchersWightmanHKNetProperty, `PhysProof.massGap_information_bridge,
            `PhysProof.borchers_wightman_hk_net] do
    match env.find? n with
    | some ci => logInfo m!"{n}: value? = {(ci.value? (allowOpaque := true)).isSome}"
    | none => logInfo m!"{n}: missing"
#value_check
