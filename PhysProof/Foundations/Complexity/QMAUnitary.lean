/-
SPDX-License-Identifier: Apache-2.0
The two sourceTensor laws are extracted from OpenAI math
adc7f1241b42e322a6451854ab7e4b4c146bf78a,
lean/OAI/MathematicalPhysics/ContinuumCoulomb/Reduction/SourcePauli.lean:16-30.
The remaining proofs connect the previously ported verifier to probability bounds.
See LICENSES/Apache-2.0.txt.
-/
import PhysProof.Foundations.Complexity.QMA
import Mathlib.LinearAlgebra.UnitaryGroup

/-! # The quantum verifier preserves probability

The actual H/T/CNOT matrices, their tensor lifts and their ordered circuit
product are unitary. This validates the existing Born acceptance formula;
it supplies no circuit generator or reversible simulation of NP verifiers.
-/
-- Expose matrix function types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] Matrix

namespace PhysProof.Complexity.Quantum
open Matrix
open scoped BigOperators
noncomputable section

theorem sourceTensor_one (n : ℕ) : sourceTensor n (fun _ => 1) = 1 := by
  classical
  ext s t
  by_cases hst : s = t
  · subst t
    simp [sourceTensor]
  · obtain ⟨i, hi⟩ := Function.ne_iff.mp hst
    simp only [Matrix.one_apply, if_neg hst, sourceTensor]
    exact Finset.prod_eq_zero (Finset.mem_univ i) (by simp [hi])

theorem sourceTensor_mul (n : ℕ) (M N : Fin n → Matrix (Fin 2) (Fin 2) ℂ) :
    sourceTensor n M * sourceTensor n N = sourceTensor n (fun i => M i * N i) := by
  ext s t
  simp only [Matrix.mul_apply, sourceTensor, ← Finset.prod_mul_distrib]
  exact (Fintype.prod_sum (fun i a => M i (s i) a * N i a (t i))).symm

theorem sourceTensor_star (n : ℕ) (M : Fin n → Matrix (Fin 2) (Fin 2) ℂ) :
    star (sourceTensor n M) = sourceTensor n (fun i => star (M i)) := by
  ext s t
  simp [Matrix.star_apply, sourceTensor, star_prod]

