import PhysProof.Targets.ItFromBitBridge

-- KERNEL-CHECK for F-P2-03's suggested-fix wording "retired to a theorem of the same statement in s913":
-- (a) if this were still an axiom, `#print axioms` would list its own name; (b) the type is printed for
-- textual comparison against the 45a20ce86 axiom statement (ItFromBitBridge.lean:467-472 at that commit).
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#check @PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms PhysProof.bit_implies_it_unconditional
