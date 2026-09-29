import PhysProof.Util.AxiomCarriers

/-! RET-N2 refuter probe 01 — plant an axiom by the s913 name in a leaf environment that does
    NOT import ItFromBitBridge, then run the root's gate line. EXPECTED rc=1; we capture the
    full emitted message to check whether the registry sentence is actually emitted. -/

axiom PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum : True

assert_axiom_retired "PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum"
