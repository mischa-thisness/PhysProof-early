import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus

open Lean Elab Command

-- (1) the headline statement, as elaborated from the branch olean
#check @PhysProof.BorelPVM.offDiagOpB_mul

-- (2) #print axioms for every public declaration added by ac79be1f9
#print axioms PhysProof.BorelPVM.offDiagIntegralB_self
#print axioms PhysProof.BorelPVM.inner_offDiagOpB_self
#print axioms PhysProof.BorelPVM.integral_scalarPVMMeasureB_tendsto_of_dominated
#print axioms PhysProof.BorelPVM.offDiagIntegralB_tendsto_of_dominated
#print axioms PhysProof.BorelPVM.offDiagOpB_tendsto_weak
#print axioms PhysProof.BorelPVM.offDiagOpB_congr
#print axioms PhysProof.BorelPVM.proj_idemB
#print axioms PhysProof.BorelPVM.proj_mul_complB
#print axioms PhysProof.BorelPVM.proj_compl_mulB
#print axioms PhysProof.BorelPVM.offDiagOpB_proj_sandwich
#print axioms PhysProof.BorelPVM.offDiagOpB_proj_right_of
#print axioms PhysProof.BorelPVM.offDiagOpB_proj_left_of
#print axioms PhysProof.BorelPVM.offDiagOpB_commutes_proj
#print axioms PhysProof.BorelPVM.offDiagOpB_mul_const_indicator
#print axioms PhysProof.BorelPVM.MulThroughB
#print axioms PhysProof.BorelPVM.mulThroughB_all
#print axioms PhysProof.BorelPVM.offDiagOpB_mul
#print axioms PhysProof.BorelPVM.offDiagOpB_comm
#print axioms PhysProof.BorelPVM.offDiagOpB_const
#print axioms PhysProof.BorelPVM.offDiagOpB_adjoint_comp_self
#print axioms PhysProof.BorelPVM.norm_offDiagOpB_apply_sq
#print axioms PhysProof.BorelPVM.offDiagOpB_indicator_mul

-- (3) module-wide scan: every constant (incl. private helpers and auxiliary
--     `_proof_`/`match_` terms) that lives in the BorelGradeCalculus module.
#eval show CommandElabM Unit from do
  let env ← getEnv
  let modName := `PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
  let some modIdx := env.getModuleIdx? modName | throwError "module not found"
  let names := env.header.moduleData[modIdx.toNat]!.constNames
  let std : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut bad : Array (Name × List Name) := #[]
  let mut union : NameSet := {}
  for n in names do
    let axs ← collectAxioms n
    for a in axs do union := union.insert a
    let extra := axs.toList.filter (fun a => !std.contains a)
    if !extra.isEmpty then bad := bad.push (n, extra)
  logInfo m!"module constants scanned: {names.size}; with non-standard axioms: {bad.size}; union of axioms: {union.toList}"
  for (n, e) in bad do logInfo m!"NONSTANDARD {n}: {e}"
  -- the private helpers, by substring
  let helpers := ["indicator_mul_boundB", "indicator_mul_measB", "indicator_splitB",
    "indicator_const_eq_smulB", "simpleFunc_boundedB", "mul_boundB"]
  for n in names do
    let s := n.toString
    if helpers.any (fun h => s.endsWith ("." ++ h)) then
      let axs ← collectAxioms n
      logInfo m!"PRIVATE {n}: {axs}"

-- (4) are the private helpers reachable from the gated headline chain?
#eval show CommandElabM Unit from do
  let env ← getEnv
  let roots : List Name := [`PhysProof.BorelPVM.offDiagOpB_mul, `PhysProof.BorelPVM.offDiagOpB_comm,
    `PhysProof.BorelPVM.offDiagOpB_indicator_mul, `PhysProof.BorelPVM.offDiagOpB_adjoint_comp_self,
    `PhysProof.BorelPVM.offDiagOpB_proj_left_of, `PhysProof.BorelPVM.offDiagOpB_commutes_proj,
    `PhysProof.BorelPVM.norm_offDiagOpB_apply_sq, `PhysProof.BorelPVM.offDiagOpB_const]
  let modName := `PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
  let some modIdx := env.getModuleIdx? modName | throwError "module not found"
  -- BFS restricted to constants of this module
  let mut seen : NameSet := {}
  let mut stack : Array Name := roots.toArray
  while h : stack.size > 0 do
    let c := stack.back
    stack := stack.pop
    if seen.contains c then continue
    seen := seen.insert c
    match env.find? c with
    | some ci =>
      let used := ci.type.getUsedConstants ++ (ci.value?.map Expr.getUsedConstants |>.getD #[])
      for u in used do
        if env.getModuleIdxFor? u == some modIdx && !seen.contains u then stack := stack.push u
    | none => pure ()
  let helpers := ["indicator_mul_boundB", "indicator_mul_measB", "indicator_splitB",
    "indicator_const_eq_smulB", "simpleFunc_boundedB", "mul_boundB"]
  for h in helpers do
    let hit := seen.toList.filter (fun n => n.toString.endsWith ("." ++ h))
    logInfo m!"helper {h} reachable from gated roots: {hit}"
