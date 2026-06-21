/- @dashboard
id: kronecker_mulvec
label: Kronecker–mulVec bridge
phase: 3
difficulty: easy
blocks: mermin_ghz_operator
blockedBy:
desc: The missing bridge between the Kronecker product of matrices and matrix-vector multiplication — a Kronecker product applied to a product (separable) vector factors into the per-factor matrix-vector products. In-house construction of matrix-analysis infrastructure absent from Mathlib.
relevance: Mathlib has the Kronecker product algebra (mul_kronecker_mul, smul_kronecker, …) but no lemma connecting it to mulVec — so a tensor-product operator acting on a tensor-product state cannot be evaluated factor-by-factor. This lemma supplies that bridge: (A⊗ₖB).mulVec (a⊗b) = (A.mulVec a)⊗(B.mulVec b). It is the analytic-layer infrastructure needed to compute, e.g., the GHZ-state value of the Mermin operator (each basis ket |0⟩,|1⟩ is a product vector). A small but load-bearing piece of in-house constructive linear algebra.
ref: standard tensor/Kronecker linear algebra; no Mathlib lemma exists as of v4.30
url: https://en.wikipedia.org/wiki/Kronecker_product
integrity: 100
findings: 0
contagion: 0
-/
/- NARRATIVE
Mathlib gives the Kronecker product a full algebra — it distributes, it respects
matrix multiplication (mul_kronecker_mul), it commutes with scalars — but it has no
lemma saying how a Kronecker product *acts on a vector*. That gap is exactly what
blocks evaluating a tensor-product operator on a tensor-product state: the bread
and butter of multi-qubit quantum information. This file supplies the bridge for
separable (product) vectors: applying A⊗ₖB to the vector (i,j) ↦ a i · b j gives
the vector (i,j) ↦ (A·a) i · (B·b) j. The proof is a single Fintype.sum_prod_type
split followed by recognising the double sum as a product of sums. It is small, but
it is the first plank of the analytic-layer infrastructure (matrix-vector and
operator-norm facts about Kronecker products) that the project's quantum-information
constructions need beyond the purely algebraic identities.
-/
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.Util.AssertNoSorry

open scoped Kronecker

namespace PhysProof.Analysis.Matrix

/-- **The Kronecker–`mulVec` bridge.** A Kronecker product of matrices applied to a
*product* (separable) vector factors into the per-factor matrix-vector products:
`(A ⊗ₖ B).mulVec (fun (i,j) ↦ a i * b j) = fun (i,j) ↦ (A.mulVec a) i * (B.mulVec b) j`.
This is the matrix-vector analogue of `mul_kronecker_mul`, absent from Mathlib. -/
theorem mulVec_kronecker_prod {m n : Type*} [Fintype m] [Fintype n]
    {R : Type*} [CommSemiring R]
    (A : Matrix m m R) (B : Matrix n n R) (a : m → R) (b : n → R) :
    (A ⊗ₖ B).mulVec (fun p => a p.1 * b p.2)
      = fun p => (A.mulVec a) p.1 * (B.mulVec b) p.2 := by
  ext ⟨i, k⟩
  simp only [Matrix.mulVec, dotProduct, Matrix.kronecker_apply,
             Fintype.sum_prod_type]
  rw [Finset.sum_mul_sum]
  exact Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun l _ => by ring

assert_no_sorry mulVec_kronecker_prod

end PhysProof.Analysis.Matrix
