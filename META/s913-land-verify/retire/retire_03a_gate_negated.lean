import PhysProof.Util.AxiomCarriers

/-! R3a — NEGATED control of the root gate. Only the gate module is imported (NOT ItFromBitBridge),
    so the only declaration by this name in the environment is the axiom planted below.
    EXPECTED: the assert fails (rc=1) with the gate's message. -/

axiom PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum : True

assert_axiom_retired "PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum"
