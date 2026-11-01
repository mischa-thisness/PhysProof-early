import QuantumInfo.Finite.Entanglement
import PhysProof.Util.AssertPureKernel
import Mathlib.Data.ZMod.Basic

/-!
# An actual four-qutrit perfect tensor

The normalized state has amplitude one third on the nine words
(i,j,i+j,i+2j) over ZMod3 and zero elsewhere. Three balanced cuts and both
sides of each cut cover all six two-site marginals. No network contraction,
HaPPY tiling or original opaque tensor-network proposition is asserted here.
-/

noncomputable section
open BigOperators ComplexConjugate
open Braket
namespace PhysProof.FourQutritPerfectTensor

abbrev Qutrit := ZMod 3
abbrev Pair := Qutrit × Qutrit
abbrev Quad := Pair × Pair

/-- The four-site code read as AB to CD. -/
def abCD : Pair ≃ Pair := Equiv.ofBijective
  (fun x => (x.1 + x.2, x.1 + 2 * x.2)) (by decide)

/-- The same code read as AC to BD. -/
def acBD : Pair ≃ Pair := Equiv.ofBijective
  (fun x => (x.2 - x.1, 2 * x.2 - x.1)) (by decide)

/-- The same code read as AD to BC. -/
def adBC : Pair ≃ Pair := Equiv.ofBijective
  (fun x => (2 * (x.2 - x.1), 2 * x.2 - x.1)) (by decide)

def crossCut : Quad ≃ Quad where
  toFun x := ((x.1.1, x.2.1), (x.1.2, x.2.2))
  invFun x := ((x.1.1, x.2.1), (x.1.2, x.2.2))
  left_inv _ := rfl
  right_inv _ := rfl

def lastCut : Quad ≃ Quad where
  toFun x := ((x.1.1, x.2.1), (x.2.2, x.1.2))
  invFun x := ((x.1.1, x.2.2), (x.1.2, x.2.1))
  left_inv _ := rfl
  right_inv _ := rfl

/-- The cuts AB|CD, AC|BD and AD|BC, in that order. -/
def cut (p : Fin 3) : Quad ≃ Quad := ![Equiv.refl _, crossCut, lastCut] p

def pairMap (p : Fin 3) : Pair ≃ Pair := ![abCD, acBD, adBC] p

/-- Finite field calculation earning the support in every balanced cut. -/
theorem cut_support (p : Fin 3) (x : Quad) :
    abCD (cut p x).1 = (cut p x).2 ↔ pairMap p x.1 = x.2 := by
  revert p x
  decide

/-- A normalized permutation maximally entangled ket on a nine by nine system. -/
def permutationKet (e : Pair ≃ Pair) : Ket Quad where
  vec x := if e x.1 = x.2 then (1 / 3 : ℂ) else 0
  normalized' := by
    norm_num [Fintype.sum_prod_type, apply_ite]

@[simp]
theorem permutationKet_apply (e : Pair ≃ Pair) (x : Quad) :
    permutationKet e x = if e x.1 = x.2 then (1 / 3 : ℂ) else 0 := rfl

/-- The actual four-qutrit pure density operator. -/
def state : MState Quad := MState.pure (permutationKet abCD)

theorem state_amplitude (a b c d : Qutrit) :
    permutationKet abCD ((a, b), (c, d)) =
      if c = a + b ∧ d = a + 2 * b then (1 / 3 : ℂ) else 0 := by
  simp [abCD, Prod.ext_iff, eq_comm]

theorem cut_state (p : Fin 3) :
    state.relabel (cut p) = MState.pure (permutationKet (pairMap p)) := by
  apply MState.ext_m
  ext i j
  simp only [MState.relabel_m, Matrix.submatrix_apply, state, MState.pure_apply,
    permutationKet_apply, cut_support]

/-- Entries of the actual maximally mixed density matrix. -/
theorem uniform_matrix {d : Type*} [Fintype d] [DecidableEq d] [Nonempty d]
    (i j : d) : (MState.uniform : MState d).m i j =
      if i = j then (1 / Fintype.card d : ℂ) else 0 := by
  change (Matrix.diagonal (fun _ : d =>
    ((1 / (Finset.univ.card (α := d)) : ℝ) : ℂ))) i j = _
  simp [Matrix.diagonal_apply]

