import PhysProof.Targets.YangMillsMassGap

open PhysProof

#print axioms PhysProof.spectralMeasure_supportsSpectrum
#print axioms PhysProof.spectralMeasureB_supportsSpectrumB
#print axioms PhysProof.bit_implies_it_of_uniform_gap
#print axioms PhysProof.it_from_bit_bridge_unconditional
#print axioms PhysProof.it_from_bit_bridgeB_unconditional
#print axioms PhysProof.spectralMeasureB_vanishes_off_spectrum
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms PhysProof.numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one
#print axioms PhysProof.numberOperatorMax_spectralMeasure_univ_ne_zero
#print axioms PhysProof.yang_mills_it_from_bit_of_hasMassGap
#print axioms PhysProof.yang_mills_it_from_bit
-- no live axiom named spectralMeasure...supports / Stone: the retired name is not an axiom
open Lean in
run_cmd do
  let env ← getEnv
  let mut n := 0
  for (nm, ci) in env.constants.toList do
    if let .axiomInfo _ := ci then
      let s := nm.toString
      if s.startsWith "PhysProof." && (s.toLower.splitOn "stone").length > 1 then
        logInfo m!"live PhysProof axiom mentioning stone: {nm}"; n := n + 1
      if s.startsWith "PhysProof." && (s.splitOn "spectralMeasure").length > 1 then
        logInfo m!"live PhysProof axiom mentioning spectralMeasure: {nm}"; n := n + 1
  logInfo m!"stone/spectralMeasure-named live axioms in this closure: {n}"
