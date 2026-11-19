import «META».«s1062-os-hamiltonian-rq6-controls».OSHilbertSpaceControls

set_option autoImplicit false

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Claim that `T_{1/2}` descends for `pointReflectionPositive`, using the proof of the `τ ≥ 1`
branch of `point_descends_iff`: "the translate reads `f` at `(1 - τ, 0, 0, 0)`, a point of
non-positive time". At `τ = 1/2` that point has time `1/2 > 0`, so the proof fails exactly at
the inequality `1 - 1/2 ≤ 0`. The main file proves the negation (`point_not_descends_half`).
-/

open PhysProof PhysProof.ReflPos PhysProof.S1062RQ6

example : Descends pointReflectionPositive (timeTranslateOnPositiveTime (1 / 2) (by norm_num)) := by
  rw [descends_iff]
  simp only [point_null_iff, timeTranslate_apply_unitTimePoint]
  intro f _
  by_contra hne
  have hg : ReflPos.supportedInPositiveTime (f : E4 → ℝ) := f.prop
  exact timePoint_not_mem (by norm_num) (hg _ hne)