/-- Every permutation ket has its left subsystem maximally mixed. -/
theorem permutation_traceRight (e : Pair ≃ Pair) :
    (MState.pure (permutationKet e)).traceRight = MState.uniform := by
  apply MState.ext_m
  ext i j
  rw [uniform_matrix]
  change (∑ k : Pair, (if e i = k then (1 / 3 : ℂ) else 0) *
      conj (if e j = k then (1 / 3 : ℂ) else 0)) = _
  simp only [ite_mul, zero_mul, Finset.sum_ite_eq, Finset.mem_univ, ↓reduceIte]
  by_cases hij : i = j
  · subst j
    norm_num [map_ofNat]
  · have hne : e j ≠ e i := fun h => hij (e.injective h).symm
    simp [hne, hij]

/-- Every permutation ket has its right subsystem maximally mixed. -/
theorem permutation_traceLeft (e : Pair ≃ Pair) :
    (MState.pure (permutationKet e)).traceLeft = MState.uniform := by
  apply MState.ext_m
  ext i j
  rw [uniform_matrix]
  change (∑ k : Pair, (if e k = i then (1 / 3 : ℂ) else 0) *
      conj (if e k = j then (1 / 3 : ℂ) else 0)) = _
  rw [← e.symm.sum_comp]
  simp only [Equiv.apply_symm_apply, ite_mul, zero_mul, Finset.sum_ite_eq',
    Finset.mem_univ, ↓reduceIte]
  by_cases hij : i = j
  · subst j
    norm_num [map_ofNat]
  · simp [hij]

theorem all_balanced_marginals (p : Fin 3) :
    (state.relabel (cut p)).traceRight = MState.uniform ∧
      (state.relabel (cut p)).traceLeft = MState.uniform := by
  rw [cut_state]
  exact ⟨permutation_traceRight _, permutation_traceLeft _⟩

/-- Both one-site marginals of an actual uniform qutrit pair are uniform. -/
theorem uniform_pair_marginals :
    (MState.uniform : MState Pair).traceRight = MState.uniform ∧
      (MState.uniform : MState Pair).traceLeft = MState.uniform := by
  constructor <;> apply MState.ext_m <;> ext i j
  · change (∑ k : Qutrit, (MState.uniform : MState Pair).m (i, k) (j, k)) = _
    simp [uniform_matrix, Fintype.card_prod]
    split_ifs <;> norm_num
  · change (∑ k : Qutrit, (MState.uniform : MState Pair).m (k, i) (k, j)) = _
    simp [uniform_matrix, Fintype.card_prod]
    split_ifs <;> norm_num

/-- All four actual one-site marginals, using the AB|CD grouping. -/
theorem all_single_marginals :
    state.traceRight.traceRight = MState.uniform ∧
    state.traceRight.traceLeft = MState.uniform ∧
    state.traceLeft.traceRight = MState.uniform ∧
    state.traceLeft.traceLeft = MState.uniform := by
  have h := all_balanced_marginals 0
  simp only [cut, Matrix.cons_val_zero, MState.relabel_refl] at h
  rw [h.1, h.2]
  exact ⟨uniform_pair_marginals.1, uniform_pair_marginals.2, uniform_pair_marginals⟩

/-- Actual von Neumann entropy of the uniform finite-dimensional density operator. -/
theorem uniform_entropy {d : Type*} [Fintype d] [DecidableEq d] [Nonempty d] :
    Sᵥₙ (MState.uniform : MState d) = Real.log (Fintype.card d) := by
  rw [MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform, Finset.card_univ]

theorem balanced_entropies (p : Fin 3) :
    Sᵥₙ (state.relabel (cut p)).traceRight = 2 * Real.log 3 ∧
    Sᵥₙ (state.relabel (cut p)).traceLeft = 2 * Real.log 3 := by
  rw [(all_balanced_marginals p).1, (all_balanced_marginals p).2, uniform_entropy]
  norm_num
  rw [show (9 : ℝ) = 3 ^ 2 by norm_num, Real.log_pow]
  norm_num

theorem single_entropies :
    Sᵥₙ state.traceRight.traceRight = Real.log 3 ∧
    Sᵥₙ state.traceRight.traceLeft = Real.log 3 ∧
    Sᵥₙ state.traceLeft.traceRight = Real.log 3 ∧
    Sᵥₙ state.traceLeft.traceLeft = Real.log 3 := by
  rcases all_single_marginals with ⟨hA, hB, hC, hD⟩
  rw [hA, hB, hC, hD, uniform_entropy]
  norm_num

theorem global_entropy : Sᵥₙ state = 0 := Sᵥₙ_of_pure_zero _

