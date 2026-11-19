import «META».«s1062-os-hamiltonian-rq6-controls».OSHilbertSpaceControls

set_option autoImplicit false

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control). Drop the hypothesis `S₂ ≡ 0`: claim that
`OSHilbertSpace rp` is a subsingleton for EVERY `rp`, by the route of
`OS_HilbertSpace_subsingleton`. The proof fails exactly at the dropped hypothesis. The main
file proves the negation (`not_forall_subsingleton`, witness `pointReflectionPositive`).
-/

open PhysProof PhysProof.ReflPos PhysProof.S1062RQ6

example : ∀ rp : ReflectionPositive, Subsingleton (OSHilbertSpace rp) := by
  intro rp
  refine subsingleton_of_S₂_eq_zero rp ?_
