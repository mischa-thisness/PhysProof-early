/-
SPDX-License-Identifier: Apache-2.0
Original PhysProof integration for the quantum verifier extracted from OpenAI math.
-/
import PhysProof.Foundations.Complexity.QMAClassical

/-! # Reversible gates in the actual H/T/CNOT alphabet

The six-gate word H,T,T,T,T,H implements an exact classical bit flip on any
chosen wire. The proof uses the existing algebraic matrices, including their
phases, and therefore applies to arbitrary complex states by linearity.
This is a gate gadget, not a uniform reversible simulation of an NP verifier.
-/
namespace PhysProof.Complexity.Quantum
open Matrix
open scoped BigOperators
noncomputable section

/-- Four T gates give the exact Z matrix, without a discarded global phase. -/
theorem phaseT_four : qmaPhaseT ^ 4 = !![1, 0; 0, -1] := by
  have hz : (bellScale * (1 + Complex.I)) ^ 4 = (-1 : ℂ) := by
    calc
      _ = (bellScale ^ 2) ^ 2 * (1 + Complex.I) ^ 4 := by ring
      _ = -1 := by
        rw [bellScale_sq]
        calc
          _ = (1 / 4 : ℂ) * ((1 + Complex.I) ^ 2) ^ 2 := by ring
          _ = -1 := by norm_num [pow_two]; ring_nf; norm_num [Complex.I_sq]; ring
  have hd : qmaPhaseT = Matrix.diagonal ![1, bellScale * (1 + Complex.I)] := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [qmaPhaseT, Matrix.diagonal]
  rw [hd, Matrix.diagonal_pow]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.diagonal, hz]

/-- Conjugating the actual four-T phase gate by H gives the exact NOT matrix. -/
theorem hadamard_phaseT_four_hadamard :
    qmaHadamard * qmaPhaseT ^ 4 * qmaHadamard = !![0, 1; 1, 0] := by
  rw [phaseT_four]
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [qmaHadamard, Matrix.mul_apply, Fin.sum_univ_two, ← pow_two, bellScale_sq]

/-- The executable gate word uses only the verifier's existing alphabet. -/
def qmaNotGates (target : ℕ) : List QMAGate :=
  [.hadamard target, .phaseT target, .phaseT target, .phaseT target,
    .phaseT target, .hadamard target]

/-- The length is six by construction of the explicit gate word. -/
@[simp] theorem notGates_length (target : ℕ) : (qmaNotGates target).length = 6 := rfl

def qmaBitFlip (work : ℕ) (target : Fin (work + 1))
    (s : SourceSpinBasis (work + 1)) : SourceSpinBasis (work + 1) :=
  fun i => if i = target then Equiv.swap (0 : Fin 2) 1 (s i) else s i

theorem bitFlip_involutive (work : ℕ) (target : Fin (work + 1)) :
    Function.Involutive (qmaBitFlip work target) := by
  intro s
  funext i
  by_cases hi : i = target <;> simp [qmaBitFlip, hi]

def qmaNOTPermutation (work : ℕ) (target : Fin (work + 1)) :
    Equiv.Perm (SourceSpinBasis (work + 1)) where
  toFun := qmaBitFlip work target
  invFun := qmaBitFlip work target
  left_inv := bitFlip_involutive work target
  right_inv := bitFlip_involutive work target

/-- Tensoring local permutation matrices gives the componentwise permutation. -/
theorem sourceTensor_permutation (n : ℕ) (r : Fin n → Equiv.Perm (Fin 2)) :
    sourceTensor n (fun i s t => if s = r i t then (1 : ℂ) else 0) =
      fun s t => if s = (fun i => r i (t i)) then 1 else 0 := by
  classical
  ext s t
  by_cases hst : s = fun i => r i (t i)
  · subst s
    simp [sourceTensor]
  · obtain ⟨i, hi⟩ := Function.ne_iff.mp hst
    simp only [if_neg hst, sourceTensor]
    exact Finset.prod_eq_zero (Finset.mem_univ i) (by simp [hi])

/-- Full circuit equality, including every untouched wire and every phase. -/
theorem not_implements (work witness : ℕ) (target : Fin (work + 1)) :
    QMACircuit.ImplementsPermutation ⟨work, witness, qmaNotGates target.val⟩
      (qmaNOTPermutation work target) := by
  have ht : qmaQubit work target.val = target := by
    apply Fin.ext
    exact Nat.mod_eq_of_lt target.isLt
  have hlocal : qmaHadamard * (qmaPhaseT * (qmaPhaseT *
      (qmaPhaseT * (qmaPhaseT * qmaHadamard)))) = !![0, 1; 1, 0] := by
    simpa only [pow_succ, pow_zero, one_mul, mul_assoc] using hadamard_phaseT_four_hadamard
  have hword : qmaCircuitMatrix ⟨work, witness, qmaNotGates target.val⟩ =
      sourceTensor (work + 1) (fun k => if k = target then !![0, 1; 1, 0] else 1) := by
    simp only [qmaCircuitMatrix, qmaNotGates, List.foldl_cons, List.foldl_nil,
      qmaGateMatrix, ht, mul_one]
    simp_rw [sourceTensor_mul]
    congr 1
    funext k
    by_cases hk : k = target <;> simp [hk, hlocal]
  rw [QMACircuit.ImplementsPermutation, hword]
  let r : Fin (work + 1) → Equiv.Perm (Fin 2) :=
    fun i => if i = target then Equiv.swap 0 1 else Equiv.refl _
  have hentry : (fun k => if k = target then (!![0, 1; 1, 0] : Matrix (Fin 2) (Fin 2) ℂ)
      else 1) = (fun k s t => if s = r k t then (1 : ℂ) else 0) := by
    funext k s t
    by_cases hk : k = target
    · fin_cases s <;> fin_cases t <;> simp [r, hk]
    · simp [r, hk, Matrix.one_apply]
  rw [hentry, sourceTensor_permutation]
  have hr : ∀ t, (fun i => r i (t i)) = qmaNOTPermutation work target t := by
    intro t
    funext i
    change r i (t i) = qmaBitFlip work target t i
    by_cases hi : i = target <;> simp [r, qmaBitFlip, hi]
  simp only [hr] <;> rfl

