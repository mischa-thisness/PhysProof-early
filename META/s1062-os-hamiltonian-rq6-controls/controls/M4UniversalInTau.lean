import «META».«s1062-os-hamiltonian-rq6-controls».OSHilbertSpaceControls

set_option autoImplicit false

/-!
MUTANT M4 -- EXPECTED TO FAIL (negative control). State the descent failure as UNIVERSAL in
`τ > 0`: "for `pointReflectionPositive`, no forward translate descends". The route through
`point_descends_iff` fails exactly on the branch `1 ≤ τ`, where descent holds. The main file
states the failure as existential (`point_not_descends_half`) and gives the exact range.
-/

open PhysProof PhysProof.ReflPos PhysProof.S1062RQ6

example : ∀ (τ : ℝ) (hτ : 0 < τ),
    ¬ Descends pointReflectionPositive (timeTranslateOnPositiveTime τ hτ.le) := by
  intro τ hτ h
  rcases (point_descends_iff τ hτ.le).1 h with h0 | h1
  · linarith
  · linarith
