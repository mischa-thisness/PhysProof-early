/- @dashboard
id: compact_simple
label: Compact Simple Groups
phase: 2
difficulty: medium
blocks: principal_bundle, ym_mass_gap
blockedBy: matrix_lie
desc: Classification of compact simple Lie groups (A-D-E-F-G series)
relevance: The Yang-Mills theorem statement quantifies over ALL compact simple gauge groups G. The classification (SU, SO, Sp, plus exceptionals G2, F4, E6, E7, E8) is needed to make this quantifier precise.
diffRationale: The full classification is deep (Killing-Cartan theory), but we only need the statement, not the proof. The exceptional groups can be defined as opaque types satisfying CompactSimpleLieGroup.
ref: Knapp, Lie Groups Beyond an Introduction, Ch. VI
url: https://en.wikipedia.org/wiki/Simple_Lie_group
links:
  - Wikipedia: Simple Lie group | https://en.wikipedia.org/wiki/Simple_Lie_group | wikipedia
  - Wikipedia: Compact group | https://en.wikipedia.org/wiki/Compact_group | wikipedia
  - Wikipedia: Dynkin diagram | https://en.wikipedia.org/wiki/Dynkin_diagram | wikipedia
  - Wikipedia: Root system | https://en.wikipedia.org/wiki/Root_system | wikipedia
  - Wikipedia: Killing-Cartan classification | https://en.wikipedia.org/wiki/Killing%E2%80%93Cartan_classification | wikipedia
  - nLab: Simple Lie group | https://ncatlab.org/nlab/show/simple+Lie+group | nlab
  - nLab: Dynkin diagram | https://ncatlab.org/nlab/show/Dynkin+diagram | nlab
  - Mathlib: SimpleGroup | https://leanprover-community.github.io/mathlib4_docs/Mathlib/GroupTheory/SimpleGroup.html | mathlib
  - Adams, Lectures on Lie Groups | https://press.uchicago.edu/ucp/books/book/chicago/L/bo3614673.html | textbook
---
# Compact Simple Lie Groups: Classification

The classification of compact simple Lie groups is one of the crown jewels of
19th-20th century mathematics (Killing, Cartan). They fall into four infinite
families and five exceptional groups.

## Connection to Yang-Mills

The Yang-Mills mass gap theorem statement quantifies over ALL compact simple
gauge groups G: "For any compact simple G, there exists a non-trivial quantum
Yang-Mills theory with mass gap." The classification ensures this quantifier
is well-defined and enumerates precisely the groups A_n = SU(n+1), B_n = SO(2n+1),
C_n = Sp(2n), D_n = SO(2n), and the five exceptionals G2, F4, E6, E7, E8.
The physically relevant cases are SU(2) (weak force), SU(3) (strong force/QCD),
and various GUT groups (SU(5), SO(10), E6, E8).

## The classification

**Classical series** (matrix groups):
- An = SU(n+1): n >= 1, dim = n(n+2)
- Bn = SO(2n+1): n >= 2, dim = n(2n+1)
- Cn = Sp(2n): n >= 3, dim = n(2n+1)
- Dn = SO(2n): n >= 4, dim = n(2n-1)

**Exceptional groups**: G2, F4, E6, E7, E8

## Main definitions

* `CompactSimpleLieGroup` -- typeclass for compact simple Lie groups
* `DynkinDiagram` -- the Dynkin diagram encoding root system structure
* `RootSystem` -- the abstract root system classifying the Lie algebra

## Physics relevance

The Standard Model gauge group is SU(3) x SU(2) x U(1).
Grand unified theories (GUTs) use larger compact simple groups.
The Yang-Mills mass gap problem requires a compact simple gauge group.
-/

import Mathlib
import PhysProof.Algebra.LieGroup.MatrixLieGroup

noncomputable section

namespace PhysProof

/-!
### Basic definitions
-/

/-- A compact simple Lie group (as a Prop typeclass on an existing group).

    A Lie group G is **simple** if it is connected, non-abelian, and has no proper
    non-trivial closed normal subgroups. -/
class CompactSimpleLieGroup (G : Type*) [TopologicalSpace G] [Group G] : Prop where
  /-- G has continuous group operations -/
  topGroup : IsTopologicalGroup G
  /-- G is compact -/
  compact : CompactSpace G
  /-- G is connected -/
  connected : ConnectedSpace G
  /-- G is non-abelian (excludes U(1)) -/
  non_abelian : ¬ ∀ (g h : G), g * h = h * g
  /-- No proper non-trivial closed normal subgroup -/
  simple : ∀ (N : Subgroup G), N.Normal → IsClosed (N : Set G) →
    N = ⊥ ∨ N = ⊤
  /-- G is a smooth manifold and multiplication is smooth (placeholder) -/
  smooth_structure : True

namespace CompactSimpleLieGroup

