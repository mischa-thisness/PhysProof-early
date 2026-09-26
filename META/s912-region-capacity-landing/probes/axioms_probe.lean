import PhysProof.Foundations.QuantumDarwinism.RegionCapacity
/-! s912 axioms probe: every declaration of the three new modules, plus the five
DiagonalEntropy additions, must rest on exactly [propext, Classical.choice, Quot.sound]
(or a subset). Enumerates the environment by module, so nothing is missed by hand. -/
open Lean Elab Command

run_cmd do
  let env ← getEnv
  let mods : List Name := [`PhysProof.Physics.Quantum.DirichletBox,
    `PhysProof.Foundations.QuantumDarwinism.DiagonalEnergy,
    `PhysProof.Foundations.QuantumDarwinism.RegionCapacity]
  let modIdxs := mods.filterMap fun m => env.getModuleIdx? m
  let extra : List Name := [`PhysProof.QuantumDarwinism.casBroadcastH_arakiLieb,
    `PhysProof.QuantumDarwinism.casBroadcastH_cap, `PhysProof.QuantumDarwinism.casBroadcastH_ne,
    `PhysProof.QuantumDarwinism.casBroadcastH_minSufficientFraction,
    `PhysProof.QuantumDarwinism.casBroadcastH_redundancy]
  let standard : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut names : Array Name := #[]
  for (n, _) in env.constants.map₁.toList do
    if n.isInternal then continue
    match env.getModuleIdxFor? n with
    | some i => if modIdxs.contains i then names := names.push n
    | none => pure ()
  names := names ++ extra.toArray
  let mut bad : Nat := 0
  let mut exact3 : Nat := 0
  let sorted := names.qsort (fun a b => a.toString < b.toString)
  for n in sorted do
    let axs ← liftCoreM <| collectAxioms n
    let ex := axs.toList.filter (fun a => !standard.contains a)
    if !ex.isEmpty then
      bad := bad + 1
      logInfo m!"NONSTANDARD {n}: {axs.toList}"
    else if axs.size == 3 then exact3 := exact3 + 1
    logInfo m!"{n}: {axs.toList}"
  logInfo m!"SUMMARY: {sorted.size} declarations scanned, {bad} with non-standard axioms, {exact3} with exactly the 3 standard axioms"
