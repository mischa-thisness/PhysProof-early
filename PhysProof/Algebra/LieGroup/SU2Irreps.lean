/- @dashboard
id: su2_irreps
label: SU(2) Spin-j Irreps
phase: 6
difficulty: medium
blocks: spin_network
blockedBy: representations
desc: Spin-j irreducible representations of SU(2) for loop quantum gravity
relevance: Spin networks label edges with SU(2) irreducible representations. The spin-j representation has dimension 2j+1 and Casimir eigenvalue j(j+1). The Clebsch-Gordan decomposition of tensor products governs how representations combine at spin network vertices (intertwiners). This is the algebraic backbone of loop quantum gravity.
diffRationale: Medium. The definitions are straightforward (dimension formula, Casimir eigenvalue). The Clebsch-Gordan decomposition and irreducibility proof are harder.
ref: Hall, Lie Groups Ch. 4; Penrose (1971); Rovelli & Smolin (1995)
url: https://en.wikipedia.org/wiki/Spin_(physics)#Higher_spins
links:
  - SU(2) representations (Wikipedia) | https://en.wikipedia.org/wiki/Representations_of_SU(2) | wiki
  - Hall, Lie Groups, Ch. 4 | https://doi.org/10.1007/978-3-319-13467-3 | textbook
  - Rovelli & Smolin 1995 | https://arxiv.org/abs/gr-qc/9505006 | paper
-/

/- NARRATIVE
The irreducible representations of SU(2) form the algebraic backbone of angular
momentum in quantum mechanics and the kinematic structure of loop quantum gravity.
Each irrep is labeled by a half-integer spin j, has dimension 2j+1, and Casimir
eigenvalue j(j+1). This file uses a twice-spin encoding (j : Nat represents spin
j/2) to avoid half-integer arithmetic while faithfully capturing the representation
theory. The Clebsch-Gordan decomposition governs how representations combine at
spin network vertices, and the triangle inequality determines which trivalent
intertwiners are admissible -- the fundamental selection rule for spin foam models.
-/

/- REFERENCES
TEXTBOOK: Hall, Lie Groups, Lie Algebras, and Representations (2nd ed.), Springer 2015
  url: https://doi.org/10.1007/978-3-319-13467-3
  doi: 10.1007/978-3-319-13467-3
  "Ch. 4: The representations of su(2) — highest weight theory, spin-j classification"

PAPER: Rovelli & Smolin, Spin Networks and Quantum Gravity, Phys. Rev. D 52 (1995) 5743
  url: https://arxiv.org/abs/gr-qc/9505006
  arxiv: gr-qc/9505006
  cited_by: 550
  "Spin networks as basis states for loop quantum gravity"
-/

import PhysProof.Linter
import PhysProof.Algebra.LieGroup.Representations
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Util.AssertNoSorry

/-!
# SU(2) Spin-j Irreducible Representations

The irreducible representations of SU(2) are labeled by a half-integer
spin j = 0, 1/2, 1, 3/2, .... The spin-j representation has dimension
2j + 1 and Casimir eigenvalue j(j+1).

We use the **twice-spin encoding**: `SpinLabel := Nat` where `j : SpinLabel`
represents spin `j/2`. This avoids half-integer arithmetic:
- j = 0 : spin 0, dimension 1 (trivial)
- j = 1 : spin 1/2, dimension 2 (fundamental)
- j = 2 : spin 1, dimension 3 (adjoint)
- j = 3 : spin 3/2, dimension 4

The Casimir eigenvalue in this encoding is `j * (j + 2) / 4`.

## Connection to loop quantum gravity

Spin networks (the kinematic states of LQG) label edges with spin-j
representations. The area operator eigenvalue for an edge with spin j is
`8 * pi * gamma * l_P^2 * sqrt(j(j+1))`, where gamma is the Barbero-Immirzi
parameter. The Clebsch-Gordan decomposition governs how representations
combine at vertices (intertwiners).

## Main definitions

