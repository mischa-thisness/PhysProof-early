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

/- PLAIN
Imagine two separate machines, each turning its own dial, and a giant combined machine that turns both dials at once. This file proves you get the same answer two ways: run the single **combined machine**, or run each small machine on its own dial and then **glue** the two results together. It is the bookkeeping rule that lets you understand a big interleaved system by understanding its independent parts one at a time.
confidence: 80
breaks: Metaphor hides that the rule only holds for separable (unentangled) product inputs, and that the machines act linearly, not as arbitrary dial-turners.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="9" cy="40" r="3" stroke="var(--text2)"/>
  <line x1="11" y1="38" x2="31" y2="22" stroke="var(--text2)"/>
  <rect x="30" y="9" width="20" height="12" rx="1.5" stroke="var(--text2)"/>
  <line x1="50" y1="21" x2="62" y2="37" stroke="var(--text2)"/>
  <line x1="11" y1="42" x2="31" y2="60" stroke="var(--text2)"/>
  <rect x="31" y="52" width="15" height="9" rx="1.5" stroke="var(--text2)"/>
  <rect x="31" y="64" width="15" height="9" rx="1.5" stroke="var(--text2)"/>
  <line x1="46" y1="62" x2="62" y2="43" stroke="var(--text2)"/>
  <circle cx="68" cy="40" r="7" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="63.2" y1="35.2" x2="72.8" y2="44.8" stroke="var(--green)"/>
  <line x1="72.8" y1="35.2" x2="63.2" y2="44.8" stroke="var(--green)"/>
</svg>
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
