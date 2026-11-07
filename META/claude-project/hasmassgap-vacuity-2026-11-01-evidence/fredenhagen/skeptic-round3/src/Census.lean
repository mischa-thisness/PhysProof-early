import Fredenhagen
open Lean
/-- Names in the kernel closure of the abstract theorem that live in a Fock or free-scalar namespace. -/
def fredClosure (env : Environment) (start : Name) : NameSet := Id.run do
  let mut seen : NameSet := {}
  let mut todo : List Name := [start]
  while true do
    match todo with
    | [] => break
    | n :: rest =>
      todo := rest
      if seen.contains n then continue
      seen := seen.insert n
      if let some ci := env.find? n then
        for u in ci.type.getUsedConstants do
          todo := u :: todo
        if let some v := ci.value? (allowOpaque := true) then
          for u in v.getUsedConstants do
            todo := u :: todo
  return seen

run_cmd do
  let env ← getEnv
  let c := fredClosure env ``PhysProof.Fredenhagen.fredenhagen_1985
  let hits := c.toList.filter fun n =>
    let t := n.toString
    (t.splitOn "Fock").length > 1 || (t.splitOn "FreeScalar").length > 1 ||
      (t.splitOn "OneParticle").length > 1 || (t.splitOn "MassShell").length > 1
  logInfo m!"closure size {c.size}; Fock/free-scalar names ({hits.length}): {hits}"
  -- control: the detector must fire on a declaration that really is about Fock space
  let c2 := fredClosure env ``PhysProof.FreeScalarComplexTimeCorrelation.oneParticle_control
  let hits2 := c2.toList.filter fun n => (n.toString.splitOn "Fock").length > 1
  logInfo m!"control: Fock names in oneParticle_control closure: {hits2.length}"
