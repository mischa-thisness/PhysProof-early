import «META».«s1063-lie-algvalued-form-smooth-reading».LieFormContinuityReading

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Drop the readout hypothesis `heval` of `stepForm1_uncurry_not_continuous` by choosing the
indiscrete topology `⊤` on `LieAlgebraOf G` (and the discrete one on `TangentData ℝ`), and
claim the uncurried step form is not continuous there. The only open goal is `heval` at `⊤`,
continuity of `x ↦ x.coords 0` out of the indiscrete topology, which is false
(`coords_not_continuous_indiscrete`). The main file proves the negation of this mutant
(`stepForm1_uncurry_continuous_indiscrete`).
-/

open PhysProof PhysProof.S1063LieFormSmooth

example : ¬ @Continuous (ℝ × TangentData ℝ) (LieAlgebraOf (Multiplicative ℝ))
    (@instTopologicalSpaceProd ℝ (TangentData ℝ) _ ⊥) ⊤
    (Function.uncurry (stepForm1 (Multiplicative ℝ))) :=
  @stepForm1_uncurry_not_continuous (Multiplicative ℝ) _ _ _ ⊥ ⊤ 0 (by fun_prop)
