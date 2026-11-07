import FreeRealizedNotHasMassGap
import DensityEndToEnd

/-! skeptic-round3: every constant (not only the printed headlines) of the listed modules, with its axiom
closure. Reports the count and every constant with a nonstandard axiom. -/

open Lean Elab Command

elab "#skeptic_scan" : command => do
  let env ← getEnv
  let targets : List Name := [`DensityDefs, `DensityLeafTransmutation, `DensityLeafDecay, `DensityLeafLerch, `DensityLeafExpMoments, `DensityLeafPieces, `DensityReduction, `DensitySkeleton, `DensityEndToEnd, `WightmanTieFinalDR, `FreeRealizedNotHasMassGap, `WightmanConverse, `ZeroMomentumTheory, `WightmanFreeRealization]
  let std : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut count : Nat := 0
  let mut perMod : Std.HashMap Name Nat := {}
  let mut bad : Array (Name × Array Name) := #[]
  for (n, _) in env.constants.map₁.toList do
    if let some idx := env.getModuleIdxFor? n then
      let modName := env.header.moduleNames[idx.toNat]!
      if targets.contains modName then
        count := count + 1
        perMod := perMod.insert modName ((perMod.getD modName (0 : Nat)) + (1 : Nat))
        let axs ← Lean.collectAxioms n
        let ns := axs.filter (fun a => !std.contains a)
        if !ns.isEmpty then bad := bad.push (n, ns)
  let missing := targets.filter (fun t => !perMod.contains t)
  logInfo m!"scanned {count} constants in {perMod.size} modules; missing modules: {missing}; nonstandard: {bad}"

#skeptic_scan

