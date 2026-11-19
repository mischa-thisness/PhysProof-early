import «META».«s1062-os-hamiltonian-rq6-controls».OSHilbertSpaceControls

set_option autoImplicit false

/-!
TWIN of M4 -- EXPECTED TO PASS (positive control). The same route restricted to `0 < τ < 1`.
-/

open PhysProof PhysProof.ReflPos PhysProof.S1062RQ6

example : ∀ (τ : ℝ) (hτ : 0 < τ), τ < 1 →
    ¬ Descends pointReflectionPositive (timeTranslateOnPositiveTime τ hτ.le) := by
  intro τ hτ hlt h
  rcases (point_descends_iff τ hτ.le).1 h with h0 | h1
  · linarith
  · linarith
