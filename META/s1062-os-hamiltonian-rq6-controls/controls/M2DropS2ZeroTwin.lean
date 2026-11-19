import «META».«s1062-os-hamiltonian-rq6-controls».OSHilbertSpaceControls

set_option autoImplicit false

/-!
TWIN of M2 -- EXPECTED TO PASS (positive control). The same route with the hypothesis kept.
-/

open PhysProof PhysProof.ReflPos PhysProof.S1062RQ6

example : ∀ rp : ReflectionPositive, (∀ f g : E4 → ℝ, rp.S₂ f g = 0) →
    Subsingleton (OSHilbertSpace rp) := by
  intro rp h
  refine subsingleton_of_S₂_eq_zero rp ?_
  exact h
