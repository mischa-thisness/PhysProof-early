import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

-- BGU header: "none of whose closures reach StonesTheorem"
open Lean in
#eval show CoreM Unit from do
  let env ← getEnv
  for n in [`PhysProof.stones_theorem_reverse, `PhysProof.spectralUnitaryOp, `PhysProof.stone_quotient_tendsto,
            `PhysProof.StronglyContUnitaryGroup, `PhysProof.integrable_sq_of_bddAbove_clampIntegrals,
            `PhysProof.UnboundedOperator.resolvent_left_inverse,
            `PhysProof.BorelPVM.exists_band_proj_zero_of_mem_resolventSet] do
    IO.println s!"{n} present: {env.contains n}"
  IO.println s!"imports StonesTheorem: {env.header.moduleNames.contains `PhysProof.Analysis.UnboundedOperator.StonesTheorem}"
  IO.println s!"imports HilleYosida: {env.header.moduleNames.contains `PhysProof.Analysis.UnboundedOperator.HilleYosida}"
