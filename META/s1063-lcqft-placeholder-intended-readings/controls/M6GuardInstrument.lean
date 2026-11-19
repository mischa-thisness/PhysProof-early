import «META».«s1063-lcqft-placeholder-intended-readings».LCQFTPlaceholderReadings

/-!
MUTANT M6 -- EXPECTED TO FAIL (instrument control; not part of the evidence build).

Apply the pure-kernel guard to a declaration that uses `CausallyConvexM.placeholder`. The
guard must reject it and name the axioms. This shows that the 60 passing
`assert_pure_kernel` lines of the main file are not vacuous.
-/

assert_pure_kernel PhysProof.S1063LCQFTReadings.causallyConvexM_convexityReading_false