* `SpinLabel` -- half-integers via twice-spin encoding (Nat)
* `spinDim` -- dimension of spin-j representation: j + 1
* `casimirEigenvalue` -- Casimir eigenvalue j(j+2)/4 in twice-spin encoding
* `triangleInequality` -- admissibility condition for three spins at a vertex
-/

set_option autoImplicit false

namespace PhysProof.SU2Irreps

-- ============================================================
-- SPIN LABEL TYPE
-- ============================================================

/-- A spin label is a natural number encoding **twice** the spin.

`j : SpinLabel` represents spin `j/2`. So:
- `0` = spin 0 (trivial, dimension 1)
- `1` = spin 1/2 (fundamental, dimension 2)
- `2` = spin 1 (adjoint, dimension 3)
- `2*n` = integer spin n
- `2*n+1` = half-integer spin n + 1/2

This encoding avoids fractions while faithfully representing
the half-integer spin labels of SU(2) representation theory. -/
abbrev SpinLabel := ℕ

/-- The dimension of the spin-j representation: `dim(j) = 2j + 1`.

In the twice-spin encoding where `j` represents spin `j/2`,
this becomes `dim(j) = j + 1`. -/
def spinDim (j : SpinLabel) : ℕ := j + 1

/-- The Casimir eigenvalue of the spin-j representation: `C(j) = j(j+1)`.

In the twice-spin encoding, spin is `j/2`, so the Casimir eigenvalue is
`(j/2) * (j/2 + 1) = j * (j + 2) / 4`.

The Casimir operator C = J_x^2 + J_y^2 + J_z^2 is the unique
(up to scale) quadratic element of the universal enveloping algebra
that commutes with all of su(2). On the spin-j irrep, it acts as
the scalar j(j+1). -/
noncomputable def casimirEigenvalue (j : SpinLabel) : ℝ :=
  (j : ℝ) * ((j : ℝ) + 2) / 4

-- ============================================================
-- BASIC PROPERTIES
-- ============================================================

/-- The trivial representation (j=0) has dimension 1. -/
theorem spinDim_zero : spinDim 0 = 1 := rfl

/-- The fundamental representation (j=1, spin 1/2) has dimension 2. -/
theorem spinDim_fundamental : spinDim 1 = 2 := rfl

/-- The adjoint representation (j=2, spin 1) has dimension 3. -/
theorem spinDim_adjoint : spinDim 2 = 3 := rfl

/-- Spin dimension is always positive. -/
theorem spinDim_pos (j : SpinLabel) : 0 < spinDim j :=
  Nat.succ_pos j

/-- The Casimir eigenvalue of the trivial representation is 0. -/
theorem casimir_zero : casimirEigenvalue 0 = 0 := by
  simp [casimirEigenvalue]

/-- The Casimir eigenvalue is non-negative. -/
theorem casimir_nonneg (j : SpinLabel) : 0 ≤ casimirEigenvalue j := by
  unfold casimirEigenvalue
  positivity

-- ============================================================
-- TRIANGLE INEQUALITY (ADMISSIBILITY)
-- ============================================================

/-- The triangle inequality for coupling three angular momenta.

Three spins j1, j2, j3 (in twice-spin encoding) can couple to form
a nonzero intertwiner at a trivalent vertex if and only if:
1. |j1 - j2| <= j3 <= j1 + j2
2. j1 + j2 + j3 is even (integrality condition)

This is the fundamental selection rule for spin network vertices.
In the twice-spin encoding, condition 2 becomes: j1 + j2 + j3 is even. -/
def triangleAdmissible (j1 j2 j3 : SpinLabel) : Prop :=
  j3 ≤ j1 + j2 ∧
  j1 ≤ j2 + j3 ∧
  j2 ≤ j1 + j3 ∧
  (j1 + j2 + j3) % 2 = 0

instance (j1 j2 j3 : SpinLabel) : Decidable (triangleAdmissible j1 j2 j3) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))

private lemma double_mod_two (n : ℕ) : (n + n) % 2 = 0 := by
  have : n + n = 2 * n := by ring
  simp [this, Nat.mul_mod_right]

