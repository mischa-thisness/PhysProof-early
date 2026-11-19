import «META».«s1062-lie-rep-smooth-intended-reading».LieRepContinuityReading

/-!
MUTANT M5 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Drop the separation hypothesis `φ 0 ≠ φ 1` of the engine `not_continuous_comp_hamelF` by
taking the constant readout `φ = fun _ => 0`. The only open goal is `0 ≠ 0`, which is false.
The main file proves the negation of this mutant (`const_comp_hamelF_continuous`).
-/

open PhysProof.S1062LieRepSmooth

example : ¬ Continuous (fun t => (fun _ : ℝ => (0 : ℝ)) (hamelF t)) :=
  not_continuous_comp_hamelF (fun _ => (0 : ℝ)) (by norm_num)
