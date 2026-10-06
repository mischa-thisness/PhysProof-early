import PhysProof

set_option autoImplicit false

/-!
fock-check: an independent library-wide census of carriers of the five FockSpace
private axioms, by a memoised DFS over `getUsedConstants` (NOT `collectAxioms`, whose
imported-declaration answers come from the per-olean axiom extension). Counts PhysProof
constants that reach any of the five, per module; then, for those carriers only,
`collectAxioms` gives the residual (non-kernel, non-five) axioms.
-/

namespace FockCheckCensus
open Lean

def fiveUser : List Name :=
  [`PhysProof.bosonGramPerm_cons_laplace, `PhysProof.fermionDualMapExt,
   `PhysProof.fermionDualMapExt_ιMulti, `PhysProof.fermionDualMapExt_add,
   `PhysProof.fermionDualMapExt_smul]

def isFive (n : Name) : Bool :=
  isPrivateName n && fiveUser.contains (privateToUserName n)

partial def reach (env : Environment) (n : Name) :
    StateM (Std.HashMap Name Bool) Bool := do
  if let some b := (← get).get? n then return b
  modify (·.insert n false)
  let r ← do
    if isFive n then pure true else
    match env.find? n with
    | none => pure false
    | some ci =>
      let mut cs : Array Name := ci.type.getUsedConstants
      match ci with
      | .defnInfo v => cs := cs ++ v.value.getUsedConstants
      | .thmInfo v => cs := cs ++ v.value.getUsedConstants
      | .opaqueInfo v => cs := cs ++ v.value.getUsedConstants
      | .inductInfo v => cs := cs ++ v.ctors.toArray
      | _ => pure ()
      let mut hit := false
      for c in cs do
        if ← reach env c then
          hit := true
          break
      pure hit
  modify (·.insert n r)
  return r

end FockCheckCensus

open Lean Elab Command FockCheckCensus in
run_cmd do
  let env ← getEnv
  let mods := env.header.moduleNames
  let kernel : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let names : Array Name := env.constants.fold (fun acc n _ =>
    match env.getModuleIdxFor? n with
    | some i => if (mods[i.toNat]!).getRoot == `PhysProof then acc.push n else acc
    | none => acc) #[]
  let present := names.filter isFive
  let mut memo : Std.HashMap Name Bool := {}
  let mut carriers : Array Name := #[]
  for n in names do
    let (b, m) := (reach env n).run memo
    memo := m
    if b then carriers := carriers.push n
  let mut perMod : Std.HashMap Name (Nat × Nat) := {}
  let mut keep : Array String := #[]
  for n in carriers do
    let axs ← collectAxioms n
    let residual := axs.filter (fun a => !kernel.contains a && !isFive a)
    let md := mods[(env.getModuleIdxFor? n).get!.toNat]!
    let (c, p) := perMod.getD md (0, 0)
    perMod := perMod.insert md (c + 1, if residual.isEmpty then p + 1 else p)
    if !residual.isEmpty then keep := keep.push (toString (privateToUserName n))
  logInfo (toString s!"INDEP scanned={names.size} fivePresent={present.size} \
    carriers={carriers.size}")
  logInfo (toString s!"INDEP perModule(carriers,becomePure)={perMod.toList}")
  logInfo (toString s!"INDEP keepOther({keep.size})={keep.toList}")
