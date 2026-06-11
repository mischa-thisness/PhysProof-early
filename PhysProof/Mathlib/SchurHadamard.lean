/-
Copyright (c) 2026 TJHeeringa. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSES/Apache-2.0.txt.
Authors: TJHeeringa (Mathlib PR #37297; backported verbatim into PhysProof)
-/

/- @dashboard
id: schur_hadamard
label: Schur Product Theorem (Hadamard)
phase: 0
difficulty: medium
blocks:
blockedBy:
desc: Verbatim backport of Mathlib PR #37297 (Schur product theorem for Hadamard product). PhysProof is pinned to v4.30.0-rc1 which predates the PR.
relevance: Matrix.PosSemidef.hadamard, Matrix.PosDef.hadamard, and the Kronecker-sandwich rewrites (dotProduct_hadamard_mulVec_eq_kronecker). Will be deleted when PhysProof upgrades past PR #37297.
ref: Schur 1911; Mathlib PR #37297 by TJHeeringa
links:
  - Choudhury-Vishwakarma 2020: Sharp nonzero lower bounds for the Schur product theorem | https://arxiv.org/abs/1910.03537 | paper
integrity: 100
findings: 0
contagion: 0
---
# Schur Product Theorem (Hadamard)

Mathlib-gap backport required by PhysProof downstream. See narrative for context.
-/

/- NARRATIVE
This file is a verbatim backport of Mathlib pull request #37297 by TJHeeringa: the Schur product theorem, which states that the Hadamard (entrywise) product of two positive-semidefinite matrices is again positive semidefinite. PhysProof is pinned to Mathlib v4.30.0-rc1, which does not yet contain the PR, and the theorem is needed inline so that the PermanentPosSemidef module can reduce the permanent bound to a tensor-of-PSD-matrices argument. The canonical proof uses the vectorization of a PSD matrix M as M = sum_i (u_i u_i^*) and the identity (A circ B) = diag(vec a)^T (A otimes B) diag(vec a), turning the Hadamard product into a Kronecker sandwich between "vectorized diagonals". The backport will be deleted when PhysProof upgrades past the Mathlib pin that includes PR #37297.
-/

/- REFERENCES
PAPER: Schur, "Bemerkungen zur Theorie der beschrankten Bilinearformen mit unendlich vielen Veranderlichen", J. Reine Angew. Math. 140, 1 (1911)
  url: https://doi.org/10.1515/crll.1911.140.1
  doi: 10.1515/crll.1911.140.1
  "Original statement and proof of the Schur product theorem"

PAPER: TJHeeringa, Mathlib PR #37297 (Schur product theorem for the Hadamard product)
  url: https://github.com/leanprover-community/mathlib4/pull/37297
  "The upstream PR this file backports verbatim"

TEXTBOOK: Horn & Johnson, Matrix Analysis, 2nd ed., Cambridge (2012)
  url: https://doi.org/10.1017/CBO9781139020411
  doi: 10.1017/CBO9781139020411
  "Ch. 5: comprehensive treatment of Hadamard product and Schur theorem"
-/

import Mathlib.Analysis.Matrix.Order
import Mathlib.LinearAlgebra.Matrix.Hadamard
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.LinearAlgebra.Matrix.Vec
import Mathlib.LinearAlgebra.Matrix.PosDef

/-!
# Schur product theorem for the Hadamard product (backport of Mathlib PR #37297)

PhysProof is pinned to Mathlib `v4.30.0-rc1`, which does not yet contain
[Mathlib PR #37297](https://github.com/leanprover-community/mathlib4/pull/37297)
"Schur product theorem for Hadamard product" by TJHeeringa. This file mirrors
that PR verbatim so the result can be used inside PhysProof.

## Main results

* `Matrix.IsHermitian.hadamard` — the Hadamard product preserves Hermitian-ness.
* `Matrix.dotProduct_hadamard_mulVec_eq_kronecker` — rewrites a Hadamard
  sandwich as a Kronecker sandwich between "vectorized diagonals".
* `Matrix.star_dotProduct_hadamard_mulVec_eq_kronecker` — `star`-variant.
* `Matrix.PosSemidef.hadamard` — Schur product theorem (positive semidefinite).
* `Matrix.PosDef.hadamard` — Schur product theorem (positive definite).

Once PhysProof moves to a Mathlib pin that includes PR #37297, this file
can be deleted and every downstream import swapped to
`Mathlib.Analysis.Matrix.Order`.

## References

* Schur, J. (1911). "Bemerkungen zur Theorie der beschränkten Bilinearformen
  mit unendlich vielen Veränderlichen." *Journal für die Reine und Angewandte
  Mathematik*, 1911(140), 1–28.
-/

namespace Matrix

open scoped Kronecker ComplexOrder

variable {α R 𝕜 m n ι : Type*}

/-! ### Diagonal · map star helper -/

section MapDiagonalStar
variable [AddMonoid α] [StarAddMonoid α] [DecidableEq n]

/-- `(diagonal d).map star = diagonal (star d)`, where `star` on the right is
    the pointwise `Pi.star`. A convenience lemma used in
    `star_dotProduct_hadamard_mulVec_eq_kronecker`. -/
theorem map_diagonal_star (d : n → α) :
    (diagonal d).map (star : α → α) = diagonal (star d) :=
  diagonal_map (star_zero _)

end MapDiagonalStar

/-! ### Hadamard preserves Hermitian -/

/-- The Hadamard (entrywise) product of two Hermitian matrices is Hermitian. -/
theorem IsHermitian.hadamard [CommMonoid α] [StarMul α] {A B : Matrix n n α}
    (hA : A.IsHermitian) (hB : B.IsHermitian) : (A ⊙ B).IsHermitian := by
  rw [IsHermitian, conjTranspose_hadamard, hB.eq, hA.eq, hadamard_comm]

/-! ### Kronecker reduction identities -/

/-- A Hadamard sandwich expressed via a Kronecker sandwich between
    vectorized diagonal matrices. -/
theorem dotProduct_hadamard_mulVec_eq_kronecker
    [NonUnitalNonAssocSemiring R] [DecidableEq m] [DecidableEq n] [Fintype m] [Fintype n]
    (x : m → R) (A B : Matrix m n R) (x' : n → R) :
    x ⬝ᵥ (A ⊙ B) *ᵥ x' =
      vec (diagonal x) ⬝ᵥ (A ⊗ₖ B) *ᵥ vec (diagonal x') := by
  simp [diagonal, mulVec, dotProduct, Fintype.sum_prod_type]

/-- `star`-variant of `dotProduct_hadamard_mulVec_eq_kronecker`. -/
theorem star_dotProduct_hadamard_mulVec_eq_kronecker
    [NonUnitalNonAssocSemiring R] [StarRing R]
    [DecidableEq m] [DecidableEq n] [Fintype m] [Fintype n]
    (x : m → R) (A B : Matrix m n R) (x' : n → R) :
    star x ⬝ᵥ (A ⊙ B) *ᵥ x' =
      star (vec (diagonal x)) ⬝ᵥ (A ⊗ₖ B) *ᵥ vec (diagonal x') := by
  rw [dotProduct_hadamard_mulVec_eq_kronecker, ← map_diagonal_star, star_vec]

end Matrix

/-! ### Small Finset helper -/

namespace Finset
variable {α : Type*}

/-- Restricting a finset to its own membership predicate is defeq to its attach. -/
@[simp]
theorem subtype_mem_eq_attach (s : Finset α) [DecidablePred (· ∈ s)] :
    s.subtype (· ∈ s) = s.attach := by
  ext; simp

end Finset

/-! ### The Schur product theorem -/

namespace Matrix

open scoped Kronecker ComplexOrder

variable {𝕜 ι : Type*} [RCLike 𝕜]

/-- [**Schur product theorem**][schur1911] (positive semidefinite version): the Hadamard
    (entrywise) product of positive semidefinite matrices is positive semidefinite. -/
theorem PosSemidef.hadamard {A B : Matrix ι ι 𝕜}
    (hA : A.PosSemidef) (hB : B.PosSemidef) : (A ⊙ B).PosSemidef := by
  classical
  refine ⟨hA.isHermitian.hadamard hB.isHermitian, fun x ↦ ?_⟩
  have hAB : ((A ⊙ B).submatrix ((↑) : x.support → ι) ((↑) : x.support → ι)).PosSemidef := by
    have hAs := hA.submatrix ((↑) : x.support → ι)
    have hBs := hB.submatrix ((↑) : x.support → ι)
    rw [submatrix_hadamard, posSemidef_iff_dotProduct_mulVec]
    refine ⟨hAs.isHermitian.hadamard hBs.isHermitian, fun y ↦ ?_⟩
    rw [star_dotProduct_hadamard_mulVec_eq_kronecker]
    exact (hAs.kronecker hBs).dotProduct_mulVec_nonneg _
  simpa [Finsupp.sum, ← Finset.sum_attach x.support, ← Finset.subtype_mem_eq_attach,
    ← Finsupp.subtypeDomain_apply, ← Finsupp.support_subtypeDomain] using hAB.2 _

/-- **Schur product theorem**: the Hadamard (entrywise) product of positive definite
    matrices is positive definite. -/
theorem PosDef.hadamard {A B : Matrix ι ι 𝕜}
    (hA : A.PosDef) (hB : B.PosDef) : (A ⊙ B).PosDef := by
  classical
  refine ⟨hA.isHermitian.hadamard hB.isHermitian, fun x hx ↦ ?_⟩
  have hAB : ((A ⊙ B).submatrix ((↑) : x.support → ι) ((↑) : x.support → ι)).PosDef := by
    have hAs : (A.submatrix ((↑) : x.support → ι) ((↑) : x.support → ι)).PosDef :=
      hA.submatrix Subtype.coe_injective
    have hBs : (B.submatrix ((↑) : x.support → ι) ((↑) : x.support → ι)).PosDef :=
      hB.submatrix Subtype.coe_injective
    rw [submatrix_hadamard, posDef_iff_dotProduct_mulVec]
    refine ⟨hAs.isHermitian.hadamard hBs.isHermitian, fun y hy ↦ ?_⟩
    rw [star_dotProduct_hadamard_mulVec_eq_kronecker]
    exact (hAs.kronecker hBs).dotProduct_mulVec_pos <| by simpa
  simp_rw [RCLike.star_def, hadamard_apply, Finsupp.sum,
    ← Finset.sum_attach x.support, ← Finset.subtype_mem_eq_attach,
    ← Finsupp.subtypeDomain_apply, ← Finsupp.support_subtypeDomain]
  refine hAB.2 ?_
  simpa [← Finsupp.support_nonempty_iff] using Finsupp.support_nonempty_iff.mpr hx

end Matrix
