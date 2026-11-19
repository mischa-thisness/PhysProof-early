import «META».«s1063-lie-algvalued-form-smooth-reading».LieFormContinuityReading

/-!
MUTANT M4 -- EXPECTED TO FAIL (instrument control; not part of the evidence build).

Apply the pure-kernel guard to a declaration that uses the project axiom
`PhysProof.LieAlgValued2FormIsSmooth.placeholder`. The guard must reject it and name the
axiom; this shows the passing `assert_pure_kernel` lines in the main file are not vacuous.
-/

assert_pure_kernel PhysProof.S1063LieFormSmooth.placeholder2_does_not_entail_continuity
