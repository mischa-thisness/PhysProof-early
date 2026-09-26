import PhysProof
open Lean Meta Elab Command

/-! verify-integration probe: every constant whose home module is BorelGradeCalculus
    (public, private, auxiliary, including compiler/equation aux) has an axiom closure
    inside {propext, Classical.choice, Quot.sound}. Imports the ROOT so collisions
    across the whole library would already have failed at import. -/
#eval show CommandElabM Unit from do
  let env ← getEnv
  let modName := `PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
  let some modIdx := env.getModuleIdx? modName | throwError "module not found"
  let ok : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut bad : Array (Name × Array Name) := #[]
  let mut n := 0
  let mut privs := 0
  let mut names : Array Name := #[]
  for (nm, _ci) in env.constants.map₁.toList do
    if env.getModuleIdxFor? nm == some modIdx then
      n := n + 1
      if isPrivateName nm then privs := privs + 1
      names := names.push nm
      let axs ← liftCoreM (collectAxioms nm)
      let extra := axs.filter (fun a => a ∉ ok)
      if extra.size > 0 then bad := bad.push (nm, extra)
  logInfo m!"module constants={n} private={privs} bad={bad.size}: {bad}"
  let newNames := [`offDiagIntegralB_self, `inner_offDiagOpB_self,
    `integral_scalarPVMMeasureB_tendsto_of_dominated, `offDiagIntegralB_tendsto_of_dominated,
    `offDiagOpB_tendsto_weak, `offDiagOpB_congr, `proj_idemB, `proj_mul_complB, `proj_compl_mulB,
    `offDiagOpB_proj_sandwich, `offDiagOpB_proj_right_of, `offDiagOpB_proj_left_of,
    `offDiagOpB_commutes_proj, `offDiagOpB_mul_const_indicator, `MulThroughB, `mulThroughB_all,
    `offDiagOpB_mul, `offDiagOpB_comm, `offDiagOpB_const, `offDiagOpB_adjoint_comp_self,
    `norm_offDiagOpB_apply_sq, `offDiagOpB_indicator_mul]
  let mut missing : Array Name := #[]
  let mut wrongMod : Array Name := #[]
  for s in newNames do
    let full := `PhysProof.BorelPVM ++ s
    match env.getModuleIdxFor? full with
    | none => missing := missing.push full
    | some i => if i != modIdx then wrongMod := wrongMod.push full
  logInfo m!"public new names resolvable: {newNames.length - missing.size}/{newNames.length}; missing={missing}; declared in another module={wrongMod}"
  -- private helpers must NOT be reachable under their public name
  let privHelpers := [`indicator_mul_boundB, `indicator_mul_measB, `indicator_splitB,
    `indicator_const_eq_smulB, `simpleFunc_boundedB, `mul_boundB]
  let leaked := privHelpers.filter (fun s => env.contains (`PhysProof.BorelPVM ++ s))
  logInfo m!"private helpers leaked as public names: {leaked}"
