import «META».«s1062-lie-rep-smooth-intended-reading».LieRepContinuityReading

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Replace the Hamel coordinate by the continuous additive map `id` and run the headline's
route (`rhoHamel_coeff_not_continuous`): continuity of the coefficient gives
`F (√2 · 1) = √2 · F 1`. For `F = id` that identity is true, so no contradiction appears and
the goal `False` stays open. The main file proves the negation of this mutant
(`expRep_id_coeff_continuous`): the discontinuity comes from the Hamel coordinate, not from
the construction `t ↦ exp (F t) • id`.
-/

open PhysProof.S1062LieRepSmooth

example : ¬ Continuous (fun t => expRep (AddMonoidHom.id ℝ) t 1) := by
  intro h
  have := real_homogeneous_of_expRep_coeff_continuous (AddMonoidHom.id ℝ) h (√2) 1
  simp at this
