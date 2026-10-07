/-! ## VC: control-specific checks against ground truth BY CONSTRUCTION (name prefixes), plus
the REAL guards on imported (module C) and local (this file) downstream theorems. -/

theorem dS00 (s : VS00) : s = s := rfl

open Lean Elab Command in
run_cmd do
  for fam in ["S", "Q", "I", "N", "K"] do
    let cnt := if fam == "S" then 60 else if fam == "Q" then 30 else 20
    for i in [0:cnt] do
      let s := if i < 10 then s!"0{i}" else s!"{i}"
      if fam == "S" && i == 0 then continue
      let ty := mkIdent (.mkSimple s!"V{fam}{s}")
      let nm := mkIdent (.mkSimple s!"d{fam}{s}")
      elabCommand (← `(command| theorem $nm (s : $ty) : s = s := rfl))

/-- Expected axiom by construction, from the name. -/
def vcExpected (n : Name) : Option Name :=
  let s := toString n
  let pre (p : String) := s.startsWith p
  if pre "VQ" || pre "trigQ" || pre "cQ" || pre "dQ" || s == "SorryP" then some ``sorryAx
  else if pre "VS" || pre "VN" || pre "VI" || pre "VK" || pre "instVK" || pre "cS" || pre "cN"
      || pre "cI" || pre "cK" || pre "dS" || pre "dN" || pre "dI" || pre "dK" || s == "vAx0"
      || s == "VAx" then some `VAx
  else none

open V920 in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let kenv := env.checked.get
  let b := mkBase kenv
  let (fwd, _) := mkFwd b faithful
  let axs := axiomOrder b
  let (truth, _) := revTruth fwd.rev axs id
  let mut axIdx : Std.HashMap Name Nat := {}
  for k in [0:axs.size] do axIdx := axIdx.insert b.names[axs[k]!]! k
  let mut rows : Array String := #["name\tkind\tmodule\texpected\ttruth_has\tcached_has\tcached"]
  let mut nScope := 0
  let mut nTruthWrong := 0
  let mut lossByFam : Std.HashMap String Nat := {}
  let mut totByFam : Std.HashMap String Nat := {}
  for i in [0:b.names.size] do
    let n := b.names[i]!
    let m := modOf env n
    unless m == `VerifyScratch.B || m == `VerifyScratch.C || m == env.mainModule do continue
    let some ex := vcExpected n | continue
    nScope := nScope + 1
    let some k := axIdx[ex]? | throwError "axiom {ex} missing"
    let tHas := truth[i]!.testBit k
    unless tHas do nTruthWrong := nTruthWrong + 1
    let cached ← collectAxioms n
    let cHas := cached.contains ex
    -- family = leading letters up to the first digit, e.g. `VS`, `cQ`, `instVK`, `trigQ`
    let s := toString n
    let fam := (s.toList.takeWhile (fun c => !c.isDigit)).asString
    let isTop := !(s.contains '.')
    let famKey := if isTop then fam ++ "(type/thm)" else fam ++ ".*"
    totByFam := totByFam.insert famKey (totByFam.getD famKey 0 + 1)
    unless cHas do lossByFam := lossByFam.insert famKey (lossByFam.getD famKey 0 + 1)
    rows := rows.push s!"{n}\t{kindStr b.infos[i]!}\t{m}\t{ex}\t{tHas}\t{cHas}\t{csv (sortN cached)}"
  IO.FS.writeFile (vcOut ++ "/vc-closures.tsv") ("\n".intercalate rows.toList ++ "\n")
  let fams := (totByFam.toList.toArray.qsort (fun a c => a.1 < c.1)).map fun (f, t) =>
    s!"{f} {lossByFam.getD f 0}/{t}"
  logInfo m!"VC: {nScope} constants with a by-construction expected axiom; independent instrument misses it on {nTruthWrong}; cached LOSSES per family (lost/total): {fams}"
  -- the REAL guards
  let mut grows : Array String := #["theorem\tlevel\texpected\tassert_pure_kernel\tassert_not_axiom_VAx\tassert_no_sorry\tfooled"]
  let mut fooled : Std.HashMap String Nat := {}
  let mut total : Std.HashMap String Nat := {}
  for i in [0:b.names.size] do
    let n := b.names[i]!
    let s := toString n
    unless (s.startsWith "c" || s.startsWith "d") && !(s.contains '.') do continue
    let some ex := vcExpected n | continue
    let level := if modOf env n == env.mainModule then "local" else "imported(C)"
    let run1 (cmd : CommandElabM Syntax) : CommandElabM Bool := do
      let saved := (← get).messages
      modify fun st => { st with messages := {} }
      elabCommand (← cmd)
      let failed := (← get).messages.hasErrors
      modify fun st => { st with messages := saved }
      return failed
    let pk ← run1 `(command| assert_pure_kernel $(mkIdent n))
    let na ← run1 `(command| assert_not_axiom $(mkIdent n) uses VAx)
    let ns ← run1 `(command| assert_no_sorry $(mkIdent n))
    -- what each guard SHOULD do given the by-construction axiom
    let shouldNa := ex == `VAx
    let shouldNs := ex == ``sorryAx
    let isFooled := !pk || (shouldNa && !na) || (shouldNs && !ns)
    let key := s!"{level}:{(s.toList.takeWhile (fun c => !c.isDigit)).asString}"
    total := total.insert key (total.getD key 0 + 1)
    if isFooled then fooled := fooled.insert key (fooled.getD key 0 + 1)
    let f (b : Bool) := if b then "FAIL" else "PASS"
    grows := grows.push s!"{n}\t{level}\t{ex}\t{f pk}\t{f na}\t{f ns}\t{isFooled}"
  IO.FS.writeFile (vcOut ++ "/vc-guards.tsv") ("\n".intercalate grows.toList ++ "\n")
  let gs := (total.toList.toArray.qsort (fun a c => a.1 < c.1)).map fun (k, t) =>
    s!"{k} {fooled.getD k 0}/{t}"
  logInfo m!"VC guards fooled (a guard PASSED that must FAIL by construction), per level:family: {gs}"
