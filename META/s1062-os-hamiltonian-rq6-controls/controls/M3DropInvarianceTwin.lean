import «META».«s1062-os-hamiltonian-rq6-controls».OSHilbertSpaceControls

set_option autoImplicit false

/-!
TWIN of M3 -- EXPECTED TO PASS (positive control). The same route with the hypothesis kept.
-/

open PhysProof PhysProof.ReflPos PhysProof.S1062RQ6

example : ∀ (rp : ReflectionPositive), TimeTranslationInvariant rp → ∀ (τ : ℝ) (hτ : 0 ≤ τ),
    Descends rp (timeTranslateOnPositiveTime τ hτ) := by
  intro rp hinv τ hτ
  rw [descends_iff]
  intro f hf
  rw [key_reduction rp hinv τ hτ f]
  exact osForm_eq_zero_of_null rp hf _
