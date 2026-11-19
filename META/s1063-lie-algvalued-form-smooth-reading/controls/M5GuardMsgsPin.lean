import «META».«s1063-lie-algvalued-form-smooth-reading».LieFormContinuityReading

/-!
MUTANT M5 -- EXPECTED TO FAIL (instrument control; not part of the evidence build).

Pin the axiom report of an axiom-using declaration to the pure-kernel list, i.e. pretend it
does not use `PhysProof.LieAlgValued1FormIsSmooth.placeholder`. The `#guard_msgs` must reject
the mismatch; this shows the six pins in the main file would catch the axiom leaving or a
further axiom entering.
-/

/--
info: 'PhysProof.S1063LieFormSmooth.discontinuousLieAlgValued1Form' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms PhysProof.S1063LieFormSmooth.discontinuousLieAlgValued1Form
