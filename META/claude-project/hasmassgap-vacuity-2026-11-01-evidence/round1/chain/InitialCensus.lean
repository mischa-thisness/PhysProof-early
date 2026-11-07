import PhysProof
open Lean Meta Elab Command

/-- Does `e` mention any constant in `names`? -/
def mentionsAny (names : NameSet) (e : Expr) : Bool :=
  (e.find? fun x => match x with
    | .const n _ => names.contains n
    | _ => false).isSome

elab "#hk_census" : command => do
  let env ← getEnv
  let targets : List Name :=
    [`PhysProof.HKTheory.hasMassGap, `PhysProof.HKTheory.hasCausallyCompleteMassGap,
     `PhysProof.borchers_wightman_hk_net, `PhysProof.borchers_wightman_hk_gap_transfer]
  for t in targets do
    logInfo m!"exists {t}: {env.contains t}"
  -- direct mentions in type or value, then transitive reverse closure
  let mut closure : NameSet := NameSet.empty
  for t in targets do closure := closure.insert t
  let all := env.constants.fold (init := #[]) fun acc n ci =>
    if n.isInternal then acc else acc.push (n, ci)
  let mut changed := true
  let mut direct : Array (Name × String) := #[]
  -- direct pass, per target
  for t in targets do
    let s := NameSet.empty.insert t
    let mut ty : Array Name := #[]
    let mut vl : Array Name := #[]
    for (n, ci) in all do
      if n == t then continue
      if mentionsAny s ci.type then ty := ty.push n
      else if let some v := ci.value? (allowOpaque := true) then
        if mentionsAny s v then vl := vl.push n
    logInfo m!"TARGET {t}\n  in TYPE ({ty.size}): {ty.qsort (·.toString < ·.toString)}\n  in VALUE only ({vl.size}): {vl.qsort (·.toString < ·.toString)}"
  -- transitive closure including auxiliary constants
  let allAux := env.constants.fold (init := #[]) fun acc n ci => acc.push (n, ci)
  let mut iters := 0
  while changed && iters < 40 do
    changed := false
    iters := iters + 1
    for (n, ci) in allAux do
      if closure.contains n then continue
      let hit := mentionsAny closure ci.type ||
        (match ci.value? (allowOpaque := true) with | some v => mentionsAny closure v | none => false)
      if hit then
        closure := closure.insert n
        changed := true
  let names := closure.toList.filter (fun n => !n.isInternal) |>.toArray.qsort (·.toString < ·.toString)
  let mut lines : Array String := #[]
  for n in names do
    let mod := match env.getModuleIdxFor? n with
      | some i => env.header.moduleNames[i.toNat]!.toString
      | none => "?"
    let kind := match env.find? n with
      | some (.thmInfo _) => "thm"
      | some (.defnInfo _) => "def"
      | some (.axiomInfo _) => "axiom"
      | some (.opaqueInfo _) => "opaque"
      | _ => "other"
    lines := lines.push s!"{kind}\t{n}\t{mod}"
  IO.FS.writeFile "P4_closure.tsv" (String.intercalate "\n" lines.toList ++ "\n")
  logInfo m!"transitive closure size {names.size} after {iters} iterations"

#hk_census
