/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridLocalAction

/-!
# Local unitary invariance of grid entropy

An inside unitary conjugates the reduced matrix, so it need not preserve
that matrix. It preserves its entropy: functional calculus respects unitary
conjugation and trace is cyclic. Combined with the exterior identity, this
proves entropy invariance for independent unitaries on both sides of a cut.
It does not bound entropy growth for operations crossing the cut.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState

/-- Unitary conjugation preserves the trace of any finite Hermitian matrix. -/
theorem hermitianTrace_conj_unitary {ι : Type*} [Fintype ι] [DecidableEq ι]
    (M : HermitianMat ι ℂ) (U : Matrix.unitaryGroup ι ℂ) :
    (M.conj U.val).trace = M.trace := by
  rw [HermitianMat.trace_eq_re_trace, HermitianMat.trace_eq_re_trace,
    HermitianMat.conj_apply_mat, Matrix.trace_mul_cycle]
  have hU : U.val.conjTranspose * U.val = 1 := U.property.1
  rw [hU, Matrix.one_mul]

/-- Entropy's spectral sum is invariant under unitary conjugation.
This algebraic identity does not need positivity or normalization. -/
theorem hermitianEntropy_conj_unitary {ι : Type*} [Fintype ι] [DecidableEq ι]
    (M : HermitianMat ι ℂ) (U : Matrix.unitaryGroup ι ℂ) :
    (∑ i, Real.negMulLog ((M.conj U.val).H.eigenvalues i)) =
      ∑ i, Real.negMulLog (M.H.eigenvalues i) := by
  rw [← HermitianMat.trace_cfc_eq, ← HermitianMat.trace_cfc_eq,
    HermitianMat.cfc_conj_unitary, hermitianTrace_conj_unitary]

variable {L q : ℕ}

/-- A unitary acting on a region preserves the norm of the full vector. -/
theorem norm_liftLocal_unitary (A : Finset (Vertex L))
    (U : Matrix.unitaryGroup (RegionConfiguration q A) ℂ) (Ω : State L q) :
    ‖asMap (liftLocal A U.val) Ω‖ = ‖Ω‖ := by
  apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  rw [← reducedDensity_trace_re _ A, ← reducedDensity_trace_re Ω A,
    reducedDensity_liftLocal, Matrix.trace_mul_cycle]
  have hU : U.val.conjTranspose * U.val = 1 := U.property.1
  rw [hU, Matrix.one_mul]

/-- The inside unitary changes the density by conjugation but preserves its entropy. -/
theorem vonNeumannEntropy_liftLocal_unitary (A : Finset (Vertex L))
    (U : Matrix.unitaryGroup (RegionConfiguration q A) ℂ) (Ω : State L q) :
    vonNeumannEntropy (asMap (liftLocal A U.val) Ω) A = vonNeumannEntropy Ω A := by
  let M : HermitianMat (RegionConfiguration q A) ℂ :=
    ⟨reducedDensity Ω A, reducedDensity_isHermitian Ω A⟩
  let N : HermitianMat (RegionConfiguration q A) ℂ :=
    ⟨reducedDensity (asMap (liftLocal A U.val) Ω) A,
      reducedDensity_isHermitian (asMap (liftLocal A U.val) Ω) A⟩
  have h : N = M.conj U.val := by
    apply Subtype.ext
    exact reducedDensity_liftLocal A U.val Ω
  change (∑ i, Real.negMulLog (N.H.eigenvalues i)) =
    ∑ i, Real.negMulLog (M.H.eigenvalues i)
  rw [h]
  exact hermitianEntropy_conj_unitary M U

/-- Independent unitary operations on both sides preserve the cut entropy. -/
theorem vonNeumannEntropy_local_unitaries (A : Finset (Vertex L))
    (U : Matrix.unitaryGroup (RegionConfiguration q A) ℂ)
    (V : Matrix.unitaryGroup (RegionConfiguration q Aᶜ) ℂ) (Ω : State L q) :
    vonNeumannEntropy (asMap (liftLocal A U.val)
      (asMap (liftLocal Aᶜ V.val) Ω)) A = vonNeumannEntropy Ω A := by
  rw [vonNeumannEntropy_liftLocal_unitary]
  exact vonNeumannEntropy_liftLocal_compl_unitary A V.val V.property.1 Ω

example (Ω : State 2 2) :
    vonNeumannEntropy (asMap (liftLocal ({(0, 0)} : Finset (Vertex 2)) 1) Ω)
      ({(0, 0)} : Finset (Vertex 2)) = vonNeumannEntropy Ω {(0, 0)} :=
  vonNeumannEntropy_liftLocal_unitary _ 1 Ω

/-- The qubit bit-flip matrix, used to distinguish density and entropy invariance. -/
def bitFlip : Matrix (Fin 2) (Fin 2) ℂ := !![0, 1; 1, 0]

theorem bitFlip_unitary : bitFlip ∈ Matrix.unitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_unitaryGroup_iff']
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [bitFlip, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply]

/-- Unitary conjugation need not preserve the density matrix itself:
the bit flip exchanges the two pure basis states. -/
theorem bitFlip_density_control :
    let ρ : Matrix (Fin 2) (Fin 2) ℂ := Matrix.diagonal ![1, 0]
    bitFlip * ρ * bitFlip.conjTranspose ≠ ρ := by
  dsimp only
  intro h
  have h00 := congrFun (congrFun h 0) 0
  norm_num [bitFlip, Matrix.mul_apply, Matrix.vecMul, dotProduct, Fin.sum_univ_two] at h00

#check vonNeumannEntropy_local_unitaries
assert_pure_kernel hermitianTrace_conj_unitary
assert_pure_kernel hermitianEntropy_conj_unitary
assert_pure_kernel norm_liftLocal_unitary
assert_pure_kernel vonNeumannEntropy_liftLocal_unitary
assert_pure_kernel vonNeumannEntropy_local_unitaries
assert_pure_kernel bitFlip_unitary
assert_pure_kernel bitFlip_density_control
end PhysProof.GridQuantumState
