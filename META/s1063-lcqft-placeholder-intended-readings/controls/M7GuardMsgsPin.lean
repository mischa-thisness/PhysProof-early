import «META».«s1063-lcqft-placeholder-intended-readings».LCQFTPlaceholderReadings

/-!
MUTANT M7 -- EXPECTED TO FAIL (instrument control; not part of the evidence build).

Pin the axiom report of `causallyConvexM_convexityReading_false` WITHOUT
`CausallyConvexM.placeholder`, i.e. pretend that the axiom has left. The `#guard_msgs`
must reject the mismatch. This shows that the 41 pins of the main file would catch an
axiom leaving or a further one entering. `PhysProof.LCQFT` is opened, as in the main file, so
the printed names have the same qualification there and here: the only difference is the
missing axiom.
-/

open PhysProof.LCQFT

/--
info: 'PhysProof.S1063LCQFTReadings.causallyConvexM_convexityReading_false' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 HasCauchySurfaceP.placeholder,
 IsGloballyHyperbolicP.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1063LCQFTReadings.causallyConvexM_convexityReading_false
