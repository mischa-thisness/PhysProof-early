import PhysProof.Targets.ItFromBitBridge

/-! Refuter probe for PROSE-07.
Checks (1) the two reverse bridges' signatures — does `bit_implies_it_unconditional`
still carry `hE_support`, and does `bit_implies_it_of_uniform_gap` not — and
(2) the axiom sets of the declarations the suggested fix names. -/

open PhysProof

#check @PhysProof.bit_implies_it_unconditional
#check @PhysProof.bit_implies_it_of_uniform_gap
#check @PhysProof.spectralMeasure_supportsSpectrum
#check @PhysProof.SpectralMeasureSupportsSpectrum

#print axioms PhysProof.spectralMeasure_supportsSpectrum
#print axioms PhysProof.bit_implies_it_of_uniform_gap
#print axioms PhysProof.bit_implies_it_unconditional
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum

-- Is `SpectralMeasureSupportsSpectrum` the sigma(T) ⊆ supp(E) direction as the V0.2 text says?
-- (unfold the predicate to read its shape)
#print PhysProof.SpectralMeasureSupportsSpectrum
