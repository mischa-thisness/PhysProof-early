/- @dashboard
id: chsh_expectation
label: CHSH — from operators to predicted scores
phase: 6
difficulty: medium
blocks: chsh_prediction_certificate
blockedBy: tsirelson_operator_bound, pauli_chsh
witness_level: intended
domain: quantum_info
desc: For every finite-dimensional system with four self-adjoint involutions commuting across the two parties, every normalized vector state has a real CHSH expectation in [-2√2, 2√2]. Cauchy–Schwarz transfers the general operator bound to scalar predictions. The concrete Pauli observables witness that the hypotheses are inhabited.
relevance: Experimental CHSH values are scalar scores. This bridge explains why the operator ceiling constrains model predictions, without assuming a particular observed value or an apparatus realization.
diffRationale: The operator ceiling is imported; Cauchy–Schwarz and the L2 operator action estimate control the expectation. No score bound is assumed in the observable structure.
links:
  - Unified validation | /validation | tool
-/

import PhysProof.Physics.Quantum.PauliCHSH
import PhysProof.Util.AssertPureKernel

/-! # From a CHSH operator bound to state predictions

All matrices use the L2 operator norm. The state is an arbitrary normalized
complex vector, not the measured score. The assumptions describe dichotomic
observables and commuting parties; none assumes the desired ceiling.
This formalizes the prediction map, not the identification of a laboratory
apparatus with a mathematical state. -/

namespace PhysProof.Quantum.CHSH

open scoped Matrix Matrix.Norms.L2Operator ComplexInnerProductSpace

variable {n : Type*} [Fintype n] [DecidableEq n] [Nonempty n]

/-- Four dichotomic observables on two commuting subsystems. -/
structure Observables (n : Type*) [Fintype n] [DecidableEq n] where
  alice : Fin 2 → Matrix n n ℂ
  bob : Fin 2 → Matrix n n ℂ
  alice_selfAdjoint : ∀ i, IsSelfAdjoint (alice i)
  bob_selfAdjoint : ∀ i, IsSelfAdjoint (bob i)
  alice_sq : ∀ i, alice i * alice i = 1
  bob_sq : ∀ i, bob i * bob i = 1
  cross_commute : ∀ i j, Commute (alice i) (bob j)

/-- The CHSH operator with the convention + + + −. -/
noncomputable def Observables.operator (q : Observables n) : Matrix n n ℂ :=
  q.alice 0 * q.bob 0 + q.alice 0 * q.bob 1 +
  q.alice 1 * q.bob 0 - q.alice 1 * q.bob 1

/-- The real expectation of the CHSH operator in a vector state. -/
noncomputable def Observables.score (q : Observables n)
    (ψ : EuclideanSpace ℂ n) : ℝ :=
  (inner ℂ ψ ((EuclideanSpace.equiv n ℂ).symm (q.operator *ᵥ ψ))).re

theorem Observables.operator_norm_le (q : Observables n) :
    ‖q.operator‖ ≤ 2 * Real.sqrt 2 :=
  Tsirelson.chsh_tsirelson_ceiling _ _ _ _
    (q.alice_selfAdjoint 0) (q.alice_selfAdjoint 1)
    (q.bob_selfAdjoint 0) (q.bob_selfAdjoint 1)
    (q.alice_sq 0) (q.alice_sq 1) (q.bob_sq 0) (q.bob_sq 1)
    (q.cross_commute 0 0) (q.cross_commute 0 1)
    (q.cross_commute 1 0) (q.cross_commute 1 1)

/-- A scalar prediction inherits the operator norm bound by Cauchy–Schwarz. -/
theorem Observables.abs_score_le_norm (q : Observables n)
    (ψ : EuclideanSpace ℂ n) (hψ : ‖ψ‖ = 1) :
    |q.score ψ| ≤ ‖q.operator‖ := by
  unfold Observables.score
  calc
    |(inner ℂ ψ ((EuclideanSpace.equiv n ℂ).symm (q.operator *ᵥ ψ))).re|
        ≤ ‖inner ℂ ψ ((EuclideanSpace.equiv n ℂ).symm (q.operator *ᵥ ψ))‖ :=
      Complex.abs_re_le_norm _
    _ ≤ ‖ψ‖ * ‖(EuclideanSpace.equiv n ℂ).symm (q.operator *ᵥ ψ)‖ :=
      norm_inner_le_norm _ _
    _ ≤ ‖ψ‖ * (‖q.operator‖ * ‖ψ‖) :=
      mul_le_mul_of_nonneg_left (q.operator.l2_opNorm_mulVec ψ) (norm_nonneg ψ)
    _ = ‖q.operator‖ := by rw [hψ]; ring

/-- The quantum ceiling applies to every normalized vector state. -/
theorem Observables.score_mem_quantum (q : Observables n)
    (ψ : EuclideanSpace ℂ n) (hψ : ‖ψ‖ = 1) :
    q.score ψ ∈ Set.Icc (-(2 * Real.sqrt 2)) (2 * Real.sqrt 2) :=
  abs_le.mp ((q.abs_score_le_norm ψ hψ).trans q.operator_norm_le)

/-- Concrete inhabitation: actual two-qubit Pauli observables. -/
noncomputable def pauliObservables : Observables (Fin 2 × Fin 2) where
  alice := ![PauliCHSH.A0, PauliCHSH.A1]
  bob := ![PauliCHSH.B0, PauliCHSH.B1]
  alice_selfAdjoint := by intro i; fin_cases i <;>
    simp [PauliCHSH.A0_isSelfAdjoint, PauliCHSH.A1_isSelfAdjoint]
  bob_selfAdjoint := by intro i; fin_cases i <;>
    simp [PauliCHSH.B0_isSelfAdjoint, PauliCHSH.B1_isSelfAdjoint]
  alice_sq := by intro i; fin_cases i <;> simp [PauliCHSH.A0_sq, PauliCHSH.A1_sq]
  bob_sq := by intro i; fin_cases i <;> simp [PauliCHSH.B0_sq, PauliCHSH.B1_sq]
  cross_commute := by intro i j; fin_cases i <;> fin_cases j <;>
    simp [PauliCHSH.A0_B0_commute, PauliCHSH.A0_B1_commute,
      PauliCHSH.A1_B0_commute, PauliCHSH.A1_B1_commute]

theorem pauliObservables_operator : pauliObservables.operator = PauliCHSH.chshOp := rfl

#check Observables
#check Observables.score_mem_quantum
#check pauliObservables

-- A concrete normalized state exercises the score theorem, not just the structure.
example : pauliObservables.score (EuclideanSpace.single (0, 0) (1 : ℂ)) ∈
    Set.Icc (-(2 * Real.sqrt 2)) (2 * Real.sqrt 2) := by
  apply Observables.score_mem_quantum
  simp

assert_no_sorry Observables.score_mem_quantum
assert_pure_kernel Observables.score_mem_quantum
assert_pure_kernel pauliObservables

end PhysProof.Quantum.CHSH
