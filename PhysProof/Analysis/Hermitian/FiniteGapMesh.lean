/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Analysis.Hermitian.ComplexJacobiCount
import PhysProof.Analysis.Hermitian.TensorDifference
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic

/-!
# A finite mesh for the lowest Hermitian spectral gap

The analytic layer of a finite spectral decision procedure: a rational mesh
with explicit denominator contains a guarded Jacobi threshold between the two
lowest eigenvalues whenever they differ. The polynomial argument excludes all
bad leading-minor thresholds simultaneously. No root-finding oracle is used.
-/

open Matrix Finset
open scoped Polynomial

namespace PhysProof.FiniteGapMesh

/-- More consecutive mesh points than a polynomial's degree cannot all be roots.
The strict width bound places every chosen point inside the specified interval. -/
theorem exists_grid_point_avoiding_polynomial (p : ℂ[X]) (hp : p ≠ 0)
    (D q : ℕ) (hdegree : p.natDegree ≤ D) (hq : 0 < q)
    (a b : ℝ) (hwidth : (D + 2 : ℝ) < (q : ℝ) * (b - a)) :
    ∃ m : ℤ, a < (m : ℝ) / q ∧ (m : ℝ) / q < b ∧
      p.eval (((m : ℝ) / q : ℝ) : ℂ) ≠ 0 := by
  classical
  have hq' : (0 : ℝ) < q := by exact_mod_cast hq
  let m : Fin (D + 1) → ℤ := fun j => ⌊(q : ℝ) * a⌋ + 1 + j.val
  let t : Fin (D + 1) → ℝ := fun j => (m j : ℝ) / q
  have hlow (j : Fin (D + 1)) : a < t j := by
    apply (lt_div_iff₀ hq').mpr
    have hf := Int.lt_floor_add_one ((q : ℝ) * a)
    dsimp [t, m]
    push_cast
    have hj : (0 : ℝ) ≤ j.val := Nat.cast_nonneg _
    nlinarith
  have hhigh (j : Fin (D + 1)) : t j < b := by
    apply (div_lt_iff₀ hq').mpr
    have hf := Int.floor_le ((q : ℝ) * a)
    have hj : (j.val : ℝ) ≤ D := by exact_mod_cast (show j.val ≤ D by omega)
    dsimp [t, m]
    push_cast
    nlinarith
  have hinj : Function.Injective (fun j : Fin (D + 1) => (t j : ℂ)) := by
    intro i j hij
    have hreal : t i = t j := Complex.ofReal_injective hij
    have hm : (m i : ℝ) = m j := (div_left_inj' hq'.ne').mp hreal
    have hm' : m i = m j := by exact_mod_cast hm
    apply Fin.ext
    dsimp [m] at hm'
    omega
  by_contra! hn
  apply hp
  apply Polynomial.eq_zero_of_natDegree_lt_card_of_eval_eq_zero p hinj
  · intro j
    exact hn (m j) (hlow j) (hhigh j)
  · simpa using Nat.lt_succ_of_le hdegree

/-- The product includes every leading block, including the harmless empty block. -/
noncomputable def badPolynomial {n : ℕ} (A : Matrix (Fin n) (Fin n) ℂ) : ℂ[X] :=
  ∏ k : Fin (n + 1), (ComplexJacobiCount.lead A k (by omega)).charpoly

/-- All leading characteristic polynomials are monic, so their product is nonzero. -/
theorem badPolynomial_monic {n : ℕ} (A : Matrix (Fin n) (Fin n) ℂ) :
    (badPolynomial A).Monic := by
  exact Polynomial.monic_prod_of_monic _ _ (fun k _ => Matrix.charpoly_monic _)

/-- A coarse degree bound avoids any division in the eventual mesh parameters. -/
theorem badPolynomial_degree_le {n : ℕ} (A : Matrix (Fin n) (Fin n) ℂ) :
    (badPolynomial A).natDegree ≤ n * (n + 1) := by
  calc
    (badPolynomial A).natDegree ≤
        ∑ k : Fin (n + 1), (ComplexJacobiCount.lead A k (by omega)).charpoly.natDegree :=
      Polynomial.natDegree_prod_le _ _
    _ ≤ ∑ _ : Fin (n + 1), n := by
      apply Finset.sum_le_sum
      intro k _
      rw [Matrix.charpoly_natDegree_eq_dim]
      simpa using (show k.val ≤ n by omega)
    _ = n * (n + 1) := by simp [Nat.mul_comm]

/-- Avoiding the product's roots makes every shifted leading determinant nonzero. -/
theorem minors_ne_zero_of_badPolynomial_ne_zero {n : ℕ}
    {A : Matrix (Fin n) (Fin n) ℂ} (hA : A.IsHermitian) (t : ℝ)
    (ht : (badPolynomial A).eval (t : ℂ) ≠ 0) :
    ∀ k : Fin (n + 1), ComplexJacobiCount.minor A t k ≠ 0 := by
  intro k hk
  apply ht
  rw [badPolynomial, Polynomial.eval_prod]
  apply Finset.prod_eq_zero (Finset.mem_univ k)
  exact (ComplexJacobiCount.minor_eq_zero_iff_isRoot_charpoly hA t k).mp hk

/-- For a descending list, a threshold strictly between its bottom two entries
counts the lowest entry exactly once. -/
theorem count_eq_one_of_between {n : ℕ} (hn : 2 ≤ n) (f : Fin n → ℝ)
    (hf : Antitone f) (t : ℝ)
    (hlo : f ⟨n - 1, by omega⟩ < t) (hnext : t < f ⟨n - 2, by omega⟩) :
    (univ.filter (fun i => f i < t)).card = 1 := by
  classical
  have heq : univ.filter (fun i => f i < t) = {⟨n - 1, by omega⟩} := by
    ext i
    simp only [mem_filter, mem_univ, true_and, mem_singleton]
    constructor
    · intro hi
      by_contra hne
      have hi' : i.val ≤ n - 2 := by
        have : i.val ≠ n - 1 := fun h => hne (Fin.ext h)
        omega
      have hle := hf (show i ≤ ⟨n - 2, by omega⟩ from hi')
      linarith
    · rintro rfl
      exact hlo
  rw [heq, card_singleton]

/-- A count of one forces a strict gap at the bottom, including multiplicities. -/
theorem bottom_gap_of_count_eq_one {n : ℕ} (hn : 2 ≤ n) (f : Fin n → ℝ)
    (hf : Antitone f) (t : ℝ)
    (hc : (univ.filter (fun i => f i < t)).card = 1) :
    f ⟨n - 1, by omega⟩ < f ⟨n - 2, by omega⟩ := by
  classical
  obtain ⟨j, hj⟩ := Finset.card_eq_one.mp hc
  have hjmem : j ∈ univ.filter (fun i => f i < t) := by rw [hj]; simp
  have hjlt := (mem_filter.mp hjmem).2
  have hlo : f ⟨n - 1, by omega⟩ < t :=
    lt_of_le_of_lt (hf (show j ≤ ⟨n - 1, by omega⟩ from by change j.val ≤ n - 1; omega)) hjlt
  have hbottom : (⟨n - 1, by omega⟩ : Fin n) = j := by
    simpa [hj] using (show (⟨n - 1, by omega⟩ : Fin n) ∈
      univ.filter (fun i => f i < t) from mem_filter.mpr ⟨mem_univ _, hlo⟩)
  have hnot : ¬ f ⟨n - 2, by omega⟩ < t := by
    intro hnext
    have hnextj : (⟨n - 2, by omega⟩ : Fin n) = j := by
      simpa [hj] using (show (⟨n - 2, by omega⟩ : Fin n) ∈
        univ.filter (fun i => f i < t) from mem_filter.mpr ⟨mem_univ _, hnext⟩)
    have heq := congrArg Fin.val (hbottom.trans hnextj.symm)
    change n - 1 = n - 2 at heq
    omega
  exact lt_of_lt_of_le hlo (not_lt.mp hnot)

/-- Mesh denominator, expressed using natural arithmetic only. -/
def meshDenominator (n B : ℕ) : ℕ :=
  (n * (n + 1) + 2) * (Hermitian.spectralDifferenceCoeffBound n B + 1)

/-- Integer numerator radius for the bounded search. -/
def meshRadius (n B : ℕ) : ℕ := meshDenominator n B * (n * B + 1)

/-- A mesh point represented by an integer numerator and positive denominator. -/
def meshPoint (n B k : ℕ) : ℚ :=
  ((k : ℤ) - (meshRadius n B : ℤ) : ℚ) / (meshDenominator n B : ℚ)

#check meshDenominator
#check meshRadius
#check meshPoint

theorem meshDenominator_pos (n B : ℕ) : 0 < meshDenominator n B := by
  unfold meshDenominator
  positivity

/-- The ordered eigenvalues on the matrix's literal `Fin n` index. -/
noncomputable def orderedEigenvalues {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (i : Fin n) : ℝ :=
  hA.eigenvalues₀ ⟨i.val, by simp [i.isLt]⟩

theorem orderedEigenvalues_antitone {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) : Antitone (orderedEigenvalues hA) := by
  intro i j hij
  exact hA.eigenvalues₀_antitone hij

theorem orderedEigenvalues_bound {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (B : ℕ) (hB : ∀ i j, ‖A i j‖ ≤ B) (i : Fin n) :
    |orderedEigenvalues hA i| ≤ (n : ℝ) * B := by
  have hr : A.charpoly.IsRoot (orderedEigenvalues hA i : ℂ) := by
    apply (Polynomial.mem_roots (Matrix.charpoly_monic A).ne_zero).mp
    rw [hA.roots_charpoly_eq_eigenvalues₀]
    apply Multiset.mem_map.mpr
    exact ⟨⟨i.val, by simp [i.isLt]⟩, by simp, rfl⟩
  simpa using Hermitian.charpoly_root_norm_le_card_mul hr hB

/-- The integer mesh witness lies in an explicitly bounded natural-index search. -/
theorem exists_bounded_grid_point (p : ℂ[X]) (hp : p ≠ 0)
    (D q R : ℕ) (hdegree : p.natDegree ≤ D) (hq : 0 < q)
    (a b : ℝ) (ha : -(R : ℝ) ≤ a) (hb : b ≤ R)
    (hwidth : (D + 2 : ℝ) < (q : ℝ) * (b - a)) :
    ∃ k : ℕ, k < 2 * (q * R) + 1 ∧
      a < ((k : ℝ) - (q * R : ℕ)) / q ∧
      ((k : ℝ) - (q * R : ℕ)) / q < b ∧
      p.eval ((((k : ℝ) - (q * R : ℕ)) / q : ℝ) : ℂ) ≠ 0 := by
  obtain ⟨m, hmlo, hmhi, hmp⟩ :=
    exists_grid_point_avoiding_polynomial p hp D q hdegree hq a b hwidth
  have hq' : (0 : ℝ) < q := by exact_mod_cast hq
  have hmlo' := (lt_div_iff₀ hq').mp (lt_of_le_of_lt ha hmlo)
  have hmhi' := (div_lt_iff₀ hq').mp (lt_of_lt_of_le hmhi hb)
  have hml : -(q * R : ℤ) ≤ m := by
    have hh : -((q : ℝ) * R) ≤ m := by nlinarith
    exact_mod_cast hh
  have hmu : m ≤ (q * R : ℤ) := by
    have hh : (m : ℝ) ≤ (q : ℝ) * R := by nlinarith
    exact_mod_cast hh
  let k := (m + (q * R : ℕ)).toNat
  have hk : (k : ℤ) = m + (q * R : ℕ) :=
    Int.toNat_of_nonneg (by push_cast; omega)
  have hkbound : k < 2 * (q * R) + 1 := by
    have hmu' : m ≤ ((q * R : ℕ) : ℤ) := by simpa using hmu
    omega
  have hkre : (k : ℝ) - (q * R : ℕ) = m := by
    have hh := congrArg (fun z : ℤ => (z : ℝ)) hk
    push_cast at hh ⊢
    linarith
  refine ⟨k, hkbound, ?_, ?_, ?_⟩
  · simpa only [hkre] using hmlo
  · simpa only [hkre] using hmhi
  · simpa only [hkre] using hmp

/-- The Jacobi count agrees with the literal-dimension ordered sequence. -/
theorem count_eq_card_ordered_lt {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ)
    (hminors : ∀ j : Fin (n + 1), j.val ≠ 0 → ComplexJacobiCount.minor A t j ≠ 0) :
    ComplexJacobiCount.prefixChanges (ComplexJacobiCount.minor A t) n le_rfl =
      (univ.filter (fun i => orderedEigenvalues hA i < t)).card := by
  classical
  rw [ComplexJacobiCount.count_eq_card_eigenvalues₀_lt hA t hminors]
  let e := (Fin.castOrderIso (Fintype.card_fin n).symm).toEquiv
  have h := (Equiv.sum_comp e (fun i => if hA.eigenvalues₀ i < t then (1 : ℕ) else 0)).symm
  simp only [Finset.sum_boole, Nat.cast_id] at h
  convert h using 1
  rfl

/-- Coercing a mesh point exposes its integer numerator and positive denominator. -/
@[simp] theorem meshPoint_cast (n B k : ℕ) :
    (meshPoint n B k : ℝ) =
      ((k : ℝ) - (meshRadius n B : ℝ)) / (meshDenominator n B : ℝ) := by
  simp [meshPoint]

/-- An actual gap contains a guarded mesh point with Jacobi count exactly one. -/
theorem exists_good_mesh_of_bottom_gap {n : ℕ} (hn : 2 ≤ n)
    (A : Matrix (Fin n) (Fin n) GaussianInt)
    (hA : (A.map GaussianInt.toComplex).IsHermitian) (B : ℕ)
    (hB : ∀ i j, ‖GaussianInt.toComplex (A i j)‖ ≤ B)
    (hgap : orderedEigenvalues hA ⟨n - 1, by omega⟩ <
      orderedEigenvalues hA ⟨n - 2, by omega⟩) :
    ∃ k : ℕ, k < 2 * meshRadius n B + 1 ∧
      (∀ j : Fin (n + 1), j.val ≠ 0 →
        ComplexJacobiCount.minor (A.map GaussianInt.toComplex) (meshPoint n B k) j ≠ 0) ∧
      ComplexJacobiCount.prefixChanges
        (ComplexJacobiCount.minor (A.map GaussianInt.toComplex) (meshPoint n B k))
        n le_rfl = 1 := by
  classical
  let a := orderedEigenvalues hA ⟨n - 1, by omega⟩
  let b := orderedEigenvalues hA ⟨n - 2, by omega⟩
  have hab : a < b := hgap
  have hsep : 1 / ((Hermitian.spectralDifferenceCoeffBound n B : ℝ) + 1) < b - a := by
    have hh := Hermitian.eigenvalues₀_separation A hA B hB
      ⟨n - 2, by simpa using (show n - 2 < n by omega)⟩
      ⟨n - 1, by simpa using (show n - 1 < n by omega)⟩ (ne_of_gt hab)
    change 1 / ((Hermitian.spectralDifferenceCoeffBound (Fintype.card (Fin n)) B : ℝ) + 1) <
      |b - a| at hh
    simpa only [Fintype.card_fin, abs_of_pos (sub_pos.mpr hab)] using hh
  have hwidth : (n * (n + 1) + 2 : ℝ) < (meshDenominator n B : ℝ) * (b - a) := by
    have hM : 0 < (Hermitian.spectralDifferenceCoeffBound n B : ℝ) + 1 := by positivity
    have hs := (div_lt_iff₀ hM).mp hsep
    have hD : (0 : ℝ) < n * (n + 1) + 2 := by positivity
    have hh := mul_lt_mul_of_pos_left hs hD
    dsimp [meshDenominator]
    push_cast
    nlinarith
  have ha : -((n * B + 1 : ℕ) : ℝ) ≤ a := by
    have hh := (abs_le.mp (orderedEigenvalues_bound hA B hB ⟨n - 1, by omega⟩)).1
    dsimp [a]
    push_cast
    linarith
  have hb : b ≤ ((n * B + 1 : ℕ) : ℝ) := by
    have hh := (abs_le.mp (orderedEigenvalues_bound hA B hB ⟨n - 2, by omega⟩)).2
    dsimp [b]
    push_cast
    linarith
  obtain ⟨k, hk, hlo, hhi, hp⟩ := exists_bounded_grid_point
    (badPolynomial (A.map GaussianInt.toComplex))
    (badPolynomial_monic _).ne_zero (n * (n + 1)) (meshDenominator n B) (n * B + 1)
    (badPolynomial_degree_le _) (meshDenominator_pos n B) a b ha hb
    (by simpa only [Nat.cast_mul, Nat.cast_add, Nat.cast_one] using hwidth)
  have heq : ((k : ℝ) - (meshDenominator n B * (n * B + 1) : ℕ)) /
      (meshDenominator n B : ℝ) = (meshPoint n B k : ℝ) := by
    rw [meshPoint_cast, meshRadius]
  rw [heq] at hlo hhi hp
  have hg := minors_ne_zero_of_badPolynomial_ne_zero hA _ hp
  refine ⟨k, hk, fun j _ => hg j, ?_⟩
  rw [count_eq_card_ordered_lt hA _ (fun j _ => hg j)]
  exact count_eq_one_of_between hn (orderedEigenvalues hA)
    (orderedEigenvalues_antitone hA) _ hlo hhi

/-- Exact finite-mesh characterization of a simple lowest eigenvalue.
The dimension guard is essential because the original finite-volume gap is zero
in dimension less than two. No condition on input interaction Hermiticity replaces
Hermiticity of the assembled matrix here. -/
theorem bottom_gap_iff_exists_good_mesh {n : ℕ} (hn : 2 ≤ n)
    (A : Matrix (Fin n) (Fin n) GaussianInt)
    (hA : (A.map GaussianInt.toComplex).IsHermitian) (B : ℕ)
    (hB : ∀ i j, ‖GaussianInt.toComplex (A i j)‖ ≤ B) :
    (orderedEigenvalues hA ⟨n - 1, by omega⟩ <
      orderedEigenvalues hA ⟨n - 2, by omega⟩) ↔
    ∃ k : ℕ, k < 2 * meshRadius n B + 1 ∧
      (∀ j : Fin (n + 1), j.val ≠ 0 →
        ComplexJacobiCount.minor (A.map GaussianInt.toComplex) (meshPoint n B k) j ≠ 0) ∧
      ComplexJacobiCount.prefixChanges
        (ComplexJacobiCount.minor (A.map GaussianInt.toComplex) (meshPoint n B k))
        n le_rfl = 1 := by
  constructor
  · exact exists_good_mesh_of_bottom_gap hn A hA B hB
  · rintro ⟨k, _, hg, hc⟩
    rw [count_eq_card_ordered_lt hA _ hg] at hc
    exact bottom_gap_of_count_eq_one hn (orderedEigenvalues hA)
      (orderedEigenvalues_antitone hA) _ hc

/-- A concrete Gaussian-integer Hermitian matrix with genuinely imaginary coupling. -/
def gaussianCoupling : Matrix (Fin 2) (Fin 2) GaussianInt :=
  !![0, ⟨0, 1⟩; ⟨0, -1⟩, 0]

theorem gaussianCoupling_map : gaussianCoupling.map GaussianInt.toComplex =
    ComplexJacobiCount.imaginaryCoupling := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [gaussianCoupling, ComplexJacobiCount.imaginaryCoupling, Matrix.map_apply,
      GaussianInt.toComplex_def]

theorem gaussianCoupling_isHermitian :
    (gaussianCoupling.map GaussianInt.toComplex).IsHermitian := by
  rw [gaussianCoupling_map]
  exact ComplexJacobiCount.imaginaryCoupling_isHermitian

/-- The explicit finite search contains the familiar threshold one-half. -/
theorem explicit_mesh_point_control : meshPoint 2 1 183736 = 1 / 2 := by
  norm_num [meshPoint, meshRadius, meshDenominator, Hermitian.spectralDifferenceCoeffBound]

/-- Completeness is instantiated on an actual Gaussian matrix with a simple ground state. -/
theorem gaussianCoupling_good_mesh_control :
    ∃ k : ℕ, k < 2 * meshRadius 2 1 + 1 ∧
      (∀ j : Fin 3, j.val ≠ 0 →
        ComplexJacobiCount.minor (gaussianCoupling.map GaussianInt.toComplex)
          (meshPoint 2 1 k) j ≠ 0) ∧
      ComplexJacobiCount.prefixChanges
        (ComplexJacobiCount.minor (gaussianCoupling.map GaussianInt.toComplex)
          (meshPoint 2 1 k)) 2 le_rfl = 1 := by
  have hB : ∀ i j, ‖GaussianInt.toComplex (gaussianCoupling i j)‖ ≤ (1 : ℕ) := by
    intro i j
    fin_cases i <;> fin_cases j <;>
      norm_num [gaussianCoupling, GaussianInt.toComplex_def]
  apply exists_good_mesh_of_bottom_gap (by decide) gaussianCoupling
    gaussianCoupling_isHermitian 1 hB
  apply bottom_gap_of_count_eq_one (by decide) _
    (orderedEigenvalues_antitone gaussianCoupling_isHermitian) (1 / 2)
  have hg : ∀ j : Fin 3, j.val ≠ 0 →
      ComplexJacobiCount.minor (gaussianCoupling.map GaussianInt.toComplex) (1 / 2) j ≠ 0 := by
    intro j _
    rw [gaussianCoupling_map, ComplexJacobiCount.imaginaryCoupling_minor_values]
    fin_cases j <;> norm_num
  rw [← count_eq_card_ordered_lt gaussianCoupling_isHermitian _ hg]
  simp only [gaussianCoupling_map, ComplexJacobiCount.prefixChanges, Fin.sum_univ_two,
    ComplexJacobiCount.imaginaryCoupling_minor_values]
  norm_num

/-- The zero matrix never passes a guarded count-one test: multiplicity is retained. -/
theorem zero_matrix_no_good_threshold (t : ℝ)
    (hg : ∀ j : Fin 3, j.val ≠ 0 →
      ComplexJacobiCount.minor (0 : Matrix (Fin 2) (Fin 2) ℂ) t j ≠ 0) :
    ComplexJacobiCount.prefixChanges
      (ComplexJacobiCount.minor (0 : Matrix (Fin 2) (Fin 2) ℂ) t) 2 le_rfl ≠ 1 := by
  have hA : (0 : Matrix (Fin 2) (Fin 2) ℂ).IsHermitian := Matrix.isHermitian_zero
  have he : hA.eigenvalues = 0 := hA.eigenvalues_eq_zero_iff.mpr rfl
  rw [ComplexJacobiCount.count_eq_card_eigenvalues_lt hA t hg]
  by_cases ht : 0 < t <;> simp [he, ht]

/-- In dimension one a threshold can count one even though no second eigenvalue
exists. This is why the main characterization carries `2 ≤ n`. -/
theorem dimension_one_count_control :
    (univ.filter (fun _ : Fin 1 => (0 : ℝ) < 1)).card = 1 := by simp

assert_pure_kernel PhysProof.FiniteGapMesh.meshDenominator_pos
assert_pure_kernel PhysProof.FiniteGapMesh.meshPoint_cast
assert_pure_kernel PhysProof.FiniteGapMesh.orderedEigenvalues_antitone
assert_pure_kernel PhysProof.FiniteGapMesh.gaussianCoupling_map
assert_pure_kernel PhysProof.FiniteGapMesh.gaussianCoupling_isHermitian
assert_pure_kernel PhysProof.FiniteGapMesh.explicit_mesh_point_control
assert_pure_kernel PhysProof.FiniteGapMesh.gaussianCoupling_good_mesh_control
assert_pure_kernel PhysProof.FiniteGapMesh.zero_matrix_no_good_threshold
assert_pure_kernel PhysProof.FiniteGapMesh.dimension_one_count_control
assert_pure_kernel PhysProof.FiniteGapMesh.exists_good_mesh_of_bottom_gap
assert_pure_kernel PhysProof.FiniteGapMesh.bottom_gap_iff_exists_good_mesh
assert_pure_kernel PhysProof.FiniteGapMesh.exists_bounded_grid_point
assert_pure_kernel PhysProof.FiniteGapMesh.count_eq_card_ordered_lt
assert_pure_kernel PhysProof.FiniteGapMesh.count_eq_one_of_between
assert_pure_kernel PhysProof.FiniteGapMesh.bottom_gap_of_count_eq_one
assert_pure_kernel PhysProof.FiniteGapMesh.orderedEigenvalues_bound
assert_pure_kernel PhysProof.FiniteGapMesh.exists_grid_point_avoiding_polynomial
assert_pure_kernel PhysProof.FiniteGapMesh.badPolynomial_monic
assert_pure_kernel PhysProof.FiniteGapMesh.badPolynomial_degree_le
assert_pure_kernel PhysProof.FiniteGapMesh.minors_ne_zero_of_badPolynomial_ne_zero

end PhysProof.FiniteGapMesh
