import PhysProof
import PhysProof.Util.AssertPureKernel

/-!
# s1062: what would move if the s919 degenerate witnesses landed in the tree

META evidence for the open decision `s919-degenerate-restatement-queue`
(`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`), whose last clause asks the
owner "whether to land the nine META witnesses as in-tree pinned theorems (count-moving)".
This file measures, from the environment of `import PhysProof`, which declarations and pins
that landing would touch. It changes no in-tree statement and decides nothing.

## Scope

The decision's nine s919 witnesses and the register's nine entries are different sets. Two of
the s919 nine, the GUT inclusions `inclSU5_Spin10` and `inclPS_Spin10`, left the register on
2026-11-14 (D2) as concrete definitions, so seven s919 witnesses remain open. The register
`PhysProof.Axioms.degenerateStatementItems` (`PhysProof/Axioms/DegenerateStatements.lean:60`)
lists nine names: those seven, and two Haag-Kastler entries (`borchers_wightman_hk_net`,
`borchers_wightman_hk_gap_transfer`) registered on 2026-11-12, which were never s919 witnesses.
The HK entries are excluded by assignment: they belong to decision
`s1060-hasmassgap-yes1-yes2`. The seven others are the set `L` below. The file fails to
compile unless the register still has nine entries, both excluded names are among them, and
each of the seven resolves to exactly one `axiom` declared in a `PhysProof` module.

## The instrument (one `run_cmd`)

1. **Table-free reverse walk.** Every constant not declared in an upstream library (Lean core,
   Std, Mathlib, Batteries, Aesop, Qq, ProofWidgets, Plausible, ImportGraph,
   LeanSearchClient, Cli, Lake) is a node. Its out-edges are the edges of
   `Lean.CollectAxioms.collect` in Lean v4.36.0-rc2: the constants of its type, of its value
   for a definition, theorem or opaque, and the constructors of an inductive. Reversing them and
   searching backwards from each non-standard axiom gives, for every node, the set of
   non-standard axioms it reaches. The walk reads only kernel constants; it never reads the
   per-module axiom tables that `collectAxioms` consults for imported constants (the tables at
   issue in leanprover/lean4#15226).
2. **Cross-check against the cached closure.** For every node, the walk's set is compared with
   `Lean.collectAxioms` minus `propext`, `Classical.choice`, `Quot.sound` and unsafe axioms.
   Every disagreement is printed (`MISMATCH`); none is filtered.
3. **Landing arithmetic.** If each axiom in `L` became a theorem (a `def` for the data axiom
   `OSHamiltonian_axiom`) of the same name and type whose proof's non-standard closure lies
   inside the closure of the axiom's own type (the sibling receipts record this for the six
   s919 witnesses and for the s1062 port of the transfer-matrix witness, the s919 file no
   longer compiling on Lean 4.36; the join script re-checks it against `ITEM` rows), the new
   closure of a declaration `c` is the walk's set for `c` minus `L`. The planted control
   below checks that formula on a landed twin by the kernel's own `collectAxioms`.

## Planted control (enforced; the file fails if any check fails)

`Planted.plantedAxiom` is a control axiom declared in this META file only. The walk must find
its users through a value (`plantedVal`, `plantedVal_eq`), through a constructor's type only
(`PlantedCarrier`, reached by the inductive-to-constructor edge, and `plantedUse`, whose type
names only the inductive), and must not reach `plantedFree`. On the constants of this file the
walk must agree with `collectAxioms` exactly. A mutant walk without the
inductive-to-constructor edge must miss `PlantedCarrier` and `plantedUse`, so the instrument
can fail. The landed twin (`Landed.*`, the same chain over a proved statement) must have the
`collectAxioms` closure the landing arithmetic predicts from the axiom version.

The same check runs on two members of `L` (`RealTwins.*`): `typeCheck_sound`'s exact type,
proved, must rest on exactly `PhysProof.Metatheory.IsDefEq` (its type closure, which the walk
predicts), and `OSHamiltonian_axiom`'s exact type, inhabited by the identity, on nothing beyond
the standard three.

## Ledgers

The `LEDGER` rows give the length of each in-tree axiom list of `PhysProof.Axioms` and the
members of `L` it names, read by evaluating the lists in this environment.

