import PhysProof.Targets.ItFromBitBridge

-- PROSE-06 refuter probe: is the support predicate a theorem, and pure kernel?
open PhysProof

#check @spectralMeasure_supportsSpectrum
#print axioms spectralMeasure_supportsSpectrum

#check @spectralMeasureB_supportsSpectrumB
#print axioms spectralMeasureB_supportsSpectrumB

#check @bit_implies_it_of_uniform_gap
#print axioms bit_implies_it_of_uniform_gap

#check @spectrum_avoids_gap
#check @spectrum_avoids_gap_unconditional
#print axioms spectrum_avoids_gap_unconditional
#check @it_from_bit_bridge
#check @it_from_bit_bridge_unconditional
#print axioms it_from_bit_bridge_unconditional
