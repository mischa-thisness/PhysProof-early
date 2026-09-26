import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
open Lean Elab Command in
elab "#vs_closure " id:ident : command => do
  let env ← getEnv
  let root := id.getId
  let mut seen : NameSet := {}
  let mut stack : Array Name := #[root]
  let mut hits : Array Name := #[]
  while stack.size > 0 do
    let n := stack.back!
    stack := stack.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | continue
    let s := n.toString
    if (s.splitOn "ProjectionValuedMeasure").length > 1 || (s.splitOn "pvmBorelOp").length > 1
       || (s.splitOn "toBorelPVM").length > 1 then hits := hits.push n
    let refs := ci.getUsedConstantsAsSet
    for r in refs do
      if !seen.contains r then stack := stack.push r
  logInfo m!"closure size {seen.size}; all-sets hits: {hits.toList}"
#vs_closure PhysProof.BorelPVM.offDiagOpB_mul
