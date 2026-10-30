/-
SPDX-License-Identifier: Apache-2.0
Original PhysProof integration for the quantum verifier extracted from OpenAI math.
-/
import PhysProof.Foundations.Complexity.QMAUnitary

/-! # Reversible classical verification on arbitrary quantum witnesses

If the actual circuit matrix implements a permutation of computational basis
states, its Born acceptance is the sum of accepted classical certificate weights.
This proves all-witness soundness and basis-witness completeness for that interface.
Constructing a uniform polynomial-time circuit generator remains a separate task.
-/
-- Expose matrix function types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] Matrix

namespace PhysProof.Complexity.Quantum
open Matrix
open scoped BigOperators
noncomputable section

/-- A semantic specification of the actual circuit matrix, not a complexity
assumption or a premise asserting the desired acceptance probability. -/
def QMACircuit.ImplementsPermutation (c : QMACircuit)
    (r : Equiv.Perm (SourceSpinBasis (c.work + 1))) : Prop :=
  qmaCircuitMatrix c = fun s t => if s = r t then 1 else 0

/-- A permutation sends each amplitude to precisely one output basis state. -/
theorem permutation_mulVec {ι : Type*} [Fintype ι] [DecidableEq ι]
    (r : Equiv.Perm ι) (v : ι → ℂ) (s : ι) :
    ((fun s t => if s = r t then (1 : ℂ) else 0) *ᵥ v) s = v (r.symm s) := by
  simp [Matrix.mulVec, dotProduct, ← r.symm_apply_eq]

/-- Restricting the initialized state to any basis event pulls that event
back to the original witness strings, with zero-ancilla states accounted for. -/
theorem initialState_event_sum (c : QMACircuit) (hc : c.WellFormed)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness))
    (P : SourceSpinBasis (c.work + 1) → Prop) [DecidablePred P] :
    (∑ s, if P s then Complex.normSq (qmaInitialState c hc ψ s) else 0) =
      ∑ w, if P (qmaBasisPad c w) then Complex.normSq (ψ w) else 0 := by
  classical
  calc
    _ = ∑ s ∈ Finset.univ.image (qmaBasisPad c),
        if P s then Complex.normSq (qmaInitialState c hc ψ s) else 0 := by
      symm
      apply Finset.sum_subset (Finset.subset_univ _)
      intro s _ hs
      have hout : s ∉ Set.range (qmaBasisPad c) := by simpa using hs
      simp [initialState_zero_off_pad c hc ψ s hout]
    _ = ∑ w, if P (qmaBasisPad c w) then
        Complex.normSq (qmaInitialState c hc ψ (qmaBasisPad c w)) else 0 := by
      rw [Finset.sum_image]
      exact fun _ _ _ _ h => basisPad_injective c hc h
    _ = _ := by simp only [initialState_pad]

/-- Exact acceptance of an arbitrary complex witness: each classical outcome
is weighted by its squared amplitude; there are no cross terms. -/
theorem permutation_acceptance (c : QMACircuit) (hc : c.WellFormed)
    (r : Equiv.Perm (SourceSpinBasis (c.work + 1))) (hr : c.ImplementsPermutation r)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness)) :
    qmaAcceptance c hc ψ = ∑ w,
      if r (qmaBasisPad c w) (Fin.last c.work) = 1 then Complex.normSq (ψ w) else 0 := by
  classical
  unfold qmaAcceptance
  rw [hr]
  simp_rw [permutation_mulVec]
  calc
    _ = ∑ s, if r s (Fin.last c.work) = 1 then
        Complex.normSq (qmaInitialState c hc ψ s) else 0 := by
      symm
      simpa using Equiv.sum_comp r (fun s : SourceSpinBasis (c.work + 1) =>
        if s (Fin.last c.work) = 1 then
        Complex.normSq (qmaInitialState c hc ψ (r.symm s)) else 0)
    _ = _ := initialState_event_sum c hc ψ _

/-- A classical certificate as a normalized complex basis vector. -/
def qmaBasisWitness (n : ℕ) (w : SourceSpinBasis n) : EuclideanSpace ℂ (SourceSpinBasis n) :=
  PiLp.single 2 w 1

