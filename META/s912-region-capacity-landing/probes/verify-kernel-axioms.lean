import PhysProof
open Lean Elab Command

/-! verify-kernel: independent axiom audit of the s912 landing (root environment). -/

-- (1) env walk: every constant whose defining module is one of the three new modules or
-- DiagonalEntropy (whole module, old + new), with ConstantInfo kind + transitive axioms.
run_cmd do
  let env ← getEnv
  let mods : List Name := [`PhysProof.Physics.Quantum.DirichletBox,
    `PhysProof.Foundations.QuantumDarwinism.DiagonalEnergy,
    `PhysProof.Foundations.QuantumDarwinism.RegionCapacity,
    `PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy]
  let standard : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut total := 0
  let mut bad : Array String := #[]
  let mut kinds : Std.HashMap String Nat := {}
  let mut perMod : Std.HashMap Name Nat := {}
  for (n, ci) in env.constants.map₁.toList do
    match env.getModuleIdxFor? n with
    | none => pure ()
    | some idx =>
      let m := env.header.moduleNames[idx.toNat]!
      if mods.contains m then
        total := total + 1
        perMod := perMod.insert m (perMod.getD m 0 + 1)
        let k := match ci with
          | .axiomInfo _ => "AXIOM" | .defnInfo _ => "defn" | .thmInfo _ => "thm"
          | .opaqueInfo _ => "OPAQUE" | .quotInfo _ => "quot" | .inductInfo _ => "induct"
          | .ctorInfo _ => "ctor" | .recInfo _ => "rec"
        kinds := kinds.insert k (kinds.getD k 0 + 1)
        let axs ← liftCoreM <| collectAxioms n
        let extra := axs.toList.filter (fun a => !standard.contains a)
        if !extra.isEmpty || k == "AXIOM" || k == "OPAQUE" then
          bad := bad.push s!"{n} [{k}] extra={extra}"
  logInfo m!"ENVWALK total={total} perModule={perMod.toList} kinds={kinds.toList} bad={bad.size}"
  for b in bad do logInfo m!"BAD {b}"

