import «META».«s1062-lie-rep-smooth-intended-reading».LieRepContinuityReading

/-!
MUTANT M4 -- EXPECTED TO FAIL (instrument control; not part of the evidence build).

Apply the pure-kernel guard to a declaration that uses the project axiom
`PhysProof.LieGroupRepIsSmooth.placeholder`. The guard must reject it and name the axiom;
this shows the 57 passing `assert_pure_kernel` lines in the main file are not vacuous.
-/

assert_pure_kernel PhysProof.S1062LieRepSmooth.placeholder_does_not_entail_coeff_continuity