/-- By construction this is the standard unit basis vector. Its norm is
Mathlib’s `PiLp.norm_single`; circuit and ancilla normalization are separate proofs. -/
@[simp] theorem basisWitness_norm (n : ℕ) (w : SourceSpinBasis n) :
    ‖qmaBasisWitness n w‖ = 1 := by
  simp [qmaBasisWitness]

theorem basisWitness_acceptance (c : QMACircuit) (hc : c.WellFormed)
    (r : Equiv.Perm (SourceSpinBasis (c.work + 1))) (hr : c.ImplementsPermutation r)
    (w : SourceSpinBasis c.witness) :
    qmaAcceptance c hc (qmaBasisWitness c.witness w) =
      if r (qmaBasisPad c w) (Fin.last c.work) = 1 then 1 else 0 := by
  classical
  rw [permutation_acceptance c hc r hr]
  simp only [qmaBasisWitness, PiLp.single_apply]
  rw [Finset.sum_eq_single w]
  · simp
  · intro b _ hbw
    simp [hbw]
  · simp

/-- If every classical certificate is rejected, every complex witness is
rejected too. No restriction to real, basis, or separable witnesses is used. -/
theorem permutation_soundness (c : QMACircuit) (hc : c.WellFormed)
    (r : Equiv.Perm (SourceSpinBasis (c.work + 1))) (hr : c.ImplementsPermutation r)
    (hreject : ∀ w, r (qmaBasisPad c w) (Fin.last c.work) ≠ 1)
    (ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness)) : qmaAcceptance c hc ψ = 0 := by
  rw [permutation_acceptance c hc r hr]
  simp only [if_neg (hreject _), Finset.sum_const_zero]

/-- A single accepted classical certificate supplies a unit quantum witness
accepted with certainty. -/
theorem permutation_completeness (c : QMACircuit) (hc : c.WellFormed)
    (r : Equiv.Perm (SourceSpinBasis (c.work + 1))) (hr : c.ImplementsPermutation r)
    (w : SourceSpinBasis c.witness) (haccept : r (qmaBasisPad c w) (Fin.last c.work) = 1) :
    ∃ ψ : EuclideanSpace ℂ (SourceSpinBasis c.witness),
      ‖ψ‖ = 1 ∧ qmaAcceptance c hc ψ = 1 := by
  refine ⟨qmaBasisWitness _ w, basisWitness_norm _ _, ?_⟩
  rw [basisWitness_acceptance c hc r hr, if_pos haccept]

/-- Once a uniform circuit generator and its classical semantics are actually
constructed, the quantum-witness obligations follow. This theorem does not
construct that generator or identify an arbitrary NP verifier with one. -/
theorem inQMA_of_permutation_verifier (P : PromiseProblem BinaryEncoding.BitString)
    (V : QuantumVerifier)
    (r : ∀ x, Equiv.Perm (SourceSpinBasis ((V.generate x).work + 1)))
    (hr : ∀ x, (V.generate x).ImplementsPermutation (r x))
    (hyes : ∀ x ∈ P.yes, ∃ w, r x (qmaBasisPad (V.generate x) w)
      (Fin.last (V.generate x).work) = 1)
    (hno : ∀ x ∈ P.no, ∀ w, r x (qmaBasisPad (V.generate x) w)
      (Fin.last (V.generate x).work) ≠ 1) : InQMA P := by
  refine ⟨V, ?_, ?_⟩
  · intro x hx
    obtain ⟨w, hw⟩ := hyes x hx
    obtain ⟨ψ, hψ, hp⟩ := permutation_completeness _ (V.wellFormed x) (r x) (hr x) w hw
    exact ⟨ψ, hψ, by rw [hp]; norm_num⟩
  · intro x hx ψ _
    rw [permutation_soundness _ (V.wellFormed x) (r x) (hr x) (hno x hx) ψ]
    norm_num

/-- The exact matrix property is attained by the existing CNOT gate. -/
def qmaCNOTPermutation (work : ℕ) (control target : Fin (work + 1))
    (hct : control ≠ target) : Equiv.Perm (SourceSpinBasis (work + 1)) where
  toFun := qmaControlledNot work control target
  invFun := qmaControlledNot work control target
  left_inv := controlledNot_involutive work control target hct
  right_inv := controlledNot_involutive work control target hct