## Output

Tab-separated tagged lines on standard output (`ITEM`, `REACH`, `DEP`, `HEADLINE`, `CENSUS`,
`PROJECT_AXIOM`, `MISMATCH`, `PLANTED`, `TWIN`, `LEDGER`, ...), read by `join.py` in this
directory.

## What this file does not establish

* That a witness *lands*: no in-tree declaration changes here. Only two of the seven types are
  inhabited in this file (`RealTwins`); the other five witnesses are cited from the sibling jobs
  `META/s1062-degenerate-witness-reverify/` and `META/s1062-transfer-sqrt-reverify/`, which
  re-checked them on this toolchain (the transfer-matrix one as the s1062 port).
* Anything about constants a landing would add: the census numbers hold the constant set of
  `import PhysProof` fixed.
* Anything about the two Haag-Kastler entries.
* Coverage of constants that `getModuleIdxFor?` attributes to an upstream module although a
  project module also declares them (the repository census in
  `scripts/axiom-closure-census.py` attributes by first declaring module instead).
* A walk through upstream constants: a project declaration that reaches a non-standard axiom
  only through an upstream constant is invisible to the walk and shows as a `MISMATCH`.
-/

set_option autoImplicit false
set_option Elab.async false

namespace PhysProofMeta.DegenerateLandingImpact

open Lean Elab Command Meta

/-! ## Planted control (META only; `plantedAxiom` is never part of the build) -/

namespace Planted

/-- Control axiom planted in this META file. Every declaration that uses it says so. -/
axiom plantedAxiom : ∃ n : Nat, n = 7

/-- Direct user: the value names `plantedAxiom`. -/
noncomputable def plantedVal : Nat := Classical.choose plantedAxiom

/-- User through a value: rests on `plantedAxiom`. -/
theorem plantedVal_eq : plantedVal = 7 := Classical.choose_spec plantedAxiom

/-- Reaches `plantedAxiom` only through its constructor's type (`Fin plantedVal`). -/
inductive PlantedCarrier : Type
  | mk : Fin plantedVal → PlantedCarrier

/-- Its type names only the inductive, so it reaches `plantedAxiom` only through the
inductive-to-constructor edge. -/
def plantedUse : PlantedCarrier → Nat := fun _ => 0

/-- Unrelated to `plantedAxiom`: the walk must not reach it. -/
theorem plantedFree : (2 : Nat) + 2 = 4 := rfl

end Planted

/-! ## Landed twin: the same chain over a proved statement -/

namespace Landed

/-- The planted statement, proved: what `plantedAxiom` becomes when its witness lands. -/
theorem plantedLanded : ∃ n : Nat, n = 7 := ⟨7, rfl⟩

/-- Twin of `Planted.plantedVal`. -/
noncomputable def plantedVal : Nat := Classical.choose plantedLanded

/-- Twin of `Planted.plantedVal_eq`. -/
theorem plantedVal_eq : plantedVal = 7 := Classical.choose_spec plantedLanded

/-- Twin of `Planted.PlantedCarrier`. -/
inductive PlantedCarrier : Type
  | mk : Fin plantedVal → PlantedCarrier

/-- Twin of `Planted.plantedUse`. -/
def plantedUse : PlantedCarrier → Nat := fun _ => 0

end Landed

/-! ## Landed twins of two register axioms

Two members of `L` whose s919 witnesses are one-liners, proved here at the axiom's exact type
(`type_of%`) the way the s919 witnesses prove them, so the landing arithmetic is also checked
on real axioms: one whose type closure is empty and the one whose type closure is not. -/

namespace RealTwins

/-- `PhysProof.Metatheory.typeCheck_sound`'s exact type, proved as s919's
`typeCheck_sound_free` proves it: `typeCheck` is the constant `.outOfFuel` stub, so the
hypothesis `typeCheck env decl fuel = .accepted` is false. Its kernel closure contains the
project axiom `PhysProof.Metatheory.IsDefEq` (through `HasType`, which the statement names), so
it is deliberately not guarded by `assert_pure_kernel`; control C4 shows that guard fails. -/
theorem typeCheckSoundLanded : type_of% @PhysProof.Metatheory.typeCheck_sound := by
  intro env decl fuel h
  exact absurd h (by simp [PhysProof.Metatheory.typeCheck])

