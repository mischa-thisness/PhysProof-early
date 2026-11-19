import «META».«s1063-lie-algvalued-form-smooth-reading».LieFormContinuityReading

/-!
MUTANT M6 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Claim that the constant step 2-form `stepForm2` satisfies the `antisymm` field of the in-tree
`LieAlgValued2Form`, so that it could serve as the structure inhabitant directly. On the
branch `0 ≤ p` the goal is `1 = -1`, which is false. The main file proves the negation of
this mutant (`stepForm2_not_antisymm`) and uses the antisymmetric `areaIndForm2` instead.
-/

open PhysProof PhysProof.S1063LieFormSmooth

example : ∀ (p : ℝ) (u v : TangentData ℝ),
    stepForm2 (Multiplicative ℝ) p u v = -(stepForm2 (Multiplicative ℝ) p v u) := by
  intro p u v
  change (⟨fun _ => if 0 ≤ p then (1 : ℝ) else 0⟩ : LieAlgebraOf (Multiplicative ℝ)) =
    ⟨fun _ => -(if 0 ≤ p then (1 : ℝ) else 0)⟩
  congr 1
  funext _
  split_ifs <;> norm_num