/-- Flatten the actual amplitude tensor and rescale by the Schmidt factor three. -/
def scaledFlattening (p : Fin 3) : Matrix Pair Pair ℂ :=
  fun i j => 3 * permutationKet abCD (cut p (i, j))

theorem scaledFlattening_entry (p : Fin 3) (i j : Pair) :
    scaledFlattening p i j = if pairMap p i = j then 1 else 0 := by
  simp only [scaledFlattening, permutationKet_apply, cut_support]
  split_ifs <;> norm_num

/-- All three actual balanced flattenings become unitary with the same factor three. -/
theorem scaledFlattening_unitary (p : Fin 3) :
    scaledFlattening p ∈ Matrix.unitaryGroup Pair ℂ := by
  rw [Matrix.mem_unitaryGroup_iff]
  ext i j
  simp only [Matrix.mul_apply, Matrix.star_apply, scaledFlattening_entry,
    ite_mul, zero_mul, Finset.sum_ite_eq, Finset.mem_univ, ↓reduceIte]
  by_cases hij : i = j
  · subst j
    simp
  · have hne : pairMap p j ≠ pairMap p i := fun h => hij ((pairMap p).injective h).symm
    simp [hne, hij]

/-- A normalized pure product state provides a nonperfect control. -/
def productState : MState Quad :=
  MState.pure ((Ket.basis (0, 0) : Ket Pair).prod (Ket.basis (0, 0)))

theorem product_marginal : productState.traceRight = MState.pure (Ket.basis (0, 0)) := by
  rw [productState, MState.pure_prod_pure, MState.traceRight_prod_eq]

theorem product_not_uniform : productState.traceRight ≠ MState.uniform := by
  intro h
  have he := congrArg (fun ρ : MState Pair => ρ.m (0, 0) (0, 0)) h
  simp only [product_marginal] at he
  change (MState.pure (Ket.basis (0, 0)) : MState Pair).m (0, 0) (0, 0) =
    (MState.uniform : MState Pair).m (0, 0) (0, 0) at he
  rw [MState.pure_apply, uniform_matrix] at he
  norm_num [Ket.basis, Ket.apply] at he

theorem product_entropy_control : Sᵥₙ productState.traceRight = 0 ∧ 0 < 2 * Real.log 3 := by
  rw [product_marginal, Sᵥₙ_of_pure_zero]
  exact ⟨rfl, mul_pos (by norm_num) (Real.log_pos (by norm_num))⟩

theorem support_control :
    permutationKet abCD ((0, 0), (0, 0)) = (1 / 3 : ℂ) ∧
    permutationKet abCD ((0, 0), (0, 1)) = 0 := by
  norm_num [abCD]

#check state
#check all_balanced_marginals
example : (state.relabel (cut 1)).traceRight = MState.uniform := (all_balanced_marginals 1).1
example : Sᵥₙ state.traceRight.traceRight = Real.log 3 := single_entropies.1
assert_pure_kernel Qutrit
assert_pure_kernel Pair
assert_pure_kernel Quad
assert_pure_kernel abCD
assert_pure_kernel acBD
assert_pure_kernel adBC
assert_pure_kernel crossCut
assert_pure_kernel lastCut
assert_pure_kernel cut
assert_pure_kernel pairMap
assert_pure_kernel cut_support
assert_pure_kernel permutationKet
assert_pure_kernel permutationKet_apply
assert_pure_kernel state
assert_pure_kernel state_amplitude
assert_pure_kernel cut_state
assert_pure_kernel uniform_matrix
assert_pure_kernel permutation_traceRight
assert_pure_kernel permutation_traceLeft
assert_pure_kernel all_balanced_marginals
assert_pure_kernel uniform_pair_marginals
assert_pure_kernel all_single_marginals
assert_pure_kernel uniform_entropy
assert_pure_kernel balanced_entropies
assert_pure_kernel single_entropies
assert_pure_kernel global_entropy
assert_pure_kernel scaledFlattening
assert_pure_kernel scaledFlattening_entry
assert_pure_kernel scaledFlattening_unitary
assert_pure_kernel productState
assert_pure_kernel product_marginal
assert_pure_kernel product_not_uniform
assert_pure_kernel product_entropy_control
assert_pure_kernel support_control
#print axioms all_balanced_marginals
#print axioms balanced_entropies
#print axioms all_single_marginals
#print axioms single_entropies
#print axioms global_entropy
#print axioms scaledFlattening_unitary
#print axioms product_not_uniform
#print axioms product_entropy_control
#print axioms support_control
end PhysProof.FourQutritPerfectTensor
