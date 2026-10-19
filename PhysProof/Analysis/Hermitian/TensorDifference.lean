import PhysProof.Analysis.Matrix.KroneckerMulVec
import PhysProof.Analysis.Polynomial.RationalComplexRootBounds
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.LinearAlgebra.Eigenspace.Matrix
import Mathlib.LinearAlgebra.Matrix.Charpoly.Eigs
import Mathlib.LinearAlgebra.Matrix.Gershgorin
import Mathlib.NumberTheory.Zsqrtd.GaussianInt
import PhysProof.Util.AssertPureKernel

/-!
# Eigenvalue differences as roots of a finite characteristic polynomial

The matrix `A ⊗ I - I ⊗ A` turns a pair of eigenvectors of `A` into an
eigenvector with eigenvalue equal to their difference. Its monic characteristic
polynomial therefore controls every nonzero spectral separation. This is a
finite algebraic ingredient for the finite-lattice gap decision procedure; it
does not assert that procedure's computability or retire its axiom by itself.
-/

open Matrix Polynomial
open scoped Kronecker

namespace PhysProof.Hermitian

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- The difference of the two commuting copies of a matrix on the product space. -/
def tensorDifference (A : Matrix n n ℂ) : Matrix (n × n) (n × n) ℂ :=
  A ⊗ₖ (1 : Matrix n n ℂ) - (1 : Matrix n n ℂ) ⊗ₖ A

#check tensorDifference

omit [Fintype n] in
theorem tensorDifference_isHermitian {A : Matrix n n ℂ} (hA : A.IsHermitian) :
    (tensorDifference A).IsHermitian := by
  simp only [tensorDifference, IsHermitian, conjTranspose_sub,
    conjTranspose_kronecker, conjTranspose_one, hA.eq]

omit [Fintype n] [DecidableEq n] in
/-- A product of nonzero vectors is nonzero. -/
theorem tensorVector_ne_zero {v w : n → ℂ} (hv : v ≠ 0) (hw : w ≠ 0) :
    (fun p : n × n => v p.1 * w p.2) ≠ 0 := by
  obtain ⟨i, hi⟩ := Function.ne_iff.mp hv
  obtain ⟨j, hj⟩ := Function.ne_iff.mp hw
  intro h
  exact mul_ne_zero hi hj (congrFun h (i, j))

theorem tensorDifference_mulVec {A : Matrix n n ℂ} {v w : n → ℂ}
    {a b : ℂ} (hv : A *ᵥ v = a • v) (hw : A *ᵥ w = b • w) :
    tensorDifference A *ᵥ (fun p : n × n => v p.1 * w p.2) =
      (a - b) • (fun p : n × n => v p.1 * w p.2) := by
  rw [tensorDifference, sub_mulVec,
    Analysis.Matrix.mulVec_kronecker_prod, Analysis.Matrix.mulVec_kronecker_prod,
    one_mulVec, one_mulVec, hv, hw]
  ext p
  simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
  ring