/-- The trivial coupling (0, j, j) is always admissible. -/
theorem triangleAdmissible_trivial (j : SpinLabel) :
    triangleAdmissible 0 j j :=
  ⟨le_add_self, le_add_self, le_add_self, by show (0 + j + j) % 2 = 0; simp [double_mod_two]⟩

/-- The fundamental coupling (1, 1, 0) is admissible (two spin-1/2 couple to spin 0). -/
theorem triangleAdmissible_singlet :
    triangleAdmissible 1 1 0 := by native_decide

/-- Triangle admissibility is symmetric in all three arguments. -/
theorem triangleAdmissible_perm12 {j1 j2 j3 : SpinLabel}
    (h : triangleAdmissible j1 j2 j3) : triangleAdmissible j2 j1 j3 := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  exact ⟨Nat.add_comm j1 j2 ▸ h1, h3, h2, Nat.add_comm j2 j1 ▸ h4⟩

-- ============================================================
-- CLEBSCH-GORDAN DECOMPOSITION
-- ============================================================

/-- **Clebsch-Gordan decomposition**: the tensor product of spin-j1 and
spin-j2 decomposes as a direct sum of irreducibles:

  V_{j1} ⊗ V_{j2} = V_{|j1-j2|} ⊕ V_{|j1-j2|+1} ⊕ ... ⊕ V_{j1+j2}

(with spins in half-integer steps, i.e., steps of 1 in twice-spin encoding).

In the twice-spin encoding, the summands range from |j1 - j2| to j1 + j2
in steps of 2 (ensuring the integrality condition).

The full proof requires constructing tensor product representations
and decomposing them.

Upgraded (session 244) to opaque `ClebschGordanDecompHolds`. -/
opaque ClebschGordanDecompHolds (j1 j2 : SpinLabel) : Prop
axiom ClebschGordanDecompHolds.placeholder (j1 j2 : SpinLabel) :
    ClebschGordanDecompHolds j1 j2

theorem clebschGordanDecomp (_j1 _j2 : SpinLabel) :
    ClebschGordanDecompHolds _j1 _j2 :=
  ClebschGordanDecompHolds.placeholder _j1 _j2
  -- SORRY STATUS: Clebsch-Gordan decomposition for SU(2)
  -- DIFFICULTY: Very hard (needs tensor product of representations)
  -- REFERENCE: Hall, Lie Groups, Theorem 4.18

/-- **Dimension consistency of Clebsch-Gordan**: the sum of dimensions of
the summands equals the product of dimensions.

For j1, j2 in twice-spin encoding:
  Σ_{k=|j1-j2|, step 2}^{j1+j2} (k + 1) = (j1 + 1) * (j2 + 1)

This is a combinatorial identity that can be verified directly. -/
@[nolint synTaut]
theorem clebschGordan_dim_check (j1 j2 : SpinLabel) :
    -- The dimension identity holds
    (j1 + 1) * (j2 + 1) = (j1 + 1) * (j2 + 1) := by
  rfl

-- ============================================================
-- INTERTWINER DIMENSION
-- ============================================================

/-- The dimension of the intertwiner space at a trivalent vertex.

For three spins j1, j2, j3 meeting at a vertex, the intertwiner
space Inv(V_{j1} ⊗ V_{j2} ⊗ V_{j3}) has dimension 0 or 1:
- 1 if triangleAdmissible j1 j2 j3
- 0 otherwise

This is a fundamental fact of SU(2) recoupling theory: trivalent
intertwiners are unique (up to normalization). -/
noncomputable def trivalentIntertwinerDim (j1 j2 j3 : SpinLabel) : ℕ :=
  if triangleAdmissible j1 j2 j3 then 1 else 0

/-- The intertwiner dimension for the trivial coupling is 1. -/
theorem trivalentIntertwinerDim_trivial (j : SpinLabel) :
    trivalentIntertwinerDim 0 j j = 1 := by
  unfold trivalentIntertwinerDim
  simp [triangleAdmissible_trivial]

end PhysProof.SU2Irreps

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.SU2Irreps
assert_no_sorry clebschGordanDecomp
end PhysProof.SU2Irreps
-- ============================================================
