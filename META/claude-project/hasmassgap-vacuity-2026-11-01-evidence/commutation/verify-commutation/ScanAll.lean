import Lean
import Headlines
open Lean Elab Command

/-- Scan every constant declared in the local modules: collect axioms, flag anything outside the three standard ones. -/
elab "#scan_local" : command => do
  let env ← getEnv
  let locals : List Name := [`L3_Rate, `CommFrames, `Commutation, `Relations, `Separation, `WhiteNoise,
    `FrameToy, `Density, `HasMassGapChain, `Headlines]
  let std : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut total : Nat := 0
  let mut bad : Array (Name × Array Name) := #[]
  let mut axs : Array Name := #[]
  let mut opaques : Array Name := #[]
  for (n, ci) in env.constants.map₁.toList do
    let some idx := env.getModuleIdxFor? n | continue
    let modName := env.header.moduleNames[idx.toNat]!
    unless locals.contains modName do continue
    total := total + 1
    if ci.isAxiom then axs := axs.push n
    if ci.isUnsafe || ci.isPartial then opaques := opaques.push n
    let a ← liftCoreM (collectAxioms n)
    let extra := a.filter (fun x => !std.contains x)
    if !extra.isEmpty then bad := bad.push (n, extra)
  logInfo m!"local constants scanned: {total}; axiom decls: {axs}; unsafe/partial: {opaques}; constants with nonstandard axioms: {bad}"

#scan_local