theorem sourceTensor_unitary (n : ℕ) (M : Fin n → Matrix (Fin 2) (Fin 2) ℂ)
    (hM : ∀ i, M i ∈ Matrix.unitaryGroup (Fin 2) ℂ) :
    sourceTensor n M ∈ Matrix.unitaryGroup (SourceSpinBasis n) ℂ := by
  classical
  rw [Matrix.mem_unitaryGroup_iff', sourceTensor_star, sourceTensor_mul]
  simpa only [funext (fun i => (Matrix.mem_unitaryGroup_iff'.mp (hM i)))] using
    sourceTensor_one n

@[simp] theorem star_bellScale : star bellScale = bellScale := by
  simp [bellScale]

@[simp] theorem conj_bellScale : (starRingEnd ℂ) bellScale = bellScale := by
  simp [bellScale]

theorem hadamard_star : star qmaHadamard = qmaHadamard := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [qmaHadamard, Matrix.star_apply]

theorem hadamard_unitary : qmaHadamard ∈ Matrix.unitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_unitaryGroup_iff', hadamard_star, hadamard_square]

theorem phaseT_unitary : qmaPhaseT ∈ Matrix.unitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_unitaryGroup_iff']
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [qmaPhaseT, Matrix.mul_apply, Matrix.star_apply, Fin.sum_univ_two,
      StarMul.star_mul, star_add, star_bellScale, conj_bellScale]
  calc
    bellScale * (1 + -Complex.I) * (bellScale * (1 + Complex.I)) =
        bellScale ^ 2 * (1 - Complex.I ^ 2) := by ring
    _ = 1 := by rw [bellScale_sq, Complex.I_sq]; norm_num

/-- Distinct control and target are essential: targeting the control itself
can erase a one and need not be reversible. -/
theorem controlledNot_involutive (work : ℕ) (control target : Fin (work + 1))
    (hct : control ≠ target) : Function.Involutive (qmaControlledNot work control target) := by
  intro s
  funext i
  simp only [qmaControlledNot, hct, false_and, if_false]
  by_cases hi : i = target ∧ s control = 1
  · simp only [if_pos hi, Equiv.swap_apply_self]
  · simp only [if_neg hi]

theorem controlledNot_matrix_unitary (work : ℕ) (control target : Fin (work + 1))
    (hct : control ≠ target) :
    (fun s t => if s = qmaControlledNot work control target t then (1 : ℂ) else 0) ∈
      Matrix.unitaryGroup (SourceSpinBasis (work + 1)) ℂ := by
  classical
  have hf := controlledNot_involutive work control target hct
  apply Matrix.mem_unitaryGroup_iff'.mpr
  ext s t
  simp only [Matrix.mul_apply, Matrix.star_apply]
  by_cases hst : s = t
  · subst t
    simp
  · simp [hst, hf.injective.ne (Ne.symm hst)]

theorem gate_unitary (work : ℕ) (g : QMAGate) (hg : g.WellFormed (work + 1)) :
    qmaGateMatrix work g ∈ Matrix.unitaryGroup (SourceSpinBasis (work + 1)) ℂ := by
  classical
  cases g with
  | hadamard i =>
    apply sourceTensor_unitary
    intro k
    split_ifs
    · exact hadamard_unitary
    · exact (Matrix.unitaryGroup _ _).one_mem
  | phaseT i =>
    apply sourceTensor_unitary
    intro k
    split_ifs
    · exact phaseT_unitary
    · exact (Matrix.unitaryGroup _ _).one_mem
  | controlledNot i j =>
    apply controlledNot_matrix_unitary
    intro heq
    have heq' := congrArg Fin.val heq
    simp only [qmaQubit, Nat.mod_eq_of_lt hg.1, Nat.mod_eq_of_lt hg.2.1] at heq'
    exact hg.2.2 heq'

theorem circuit_unitary (c : QMACircuit) (hc : c.WellFormed) :
    qmaCircuitMatrix c ∈ Matrix.unitaryGroup (SourceSpinBasis (c.work + 1)) ℂ := by
  classical
  unfold qmaCircuitMatrix
  generalize hgs : c.gates = gs
  have hvalid : ∀ g ∈ gs, g.WellFormed (c.work + 1) := by simpa [← hgs] using hc.2
  suffices ∀ M ∈ Matrix.unitaryGroup (SourceSpinBasis (c.work + 1)) ℂ,
      gs.foldl (fun M g => qmaGateMatrix c.work g * M) M ∈
        Matrix.unitaryGroup (SourceSpinBasis (c.work + 1)) ℂ by
    exact this 1 (Matrix.unitaryGroup _ _).one_mem
  clear hgs
  induction gs with
  | nil => simp
  | cons g gs ih =>
    intro M hM
    apply ih (fun x hx => hvalid x (List.mem_cons_of_mem _ hx))
    exact (Matrix.unitaryGroup _ _).mul_mem (gate_unitary _ _ (hvalid g (by simp))) hM

/-- A unitary matrix preserves the sum of squared amplitudes. -/
theorem unitary_normSq_sum {ι : Type*} [Fintype ι] [DecidableEq ι]
    (U : Matrix ι ι ℂ) (hU : U ∈ Matrix.unitaryGroup ι ℂ) (v : ι → ℂ) :
    ∑ i, Complex.normSq ((U *ᵥ v) i) = ∑ i, Complex.normSq (v i) := by
  have h : star (U *ᵥ v) ⬝ᵥ (U *ᵥ v) = star v ⬝ᵥ v := by
    rw [star_mulVec, dotProduct_mulVec, vecMul_vecMul]
    rw [← Matrix.star_eq_conjTranspose, Matrix.mem_unitaryGroup_iff'.mp hU, vecMul_one]
  apply Complex.ofReal_injective
  simpa only [Complex.ofReal_sum, Complex.normSq_eq_conj_mul_self, dotProduct,
    Pi.star_apply, Complex.star_def] using h

/-- Extend a witness basis string with the zero ancillas used by the verifier. -/
def qmaBasisPad (c : QMACircuit) (w : SourceSpinBasis c.witness) :
    SourceSpinBasis (c.work + 1) :=
  fun i => if h : i.val < c.witness then w ⟨i.val, h⟩ else 0

theorem basisPad_injective (c : QMACircuit) (hc : c.WellFormed) :
    Function.Injective (qmaBasisPad c) := by
  intro s t h
  funext i
  have hi : i.val < c.work + 1 := lt_of_lt_of_le i.isLt (hc.1.trans (Nat.le_succ _))
  have := congrFun h ⟨i.val, hi⟩
  simpa only [qmaBasisPad, dif_pos i.isLt] using this

theorem initialState_pad (c : QMACircuit) (hc : c.WellFormed)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness)) (w : SourceSpinBasis c.witness) :
    qmaInitialState c hc ψ (qmaBasisPad c w) = ψ w := by
  have ha : ∀ i : Fin (c.work + 1), c.witness ≤ i.val → qmaBasisPad c w i = 0 := by
    intro i hi
    simp [qmaBasisPad, Nat.not_lt.mpr hi]
  have hp : (fun i : Fin c.witness => qmaBasisPad c w
      ⟨i.val, lt_of_lt_of_le i.isLt (hc.1.trans (Nat.le_succ _))⟩) = w := by
    funext i
    simp [qmaBasisPad, i.isLt]
  simp only [qmaInitialState, if_pos ha, hp]

theorem initialState_zero_off_pad (c : QMACircuit) (hc : c.WellFormed)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness)) (s : SourceSpinBasis (c.work + 1))
    (hs : s ∉ Set.range (qmaBasisPad c)) : qmaInitialState c hc ψ s = 0 := by
  unfold qmaInitialState
  split_ifs with ha
  · exfalso
    apply hs
    refine ⟨fun i => s ⟨i.val, lt_of_lt_of_le i.isLt (hc.1.trans (Nat.le_succ _))⟩, ?_⟩
    funext i
    dsimp only [qmaBasisPad]
    split_ifs with hi
    · rfl
    · exact (ha i (Nat.le_of_not_lt hi)).symm
  · rfl

/-- Zero ancillas embed the entire witness isometrically, including the
zero-qubit witness and the maximal permitted witness width. -/
theorem initialState_normSq_sum (c : QMACircuit) (hc : c.WellFormed)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness)) :
    ∑ s, Complex.normSq (qmaInitialState c hc ψ s) = ‖ψ‖ ^ 2 := by
  classical
  calc
    _ = ∑ s ∈ Finset.univ.image (qmaBasisPad c),
        Complex.normSq (qmaInitialState c hc ψ s) := by
      symm
      apply Finset.sum_subset (Finset.subset_univ _)
      intro s _ hs
      have hout : s ∉ Set.range (qmaBasisPad c) := by simpa using hs
      simp [initialState_zero_off_pad c hc ψ s hout]
    _ = ∑ w, Complex.normSq (qmaInitialState c hc ψ (qmaBasisPad c w)) := by
      rw [Finset.sum_image]
      exact fun _ _ _ _ h => basisPad_injective c hc h
    _ = ∑ w, Complex.normSq (ψ w) := by simp only [initialState_pad]
    _ = ‖ψ‖ ^ 2 := by
      rw [EuclideanSpace.norm_sq_eq]
      simp only [Complex.normSq_eq_norm_sq]

