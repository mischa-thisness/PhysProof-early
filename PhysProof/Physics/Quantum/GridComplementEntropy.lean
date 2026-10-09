/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridEntropy

/-!
# Entropy on the two sides of a grid cut

For a normalized pure grid vector, the two actual reduced mixed states have
equal entropy. The complementary reduction is identified with the left partial
trace of the same split ket; this is not an assumption about its spectrum.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

/-- Reindexing through the double complement. -/
def doubleComplementConfiguration (A : Finset (Vertex L)) :
    RegionConfiguration q A ≃ RegionConfiguration q Aᶜᶜ where
  toFun x v := x ⟨v.val, by simpa using v.property⟩
  invFun x v := x ⟨v.val, by simp [v.property]⟩
  left_inv x := rfl
  right_inv x := rfl

theorem joinConfigurations_compl (A : Finset (Vertex L))
    (x : RegionConfiguration q A) (z : RegionConfiguration q Aᶜ) :
    joinConfigurations Aᶜ z (doubleComplementConfiguration A x) =
      joinConfigurations A x z := by
  classical
  funext v
  by_cases hv : v ∈ A
  · simp [joinConfigurations, hv, doubleComplementConfiguration]
  · simp [joinConfigurations, hv]

/-- The complementary grid reduction is the other partial trace of the split pure state. -/
theorem reducedMState_compl_eq_traceLeft (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    reducedMState Ω hΩ Aᶜ = (MState.pure (splitKet Ω hΩ A)).traceLeft := by
  classical
  apply MState.ext_m
  ext z w
  change (∑ x : RegionConfiguration q Aᶜᶜ,
      Ω (joinConfigurations Aᶜ z x) * star (Ω (joinConfigurations Aᶜ w x))) =
    ∑ x : RegionConfiguration q A,
      Ω (joinConfigurations A x z) * star (Ω (joinConfigurations A x w))
  rw [← (doubleComplementConfiguration (q := q) A).sum_comp]
  simp only [joinConfigurations_compl]

/-- Complementary parts of a normalized pure grid state carry equal entropy. -/
theorem vonNeumannEntropy_compl (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) : vonNeumannEntropy Ω Aᶜ = vonNeumannEntropy Ω A := by
  rw [vonNeumannEntropy_eq_library Ω hΩ Aᶜ, vonNeumannEntropy_eq_library Ω hΩ A,
    reducedMState_compl_eq_traceLeft, reducedMState_eq_traceRight, Sᵥₙ_of_partial_eq]

example (Ω : State 2 2) (hΩ : ‖Ω‖ = 1) :
    vonNeumannEntropy Ω ({(0, 0)} : Finset (Vertex 2))ᶜ =
      vonNeumannEntropy Ω ({(0, 0)} : Finset (Vertex 2)) :=
  vonNeumannEntropy_compl Ω hΩ _

#check doubleComplementConfiguration
#check vonNeumannEntropy_compl
assert_pure_kernel joinConfigurations_compl
assert_pure_kernel reducedMState_compl_eq_traceLeft
assert_pure_kernel vonNeumannEntropy_compl
end PhysProof.GridQuantumState
