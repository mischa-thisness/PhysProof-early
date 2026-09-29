import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Task 3: with ONLY the new module imported, StonesTheorem-only names must be absent
from the environment, and the StonesTheorem module must not be loaded. -/

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let mods := env.header.moduleNames
  logInfo m!"modules loaded: {mods.size}"
  logInfo m!"StonesTheorem module loaded: {mods.contains `PhysProof.Analysis.UnboundedOperator.StonesTheorem}"
  logInfo m!"CalculusIdentification module loaded: {mods.contains `PhysProof.Analysis.UnboundedOperator.CalculusIdentification}"
  logInfo m!"OffDiagOperator module loaded: {mods.contains `PhysProof.Analysis.UnboundedOperator.OffDiagOperator}"
  logInfo m!"PhysProof.integrable_sq_of_bddAbove_clampIntegrals present: {env.contains `PhysProof.integrable_sq_of_bddAbove_clampIntegrals}"
  logInfo m!"PhysProof.spectralUnitaryOp present: {env.contains `PhysProof.spectralUnitaryOp}"
  logInfo m!"PhysProof.norm_sq_integralBoundedContinuous_eq_integral present: {env.contains `PhysProof.norm_sq_integralBoundedContinuous_eq_integral}"
  logInfo m!"PhysProof.stones_theorem_bijection_nontrivial_axiom present: {env.contains `PhysProof.stones_theorem_bijection_nontrivial_axiom}"
  logInfo m!"PhysProof.BorelPVM.unbOperatorB present: {env.contains `PhysProof.BorelPVM.unbOperatorB}"
  logInfo m!"PhysProof.ProjectionValuedMeasure.integrable_sq_of_mem_clampDomain present: {env.contains `PhysProof.ProjectionValuedMeasure.integrable_sq_of_mem_clampDomain}"
  logInfo m!"PhysProof.ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOp (CalculusIdentification) present: {env.contains `PhysProof.ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOp}"
  logInfo m!"PhysProof.ProjectionValuedMeasure.offDiagOp present: {env.contains `PhysProof.ProjectionValuedMeasure.offDiagOp}"