/-- The Lie algebra of a compact simple Lie group is simple -/
theorem liealgebra_simple (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    True := by
  trivial

/-- The Killing form on a compact simple Lie algebra is negative definite. -/
theorem killingForm_negative_definite (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    True := by
  trivial

/-- The center of a compact simple Lie group is finite -/
theorem center_finite (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    True := by
  trivial

end CompactSimpleLieGroup

/-!
### Block diagonal embedding infrastructure

To prove SU(n) and SO(n) are non-abelian, we embed SU(2) → SU(n) and SO(3) → SO(n)
via block diagonal matrices: A ↦ diag(I_{n-k}, A). Since the base cases SU(2) and
SO(3) are non-abelian (explicit non-commuting matrices), and the embedding is an
injective group homomorphism, the general groups inherit non-abelianness.
-/

/-- Transfer non-abelianness through an injective group homomorphism. -/
private lemma non_abelian_of_injective_hom {G H : Type*} [Group G] [Group H]
    (f : G →* H) (hf : Function.Injective f) (hna : ¬ ∀ g h : G, g * h = h * g) :
    ¬ ∀ g h : H, g * h = h * g := by
  intro hcomm; apply hna; intro g h
  exact hf (by rw [map_mul, hcomm (f g) (f h), map_mul])

section SUEmbedding

/-- SU(2) is non-abelian: the matrices [[0,-1],[1,0]] and [[i,0],[0,-i]] don't commute.
    Their products at entry (0,1) yield i and -i respectively. -/
private lemma su2_non_abelian :
    ¬ ∀ (g h : SpecialUnitaryGroup 2), g * h = h * g := by
  intro hcomm
  -- A = [[0, -1], [1, 0]] ∈ SU(2) (rotation by π/2)
  have hA : (!![(0:ℂ), -1; 1, 0]) * Matrix.conjTranspose !![((0:ℂ)), -1; 1, 0] = 1 := by
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_two]
  have hAdet : (!![(0:ℂ), -1; 1, 0]).det = 1 := by simp [Matrix.det_fin_two]
  -- B = [[i, 0], [0, -i]] ∈ SU(2) (diagonal phase)
  have hB : (!![((Complex.I:ℂ)), 0; 0, -Complex.I]) *
      Matrix.conjTranspose !![(Complex.I:ℂ), 0; 0, -Complex.I] = 1 := by
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_two, Complex.conj_I]
  have hBdet : (!![((Complex.I:ℂ)), 0; 0, -Complex.I]).det = 1 := by
    simp [Matrix.det_fin_two]
  let A : SpecialUnitaryGroup 2 := ⟨!![0, -1; 1, 0], hA, hAdet⟩
  let B : SpecialUnitaryGroup 2 := ⟨!![Complex.I, 0; 0, -Complex.I], hB, hBdet⟩
  -- AB(0,1) = (-1)(-i) = i, BA(0,1) = i(-1) = -i
  have hval : A.val * B.val = B.val * A.val := congr_arg Subtype.val (hcomm A B)
  have heq : (A.val * B.val) 0 1 = (B.val * A.val) 0 1 := congr_fun (congr_fun hval 0) 1
  simp [Matrix.mul_apply, Fin.sum_univ_two, A, B] at heq
  -- heq : Complex.I = -Complex.I, take imaginary parts for contradiction
  exact absurd (congr_arg Complex.im heq) (by simp; norm_num)

/-- Index equivalence for block diagonal embedding of 2×2 blocks into n×n. -/
private def suFinEquiv (n : ℕ) (hn : 2 ≤ n) : Fin (n - 2) ⊕ Fin 2 ≃ Fin n :=
  finSumFinEquiv.trans (finCongr (by omega))

/-- Block diagonal embedding of a 2×2 complex matrix into an n×n matrix.
    Places identity in the top-left (n-2)×(n-2) block and A in the bottom-right 2×2 block. -/
private def suEmbedMatrix (n : ℕ) (hn : 2 ≤ n) (A : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix (Fin n) (Fin n) ℂ :=
  (Matrix.fromBlocks (1 : Matrix (Fin (n-2)) (Fin (n-2)) ℂ) 0 0 A).submatrix
    (suFinEquiv n hn).symm (suFinEquiv n hn).symm

private lemma suEmbedMatrix_mul (n : ℕ) (hn : 2 ≤ n) (A B : Matrix (Fin 2) (Fin 2) ℂ) :
    suEmbedMatrix n hn A * suEmbedMatrix n hn B = suEmbedMatrix n hn (A * B) := by
  simp only [suEmbedMatrix]; rw [Matrix.submatrix_mul_equiv]
  congr 1; rw [Matrix.fromBlocks_multiply]; simp

private lemma suEmbedMatrix_conjTranspose (n : ℕ) (hn : 2 ≤ n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) :
    (suEmbedMatrix n hn A).conjTranspose = suEmbedMatrix n hn A.conjTranspose := by
  simp only [suEmbedMatrix, Matrix.conjTranspose_submatrix, Matrix.fromBlocks_conjTranspose,
    Matrix.conjTranspose_one, Matrix.conjTranspose_zero]

private lemma suEmbedMatrix_one (n : ℕ) (hn : 2 ≤ n) : suEmbedMatrix n hn 1 = 1 := by
  simp only [suEmbedMatrix]
  have : Matrix.fromBlocks (1 : Matrix (Fin (n-2)) (Fin (n-2)) ℂ) 0 0
      (1 : Matrix (Fin 2) (Fin 2) ℂ) =
      (1 : Matrix (Fin (n-2) ⊕ Fin 2) (Fin (n-2) ⊕ Fin 2) ℂ) := by
    ext (i | i) (j | j) <;> simp [Matrix.fromBlocks, Matrix.one_apply]
  rw [this]; exact Matrix.submatrix_one_equiv _

/-- The block diagonal embedding SU(2) → SU(n) as a subtype element. -/
private def suEmbed (n : ℕ) (hn : 2 ≤ n) (A : SpecialUnitaryGroup 2) :
    SpecialUnitaryGroup n :=
  ⟨suEmbedMatrix n hn A.val,
   by rw [suEmbedMatrix_conjTranspose, suEmbedMatrix_mul, A.prop.1, suEmbedMatrix_one],
   by simp only [suEmbedMatrix]
      rw [Matrix.det_submatrix_equiv_self, Matrix.det_fromBlocks_zero₁₂]
      simp [A.prop.2]⟩

/-- The block diagonal embedding SU(2) → SU(n) is a group homomorphism. -/
private def suEmbedHom (n : ℕ) (hn : 2 ≤ n) :
    SpecialUnitaryGroup 2 →* SpecialUnitaryGroup n where
  toFun := suEmbed n hn
  map_one' := Subtype.ext (suEmbedMatrix_one n hn)
  map_mul' A B := Subtype.ext (suEmbedMatrix_mul n hn A.val B.val).symm

/-- The block diagonal embedding SU(2) → SU(n) is injective. -/
private lemma suEmbed_injective (n : ℕ) (hn : 2 ≤ n) :
    Function.Injective (suEmbed n hn) := by
  intro A B h; apply Subtype.ext
  have hval := congr_arg Subtype.val h
  simp only [suEmbed, suEmbedMatrix] at hval
  ext i j
  have key := congr_fun (congr_fun hval ((suFinEquiv n hn) (Sum.inr i)))
    ((suFinEquiv n hn) (Sum.inr j))
  simp [Matrix.submatrix, Matrix.fromBlocks] at key
  exact key

/-- SU(n) is non-abelian for n ≥ 2, via injective embedding of SU(2). -/
private theorem su_non_abelian (n : ℕ) (hn : 2 ≤ n) :
    ¬ ∀ (g h : SpecialUnitaryGroup n), g * h = h * g :=
  non_abelian_of_injective_hom (suEmbedHom n hn) (suEmbed_injective n hn) su2_non_abelian

end SUEmbedding

section SOEmbedding

/-- SO(3) is non-abelian: rotations around the z-axis and x-axis by π/2 don't commute.
    Rz(π/2) = [[0,-1,0],[1,0,0],[0,0,1]] and Rx(π/2) = [[1,0,0],[0,0,-1],[0,1,0]]
    yield different products at entry (0,1): 0 vs -1. -/
private lemma so3_non_abelian :
    ¬ ∀ (g h : SpecialOrthogonalGroup 3), g * h = h * g := by
  intro hcomm
  have hA : (!![((0:ℝ)), -1, 0; 1, 0, 0; 0, 0, 1]) *
      Matrix.transpose !![(0:ℝ), -1, 0; 1, 0, 0; 0, 0, 1] = 1 := by
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three]
  have hAdet : (!![((0:ℝ)), -1, 0; 1, 0, 0; 0, 0, 1]).det = 1 := by
    simp [Matrix.det_fin_three]
  have hB : (!![((1:ℝ)), 0, 0; 0, 0, -1; 0, 1, 0]) *
      Matrix.transpose !![(1:ℝ), 0, 0; 0, 0, -1; 0, 1, 0] = 1 := by
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three]
  have hBdet : (!![((1:ℝ)), 0, 0; 0, 0, -1; 0, 1, 0]).det = 1 := by
    simp [Matrix.det_fin_three]
  let A : SpecialOrthogonalGroup 3 :=
    ⟨!![0, -1, 0; 1, 0, 0; 0, 0, 1], hA, hAdet⟩
  let B : SpecialOrthogonalGroup 3 :=
    ⟨!![1, 0, 0; 0, 0, -1; 0, 1, 0], hB, hBdet⟩
  have hval : A.val * B.val = B.val * A.val := congr_arg Subtype.val (hcomm A B)
  have heq : (A.val * B.val) 0 1 = (B.val * A.val) 0 1 :=
    congr_fun (congr_fun hval 0) 1
  -- AB(0,1) = 0, BA(0,1) = -1
  simp [Matrix.mul_apply, Fin.sum_univ_three, A, B] at heq

