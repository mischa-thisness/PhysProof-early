import «META».«s1063-lie-algvalued-form-smooth-reading».LieFormContinuityReading

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Run the general-base refutation `form1_reading_false_of_not_isOpen` on the DISCRETE base `ℕ`
with `U = {0}`. The only open goal is `¬ IsOpen {0}` in `ℕ`, which is false (every set is
open in a discrete space). The main file proves the negation of this mutant
(`nat_form1_coeff_continuous`): the base topology is load-bearing, and the continuity
reading is vacuous on a discrete base.
-/

open PhysProof PhysProof.S1063LieFormSmooth

example : ¬ ∀ apply : ℕ → TangentData ℕ → LieAlgebraOf (Multiplicative ℝ),
    Continuous (fun p => (apply p ⟨0, fun _ => 0⟩).coords 0) :=
  form1_reading_false_of_not_isOpen _ ({0} : Set ℕ) (by simp) (fun _ => ⟨0, fun _ => 0⟩) 0 _
    (fun _ h => h)
