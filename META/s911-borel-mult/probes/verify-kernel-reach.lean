import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus

open Lean Elab Command

#eval show CommandElabM Unit from do
  let env ← getEnv
  let env := env.setExporting false
  let c := `PhysProof.BorelPVM.offDiagOpB_mul
  match env.find? c with
  | some ci =>
    logInfo m!"kind thm? {ci.isTheorem}; value? some: {ci.value?.isSome}; value?(allowOpaque) some: {(ci.value? (allowOpaque := true)).isSome}"
    let used := (ci.value? (allowOpaque := true)).map Expr.getUsedConstants |>.getD #[]
    logInfo m!"used constants count: {used.size}"
    let inMod := used.filter (fun u => (u.toString.splitOn "BorelPVM").length > 1)
    logInfo m!"used (BorelPVM-ish): {inMod}"
  | none => logInfo "not found"
  let modName := `PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
  let some modIdx := env.getModuleIdx? modName | throwError "module not found"
  let names := env.header.moduleData[modIdx.toNat]!.constNames
  logInfo m!"{names.size} names; e.g. {names.toList.take 200}"
  -- full reachability from offDiagOpB_mul within this module (non-exporting env)
  let mut seen : NameSet := {}
  let mut stack : Array Name := #[c]
  while h : stack.size > 0 do
    let d := stack.back
    stack := stack.pop
    if seen.contains d then continue
    seen := seen.insert d
    match env.find? d with
    | some ci =>
      let used := ci.type.getUsedConstants ++ ((ci.value? (allowOpaque := true)).map Expr.getUsedConstants |>.getD #[])
      for u in used do
        if env.getModuleIdxFor? u == some modIdx && !seen.contains u then stack := stack.push u
    | none => pure ()
  logInfo m!"reachable in-module from offDiagOpB_mul: {seen.toList.length}: {seen.toList}"