theorem circuit_output_normSq_sum (c : QMACircuit) (hc : c.WellFormed)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness)) :
    ∑ s, Complex.normSq ((qmaCircuitMatrix c *ᵥ qmaInitialState c hc ψ) s) = ‖ψ‖ ^ 2 := by
  rw [unitary_normSq_sum _ (circuit_unitary c hc), initialState_normSq_sum]

/-- The unnormalized acceptance mass is bounded by the witness's squared norm. -/
theorem acceptance_le_norm_sq (c : QMACircuit) (hc : c.WellFormed)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness)) :
    qmaAcceptance c hc ψ ≤ ‖ψ‖ ^ 2 := by
  rw [← circuit_output_normSq_sum c hc ψ]
  apply Finset.sum_le_sum
  intro s _
  split_ifs
  · exact le_rfl
  · exact Complex.normSq_nonneg _

/-- The existing verifier's Born measurement is an actual probability. -/
theorem acceptance_mem_unitInterval (c : QMACircuit) (hc : c.WellFormed)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness)) (hψ : ‖ψ‖ = 1) :
    qmaAcceptance c hc ψ ∈ Set.Icc (0 : ℝ) 1 := by
  exact ⟨acceptance_nonnegative c hc ψ, by simpa [hψ] using acceptance_le_norm_sq c hc ψ⟩

/-- With no gates the final ancilla is still zero, regardless of the witness. -/
theorem acceptance_empty (c : QMACircuit) (hc : c.WellFormed) (hg : c.gates = [])
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness)) : qmaAcceptance c hc ψ = 0 := by
  classical
  apply Finset.sum_eq_zero
  intro s _
  split_ifs with hs
  · have hbad : ¬ (∀ i : Fin (c.work + 1), c.witness ≤ i.val → s i = 0) := by
      intro h
      have hz := h (Fin.last c.work) hc.1
      rw [hs] at hz
      exact (by decide : (1 : Fin 2) ≠ 0) hz
    simp [qmaCircuitMatrix, hg, qmaInitialState, hbad]
  · rfl

/-- The well-formedness condition rules out an actually irreversible map. -/
theorem same_wire_cnot_not_injective :
    ¬ Function.Injective (qmaControlledNot 0 0 0) := by
  intro hinj
  have h : qmaControlledNot 0 0 0 (fun _ => 0) =
      qmaControlledNot 0 0 0 (fun _ => 1) := by
    funext i
    have hi : i = 0 := by apply Fin.ext; omega
    simp [qmaControlledNot, hi]
  have heq := congrFun (hinj h) 0
  exact (by decide : (0 : Fin 2) ≠ 1) heq

#check gate_unitary
#check circuit_unitary
#check acceptance_mem_unitInterval
example : qmaCircuitMatrix ⟨1, 0, [.hadamard 0, .controlledNot 0 1]⟩ ∈
    Matrix.unitaryGroup (SourceSpinBasis 2) ℂ :=
  circuit_unitary _ (by simp [QMACircuit.WellFormed, QMAGate.WellFormed])
example : ¬ QMAGate.WellFormed 1 (.controlledNot 0 0) := by
  simp [QMAGate.WellFormed]
assert_pure_kernel sourceTensor_unitary
assert_pure_kernel gate_unitary
assert_pure_kernel circuit_unitary
assert_pure_kernel initialState_normSq_sum
assert_pure_kernel circuit_output_normSq_sum
assert_pure_kernel acceptance_mem_unitInterval
assert_pure_kernel acceptance_empty
assert_pure_kernel same_wire_cnot_not_injective
end
end PhysProof.Complexity.Quantum