-- (2) implemented_by / extern attributes on any constant of the new modules
run_cmd do
  let env ← getEnv
  let mods : List Name := [`PhysProof.Physics.Quantum.DirichletBox,
    `PhysProof.Foundations.QuantumDarwinism.DiagonalEnergy,
    `PhysProof.Foundations.QuantumDarwinism.RegionCapacity]
  let mut hits : Array Name := #[]
  for (n, _) in env.constants.map₁.toList do
    match env.getModuleIdxFor? n with
    | none => pure ()
    | some idx =>
      if mods.contains env.header.moduleNames[idx.toNat]! then
        if (Compiler.getImplementedBy? env n).isSome || isExtern env n then hits := hits.push n
  logInfo m!"IMPLBY_EXTERN hits={hits}"

-- (3) explicit #print axioms for every one of the 72 diff-enumerated names
#print axioms PhysProof.QuantumDarwinism.casBroadcastH_arakiLieb
#print axioms PhysProof.QuantumDarwinism.casBroadcastH_cap
#print axioms PhysProof.QuantumDarwinism.casBroadcastH_minSufficientFraction
#print axioms PhysProof.QuantumDarwinism.casBroadcastH_ne
#print axioms PhysProof.QuantumDarwinism.casBroadcastH_redundancy
#print axioms PhysProof.QuantumDarwinism.casBroadcastSetupH_ρ_S
#print axioms PhysProof.QuantumDarwinism.chordDual
#print axioms PhysProof.QuantumDarwinism.chordResonator
#print axioms PhysProof.QuantumDarwinism.chordSingle
#print axioms PhysProof.QuantumDarwinism.chordSingle_ω
#print axioms PhysProof.const_of_hasDerivAt_zero
#print axioms PhysProof.QuantumDarwinism.crossEntropy_gibbsTwo
#print axioms PhysProof.QuantumDarwinism.diagonalOp_eq_diagRealOp
#print axioms PhysProof.QuantumDarwinism.diagonal_weight
#print axioms PhysProof.QuantumDarwinism.diagRealOp
#print axioms PhysProof.QuantumDarwinism.diagRealOp_apply
#print axioms PhysProof.QuantumDarwinism.diagRealOp_basisFun
#print axioms PhysProof.QuantumDarwinism.diluteDist
#print axioms PhysProof.QuantumDarwinism.diluteDist_not_regime
#print axioms PhysProof.DirichletEigenmode
#print axioms PhysProof.DirichletEigenmode.freq_ge
#print axioms PhysProof.DirichletEigenmode.quantized
#print axioms PhysProof.dirichlet_mode_quantized
#print axioms PhysProof.dirichlet_mode_wavenumber_ge
#print axioms PhysProof.QuantumDarwinism.DualRail
#print axioms PhysProof.QuantumDarwinism.dualRail_dilute_holds
#print axioms PhysProof.QuantumDarwinism.dualRailEnergy
#print axioms PhysProof.QuantumDarwinism.DualRail.energy_ge
#print axioms PhysProof.QuantumDarwinism.DualRail.energy_ge_len
#print axioms PhysProof.QuantumDarwinism.dualRail_geometry_not_binding
#print axioms PhysProof.QuantumDarwinism.DualRail.ham
#print axioms PhysProof.QuantumDarwinism.dualRail_leak_breaks
#print axioms PhysProof.QuantumDarwinism.dualRail_objectivity
#print axioms PhysProof.QuantumDarwinism.dualRail_objectivity_record
#print axioms PhysProof.QuantumDarwinism.energyExp
#print axioms PhysProof.QuantumDarwinism.energyExp_diag
#print axioms PhysProof.QuantumDarwinism.energyExp_diagonal
#print axioms PhysProof.QuantumDarwinism.energy_floor_diag
#print axioms PhysProof.QuantumDarwinism.gibbs_correction_small
#print axioms PhysProof.QuantumDarwinism.gibbsTwo
#print axioms PhysProof.QuantumDarwinism.hBek_dualRail
#print axioms PhysProof.QuantumDarwinism.hBek_dualRail_casimir
#print axioms PhysProof.QuantumDarwinism.hBek_singleRail
#print axioms PhysProof.QuantumDarwinism.hBek_singleRail_gibbs
#print axioms PhysProof.QuantumDarwinism.hBek_singleRail_uniform_casimir
#print axioms PhysProof.QuantumDarwinism.H_diluteDist_ge
#print axioms PhysProof.QuantumDarwinism.H_diluteDist_pos
#print axioms PhysProof.QuantumDarwinism.H_le_gibbs
#print axioms PhysProof.QuantumDarwinism.H_two_le_log_two
#print axioms PhysProof.QuantumDarwinism.log_two_le_pi_sq
#print axioms PhysProof.QuantumDarwinism.log_two_le_pi_sq_half
#print axioms PhysProof.QuantumDarwinism.occupationHam
#print axioms PhysProof.QuantumDarwinism.pi_sq_lt_9_9225
#print axioms PhysProof.QuantumDarwinism.Resonator
#print axioms PhysProof.QuantumDarwinism.Resonator.floor
#print axioms PhysProof.sin_deriv2
#print axioms PhysProof.QuantumDarwinism.SingleRail
#print axioms PhysProof.QuantumDarwinism.singleRail_dilute_breaks
#print axioms PhysProof.QuantumDarwinism.singleRailEnergy
#print axioms PhysProof.QuantumDarwinism.singleRailEnergy_eq
#print axioms PhysProof.QuantumDarwinism.singleRail_leak_breaks
#print axioms PhysProof.QuantumDarwinism.singleRail_objectivity
#print axioms PhysProof.QuantumDarwinism.singleRail_objectivity_corrected
#print axioms PhysProof.QuantumDarwinism.singleRail_objectivity_uniform
#print axioms PhysProof.QuantumDarwinism.singleRail_uniform_geometry_not_binding
#print axioms PhysProof.QuantumDarwinism.SingleRail.ω
#print axioms PhysProof.QuantumDarwinism.SingleRail.ω_ge
#print axioms PhysProof.QuantumDarwinism.SingleRail.ω_ge_len
#print axioms PhysProof.sinMode
#print axioms PhysProof.sinMode_abs_k
#print axioms PhysProof.QuantumDarwinism.sum_diag_weights
#print axioms PhysProof.QuantumDarwinism.sum_floor
