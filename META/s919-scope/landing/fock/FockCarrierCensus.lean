import PhysProof

set_option autoImplicit false

/-!
s919 landing (fock): library-wide census of the declarations whose axiom closure
contains any of the five FockSpace private axioms retired by this patch, measured on
the current (pristine) built oleans. Because each retired name becomes a theorem whose
own closure is exactly `[propext, Classical.choice, Quot.sound]` (measured in
FockSpacePatched.lean), a carrier's post-retirement closure is its present closure
minus the five names; "becomes pure" means that residual is the kernel three.
-/

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let targets : List String :=
    ["PhysProof.bosonGramPerm_cons_laplace", "PhysProof.fermionDualMapExt",
     "PhysProof.fermionDualMapExt_ιMulti", "PhysProof.fermionDualMapExt_add",
     "PhysProof.fermionDualMapExt_smul"]
  let isT (a : Name) : Bool := targets.contains (privateToUserName a).toString
  let kernel : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mods := env.header.moduleNames
  -- the five axioms must exist as axioms (positive control)
  let found : Array Name := env.constants.fold (fun acc n ci =>
    match ci with
    | .axiomInfo _ => if isT n then acc.push n else acc
    | _ => acc) #[]
  logInfo m!"CONTROL target axioms present: {found.size} {found}"
  let names : Array Name := env.constants.fold (fun acc n _ =>
    match env.getModuleIdxFor? n with
    | some i => if (mods[i.toNat]!).getRoot == `PhysProof then acc.push n else acc
    | none => acc) #[]
  let mut carriers : Nat := 0
  let mut pure : Nat := 0
  let mut perMod : Std.HashMap Name (Nat × Nat) := {}
  let mut perAx : Std.HashMap Name Nat := {}
  let mut residuals : Std.HashMap String Nat := {}
  let mut publicPure : Array Name := #[]
  let mut outside : Array (Name × Bool) := #[]
  for n in names do
    let axs ← collectAxioms n
    let hit := axs.filter isT
    if hit.isEmpty then continue
    carriers := carriers + 1
    for a in hit do
      let k := privateToUserName a
      perAx := perAx.insert k ((perAx.getD k 0) + 1)
    let residual := axs.filter (fun a => !kernel.contains a && !isT a)
    let m := mods[(env.getModuleIdxFor? n).get!.toNat]!
    if m != `PhysProof.Physics.QFT.FreeField.FockSpace then
      outside := outside.push (privateToUserName n, residual.isEmpty)
    let (c, p) := perMod.getD m (0, 0)
    if residual.isEmpty then
      pure := pure + 1
      perMod := perMod.insert m (c + 1, p + 1)
      if !isPrivateName n && !n.isInternalDetail then publicPure := publicPure.push n
    else
      perMod := perMod.insert m (c + 1, p)
      let key := toString (residual.toList.map privateToUserName)
      residuals := residuals.insert key ((residuals.getD key 0) + 1)
  logInfo m!"CENSUS PhysProof constants scanned: {names.size}; carriers of the five: \
    {carriers}; become pure kernel: {pure}; keep other axioms: {carriers - pure}"
  logInfo m!"PERAXIOM {perAx.toList}"
  logInfo m!"PERMODULE (module, carriers, become-pure): {perMod.toList.map fun (m, c, p) => (m, c, p)}"
  logInfo m!"RESIDUALS (other axioms kept, count): {residuals.toList}"
  logInfo m!"OUTSIDE (name, becomes-pure) ({outside.size}): {outside.toList}"
  logInfo m!"PUBLICPURE ({publicPure.size}): {publicPure.toList}"
