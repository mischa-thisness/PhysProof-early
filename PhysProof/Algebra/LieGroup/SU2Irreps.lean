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

/- PLAIN
Think of each spin label as a kind of **building block** that comes in sizes 1, 2, 3, and up, and a strict rule for which three blocks may meet at a joint: no block can be longer than the other two laid end to end, like the sides of a triangle. The file proves the bookkeeping that when you combine two blocks every smaller piece is accounted for with **none left over** — exactly the grammar that lets these blocks be stitched into a network describing the shape of space. The deepest combining rule (the amber bridge) is still assumed, not yet proved.
confidence: 71
breaks: Shows the triangle-rule joint and block sizes but not that the blocks are symmetry-action representations, nor the dimension-counting bookkeeping that is the actually-proved theorem; the deep combining isomorphism (amber bridge) remains an axiom.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polygon points="16,22 64,22 40,68" stroke="var(--text2)"/>
  <line x1="40" y1="40" x2="17" y2="23" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="40" y1="40" x2="63" y2="23" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="40" y1="40" x2="40" y2="66" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="40" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="16" cy="22" r="2.5" stroke="var(--green)"/>
  <circle cx="64" cy="22" r="4" stroke="var(--green)"/>
  <circle cx="40" cy="68" r="5.5" stroke="var(--green)"/>
  <path d="M16 22 Q 40 8 64 22" stroke="var(--amber)" stroke-dasharray="3 3"/>
</svg>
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
import PhysProof.Util.AssertPureKernel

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

* `SpinLabel` -- half-integers via twice-spin encoding (`ℕ`)
* `spinDim` -- dimension of spin-`j` representation: `j + 1`
* `casimirEigenvalue` -- Casimir eigenvalue `j(j+2)/4` in twice-spin encoding
* `triangleAdmissible` -- admissibility condition for three spins at a trivalent vertex
* `twiceWeight`, `magneticWeight` -- twice-magnetic weight `2k - j` and physical
  magnetic quantum number `m = k - j/2` on `Fin (spinDim j)`
* `loweringNormSq`, `raisingNormSq` -- squared norms `‖J_- |j, m⟩‖^2` and
  `‖J_+ |j, m⟩‖^2` of the `su(2)` ladder operators on the weight basis
* `clebschGordanRange` -- admissible coupled spins in `V_{j1} ⊗ V_{j2}`
* `trivalentIntertwinerDim` -- dimension of the trivalent intertwiner space (`0` or `1`)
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

/-- The Casimir eigenvalue of the trivial representation is 0.

    Construction-tautology disclosure: definitional spot-check — `simp`
    unfolds our own `casimirEigenvalue` formula at the trivial label,
    exactly like the `spinDim_*` pins above (which escape the scanner only
    because they are named after their definition, while this one is not).
    The content is the recorded formula, not this evaluation. -/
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

/-- The fundamental coupling (1, 1, 0) is admissible (two spin-1/2 couple to spin 0).

    Trust base (s787): this was `native_decide` until session 787. The goal is a
    conjunction of three `Nat` comparisons and one `% 2` check on literals, which
    the kernel reduces directly through the `Decidable` instance above, so the
    compiled evaluator was never needed. Before the change `#print axioms` on this
    theorem returned exactly one generated `native_decide` axiom and nothing else;
    it now returns the empty list. -/
theorem triangleAdmissible_singlet :
    triangleAdmissible 1 1 0 := by decide

assert_pure_kernel triangleAdmissible_singlet

/-- Triangle admissibility is symmetric in the first two arguments. -/
theorem triangleAdmissible_perm12 {j1 j2 j3 : SpinLabel}
    (h : triangleAdmissible j1 j2 j3) : triangleAdmissible j2 j1 j3 := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  exact ⟨Nat.add_comm j1 j2 ▸ h1, h3, h2, Nat.add_comm j2 j1 ▸ h4⟩

/-- Triangle admissibility is symmetric in the last two arguments. -/
theorem triangleAdmissible_perm23 {j1 j2 j3 : SpinLabel}
    (h : triangleAdmissible j1 j2 j3) : triangleAdmissible j1 j3 j2 := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  unfold triangleAdmissible SpinLabel at *
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- Triangle admissibility is symmetric in the first and third arguments. -/
theorem triangleAdmissible_perm13 {j1 j2 j3 : SpinLabel}
    (h : triangleAdmissible j1 j2 j3) : triangleAdmissible j3 j2 j1 := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  unfold triangleAdmissible SpinLabel at *
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- Triangle admissibility is invariant under cyclic permutation of all three spins. -/
theorem triangleAdmissible_rot {j1 j2 j3 : SpinLabel}
    (h : triangleAdmissible j1 j2 j3) : triangleAdmissible j2 j3 j1 :=
  triangleAdmissible_perm23 (triangleAdmissible_perm12 h)

-- ============================================================
-- WEIGHT SPACE AND MAGNETIC QUANTUM NUMBERS
-- ============================================================

/-- The lowest-weight basis index `k = 0` in the spin-`j` representation
(corresponding to magnetic weight `m = -j/2`). -/
def lowestWeightIdx (j : SpinLabel) : Fin (spinDim j) :=
  ⟨0, spinDim_pos j⟩

/-- The highest-weight basis index `k = j` in the spin-`j` representation
(corresponding to magnetic weight `m = +j/2`). -/
def highestWeightIdx (j : SpinLabel) : Fin (spinDim j) :=
  ⟨j, Nat.lt_succ_self j⟩

/-- The **twice-magnetic quantum number** `2m ∈ {-j, -j+2, ..., +j}` of the
`k`-th weight basis state (`k ∈ {0, ..., j}`) in the spin-`j` representation:

  `twiceWeight j k = 2k - j`.

Just as `j : SpinLabel` encodes twice the total spin `2J`, `twiceWeight j k : ℤ`
encodes twice the `J_z` eigenvalue `2m`, keeping all weight-space combinatorics
and parity selection rules over `ℤ`. -/
def twiceWeight (j : SpinLabel) (k : Fin (spinDim j)) : ℤ :=
  2 * (k : ℤ) - (j : ℤ)

/-- The physical **magnetic quantum number** (`J_z` eigenvalue)
`m = k - j/2 ∈ {-j/2, -j/2 + 1, ..., +j/2}` of the `k`-th basis state in the
spin-`j` representation. -/
noncomputable def magneticWeight (j : SpinLabel) (k : Fin (spinDim j)) : ℝ :=
  ((twiceWeight j k : ℤ) : ℝ) / 2

/-- Explicit formula `magneticWeight j k = k - j / 2`. -/
theorem magneticWeight_eq (j : SpinLabel) (k : Fin (spinDim j)) :
    magneticWeight j k = (k : ℝ) - (j : ℝ) / 2 := by
  unfold magneticWeight twiceWeight
  push_cast
  ring

/-- The highest-weight state `k = j` has twice-weight `+j`. -/
theorem twiceWeight_highest (j : SpinLabel) :
    twiceWeight j ⟨j, Nat.lt_succ_self j⟩ = (j : ℤ) := by
  unfold twiceWeight
  simp only
  ring

/-- The highest-weight state `k = j` has magnetic quantum number `+j/2`. -/
theorem magneticWeight_highest (j : SpinLabel) :
    magneticWeight j ⟨j, Nat.lt_succ_self j⟩ = (j : ℝ) / 2 := by
  unfold magneticWeight
  rw [twiceWeight_highest]
  push_cast
  ring

/-- The lowest-weight state `k = 0` has twice-weight `-j`. -/
theorem twiceWeight_lowest (j : SpinLabel) :
    twiceWeight j ⟨0, spinDim_pos j⟩ = -(j : ℤ) := by
  unfold twiceWeight
  simp

/-- The lowest-weight state `k = 0` has magnetic quantum number `-j/2`. -/
theorem magneticWeight_lowest (j : SpinLabel) :
    magneticWeight j ⟨0, spinDim_pos j⟩ = -(j : ℝ) / 2 := by
  unfold magneticWeight
  rw [twiceWeight_lowest]
  push_cast
  ring

/-- `twiceWeight j` is strictly increasing with the basis index `k`. -/
theorem twiceWeight_strictMono (j : SpinLabel) :
    StrictMono (twiceWeight j) := by
  intro a b hab
  unfold twiceWeight
  have hlt : (a : ℕ) < (b : ℕ) := hab
  omega

/-- `magneticWeight j` is strictly increasing with the basis index `k`. -/
theorem magneticWeight_strictMono (j : SpinLabel) :
    StrictMono (magneticWeight j) := by
  intro a b hab
  unfold magneticWeight
  have hlt : (twiceWeight j a : ℝ) < (twiceWeight j b : ℝ) := by
    exact_mod_cast twiceWeight_strictMono j hab
  linarith

/-- Weight basis states in a spin-`j` representation have distinct twice-weights
(every weight space in an SU(2) irrep is 1-dimensional). -/
theorem twiceWeight_injective (j : SpinLabel) :
    Function.Injective (twiceWeight j) :=
  (twiceWeight_strictMono j).injective

/-- Weight basis states in a spin-`j` representation have distinct magnetic
quantum numbers (multiplicity-1 weight spectrum). -/
theorem magneticWeight_injective (j : SpinLabel) :
    Function.Injective (magneticWeight j) :=
  (magneticWeight_strictMono j).injective

/-- Every twice-weight in the spin-`j` representation lies in `[-j, +j]`. -/
theorem twiceWeight_bounds (j : SpinLabel) (k : Fin (spinDim j)) :
    -(j : ℤ) ≤ twiceWeight j k ∧ twiceWeight j k ≤ (j : ℤ) := by
  have hk : (k : ℕ) < j + 1 := k.isLt
  unfold twiceWeight
  omega

/-- Every magnetic weight in the spin-`j` representation lies in `[-j/2, +j/2]`. -/
theorem magneticWeight_bounds (j : SpinLabel) (k : Fin (spinDim j)) :
    -(j : ℝ) / 2 ≤ magneticWeight j k ∧ magneticWeight j k ≤ (j : ℝ) / 2 := by
  obtain ⟨hlo, hhi⟩ := twiceWeight_bounds j k
  have hlo' : (-(j : ℤ) : ℝ) ≤ (twiceWeight j k : ℝ) := by exact_mod_cast hlo
  have hhi' : (twiceWeight j k : ℝ) ≤ ((j : ℤ) : ℝ) := by exact_mod_cast hhi
  unfold magneticWeight
  push_cast at hlo' hhi'
  constructor <;> linarith

/-- Bound `|m| ≤ j/2` on every magnetic weight in the spin-`j` representation. -/
theorem abs_magneticWeight_le (j : SpinLabel) (k : Fin (spinDim j)) :
    |magneticWeight j k| ≤ (j : ℝ) / 2 := by
  obtain ⟨hlo, hhi⟩ := magneticWeight_bounds j k
  exact abs_le.mpr ⟨by linarith, hhi⟩

/-- **Weight parity selection rule**: every twice-weight `2m` in the spin-`j`
irrep has the same parity as `j` (`(2m - j) % 2 = 0`), reflecting the fact
that successive weights differ by `Δm = 1` (`Δ(2m) = 2`). -/
theorem twiceWeight_parity (j : SpinLabel) (k : Fin (spinDim j)) :
    (twiceWeight j k - (j : ℤ)) % 2 = 0 := by
  unfold twiceWeight
  omega

