import «META».«s1062-os-hamiltonian-rq6-controls».OSHilbertSpaceControls

set_option autoImplicit false

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control). Drop the invariance hypothesis: claim that
every forward translate descends for EVERY `rp`, by the route of `descends_of_invariant`. The
proof fails exactly at the missing `TimeTranslationInvariant rp`. The main file refutes the
claim at `pointReflectionPositive`, `τ = 1/2` (`point_not_descends_half`).
-/

open PhysProof PhysProof.ReflPos PhysProof.S1062RQ6

example : ∀ (rp : ReflectionPositive) (τ : ℝ) (hτ : 0 ≤ τ),
    Descends rp (timeTranslateOnPositiveTime τ hτ) := by
  intro rp τ hτ
  rw [descends_iff]
  intro f hf
  rw [key_reduction rp ?hinv τ hτ f]
  exact osForm_eq_zero_of_null rp hf _
