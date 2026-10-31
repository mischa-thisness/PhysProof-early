/-
SPDX-License-Identifier: Apache-2.0
Original PhysProof integration for the quantum verifier extracted from OpenAI math.
-/
import PhysProof.Foundations.Complexity.QMAReversible

/-! # Exact action of the verifier gates on basis columns

Local gates change one coordinate of a basis vector. These formulas retain
complex amplitudes and all spectator coordinates, so linearity can evaluate
short circuits without expanding their full matrices. No Toffoli construction
or uniform NP simulation is asserted here.
-/
namespace PhysProof.Complexity.Quantum
open Matrix
open scoped BigOperators
noncomputable section

/-- A basis column in the full work register; no witness padding is implicit. -/
def qmaBasisVector {n : ℕ} (s : SourceSpinBasis n) : SourceSpinBasis n → ℂ :=
  Pi.single s 1

/-- All spectator coordinates must agree; the remaining factor is local. -/
theorem sourceTensor_at_entry {n : ℕ} (i : Fin n) (A : Matrix (Fin 2) (Fin 2) ℂ)
    (s t : SourceSpinBasis n) :
    sourceTensor n (fun k => if k = i then A else 1) s t =
      if ∀ j, j ≠ i → s j = t j then A (s i) (t i) else 0 := by
  classical
  by_cases hs : ∀ j, j ≠ i → s j = t j
  · rw [if_pos hs]
    unfold sourceTensor
    have hentry (k : Fin n) : (if k = i then A else 1) (s k) (t k) =
        if k = i then A (s i) (t i) else 1 := by
      by_cases hk : k = i
      · subst k
        simp
      · simp [hk, Matrix.one_apply, hs k hk]
    simp_rw [hentry]
    simp
  · rw [if_neg hs]
    push Not at hs
    obtain ⟨j, hji, hst⟩ := hs
    exact Finset.prod_eq_zero (Finset.mem_univ j) (by simp [hji, hst])

/-- A one-wire matrix maps a basis column to at most two basis columns. -/
theorem sourceTensor_at_basis {n : ℕ} (i : Fin n) (A : Matrix (Fin 2) (Fin 2) ℂ)
    (t : SourceSpinBasis n) :
    sourceTensor n (fun k => if k = i then A else 1) *ᵥ qmaBasisVector t =
      A 0 (t i) • qmaBasisVector (Function.update t i 0) +
        A 1 (t i) • qmaBasisVector (Function.update t i 1) := by
  classical
  rw [qmaBasisVector, Matrix.mulVec_single_one]
  funext s
  simp only [Matrix.col_apply, sourceTensor_at_entry, Pi.add_apply, Pi.smul_apply,
    qmaBasisVector, Pi.single_apply, smul_eq_mul]
  simp only [Function.eq_update_iff]
  by_cases hs : ∀ j, j ≠ i → s j = t j
  · generalize hsi : s i = b
    fin_cases b <;> simp_all
  · simp [hs]

theorem qubit_val (work : ℕ) (i : Fin (work + 1)) : qmaQubit work i.val = i := by
  apply Fin.ext
  exact Nat.mod_eq_of_lt i.isLt

/-- Hadamard amplitudes on an arbitrary valid wire, with all other bits fixed. -/
theorem hadamard_basis (work : ℕ) (i : Fin (work + 1)) (t : SourceSpinBasis (work + 1)) :
    qmaGateMatrix work (.hadamard i.val) *ᵥ qmaBasisVector t =
      bellScale • (qmaBasisVector (Function.update t i 0) +
        (if t i = 0 then (1 : ℂ) else -1) • qmaBasisVector (Function.update t i 1)) := by
  rw [qmaGateMatrix, qubit_val, sourceTensor_at_basis]
  generalize hti : t i = b
  fin_cases b <;>
    ext s <;> simp [qmaHadamard, Pi.smul_apply, smul_eq_mul, mul_add]

/-- T changes only the phase of a basis column whose chosen bit is one. -/
theorem phaseT_basis (work : ℕ) (i : Fin (work + 1)) (t : SourceSpinBasis (work + 1)) :
    qmaGateMatrix work (.phaseT i.val) *ᵥ qmaBasisVector t =
      (if t i = 0 then (1 : ℂ) else bellScale * (1 + Complex.I)) • qmaBasisVector t := by
  rw [qmaGateMatrix, qubit_val, sourceTensor_at_basis]
  generalize hti : t i = b
  fin_cases b
  · have hu : Function.update t i 0 = t := Function.update_eq_self_iff.mpr hti.symm
    simp [qmaPhaseT, hu]
  · have hu : Function.update t i 1 = t := Function.update_eq_self_iff.mpr hti.symm
    simp [qmaPhaseT, hu]

/-- The existing CNOT sends a basis column to its exact updated bit string.
This formula also describes malformed same-wire gates; reversibility separately
requires the distinct-wire condition in circuit well-formedness. -/
theorem controlledNot_basis (work : ℕ) (control target : Fin (work + 1))
    (t : SourceSpinBasis (work + 1)) :
    qmaGateMatrix work (.controlledNot control.val target.val) *ᵥ qmaBasisVector t =
      qmaBasisVector (qmaControlledNot work control target t) := by
  classical
  rw [qmaBasisVector, Matrix.mulVec_single_one]
  funext s
  simp [qmaGateMatrix, qubit_val, Matrix.col_apply, qmaBasisVector, Pi.single_apply]
  rfl

#check sourceTensor_at_basis
#check hadamard_basis
#check phaseT_basis
#check controlledNot_basis
example : qmaGateMatrix 2 (.phaseT 1) *ᵥ qmaBasisVector (fun _ => (1 : Fin 2)) =
    (bellScale * (1 + Complex.I)) • qmaBasisVector (fun _ => (1 : Fin 2)) := by
  simpa using phaseT_basis 2 1 (fun _ => 1)
example : qmaGateMatrix 0 (.hadamard 0) *ᵥ qmaBasisVector (fun _ => (0 : Fin 2)) =
    bellScale • (qmaBasisVector (Function.update (fun _ => (0 : Fin 2)) 0 0) +
      qmaBasisVector (Function.update (fun _ => (0 : Fin 2)) 0 1)) := by
  simpa using hadamard_basis 0 0 (fun _ => 0)
assert_pure_kernel sourceTensor_at_entry
assert_pure_kernel sourceTensor_at_basis
assert_pure_kernel hadamard_basis
assert_pure_kernel phaseT_basis
assert_pure_kernel controlledNot_basis
end
end PhysProof.Complexity.Quantum