/-- **Weyl reflection symmetry of the weight spectrum**: reversing the basis
index (`k.rev`, mapping `k ↦ j - k`) negates the twice-weight `2m ↦ -2m`. -/
theorem twiceWeight_rev (j : SpinLabel) (k : Fin (spinDim j)) :
    twiceWeight j k.rev = -twiceWeight j k := by
  have hk : (k : ℕ) < j + 1 := k.isLt
  have hrev : (k.rev : ℕ) = j + 1 - ((k : ℕ) + 1) := Fin.val_rev k
  unfold twiceWeight
  omega

/-- **Weyl reflection symmetry of magnetic quantum numbers**: reversing the
basis index negates the magnetic weight `m ↦ -m`. -/
theorem magneticWeight_rev (j : SpinLabel) (k : Fin (spinDim j)) :
    magneticWeight j k.rev = -magneticWeight j k := by
  unfold magneticWeight
  rw [twiceWeight_rev]
  push_cast
  ring

private lemma sum_range_int (n : ℕ) :
    2 * ∑ k ∈ Finset.range n, (k : ℤ) = (n : ℤ) * ((n : ℤ) - 1) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, mul_add, ih]
    push_cast
    ring

private lemma sum_range_sq_int (n : ℕ) :
    6 * ∑ k ∈ Finset.range n, (k : ℤ) ^ 2 =
      (n : ℤ) * ((n : ℤ) - 1) * (2 * (n : ℤ) - 1) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, mul_add, ih]
    push_cast
    ring

/-- **Tracelessness of `J_z` (integer twice-weight form)**: the sum of all
twice-weights across the spin-`j` representation vanishes, reflecting
`su(2) = sl(2)` tracelessness `Tr(J_z) = 0`. -/
theorem sum_twiceWeight_eq_zero (j : SpinLabel) :
    ∑ k : Fin (spinDim j), twiceWeight j k = 0 := by
  have h_sum : ∑ k : Fin (spinDim j), twiceWeight j k =
      ∑ k ∈ Finset.range (j + 1), (2 * (k : ℤ) - (j : ℤ)) :=
    Fin.sum_univ_eq_sum_range (fun k : ℕ => 2 * (k : ℤ) - (j : ℤ)) (j + 1)
  rw [h_sum, Finset.sum_sub_distrib, ← Finset.mul_sum, Finset.sum_const,
      Finset.card_range, nsmul_eq_mul, sum_range_int (j + 1)]
  push_cast
  ring

/-- **Tracelessness of `J_z` (physical magnetic-weight form)**:
`∑_{m=-j/2}^{j/2} m = 0` on every spin-`j` representation. -/
theorem sum_magneticWeight_eq_zero (j : SpinLabel) :
    ∑ k : Fin (spinDim j), magneticWeight j k = 0 := by
  unfold magneticWeight
  rw [← Finset.sum_div, ← Int.cast_sum, sum_twiceWeight_eq_zero]
  simp

/-- **Quadratic weight trace identity (integer form)**:
`3 * ∑_{k=0}^j (2k - j)^2 = j * (j + 1) * (j + 2)`. -/
theorem three_mul_sum_twiceWeight_sq (j : SpinLabel) :
    3 * ∑ k : Fin (spinDim j), (twiceWeight j k) ^ 2 =
      (j : ℤ) * ((j : ℤ) + 1) * ((j : ℤ) + 2) := by
  have h_sum : ∑ k : Fin (spinDim j), (twiceWeight j k) ^ 2 =
      ∑ k ∈ Finset.range (j + 1), (2 * (k : ℤ) - (j : ℤ)) ^ 2 :=
    Fin.sum_univ_eq_sum_range (fun k : ℕ => (2 * (k : ℤ) - (j : ℤ)) ^ 2) (j + 1)
  have h_expand : ∀ k : ℕ,
      (2 * (k : ℤ) - (j : ℤ)) ^ 2 =
        4 * (k : ℤ) ^ 2 - 4 * (j : ℤ) * (k : ℤ) + (j : ℤ) ^ 2 := by
    intro k; ring
  rw [h_sum]
  simp_rw [h_expand]
  rw [Finset.sum_add_distrib, Finset.sum_sub_distrib,
      ← Finset.mul_sum, ← Finset.mul_sum,
      Finset.sum_const, Finset.card_range, nsmul_eq_mul]
  calc 3 * (4 * ∑ i ∈ Finset.range (j + 1), (i : ℤ) ^ 2 -
          4 * (j : ℤ) * ∑ i ∈ Finset.range (j + 1), (i : ℤ) +
          ((j + 1 : ℕ) : ℤ) * (j : ℤ) ^ 2)
      = 2 * (6 * ∑ i ∈ Finset.range (j + 1), (i : ℤ) ^ 2) -
          6 * (j : ℤ) * (2 * ∑ i ∈ Finset.range (j + 1), (i : ℤ)) +
          3 * ((j + 1 : ℕ) : ℤ) * (j : ℤ) ^ 2 := by ring
    _ = 2 * (((j + 1 : ℕ) : ℤ) * (((j + 1 : ℕ) : ℤ) - 1) *
          (2 * ((j + 1 : ℕ) : ℤ) - 1)) -
          6 * (j : ℤ) * (((j + 1 : ℕ) : ℤ) * (((j + 1 : ℕ) : ℤ) - 1)) +
          3 * ((j + 1 : ℕ) : ℤ) * (j : ℤ) ^ 2 := by
        rw [sum_range_sq_int (j + 1), sum_range_int (j + 1)]
    _ = (j : ℤ) * ((j : ℤ) + 1) * ((j : ℤ) + 2) := by
        push_cast
        ring

/-- **Isotropic quadratic trace identity `Tr(J_z^2) = (1/3) Tr(J^2)`**:
the sum of squared magnetic quantum numbers across the spin-`j` representation
is `(dim V_j) * C(j) / 3 = (2J + 1) J(J + 1) / 3`. -/
theorem sum_magneticWeight_sq (j : SpinLabel) :
    ∑ k : Fin (spinDim j), (magneticWeight j k) ^ 2 =
      (spinDim j : ℝ) * casimirEigenvalue j / 3 := by
  have h_term : ∀ k : Fin (spinDim j),
      (magneticWeight j k) ^ 2 = (twiceWeight j k : ℝ) ^ 2 / 4 := by
    intro k
    unfold magneticWeight
    ring
  simp_rw [h_term, ← Finset.sum_div]
  have h3 : (3 : ℝ) * ∑ k : Fin (spinDim j), (twiceWeight j k : ℝ) ^ 2 =
      (j : ℝ) * ((j : ℝ) + 1) * ((j : ℝ) + 2) := by
    exact_mod_cast three_mul_sum_twiceWeight_sq j
  have h_sum : ∑ k : Fin (spinDim j), (twiceWeight j k : ℝ) ^ 2 =
      (j : ℝ) * ((j : ℝ) + 1) * ((j : ℝ) + 2) / 3 := by
    linarith
  rw [h_sum]
  unfold spinDim casimirEigenvalue
  push_cast
  ring

-- ============================================================
-- LADDER OPERATORS AND CASIMIR DECOMPOSITION
-- ============================================================

/-- Squared norm `‖J_- |j, m⟩‖^2 = ⟨j, m| J_+ J_- |j, m⟩ = C(j) - m(m - 1)`
of the lowering operator `J_-` acting on the `k`-th weight state of the
spin-`j` representation. -/
noncomputable def loweringNormSq (j : SpinLabel) (k : Fin (spinDim j)) : ℝ :=
  casimirEigenvalue j - magneticWeight j k * (magneticWeight j k - 1)

/-- Squared norm `‖J_+ |j, m⟩‖^2 = ⟨j, m| J_- J_+ |j, m⟩ = C(j) - m(m + 1)`
of the raising operator `J_+` acting on the `k`-th weight state of the
spin-`j` representation. -/
noncomputable def raisingNormSq (j : SpinLabel) (k : Fin (spinDim j)) : ℝ :=
  casimirEigenvalue j - magneticWeight j k * (magneticWeight j k + 1)

/-- Factorized polynomial formula for the lowering operator squared norm:
`‖J_- |j, k⟩‖^2 = k * (j - k + 1)`. -/
theorem loweringNormSq_eq (j : SpinLabel) (k : Fin (spinDim j)) :
    loweringNormSq j k = (k : ℝ) * ((j : ℝ) - (k : ℝ) + 1) := by
  unfold loweringNormSq casimirEigenvalue magneticWeight twiceWeight
  push_cast
  ring

/-- Factorized polynomial formula for the raising operator squared norm:
`‖J_+ |j, k⟩‖^2 = (k + 1) * (j - k)`. -/
theorem raisingNormSq_eq (j : SpinLabel) (k : Fin (spinDim j)) :
    raisingNormSq j k = ((k : ℝ) + 1) * ((j : ℝ) - (k : ℝ)) := by
  unfold raisingNormSq casimirEigenvalue magneticWeight twiceWeight
  push_cast
  ring

/-- Hilbert-space positivity of the lowering operator norm squared:
`0 ≤ ‖J_- |j, k⟩‖^2` for every weight state `k ∈ Fin (spinDim j)`. -/
theorem loweringNormSq_nonneg (j : SpinLabel) (k : Fin (spinDim j)) :
    0 ≤ loweringNormSq j k := by
  rw [loweringNormSq_eq]
  have hk_le : (k : ℕ) ≤ j := Nat.lt_succ_iff.mp k.isLt
  have hk_le' : (k : ℝ) ≤ (j : ℝ) := Nat.cast_le.mpr hk_le
  have hk_nonneg : (0 : ℝ) ≤ (k : ℝ) := Nat.cast_nonneg k
  exact mul_nonneg hk_nonneg (by linarith)

/-- Hilbert-space positivity of the raising operator norm squared:
`0 ≤ ‖J_+ |j, k⟩‖^2` for every weight state `k ∈ Fin (spinDim j)`. -/
theorem raisingNormSq_nonneg (j : SpinLabel) (k : Fin (spinDim j)) :
    0 ≤ raisingNormSq j k := by
  rw [raisingNormSq_eq]
  have hk_le : (k : ℕ) ≤ j := Nat.lt_succ_iff.mp k.isLt
  have hk_le' : (k : ℝ) ≤ (j : ℝ) := Nat.cast_le.mpr hk_le
  have hk_pos : (0 : ℝ) ≤ (k : ℝ) + 1 := by positivity
  exact mul_nonneg hk_pos (by linarith)

/-- **Highest-weight annihilation**: the raising operator `J_+` annihilates the
highest-weight state `k = j` (`m = +j/2`). -/
theorem raisingNormSq_highest (j : SpinLabel) :
    raisingNormSq j ⟨j, Nat.lt_succ_self j⟩ = 0 := by
  rw [raisingNormSq_eq]
  simp