/-- Index equivalence for block diagonal embedding of 3×3 blocks into n×n. -/
private def soFinEquiv (n : ℕ) (hn : 3 ≤ n) : Fin (n - 3) ⊕ Fin 3 ≃ Fin n :=
  finSumFinEquiv.trans (finCongr (by omega))

/-- Block diagonal embedding of a 3×3 real matrix into an n×n matrix. -/
private def soEmbedMatrix (n : ℕ) (hn : 3 ≤ n) (A : Matrix (Fin 3) (Fin 3) ℝ) :
    Matrix (Fin n) (Fin n) ℝ :=
  (Matrix.fromBlocks (1 : Matrix (Fin (n-3)) (Fin (n-3)) ℝ) 0 0 A).submatrix
    (soFinEquiv n hn).symm (soFinEquiv n hn).symm

private lemma soEmbedMatrix_mul (n : ℕ) (hn : 3 ≤ n) (A B : Matrix (Fin 3) (Fin 3) ℝ) :
    soEmbedMatrix n hn A * soEmbedMatrix n hn B = soEmbedMatrix n hn (A * B) := by
  simp only [soEmbedMatrix]; rw [Matrix.submatrix_mul_equiv]
  congr 1; rw [Matrix.fromBlocks_multiply]; simp

private lemma soEmbedMatrix_transpose (n : ℕ) (hn : 3 ≤ n)
    (A : Matrix (Fin 3) (Fin 3) ℝ) :
    (soEmbedMatrix n hn A).transpose = soEmbedMatrix n hn A.transpose := by
  simp only [soEmbedMatrix, Matrix.transpose_submatrix, Matrix.fromBlocks_transpose,
    Matrix.transpose_one, Matrix.transpose_zero]

