import «META».«s1063-lcqft-placeholder-intended-readings».LCQFTPlaceholderReadings

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Run the antisymmetry argument of `PoissonMinkowskiCausalSet.precedes_antisymm` with the
Lorentz clause of `MinkowskiPrecedes` dropped (only `x 0 ≤ y 0` both ways). Equal time
components still follow, but nothing bounds the spatial separation, so the first spatial
coordinate cannot be closed. The main file proves the negation (`timeOnly_not_antisymm`):
the Lorentz clause is what makes the s793 order causal.
-/

open PhysProof.S1063LCQFTReadings

example : ∀ x y : PhysProof.MinkowskiSpace, x 0 ≤ y 0 → y 0 ≤ x 0 → x = y := by
  intro x y h1 h2
  have ht : x 0 = y 0 := le_antisymm h1 h2
  ext i
  fin_cases i
  · exact ht
  · change x 1 = y 1
    nlinarith [sq_nonneg (y 1 - x 1), sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]
  · change x 2 = y 2
    nlinarith [sq_nonneg (y 1 - x 1), sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]
  · change x 3 = y 3
    nlinarith [sq_nonneg (y 1 - x 1), sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]
