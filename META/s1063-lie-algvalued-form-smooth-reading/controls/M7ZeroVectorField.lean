import «META».«s1063-lie-algvalued-form-smooth-reading».LieFormContinuityReading

/-!
MUTANT M7 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Drop the unit-coordinate hypothesis `(v p).coords n = 1` of
`linIndForm1_coeff_not_continuous` by evaluating the fibre-linear step form along the ZERO
vector field. The only open goal is `∀ p, 0 = 1`, which is false. The main file proves the
negation of this mutant (`linIndForm1_zero_field_coeff_continuous`): a fibre-linear form
vanishes on the zero vector, so its coefficient there is the continuous constant `0`.
-/

open PhysProof PhysProof.S1063LieFormSmooth

example : ¬ Continuous (fun p =>
    (linIndForm1 (Multiplicative ℝ) (Set.Ici (0 : ℝ)) p ⟨p, fun _ => 0⟩).coords 0) :=
  linIndForm1_coeff_not_continuous _ _ not_isOpen_Ici_zero (fun p => ⟨p, fun _ => 0⟩) 0
    (by norm_num)
