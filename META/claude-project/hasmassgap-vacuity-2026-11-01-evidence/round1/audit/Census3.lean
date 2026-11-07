import PhysProof
open Lean Meta Elab Command

def mentionsAny (names : NameSet) (e : Expr) : Bool :=
  (e.find? fun x => match x with
    | .const n _ => names.contains n
    | _ => false).isSome

def closureOf (targets : List Name) (allAux : Array (Name × ConstantInfo)) : NameSet := Id.run do
  let mut closure : NameSet := NameSet.empty
  for t in targets do closure := closure.insert t
  let mut changed := true
  let mut iters := 0
  while changed && iters < 40 do
    changed := false
    iters := iters + 1
    for (n, ci) in allAux do
      if closure.contains n then continue
      let valHit : Bool := match ci with
        | .defnInfo v => mentionsAny closure v.value
        | .thmInfo v => mentionsAny closure v.value
        | .opaqueInfo v => mentionsAny closure v.value
        | _ => false
      let indHit := (match ci with | .inductInfo v => v.ctors | _ => []).any closure.contains
      if mentionsAny closure ci.type || valHit || indHit then
        closure := closure.insert n
        changed := true
  return closure

elab "#hk_census3" : command => do
  let env ← getEnv
  let allAux := env.constants.fold (init := #[]) fun acc n ci => acc.push (n, ci)
  let groups : List (String × List Name) :=
    [("bounded_estimate", [`PhysProof.FreeScalarUniformCovarianceTransfer.BoundedCovarianceEstimate,
        `PhysProof.FreeScalarUniformCovarianceTransfer.CausallyCompleteBoundedCovarianceEstimate]),
     ("theory", [`PhysProof.FreeScalarVacuumAlgebraNet.theory]),
     ("causalCompletion", [`PhysProof.causalCompletion])]
  for (label, ts) in groups do
    for t in ts do logInfo m!"exists {t}: {env.contains t}"
    let c := closureOf ts allAux
    let names := c.toList.toArray.qsort (·.toString < ·.toString)
    let mut lines : Array String := #[]
    for n in names do
      if n.isInternal && !(n.toString.startsWith "_private") then continue
      let mod := match env.getModuleIdxFor? n with
        | some i => env.header.moduleNames[i.toNat]!.toString
        | none => "THIS_FILE"
      lines := lines.push s!"{n}\t{mod}"
    IO.FS.writeFile s!"Census3_{label}.tsv" (String.intercalate "\n" lines.toList ++ "\n")
    logInfo m!"{label}: {lines.size} constants"

#hk_census3
