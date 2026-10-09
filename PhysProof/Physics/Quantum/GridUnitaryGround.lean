/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridLocalUnitary
import PhysProof.Physics.Quantum.GridProductGround

/-!
# Unitary transport of a grid ground state

Unitary conjugation preserves the exact unique-ground and full-system-gap
predicates, with the same ground energy and gap constant. This does not
assert that an arbitrary global unitary preserves the grid support of the
Hamiltonian terms. Locality must be established for the chosen operation.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

/-- The local extension of a unitary is a unitary on the full grid. -/
def liftLocalUnitary (A : Finset (Vertex L))
    (U : Matrix.unitaryGroup (RegionConfiguration q A) ℂ) :
    Matrix.unitaryGroup (Configuration L q) ℂ := by
  classical
  refine ⟨liftLocal A U.val, Matrix.mem_unitaryGroup_iff'.mpr ?_⟩
  change (liftLocal A U.val).conjTranspose * liftLocal A U.val = 1
  rw [← liftLocal_conjTranspose, ← liftLocal_mul]
  have hU : U.val.conjTranspose * U.val = 1 := U.property.1
  rw [hU, liftLocal_one]

/-- A global unitary matrix acts as a linear isometric equivalence of grid states. -/
def unitaryStateEquiv (U : Matrix.unitaryGroup (Configuration L q) ℂ) :
    State L q ≃ₗᵢ[ℂ] State L q :=
  Unitary.linearIsometryEquiv
    ⟨asMap U.val, Unitary.map_mem (Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ))
      U.property⟩

theorem unitaryStateEquiv_apply
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (Ω : State L q) :
    unitaryStateEquiv U Ω = asMap U.val Ω := rfl

theorem unitaryStateEquiv_symm_apply
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (Ω : State L q) :
    (unitaryStateEquiv U).symm Ω = asMap U.val.conjTranspose Ω := by
  change star (asMap U.val) Ω = _
  exact congrArg (fun f : State L q →L[ℂ] State L q => f Ω)
    (map_star (Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ)) U.val).symm

/-- Change of basis for the Hamiltonian, as an actual matrix. -/
def conjugateHamiltonian (U : Matrix.unitaryGroup (Configuration L q) ℂ)
    (H : Operator L q) : Operator L q := U.val * H * U.val.conjTranspose

theorem asMap_conjugateHamiltonian
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q) (ψ : State L q) :
    asMap (conjugateHamiltonian U H) ψ =
      unitaryStateEquiv U (asMap H ((unitaryStateEquiv U).symm ψ)) := by
  simp only [conjugateHamiltonian, unitaryStateEquiv_apply, unitaryStateEquiv_symm_apply,
    asMap, map_mul, ContinuousLinearMap.mul_apply]

theorem conjugateHamiltonian_isHermitian
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q)
    (hH : H.IsHermitian) : (conjugateHamiltonian U H).IsHermitian :=
  Matrix.isHermitian_mul_mul_conjTranspose U.val hH

/-- Conjugation retains a region when both the Hamiltonian and the unitary are supported there. -/
theorem SupportedOn.conjugateHamiltonian {A : Finset (Vertex L)}
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q)
    (hU : SupportedOn U.val A) (hH : SupportedOn H A) :
    SupportedOn (conjugateHamiltonian U H) A :=
  (hU.mul hH).mul hU.conjTranspose

/-- Expectations are transported through the same unitary change of vector. -/
theorem conjugateHamiltonian_expectation
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q) (ψ : State L q) :
    inner ℂ ψ (asMap (conjugateHamiltonian U H) ψ) =
      inner ℂ ((unitaryStateEquiv U).symm ψ)
        (asMap H ((unitaryStateEquiv U).symm ψ)) := by
  rw [asMap_conjugateHamiltonian]
  conv_lhs => lhs; rw [← (unitaryStateEquiv U).apply_symm_apply ψ]
  exact (unitaryStateEquiv U).inner_map_map _ _

/-- The full-system gap retains its constant under arbitrary global unitary conjugation. -/
theorem FullSystemGap.conjugate
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q)
    (Ω : State L q) (E₀ Δ : ℝ) (hgap : FullSystemGap H Ω E₀ Δ) :
    FullSystemGap (conjugateHamiltonian U H) (unitaryStateEquiv U Ω) E₀ Δ := by
  intro ψ
  have h := hgap ((unitaryStateEquiv U).symm ψ)
  rw [(unitaryStateEquiv U).symm.norm_map] at h
  rw [conjugateHamiltonian_expectation]
  have hi : inner ℂ (unitaryStateEquiv U Ω) ψ =
      inner ℂ Ω ((unitaryStateEquiv U).symm ψ) := by
    conv_lhs => rhs; rw [← (unitaryStateEquiv U).apply_symm_apply ψ]
    exact (unitaryStateEquiv U).inner_map_map _ _
  rwa [hi]

/-- Ground-state uniqueness, the lower energy bound and normalization all transport. -/
theorem UniqueGround.conjugate
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q)
    (Ω : State L q) (E₀ : ℝ) (hground : UniqueGround H Ω E₀) :
    UniqueGround (conjugateHamiltonian U H) (unitaryStateEquiv U Ω) E₀ := by
  obtain ⟨hnorm, heig, hlow, huniq⟩ := hground
  refine ⟨by simpa using hnorm, ?_, ?_, ?_⟩
  · rw [asMap_conjugateHamiltonian, LinearIsometryEquiv.symm_apply_apply, heig, map_smul]
  · intro ψ
    rw [conjugateHamiltonian_expectation]
    simpa using hlow ((unitaryStateEquiv U).symm ψ)
  · intro ψ hn he
    have he' : asMap H ((unitaryStateEquiv U).symm ψ) =
        (E₀ : ℂ) • (unitaryStateEquiv U).symm ψ := by
      apply (unitaryStateEquiv U).injective
      simpa only [asMap_conjugateHamiltonian, map_smul,
        LinearIsometryEquiv.apply_symm_apply] using he
    obtain ⟨θ, hθ⟩ := huniq ((unitaryStateEquiv U).symm ψ) (by simpa using hn) he'
    refine ⟨θ, ?_⟩
    simpa only [LinearIsometryEquiv.apply_symm_apply, map_smul] using
      congrArg (unitaryStateEquiv U) hθ

example (c : Configuration 2 2) (U : Matrix.unitaryGroup (Configuration 2 2) ℂ) :
    UniqueGround (conjugateHamiltonian U (productHamiltonian c))
      (unitaryStateEquiv U (productGround c)) 0 ∧
    FullSystemGap (conjugateHamiltonian U (productHamiltonian c))
      (unitaryStateEquiv U (productGround c)) 0 1 :=
  ⟨UniqueGround.conjugate U _ _ _ (productHamiltonian_uniqueGround c),
    FullSystemGap.conjugate U _ _ _ _ (productHamiltonian_gap c)⟩

#check UniqueGround.conjugate
#check FullSystemGap.conjugate
assert_pure_kernel unitaryStateEquiv
assert_pure_kernel asMap_conjugateHamiltonian
assert_pure_kernel conjugateHamiltonian_isHermitian
assert_pure_kernel conjugateHamiltonian_expectation
assert_pure_kernel FullSystemGap.conjugate
assert_pure_kernel UniqueGround.conjugate
assert_pure_kernel liftLocalUnitary
assert_pure_kernel SupportedOn.conjugateHamiltonian
end PhysProof.GridQuantumState