/-- `PhysProof.ReflPos.OSHamiltonian_axiom`'s exact type (a bare endofunction of each OS
Hilbert space), inhabited by the identity, as s919's `osHamiltonian_model` inhabits it. -/
def osHamiltonianLanded : type_of% @PhysProof.ReflPos.OSHamiltonian_axiom := fun _ v => v

end RealTwins

#print axioms RealTwins.typeCheckSoundLanded
#print axioms RealTwins.osHamiltonianLanded
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.RealTwins.osHamiltonianLanded

#print axioms Planted.plantedVal_eq
#print axioms Planted.plantedUse
#print axioms Landed.plantedLanded
#print axioms Landed.plantedVal_eq
#print axioms Landed.plantedUse

assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.Landed.plantedLanded
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.Landed.plantedVal
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.Landed.plantedVal_eq
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.Landed.plantedUse
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.Planted.plantedFree

example : Landed.plantedVal = 7 := Landed.plantedVal_eq
example : Planted.plantedUse (Planted.PlantedCarrier.mk ⟨0, by rw [Planted.plantedVal_eq]; omega⟩)
    = 0 := rfl

/-! ## The instrument -/

/-- Library roots the walk does not expand; a library cannot name a project constant. -/
def upstreamRoots : List Name :=
  [`Init, `Std, `Lean, `Mathlib, `Batteries, `Aesop, `Qq, `ProofWidgets, `Plausible,
    `ImportGraph, `LeanSearchClient, `Cli, `Lake]

/-- The out-edges `Lean.CollectAxioms.collect` follows from a constant (Lean v4.36.0-rc2).
`ctorEdges := false` drops the inductive-to-constructor edge: the control mutant. -/
def kernelEdges (ctorEdges : Bool) : ConstantInfo → Array Name
  | .axiomInfo v => v.type.getUsedConstants
  | .defnInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
  | .thmInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
  | .opaqueInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
  | .quotInfo _ => #[]
  | .ctorInfo v => v.type.getUsedConstants
  | .recInfo v => v.type.getUsedConstants
  | .inductInfo v => v.type.getUsedConstants ++ (if ctorEdges then v.ctors.toArray else #[])

/-- `propext`, `Classical.choice`, `Quot.sound`. -/
def isKernelThree (n : Name) : Bool :=
  n == ``propext || n == ``Classical.choice || n == ``Quot.sound

/-- Short tag for a constant's kind. -/
def kindTag : ConstantInfo → String
  | .axiomInfo _ => "axiom" | .defnInfo _ => "def" | .thmInfo _ => "theorem"
  | .opaqueInfo _ => "opaque" | .quotInfo _ => "quot" | .ctorInfo _ => "ctor"
  | .recInfo _ => "rec" | .inductInfo _ => "inductive"

/-- The walk: for every node, the sorted non-standard axioms it reaches. Nodes are the
constants for which `isNode` holds; seeds are the safe non-standard axioms among the nodes and
those named directly by a node. -/
def reverseWalk (consts : Array (Name × ConstantInfo)) (isNode : Name → Bool)
    (isSeedAxiom : Name → Bool) (ctorEdges : Bool) :
    Std.HashMap Name (Array Name) × Nat × Nat := Id.run do
  let mut rev : Std.HashMap Name (Array Name) := {}
  let mut seeds : Std.HashSet Name := {}
  let mut edges := 0
  for (n, ci) in consts do
    if isSeedAxiom n then seeds := seeds.insert n
    for d in kernelEdges ctorEdges ci do
      if isNode d || isSeedAxiom d then
        if isSeedAxiom d then seeds := seeds.insert d
        edges := edges + 1
        rev := rev.alter d fun | some a => some (a.push n) | none => some #[n]
  let mut walked : Std.HashMap Name (Array Name) := {}
  for s in seeds.toArray.qsort Name.lt do
    let mut seen : Std.HashSet Name := ({} : Std.HashSet Name).insert s
    let mut todo : Array Name := #[s]
    while !todo.isEmpty do
      let c := todo.back!
      todo := todo.pop
      for p in rev.getD c #[] do
        unless seen.contains p do
          seen := seen.insert p
          todo := todo.push p
    for c in seen do
      walked := walked.alter c fun | some a => some (a.push s) | none => some #[s]
  return (walked.map fun _ a => a.qsort Name.lt, seeds.size, edges)

/-- Comma-separated names. -/
def csv (xs : Array Name) : String := ",".intercalate (xs.toList.map toString)

assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.upstreamRoots
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.kernelEdges
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.isKernelThree
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.kindTag
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.reverseWalk
assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.csv

run_cmd do
  let env := (← getEnv).setExporting false
  let out ← IO.mkRef (#[] : Array String)
  let emit (s : String) : CommandElabM Unit := out.modify (·.push s)
  let row (xs : List String) : String := "\t".intercalate xs
  let modOf (n : Name) : Name := match env.getModuleIdxFor? n with
    | some i => env.header.moduleNames[i.toNat]!
    | none => env.header.mainModule
  let isUp (n : Name) : Bool := match env.getModuleIdxFor? n with
    | some i => upstreamRoots.contains (env.header.moduleNames[i.toNat]!).getRoot
    | none => false
  let isLocal (n : Name) : Bool := (env.getModuleIdxFor? n).isNone
  let isProject (n : Name) : Bool := (modOf n).getRoot == `PhysProof && !isLocal n
  let isSeedAxiom (n : Name) : Bool := match env.find? n with
    | some ci@(.axiomInfo _) => !isKernelThree n && !ci.isUnsafe
    | _ => false
  -- 1. The register, read from the environment.
  let items := PhysProof.Axioms.degenerateStatementItems
  unless items.length == 9 && PhysProof.Axioms.degenerateStatementCount == 9 do
    throwError "register drift: {items.length} entries, expected 9"
  let hk : List String := ["borchers_wightman_hk_net", "borchers_wightman_hk_gap_transfer"]
  unless hk.all items.contains do throwError "an excluded HK name is not in the register"
  let lShort := items.filter (!hk.contains ·)
  unless lShort.length == 7 do throwError "expected 7 non-HK entries, got {lShort.length}"
  emit s!"REGISTER\t{items.length}\t{",".intercalate items}"
  emit s!"EXCLUDED\t{",".intercalate hk}"
  -- 2. Nodes and the walk.
  let mut consts : Array (Name × ConstantInfo) := #[]
  for (n, ci) in env.constants.map₁.toList do
    unless isUp n do consts := consts.push (n, ci)
  for (n, ci) in env.constants.map₂.toList do consts := consts.push (n, ci)
  let isNode (n : Name) : Bool := (env.find? n).isSome && !isUp n
  let (walked, nSeeds, nEdges) := reverseWalk consts isNode isSeedAxiom true
  let (walkedMutant, _, _) := reverseWalk consts isNode isSeedAxiom false
  let projectConsts := consts.filter (isProject ·.1)
  emit s!"GRAPH\t{consts.size}\t{projectConsts.size}\t{nSeeds}\t{nEdges}"
  -- 3. Resolve the seven names to axioms.
  let lastIs (s : String) : Name → Bool | .str _ t => t == s | _ => false
  let mut lFull : Array Name := #[]
  for s in lShort do
    let hits := projectConsts.filter (lastIs s ·.1)
    let axs := hits.filter fun (_, ci) => ci matches .axiomInfo _
    unless axs.size == 1 do
      throwError "{s}: {axs.size} project axioms with this last component, expected 1"
    lFull := lFull.push axs[0]!.1
    for (n, ci) in hits do
      unless ci matches .axiomInfo _ do emit s!"HOMONYM\t{s}\t{n}\t{kindTag ci}"
  let inL (n : Name) : Bool := lFull.contains n
  -- 4. Cached closures (`collectAxioms`) for every node, and the comparison.
  let cached ← liftCoreM do
    let mut m : Std.HashMap Name (Array Name) := {}
    for (n, _) in consts do
      let axs ← collectAxioms n
      let extra := axs.filter fun a =>
        !isKernelThree a && !((env.find? a).any (·.isUnsafe))
      m := m.insert n (extra.qsort Name.lt)
    return m
  let mut mismatches := 0
  let mut mismatchesProject := 0
  for (n, _) in consts do
    let w := walked.getD n #[]
    let c := cached.getD n #[]
    unless w == c do
      mismatches := mismatches + 1
      if isProject n then mismatchesProject := mismatchesProject + 1
      emit <| row ["MISMATCH", s!"{n}", s!"{modOf n}", csv (w.filter (!c.contains ·)),
        csv (c.filter (!w.contains ·))]
  emit s!"MISMATCH_TOTAL\t{mismatches}\t{mismatchesProject}\t{consts.size}"
  -- 5. Per-axiom rows.
  for (s, a) in lShort.toArray.zip lFull do
    let some ci := env.find? a | throwError "lost {a}"
    let isP ← liftTermElabM <| Meta.isProp ci.type
    let typeAxs := (walked.getD a #[]).filter (· != a)
    emit <| row ["ITEM", s, s!"{a}", s!"{modOf a}", if isP then "prop" else "data",
      s!"{ci.levelParams.length}", csv typeAxs, csv (cached.getD a #[])]
    let reachW := projectConsts.filter fun (n, _) => n != a && (walked.getD n #[]).contains a
    let reachC := projectConsts.filter fun (n, _) => n != a && (cached.getD n #[]).contains a
    let wN := reachW.map (·.1)
    let cN := reachC.map (·.1)
    emit <| row ["REACH", s!"{a}", s!"{wN.size}", s!"{cN.size}",
      csv (wN.filter (!cN.contains ·)), csv (cN.filter (!wN.contains ·))]
  -- 6. Every project node that reaches `L` (walk or cache), with both closures.
  for (n, ci) in projectConsts do
    let w := walked.getD n #[]
    let c := cached.getD n #[]
    if w.any inL || c.any inL then
      emit s!"DEP\t{n}\t{modOf n}\t{kindTag ci}\t{csv w}\t{csv c}"
  -- 7. Census numbers before and after the landing arithmetic (project constants only).
  let mut pure0 := 0
  let mut pure1 := 0
  for (n, _) in projectConsts do
    let w := walked.getD n #[]
    if w.isEmpty then pure0 := pure0 + 1
    if (w.filter (!inL ·)).isEmpty then pure1 := pure1 + 1
  let total := projectConsts.size
  emit <| row ["CENSUS", s!"{total}", s!"{pure0}", s!"{total - pure0}", s!"{pure1}",
    s!"{total - pure1}"]
  -- 8. Project axioms (the native_decide auxiliaries counted apart).
  let isNative (n : Name) : Bool := n.components.any (· == `_native)
  let projAxioms := (projectConsts.filter fun (n, ci) => ci matches .axiomInfo _ && !isNative n)
    |>.map (·.1) |>.qsort Name.lt
  let nativeCount :=
    (projectConsts.filter fun (n, ci) => ci matches .axiomInfo _ && isNative n).size
  emit s!"PROJECT_AXIOMS\t{projAxioms.size}\t{nativeCount}"
  for a in projAxioms do emit s!"PROJECT_AXIOM\t{a}\t{modOf a}\t{csv (cached.getD a #[])}"
  -- 9. The headline names, read from the ledger source.
  let ledger ← IO.FS.readFile "PhysProof/Validation/HeadlineScopeLedger.lean"
  let mut heads : Array Name := #[]
  for line in ledger.splitOn "\n" do
    if line.startsWith "headline_scope " then
      let tok := ((line.drop "headline_scope ".length).takeWhile (· != ' ')).toString
      let nm := tok.toName
      unless heads.contains nm do heads := heads.push nm
  unless heads.size == 26 do throwError "expected 26 headline names, read {heads.size}"
  for h in heads do
    unless (env.find? h).isSome do throwError "headline {h} not in the environment"
    emit s!"HEADLINE\t{h}\t{csv (walked.getD h #[])}\t{csv (cached.getD h #[])}"
  -- 10. Planted control checks.
  let pre := `PhysProofMeta.DegenerateLandingImpact
  let planted := pre ++ `Planted.plantedAxiom
  let mustReach : List Name := [`Planted.plantedVal, `Planted.plantedVal_eq,
    `Planted.PlantedCarrier, `Planted.PlantedCarrier.mk, `Planted.plantedUse]
  let ctorOnly : List Name := [`Planted.PlantedCarrier, `Planted.plantedUse]
  for m in mustReach do
    unless (walked.getD (pre ++ m) #[]).contains planted do throwError "walk missed {m}"
  if (walked.getD (pre ++ `Planted.plantedFree) #[]).contains planted then
    throwError "walk reached plantedFree"
  for m in ctorOnly do
    if (walkedMutant.getD (pre ++ m) #[]).contains planted then
      throwError "mutant walk (no constructor edge) still reached {m}: the control is void"
  let locals := consts.filter (isLocal ·.1)
  for (n, _) in locals do
    unless walked.getD n #[] == cached.getD n #[] do
      throwError "walk and collectAxioms disagree on local {n}"
  let reachPlanted := (locals.filter fun (n, _) => (walked.getD n #[]).contains planted).size
  let mutantMissed := locals.filter fun (n, _) =>
    (walked.getD n #[]).contains planted && !(walkedMutant.getD n #[]).contains planted
  emit s!"PLANTED\treach\t{reachPlanted}\tmutant_missed\t{csv (mutantMissed.map (·.1))}"
  let twins : List (Name × Name) := [(`Planted.plantedVal, `Landed.plantedVal),
    (`Planted.plantedVal_eq, `Landed.plantedVal_eq),
    (`Planted.PlantedCarrier, `Landed.PlantedCarrier),
    (`Planted.plantedUse, `Landed.plantedUse)]
  for (p, l) in twins do
    let predicted := (walked.getD (pre ++ p) #[]).filter (· != planted)
    let actual := cached.getD (pre ++ l) #[]
    unless predicted == actual do
      throwError "landing arithmetic failed on {p}: predicted {predicted}, landed twin {actual}"
    emit <| row ["PLANTED", "twin", s!"{p}", csv (walked.getD (pre ++ p) #[]), "predicted",
      csv predicted, "landed", csv actual]
  -- 11. Landing arithmetic on the two real landed twins.
  let realTwins : List (Name × Name) :=
    [(`PhysProof.Metatheory.typeCheck_sound, pre ++ `RealTwins.typeCheckSoundLanded),
     (`PhysProof.ReflPos.OSHamiltonian_axiom, pre ++ `RealTwins.osHamiltonianLanded)]
  for (a, t) in realTwins do
    let predicted := (walked.getD a #[]).filter (· != a)
    let actual := cached.getD t #[]
    unless predicted == actual do
      throwError "landing arithmetic failed on {a}: predicted {predicted}, landed twin {actual}"
    emit <| row ["TWIN", s!"{a}", s!"{t}", csv predicted, csv actual]
  -- 12. In-tree axiom ledgers: length and the members of `L` each one lists.
  let ledgers : List (String × List String) :=
    [("degenerateStatementItems", PhysProof.Axioms.degenerateStatementItems),
     ("allLiveAxiomItems", PhysProof.Axioms.allLiveAxiomItems),
     ("unlistedLiveAxiomItems", PhysProof.Axioms.unlistedLiveAxiomItems),
     ("constructiveQftUnlistedAxioms", PhysProof.Axioms.constructiveQftUnlistedAxioms),
     ("lieGutUnlistedAxioms", PhysProof.Axioms.lieGutUnlistedAxioms),
     ("gaugePrivateUnlistedAxioms", PhysProof.Axioms.gaugePrivateUnlistedAxioms),
     ("metatheoryUnlistedAxioms", PhysProof.Axioms.metatheoryUnlistedAxioms),
     ("foundationsUnlistedAxioms", PhysProof.Axioms.foundationsUnlistedAxioms),
     ("mathlibDebtItems", PhysProof.Axioms.mathlibDebtItems),
     ("activeMathlibDebtItems", PhysProof.Axioms.activeMathlibDebtItems),
     ("retiredMathlibDebtItems", PhysProof.Axioms.retiredMathlibDebtItems),
     ("frontierResearchItems", PhysProof.Axioms.frontierResearchItems),
     ("activeFrontierResearchItems", PhysProof.Axioms.activeFrontierResearchItems)]
  for (nm, xs) in ledgers do
    emit <| row ["LEDGER", nm, s!"{xs.length}", ",".intercalate (xs.filter lShort.contains)]
  for line in ← out.get do IO.println line

end PhysProofMeta.DegenerateLandingImpact