/-- The raising operator squared norm vanishes on a weight state `k` if and
only if `k = j` is the highest-weight state (irreducibility of the ladder chain
upward). -/
theorem raisingNormSq_eq_zero_iff (j : SpinLabel) (k : Fin (spinDim j)) :
    raisingNormSq j k = 0 ↔ (k : ℕ) = j := by
  rw [raisingNormSq_eq, mul_eq_zero]
  have hk_pos : (k : ℝ) + 1 ≠ 0 := by positivity
  simp only [hk_pos, false_or, sub_eq_zero]
  exact ⟨fun h => Nat.cast_injective h.symm, fun h => by rw [h]⟩

/-- Every non-highest weight state `k < j` has strictly positive raising norm
squared (`J_+ |j, k⟩ ≠ 0`). -/
theorem raisingNormSq_pos_of_lt (j : SpinLabel) (k : Fin (spinDim j))
    (hk : (k : ℕ) < j) : 0 < raisingNormSq j k := by
  rw [raisingNormSq_eq]
  have hk' : (k : ℝ) < (j : ℝ) := Nat.cast_lt.mpr hk
  have hk_pos : (0 : ℝ) < (k : ℝ) + 1 := by positivity
  exact mul_pos hk_pos (by linarith)

/-- **Lowest-weight annihilation**: the lowering operator `J_-` annihilates the
lowest-weight state `k = 0` (`m = -j/2`). -/
theorem loweringNormSq_lowest (j : SpinLabel) :
    loweringNormSq j ⟨0, spinDim_pos j⟩ = 0 := by
  rw [loweringNormSq_eq]
  simp

/-- The lowering operator squared norm vanishes on a weight state `k` if and
only if `k = 0` is the lowest-weight state (irreducibility of the ladder chain
downward). -/
theorem loweringNormSq_eq_zero_iff (j : SpinLabel) (k : Fin (spinDim j)) :
    loweringNormSq j k = 0 ↔ (k : ℕ) = 0 := by
  rw [loweringNormSq_eq, mul_eq_zero]
  have hk_le : (k : ℕ) ≤ j := Nat.lt_succ_iff.mp k.isLt
  have hk_le' : (k : ℝ) ≤ (j : ℝ) := Nat.cast_le.mpr hk_le
  have hfactor : (j : ℝ) - (k : ℝ) + 1 ≠ 0 := by linarith
  simp only [hfactor, or_false, Nat.cast_eq_zero]

/-- Every non-lowest weight state `0 < k` has strictly positive lowering norm
squared (`J_- |j, k⟩ ≠ 0`). -/
theorem loweringNormSq_pos_of_pos (j : SpinLabel) (k : Fin (spinDim j))
    (hk : 0 < (k : ℕ)) : 0 < loweringNormSq j k := by
  rw [loweringNormSq_eq]
  have hk_le : (k : ℕ) ≤ j := Nat.lt_succ_iff.mp k.isLt
  have hk_le' : (k : ℝ) ≤ (j : ℝ) := Nat.cast_le.mpr hk_le
  have hk' : (0 : ℝ) < (k : ℝ) := Nat.cast_pos.mpr hk
  exact mul_pos hk' (by linarith)

/-- **Weyl reflection exchanges raising and lowering norms**:
`‖J_+ |j, k.rev⟩‖^2 = ‖J_- |j, k⟩‖^2`. -/
theorem raisingNormSq_rev (j : SpinLabel) (k : Fin (spinDim j)) :
    raisingNormSq j k.rev = loweringNormSq j k := by
  unfold raisingNormSq loweringNormSq
  rw [magneticWeight_rev]
  ring

/-- **Weyl reflection exchanges lowering and raising norms**:
`‖J_- |j, k.rev⟩‖^2 = ‖J_+ |j, k⟩‖^2`. -/
theorem loweringNormSq_rev (j : SpinLabel) (k : Fin (spinDim j)) :
    loweringNormSq j k.rev = raisingNormSq j k := by
  unfold loweringNormSq raisingNormSq
  rw [magneticWeight_rev]
  ring

/-- **Ladder commutator identity `[J_+, J_-] = 2 J_z` on weight states**:
`⟨j, m| (J_+ J_- - J_- J_+) |j, m⟩ = 2m`. -/
theorem loweringNormSq_sub_raisingNormSq (j : SpinLabel) (k : Fin (spinDim j)) :
    loweringNormSq j k - raisingNormSq j k = 2 * magneticWeight j k := by
  unfold loweringNormSq raisingNormSq
  ring

/-- **Casimir decomposition identity `J^2 = J_z^2 + (J_+ J_- + J_- J_+) / 2`**
evaluated on every weight state `|j, m⟩` of the spin-`j` representation. -/
theorem casimir_decomp_on_weight (j : SpinLabel) (k : Fin (spinDim j)) :
    magneticWeight j k ^ 2 + (loweringNormSq j k + raisingNormSq j k) / 2 =
      casimirEigenvalue j := by
  unfold loweringNormSq raisingNormSq
  ring

/-- **Planar ladder trace identity `Tr(J_+ J_-) = (2/3) Tr(J^2)`**:
since `J_+ J_- = J_x^2 + J_y^2 + J_z` and `Tr(J_z) = 0`, the trace of
`loweringNormSq` across the spin-`j` irrep is `(2/3) dim(V_j) C(j)`. -/
theorem sum_loweringNormSq (j : SpinLabel) :
    ∑ k : Fin (spinDim j), loweringNormSq j k =
      2 * (spinDim j : ℝ) * casimirEigenvalue j / 3 := by
  have h_expand : ∀ k : Fin (spinDim j),
      loweringNormSq j k =
        casimirEigenvalue j - (magneticWeight j k) ^ 2 + magneticWeight j k := by
    intro k
    unfold loweringNormSq
    ring
  simp_rw [h_expand]
  rw [Finset.sum_add_distrib, Finset.sum_sub_distrib,
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      sum_magneticWeight_sq, sum_magneticWeight_eq_zero]
  ring

/-- **Planar ladder trace identity `Tr(J_- J_+) = (2/3) Tr(J^2)`**:
the trace of `raisingNormSq` across the spin-`j` irrep equals the trace of
`loweringNormSq`, namely `(2/3) dim(V_j) C(j)`. -/
theorem sum_raisingNormSq (j : SpinLabel) :
    ∑ k : Fin (spinDim j), raisingNormSq j k =
      2 * (spinDim j : ℝ) * casimirEigenvalue j / 3 := by
  have h_expand : ∀ k : Fin (spinDim j),
      raisingNormSq j k =
        casimirEigenvalue j - (magneticWeight j k) ^ 2 - magneticWeight j k := by
    intro k
    unfold raisingNormSq
    ring
  simp_rw [h_expand]
  rw [Finset.sum_sub_distrib, Finset.sum_sub_distrib,
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      sum_magneticWeight_sq, sum_magneticWeight_eq_zero]
  ring

-- ============================================================
-- CLEBSCH-GORDAN DECOMPOSITION
-- ============================================================

/- **Clebsch-Gordan decomposition** (section header).

The tensor product of spin-j1 and spin-j2 decomposes as a direct sum
of irreducibles:

  V_{j1} ⊗ V_{j2} = V_{|j1-j2|} ⊕ V_{|j1-j2|+1} ⊕ ... ⊕ V_{j1+j2}

(with spins in half-integer steps, i.e., steps of 1 in twice-spin encoding).

In the twice-spin encoding, the summands range from |j1 - j2| to j1 + j2
in steps of 2 (ensuring the integrality condition).

Session 346 iter 16 (Stream D, re-applied iter 17 after the original
iter-16 working-tree edits were lost to a `git checkout` overwrite):
the session-244 `opaque ClebschGordanDecompHolds` + `axiom .placeholder`
shape was the same vacuous opaque-as-Prop antipattern that iter 5
retired for `TruncationEigenvalueUpperBoundHolds`. Replaced here with
a concrete `def` capturing the **dimension-counting shadow** of the
full decomposition — the algebraic identity
`∑_{k ∈ range} (k + 1) = (j1 + 1) * (j2 + 1)` over the
admissible-spin range. That identity is genuinely provable
(combinatorial). The type-level isomorphism itself is not formalized: the separate opaque
`ClebschGordanEquivariantIso` below names it with no stated content, and
`clebschGordanDecomp_unconditional` asserts its inhabitation from a named axiom. -/

/-- The set of admissible-spin labels in the Clebsch-Gordan decomposition
of `V_{j1} ⊗ V_{j2}`: from `|j1 - j2|` to `j1 + j2` in steps of 2. In
twice-spin encoding, this is `{|j1-j2|, |j1-j2|+2, |j1-j2|+4, ..., j1+j2}`,
with cardinality `min(j1, j2) + 1`. -/
def clebschGordanRange (j1 j2 : SpinLabel) : Finset ℕ :=
  (Finset.range (min j1 j2 + 1)).image
    (fun i => (max j1 j2 - min j1 j2) + 2 * i)

/-- **Dimension consistency** of Clebsch-Gordan: the sum of dimensions
of the irreducible summands equals the dimension of the tensor product.

This is the algebraic shadow of the full SU(2) decomposition theorem.
Real combinatorial content (no vacuous opaque). -/
def ClebschGordanDecompHolds (j1 j2 : SpinLabel) : Prop :=
  ∑ k ∈ clebschGordanRange j1 j2, spinDim k = spinDim j1 * spinDim j2

private lemma cg_shift_inj (d : ℕ) :
    Function.Injective (fun i : ℕ => d + 2 * i) := by
  intro a b h
  simp only at h
  omega

/-- The Clebsch-Gordan decomposition of `V_{j1} ⊗ V_{j2}` has exactly
`min(j1, j2) + 1` irreducible summands. -/
theorem clebschGordanRange_card (j1 j2 : SpinLabel) :
    (clebschGordanRange j1 j2).card = min j1 j2 + 1 := by
  unfold clebschGordanRange
  rw [Finset.card_image_of_injective _ (cg_shift_inj _), Finset.card_range]

/-- The Clebsch-Gordan admissible-spin range is symmetric in `j1` and `j2`. -/
theorem clebschGordanRange_comm (j1 j2 : SpinLabel) :
    clebschGordanRange j1 j2 = clebschGordanRange j2 j1 := by
  unfold clebschGordanRange
  rw [Nat.min_comm, Nat.max_comm]

/-- **Equivalence of triangle admissibility and Clebsch-Gordan membership**:
three spins `(j1, j2, j3)` satisfy `triangleAdmissible j1 j2 j3` if and only if
`j3` appears in the Clebsch-Gordan decomposition `clebschGordanRange j1 j2` of
`V_{j1} ⊗ V_{j2}`. -/
theorem triangleAdmissible_iff_mem_clebschGordanRange (j1 j2 j3 : SpinLabel) :
    triangleAdmissible j1 j2 j3 ↔ j3 ∈ clebschGordanRange j1 j2 := by
  unfold triangleAdmissible clebschGordanRange SpinLabel
  simp only [Finset.mem_image, Finset.mem_range]
  rcases le_total j1 j2 with hle | hle
  · simp only [min_eq_left hle, max_eq_right hle]
    unfold SpinLabel at hle
    constructor
    · rintro ⟨h1, h2, h3, h4⟩
      refine ⟨(j3 - (j2 - j1)) / 2, ?_, ?_⟩ <;> omega
    · rintro ⟨i, hi, rfl⟩
      refine ⟨?_, ?_, ?_, ?_⟩ <;> omega
  · simp only [min_eq_right hle, max_eq_left hle]
    unfold SpinLabel at hle
    constructor
    · rintro ⟨h1, h2, h3, h4⟩
      refine ⟨(j3 - (j1 - j2)) / 2, ?_, ?_⟩ <;> omega
    · rintro ⟨i, hi, rfl⟩
      refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

