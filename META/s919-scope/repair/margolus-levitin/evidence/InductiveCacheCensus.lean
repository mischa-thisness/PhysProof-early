import PhysProof

set_option autoImplicit false

/-! s919 margolus-levitin repair, evidence: library-wide census for the Lean v4.30.0-rc1
exported-axioms cache defect (see `ExportedAxiomsAudit.lean`). For every inductive type declared
in a `PhysProof.*` module, its exported axiom entry must contain the entry of each of its
constructors (the inductive's closure visits its constructors). An inductive whose entry misses
a constructor axiom was memoized while that constructor was the in-progress sentinel; every
downstream `#print axioms`, `assert_pure_kernel` and `assert_uses_axiom_matching` that reaches
the axiom only through that inductive then under-reports. Run against HEAD's built oleans. -/

open Lean Elab Command

#eval show CommandElabM Unit from do
  let env ← getEnv
  let mut nInd := 0
  let mut bad : Array MessageData := #[]
  for (c, info) in env.constants.map₁.toList do
    let some idx := env.getModuleIdxFor? c | continue
    let modName := env.header.moduleNames[idx.toNat]!
    unless (`PhysProof).isPrefixOf modName do continue
    let .inductInfo v := info | continue
    nInd := nInd + 1
    let indAx : NameSet := (← collectAxioms c).foldl (·.insert ·) {}
    for k in v.ctors do
      let ctorAx ← collectAxioms k
      let missing := ctorAx.toList.filter (fun a => !indAx.contains a)
      unless missing.isEmpty do
        bad := bad.push m!"{modName} :: {c} misses {missing} (from {k})"
  logInfo m!"PhysProof inductives checked: {nInd}; cache-defect instances: {bad.size}"
  for b in bad do logInfo b