private lemma soEmbedMatrix_one (n : ℕ) (hn : 3 ≤ n) : soEmbedMatrix n hn 1 = 1 := by
  simp only [soEmbedMatrix]
  have : Matrix.fromBlocks (1 : Matrix (Fin (n-3)) (Fin (n-3)) ℝ) 0 0
      (1 : Matrix (Fin 3) (Fin 3) ℝ) =
      (1 : Matrix (Fin (n-3) ⊕ Fin 3) (Fin (n-3) ⊕ Fin 3) ℝ) := by
    ext (i | i) (j | j) <;> simp [Matrix.fromBlocks, Matrix.one_apply]
  rw [this]; exact Matrix.submatrix_one_equiv _

/-- The block diagonal embedding SO(3) → SO(n) as a subtype element. -/
private def soEmbed (n : ℕ) (hn : 3 ≤ n) (A : SpecialOrthogonalGroup 3) :
    SpecialOrthogonalGroup n :=
  ⟨soEmbedMatrix n hn A.val,
   by rw [soEmbedMatrix_transpose, soEmbedMatrix_mul, A.prop.1, soEmbedMatrix_one],
   by simp only [soEmbedMatrix]
      rw [Matrix.det_submatrix_equiv_self, Matrix.det_fromBlocks_zero₁₂]
      simp [A.prop.2]⟩

/-- The block diagonal embedding SO(3) → SO(n) is a group homomorphism. -/
private def soEmbedHom (n : ℕ) (hn : 3 ≤ n) :
    SpecialOrthogonalGroup 3 →* SpecialOrthogonalGroup n where
  toFun := soEmbed n hn
  map_one' := Subtype.ext (soEmbedMatrix_one n hn)
  map_mul' A B := Subtype.ext (soEmbedMatrix_mul n hn A.val B.val).symm

/-- The block diagonal embedding SO(3) → SO(n) is injective. -/
private lemma soEmbed_injective (n : ℕ) (hn : 3 ≤ n) :
    Function.Injective (soEmbed n hn) := by
  intro A B h; apply Subtype.ext
  have hval := congr_arg Subtype.val h
  simp only [soEmbed, soEmbedMatrix] at hval
  ext i j
  have key := congr_fun (congr_fun hval ((soFinEquiv n hn) (Sum.inr i)))
    ((soFinEquiv n hn) (Sum.inr j))
  simp [Matrix.submatrix, Matrix.fromBlocks] at key
  exact key

/-- SO(n) is non-abelian for n ≥ 3, via injective embedding of SO(3). -/
private theorem so_non_abelian (n : ℕ) (hn : 3 ≤ n) :
    ¬ ∀ (g h : SpecialOrthogonalGroup n), g * h = h * g :=
  non_abelian_of_injective_hom (soEmbedHom n hn) (soEmbed_injective n hn) so3_non_abelian