private lemma clebschGordanRange_sum_eq (j1 j2 : SpinLabel) :
    ∑ k ∈ clebschGordanRange j1 j2, spinDim k =
      ∑ i ∈ Finset.range (min j1 j2 + 1),
        ((max j1 j2 - min j1 j2) + 2 * i + 1) := by
  unfold clebschGordanRange spinDim
  rw [Finset.sum_image (fun a _ b _ h => cg_shift_inj _ h)]

theorem clebschGordanDecomp (j1 j2 : SpinLabel) :
    ClebschGordanDecompHolds j1 j2 := by
  unfold ClebschGordanDecompHolds
  rw [clebschGordanRange_sum_eq]
  show _ = spinDim j1 * spinDim j2
  unfold spinDim
  -- Goal: ∑ i ∈ range (min+1), ((max-min) + 2i + 1) = (j1 + 1) * (j2 + 1)
  set m := min j1 j2 with hm
  set M := max j1 j2 with hM
  have h_split : ∀ i, (M - m) + 2 * i + 1 = (M - m + 1) + 2 * i := by
    intro i; ring
  simp_rw [h_split]
  rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_range,
      ← Finset.mul_sum, Finset.sum_range_id, smul_eq_mul]
  -- Now: (m+1) * (M-m+1) + 2 * ((m+1)*(m+1-1) / 2) = (j1+1)(j2+1)
  have h_min_le_max : m ≤ M := min_le_max
  -- Simplify (m+1-1) = m and use Nat divisibility for the /2.
  have h_simp : ∀ k : ℕ, 2 * ((k + 1) * (k + 1 - 1) / 2) = (k + 1) * k := by
    intro k
    simp only [Nat.add_sub_cancel]
    have h2 : 2 ∣ (k + 1) * k := by
      rcases Nat.even_or_odd k with ⟨q, hq⟩ | ⟨q, hq⟩
      · exact ⟨(k + 1) * q, by rw [hq]; ring⟩
      · exact ⟨q * k + k, by rw [hq]; ring⟩
    exact Nat.mul_div_cancel' h2
  rw [h_simp]
  -- Goal: (m+1) * (M-m+1) + (m+1) * m = (j1+1) * (j2+1)
  rcases le_total j1 j2 with hle | hle
  · have hm_eq : m = j1 := by simp [hm, min_eq_left hle]
    have hM_eq : M = j2 := by simp [hM, max_eq_right hle]
    rw [hm_eq, hM_eq]
    -- (j1+1)*(j2-j1+1) + (j1+1)*j1 = (j1+1)*(j2+1)
    have h_sub : j2 - j1 + j1 = j2 := Nat.sub_add_cancel hle
    have h_inner : j2 - j1 + 1 + j1 = j2 + 1 := by
      rw [Nat.add_right_comm, h_sub]
    calc (j1 + 1) * (j2 - j1 + 1) + (j1 + 1) * j1
        = (j1 + 1) * (j2 - j1 + 1 + j1) := by rw [← Nat.mul_add]
      _ = (j1 + 1) * (j2 + 1) := by rw [h_inner]
  · have hm_eq : m = j2 := by simp [hm, min_eq_right hle]
    have hM_eq : M = j1 := by simp [hM, max_eq_left hle]
    rw [hm_eq, hM_eq]
    -- (j2+1)*(j1-j2+1) + (j2+1)*j2 = (j1+1)*(j2+1)
    have h_sub : j1 - j2 + j2 = j1 := Nat.sub_add_cancel hle
    have h_inner : j1 - j2 + 1 + j2 = j1 + 1 := by
      rw [Nat.add_right_comm, h_sub]
    calc (j2 + 1) * (j1 - j2 + 1) + (j2 + 1) * j2
        = (j2 + 1) * (j1 - j2 + 1 + j2) := by rw [← Nat.mul_add]
      _ = (j2 + 1) * (j1 + 1) := by rw [h_inner]
      _ = (j1 + 1) * (j2 + 1) := by ring

/-- **UNCONDITIONAL Clebsch-Gordan equivariant isomorphism — OPEN.**

The genuinely-deep content of the SU(2) Clebsch-Gordan theorem is the
type-level isomorphism `V_{j1} ⊗ V_{j2} ≃ ⊕_k V_k` that intertwines
the SU(2) action on both sides. This requires the SU(2) representation
infrastructure (Wigner D-matrices, Clebsch-Gordan coefficients as
explicit unitary matrices, Schur orthogonality) — all currently absent
from Mathlib v4.30.

Stated as an opaque type for honest discharge tracking; the
`_unconditional` companion below derives inhabitation from a named
Mathlib-debt axiom (`clebschGordan_equivariant_iso_inhabited_axiom`)
keyed to the upstream gap. -/
opaque ClebschGordanEquivariantIso (j1 j2 : SpinLabel) : Type

/-- **Mathlib-debt axiom (session 394 reformulation).** Inhabitation of
the SU(2)-equivariant Clebsch-Gordan iso type for every spin pair.

Pre-394 the `clebschGordanDecomp_unconditional` companion below was a
`sorry` — but `Nonempty (opaque T)` cannot be inhabited from inside Lean
without either (a) supplying a body for the opaque type, or (b) a named
axiom witness. The verifier (session 347) flagged this as an
ARCHITECTURE-BLOCKED sorry; the honest reformulation is to declare the
inhabitation as a principled named axiom and discharge the theorem
against it (axiom-discharged is a tracked honesty bucket; sorry on an
opaque-type Nonempty conflated open content with structural blockedness).

**Mathlib referent.** Hall, *Lie Groups, Lie Algebras, and Representations*
Thm 4.18; Wigner 3j-symbol explicit construction. Mathlib v4.30 has
abstract `Representation` API (`Mathlib.RepresentationTheory.Basic`)
but no SU(2)-specific Clebsch-Gordan coefficient construction. Estimated
~500–1000 LOC if implemented in PhysProof.

**Tracking.** Listed in `mathlibDebtItems` at
`PhysProof/Axioms/MathLibDebt.lean`. Retires when Mathlib gains the SU(2)
spin-j representation infrastructure (Wigner D-matrices + CG coefficient
unitaries + Schur orthogonality), at which point `ClebschGordanEquivariantIso`
gets a concrete body and this axiom becomes a derived theorem. -/
axiom clebschGordan_equivariant_iso_inhabited_axiom (j1 j2 : SpinLabel) :
    Nonempty (ClebschGordanEquivariantIso j1 j2)

/-- **Clebsch-Gordan equivariant decomposition (axiom-held placeholder, not proved).**

Intended content: every pair of spins admits an SU(2)-equivariant
isomorphism `V_{j1} ⊗ V_{j2} ≃ ⊕_k V_k` (Hall, *Lie Groups* Thm 4.18;
Wigner 3j symbols).

The Lean statement does not encode this. `ClebschGordanEquivariantIso j1 j2`
is an opaque `Type` with no stated relation to SU(2) or its
representations, and the body applies the named Mathlib-debt axiom
`clebschGordan_equivariant_iso_inhabited_axiom`, so the Lean statement
(inhabitation of that opaque type) holds only because that axiom asserts it. "Unconditional" means only that there are no hypotheses.
The `clebschGordanVecLinearEquiv` below is a choice-based basis reindexing
and does not discharge this statement.

**Session 394 reformulation.** Pre-394 this was a `sorry` on a
`Nonempty (opaque T)` shape — flagged ARCHITECTURE-BLOCKED by the
verifier because an opaque type has no inhabitants without an axiom or
concrete body. Replaced with axiom-discharge against the named axiom
above; the honesty boundary now sits at the explicit axiom rather than a
silent sorry on an opaque Nonempty.

Companion to `clebschGordanDecomp` above (which proves the
dimension-counting shadow). -/
theorem clebschGordanDecomp_unconditional (j1 j2 : SpinLabel) :
    Nonempty (ClebschGordanEquivariantIso j1 j2) :=
  clebschGordan_equivariant_iso_inhabited_axiom j1 j2

/-- **Dimension consistency of Clebsch-Gordan**: the sum of dimensions of
the summands equals the product of dimensions.

For j1, j2 in twice-spin encoding:
  Σ_{k=|j1-j2|, step 2}^{j1+j2} (k + 1) = (j1 + 1) * (j2 + 1)

The genuine combinatorial identity, proved in `clebschGordanDecomp` above;
this is its unfolded restatement. (s581: previously a vacuous
`(j1+1)(j2+1) = (j1+1)(j2+1)` `@[nolint synTaut]` placeholder — the
reflexive-relation vacuity detector flagged the docstring-vs-type mismatch,
so it now states what the docstring always claimed.) -/
theorem clebschGordan_dim_check (j1 j2 : SpinLabel) :
    ∑ k ∈ clebschGordanRange j1 j2, spinDim k = spinDim j1 * spinDim j2 :=
  clebschGordanDecomp j1 j2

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

