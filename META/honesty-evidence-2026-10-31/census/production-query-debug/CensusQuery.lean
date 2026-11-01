import Lean

open Lean

unsafe def main : IO Unit := do
  Lean.initSearchPath (← Lean.findSysroot)
  enableInitializersExecution
  let env ← importModules #[{module := `PhysProof}] {}
    (trustLevel := 1024) (loadExts := true) (level := .private)
  let ctx : Core.Context := {fileName := "<axiom-closure-census>", fileMap := default,
    maxHeartbeats := 0, options := {}}
  let st : Core.State := {env := env}
  let rows ← IO.mkRef (#[] : Array String)
  let scanned ← IO.mkRef (0 : Nat)
  let pure ← IO.mkRef (0 : Nat)
  for modName in env.header.moduleNames do
    if modName.getRoot == `PhysProof then
      rows.modify (·.push s!"MODULE\t{modName}")
  env.constants.map₁.forM fun name _info => do
    -- Scope by provenance: project modules also declare global theorems
    -- and extend namespaces owned by Mathlib.
    let modName := match env.getModuleIdxFor? name with
      | some idx => env.header.moduleNames[idx.toNat]!
      | none => Name.anonymous
    unless modName.getRoot == `PhysProof do return
    -- Include private and generated internal constants: coverage is compiled,
    -- not a source-name heuristic.
    scanned.modify (· + 1)
    let (axioms, _) ← (Lean.collectAxioms (m := CoreM) name).toIO ctx st
    let extra := axioms.filter fun a =>
      !(a == ``propext || a == ``Classical.choice || a == ``Quot.sound)
    if extra.isEmpty then
      pure.modify (· + 1)
      rows.modify (·.push s!"PURE_NAME\t{name}\t{modName}")
    else
      let axs := ",".intercalate (extra.toList.map toString)
      rows.modify (·.push s!"{name}\t{modName}\t{axs}")
  IO.println "CENSUS_START"
  IO.println s!"SCANNED\t{← scanned.get}"
  IO.println s!"PURE\t{← pure.get}"
  for r in (← rows.get) do
    IO.println r
  IO.println "CENSUS_END"
