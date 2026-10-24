/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridState
import QuantumInfo.Finite.Entropy.VonNeumann
import PhysProof.Util.AssertPureKernel

/-!
# Normalized reduced grid states and the volume entropy bound

The grid's coefficient matrix defines the same mixed state used by the
matrix entropy library. Its trace is one for a normalized vector. The resulting
entropy bound grows with the number of sites in the region; it is not the
lattice-size-uniform boundary bound in `GridAreaLaw.UniformAreaLaw`.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState

variable {L q : ℕ}

/-- Splitting a configuration into a region and its complement loses no data. -/
def configurationEquiv (A : Finset (Vertex L)) :
    RegionConfiguration q A × RegionConfiguration q Aᶜ ≃ Configuration L q where
  toFun := fun p => joinConfigurations A p.1 p.2
  invFun := fun x => (fun v => x v.val, fun v => x v.val)
  left_inv := by
    intro p
    apply Prod.ext <;> funext v
    · simp [joinConfigurations, v.property]
    · simp [joinConfigurations, Finset.mem_compl.mp v.property]
  right_inv := by
    intro x
    funext v
    simp [joinConfigurations]

/-- The reduced matrix is positive, without needing a normalization hypothesis. -/
theorem reducedDensity_posSemidef (Ω : State L q) (A : Finset (Vertex L)) :
    (reducedDensity Ω A).PosSemidef :=
  Matrix.posSemidef_self_mul_conjTranspose _

/-- Taking a partial trace preserves the total squared amplitude. -/
theorem reducedDensity_trace_re (Ω : State L q) (A : Finset (Vertex L)) :
    (reducedDensity Ω A).trace.re = ‖Ω‖ ^ 2 := by
  classical
  have hsum : (∑ x : RegionConfiguration q A, ∑ z : RegionConfiguration q Aᶜ,
      ‖Ω (joinConfigurations A x z)‖ ^ 2) = ‖Ω‖ ^ 2 := by
    calc
      _ = ∑ p : RegionConfiguration q A × RegionConfiguration q Aᶜ,
          ‖Ω (configurationEquiv A p)‖ ^ 2 :=
        (Fintype.sum_prod_type (fun p : RegionConfiguration q A × RegionConfiguration q Aᶜ =>
          ‖Ω (configurationEquiv A p)‖ ^ 2)).symm
      _ = ∑ x : Configuration L q, ‖Ω x‖ ^ 2 :=
        (configurationEquiv A).sum_comp (fun x : Configuration L q => ‖Ω x‖ ^ 2)
      _ = ‖Ω‖ ^ 2 := (EuclideanSpace.norm_sq_eq Ω).symm
  simpa [Matrix.trace, reducedDensity, Matrix.mul_apply,
    Matrix.conjTranspose_apply, coefficientMatrix, map_sum, Complex.mul_conj,
    Complex.normSq_eq_norm_sq, ← Complex.ofReal_pow] using hsum

