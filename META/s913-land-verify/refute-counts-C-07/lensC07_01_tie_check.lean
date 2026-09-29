import PhysProof.Targets.ItFromBitBridge

/-! refute-counts-C-07 probe: kernel-check the two facts C-07's claim rests on:
    (1) the retired axiom is now a theorem on the kernel three only;
    (2) its proof goes THROUGH the represents tie `eq_unbOperatorB_of_spectralMeasure`
        (statement: T = unbOperatorB of the restricted Borel PVM). -/

#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#check @PhysProof.eq_unbOperatorB_of_spectralMeasure
#print axioms PhysProof.eq_unbOperatorB_of_spectralMeasure
#check @PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
