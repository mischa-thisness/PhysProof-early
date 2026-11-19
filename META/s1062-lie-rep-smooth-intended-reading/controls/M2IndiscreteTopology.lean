import «META».«s1062-lie-rep-smooth-intended-reading».LieRepContinuityReading

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Drop the evaluation hypothesis by choosing the indiscrete topology `⊤` on `ℂ →ₗ[ℂ] ℂ` and
claim `rhoHamel` is not continuous there. The only open goal is `heval` at `⊤`, i.e.
continuity of `A ↦ A 1` out of the indiscrete topology, which is false
(`eval_not_continuous_indiscrete`). The main file proves the negation of this mutant
(`rhoHamel_continuous_indiscrete`).
-/

open PhysProof.S1062LieRepSmooth

example : ¬ @Continuous (Multiplicative ℝ) (ℂ →ₗ[ℂ] ℂ) _ ⊤ (fun t => rhoHamel t) :=
  rhoHamel_not_continuous_of_eval_continuous ⊤ (by fun_prop)