/-- The actual reduced matrix, packaged as a normalized mixed state. -/
def reducedMState (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    MState (RegionConfiguration q A) where
  M := ⟨reducedDensity Ω A, reducedDensity_isHermitian Ω A⟩
  nonneg := HermitianMat.zero_le_iff.mpr (reducedDensity_posSemidef Ω A)
  tr := by
    change (reducedDensity Ω A).trace.re = 1
    simpa [hΩ] using reducedDensity_trace_re Ω A

@[simp] theorem reducedMState_matrix (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) : (reducedMState Ω hΩ A).m = reducedDensity Ω A := rfl

/-- The grid entropy is exactly the library's mixed-state entropy. -/
theorem vonNeumannEntropy_eq_library (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) : vonNeumannEntropy Ω A = Sᵥₙ (reducedMState Ω hΩ A) := by
  rfl

theorem vonNeumannEntropy_nonneg (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) : 0 ≤ vonNeumannEntropy Ω A := by
  rw [vonNeumannEntropy_eq_library Ω hΩ A]
  exact Sᵥₙ_nonneg _

/-- This is a volume bound: it applies to every normalized state, without a gap. -/
theorem vonNeumannEntropy_le_volume (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) : vonNeumannEntropy Ω A ≤ A.card * Real.log q := by
  rw [vonNeumannEntropy_eq_library Ω hΩ A]
  have h := Sᵥₙ_le_log_d (reducedMState Ω hΩ A)
  simpa [RegionConfiguration, Fintype.card_fun, Real.log_pow, Finset.card_compl, Vertex] using h

/-- The same normalized grid vector indexed by the two sides of a cut. -/
def splitKet (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    Ket (RegionConfiguration q A × RegionConfiguration q Aᶜ) where
  vec := fun p => Ω (configurationEquiv A p)
  normalized' := by
    rw [(configurationEquiv A).sum_comp (fun x : Configuration L q => ‖Ω x‖ ^ 2),
      ← EuclideanSpace.norm_sq_eq, hΩ]
    norm_num

/-- The coefficient-matrix construction is the actual partial trace of a pure state. -/
theorem reducedMState_eq_traceRight (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    reducedMState Ω hΩ A = (MState.pure (splitKet Ω hΩ A)).traceRight := by
  apply MState.ext_m
  rfl

/-- The complementary subsystem gives the second, often smaller, volume bound. -/
theorem vonNeumannEntropy_le_compl_volume (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) : vonNeumannEntropy Ω A ≤ (Aᶜ).card * Real.log q := by
  rw [vonNeumannEntropy_eq_library Ω hΩ A, reducedMState_eq_traceRight,
    ← Sᵥₙ_of_partial_eq]
  have h := Sᵥₙ_le_log_d (MState.pure (splitKet Ω hΩ A)).traceLeft
  simpa [RegionConfiguration, Fintype.card_fun, Real.log_pow, Finset.card_compl, Vertex] using h

/-- Both zero-boundary extreme regions have zero entropy for normalized pure states. -/
@[simp] theorem vonNeumannEntropy_univ (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    vonNeumannEntropy Ω Finset.univ = 0 := by
  apply le_antisymm _ (vonNeumannEntropy_nonneg Ω hΩ Finset.univ)
  simpa using vonNeumannEntropy_le_compl_volume Ω hΩ Finset.univ

/-- The empty region carries no entropy. -/
@[simp] theorem vonNeumannEntropy_empty (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    vonNeumannEntropy Ω ∅ = 0 := by
  apply le_antisymm _ (vonNeumannEntropy_nonneg Ω hΩ ∅)
  simpa using vonNeumannEntropy_le_volume Ω hΩ ∅

example (Ω : State 2 2) (hΩ : ‖Ω‖ = 1) :
    vonNeumannEntropy Ω ({(0, 0)} : Finset (Vertex 2)) ≤ Real.log 2 := by
  simpa using vonNeumannEntropy_le_volume Ω hΩ ({(0, 0)} : Finset (Vertex 2))

/-- A concrete normalized grid state, so the bridge hypotheses are inhabited. -/
def allZeroState : State 2 2 := PiLp.single 2 (fun _ => (0 : Fin 2)) 1

theorem allZeroState_norm : ‖allZeroState‖ = 1 := by
  simp [allZeroState, PiLp.norm_single]

example : vonNeumannEntropy allZeroState Finset.univ = 0 :=
  vonNeumannEntropy_univ allZeroState allZeroState_norm

/-- Removing normalization would admit the zero matrix, whose trace is not one. -/
theorem zero_state_trace_control :
    (reducedDensity (0 : State 2 2) ({(0, 0)} : Finset (Vertex 2))).trace.re ≠ 1 := by
  rw [reducedDensity_trace_re]
  norm_num

#check reducedMState
#check vonNeumannEntropy_le_volume
assert_pure_kernel allZeroState_norm
assert_pure_kernel zero_state_trace_control
assert_pure_kernel configurationEquiv
assert_pure_kernel reducedDensity_posSemidef
assert_pure_kernel reducedDensity_trace_re
assert_pure_kernel reducedMState
assert_pure_kernel vonNeumannEntropy_eq_library
assert_pure_kernel vonNeumannEntropy_nonneg
assert_pure_kernel vonNeumannEntropy_le_volume
assert_pure_kernel splitKet
assert_pure_kernel reducedMState_eq_traceRight
assert_pure_kernel vonNeumannEntropy_le_compl_volume
assert_pure_kernel vonNeumannEntropy_univ
assert_pure_kernel vonNeumannEntropy_empty
end PhysProof.GridQuantumState
