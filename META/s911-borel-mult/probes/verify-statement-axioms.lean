import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
open Lean Elab Command in
elab "#vs_module_axioms" : command => do
  let env ← getEnv
  let some midx := env.getModuleIdx? `PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
    | logError "module not found"
  let mut total := 0
  let mut bad : Array (Name × Array Name) := #[]
  let allowed : Array Name := #[``propext, ``Classical.choice, ``Quot.sound]
  for (n, _) in env.constants.map₁.toList do
    if env.getModuleIdxFor? n == some midx then
      if n.isInternal then continue
      total := total + 1
      let axs ← liftCoreM (Lean.collectAxioms n)
      let extra := axs.filter (fun a => !allowed.contains a)
      if extra.size > 0 then bad := bad.push (n, extra)
  logInfo m!"decls in module (non-internal): {total}; with non-kernel axioms: {bad.size}; {bad.toList}"
#vs_module_axioms
