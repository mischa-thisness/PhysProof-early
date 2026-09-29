/- lensR_02_env_scan.lean — refute-I4-HEADER: kernel-side (elaborator env) check of the header's
placement claim (:151-158) with the five module names at their ACTUAL paths, and of the tree's
absence of any B19/B20/gram-family identification at HEAD. -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let mods := env.header.moduleNames
  logInfo m!"modules loaded: {mods.size}"
  for m in [`PhysProof.Analysis.UnboundedOperator.StonesTheorem,
            `PhysProof.Analysis.UnboundedOperator.HilleYosida,
            `PhysProof.Analysis.UnboundedOperator.CalculusIdentification,
            `PhysProof.Analysis.UnboundedOperator.OffDiagOperator,
            `PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum,
            `PhysProof.Analysis.UnboundedOperator.Spectrum,
            `PhysProof.Analysis.SpectralTheory.PVMBridge,
            `PhysProof.Analysis.SpectralTheory.SpectralUniqueness] do
    logInfo m!"module {m} loaded: {mods.contains m}"
  -- Stones-only / HilleYosida-only / DiagSpectrum-only names must be absent
  for n in [`PhysProof.spectralUnitaryOp, `PhysProof.stones_theorem_bijection_nontrivial_axiom,
            `PhysProof.UnboundedOperator.resolvent_left_inverse,
            `PhysProof.UnboundedOperator.closure_diagOp_eq_diagOpMax,
            `PhysProof.UnboundedOperator.diagResolvent,
            `PhysProof.ProjectionValuedMeasure.offDiagOp,
            `PhysProof.ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOp] do
    logInfo m!"absent-expected {n} present: {env.contains n}"
  -- landed identifications must be present
  for n in [`PhysProof.BorelPVM.unbOperatorB, `PhysProof.diagGapOperator_eq_unbOperatorB,
            `PhysProof.diagOnBasis_eq_offDiagOpB, `PhysProof.eq_unbOperatorB_of_spectralMeasure,
            `PhysProof.BorelPVM.unbOperatorB_eq_ofContinuousLinearMap,
            `PhysProof.BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM,
            `PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet,
            `PhysProof.UnboundedOperator.norm_le_of_mem_resolventSet,
            `PhysProof.resolventAtI, `PhysProof.gramResolvent, `PhysProof.gramSqrt,
            `PhysProof.T_comp_gramResolvent_clm, `PhysProof.boundedTransformClm, `PhysProof.boundedTransform] do
    logInfo m!"present-expected {n} present: {env.contains n}"
  -- any identification of the family / resolvent operator equality in the env? (name scan)
  let mut hits : Array Name := #[]
  for (n, _) in env.constants.map₁.toList do
    let s := n.toString
    if (s.splitOn "resolventAtI_eq").length > 1 || (s.splitOn "gramResolvent_eq").length > 1
       || (s.splitOn "gramSqrt_eq").length > 1 || (s.splitOn "T_comp_gramResolvent_clm_eq").length > 1
       || (s.splitOn "boundedTransformClm_eq").length > 1 || (s.splitOn "boundedTransform_eq").length > 1
       || (s.splitOn "resolvent_eq_offDiagOpB").length > 1 || (s.splitOn "resolvent_eq_integralBoundedB").length > 1
       || (s.splitOn "lensX_").length > 1 then
      hits := hits.push n
  logInfo m!"family/B19/B20 identification-shaped names in env: {hits}"