@[simp] theorem qmaCNOTPermutation_apply (work : ℕ) (control target : Fin (work + 1))
    (hct : control ≠ target) (s : SourceSpinBasis (work + 1)) :
    qmaCNOTPermutation work control target hct s = qmaControlledNot work control target s := rfl

theorem cnot_implements (work witness : ℕ) (control target : Fin (work + 1))
    (hct : control ≠ target) :
    QMACircuit.ImplementsPermutation
      ⟨work, witness, [.controlledNot control.val target.val]⟩
      (qmaCNOTPermutation work control target hct) := by
  have hc : qmaQubit work control.val = control := by
    apply Fin.ext
    exact Nat.mod_eq_of_lt control.isLt
  have ht : qmaQubit work target.val = target := by
    apply Fin.ext
    exact Nat.mod_eq_of_lt target.isLt
  simp [QMACircuit.ImplementsPermutation, qmaCircuitMatrix, qmaGateMatrix, hc, ht,
    qmaCNOTPermutation]
  rfl

/-- A one-bit classical certificate copied into the output ancilla. -/
def copyWitnessCircuit : QMACircuit := ⟨1, 1, [.controlledNot 0 1]⟩

attribute [local implicit_reducible] copyWitnessCircuit

theorem copyWitness_wellFormed : copyWitnessCircuit.WellFormed := by
  simp [copyWitnessCircuit, QMACircuit.WellFormed, QMAGate.WellFormed]

/-- The actual one-gate circuit on every complex one-qubit witness. -/
theorem copyWitness_arbitrary (ψ : EuclideanSpace ℂ (SourceSpinBasis 1)) :
    qmaAcceptance copyWitnessCircuit copyWitness_wellFormed ψ =
      ∑ w : SourceSpinBasis 1, if w 0 = 1 then Complex.normSq (ψ w) else 0 := by
  rw [permutation_acceptance copyWitnessCircuit copyWitness_wellFormed
    (qmaCNOTPermutation 1 0 1 (by decide)) (cnot_implements 1 1 0 1 (by decide))]
  dsimp only [copyWitnessCircuit]
  apply Finset.sum_congr rfl
  intro w _
  change (if qmaControlledNot 1 0 1
    (qmaBasisPad ⟨1, 1, [.controlledNot 0 1]⟩ w) (Fin.last 1) = 1 then
    Complex.normSq (ψ w) else 0) = _
  by_cases hw : w 0 = 1 <;> simp [qmaControlledNot, qmaBasisPad, hw]

theorem copyWitness_basis (b : Fin 2) :
    qmaAcceptance copyWitnessCircuit copyWitness_wellFormed (qmaBasisWitness 1 (fun _ => b)) =
      if b = 1 then 1 else 0 := by
  have h := basisWitness_acceptance copyWitnessCircuit copyWitness_wellFormed
    (qmaCNOTPermutation 1 0 1 (by decide)) (cnot_implements 1 1 0 1 (by decide)) (fun _ => b)
  simp only [qmaCNOTPermutation_apply] at h
  fin_cases b <;>
    simpa [qmaControlledNot, qmaBasisPad, copyWitnessCircuit] using h

example : qmaAcceptance copyWitnessCircuit copyWitness_wellFormed
    (qmaBasisWitness 1 (fun _ => 0)) = 0 := by simp [copyWitness_basis]
example : qmaAcceptance copyWitnessCircuit copyWitness_wellFormed
    (qmaBasisWitness 1 (fun _ => 1)) = 1 := by simp [copyWitness_basis]

#check QMACircuit.ImplementsPermutation
#check permutation_acceptance
#check qmaBasisWitness
#check permutation_soundness
#check permutation_completeness
#check qmaCNOTPermutation
#check copyWitnessCircuit
#check inQMA_of_permutation_verifier
example : (⟨1, 1, [.controlledNot 0 1]⟩ : QMACircuit).ImplementsPermutation
    (qmaCNOTPermutation 1 0 1 (by decide)) := cnot_implements 1 1 0 1 (by decide)
assert_pure_kernel permutation_acceptance
assert_pure_kernel basisWitness_norm
assert_pure_kernel permutation_soundness
assert_pure_kernel permutation_completeness
assert_pure_kernel cnot_implements
assert_pure_kernel copyWitness_basis
assert_pure_kernel copyWitness_arbitrary
assert_pure_kernel inQMA_of_permutation_verifier
end
end PhysProof.Complexity.Quantum