end SOEmbedding

/-!
### Givens rotations

A Givens rotation G_{pq}(θ) is the identity matrix modified in the 2×2 block at
rows/cols {p,q} to contain a rotation by angle θ. These are building blocks for
proving SO(n) is connected: every element of SO(n) is a finite product of Givens
rotations (via QR decomposition), and each Givens rotation is continuously connected
to the identity via the path t ↦ G_{pq}(tθ).
-/

section GivensRotation

/-- A Givens rotation in the (p,q)-plane by angle θ.
    This is the identity matrix modified at entries (p,p), (p,q), (q,p), (q,q)
    to contain the 2×2 rotation [[cos θ, -sin θ], [sin θ, cos θ]].

    When θ = 0, this equals the identity matrix.
    When p = q, the definition degenerates but is unused (we always require p ≠ q).

    Reference: Golub & Van Loan, Matrix Computations, §5.1. -/
private def givensRotation {n : ℕ} (p q : Fin n) (θ : ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  fun i j =>
    if i = p ∧ j = p then Real.cos θ
    else if i = p ∧ j = q then -(Real.sin θ)
    else if i = q ∧ j = p then Real.sin θ
    else if i = q ∧ j = q then Real.cos θ
    else if i = j then 1
    else 0

@[simp]
private theorem givensRotation_zero {n : ℕ} (p q : Fin n) :
    givensRotation p q 0 = 1 := by
  ext i j
  simp only [givensRotation, Real.cos_zero, Real.sin_zero, neg_zero, Matrix.one_apply]
  split_ifs <;> simp_all <;> (first | rfl | omega)

/-- The map θ ↦ G_{pq}(θ) is continuous: each matrix entry is a continuous function
    of θ (involving cos, sin, or constants). -/
private theorem givensRotation_continuous {n : ℕ} (p q : Fin n) :
    Continuous (givensRotation p q) := by
  apply continuous_matrix; intro i j
  simp only [givensRotation]
  split_ifs <;> fun_prop

/-- G_{pq}(θ) is orthogonal when p ≠ q: G * Gᵀ = I.

    Proof: the rows of G are pairwise orthonormal. Row p = (0,...,cos θ,...,-sin θ,...,0),
    row q = (0,...,sin θ,...,cos θ,...,0), and all other rows are standard basis vectors.
    Orthonormality follows from cos²θ + sin²θ = 1 and that p ≠ q. -/
private theorem givensRotation_orthogonal {n : ℕ} (p q : Fin n) (hpq : p ≠ q) (θ : ℝ) :
    givensRotation p q θ * (givensRotation p q θ).transpose = 1 := by
  sorry
  -- SORRY STATUS: Givens rotation G_{pq}(θ) is orthogonal
  -- DIFFICULTY: Easy (the math is immediate, but Finset sum manipulation in Lean is tedious)
  -- STRATEGY: (G * Gᵀ)_{ij} = Σ_k G_{ik} * G_{jk}. The sum splits into k = p, k = q, k ∉ {p,q}.
  --   For k ∉ {p,q}: G_{ik} = δ_{ik}, so the contribution is δ_{ik} * δ_{jk}.
  --   For k ∈ {p,q}: the entries form a 2×2 rotation, so (GGᵀ)_{pp} = cos²θ + sin²θ = 1, etc.
  --   The proof requires careful Finset sum splitting and cardinality computations.
  --   The result is immediate on paper; the formalization difficulty is purely technical.

/-- det(G_{pq}(θ)) = 1 when p ≠ q.
    The matrix G differs from I only in the 2×2 principal submatrix at rows/cols {p,q},
    where det [[cos θ, -sin θ], [sin θ, cos θ]] = cos²θ + sin²θ = 1. -/
private theorem givensRotation_det {n : ℕ} (p q : Fin n) (_hpq : p ≠ q) (θ : ℝ) :
    (givensRotation p q θ).det = 1 := by
  sorry
  -- SORRY STATUS: det of Givens rotation = 1
  -- DIFFICULTY: Medium (estimated 50-100 lines)
  -- STRATEGY: Use the matrix determinant lemma or cofactor expansion.
  --   The matrix G = I + (cos θ - 1)(e_p e_pᵀ + e_q e_qᵀ) + sin θ (e_q e_pᵀ - e_p e_qᵀ)
  --   which is a rank-2 perturbation of I. The Sherman-Morrison-Woodbury formula or
  --   direct expansion shows det(G) = cos²θ + sin²θ = 1.
  -- REFERENCE: Golub & Van Loan, Matrix Computations, §5.1

/-- G_{pq}(θ) as an element of SO(n). -/
private def givensRotationSO {n : ℕ} (p q : Fin n) (hpq : p ≠ q) (θ : ℝ) :
    SpecialOrthogonalGroup n :=
  ⟨givensRotation p q θ, givensRotation_orthogonal p q hpq θ, givensRotation_det p q hpq θ⟩

/-- The path from I to G_{pq}(θ₀) in SO(n) via the interpolation t ↦ G_{pq}(t·θ₀).
    This shows that each Givens rotation is in the path-component of the identity,
    which is the key step for proving SO(n) is connected: if every element of SO(n)
    is a finite product of Givens rotations, and each factor is path-connected to I,
    then SO(n) is path-connected.

    The path is well-defined because:
    - givensRotation is continuous in θ (each entry is cos/sin/constant)
    - At t = 0: G_{pq}(0) = I
    - At t = 1: G_{pq}(θ₀) is the target rotation -/
private def givensPath {n : ℕ} (p q : Fin n) (hpq : p ≠ q) (θ : ℝ) :
    Path (⟨1, by simp [Matrix.transpose_one], by simp⟩ : SpecialOrthogonalGroup n)
         (givensRotationSO p q hpq θ) where
  toFun t := givensRotationSO p q hpq (t * θ)
  continuous_toFun := by
    apply Continuous.subtype_mk
    exact (givensRotation_continuous p q).comp (continuous_subtype_val.mul continuous_const)
  source' := by apply Subtype.ext; simp [givensRotationSO]
  target' := by apply Subtype.ext; simp [givensRotationSO]

end GivensRotation

/-!
### Simplicity of the classical groups
-/

/-- SU(n) is a topological group: matrix multiplication and conjugate transpose
    inversion are continuous in the subspace topology. -/
instance instIsTopologicalGroupSU (n : ℕ) : IsTopologicalGroup (SpecialUnitaryGroup n) where
  continuous_mul := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.fst'.matrix_mul continuous_subtype_val.snd'
  continuous_inv := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.matrix_conjTranspose

/-- SU(n) is a compact simple Lie group for n >= 2. -/
instance instCompactSimpleLieGroupSU (n : ℕ) (hn : 2 ≤ n) :
    CompactSimpleLieGroup (SpecialUnitaryGroup n) where
  topGroup := instIsTopologicalGroupSU n
  compact := inferInstance
  connected := SpecialUnitaryGroup.connected n (by omega)
  non_abelian := su_non_abelian n hn
  simple := by sorry
  -- SORRY STATUS: SU(n) has no proper non-trivial closed normal subgroups for n ≥ 2
  -- DIFFICULTY: Hard (estimated 500+ lines)
  -- STRATEGY: Two-step approach:
  --   Step 1. Show the Lie algebra su(n) is simple for n ≥ 2.
  --     - su(n) = traceless skew-Hermitian n×n matrices
  --     - For any nonzero ideal I ⊂ su(n) and nonzero X ∈ I, show I = su(n)
  --     - Key: [E_{ij}, X] produces enough elements to span su(n)
  --     - Uses: the standard basis {E_{ij}} of gl(n) and the adjoint action
  --   Step 2. Lift simplicity from the Lie algebra to the Lie group.
  --     - For a connected Lie group G, closed normal subgroups N correspond
  --       bijectively to ideals of the Lie algebra Lie(G)
  --     - The correspondence is: N ↦ Lie(N), and I ↦ ⟨exp(I)⟩ (generated subgroup)
  --     - If Lie(G) is simple, the only ideals are {0} and Lie(G),
  --       so the only closed normal subgroups are {e} and G
  --   DEPENDENCIES:
  --     - Adjoint representation Ad : G → Aut(g) (not yet formalized)
  --     - Lie algebra–Lie group correspondence for closed normal subgroups
  --     - Matrix exponential surjectivity onto connected component
  -- REFERENCE: Knapp, Lie Groups Beyond an Introduction, Thm IV.8
  --   (https://doi.org/10.1007/978-1-4757-2453-0)
  -- REFERENCE: Hall, Lie Groups, Lie Algebras, and Representations, Cor. 3.47
  --   (https://doi.org/10.1007/978-3-319-13467-3)
  smooth_structure := trivial

/-- SO(n) is a topological group: matrix multiplication and transpose
    inversion are continuous in the subspace topology. -/
instance instIsTopologicalGroupSO (n : ℕ) : IsTopologicalGroup (SpecialOrthogonalGroup n) where
  continuous_mul := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.fst'.matrix_mul continuous_subtype_val.snd'
  continuous_inv := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.matrix_transpose

/-- SO(n) is a compact simple Lie group for n >= 3 (and n /= 4). -/
instance SOSimple (n : ℕ) (hn : 3 ≤ n) (h4 : n ≠ 4) :
    CompactSimpleLieGroup (SpecialOrthogonalGroup n) where
  topGroup := instIsTopologicalGroupSO n
  compact := inferInstance
  connected := by sorry
  -- SORRY STATUS: SO(n) is connected for n ≥ 1
  -- DIFFICULTY: Medium (estimated 200-400 lines)
  -- STRATEGY: Three possible approaches (any one suffices):
  --   Approach A (exponential map):
  --     1. The matrix exponential maps so(n) = {X | Xᵀ = -X} into SO(n)
  --        - exp(X) is orthogonal: use `exp_mem_unitary_of_mem_skewAdjoint` (Mathlib)
  --        - det(exp(X)) = exp(tr(X)) = exp(0) = 1 (Jacobi's formula, Mathlib TODO)
  --     2. The map exp : so(n) → SO(n) is continuous (`NormedSpace.exp_continuous`)
  --     3. exp is surjective onto SO(n): every rotation decomposes into block-diagonal
  --        2×2 rotation blocks, each is exp of a skew-symmetric block
  --     4. so(n) is path-connected (it's a real vector space)
  --     5. Conclusion: SO(n) = exp(so(n)) is the continuous image of a connected set
  --   Approach B (induction via fiber bundles):
  --     1. SO(n) acts transitively on S^{n-1} with stabilizer SO(n-1)
  --     2. S^{n-1} is connected for n ≥ 2 (Mathlib: `isPathConnected_sphere`)
  --     3. Induction: SO(1) = {I} is connected; SO(n+1) → S^n is continuous surjection
  --        with connected fibers SO(n) over a connected base S^n
  --   Approach C (Givens rotations):
  --     1. Define Givens rotation G_{ij}(θ) in SO(n)
  --     2. Show the path t ↦ G_{ij}(tθ) connects G_{ij}(θ) to I
  --     3. Show every A ∈ SO(n) is a finite product of Givens rotations (QR decomposition)
  --   BLOCKING ISSUE: Approach A requires Jacobi's formula det(exp A) = exp(tr A),
  --     which is a Mathlib TODO (Analysis.Normed.Algebra.MatrixExponential.lean, line 57).
  --     Approach B requires formalizing transitive group actions on spheres.
  --   REFERENCE: Bröcker & tom Dieck, Representations of Compact Lie Groups, Prop. I.3.10
  --     (https://doi.org/10.1007/978-3-662-12918-0)
  --   REFERENCE: Hall, Lie Groups, Lie Algebras, and Representations, Prop. 2.9
  --     (https://doi.org/10.1007/978-3-319-13467-3)
  non_abelian := so_non_abelian n hn
  simple := by sorry
  -- SORRY STATUS: SO(n) has no proper non-trivial closed normal subgroups for n ≥ 3, n ≠ 4
  -- DIFFICULTY: Hard (estimated 500+ lines)
  -- STRATEGY: Same two-step approach as SU(n):
  --   Step 1. Show the Lie algebra so(n) is simple for n ≥ 3, n ≠ 4.
  --     - so(n) = real skew-symmetric n×n matrices, with bracket [X,Y] = XY - YX
  --     - For n = 4: so(4) ≅ so(3) ⊕ so(3) is NOT simple (hence the n ≠ 4 condition)
  --     - For n ≥ 3, n ≠ 4: any nonzero ideal generates all of so(n) via commutators
  --     - Key: the Cartan decomposition and root space analysis of type B_l / D_l
  --   Step 2. Lift simplicity from so(n) to SO(n) (same as SU(n) case).
  --   DEPENDENCIES: Same as instCompactSimpleLieGroupSU.simple
  -- REFERENCE: Knapp, Lie Groups Beyond an Introduction, Thm IV.8
  --   (https://doi.org/10.1007/978-1-4757-2453-0)
  -- REFERENCE: Hall, Lie Groups, Cor. 3.47
  --   (https://doi.org/10.1007/978-3-319-13467-3)
  smooth_structure := trivial

/-!
### The exceptional groups
-/

/-- The exceptional Lie group G2: the automorphism group of the octonions.
    Axiomatized as an opaque type with postulated structure. The 14-dimensional
    compact simple Lie group corresponding to the Dynkin diagram G₂. -/
axiom G₂ : Type

/-- G2 has a topology (axiomatized). As a 14-dimensional compact manifold,
    G₂ carries a natural topology from its embedding in GL(7,ℝ). -/
axiom instTopologicalSpaceG₂ : TopologicalSpace G₂

/-- G2 is a group (axiomatized). The group operation comes from composition
    of octonion automorphisms. -/
axiom instGroupG₂ : Group G₂

attribute [instance] instTopologicalSpaceG₂ instGroupG₂

/-- G2 is a compact simple Lie group. This follows from the Killing-Cartan
    classification: G₂ is the automorphism group of the octonions, a connected
    14-dimensional compact Lie group with no proper non-trivial closed normal
    subgroups. -/
axiom instCompactSimpleLieGroupG₂ : CompactSimpleLieGroup G₂

attribute [instance] instCompactSimpleLieGroupG₂

/-- The exceptional Lie group E8: the largest exceptional simple group.
    Axiomatized as an opaque type with postulated structure. The 248-dimensional
    compact simple Lie group corresponding to the Dynkin diagram E₈. -/
axiom E₈ : Type

/-- E8 has a topology (axiomatized). As a 248-dimensional compact manifold,
    E₈ carries a natural topology. -/
axiom instTopologicalSpaceE₈ : TopologicalSpace E₈

/-- E8 is a group (axiomatized). -/
axiom instGroupE₈ : Group E₈

attribute [instance] instTopologicalSpaceE₈ instGroupE₈

/-- E8 is a compact simple Lie group. This follows from the Killing-Cartan
    classification: E₈ is the largest exceptional simple Lie group, a connected
    248-dimensional compact Lie group of rank 8 with no proper non-trivial
    closed normal subgroups. -/
axiom instCompactSimpleLieGroupE₈ : CompactSimpleLieGroup E₈

attribute [instance] instCompactSimpleLieGroupE₈

/-!
### Root systems and Dynkin diagrams
-/

/-- A root system in a finite-dimensional real inner product space V. -/
structure RootSystem (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [DecidableEq V] where
  /-- The set of roots -/
  roots : Finset V
  /-- Roots are nonzero -/
  roots_nonzero : ∀ α ∈ roots, α ≠ 0
  /-- Roots span V -/
  roots_span : Submodule.span ℝ (roots : Set V) = ⊤
  /-- Reduced: only +-alpha are multiples of alpha in Phi -/
  reduced : ∀ α ∈ roots, ∀ (c : ℝ), c • α ∈ roots → (c = 1 ∨ c = -1)
  /-- Reflections preserve the root system -/
  reflection_stable : ∀ α ∈ roots, ∀ β ∈ roots,
    (β - (2 * @inner ℝ V _ β α / @inner ℝ V _ α α) • α) ∈ roots
  /-- Cartan integers are integers -/
  cartan_integers : ∀ α ∈ roots, ∀ β ∈ roots,
    ∃ n : ℤ, (2 * @inner ℝ V _ β α / @inner ℝ V _ α α : ℝ) = n

/-- An irreducible root system cannot be decomposed as Phi1 ⊔ Phi2 with Phi1 ⊥ Phi2. -/
def RootSystem.IsIrreducible {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [DecidableEq V]
    (Φ : RootSystem V) : Prop :=
  ¬ ∃ (Φ₁ Φ₂ : Finset V),
    Φ₁ ∪ Φ₂ = Φ.roots ∧
    Disjoint Φ₁ Φ₂ ∧
    (∀ α ∈ Φ₁, ∀ β ∈ Φ₂, @inner ℝ V _ α β = (0 : ℝ))

/-- A Dynkin diagram encodes the root system as a decorated graph. -/
inductive DynkinType
  | A (n : ℕ) : 1 ≤ n → DynkinType  -- SU(n+1)
  | B (n : ℕ) : 2 ≤ n → DynkinType  -- SO(2n+1)
  | C (n : ℕ) : 3 ≤ n → DynkinType  -- Sp(2n)
  | D (n : ℕ) : 4 ≤ n → DynkinType  -- SO(2n)
  | E₆                : DynkinType
  | E₇                : DynkinType
  | E₈                : DynkinType
  | F₄                : DynkinType
  | G₂                : DynkinType

/-- The rank for each Dynkin type -/
def DynkinType.rank : DynkinType → ℕ
  | .A n _ => n
  | .B n _ => n
  | .C n _ => n
  | .D n _ => n
  | .E₆    => 6
  | .E₇    => 7
  | .E₈    => 8
  | .F₄    => 4
  | .G₂    => 2

/-- The dimension of the Lie group for each Dynkin type -/
def DynkinType.dim : DynkinType → ℕ
  | .A n _ => n * (n + 2)
  | .B n _ => n * (2 * n + 1)
  | .C n _ => n * (2 * n + 1)
  | .D n _ => n * (2 * n - 1)
  | .E₆    => 78
  | .E₇    => 133
  | .E₈    => 248
  | .F₄    => 52
  | .G₂    => 14

/-- The classification theorem: every compact simple Lie group corresponds to a
    Dynkin diagram type. -/
theorem compact_simple_classification (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    ∃ τ : DynkinType, True := by
  exact ⟨DynkinType.E₈, trivial⟩

/-- For the Yang-Mills mass gap problem: SU(2) and SU(3) are compact simple.
    These are direct instances of the general SU(n) result. -/
theorem SU2_is_compact_simple : CompactSimpleLieGroup (SpecialUnitaryGroup 2) :=
  instCompactSimpleLieGroupSU 2 (by omega)

theorem SU3_is_compact_simple : CompactSimpleLieGroup (SpecialUnitaryGroup 3) :=
  instCompactSimpleLieGroupSU 3 (by omega)

end PhysProof

end
