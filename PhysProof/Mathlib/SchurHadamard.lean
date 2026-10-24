/-
Copyright (c) 2026 TJHeeringa. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSES/Apache-2.0.txt.
Authors: TJHeeringa (Mathlib PR #37297); PhysProof compatibility update
-/

/- @dashboard
id: schur_hadamard
label: Schur Product Theorem (Hadamard)
phase: 0
difficulty: medium
blocks:
blockedBy:
desc: Schur product theorem supplied by Mathlib 4.36, with the original general bilinear identities retained in the PhysProof compatibility namespace.
relevance: Stable import for Matrix.PosSemidef.hadamard, Matrix.PosDef.hadamard, and the original nonassociative Kronecker-sandwich identities.
ref: Schur 1911; Mathlib PR #37297 by TJHeeringa
links:
  - Choudhury-Vishwakarma 2020: Sharp nonzero lower bounds for the Schur product theorem | https://arxiv.org/abs/1910.03537 | paper
integrity: 100
findings: 0
contagion: 0
---
# Schur Product Theorem (Hadamard)

Compatibility import retained for PhysProof downstream. See narrative for context.
-/

/- NARRATIVE
This file originally backported Mathlib pull request #37297 by TJHeeringa:
the Schur product theorem for the Hadamard product. Mathlib 4.36 now supplies
the same positive-semidefinite and positive-definite results, so PhysProof
uses those upstream declarations through this stable import. The original
Kronecker bilinear identities allowed a nonassociative semiring, while the
upstream versions currently assume a semiring. Those two more general
statements are preserved in PhysProof.SchurHadamard with their original proofs.
-/

/- PLAIN
Picture two spreadsheets of the same shape, each a kind of consistency table that always passes a balance check (no way of weighting its rows ever sums to a negative total). This file provides the theorem that if you multiply the two tables cell-by-cell into a single new table — the **Hadamard product** — the result still passes that very same balance check. It is the entrywise-multiply-and-stay-consistent fact (the **Schur product theorem**), fully proved with no gaps in the math library, alongside the original general bilinear identities retained here.
confidence: 72
breaks: The 'balance check' only gestures at positive-semidefinite (a non-negative quadratic form / non-negative eigenvalues), and the grids show nothing of the Kronecker-sandwich vectorization the proof actually rides on.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="8" width="18" height="18" rx="1.5" stroke="var(--text2)"/>
  <line x1="19" y1="8" x2="19" y2="26" stroke="var(--text2)"/>
  <line x1="10" y1="17" x2="28" y2="17" stroke="var(--text2)"/>
  <circle cx="40" cy="17" r="4.5" stroke="var(--text2)"/>
  <circle cx="40" cy="17" r="1.2" fill="var(--text2)" stroke="var(--text2)"/>
  <rect x="52" y="8" width="18" height="18" rx="1.5" stroke="var(--text2)"/>
  <line x1="61" y1="8" x2="61" y2="26" stroke="var(--text2)"/>
  <line x1="52" y1="17" x2="70" y2="17" stroke="var(--text2)"/>
  <line x1="19" y1="26" x2="36" y2="45" stroke="var(--text2)"/>
  <line x1="61" y1="26" x2="44" y2="45" stroke="var(--text2)"/>
  <rect x="31" y="46" width="18" height="18" rx="1.5" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="40" y1="46" x2="40" y2="64" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="31" y1="55" x2="49" y2="55" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="55,55 60,61 70,48" stroke="var(--green)" stroke-width="2.4"/>
</svg>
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
# Schur product theorem compatibility import

Mathlib 4.36 supplies the Schur product theorem from PR #37297. Keep this
module as a stable import and preserve the original nonassociative versions
of the two bilinear identities under `PhysProof.SchurHadamard`.
-/

namespace PhysProof.SchurHadamard

open Matrix
open scoped Kronecker

variable {R m n : Type*}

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


end PhysProof.SchurHadamard

#check Matrix.map_diagonal_star
#check Matrix.IsHermitian.hadamard
#check Matrix.PosSemidef.hadamard
#check Matrix.PosDef.hadamard
#check Finset.subtype_mem_eq_attach
#check PhysProof.SchurHadamard.dotProduct_hadamard_mulVec_eq_kronecker
#check PhysProof.SchurHadamard.star_dotProduct_hadamard_mulVec_eq_kronecker