/-- Every difference of eigenvalues is a root of the tensor-difference polynomial. -/
theorem isRoot_charpoly_tensorDifference {A : Matrix n n ℂ}
    {v w : n → ℂ} {a b : ℂ} (hv0 : v ≠ 0) (hw0 : w ≠ 0)
    (hv : A *ᵥ v = a • v) (hw : A *ᵥ w = b • w) :
    (tensorDifference A).charpoly.IsRoot (a - b) := by
  apply Matrix.mem_spectrum_iff_isRoot_charpoly.mp
  rw [← Matrix.spectrum_toLin']
  apply Module.End.hasEigenvalue_iff_mem_spectrum.mp
  apply Module.End.hasEigenvalue_of_hasEigenvector
  exact Module.End.hasEigenvector_iff.mpr
    ⟨Module.End.mem_eigenspace_iff.mpr (tensorDifference_mulVec hv hw),
      tensorVector_ne_zero hv0 hw0⟩

theorem eigenvalues_sub_isRoot_tensorDifference {A : Matrix n n ℂ}
    (hA : A.IsHermitian) (i j : n) :
    (tensorDifference A).charpoly.IsRoot
      ((hA.eigenvalues i : ℂ) - (hA.eigenvalues j : ℂ)) := by
  apply isRoot_charpoly_tensorDifference
      ((WithLp.ofLp_eq_zero 2).ne.mpr (hA.eigenvectorBasis.orthonormal.ne_zero i))
      ((WithLp.ofLp_eq_zero 2).ne.mpr (hA.eigenvectorBasis.orthonormal.ne_zero j))
  · simpa only [RCLike.real_smul_eq_coe_smul] using hA.mulVec_eigenvectorBasis i
  · simpa only [RCLike.real_smul_eq_coe_smul] using hA.mulVec_eigenvectorBasis j

theorem charpoly_tensorDifference_ne_zero (A : Matrix n n ℂ) :
    (tensorDifference A).charpoly ≠ 0 :=
  (tensorDifference A).charpoly_monic.ne_zero

theorem charpoly_tensorDifference_degree (A : Matrix n n ℂ) :
    (tensorDifference A).charpoly.natDegree = Fintype.card n * Fintype.card n := by
  simp [Matrix.charpoly_natDegree_eq_dim]

/-- The same root statement with the ordered eigenvalue indexing used by the gap. -/
theorem eigenvalues₀_sub_isRoot_tensorDifference {A : Matrix n n ℂ}
    (hA : A.IsHermitian) (i j : Fin (Fintype.card n)) :
    (tensorDifference A).charpoly.IsRoot
      ((hA.eigenvalues₀ i : ℂ) - (hA.eigenvalues₀ j : ℂ)) := by
  let e : Fin (Fintype.card n) ≃ n := Fintype.equivOfCardEq (Fintype.card_fin _)
  simpa only [Matrix.IsHermitian.eigenvalues, e, Equiv.symm_apply_apply] using
    eigenvalues_sub_isRoot_tensorDifference hA (e i) (e j)

/-- A coarse, explicit spectral radius bound using only an entry bound. -/
theorem eigenvalue_norm_le_card_mul {A : Matrix n n ℂ} {z : ℂ} {B : ℝ}
    (hz : Module.End.HasEigenvalue (Matrix.toLin' A) z)
    (hB : ∀ i j, ‖A i j‖ ≤ B) : ‖z‖ ≤ Fintype.card n * B := by
  obtain ⟨i, hi⟩ := eigenvalue_mem_ball hz
  have hi' : ‖z - A i i‖ ≤ ∑ j ∈ Finset.univ.erase i, ‖A i j‖ := by
    simpa only [Metric.mem_closedBall, dist_eq_norm] using hi
  calc
    ‖z‖ = ‖(z - A i i) + A i i‖ := by rw [sub_add_cancel]
    _ ≤ ‖z - A i i‖ + ‖A i i‖ := norm_add_le _ _
    _ ≤ (∑ j ∈ Finset.univ.erase i, ‖A i j‖) + ‖A i i‖ :=
      by linarith
    _ = ∑ j, ‖A i j‖ := Finset.sum_erase_add _ _ (Finset.mem_univ i)
    _ ≤ ∑ _j : n, B := Finset.sum_le_sum (fun j _ => hB i j)
    _ = Fintype.card n * B := by simp

theorem charpoly_root_norm_le_card_mul {A : Matrix n n ℂ} {z : ℂ} {B : ℝ}
    (hz : A.charpoly.IsRoot z) (hB : ∀ i j, ‖A i j‖ ≤ B) :
    ‖z‖ ≤ Fintype.card n * B := by
  apply eigenvalue_norm_le_card_mul _ hB
  apply Module.End.hasEigenvalue_iff_mem_spectrum.mpr
  rw [Matrix.spectrum_toLin']
  exact Matrix.mem_spectrum_iff_isRoot_charpoly.mpr hz

omit [Fintype n] in
theorem tensorDifference_entry_norm_le {A : Matrix n n ℂ} {B : ℝ}
    (hB0 : 0 ≤ B) (hB : ∀ i j, ‖A i j‖ ≤ B) (i j : n × n) :
    ‖tensorDifference A i j‖ ≤ 2 * B := by
  have hleft : ‖(A ⊗ₖ (1 : Matrix n n ℂ)) i j‖ ≤ B := by
    change ‖A i.1 j.1 * (if i.2 = j.2 then 1 else 0)‖ ≤ B
    split_ifs
    · simpa using hB i.1 j.1
    · simpa using hB0
  have hright : ‖((1 : Matrix n n ℂ) ⊗ₖ A) i j‖ ≤ B := by
    change ‖(if i.1 = j.1 then 1 else 0) * A i.2 j.2‖ ≤ B
    split_ifs
    · simpa using hB i.2 j.2
    · simpa using hB0
  exact (norm_sub_le _ _).trans (by linarith)

theorem tensorDifference_root_norm_le {A : Matrix n n ℂ} {z : ℂ} {B : ℝ}
    (hB0 : 0 ≤ B) (hB : ∀ i j, ‖A i j‖ ≤ B)
    (hz : (tensorDifference A).charpoly.IsRoot z) :
    ‖z‖ ≤ (Fintype.card n * Fintype.card n : ℕ) * (2 * B) := by
  simpa using charpoly_root_norm_le_card_mul hz (tensorDifference_entry_norm_le hB0 hB)

omit [Fintype n] in
/-- A scalar matrix has no nonzero eigenvalue differences. -/
theorem tensorDifference_scalar (c : ℂ) :
    tensorDifference (c • (1 : Matrix n n ℂ)) = 0 := by
  simp [tensorDifference, Matrix.smul_kronecker, Matrix.kronecker_smul]

/-! A nonzero difference really occurs; the scalar control retains degeneracy. -/
example :
    (tensorDifference (Matrix.diagonal (![0, 2] : Fin 2 → ℂ))).charpoly.IsRoot (-2) := by
  rw [show (-2 : ℂ) = 0 - 2 by ring]
  apply isRoot_charpoly_tensorDifference (v := ![1, 0]) (w := ![0, 1])
      (a := 0) (b := 2)
  · intro h
    have := congrFun h 0
    norm_num at this
  · intro h
    have := congrFun h 1
    norm_num at this
  · ext i
    fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two]
  · ext i
    fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two]

example : tensorDifference ((3 : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ)) = 0 :=
  tensorDifference_scalar 3

/-! ## Exact Gaussian-integer coefficient witnesses -/

omit [Fintype n] in
theorem tensorDifference_map_gaussian (A : Matrix n n GaussianInt) :
    tensorDifference (A.map GaussianInt.toComplex) =
      (A ⊗ₖ (1 : Matrix n n GaussianInt) - (1 : Matrix n n GaussianInt) ⊗ₖ A).map
        GaussianInt.toComplex := by
  ext ⟨i, j⟩ ⟨k, l⟩
  simp only [tensorDifference, Matrix.sub_apply, Matrix.map_apply,
    Matrix.kronecker_apply, map_sub, map_mul, Matrix.one_apply]
  split_ifs <;> simp

/-- Every coefficient of the difference polynomial is an exact Gaussian integer.
This is an algebraic witness, independent of any polynomial encoding algorithm. -/
theorem charpoly_tensorDifference_coeff_gaussian (A : Matrix n n GaussianInt) (k : ℕ) :
    ∃ z : GaussianInt, (tensorDifference (A.map GaussianInt.toComplex)).charpoly.coeff k =
      GaussianInt.toComplex z := by
  rw [tensorDifference_map_gaussian, Matrix.charpoly_map]
  exact ⟨_, Polynomial.coeff_map _ _⟩

theorem charpoly_tensorDifference_trailingCoeff_gaussian (A : Matrix n n GaussianInt) :
    ∃ z : GaussianInt, z ≠ 0 ∧
      (tensorDifference (A.map GaussianInt.toComplex)).charpoly.trailingCoeff =
        GaussianInt.toComplex z := by
  obtain ⟨z, hz⟩ := charpoly_tensorDifference_coeff_gaussian A
    (tensorDifference (A.map GaussianInt.toComplex)).charpoly.natTrailingDegree
  refine ⟨z, ?_, hz⟩
  intro hz0
  have : (tensorDifference (A.map GaussianInt.toComplex)).charpoly.trailingCoeff = 0 := by
    simpa [hz0] using hz
  exact charpoly_tensorDifference_ne_zero _ (Polynomial.trailingCoeff_eq_zero.mp this)

/-- A computable natural-number coefficient bound; its size is deliberately coarse. -/
def spectralDifferenceCoeffBound (dimension entryBound : ℕ) : ℕ :=
  (1 + dimension * dimension * (2 * entryBound)) ^ (dimension * dimension)

#check spectralDifferenceCoeffBound

theorem charpoly_tensorDifference_coeff_norm_le {A : Matrix n n ℂ}
    (hA : A.IsHermitian) {B : ℝ} (hB0 : 0 ≤ B) (hB : ∀ i j, ‖A i j‖ ≤ B)
    (k : ℕ) : ‖(tensorDifference A).charpoly.coeff k‖ ≤
      (1 + (Fintype.card n * Fintype.card n : ℕ) * (2 * B)) ^
        (Fintype.card n * Fintype.card n) := by
  let hD := tensorDifference_isHermitian hA
  rw [hD.charpoly_eq]
  have h := RationalComplexRootBounds.coeff_prod_X_sub_C_le Finset.univ
    (fun i => (hD.eigenvalues i : ℂ))
    (by positivity : 0 ≤ (Fintype.card n * Fintype.card n : ℕ) * (2 * B))
    (fun i _ => tensorDifference_root_norm_le hB0 hB (by
      rw [hD.charpoly_eq, Polynomial.IsRoot.def, Polynomial.eval_prod]
      exact Finset.prod_eq_zero (Finset.mem_univ i) (by simp))) k
  simpa using h

/-- Every distinct pair of ordered eigenvalues of a Gaussian-integer Hermitian
matrix has an explicit rational separation depending only on size and entry bound. -/
theorem eigenvalues₀_separation (A : Matrix n n GaussianInt)
    (hA : (A.map GaussianInt.toComplex).IsHermitian) (B : ℕ)
    (hB : ∀ i j, ‖GaussianInt.toComplex (A i j)‖ ≤ B)
    (i j : Fin (Fintype.card n)) (hne : hA.eigenvalues₀ i ≠ hA.eigenvalues₀ j) :
    1 / ((spectralDifferenceCoeffBound (Fintype.card n) B : ℝ) + 1) <
      |hA.eigenvalues₀ i - hA.eigenvalues₀ j| := by
  have hc := charpoly_tensorDifference_coeff_norm_le hA (Nat.cast_nonneg B) hB
  obtain ⟨z, hz, htrail⟩ := charpoly_tensorDifference_trailingCoeff_gaussian A
  have ht : 1 ≤ ‖(tensorDifference (A.map GaussianInt.toComplex)).charpoly.trailingCoeff‖ := by
    rw [htrail]
    exact RationalComplexRootBounds.one_le_norm_gaussianInt hz
  have h := RationalComplexRootBounds.nonzero_root_lower_bound
    (charpoly_tensorDifference_ne_zero _)
    (eigenvalues₀_sub_isRoot_tensorDifference hA i j)
    (by exact sub_ne_zero.mpr (Complex.ofReal_injective.ne hne))
    (by positivity : 0 ≤ (1 + (Fintype.card n * Fintype.card n : ℕ) * (2 * (B : ℝ))) ^
      (Fintype.card n * Fintype.card n))
    (by norm_num : (0 : ℝ) < 1) hc ht
  simpa [spectralDifferenceCoeffBound, ← Complex.ofReal_sub] using h

example : spectralDifferenceCoeffBound 2 2 = 83521 := by norm_num [spectralDifferenceCoeffBound]

assert_pure_kernel tensorDifference_isHermitian
assert_pure_kernel tensorVector_ne_zero
assert_pure_kernel tensorDifference_mulVec
assert_pure_kernel isRoot_charpoly_tensorDifference
assert_pure_kernel eigenvalues_sub_isRoot_tensorDifference
assert_pure_kernel charpoly_tensorDifference_ne_zero
assert_pure_kernel charpoly_tensorDifference_degree
assert_pure_kernel eigenvalues₀_sub_isRoot_tensorDifference
assert_pure_kernel eigenvalue_norm_le_card_mul
assert_pure_kernel charpoly_root_norm_le_card_mul
assert_pure_kernel tensorDifference_entry_norm_le
assert_pure_kernel tensorDifference_root_norm_le
assert_pure_kernel tensorDifference_scalar
assert_pure_kernel tensorDifference_map_gaussian
assert_pure_kernel charpoly_tensorDifference_coeff_gaussian
assert_pure_kernel charpoly_tensorDifference_trailingCoeff_gaussian
assert_pure_kernel charpoly_tensorDifference_coeff_norm_le
assert_pure_kernel eigenvalues₀_separation

end PhysProof.Hermitian
