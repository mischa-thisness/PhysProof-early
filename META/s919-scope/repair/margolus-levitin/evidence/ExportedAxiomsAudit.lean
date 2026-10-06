import PhysProof.Axioms.MathLibDebt

set_option autoImplicit false

/-! s919 margolus-levitin repair, evidence: Lean v4.30.0-rc1 `collectAxioms` reads a per-module
cache (`exportedAxiomsExt`) computed at olean export with ONE shared memo table and a `#[]`
sentinel for constants still being visited. When a constructor is visited before its inductive,
the inductive is memoized while the constructor is still the sentinel, so the inductive's
exported entry loses every axiom that enters only through the constructor's type. Which order
occurs depends on the hash-map iteration order of the module's constants, so adding unrelated
declarations to a module can silently change downstream `#print axioms` output.

This audit recomputes, for every constant of `PhysProof.Axioms.MathLibDebt`, the axioms reachable
by a fresh per-constant traversal of that module's own constants (trusting the exported entries
of OTHER modules at the boundary) and lists every constant whose exported entry differs. -/

open Lean Elab Command

/-- Fresh reachability: visited set and accumulated axioms, no memo across constants. -/
partial def freshAxioms (env : Environment) (mod : ModuleIdx) (c : Name) :
    StateT (NameSet × NameSet) CommandElabM Unit := do
  if (← get).1.contains c then return
  modify fun (v, a) => (v.insert c, a)
  if env.getModuleIdxFor? c != some mod then
    let axs ← (collectAxioms c : CommandElabM (Array Name))
    modify fun (v, a) => (v, axs.foldl (·.insert ·) a)
    return
  let deps (e : Expr) : Array Name := e.getUsedConstants
  match env.find? c with
  | some (.axiomInfo v) =>
      modify fun (vv, a) => (vv, a.insert c)
      for d in deps v.type do freshAxioms env mod d
  | some (.defnInfo v) => for d in deps v.type ++ deps v.value do freshAxioms env mod d
  | some (.thmInfo v) => for d in deps v.type ++ deps v.value do freshAxioms env mod d
  | some (.opaqueInfo v) => for d in deps v.type ++ deps v.value do freshAxioms env mod d
  | some (.ctorInfo v) => for d in deps v.type do freshAxioms env mod d
  | some (.recInfo v) => for d in deps v.type do freshAxioms env mod d
  | some (.inductInfo v) =>
      for d in deps v.type do freshAxioms env mod d
      for d in v.ctors do freshAxioms env mod d
  | _ => pure ()

#eval show CommandElabM Unit from do
  let env ← getEnv
  let some mod := env.getModuleIdx? `PhysProof.Axioms.MathLibDebt | throwError "module?"
  let names := (env.header.moduleData[mod.toNat]!).constNames
  let mut bad : Array MessageData := #[]
  for c in names do
    let cached ← collectAxioms c
    let ((), (_, fresh)) ← (freshAxioms env mod c).run ({}, {})
    let cachedSet : NameSet := cached.foldl (·.insert ·) {}
    let missing := fresh.toList.filter (fun a => !cachedSet.contains a)
    let extra := cached.toList.filter (fun a => !fresh.contains a)
    if !missing.isEmpty || !extra.isEmpty then
      bad := bad.push m!"{c}: exported entry misses {missing}, has extra {extra}"
  logInfo m!"MathLibDebt constants: {names.size}; exported-entry mismatches: {bad.size}"
  for b in bad do logInfo b