/-- The trivalent intertwiner dimension is 1 if and only if the third spin
belongs to the Clebsch-Gordan range of the first two spins, and 0 otherwise
(Schur's lemma + multiplicity-free Clebsch-Gordan decomposition). -/
theorem trivalentIntertwinerDim_eq_ite_mem (j1 j2 j3 : SpinLabel) :
    trivalentIntertwinerDim j1 j2 j3 =
      if j3 ∈ clebschGordanRange j1 j2 then 1 else 0 := by
  unfold trivalentIntertwinerDim
  simp only [triangleAdmissible_iff_mem_clebschGordanRange]

/-- Summing the trivalent intertwiner dimension over the Clebsch-Gordan range
of `(j1, j2)` yields the total number of coupled channels `min(j1, j2) + 1`. -/
theorem sum_trivalentIntertwinerDim_clebschGordanRange (j1 j2 : SpinLabel) :
    ∑ j3 ∈ clebschGordanRange j1 j2, trivalentIntertwinerDim j1 j2 j3 =
      min j1 j2 + 1 := by
  have h_one : ∀ j3 ∈ clebschGordanRange j1 j2,
      trivalentIntertwinerDim j1 j2 j3 = 1 := by
    intro j3 hj3
    rw [trivalentIntertwinerDim_eq_ite_mem, if_pos hj3]
  rw [Finset.sum_congr rfl h_one, Finset.sum_const, smul_eq_mul, mul_one,
      clebschGordanRange_card]

-- ============================================================
-- FALSIFIER CONTROLS (PARITY, TRIANGLE, AND UNITARITY VIOLATIONS)
-- ============================================================

/-- **Parity falsifier (fermion number conservation)**: three spin-`1/2` legs
(`j1 = j2 = j3 = 1` in twice-spin encoding) cannot form a gauge-invariant
trivalent vertex because `1 + 1 + 1 = 3` is odd (under `-I ∈ SU(2)`, the
triple tensor product picks up `(-1)^3 = -1 ≠ +1`). -/
theorem not_triangleAdmissible_three_half :
    ¬ triangleAdmissible 1 1 1 := by decide

/-- Consequently, the trivalent intertwiner space for three spin-`1/2` edges has
dimension 0. -/
theorem trivalentIntertwinerDim_three_half :
    trivalentIntertwinerDim 1 1 1 = 0 := by
  unfold trivalentIntertwinerDim
  simp [not_triangleAdmissible_three_half]

/-- **Triangle-inequality falsifier**: two spin-`1/2` legs (`j1 = j2 = 1`) and
one spin-`2` leg (`j3 = 4`) satisfy the even-sum parity condition
(`1 + 1 + 4 = 6`), but fail the triangle bound (`4 > 1 + 1`). -/
theorem not_triangleAdmissible_triangle_violated :
    ¬ triangleAdmissible 1 1 4 := by decide

/-- **Unitarity bound falsifier above highest weight**: any hypothetical state
with magnetic weight `m > j/2` in a spin-`j` representation would have strictly
negative raising norm squared `C(j) - m(m + 1) < 0`, violating Hilbert-space
positivity `‖J_+ |j, m⟩‖^2 ≥ 0`. This forces every unitary representation of
`su(2)` with Casimir `C(j)` to terminate at `m = +j/2`. -/
theorem raisingNormSq_neg_above_highest_weight (j : SpinLabel) (m : ℝ)
    (hm : (j : ℝ) / 2 < m) :
    casimirEigenvalue j - m * (m + 1) < 0 := by
  have h_fac : casimirEigenvalue j - m * (m + 1) =
      ((j : ℝ) / 2 - m) * (m + (j : ℝ) / 2 + 1) := by
    unfold casimirEigenvalue
    ring
  rw [h_fac]
  have hj : (0 : ℝ) ≤ (j : ℝ) := Nat.cast_nonneg j
  exact mul_neg_of_neg_of_pos (by linarith) (by linarith)

/-- **Unitarity bound falsifier below lowest weight**: any hypothetical state
with magnetic weight `m < -j/2` in a spin-`j` representation would have strictly
negative lowering norm squared `C(j) - m(m - 1) < 0`, violating Hilbert-space
positivity `‖J_- |j, m⟩‖^2 ≥ 0`. This forces every unitary representation of
`su(2)` with Casimir `C(j)` to terminate at `m = -j/2`. -/
theorem loweringNormSq_neg_below_lowest_weight (j : SpinLabel) (m : ℝ)
    (hm : m < -(j : ℝ) / 2) :
    casimirEigenvalue j - m * (m - 1) < 0 := by
  have h_fac : casimirEigenvalue j - m * (m - 1) =
      (m + (j : ℝ) / 2) * ((j : ℝ) / 2 - m + 1) := by
    unfold casimirEigenvalue
    ring
  rw [h_fac]
  have hj : (0 : ℝ) ≤ (j : ℝ) := Nat.cast_nonneg j
  exact mul_neg_of_neg_of_pos (by linarith) (by linarith)

/-- Stepping from `k.castSucc` to `k.succ` in `Fin (spinDim j)` increments the
twice-weight by `2`. -/
theorem twiceWeight_succ (j : SpinLabel) (k : Fin j) :
    twiceWeight j k.succ = twiceWeight j k.castSucc + 2 := by
  unfold twiceWeight
  simp only [Fin.val_succ, Fin.val_castSucc]
  push_cast
  ring

/-- Stepping from `k.castSucc` to `k.succ` in `Fin (spinDim j)` increments the
magnetic quantum number by `1` (`Δm = +1`). -/
theorem magneticWeight_succ (j : SpinLabel) (k : Fin j) :
    magneticWeight j k.succ = magneticWeight j k.castSucc + 1 := by
  unfold magneticWeight
  rw [twiceWeight_succ]
  push_cast
  ring

/-- **Hermiticity reciprocity of ladder matrix elements (`J_+† = J_-`)**:
the raising norm squared on state `k.castSucc` equals the lowering norm squared
on the target state `k.succ`. -/
theorem raisingNormSq_castSucc_eq_loweringNormSq_succ
    (j : SpinLabel) (k : Fin j) :
    raisingNormSq j k.castSucc = loweringNormSq j k.succ := by
  unfold raisingNormSq loweringNormSq casimirEigenvalue magneticWeight twiceWeight
  simp only [Fin.val_succ, Fin.val_castSucc]
  push_cast
  ring

/-- The stretched total spin `j1 + j2` always appears in the Clebsch-Gordan
decomposition `clebschGordanRange j1 j2`. -/
theorem stretched_mem_clebschGordanRange (j1 j2 : SpinLabel) :
    j1 + j2 ∈ clebschGordanRange j1 j2 := by
  rw [← triangleAdmissible_iff_mem_clebschGordanRange]
  unfold triangleAdmissible SpinLabel
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- The anti-stretched total spin `|j1 - j2| = max j1 j2 - min j1 j2` always
appears in the Clebsch-Gordan decomposition `clebschGordanRange j1 j2`. -/
theorem antistretched_mem_clebschGordanRange (j1 j2 : SpinLabel) :
    max j1 j2 - min j1 j2 ∈ clebschGordanRange j1 j2 := by
  unfold clebschGordanRange
  simp only [Finset.mem_image, Finset.mem_range]
  exact ⟨0, Nat.succ_pos _, by ring⟩

/-- **Stretched Casimir addition formula**: on the highest-spin coupled channel
`j1 + j2`, `C(j1 + j2) = C(j1) + C(j2) + 2 (j1/2)(j2/2)`, corresponding to
parallel angular-momentum alignment `J1 · J2 = +J1 J2`. -/
theorem casimirEigenvalue_add (j1 j2 : SpinLabel) :
    casimirEigenvalue (j1 + j2) =
      casimirEigenvalue j1 + casimirEigenvalue j2 + (j1 : ℝ) * (j2 : ℝ) / 2 := by
  unfold casimirEigenvalue
  push_cast
  ring

-- ============================================================
-- CONCRETE SPIN-J HILBERT SPACE, J_Z MATRIX, AND COUPLED VECTOR EQUIVALENCE
-- ============================================================

/-- Concrete basis index type `Fin (spinDim j)` for the spin-`j` carrier space
(`j + 1` magnetic basis states in twice-spin encoding). -/
abbrev SpinBasisIdx (j : SpinLabel) := Fin (spinDim j)

/-- Concrete complex spin-`j` representation vector space `SpinBasisIdx j → ℂ`
of dimension `spinDim j = j + 1`. -/
abbrev SpinVec (j : SpinLabel) := SpinBasisIdx j → ℂ

/-- Twice-magnetic quantum number `2m_z = j - 2m` in the standard physics
descending weight ordering (`m = 0` is highest weight `+j`, stepping by `-2`
down to lowest weight `-j` at `m = j`), matching the conventional diagonal
form of the Pauli matrix `σ_z = diag(+1, -1)` at `j = 1`. -/
def twiceMagWeight (j : SpinLabel) (m : SpinBasisIdx j) : ℤ :=
  (j : ℤ) - 2 * (m.val : ℤ)

/-- `twiceMagWeight` is the negation of the ascending `twiceWeight`. -/
theorem twiceMagWeight_eq_neg_twiceWeight (j : SpinLabel) (m : SpinBasisIdx j) :
    twiceMagWeight j m = -twiceWeight j m := by
  unfold twiceMagWeight twiceWeight
  ring

/-- `twiceMagWeight` coincides with `twiceWeight` composed with order reversal
`Fin.rev`. -/
theorem twiceMagWeight_eq_twiceWeight_rev (j : SpinLabel) (m : SpinBasisIdx j) :
    twiceMagWeight j m = twiceWeight j m.rev := by
  rw [twiceWeight_rev, twiceMagWeight_eq_neg_twiceWeight]

/-- At index `m = 0`, `twiceMagWeight` attains the highest weight `+j`. -/
theorem twiceMagWeight_highest (j : SpinLabel) :
    twiceMagWeight j ⟨0, spinDim_pos j⟩ = (j : ℤ) := by
  unfold twiceMagWeight
  simp

/-- At index `m = j`, `twiceMagWeight` attains the lowest weight `-j`. -/
theorem twiceMagWeight_lowest (j : SpinLabel) :
    twiceMagWeight j ⟨j, Nat.lt_succ_self j⟩ = -(j : ℤ) := by
  unfold twiceMagWeight
  simp only
  ring

/-- Reversing the basis index via `Fin.rev` negates `twiceMagWeight`. -/
theorem twiceMagWeight_rev (j : SpinLabel) (m : SpinBasisIdx j) :
    twiceMagWeight j (Fin.rev m) = -twiceMagWeight j m := by
  rw [twiceMagWeight_eq_neg_twiceWeight, twiceWeight_rev,
      twiceMagWeight_eq_neg_twiceWeight, neg_neg]

/-- Under the reversal permutation `Fin.revPerm`, `twiceMagWeight` negates:
`twiceMagWeight j (Fin.revPerm m) = -twiceMagWeight j m`. -/
theorem twiceMagWeight_revPerm (j : SpinLabel) (m : SpinBasisIdx j) :
    twiceMagWeight j (Fin.revPerm m) = -twiceMagWeight j m :=
  twiceMagWeight_rev j m

/-- `twiceMagWeight j` is strictly decreasing (`StrictAnti`) in the basis index `m`. -/
theorem twiceMagWeight_strictAnti (j : SpinLabel) :
    StrictAnti (twiceMagWeight j) := by
  intro a b hab
  unfold twiceMagWeight
  have hlt : (a : ℕ) < (b : ℕ) := hab
  omega

/-- `twiceMagWeight j` is injective: distinct basis states carry distinct magnetic weights. -/
theorem twiceMagWeight_injective (j : SpinLabel) :
    Function.Injective (twiceMagWeight j) :=
  (twiceMagWeight_strictAnti j).injective

/-- Weight-step parity identity: `(j : ℤ) - twiceMagWeight j m = 2 * m`. -/
theorem twiceMagWeight_parity (j : SpinLabel) (m : SpinBasisIdx j) :
    (j : ℤ) - twiceMagWeight j m = 2 * (m.val : ℤ) := by
  unfold twiceMagWeight
  ring

/-- Modular parity congruence: `twiceMagWeight j m ≡ j [ZMOD 2]`. -/
theorem twiceMagWeight_modEq (j : SpinLabel) (m : SpinBasisIdx j) :
    twiceMagWeight j m ≡ (j : ℤ) [ZMOD 2] := by
  rw [Int.modEq_iff_dvd]
  exact ⟨(m.val : ℤ), by unfold twiceMagWeight; ring⟩

/-- Every `twiceMagWeight` in the spin-`j` representation lies in `[-j, +j]`. -/
theorem twiceMagWeight_bounds (j : SpinLabel) (m : SpinBasisIdx j) :
    -(j : ℤ) ≤ twiceMagWeight j m ∧ twiceMagWeight j m ≤ (j : ℤ) := by
  have hm : (m : ℕ) < j + 1 := m.isLt
  unfold twiceMagWeight
  omega

/-- The sum of `twiceMagWeight j m` over all basis indices `m : SpinBasisIdx j` is zero. -/
theorem sum_twiceMagWeight_eq_zero (j : SpinLabel) :
    ∑ m : SpinBasisIdx j, twiceMagWeight j m = 0 := by
  simp_rw [twiceMagWeight_eq_neg_twiceWeight, Finset.sum_neg_distrib,
      sum_twiceWeight_eq_zero, neg_zero]

/-- Physical magnetic weight `m_z = (j - 2m) / 2 : ℝ` in descending order from
`+j/2` at `m = 0` down to `-j/2` at `m = j`. -/
noncomputable def magWeight (j : SpinLabel) (m : SpinBasisIdx j) : ℝ :=
  (twiceMagWeight j m : ℝ) / 2

/-- `magWeight` is the negation of the ascending `magneticWeight`. -/
theorem magWeight_eq_neg_magneticWeight (j : SpinLabel) (m : SpinBasisIdx j) :
    magWeight j m = -magneticWeight j m := by
  unfold magWeight magneticWeight
  rw [twiceMagWeight_eq_neg_twiceWeight]
  push_cast
  ring

/-- At `m = 0`, `magWeight` equals the highest magnetic quantum number `+j/2`. -/
theorem magWeight_highest (j : SpinLabel) :
    magWeight j ⟨0, spinDim_pos j⟩ = (j : ℝ) / 2 := by
  unfold magWeight
  rw [twiceMagWeight_highest]
  push_cast
  ring

/-- At `m = j`, `magWeight` equals the lowest magnetic quantum number `-j/2`. -/
theorem magWeight_lowest (j : SpinLabel) :
    magWeight j ⟨j, Nat.lt_succ_self j⟩ = -(j : ℝ) / 2 := by
  unfold magWeight
  rw [twiceMagWeight_lowest]
  push_cast
  ring

/-- Under `Fin.revPerm`, `magWeight` negates: `magWeight j (Fin.revPerm m) = -magWeight j m`. -/
theorem magWeight_revPerm (j : SpinLabel) (m : SpinBasisIdx j) :
    magWeight j (Fin.revPerm m) = -magWeight j m := by
  unfold magWeight
  rw [twiceMagWeight_revPerm]
  push_cast
  ring

/-- `magWeight j` is strictly decreasing (`StrictAnti`) in the basis index `m`. -/
theorem magWeight_strictAnti (j : SpinLabel) :
    StrictAnti (magWeight j) := by
  intro a b hab
  unfold magWeight
  have hlt : (twiceMagWeight j b : ℝ) < (twiceMagWeight j a : ℝ) := by
    exact_mod_cast twiceMagWeight_strictAnti j hab
  linarith

/-- `magWeight j` is injective on `SpinBasisIdx j`. -/
theorem magWeight_injective (j : SpinLabel) :
    Function.Injective (magWeight j) :=
  (magWeight_strictAnti j).injective

/-- The sum of all physical magnetic weights `magWeight j m` is zero. -/
theorem sum_magWeight_eq_zero (j : SpinLabel) :
    ∑ m : SpinBasisIdx j, magWeight j m = 0 := by
  simp_rw [magWeight_eq_neg_magneticWeight, Finset.sum_neg_distrib,
      sum_magneticWeight_eq_zero, neg_zero]

/-- The sum of squared magnetic weights `(magWeight j m)^2` equals
`(spinDim j) * casimirEigenvalue j / 3`. -/
theorem sum_magWeight_sq (j : SpinLabel) :
    ∑ m : SpinBasisIdx j, (magWeight j m) ^ 2 =
      (spinDim j : ℝ) * casimirEigenvalue j / 3 := by
  have h_sq : ∀ m : SpinBasisIdx j, (magWeight j m) ^ 2 = (magneticWeight j m) ^ 2 := by
    intro m
    rw [magWeight_eq_neg_magneticWeight, neg_sq]
  simp_rw [h_sq]
  exact sum_magneticWeight_sq j

/-- Explicit diagonal matrix of the Cartan generator `J_z` on the spin-`j`
weight basis `SpinBasisIdx j`, with diagonal entries `magWeight j m : ℂ`. -/
noncomputable def spinJzMatrix (j : SpinLabel) :
    Matrix (SpinBasisIdx j) (SpinBasisIdx j) ℂ :=
  Matrix.diagonal (fun m => (magWeight j m : ℂ))

/-- Diagonal entry of `spinJzMatrix j` at `(m, m)` is `(magWeight j m : ℂ)`. -/
theorem spinJzMatrix_apply_same (j : SpinLabel) (m : SpinBasisIdx j) :
    spinJzMatrix j m m = (magWeight j m : ℂ) :=
  Matrix.diagonal_apply_eq _ m

/-- Off-diagonal entry of `spinJzMatrix j` at `m ≠ n` vanishes. -/
theorem spinJzMatrix_apply_ne (j : SpinLabel) {m n : SpinBasisIdx j} (h : m ≠ n) :
    spinJzMatrix j m n = 0 :=
  Matrix.diagonal_apply_ne _ h

/-- The Cartan generator matrix `spinJzMatrix j` is Hermitian (`J_z† = J_z`),
since its diagonal eigenvalues are real magnetic quantum numbers. -/
theorem spinJzMatrix_isHermitian (j : SpinLabel) :
    (spinJzMatrix j).IsHermitian := by
  ext m n
  by_cases h : m = n
  · subst h
    simp [spinJzMatrix, Matrix.conjTranspose_apply, Complex.conj_ofReal]
  · simp [spinJzMatrix, Matrix.conjTranspose_apply,
        Matrix.diagonal_apply_ne _ h, Matrix.diagonal_apply_ne _ (Ne.symm h)]

/-- **Tracelessness of `spinJzMatrix j`**: `Tr(J_z) = 0` on every spin-`j`
representation, reflecting `su(2) = sl(2)`. -/
theorem trace_spinJzMatrix_eq_zero (j : SpinLabel) :
    Matrix.trace (spinJzMatrix j) = 0 := by
  unfold spinJzMatrix
  rw [Matrix.trace_diagonal, ← Complex.ofReal_sum, sum_magWeight_eq_zero,
      Complex.ofReal_zero]

/-- **Quadratic trace identity for `spinJzMatrix j`**:
`Tr(J_z^2) = (spinDim j) * C(j) / 3`. -/
theorem trace_spinJzMatrix_sq (j : SpinLabel) :
    Matrix.trace (spinJzMatrix j * spinJzMatrix j) =
      (((spinDim j : ℝ) * casimirEigenvalue j / 3 : ℝ) : ℂ) := by
  unfold spinJzMatrix
  rw [Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal]
  have h_sq : (∑ x : SpinBasisIdx j, (magWeight j x : ℂ) * (magWeight j x : ℂ)) =
      ∑ x : SpinBasisIdx j, (((magWeight j x) ^ 2 : ℝ) : ℂ) := by
    refine Finset.sum_congr rfl (fun x _ => ?_)
    push_cast
    ring
  rw [h_sq, ← Complex.ofReal_sum, sum_magWeight_sq]

/-- Concrete check at `j = 0` (trivial spin-`0` representation): `Tr(J_z) = 0`. -/
theorem trace_spinJzMatrix_zero :
    Matrix.trace (spinJzMatrix 0) = 0 :=
  trace_spinJzMatrix_eq_zero 0

/-- Concrete check at `j = 0` (spin `0`): the single eigenvalue is `0`. -/
theorem spinJzMatrix_zero_zero :
    spinJzMatrix 0 ⟨0, by decide⟩ ⟨0, by decide⟩ = 0 := by
  rw [spinJzMatrix_apply_same, magWeight_highest]
  norm_num

/-- Concrete check at `j = 1` (spin `1/2`, fundamental doublet): highest-weight
eigenvalue at `m = 0` is `+1/2`. -/
theorem spinJzMatrix_one_zero :
    spinJzMatrix 1 ⟨0, by decide⟩ ⟨0, by decide⟩ = (1 : ℂ) / 2 := by
  rw [spinJzMatrix_apply_same, magWeight_highest]
  norm_num

/-- Concrete check at `j = 1` (spin `1/2`, fundamental doublet): lowest-weight
eigenvalue at `m = 1` is `-1/2`. -/
theorem spinJzMatrix_one_one :
    spinJzMatrix 1 ⟨1, by decide⟩ ⟨1, by decide⟩ = -(1 : ℂ) / 2 := by
  rw [spinJzMatrix_apply_same, magWeight_lowest]
  norm_num

/-- Concrete check at `j = 2` (spin `1`, adjoint triplet): highest-weight
eigenvalue at `m = 0` is `+1`. -/
theorem spinJzMatrix_two_zero :
    spinJzMatrix 2 ⟨0, by decide⟩ ⟨0, by decide⟩ = 1 := by
  rw [spinJzMatrix_apply_same, magWeight_highest]
  norm_num

/-- Concrete check at `j = 2` (spin `1`, adjoint triplet): middle-weight
eigenvalue at `m = 1` is `0`. -/
theorem spinJzMatrix_two_one :
    spinJzMatrix 2 ⟨1, by decide⟩ ⟨1, by decide⟩ = 0 := by
  rw [spinJzMatrix_apply_same]
  unfold magWeight twiceMagWeight
  norm_num

/-- Concrete check at `j = 2` (spin `1`, adjoint triplet): lowest-weight
eigenvalue at `m = 2` is `-1`. -/
theorem spinJzMatrix_two_two :
    spinJzMatrix 2 ⟨2, by decide⟩ ⟨2, by decide⟩ = -1 := by
  rw [spinJzMatrix_apply_same, magWeight_lowest]
  norm_num

/-- Cardinality of the dependent sum of coupled basis indices
`Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1` equals the cardinality of the
uncoupled product basis `SpinBasisIdx j1 × SpinBasisIdx j2`. -/
theorem clebschGordanSigmaCard (j1 j2 : SpinLabel) :
    Fintype.card (Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1) =
      Fintype.card (SpinBasisIdx j1 × SpinBasisIdx j2) := by
  rw [Fintype.card_sigma, Fintype.card_prod]
  simp only [Fintype.card_fin]
  rw [Finset.sum_coe_sort (clebschGordanRange j1 j2) spinDim]
  exact clebschGordanDecomp j1 j2

/-- Equivalence between the coupled Clebsch-Gordan basis index type
`Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1` and the uncoupled product
basis index type `SpinBasisIdx j1 × SpinBasisIdx j2`. -/
noncomputable def clebschGordanSigmaEquivProd (j1 j2 : SpinLabel) :
    (Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1) ≃
      SpinBasisIdx j1 × SpinBasisIdx j2 :=
  Fintype.equivOfCardEq (clebschGordanSigmaCard j1 j2)

/-- Symmetric equivalence mapping uncoupled product basis indices
`SpinBasisIdx j1 × SpinBasisIdx j2` to coupled Clebsch-Gordan channel indices
`Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1`. -/
noncomputable def clebschGordanChannelEquiv (j1 j2 : SpinLabel) :
    SpinBasisIdx j1 × SpinBasisIdx j2 ≃
      (Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1) :=
  (clebschGordanSigmaEquivProd j1 j2).symm

/-- Choice-based `ℂ`-linear isomorphism (a reindexing of basis indices of equal
cardinality via `Fintype.equivOfCardEq`; not the Clebsch-Gordan coefficients;
no SU(2)-equivariance or weight preservation is stated or proved) between the
uncoupled two-spin tensor carrier `(SpinBasisIdx j1 × SpinBasisIdx j2 → ℂ)` and
the direct sum of coupled Clebsch-Gordan spin channels
`((Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1) → ℂ)`. -/
noncomputable def clebschGordanVecLinearEquiv (j1 j2 : SpinLabel) :
    (SpinBasisIdx j1 × SpinBasisIdx j2 → ℂ) ≃ₗ[ℂ]
      ((Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1) → ℂ) where
  toFun ψ idx := ψ (clebschGordanSigmaEquivProd j1 j2 idx)
  invFun φ p := φ ((clebschGordanSigmaEquivProd j1 j2).symm p)
  map_add' _ _ := rfl
  map_smul' _ _ := rfl
  left_inv ψ := by
    funext p
    simp
  right_inv φ := by
    funext idx
    simp

/-- Evaluation rule for `clebschGordanVecLinearEquiv` on a coupled basis index `idx`. -/
@[simp]
theorem clebschGordanVecLinearEquiv_apply (j1 j2 : SpinLabel)
    (ψ : SpinBasisIdx j1 × SpinBasisIdx j2 → ℂ)
    (idx : Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1) :
    clebschGordanVecLinearEquiv j1 j2 ψ idx =
      ψ (clebschGordanSigmaEquivProd j1 j2 idx) := rfl

/-- Evaluation rule for `(clebschGordanVecLinearEquiv j1 j2).symm` on an
uncoupled basis pair `p`. -/
@[simp]
theorem clebschGordanVecLinearEquiv_symm_apply (j1 j2 : SpinLabel)
    (φ : (Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1) → ℂ)
    (p : SpinBasisIdx j1 × SpinBasisIdx j2) :
    (clebschGordanVecLinearEquiv j1 j2).symm φ p =
      φ ((clebschGordanSigmaEquivProd j1 j2).symm p) := rfl

/-- **Inner-product preservation (`clebschGordanVecInner_eq`)**: the standard
Hermitian inner product `∑ star(ψ_i) φ_i` is preserved between the coupled
direct-sum carrier and the uncoupled product carrier under
`clebschGordanVecLinearEquiv`. -/
theorem clebschGordanVecInner_eq (j1 j2 : SpinLabel)
    (ψ φ : SpinBasisIdx j1 × SpinBasisIdx j2 → ℂ) :
    (∑ idx : (Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1),
        star (clebschGordanVecLinearEquiv j1 j2 ψ idx) *
          clebschGordanVecLinearEquiv j1 j2 φ idx) =
      ∑ p : SpinBasisIdx j1 × SpinBasisIdx j2, star (ψ p) * φ p := by
  exact Equiv.sum_comp (clebschGordanSigmaEquivProd j1 j2)
    (fun p => star (ψ p) * φ p)

/-- **Squared-norm preservation**: the `ℓ²` norm squared `∑ ‖ψ_i‖^2` is
preserved under `clebschGordanVecLinearEquiv`. -/
theorem clebschGordanVecNormSq_eq (j1 j2 : SpinLabel)
    (ψ : SpinBasisIdx j1 × SpinBasisIdx j2 → ℂ) :
    (∑ idx : (Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1),
        ‖clebschGordanVecLinearEquiv j1 j2 ψ idx‖ ^ 2) =
      ∑ p : SpinBasisIdx j1 × SpinBasisIdx j2, ‖ψ p‖ ^ 2 := by
  exact Equiv.sum_comp (clebschGordanSigmaEquivProd j1 j2)
    (fun p => ‖ψ p‖ ^ 2)

/-- **Channel-by-channel Parseval identity**: summing the squared norm over
each coupled spin channel `k ∈ clebschGordanRange j1 j2` and magnetic index
`m : SpinBasisIdx k.1` equals the double sum over uncoupled basis indices
`m1 : SpinBasisIdx j1` and `m2 : SpinBasisIdx j2`. -/
theorem clebschGordanChannelParseval (j1 j2 : SpinLabel)
    (ψ : SpinBasisIdx j1 × SpinBasisIdx j2 → ℂ) :
    (∑ k : clebschGordanRange j1 j2,
        ∑ m : SpinBasisIdx k.1,
          ‖clebschGordanVecLinearEquiv j1 j2 ψ ⟨k, m⟩‖ ^ 2) =
      ∑ m1 : SpinBasisIdx j1, ∑ m2 : SpinBasisIdx j2, ‖ψ (m1, m2)‖ ^ 2 := by
  have h1 : (∑ k : clebschGordanRange j1 j2,
      ∑ m : SpinBasisIdx k.1,
        ‖clebschGordanVecLinearEquiv j1 j2 ψ ⟨k, m⟩‖ ^ 2) =
      ∑ idx : (Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1),
        ‖clebschGordanVecLinearEquiv j1 j2 ψ idx‖ ^ 2 :=
    (Fintype.sum_sigma (f := fun idx => ‖clebschGordanVecLinearEquiv j1 j2 ψ idx‖ ^ 2)).symm
  rw [h1, clebschGordanVecNormSq_eq, Fintype.sum_prod_type]

/-- Twice-magnetic weight `2(m1 + m2)` of an uncoupled tensor-product basis state
`p = (m1, m2) ∈ SpinBasisIdx j1 × SpinBasisIdx j2` under `J_z^{(1)} ⊗ I + I ⊗ J_z^{(2)}`. -/
def uncoupledTwiceMagWeight (j1 j2 : SpinLabel)
    (p : SpinBasisIdx j1 × SpinBasisIdx j2) : ℤ :=
  twiceMagWeight j1 p.1 + twiceMagWeight j2 p.2

/-- The stretched uncoupled highest-weight state `(0, 0)` has total twice-weight
`j1 + j2`, matching the highest weight of the stretched coupled channel `j1 + j2`. -/
theorem uncoupledTwiceMagWeight_highest (j1 j2 : SpinLabel) :
    uncoupledTwiceMagWeight j1 j2 (⟨0, spinDim_pos j1⟩, ⟨0, spinDim_pos j2⟩) =
      twiceMagWeight (j1 + j2) ⟨0, spinDim_pos (j1 + j2)⟩ := by
  unfold uncoupledTwiceMagWeight
  rw [twiceMagWeight_highest, twiceMagWeight_highest, twiceMagWeight_highest]
  push_cast
  ring

/-- The sum of uncoupled twice-magnetic weights over `SpinBasisIdx j1 × SpinBasisIdx j2`
is zero (`Tr(J_z^{(1)} ⊗ I + I ⊗ J_z^{(2)}) = 0`). -/
theorem sum_uncoupledTwiceMagWeight_eq_zero (j1 j2 : SpinLabel) :
    ∑ p : SpinBasisIdx j1 × SpinBasisIdx j2, uncoupledTwiceMagWeight j1 j2 p = 0 := by
  rw [Fintype.sum_prod_type]
  unfold uncoupledTwiceMagWeight
  simp only [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, sum_twiceMagWeight_eq_zero, add_zero,
      ← Finset.smul_sum, smul_zero]

/-- The sum of coupled twice-magnetic weights over all Clebsch-Gordan channels
`Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1` is zero, matching the
uncoupled tensor-product trace. -/
theorem sum_coupledTwiceMagWeight_eq_zero (j1 j2 : SpinLabel) :
    (∑ idx : (Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1),
        twiceMagWeight idx.1.1 idx.2) = 0 := by
  rw [Fintype.sum_sigma (f := fun idx : (Σ k : clebschGordanRange j1 j2, SpinBasisIdx k.1) =>
    twiceMagWeight idx.1.1 idx.2)]
  simp [sum_twiceMagWeight_eq_zero]

-- ============================================================
-- INLINE SANITY PINS AND PURE-KERNEL VERIFICATION
-- ============================================================

#check @twiceWeight
#check @magneticWeight
#check @loweringNormSq
#check @raisingNormSq
#check @sum_magneticWeight_eq_zero
#check @sum_magneticWeight_sq
#check @loweringNormSq_sub_raisingNormSq
#check @casimir_decomp_on_weight
#check @triangleAdmissible_iff_mem_clebschGordanRange
#check @sum_trivalentIntertwinerDim_clebschGordanRange
#check @raisingNormSq_castSucc_eq_loweringNormSq_succ
#check @casimirEigenvalue_add
#check @SpinBasisIdx
#check @SpinVec
#check @twiceMagWeight
#check @twiceMagWeight_eq_neg_twiceWeight
#check @twiceMagWeight_eq_twiceWeight_rev
#check @twiceMagWeight_highest
#check @twiceMagWeight_lowest
#check @twiceMagWeight_rev
#check @twiceMagWeight_revPerm
#check @twiceMagWeight_strictAnti
#check @twiceMagWeight_injective
#check @twiceMagWeight_parity
#check @twiceMagWeight_modEq
#check @twiceMagWeight_bounds
#check @sum_twiceMagWeight_eq_zero
#check @magWeight
#check @magWeight_eq_neg_magneticWeight
#check @magWeight_highest
#check @magWeight_lowest
#check @magWeight_revPerm
#check @magWeight_strictAnti
#check @magWeight_injective
#check @sum_magWeight_eq_zero
#check @sum_magWeight_sq
#check @spinJzMatrix
#check @spinJzMatrix_apply_same
#check @spinJzMatrix_apply_ne
#check @spinJzMatrix_isHermitian
#check @trace_spinJzMatrix_eq_zero
#check @trace_spinJzMatrix_sq
#check @trace_spinJzMatrix_zero
#check @spinJzMatrix_zero_zero
#check @spinJzMatrix_one_zero
#check @spinJzMatrix_one_one
#check @spinJzMatrix_two_zero
#check @spinJzMatrix_two_one
#check @spinJzMatrix_two_two
#check @clebschGordanSigmaCard
#check @clebschGordanSigmaEquivProd
#check @clebschGordanChannelEquiv
#check @clebschGordanVecLinearEquiv
#check @clebschGordanVecLinearEquiv_apply
#check @clebschGordanVecLinearEquiv_symm_apply
#check @clebschGordanVecInner_eq
#check @clebschGordanVecNormSq_eq
#check @clebschGordanChannelParseval
#check @uncoupledTwiceMagWeight
#check @uncoupledTwiceMagWeight_highest
#check @sum_uncoupledTwiceMagWeight_eq_zero
#check @sum_coupledTwiceMagWeight_eq_zero

/-- Concrete spin-`1/2` (`j = 1`) weight check: `2m ∈ {-1, +1}`. -/
example : twiceWeight 1 ⟨0, by decide⟩ = -1 ∧
    twiceWeight 1 ⟨1, by decide⟩ = 1 := by decide

/-- Concrete spin-`1` (`j = 2`) weight check: `2m ∈ {-2, 0, +2}`. -/
example : twiceWeight 2 ⟨0, by decide⟩ = -2 ∧
    twiceWeight 2 ⟨1, by decide⟩ = 0 ∧
    twiceWeight 2 ⟨2, by decide⟩ = 2 := by decide

/-- Concrete descending `twiceMagWeight` check at `j = 1` (`+1, -1`) and
`j = 2` (`+2, 0, -2`). -/
example : twiceMagWeight 1 ⟨0, by decide⟩ = 1 ∧
    twiceMagWeight 1 ⟨1, by decide⟩ = -1 ∧
    twiceMagWeight 2 ⟨0, by decide⟩ = 2 ∧
    twiceMagWeight 2 ⟨1, by decide⟩ = 0 ∧
    twiceMagWeight 2 ⟨2, by decide⟩ = -2 := by decide

/-- Concrete spin-`1` (`j = 2`, physical `J = 1`) raising norm-squared on `m = 0`
(`k = 1`): `J(J+1) - 0 = 2`. -/
example : raisingNormSq 2 ⟨1, by decide⟩ = 2 := by
  rw [raisingNormSq_eq]
  norm_num

/-- Concrete check of `spinJzMatrix` eigenvalues at `j = 1` (`+1/2, -1/2`) and
`j = 2` (`+1, 0, -1`). -/
example : spinJzMatrix 1 ⟨0, by decide⟩ ⟨0, by decide⟩ = (1 : ℂ) / 2 ∧
    spinJzMatrix 1 ⟨1, by decide⟩ ⟨1, by decide⟩ = -(1 : ℂ) / 2 ∧
    spinJzMatrix 2 ⟨0, by decide⟩ ⟨0, by decide⟩ = 1 ∧
    spinJzMatrix 2 ⟨1, by decide⟩ ⟨1, by decide⟩ = 0 ∧
    spinJzMatrix 2 ⟨2, by decide⟩ ⟨2, by decide⟩ = -1 :=
  ⟨spinJzMatrix_one_zero, spinJzMatrix_one_one,
   spinJzMatrix_two_zero, spinJzMatrix_two_one, spinJzMatrix_two_two⟩

assert_pure_kernel spinDim_zero
assert_pure_kernel spinDim_fundamental
assert_pure_kernel spinDim_adjoint
assert_pure_kernel spinDim_pos
assert_pure_kernel casimir_zero
assert_pure_kernel casimir_nonneg
assert_pure_kernel triangleAdmissible_trivial
assert_pure_kernel triangleAdmissible_perm12
assert_pure_kernel triangleAdmissible_perm23
assert_pure_kernel triangleAdmissible_perm13
assert_pure_kernel triangleAdmissible_rot
assert_pure_kernel magneticWeight_eq
assert_pure_kernel twiceWeight_highest
assert_pure_kernel magneticWeight_highest
assert_pure_kernel twiceWeight_lowest
assert_pure_kernel magneticWeight_lowest
assert_pure_kernel twiceWeight_strictMono
assert_pure_kernel magneticWeight_strictMono
assert_pure_kernel twiceWeight_injective
assert_pure_kernel magneticWeight_injective
assert_pure_kernel twiceWeight_bounds
assert_pure_kernel magneticWeight_bounds
assert_pure_kernel abs_magneticWeight_le
assert_pure_kernel twiceWeight_parity
assert_pure_kernel twiceWeight_rev
assert_pure_kernel magneticWeight_rev
assert_pure_kernel sum_twiceWeight_eq_zero
assert_pure_kernel sum_magneticWeight_eq_zero
assert_pure_kernel three_mul_sum_twiceWeight_sq
assert_pure_kernel sum_magneticWeight_sq
assert_pure_kernel loweringNormSq_eq
assert_pure_kernel raisingNormSq_eq
assert_pure_kernel loweringNormSq_nonneg
assert_pure_kernel raisingNormSq_nonneg
assert_pure_kernel raisingNormSq_highest
assert_pure_kernel raisingNormSq_eq_zero_iff
assert_pure_kernel raisingNormSq_pos_of_lt
assert_pure_kernel loweringNormSq_lowest
assert_pure_kernel loweringNormSq_eq_zero_iff
assert_pure_kernel loweringNormSq_pos_of_pos
assert_pure_kernel raisingNormSq_rev
assert_pure_kernel loweringNormSq_rev
assert_pure_kernel loweringNormSq_sub_raisingNormSq
assert_pure_kernel casimir_decomp_on_weight
assert_pure_kernel sum_loweringNormSq
assert_pure_kernel sum_raisingNormSq
assert_pure_kernel clebschGordanRange_card
assert_pure_kernel clebschGordanRange_comm
assert_pure_kernel triangleAdmissible_iff_mem_clebschGordanRange
assert_pure_kernel clebschGordanDecomp
assert_pure_kernel clebschGordan_dim_check
assert_pure_kernel trivalentIntertwinerDim_trivial
assert_pure_kernel trivalentIntertwinerDim_eq_ite_mem
assert_pure_kernel sum_trivalentIntertwinerDim_clebschGordanRange
assert_pure_kernel not_triangleAdmissible_three_half
assert_pure_kernel trivalentIntertwinerDim_three_half
assert_pure_kernel not_triangleAdmissible_triangle_violated
assert_pure_kernel raisingNormSq_neg_above_highest_weight
assert_pure_kernel loweringNormSq_neg_below_lowest_weight
assert_pure_kernel twiceWeight_succ
assert_pure_kernel magneticWeight_succ
assert_pure_kernel raisingNormSq_castSucc_eq_loweringNormSq_succ
assert_pure_kernel stretched_mem_clebschGordanRange
assert_pure_kernel antistretched_mem_clebschGordanRange
assert_pure_kernel casimirEigenvalue_add
assert_pure_kernel SpinBasisIdx
assert_pure_kernel SpinVec
assert_pure_kernel twiceMagWeight
assert_pure_kernel twiceMagWeight_eq_neg_twiceWeight
assert_pure_kernel twiceMagWeight_eq_twiceWeight_rev
assert_pure_kernel twiceMagWeight_highest
assert_pure_kernel twiceMagWeight_lowest
assert_pure_kernel twiceMagWeight_rev
assert_pure_kernel twiceMagWeight_revPerm
assert_pure_kernel twiceMagWeight_strictAnti
assert_pure_kernel twiceMagWeight_injective
assert_pure_kernel twiceMagWeight_parity
assert_pure_kernel twiceMagWeight_modEq
assert_pure_kernel twiceMagWeight_bounds
assert_pure_kernel sum_twiceMagWeight_eq_zero
assert_pure_kernel magWeight
assert_pure_kernel magWeight_eq_neg_magneticWeight
assert_pure_kernel magWeight_highest
assert_pure_kernel magWeight_lowest
assert_pure_kernel magWeight_revPerm
assert_pure_kernel magWeight_strictAnti
assert_pure_kernel magWeight_injective
assert_pure_kernel sum_magWeight_eq_zero
assert_pure_kernel sum_magWeight_sq
assert_pure_kernel spinJzMatrix
assert_pure_kernel spinJzMatrix_apply_same
assert_pure_kernel spinJzMatrix_apply_ne
assert_pure_kernel spinJzMatrix_isHermitian
assert_pure_kernel trace_spinJzMatrix_eq_zero
assert_pure_kernel trace_spinJzMatrix_sq
assert_pure_kernel trace_spinJzMatrix_zero
assert_pure_kernel spinJzMatrix_zero_zero
assert_pure_kernel spinJzMatrix_one_zero
assert_pure_kernel spinJzMatrix_one_one
assert_pure_kernel spinJzMatrix_two_zero
assert_pure_kernel spinJzMatrix_two_one
assert_pure_kernel spinJzMatrix_two_two
assert_pure_kernel clebschGordanSigmaCard
assert_pure_kernel clebschGordanSigmaEquivProd
assert_pure_kernel clebschGordanChannelEquiv
assert_pure_kernel clebschGordanVecLinearEquiv
assert_pure_kernel clebschGordanVecLinearEquiv_apply
assert_pure_kernel clebschGordanVecLinearEquiv_symm_apply
assert_pure_kernel clebschGordanVecInner_eq
assert_pure_kernel clebschGordanVecNormSq_eq
assert_pure_kernel clebschGordanChannelParseval
assert_pure_kernel uncoupledTwiceMagWeight
assert_pure_kernel uncoupledTwiceMagWeight_highest
assert_pure_kernel sum_uncoupledTwiceMagWeight_eq_zero
assert_pure_kernel sum_coupledTwiceMagWeight_eq_zero

end PhysProof.SU2Irreps

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.SU2Irreps
assert_no_sorry clebschGordanDecomp
assert_no_sorry clebschGordanDecomp_unconditional
assert_no_sorry SpinBasisIdx
assert_no_sorry SpinVec
assert_no_sorry twiceMagWeight
assert_no_sorry twiceMagWeight_eq_neg_twiceWeight
assert_no_sorry twiceMagWeight_eq_twiceWeight_rev
assert_no_sorry twiceMagWeight_highest
assert_no_sorry twiceMagWeight_lowest
assert_no_sorry twiceMagWeight_rev
assert_no_sorry twiceMagWeight_revPerm
assert_no_sorry twiceMagWeight_strictAnti
assert_no_sorry twiceMagWeight_injective
assert_no_sorry twiceMagWeight_parity
assert_no_sorry twiceMagWeight_modEq
assert_no_sorry twiceMagWeight_bounds
assert_no_sorry sum_twiceMagWeight_eq_zero
assert_no_sorry magWeight
assert_no_sorry magWeight_eq_neg_magneticWeight
assert_no_sorry magWeight_highest
assert_no_sorry magWeight_lowest
assert_no_sorry magWeight_revPerm
assert_no_sorry magWeight_strictAnti
assert_no_sorry magWeight_injective
assert_no_sorry sum_magWeight_eq_zero
assert_no_sorry sum_magWeight_sq
assert_no_sorry spinJzMatrix
assert_no_sorry spinJzMatrix_apply_same
assert_no_sorry spinJzMatrix_apply_ne
assert_no_sorry spinJzMatrix_isHermitian
assert_no_sorry trace_spinJzMatrix_eq_zero
assert_no_sorry trace_spinJzMatrix_sq
assert_no_sorry trace_spinJzMatrix_zero
assert_no_sorry spinJzMatrix_zero_zero
assert_no_sorry spinJzMatrix_one_zero
assert_no_sorry spinJzMatrix_one_one
assert_no_sorry spinJzMatrix_two_zero
assert_no_sorry spinJzMatrix_two_one
assert_no_sorry spinJzMatrix_two_two
assert_no_sorry clebschGordanSigmaCard
assert_no_sorry clebschGordanSigmaEquivProd
assert_no_sorry clebschGordanChannelEquiv
assert_no_sorry clebschGordanVecLinearEquiv
assert_no_sorry clebschGordanVecLinearEquiv_apply
assert_no_sorry clebschGordanVecLinearEquiv_symm_apply
assert_no_sorry clebschGordanVecInner_eq
assert_no_sorry clebschGordanVecNormSq_eq
assert_no_sorry clebschGordanChannelParseval
assert_no_sorry uncoupledTwiceMagWeight
assert_no_sorry uncoupledTwiceMagWeight_highest
assert_no_sorry sum_uncoupledTwiceMagWeight_eq_zero
assert_no_sorry sum_coupledTwiceMagWeight_eq_zero
end PhysProof.SU2Irreps
-- ============================================================
