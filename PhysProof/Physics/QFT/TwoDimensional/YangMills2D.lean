/- @dashboard
id: yangmills_2d
label: 2D Yang-Mills
phase: 4
difficulty: medium
blocks: lattice_gap
blockedBy:
desc: 2D SU(N) Yang-Mills exact solution with closed-form mass gap
relevance: 2D YM is exactly solvable via the Migdal heat kernel formula. The partition function on a cylinder decomposes into a sum over irreducible representations weighted by exp(-g^2 C_2(R) A / 2N). The transfer matrix eigenvalues are exactly exp(-g^2 C_2(j) / 2), giving a closed-form mass gap Delta = g^2 N / 2. This validates the transfer matrix infrastructure and provides a benchmark for the constructive QFT pipeline.
diffRationale: Most definitions are direct and most proofs use standard Mathlib lemmas for exp/log. The key theorems (positivity, eigenvalue ordering, gap formula) follow from monotonicity of exp and elementary algebra on quadratic Casimir values.
integrity: 0
findings: 0
contagion: 0
ref: Eriksson (2602.0117v2), Migdal (1975), Witten (1991)
url: https://arxiv.org/abs/2602.0117v2
links:
  - Eriksson Master Map audit | https://arxiv.org/abs/2602.0117v2 | paper
  - Migdal heat kernel (1975) | https://doi.org/10.1016/0370-2693(75)90448-2 | paper
  - Witten, On quantum gauge theories in 2D (1991) | https://doi.org/10.1007/BF02100009 | paper
  - Transfer matrix method (Wikipedia) | https://en.wikipedia.org/wiki/Transfer-matrix_method_(statistical_mechanics) | wiki
  - Real.exp (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/SpecialFunctions/Exp.html | mathlib
  - Real.log (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/SpecialFunctions/Log/Basic.html | mathlib
---
# 2D Yang-Mills Theory: Exact Solution and Mass Gap

Two-dimensional Yang-Mills theory with gauge group SU(N) is exactly solvable.
This file formalizes the exact solution, providing a closed-form expression for
the mass gap that validates the transfer matrix infrastructure developed in
the constructive QFT pipeline.

## Physics background

In 2D, Yang-Mills theory has no propagating degrees of freedom (no transverse
gluons), making the theory exactly solvable. The key results are:

1. **Partition function** (Migdal 1975): On a cylinder of area A = L * T,
   Z = sum_R (dim R)^2 exp(-g^2 C_2(R) A / (2N))
   where the sum runs over irreducible representations R of SU(N).

2. **Transfer matrix eigenvalues**: The transfer matrix T propagating states
   by one time step dt has eigenvalues
   lambda_R = exp(-g^2 C_2(R) dt / 2)
   labeled by irreducible representations R.

3. **Mass gap** (= spectral gap of -log T):
   Delta = g^2/2 * (C_2(adj) - C_2(trivial)) = g^2/2 * N = g^2 N / 2

4. **SU(2) specialization**: For SU(2), representations are labeled by spin j,
   with C_2(j) = j(j+1) and dim = 2j+1. The adjoint is j=1, so
   Delta = g^2/2 * (1*2 - 0) = g^2.

## Role in PhysProof

This module serves as a **validation target** for the constructive QFT pipeline:
- The transfer matrix eigenvalues here should match the general framework in
  `PhysProof.Constructive.TransferMatrix`
- The mass gap formula validates that -log(lambda_1/lambda_0) correctly
  recovers the spectral gap
- The exact solvability means we can prove the mass gap is strictly positive
  without any sorry -- a benchmark for the full 4D proof strategy

## Main results

* `quadraticCasimir_SU2` -- C_2(j) = j(j+1) for SU(2) spin-j representation
* `transferMatrixEigenvalue_SU2` -- lambda_j = exp(-g^2 j(j+1) / 2)
* `massGap_2D_SU2` -- Delta = g^2 for SU(2)
* `massGap_2D_SUN` -- Delta = g^2 N / 2 for SU(N)
* `massGap_2D_SUN_pos` -- Delta > 0 when g > 0 and N > 0
* `transferMatrix_eigenvalue_pos` -- All eigenvalues are strictly positive
* `transferMatrix_eigenvalue_ordered` -- lambda_0 > lambda_1 for g > 0
* `transferMatrix_gap_eq_massGap` -- -log(lambda_1/lambda_0) = Delta

## References

* Migdal, "Recursion equations in gauge field theories", Phys. Lett. B 69 (1975)
* Witten, "On quantum gauge theories in two dimensions", Commun. Math. Phys. 141 (1991)
* Eriksson, "Master Map audit paper", arXiv:2602.0117v2
-/

/- NARRATIVE
Two-dimensional Yang-Mills theory with gauge group SU(N) is exactly solvable because
there are no transverse gluon degrees of freedom in 2D. The Migdal heat kernel
formula gives the partition function as a sum over irreducible representations
weighted by exp(-g^2 C_2(R) A / 2N), and the transfer matrix eigenvalues are exactly
exp(-g^2 C_2(R) / 2). The mass gap Delta = g^2 N/2 is the quadratic Casimir
difference between the adjoint and trivial representations. For SU(2), this
specializes to Delta = g^2 with representations labeled by spin j and C_2(j) = j(j+1).
This module serves as a validation target for the constructive QFT pipeline: the
exact solvability means the mass gap can be proved strictly positive without any
sorry, benchmarking the general 4D proof strategy.
-/

/- PLAIN
Imagine a staircase where the ground floor is the empty, restful state of the field and every higher step is a possible excitation. The key fact, proved here exactly, is that the very first step up is never a gentle ramp: there is always a **fixed minimum height** you must climb to leave the ground floor, and that height is the **mass gap**, equal to the coupling strength squared (times N/2 for the larger groups). The file also adds up infinitely many fainter and fainter higher steps and shows the total stays finite, approaching a ceiling.
confidence: 70
breaks: The staircase steps shrink to evoke the convergent eigenvalue echoes, but the real energy levels (Casimir j(j+1)) actually grow with each excitation and are labeled by irreducible representations the image omits.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="10,66 26,66 26,50 40,50 40,41 52,41 52,35 62,35 62,31 70,31 70,29 76,29" stroke="var(--text2)"/>
  <circle cx="14" cy="66" r="2.6" stroke="var(--text2)"/>
  <line x1="21" y1="66" x2="21" y2="50" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="21" y1="50" x2="24" y2="50" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="21" y1="66" x2="24" y2="66" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="26" cy="50" r="2.8" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="41" r="2.2" stroke="var(--text2)"/>
  <circle cx="52" cy="35" r="1.8" stroke="var(--text2)"/>
  <circle cx="62" cy="31" r="1.5" stroke="var(--text2)"/>
  <circle cx="70" cy="29" r="1.2" stroke="var(--text2)"/>
  <line x1="64" y1="27" x2="78" y2="27" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
# Enrichment metadata audit (session 647): the previous auto-enrichment had
# attached wrong scholarly metadata to several keys below (a lithium-ion
# battery DOI on Hall Prop. 6.26, a Vafa-Witten/bioRxiv pair on Witten 1991,
# an Oxford DNB DOI on Douglas & Kazakov, an infinitesimals survey on
# "Elementary analysis"). Those url/doi/arxiv/abstract/cited_by fields were
# stripped; only metadata verifiable against the dashboard header of this
# file is retained. Re-enrichment must verify title/abstract similarity
# against the PAPER key before accepting a DOI match.
PAPER: Hall, Ch. 6; Knapp, Ch. IV

PAPER: Hall, Prop. 6.26

PAPER: Hall, Ch. 6

PAPER: Elementary analysis

PAPER: Witten (1991), Section 2; standard comparison test
  url: https://doi.org/10.1007/BF02100009
  doi: 10.1007/BF02100009
  "On quantum gauge theories in two dimensions, Commun. Math. Phys. 141 (1991)"

PAPER: Elementary analysis; Mathlib Filter.Tendsto

PAPER: Douglas & Kazakov (1993); Gross & Matytsin (1995)
-/

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Data.Real.Basic
import Mathlib.Tactic
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false

noncomputable section

namespace PhysProof.TwoDimensional

/-! ## Quadratic Casimir for SU(2)

For SU(2), irreducible representations are labeled by spin j = 0, 1/2, 1, 3/2, ...
For simplicity we work with integer spins j = 0, 1, 2, ... (i.e., the adjoint
representation and its tensor powers). The quadratic Casimir is C_2(j) = j(j+1).

In the full SU(N) theory, representations are labeled by Young diagrams, but
for computing the mass gap we only need the trivial (j=0) and adjoint (j=1)
representations.
-/

/-- The quadratic Casimir operator value for the spin-j representation of SU(2).

For the spin-j representation of SU(2), the quadratic Casimir takes the value
C_2(j) = j(j + 1). The key values are:
- C_2(0) = 0 (trivial representation)
- C_2(1) = 2 (adjoint representation)
- C_2(j) grows quadratically with j

## Physics context
The quadratic Casimir determines the energy of a representation in 2D YM:
E_j = g^2 C_2(j) / 2. The mass gap is the difference E_1 - E_0. -/
def quadraticCasimir_SU2 (j : ℕ) : ℝ := (j : ℝ) * ((j : ℝ) + 1)

/-- C_2(0) = 0: the trivial representation has zero Casimir. -/
@[simp]
theorem quadraticCasimir_SU2_zero : quadraticCasimir_SU2 0 = 0 := by
  simp [quadraticCasimir_SU2]

/-- C_2(1) = 2: the adjoint representation of SU(2) has Casimir 2. -/
@[simp]
theorem quadraticCasimir_SU2_one : quadraticCasimir_SU2 1 = 2 := by
  simp [quadraticCasimir_SU2]
  ring

/-- The quadratic Casimir is nonnegative for all representations. -/
theorem quadraticCasimir_SU2_nonneg (j : ℕ) : 0 ≤ quadraticCasimir_SU2 j := by
  unfold quadraticCasimir_SU2
  positivity

/-- The quadratic Casimir is strictly positive for j >= 1. -/
theorem quadraticCasimir_SU2_pos {j : ℕ} (hj : 0 < j) : 0 < quadraticCasimir_SU2 j := by
  unfold quadraticCasimir_SU2
  apply mul_pos
  · exact Nat.cast_pos.mpr hj
  · linarith [Nat.cast_nonneg (α := ℝ) j]

/-- The quadratic Casimir is strictly monotone: j < k implies C_2(j) < C_2(k). -/
theorem quadraticCasimir_SU2_strictMono : StrictMono quadraticCasimir_SU2 := by
  intro a b hab
  unfold quadraticCasimir_SU2
  have ha : (a : ℝ) < (b : ℝ) := Nat.cast_lt.mpr hab
  nlinarith [Nat.cast_nonneg (α := ℝ) a, Nat.cast_nonneg (α := ℝ) b]

/-- The Casimir difference between adjoint and trivial: C_2(1) - C_2(0) = 2. -/
theorem casimir_gap_SU2 : quadraticCasimir_SU2 1 - quadraticCasimir_SU2 0 = 2 := by
  simp

/-- The dimension of the spin-j representation of SU(2): dim = 2j + 1. -/
def repDim_SU2 (j : ℕ) : ℕ := 2 * j + 1

@[simp]
theorem repDim_SU2_zero : repDim_SU2 0 = 1 := by simp [repDim_SU2]

@[simp]
theorem repDim_SU2_one : repDim_SU2 1 = 3 := by simp [repDim_SU2]

theorem repDim_SU2_pos (j : ℕ) : 0 < repDim_SU2 j := by
  unfold repDim_SU2; omega

/-! ## Transfer Matrix Eigenvalues

The transfer matrix for 2D SU(2) Yang-Mills has eigenvalues
  lambda_j = exp(-g^2 C_2(j) / 2)
labeled by the spin j of the irreducible representation. The largest eigenvalue
is lambda_0 = exp(0) = 1 (trivial representation), and the next is
lambda_1 = exp(-g^2) (adjoint representation).
-/

/-- Transfer matrix eigenvalue for the spin-j representation of SU(2) in 2D YM.

For coupling constant g and spin j, the eigenvalue is
  lambda_j = exp(-g^2 * C_2(j) / 2) = exp(-g^2 * j(j+1) / 2)

The transfer matrix T propagates states by one lattice time step, and its
eigenvalues encode the energy spectrum: E_j = -log(lambda_j) = g^2 j(j+1) / 2.

## Key values
- lambda_0 = exp(0) = 1 (vacuum, trivial representation)
- lambda_1 = exp(-g^2) (first excited state, adjoint representation) -/
def transferMatrixEigenvalue_SU2 (g : ℝ) (j : ℕ) : ℝ :=
  Real.exp (-(g ^ 2) * quadraticCasimir_SU2 j / 2)

/-- The vacuum eigenvalue: lambda_0 = 1 for any coupling. -/
@[simp]
theorem transferMatrixEigenvalue_SU2_trivial (g : ℝ) :
    transferMatrixEigenvalue_SU2 g 0 = 1 := by
  simp [transferMatrixEigenvalue_SU2]

/-- The adjoint eigenvalue: lambda_1 = exp(-g^2) for SU(2). -/
theorem transferMatrixEigenvalue_SU2_adjoint (g : ℝ) :
    transferMatrixEigenvalue_SU2 g 1 = Real.exp (-(g ^ 2)) := by
  simp only [transferMatrixEigenvalue_SU2, quadraticCasimir_SU2_one]
  ring_nf

/-- All transfer matrix eigenvalues are strictly positive (exp is always positive). -/
theorem transferMatrixEigenvalue_SU2_pos (g : ℝ) (j : ℕ) :
    0 < transferMatrixEigenvalue_SU2 g j := by
  exact Real.exp_pos _

/-- Transfer matrix eigenvalues are bounded above by 1 for any coupling.
This follows from exp(x) <= 1 when x <= 0, and -g^2 C_2(j) / 2 <= 0. -/
theorem transferMatrixEigenvalue_SU2_le_one (g : ℝ) (j : ℕ) :
    transferMatrixEigenvalue_SU2 g j ≤ 1 := by
  rw [transferMatrixEigenvalue_SU2, ← Real.exp_zero]
  apply Real.exp_le_exp_of_le
  apply div_nonpos_of_nonpos_of_nonneg
  · nlinarith [sq_nonneg g, quadraticCasimir_SU2_nonneg j]
  · norm_num

/-- Eigenvalue ordering: for g > 0, lambda_j is strictly decreasing in j.
The vacuum eigenvalue lambda_0 is the largest. -/
theorem transferMatrixEigenvalue_SU2_strictAnti (g : ℝ) (hg : g ≠ 0) :
    StrictAnti (transferMatrixEigenvalue_SU2 g) := by
  intro a b hab
  simp only [transferMatrixEigenvalue_SU2]
  apply Real.exp_strictMono
  apply div_lt_div_of_pos_right _ (by norm_num : (0 : ℝ) < 2)
  have hC := quadraticCasimir_SU2_strictMono hab
  nlinarith [sq_nonneg g, sq_pos_of_ne_zero hg]

/-- In particular, lambda_0 > lambda_1 when g != 0 (there is a gap). -/
theorem transferMatrixEigenvalue_SU2_gap (g : ℝ) (hg : g ≠ 0) :
    transferMatrixEigenvalue_SU2 g 1 < transferMatrixEigenvalue_SU2 g 0 :=
  transferMatrixEigenvalue_SU2_strictAnti g hg (by omega : (0 : ℕ) < 1)

/-! ## Mass Gap

The mass gap (spectral gap) is defined as the negative log of the eigenvalue ratio:
  Delta = -log(lambda_1 / lambda_0) = E_1 - E_0

For SU(2): Delta = -log(exp(-g^2) / 1) = g^2
For SU(N): Delta = g^2 * N / 2 (the Casimir of the adjoint representation of SU(N) is N)
-/

/-- The mass gap of 2D SU(2) Yang-Mills theory.

For coupling constant g, the mass gap is exactly g^2. This is the energy
difference between the vacuum (trivial rep, E_0 = 0) and the first excited
state (adjoint rep, E_1 = g^2 * C_2(1) / 2 = g^2).

## Physics significance
- This is the simplest exact mass gap in gauge theory
- Validates the transfer matrix approach: -log(lambda_1/lambda_0) = g^2
- The mass gap is proportional to g^2 (strong coupling = large gap)
- In the weak coupling limit g -> 0, the gap closes (no confinement) -/
def massGap_2D_SU2 (g : ℝ) : ℝ := g ^ 2

/-- The mass gap of 2D SU(N) Yang-Mills theory.

For coupling constant g and gauge group SU(N), the mass gap is
  Delta = g^2 * N / 2
This comes from the quadratic Casimir of the adjoint representation:
C_2(adj) = N for SU(N), and C_2(trivial) = 0, so
Delta = g^2/2 * (N - 0) = g^2 N / 2.

## Key specializations
- SU(2): Delta = g^2 (since g^2 * 2 / 2 = g^2)
- SU(3): Delta = 3g^2/2 (relevant for QCD in 2D) -/
def massGap_2D_SUN (g : ℝ) (N : ℕ) : ℝ := g ^ 2 * (N : ℝ) / 2

/-- The mass gap of SU(N) is strictly positive when g > 0 and N >= 1. -/
theorem massGap_2D_SUN_pos {g : ℝ} {N : ℕ} (hg : 0 < g) (hN : 0 < N) :
    0 < massGap_2D_SUN g N := by
  unfold massGap_2D_SUN
  apply div_pos
  · exact mul_pos (sq_pos_of_pos hg) (Nat.cast_pos.mpr hN)
  · norm_num

/-- SU(2) specialization: the general SU(N) formula gives g^2 for N = 2. -/
theorem massGap_2D_SU2_eq (g : ℝ) : massGap_2D_SUN g 2 = massGap_2D_SU2 g := by
  simp only [massGap_2D_SUN, massGap_2D_SU2]; ring

/-- The SU(2) mass gap is strictly positive when g > 0. -/
theorem massGap_2D_SU2_pos {g : ℝ} (hg : 0 < g) : 0 < massGap_2D_SU2 g := by
  rw [← massGap_2D_SU2_eq]
  exact massGap_2D_SUN_pos hg (by omega)

/-- The mass gap from eigenvalue ratio equals the mass gap formula.

The transfer matrix approach defines the mass gap as
  Delta = -log(lambda_1 / lambda_0)
where lambda_0 = 1 and lambda_1 = exp(-g^2). This gives:
  -log(exp(-g^2) / 1) = -(-g^2) = g^2 = massGap_2D_SU2 g

This theorem validates that the transfer matrix definition of the mass gap
agrees with the exact solution. -/
theorem transferMatrix_gap_eq_massGap (g : ℝ) :
    -Real.log (transferMatrixEigenvalue_SU2 g 1 / transferMatrixEigenvalue_SU2 g 0)
      = massGap_2D_SU2 g := by
  simp only [transferMatrixEigenvalue_SU2, massGap_2D_SU2,
    quadraticCasimir_SU2_zero, quadraticCasimir_SU2_one]
  simp only [mul_zero, zero_div, Real.exp_zero, div_one]
  rw [Real.log_exp]
  ring

/-- Alternative formulation: the energy of the j-th state is g^2 * C_2(j) / 2. -/
def energy_SU2 (g : ℝ) (j : ℕ) : ℝ := g ^ 2 * quadraticCasimir_SU2 j / 2

/-- The vacuum energy is zero. -/
@[simp]
theorem energy_SU2_vacuum (g : ℝ) : energy_SU2 g 0 = 0 := by
  simp [energy_SU2]

/-- The adjoint energy is g^2. -/
theorem energy_SU2_adjoint (g : ℝ) : energy_SU2 g 1 = g ^ 2 := by
  simp only [energy_SU2, quadraticCasimir_SU2_one]; ring

/-- The mass gap equals the energy difference E_1 - E_0. -/
theorem massGap_eq_energy_diff (g : ℝ) :
    massGap_2D_SU2 g = energy_SU2 g 1 - energy_SU2 g 0 := by
  simp [energy_SU2_adjoint, massGap_2D_SU2]

/-- The eigenvalue equals exp(-energy): lambda_j = exp(-E_j). -/
theorem eigenvalue_eq_exp_neg_energy (g : ℝ) (j : ℕ) :
    transferMatrixEigenvalue_SU2 g j = Real.exp (-(energy_SU2 g j)) := by
  simp only [transferMatrixEigenvalue_SU2, energy_SU2]
  ring_nf

/-- The mass gap grows linearly with N (for fixed coupling). -/
theorem massGap_2D_SUN_linear_in_N (g : ℝ) (M N : ℕ) (hMN : M < N) (hg : g ≠ 0) :
    massGap_2D_SUN g M < massGap_2D_SUN g N := by
  unfold massGap_2D_SUN
  apply div_lt_div_of_pos_right _ (by norm_num : (0 : ℝ) < 2)
  apply mul_lt_mul_of_pos_left
  · exact Nat.cast_lt.mpr hMN
  · exact sq_pos_of_ne_zero hg

/-! ## Partition Function (Statement)

The partition function of 2D SU(2) YM on a surface of area A is:
  Z(A) = sum_{j=0}^{infty} (2j+1)^2 exp(-g^2 j(j+1) A / 2)

We state the convergence of this series. The proof uses comparison with
a geometric series (exponential decay of terms).
-/

/-- The j-th term of the 2D SU(2) partition function on area A. -/
def partitionTerm_SU2 (g : ℝ) (A : ℝ) (j : ℕ) : ℝ :=
  ((repDim_SU2 j : ℝ)) ^ 2 * Real.exp (-(g ^ 2) * quadraticCasimir_SU2 j * A / 2)

/-- The partition function of 2D SU(2) Yang-Mills on a surface of area A.
  Z(g, A) = sum_{j=0}^{infty} (2j+1)^2 exp(-g^2 j(j+1) A / 2) -/
def partitionFunction_SU2 (g : ℝ) (A : ℝ) : ℝ :=
  ∑' j, partitionTerm_SU2 g A j

/-- Each term of the partition function is nonneg. -/
theorem partitionTerm_SU2_nonneg (g : ℝ) (A : ℝ) (j : ℕ) :
    0 ≤ partitionTerm_SU2 g A j := by
  unfold partitionTerm_SU2
  apply mul_nonneg
  · positivity
  · exact (Real.exp_pos _).le

/-- Each partition term is bounded by the comparison function.
The bound uses (2j+1)² ≤ 4(j+1)² and j(j+1) ≥ j. -/
private theorem partitionTerm_SU2_le {g A : ℝ} (hg : 0 < g) (hA : 0 < A) (j : ℕ) :
    ‖partitionTerm_SU2 g A j‖ ≤
      4 * Real.exp (g ^ 2 * A / 2) *
      (((j : ℝ) + 1) ^ 2 * Real.exp (-(g ^ 2 * A / 2) * ((j : ℝ) + 1))) := by
  rw [Real.norm_of_nonneg (partitionTerm_SU2_nonneg g A j)]
  unfold partitionTerm_SU2
  have hj := Nat.cast_nonneg (α := ℝ) j
  set c := g ^ 2 * A / 2 with hc_def
  have hc : 0 < c := by positivity
  -- (2j+1)^2 ≤ 4(j+1)^2: trivially 2j+1 ≤ 2j+2 = 2(j+1)
  have hdim : ((repDim_SU2 j : ℝ)) ^ 2 ≤ 4 * ((j : ℝ) + 1) ^ 2 := by
    simp only [repDim_SU2, Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat, Nat.cast_one]
    nlinarith
  -- exp(-c*j(j+1)) ≤ exp(c)*exp(-c*(j+1)) since j(j+1) ≥ j iff -cj(j+1) ≤ -cj = c-c(j+1)
  have hexp_eq : -(g ^ 2) * quadraticCasimir_SU2 j * A / 2 =
      -c * quadraticCasimir_SU2 j := by simp only [hc_def]; ring
  have hexp : Real.exp (-c * quadraticCasimir_SU2 j) ≤
      Real.exp c * Real.exp (-c * ((j : ℝ) + 1)) := by
    rw [← Real.exp_add]
    apply Real.exp_le_exp_of_le
    unfold quadraticCasimir_SU2
    -- Goal: -c*(j*(j+1)) ≤ c + -c*(j+1) = -c*j, i.e., -c*j^2 ≤ 0
    nlinarith [sq_nonneg (j : ℝ)]
  rw [hexp_eq]
  calc ((repDim_SU2 j : ℝ)) ^ 2 * Real.exp (-c * quadraticCasimir_SU2 j)
      ≤ 4 * ((j : ℝ) + 1) ^ 2 * (Real.exp c * Real.exp (-c * ((j : ℝ) + 1))) :=
        mul_le_mul hdim hexp (Real.exp_pos _).le (by positivity)
    _ = 4 * Real.exp c * (((j : ℝ) + 1) ^ 2 * Real.exp (-c * ((j : ℝ) + 1))) := by ring

/-- The partition function series converges absolutely for g > 0, A > 0. -/
theorem partitionFunction_SU2_summable {g A : ℝ} (hg : 0 < g) (hA : 0 < A) :
    Summable (partitionTerm_SU2 g A) := by
  set c := g ^ 2 * A / 2 with hc_def
  have hc : 0 < c := by positivity
  -- ∑ k^2 * exp(-c*k) is summable by Mathlib
  have hbase := Real.summable_pow_mul_exp_neg_nat_mul 2 hc
  -- Reindex: ∑_j (j+1)^2 * exp(-c*(j+1)) = ∑_j f(j+1) where f(k)=k^2*exp(-ck)
  -- This is summable as a subseries via comp_injective
  have hshift : Summable (fun j : ℕ => ((j : ℝ) + 1) ^ 2 *
      Real.exp (-c * ((j : ℝ) + 1))) := by
    have hinj : Function.Injective (· + 1 : ℕ → ℕ) := fun a b h => Nat.succ_injective h
    convert hbase.comp_injective hinj using 1
    ext j; simp [Nat.cast_succ]
  -- Scale by constant 4 * exp(c) and apply the norm bound
  exact (hshift.mul_left (4 * Real.exp c)).of_norm_bounded (partitionTerm_SU2_le hg hA)

/-! ## Connection to General Transfer Matrix Framework

These results connect to `PhysProof.Constructive.TransferMatrix`:
- Our `transferMatrixEigenvalue_SU2` specializes the general eigenvalue formula
- Our `transferMatrix_gap_eq_massGap` validates the general gap formula
  Δ = -log(λ₁/λ₀) from TransferMatrix.lean

The 2D case serves as a computable test case: the mass gap can be verified
by direct calculation, without the cluster expansion or thermodynamic limit
machinery needed in higher dimensions.
-/

/-- The mass gap is exactly twice the coupling for SU(3) in 2D. -/
theorem massGap_2D_SU3 (g : ℝ) : massGap_2D_SUN g 3 = 3 * g ^ 2 / 2 := by
  simp [massGap_2D_SUN]
  ring

/-- Scaling: the mass gap is invariant under simultaneous rescaling g -> g/sqrt(a), A -> a*A.
This reflects the fact that only g^2 * A matters (the "dimensionless area"). -/
theorem massGap_2D_SUN_scale_invariance (g : ℝ) (N : ℕ) (a : ℝ) (ha : 0 < a) :
    massGap_2D_SUN (g / Real.sqrt a) N * a = massGap_2D_SUN g N := by
  unfold massGap_2D_SUN
  rw [div_pow, Real.sq_sqrt ha.le]
  field_simp

/-! ## Type-checking tests -/

-- Verify types
#check quadraticCasimir_SU2          -- ℕ → ℝ
#check transferMatrixEigenvalue_SU2  -- ℝ → ℕ → ℝ
#check massGap_2D_SU2               -- ℝ → ℝ
#check massGap_2D_SUN               -- ℝ → ℕ → ℝ
#check partitionFunction_SU2        -- ℝ → ℝ → ℝ

-- Verify key theorems
#check @massGap_2D_SUN_pos           -- 0 < g → 0 < N → 0 < massGap_2D_SUN g N
#check @massGap_2D_SU2_pos           -- 0 < g → 0 < massGap_2D_SU2 g
#check @transferMatrix_gap_eq_massGap -- -log(λ₁/λ₀) = massGap_2D_SU2 g
#check @massGap_2D_SU2_eq            -- massGap_2D_SUN g 2 = massGap_2D_SU2 g

-- Concrete sanity checks
example : quadraticCasimir_SU2 0 = 0 := by simp
example : quadraticCasimir_SU2 1 = 2 := by simp
example : quadraticCasimir_SU2 2 = 6 := by simp [quadraticCasimir_SU2]; ring
example : repDim_SU2 0 = 1 := by simp
example : repDim_SU2 1 = 3 := by simp
example : repDim_SU2 2 = 5 := by simp [repDim_SU2]

-- The gap is exactly g^2 for SU(2)
example (g : ℝ) : massGap_2D_SU2 g = g ^ 2 := rfl

-- The gap is exactly 3g^2/2 for SU(3)
example (g : ℝ) : massGap_2D_SUN g 3 = 3 * g ^ 2 / 2 := massGap_2D_SU3 g

-- lambda_0 = 1 for any coupling
example (g : ℝ) : transferMatrixEigenvalue_SU2 g 0 = 1 := by simp

end PhysProof.TwoDimensional

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.TwoDimensional
assert_no_sorry partitionFunction_SU2_summable
end PhysProof.TwoDimensional
-- ============================================================
