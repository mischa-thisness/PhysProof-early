import PhysProof.Targets.ItFromBitBridge

open PhysProof

-- §12 headlines
#print axioms PhysProof.BorelPVM.scalarPVMMeasureB_offDiagOpB
#print axioms PhysProof.BorelPVM.offDiagOpB_unbOpB
#print axioms PhysProof.BorelPVM.unbOpB_offDiagOpB
#print axioms PhysProof.BorelPVM.bandInv_left_inverse
#print axioms PhysProof.BorelPVM.bandInv_right_inverse
#print axioms PhysProof.BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero
#print axioms PhysProof.BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff
-- two support theorems
#print axioms PhysProof.spectralMeasure_supportsSpectrum
#print axioms PhysProof.spectralMeasureB_supportsSpectrumB
-- five companions
#print axioms PhysProof.spectrum_avoids_gap_unconditional
#print axioms PhysProof.it_from_bit_bridge_unconditional
#print axioms PhysProof.spectrum_avoids_gapB_unconditional
#print axioms PhysProof.it_from_bit_bridgeB_unconditional
#print axioms PhysProof.bit_implies_it_of_uniform_gap
-- Borel twin
#print axioms PhysProof.spectralMeasureB_vanishes_off_spectrum_Ioo
#print axioms PhysProof.spectralMeasureB_vanishes_off_spectrum
-- positive instance
#print axioms PhysProof.numberOperatorMax_spectrum_empty_Ioo_zero_one
#print axioms PhysProof.numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one
#print axioms PhysProof.numberOperatorMax_spectralMeasure_univ_ne_zero
-- the vanishing theorem the companions rely on (retired s913)
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms PhysProof.mathlib_debt_spectralMeasure_Ici_nonzero_of_excited
