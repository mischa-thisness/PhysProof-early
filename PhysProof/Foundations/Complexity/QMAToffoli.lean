/-
SPDX-License-Identifier: Apache-2.0
Original PhysProof integration for the quantum verifier extracted from OpenAI math.
-/
import PhysProof.Foundations.Complexity.QMAGateAction

/-! # Exact Toffoli synthesis on arbitrary distinct wires

The chosen logical wires sit at arbitrary pairwise-distinct positions in a
larger register. Painting their bits preserves every spectator. The actual
33-gate H/T/CNOT word is proved equal to the Toffoli permutation matrix,
including its phases. This supplies a gate, not a uniform NP verifier.
-/
namespace PhysProof.Complexity.Quantum
open Matrix
open scoped BigOperators
noncomputable section

def qmaPaintThree {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (b : SourceSpinBasis 3) : SourceSpinBasis (work + 1) :=
  fun j => if j = w 0 then b 0 else if j = w 1 then b 1 else if j = w 2 then b 2 else s j

theorem paintThree_at {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (hw : Function.Injective w)
    (b : SourceSpinBasis 3) (i : Fin 3) : qmaPaintThree s w b (w i) = b i := by
  fin_cases i <;> simp [qmaPaintThree, hw.eq_iff]

theorem paintThree_original {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) : qmaPaintThree s w (fun i => s (w i)) = s := by
  funext j
  simp only [qmaPaintThree]
  split_ifs <;> simp_all

theorem paintThree_injective {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (hw : Function.Injective w) :
    Function.Injective (qmaPaintThree s w) := by
  intro b c h
  funext i
  have hi := congrFun h (w i)
  simpa only [paintThree_at s w hw] using hi

theorem paintThree_update {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (hw : Function.Injective w)
    (b : SourceSpinBasis 3) (i : Fin 3) (v : Fin 2) :
    Function.update (qmaPaintThree s w b) (w i) v =
      qmaPaintThree s w (Function.update b i v) := by
  have h01 : w 0 ≠ w 1 := hw.ne (by decide)
  have h02 : w 0 ≠ w 2 := hw.ne (by decide)
  have h12 : w 1 ≠ w 2 := hw.ne (by decide)
  funext j
  fin_cases i <;>
    by_cases h0 : j = w 0 <;> by_cases h1 : j = w 1 <;> by_cases h2 : j = w 2 <;>
      simp_all [qmaPaintThree, Function.update_apply]

theorem controlledNot_paintThree {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (hw : Function.Injective w)
    (b : SourceSpinBasis 3) (control target : Fin 3) :
    qmaControlledNot work (w control) (w target) (qmaPaintThree s w b) =
      qmaPaintThree s w (qmaControlledNot 2 control target b) := by
  funext j
  by_cases h0 : j = w 0
  · subst j
    simp [qmaControlledNot, paintThree_at s w hw, hw.eq_iff]
  by_cases h1 : j = w 1
  · subst j
    simp [qmaControlledNot, paintThree_at s w hw, hw.eq_iff]
  by_cases h2 : j = w 2
  · subst j
    simp [qmaControlledNot, paintThree_at s w hw, hw.eq_iff]
  have hj : ∀ i : Fin 3, j ≠ w i := by
    intro i
    fin_cases i <;> assumption
  simp [qmaControlledNot, hj target, qmaPaintThree, h0, h1, h2]

theorem hadamard_paintThree {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (hw : Function.Injective w)
    (b : SourceSpinBasis 3) (i : Fin 3) :
    qmaGateMatrix work (.hadamard (w i).val) *ᵥ qmaBasisVector (qmaPaintThree s w b) =
      bellScale • (qmaBasisVector (qmaPaintThree s w (Function.update b i 0)) +
        (if b i = 0 then (1 : ℂ) else -1) •
          qmaBasisVector (qmaPaintThree s w (Function.update b i 1))) := by
  rw [hadamard_basis, paintThree_at s w hw,
    paintThree_update s w hw, paintThree_update s w hw]

theorem phaseT_paintThree {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (hw : Function.Injective w)
    (b : SourceSpinBasis 3) (i : Fin 3) :
    qmaGateMatrix work (.phaseT (w i).val) *ᵥ qmaBasisVector (qmaPaintThree s w b) =
      (if b i = 0 then (1 : ℂ) else bellScale * (1 + Complex.I)) •
        qmaBasisVector (qmaPaintThree s w b) := by
  rw [phaseT_basis, paintThree_at s w hw]

theorem controlledNot_paintThree_basis {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (hw : Function.Injective w)
    (b : SourceSpinBasis 3) (control target : Fin 3) :
    qmaGateMatrix work (.controlledNot (w control).val (w target).val) *ᵥ
        qmaBasisVector (qmaPaintThree s w b) =
      qmaBasisVector (qmaPaintThree s w (qmaControlledNot 2 control target b)) := by
  rw [controlledNot_basis, controlledNot_paintThree s w hw]

theorem circuit_cons_action (work witness : ℕ) (g : QMAGate) (gs : List QMAGate)
    (v : SourceSpinBasis (work + 1) → ℂ) :
    qmaCircuitMatrix ⟨work, witness, g :: gs⟩ *ᵥ v =
      qmaCircuitMatrix ⟨work, witness, gs⟩ *ᵥ (qmaGateMatrix work g *ᵥ v) := by
  change qmaCircuitMatrix ⟨work, witness, [g] ++ gs⟩ *ᵥ v = _
  rw [circuitMatrix_append]
  have hg : qmaCircuitMatrix ⟨work, witness, [g]⟩ = qmaGateMatrix work g := by
    simp [qmaCircuitMatrix]
  rw [hg, ← Matrix.mulVec_mulVec]

/-- By construction the empty word folds to the identity matrix; Mathlib's
identity action supplies the vector equality. -/
theorem circuit_nil_action (work witness : ℕ) (v : SourceSpinBasis (work + 1) → ℂ) :
    qmaCircuitMatrix ⟨work, witness, []⟩ *ᵥ v = v := by
  simp [qmaCircuitMatrix]

/-- Standard exact CCX word, with each T-dagger expanded into seven T gates.
Gate order selected from Qiskit d6ec0bac4dd354a26cda24794d7ac68123bebdb6,
crates/circuit/src/standard_gate/mod.rs:1316-1331 (Apache-2.0).
The word is proved below against the unchanged Lean matrices. -/
def qmaToffoliGates (a b c : ℕ) : List QMAGate :=
  [.hadamard c, .controlledNot b c] ++ List.replicate 7 (.phaseT c) ++
  [.controlledNot a c, .phaseT c, .controlledNot b c] ++
  List.replicate 7 (.phaseT c) ++
  [.controlledNot a c, .phaseT b, .phaseT c, .hadamard c,
    .controlledNot a b, .phaseT a] ++ List.replicate 7 (.phaseT b) ++ [.controlledNot a b]

/-- The explicit gate word has 33 letters by construction. -/
theorem toffoliGates_length (a b c : ℕ) : (qmaToffoliGates a b c).length = 33 := by
  simp [qmaToffoliGates]

def qmaToffoliBits (b : SourceSpinBasis 3) : SourceSpinBasis 3 :=
  ![b 0, b 1, if b 0 = 1 ∧ b 1 = 1 then Equiv.swap (0 : Fin 2) 1 (b 2) else b 2]

theorem update_three_vec (b : SourceSpinBasis 3) (i : Fin 3) (v : Fin 2) :
    Function.update b i v =
      ![if 0 = i then v else b 0, if 1 = i then v else b 1, if 2 = i then v else b 2] := by
  funext j
  fin_cases j <;> simp [Function.update_apply]

theorem controlledNot_three_vec (b : SourceSpinBasis 3) (control target : Fin 3) :
    qmaControlledNot 2 control target b =
      ![if 0 = target ∧ b control = 1 then Equiv.swap (0 : Fin 2) 1 (b 0) else b 0,
        if 1 = target ∧ b control = 1 then Equiv.swap (0 : Fin 2) 1 (b 1) else b 1,
        if 2 = target ∧ b control = 1 then Equiv.swap (0 : Fin 2) 1 (b 2) else b 2] := by
  funext j
  fin_cases j <;> rfl

theorem bellScale_pow_even (k : ℕ) : bellScale ^ (2 * k) = (1 / 2 : ℂ) ^ k := by
  rw [pow_mul, bellScale_sq]

set_option maxRecDepth 4096 in
set_option maxHeartbeats 1500000 in
theorem toffoli_paintThree_basis {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (hw : Function.Injective w)
    (b : SourceSpinBasis 3) :
    qmaCircuitMatrix ⟨work, 0, qmaToffoliGates (w 0).val (w 1).val (w 2).val⟩ *ᵥ
        qmaBasisVector (qmaPaintThree s w b) =
      qmaBasisVector (qmaPaintThree s w (qmaToffoliBits b)) := by
  classical
  have hb : b = ![b 0, b 1, b 2] := by
    funext i
    fin_cases i <;> rfl
  have hp2 : bellScale ^ 2 = (1 / 2 : ℂ) ^ 1 := bellScale_pow_even 1
  have hp4 : bellScale ^ 4 = (1 / 2 : ℂ) ^ 2 := bellScale_pow_even 2
  have hp6 : bellScale ^ 6 = (1 / 2 : ℂ) ^ 3 := bellScale_pow_even 3
  have hp8 : bellScale ^ 8 = (1 / 2 : ℂ) ^ 4 := bellScale_pow_even 4
  have hp10 : bellScale ^ 10 = (1 / 2 : ℂ) ^ 5 := bellScale_pow_even 5
  have hp12 : bellScale ^ 12 = (1 / 2 : ℂ) ^ 6 := bellScale_pow_even 6
  have hp14 : bellScale ^ 14 = (1 / 2 : ℂ) ^ 7 := bellScale_pow_even 7
  have hp16 : bellScale ^ 16 = (1 / 2 : ℂ) ^ 8 := bellScale_pow_even 8
  have hp18 : bellScale ^ 18 = (1 / 2 : ℂ) ^ 9 := bellScale_pow_even 9
  have hp20 : bellScale ^ 20 = (1 / 2 : ℂ) ^ 10 := bellScale_pow_even 10
  have hp22 : bellScale ^ 22 = (1 / 2 : ℂ) ^ 11 := bellScale_pow_even 11
  have hp24 : bellScale ^ 24 = (1 / 2 : ℂ) ^ 12 := bellScale_pow_even 12
  have hp26 : bellScale ^ 26 = (1 / 2 : ℂ) ^ 13 := bellScale_pow_even 13
  have hp28 : bellScale ^ 28 = (1 / 2 : ℂ) ^ 14 := bellScale_pow_even 14
  rw [hb]
  generalize h0 : b 0 = x0
  generalize h1 : b 1 = x1
  generalize h2 : b 2 = x2
  fin_cases x0 <;> fin_cases x1 <;> fin_cases x2 <;>
    simp [-Matrix.mulVec_mulVec, qmaToffoliGates, circuit_cons_action, circuit_nil_action,
      Matrix.mulVec_smul, Matrix.mulVec_add, Matrix.mulVec_neg, hadamard_paintThree s w hw,
      phaseT_paintThree s w hw, controlledNot_paintThree_basis s w hw,
      update_three_vec, controlledNot_three_vec, qmaToffoliBits,
      smul_add, smul_smul] <;>
    ext t <;> simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul] <;> ring_nf <;>
    norm_num [
      hp2, hp4, hp6, hp8, hp10, hp12, hp14, hp16, hp18, hp20, hp22, hp24, hp26, hp28,
      Complex.I_pow_eq_pow_mod 4,
      Complex.I_pow_eq_pow_mod 5, Complex.I_pow_eq_pow_mod 6, Complex.I_pow_eq_pow_mod 7,
      Complex.I_pow_eq_pow_mod 8, Complex.I_pow_eq_pow_mod 9, Complex.I_pow_eq_pow_mod 10,
      Complex.I_pow_eq_pow_mod 11, Complex.I_pow_eq_pow_mod 12, Complex.I_pow_eq_pow_mod 13,
      Complex.I_pow_eq_pow_mod 14, Complex.I_pow_eq_pow_mod 15, Complex.I_pow_eq_pow_mod 16,
      Complex.I_pow_eq_pow_mod 17, Complex.I_pow_eq_pow_mod 18, Complex.I_pow_eq_pow_mod 19,
      Complex.I_pow_eq_pow_mod 20, Complex.I_pow_eq_pow_mod 21, Complex.I_pow_eq_pow_mod 22,
      Complex.I_pow_eq_pow_mod 23, Complex.I_pow_eq_pow_mod 24, Complex.I_pow_eq_pow_mod 25,
      Complex.I_pow_eq_pow_mod 26, Complex.I_pow_eq_pow_mod 27, Complex.I_pow_eq_pow_mod 28] <;> ring

/-- Painting twice replaces the same three coordinates by construction. -/
theorem paintThree_paintThree {work : ℕ} (s : SourceSpinBasis (work + 1))
    (w : Fin 3 → Fin (work + 1)) (b c : SourceSpinBasis 3) :
    qmaPaintThree (qmaPaintThree s w b) w c = qmaPaintThree s w c := by
  funext j
  simp only [qmaPaintThree]
  split_ifs <;> rfl

theorem toffoliBits_involutive : Function.Involutive qmaToffoliBits := by
  intro b
  funext i
  fin_cases i <;> by_cases h : b 0 = 1 ∧ b 1 = 1 <;> simp [qmaToffoliBits, h]

def qmaToffoliMap (work : ℕ) (w : Fin 3 → Fin (work + 1))
    (s : SourceSpinBasis (work + 1)) : SourceSpinBasis (work + 1) :=
  qmaPaintThree s w (qmaToffoliBits (fun i => s (w i)))

theorem toffoliMap_involutive (work : ℕ) (w : Fin 3 → Fin (work + 1))
    (hw : Function.Injective w) : Function.Involutive (qmaToffoliMap work w) := by
  intro s
  unfold qmaToffoliMap
  simp only [paintThree_at _ w hw, paintThree_paintThree]
  change qmaPaintThree s w (qmaToffoliBits (qmaToffoliBits (fun i => s (w i)))) = s
  rw [toffoliBits_involutive (fun i => s (w i)), paintThree_original]

def qmaToffoliPermutation (work : ℕ) (w : Fin 3 → Fin (work + 1))
    (hw : Function.Injective w) : Equiv.Perm (SourceSpinBasis (work + 1)) where
  toFun := qmaToffoliMap work w
  invFun := qmaToffoliMap work w
  left_inv := toffoliMap_involutive work w hw
  right_inv := toffoliMap_involutive work w hw

theorem toffoli_basis (work witness : ℕ) (w : Fin 3 → Fin (work + 1))
    (hw : Function.Injective w) (s : SourceSpinBasis (work + 1)) :
    qmaCircuitMatrix ⟨work, witness, qmaToffoliGates (w 0).val (w 1).val (w 2).val⟩ *ᵥ
        qmaBasisVector s = qmaBasisVector (qmaToffoliMap work w s) := by
  have h := toffoli_paintThree_basis s w hw (fun i => s (w i))
  simp only [paintThree_original] at h
  convert h using 1 <;> rfl

/-- The actual 33-gate word is the exact Toffoli permutation matrix on arbitrary
distinct wires, with every phase and spectator coordinate preserved. -/
theorem toffoli_implements (work witness : ℕ) (w : Fin 3 → Fin (work + 1))
    (hw : Function.Injective w) :
    QMACircuit.ImplementsPermutation
      ⟨work, witness, qmaToffoliGates (w 0).val (w 1).val (w 2).val⟩
      (qmaToffoliPermutation work w hw) := by
  classical
  unfold QMACircuit.ImplementsPermutation
  apply Matrix.ext_of_mulVec_single
  intro s
  change _ *ᵥ qmaBasisVector s = _
  rw [toffoli_basis work witness w hw]
  funext t
  simp [qmaBasisVector, Pi.single_apply, qmaToffoliPermutation, Matrix.mulVec, dotProduct]
  rfl

theorem toffoli_wellFormed (work witness : ℕ) (hwitness : witness ≤ work)
    (w : Fin 3 → Fin (work + 1)) (hw : Function.Injective w) :
    (⟨work, witness, qmaToffoliGates (w 0).val (w 1).val (w 2).val⟩ :
      QMACircuit).WellFormed := by
  have h01 : (w 0).val ≠ (w 1).val := fun h => hw.ne (by decide) (Fin.ext h)
  have h02 : (w 0).val ≠ (w 2).val := fun h => hw.ne (by decide) (Fin.ext h)
  have h12 : (w 1).val ≠ (w 2).val := fun h => hw.ne (by decide) (Fin.ext h)
  have h0 := Nat.le_of_lt_succ (w 0).isLt
  have h1 := Nat.le_of_lt_succ (w 1).isLt
  have h2 := Nat.le_of_lt_succ (w 2).isLt
  simp [QMACircuit.WellFormed, QMAGate.WellFormed, qmaToffoliGates,
    hwitness, h01, h02, h12, h0, h1, h2]

#check toffoli_implements
#check toffoli_wellFormed
example : QMACircuit.ImplementsPermutation ⟨2, 2, qmaToffoliGates 0 1 2⟩
    (qmaToffoliPermutation 2 id Function.injective_id) :=
  toffoli_implements 2 2 id Function.injective_id
/-- By construction this truth table flips 110 to 111; the kernel evaluates
the finite computation. The full circuit equality is a separate theorem above. -/
example : qmaToffoliBits ![1, 1, 0] = ![1, 1, 1] := by decide
/-- By construction a zero control preserves 101; the kernel evaluates this
finite truth-table example. -/
example : qmaToffoliBits ![1, 0, 1] = ![1, 0, 1] := by decide
#check hadamard_paintThree
#check phaseT_paintThree
#check controlledNot_paintThree_basis
assert_pure_kernel paintThree_at
assert_pure_kernel paintThree_original
assert_pure_kernel paintThree_injective
assert_pure_kernel paintThree_update
assert_pure_kernel controlledNot_paintThree
assert_pure_kernel hadamard_paintThree
assert_pure_kernel phaseT_paintThree
assert_pure_kernel controlledNot_paintThree_basis
assert_pure_kernel circuit_cons_action
assert_pure_kernel toffoli_paintThree_basis
assert_pure_kernel toffoliMap_involutive
assert_pure_kernel toffoli_implements
assert_pure_kernel toffoli_wellFormed
end
end PhysProof.Complexity.Quantum
