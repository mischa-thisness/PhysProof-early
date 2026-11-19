import «META».«s1062-lie-rep-smooth-intended-reading».LieRepContinuityReading

/-!
MUTANT M6 -- EXPECTED TO FAIL (instrument control; not part of the evidence build).

Pin the axiom report of an axiom-using declaration to the pure-kernel list, i.e. pretend it
does not use `PhysProof.LieGroupRepIsSmooth.placeholder`. The `#guard_msgs` must reject the
mismatch; this shows the three pins in the main file would catch the axiom leaving or a
further axiom entering.
-/

/--
info: 'PhysProof.S1062LieRepSmooth.placeholder_does_not_entail_coeff_continuity' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms PhysProof.S1062LieRepSmooth.placeholder_does_not_entail_coeff_continuity
