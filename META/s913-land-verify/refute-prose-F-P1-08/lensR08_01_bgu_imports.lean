import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Refute-F-P1-08: read BGU's compiled olean header for its DIRECT imports, and the
    environment's transitive closure, independently of the source text. -/

open Lean in
#eval show CoreM Unit from do
  let env ← getEnv
  let bgu := `PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
  let path ← findOLean bgu
  let (md, _) ← readModuleData path
  IO.println s!"BGU direct imports ({md.imports.size}):"
  for i in md.imports do IO.println s!"  {i.module}"
  let phys := md.imports.filter fun i => (`PhysProof).isPrefixOf i.module
  IO.println s!"PhysProof-prefixed direct imports: {phys.size}"
  IO.println s!"AssertPureKernel is a direct PhysProof import: {md.imports.any fun i => i.module == `PhysProof.Util.AssertPureKernel}"
  IO.println s!"closure contains StonesTheorem: {env.header.moduleNames.contains `PhysProof.Analysis.UnboundedOperator.StonesTheorem}"
  IO.println s!"closure contains HilleYosida: {env.header.moduleNames.contains `PhysProof.Analysis.UnboundedOperator.HilleYosida}"
  -- the guard module's own closure: read its olean header too
  let (mdG, _) ← readModuleData (← findOLean `PhysProof.Util.AssertPureKernel)
  IO.println s!"AssertPureKernel direct imports: {mdG.imports.map (·.module)}"

-- sanity axioms pin on a landed §8 declaration in the same closure
#print axioms PhysProof.eq_unbOperatorB_of_spectralMeasure