theorem not_wellFormed (work witness : ℕ) (hw : witness ≤ work)
    (target : Fin (work + 1)) :
    (⟨work, witness, qmaNotGates target.val⟩ : QMACircuit).WellFormed := by
  simpa [QMACircuit.WellFormed, qmaNotGates, QMAGate.WellFormed, hw] using
    Nat.le_of_lt_succ target.isLt

/-- Appending gate words applies the later circuit on the left. -/
theorem circuitMatrix_append (work witness : ℕ) (first second : List QMAGate) :
    qmaCircuitMatrix ⟨work, witness, first ++ second⟩ =
      qmaCircuitMatrix ⟨work, witness, second⟩ *
        qmaCircuitMatrix ⟨work, witness, first⟩ := by
  have hfold (gs : List QMAGate) (M : Matrix (SourceSpinBasis (work + 1))
      (SourceSpinBasis (work + 1)) ℂ) :
      gs.foldl (fun A g => qmaGateMatrix work g * A) M =
        gs.foldl (fun A g => qmaGateMatrix work g * A) 1 * M := by
    induction gs generalizing M with
    | nil => simp
    | cons g gs ih =>
      simp only [List.foldl_cons]
      rw [ih (qmaGateMatrix work g * M), ih (qmaGateMatrix work g * 1), mul_one, mul_assoc]
  unfold qmaCircuitMatrix
  rw [List.foldl_append]
  exact hfold second _

/-- Exact permutation semantics compose in the executable gate order. -/
theorem append_implements (work witness : ℕ) (first second : List QMAGate)
    (r q : Equiv.Perm (SourceSpinBasis (work + 1)))
    (hr : QMACircuit.ImplementsPermutation ⟨work, witness, first⟩ r)
    (hq : QMACircuit.ImplementsPermutation ⟨work, witness, second⟩ q) :
    QMACircuit.ImplementsPermutation ⟨work, witness, first ++ second⟩ (r.trans q) := by
  classical
  unfold QMACircuit.ImplementsPermutation at *
  rw [circuitMatrix_append, hr, hq]
  ext s t
  change (∑ k, (if s = q k then (1 : ℂ) else 0) *
    (if k = r t then 1 else 0)) = if s = q (r t) then 1 else 0
  simp

/-- Flipping the measured zero ancilla accepts with the entire witness mass.
The statement includes arbitrary complex witnesses and the zero-qubit case. -/
theorem not_output_acceptance (work witness : ℕ) (hw : witness ≤ work)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis witness)) :
    qmaAcceptance ⟨work, witness, qmaNotGates work⟩
      (not_wellFormed work witness hw (Fin.last work)) ψ = ‖ψ‖ ^ 2 := by
  rw [permutation_acceptance _ _ (qmaNOTPermutation work (Fin.last work))
    (not_implements work witness (Fin.last work))]
  have hpad : ¬ work < witness := Nat.not_lt.mpr hw
  change (∑ x : SourceSpinBasis witness,
    if qmaBitFlip work (Fin.last work)
      (qmaBasisPad ⟨work, witness, qmaNotGates work⟩ x) (Fin.last work) = 1
    then Complex.normSq (ψ.ofLp x) else 0) = ‖ψ‖ ^ 2
  simp [qmaBitFlip, qmaBasisPad, hpad, EuclideanSpace.norm_sq_eq,
    Complex.normSq_eq_norm_sq]

#check not_implements
#check not_wellFormed
#check append_implements
#check not_output_acceptance
example : QMACircuit.ImplementsPermutation
    ⟨1, 1, [.controlledNot 0 1] ++ qmaNotGates 1⟩
    ((qmaCNOTPermutation 1 0 1 (by decide)).trans (qmaNOTPermutation 1 1)) :=
  append_implements 1 1 _ _ _ _ (cnot_implements 1 1 0 1 (by decide)) (not_implements 1 1 1)
example : qmaAcceptance ⟨0, 0, qmaNotGates 0⟩ (not_wellFormed 0 0 (by omega) 0)
    (qmaBasisWitness 0 (fun i => Fin.elim0 i)) = 1 := by
  rw [not_output_acceptance 0 0 (by omega), basisWitness_norm, one_pow]
example : qmaBitFlip 0 0 (fun _ => 0) = fun _ => 1 := by
  funext i
  have hi : i = 0 := by apply Fin.ext; omega
  simp [qmaBitFlip, hi]
example : qmaBitFlip 0 0 (fun _ => 1) = fun _ => 0 := by
  funext i
  have hi : i = 0 := by apply Fin.ext; omega
  simp [qmaBitFlip, hi]
assert_pure_kernel phaseT_four
assert_pure_kernel hadamard_phaseT_four_hadamard
assert_pure_kernel sourceTensor_permutation
assert_pure_kernel bitFlip_involutive
assert_pure_kernel not_implements
assert_pure_kernel not_wellFormed
assert_pure_kernel circuitMatrix_append
assert_pure_kernel append_implements
assert_pure_kernel not_output_acceptance
end
end PhysProof.Complexity.Quantum
