import «META».«s1063-lie-algvalued-form-smooth-reading».LieFormContinuityReading

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Drop the non-openness hypothesis of the engine `indForm1_coeff_not_continuous` by taking the
OPEN set `U = univ`, whose indicator form is the constant form `1`. The only open goal is
`¬ IsOpen univ`, which is false. The main file proves the negation of this mutant
(`constForm1_coeff_continuous`, with `indForm1_univ`): the jump of the step, not the
coordinate readout, is what breaks continuity.
-/

open PhysProof PhysProof.S1063LieFormSmooth

example (v0 : TangentData ℝ) :
    ¬ Continuous (fun p => (constForm1 (Multiplicative ℝ) 1 p v0).coords 0) := by
  rw [← indForm1_univ]
  exact indForm1_coeff_not_continuous _ Set.univ (by simp) (fun _ => v0) 0
