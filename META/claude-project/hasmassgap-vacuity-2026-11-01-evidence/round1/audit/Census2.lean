import PhysProof
open Lean Meta Elab Command

/-! Lens-4 independent census. Controls below are planted to check the instrument reaches
value-only uses, private names, abstracted proof terms, instances, structure fields. -/
namespace Ctl
open PhysProof
-- value-only use in a theorem
theorem ctl_value_only : True := by
  have _ := @HKTheory.hasMassGap.{0,0}
  trivial
-- private theorem, value-only
private theorem ctl_private : True := by
  have _ := @HKTheory.hasMassGap.{0,0}
  trivial
-- proof mentioning inside abstracted aux
theorem ctl_abstract (hk : HKTheory.{0,0}) : True ∧ True :=
  ⟨by have _ := hk.hasMassGap 1; trivial, trivial⟩
-- instance
instance ctl_inst : Nonempty (HKTheory.{0,0} → ℝ → Prop) := ⟨HKTheory.hasMassGap⟩
-- structure field; the structure's own type does NOT mention the target
structure CtlS (hk : HKTheory.{0,0}) where
  gap : hk.hasMassGap 1
-- user of the structure only
def ctl_user_of_struct (hk : HKTheory.{0,0}) : Prop := CtlS hk
-- class field through an inductive with no ctor mention (Prop-indexed)
inductive CtlI : Prop where
  | mk (h : HKTheory.hasMassGap.{0,0} = HKTheory.hasMassGap.{0,0}) : CtlI
def ctl_user_of_ind : Prop := CtlI
end Ctl

def mentionsAny (names : NameSet) (e : Expr) : Bool :=
  (e.find? fun x => match x with
    | .const n _ => names.contains n
    | _ => false).isSome

def ctorsOf (ci : ConstantInfo) : List Name :=
  match ci with
  | .inductInfo v => v.ctors
  | _ => []

elab "#hk_census2" : command => do
  let env ← getEnv
  let targets : List Name :=
    [`PhysProof.HKTheory.hasMassGap, `PhysProof.HKTheory.hasCausallyCompleteMassGap,
     `PhysProof.borchers_wightman_hk_net, `PhysProof.borchers_wightman_hk_gap_transfer]
  for t in targets do
    logInfo m!"exists {t}: {env.contains t}"
  let mut closure : NameSet := NameSet.empty
  for t in targets do closure := closure.insert t
  let allAux := env.constants.fold (init := #[]) fun acc n ci => acc.push (n, ci)
  logInfo m!"total constants {allAux.size}"
  let mut changed := true
  let mut iters := 0
  while changed && iters < 40 do
    changed := false
    iters := iters + 1
    for (n, ci) in allAux do
      if closure.contains n then continue
      -- every constant kind: type, value of def/thm/opaque, and for inductives each ctor
      let valHit : Bool := match ci with
        | .defnInfo v => mentionsAny closure v.value
        | .thmInfo v => mentionsAny closure v.value
        | .opaqueInfo v => mentionsAny closure v.value
        | _ => false
      let indHit := (ctorsOf ci).any closure.contains
      if mentionsAny closure ci.type || valHit || indHit then
        closure := closure.insert n
        changed := true
  let names := closure.toList.toArray.qsort (·.toString < ·.toString)
  let mut lines : Array String := #[]
  for n in names do
    let mod := match env.getModuleIdxFor? n with
      | some i => env.header.moduleNames[i.toNat]!.toString
      | none => "THIS_FILE"
    let kind := match env.find? n with
      | some (.thmInfo _) => "thm"
      | some (.defnInfo _) => "def"
      | some (.axiomInfo _) => "axiom"
      | some (.opaqueInfo _) => "opaque"
      | some (.inductInfo _) => "ind"
      | some (.ctorInfo _) => "ctor"
      | some (.recInfo _) => "rec"
      | some (.quotInfo _) => "quot"
      | none => "none"
    lines := lines.push s!"{kind}\t{n}\t{mod}\tinternal={n.isInternal}"
  IO.FS.writeFile "Census2_closure.tsv" (String.intercalate "\n" lines.toList ++ "\n")
  logInfo m!"closure size {names.size} after {iters} iterations"
  -- every constant ending in a mass-gap component, for disambiguation
  let mut gapNames : Array String := #[]
  for (n, ci) in allAux do
    match n with
    | .str _ s =>
      if s == "hasMassGap" || s == "hasCausallyCompleteMassGap" || s == "HasMassGap" then
        let mod := match env.getModuleIdxFor? n with
          | some i => env.header.moduleNames[i.toNat]!.toString
          | none => "THIS_FILE"
        gapNames := gapNames.push s!"{n}\t{mod}"
    | _ => pure ()
    let _ := ci
  IO.FS.writeFile "Census2_gapnames.tsv" (String.intercalate "\n" (gapNames.qsort (· < ·)).toList ++ "\n")
  -- every constant in PhysProof whose TYPE mentions HKTheory (HK-level users in any form)
  let hk := NameSet.empty.insert `PhysProof.HKTheory
  let mut hkUsers : Array String := #[]
  for (n, ci) in allAux do
    if n.isInternal then continue
    if !(`PhysProof).isPrefixOf n && !(`Ctl).isPrefixOf n then continue
    let inV := match ci with
      | .defnInfo v => mentionsAny hk v.value
      | .thmInfo v => mentionsAny hk v.value
      | .opaqueInfo v => mentionsAny hk v.value
      | _ => false
    if mentionsAny hk ci.type || inV then
      let mod := match env.getModuleIdxFor? n with
        | some i => env.header.moduleNames[i.toNat]!.toString
        | none => "THIS_FILE"
      hkUsers := hkUsers.push s!"{n}\t{mod}"
  IO.FS.writeFile "Census2_hkusers.tsv" (String.intercalate "\n" (hkUsers.qsort (· < ·)).toList ++ "\n")
  logInfo m!"HKTheory mentioning constants {hkUsers.size}"

#hk_census2
