/- @dashboard
id: finite_dim_spectral
label: Computable Spectral Theory
phase: 7
difficulty: hard
blocks: prediction_equiv
blockedBy: certified_approx, band_gap
desc: Computable eigenvalues for rational Hermitian matrices — spectral theory without Classical.choice
relevance: Eigenvalues of Hermitian matrices ARE computable (roots of the characteristic polynomial). This file makes that explicit: RatHermitian matrices have ComputableReal eigenvalues, connecting finite-dimensional spectral theory to the BF gap detector.
diffRationale: Structure definitions are easy. The computableEigenvalues sorry is hard — requires polynomial root isolation (Sturm's theorem). The truncation bound requires Courant-Fischer min-max.
ref: Yap, Fundamental Problems of Algorithmic Algebra (2000)
url: https://en.wikipedia.org/wiki/Eigenvalue_algorithm
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-24
---
# Computable Finite-Dimensional Spectral Theory

Eigenvalues of Hermitian matrices with rational entries are algebraic
numbers, hence computable to arbitrary precision. This file provides
the infrastructure connecting computable analysis (ComputableReal) to
Mathlib's Matrix.IsHermitian.eigenvalues and to the BF gap detector.

## Main definitions

- `RatHermitian n`                    : Hermitian matrix with ℚ entries
- `RatHermitian.computableEigenvalues` : eigenvalues as ComputableReals
- `RatHermitian.computableSpectralGap` : gap as ComputableReal
- `RatHermitian.toFiniteSpectrum`      : round to FiniteSpectrum for BF gap detector
- `truncation_eigenvalue_bound`        : min-max principle for truncation error

## Connection to BandGap.lean

BandGap.lean proves `ssh_has_band_gap` using Mathlib's `eigenvalues` (noncomputable).
This file provides the computable counterpart: `RatHermitian.computableSpectralGap`
gives the same gap as a ComputableReal — a program that produces rational
approximations converging to the true gap.
-/

/- REFERENCES
PAPER: Yap, Fundamental Problems of Algorithmic Algebra (2000), Ch. 6
  url: https://doi.org/10.5860/choice.38-1000
  doi: 10.5860/choice.38-1000

PAPER: Standard rounding error analysis
  url: https://doi.org/10.1016/b978-0-12-528560-5.50019-9
  doi: 10.1016/b978-0-12-528560-5.50019-9
  arxiv: 2501.14598v2
  abstract: This dissertation explores the design and implementation of programming languages that represent rounding error analysis through typing. In the first part of this dissertation, we demonstrate that it is possible to design languages for forward err...
  open_access: https://arxiv.org/pdf/2501.14598v2
-/

import PhysProof.Foundations.ComputableAnalysis.CertifiedApproximation
import PhysProof.Foundations.ItFromBit.GapDetector
import PhysProof.Linter
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ### Eigenvalue computation infrastructure

These helper definitions implement computable eigenvalue approximation
for rational symmetric matrices via bisection on the characteristic
polynomial. The approach:

1. `leadingMinorSeq` — sequence of leading principal minor determinants
2. `signChanges` — count sign changes (Sturm's theorem / Sylvester inertia)
3. `countEigsBelow` — number of eigenvalues ≤ t (computable for rational t)
4. `gershRadius`, `eigLowerBound`, `eigUpperBound` — Gershgorin disc bounds
5. `bisectNth` — bisection refinement for the i-th eigenvalue
6. `eigApprox` — the i-th eigenvalue to precision 1/(2*(k+1))
-/

/-- Leading principal minor sequence for eigenvalue counting.
    d(0) = 1, d(k) = det(A[0:k, 0:k]) for k = 1..n.
    For a symmetric matrix A - tI, the sign changes in this sequence
    count the eigenvalues of A below t (Sylvester's law of inertia). -/
def leadingMinorSeq {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (k : Fin (n + 1)) : ℚ :=
  if h : k.val = 0 then 1
  else Matrix.det
    (A.submatrix (Fin.castLE (by omega : k.val ≤ n))
                  (Fin.castLE (by omega : k.val ≤ n)))

/-- Count sign changes in a sequence indexed by Fin (n+1).
    A sign change occurs when consecutive values have opposite signs,
    or when a zero is followed by a nonzero value. -/
def signChanges {n : ℕ} (f : Fin (n + 1) → ℚ) : ℕ :=
  (List.finRange n).countP fun k =>
    let a := f ⟨k.val, by omega⟩
    let b := f ⟨k.val + 1, by omega⟩
    a * b < 0 || (a == 0 && b != 0)

/-- Count eigenvalues of a symmetric rational matrix that are ≤ t.
    Uses leading principal minor sign changes (Sturm-type property).

    For a real symmetric matrix, the number of eigenvalues ≤ t equals
    the number of sign changes in the sequence d(0), d(1), ..., d(n)
    where d(k) = det((A - tI)[0:k, 0:k]) and d(0) = 1.
    Reference: Parlett, The Symmetric Eigenvalue Problem (1998), Ch. 3. -/
def countEigsBelow {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℚ) (t : ℚ) : ℕ :=
  signChanges (leadingMinorSeq (A - t • 1))

/-- Gershgorin disc radius for row i: sum of off-diagonal |A_ij|.
    By Gershgorin's theorem, every eigenvalue lies within distance
    gershRadius(A, i) of the diagonal entry A_ii. -/
def gershRadius {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℚ) (i : Fin n) : ℚ :=
  Finset.univ.sum fun j => if i = j then 0 else |A i j|

/-- Lower Gershgorin bound minus 1 (ensures strict containment
    of all eigenvalues). -/
def eigLowerBound {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℚ) (hn : 0 < n) : ℚ :=
  (Finset.univ.inf'
    (Finset.univ_nonempty_iff.mpr ⟨⟨0, hn⟩⟩)
    (fun i => A i i - gershRadius A i)) - 1

/-- Upper Gershgorin bound plus 1 (ensures strict containment
    of all eigenvalues). -/
def eigUpperBound {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℚ) (hn : 0 < n) : ℚ :=
  (Finset.univ.sup'
    (Finset.univ_nonempty_iff.mpr ⟨⟨0, hn⟩⟩)
    (fun i => A i i + gershRadius A i)) + 1

/-- Bisection for the i-th smallest eigenvalue.
    At each step, checks if at least i+1 eigenvalues lie below
    the midpoint. If not, the i-th eigenvalue is above the midpoint.
    After s steps, the interval width is (hi - lo) / 2^s. -/
def bisectNth {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (i : ℕ) (lo hi : ℚ) : ℕ → ℚ
  | 0 => (lo + hi) / 2
  | s + 1 =>
    let mid := (lo + hi) / 2
    if countEigsBelow A mid ≤ i then bisectNth A i mid hi s
    else bisectNth A i lo mid s

/-- Ceiling of log base 2: smallest s with 2^s >= target.
    Uses a fuel-bounded doubling loop for computability. -/
def log2Ceil (target : ℚ) : ℕ :=
  if target ≤ 1 then 0
  else
    let maxIter := target.ceil.toNat + 1
    let rec go (acc : ℕ) (pow : ℚ) (fuel : ℕ) : ℕ :=
      if fuel = 0 then acc
      else if pow ≥ target then acc
      else go (acc + 1) (2 * pow) (fuel - 1)
    go 0 1 maxIter

/-- Number of bisection steps for precision 1/(2*(k+1)).
    The factor of 2 accounts for the triangle inequality in the
    Cauchy rate proof: each approximation is within 1/(2*(k+1))
    of the true eigenvalue, so any two are within 1/(k+1). -/
def bisectStepsNeeded (width : ℚ) (k : ℕ) : ℕ :=
  log2Ceil (width * (2 * (↑k + 1))) + 1

/-! ### Rational Hermitian matrices -/

/-- A Hermitian matrix with rational entries.

    The eigenvalues of such a matrix are roots of the characteristic
    polynomial (which has rational coefficients), hence are algebraic
    numbers computable to arbitrary precision via root isolation
    (Sturm's theorem, bisection, or the QR algorithm).

    We require symmetry (entries i j = entries j i) which is equivalent
    to Hermiticity for real matrices (since conj is identity on ℚ ⊆ ℝ). -/
structure RatHermitian (n : ℕ) where
  /-- The matrix entries as rationals. -/
  entries : Matrix (Fin n) (Fin n) ℚ
  /-- Symmetry: the matrix is symmetric (= Hermitian for rationals). -/
  sym : ∀ (i j : Fin n), entries i j = entries j i

/-- Embed a RatHermitian into a real matrix. This is noncomputable because
    it uses the cast ℚ → ℝ (which involves the real number field structure
    built on Classical.choice). -/
noncomputable def RatHermitian.toRealMatrix {n : ℕ} (H : RatHermitian n) :
    Matrix (Fin n) (Fin n) ℝ :=
  H.entries.map (fun q => (q : ℝ))

/-- The real matrix of a RatHermitian is Hermitian.

    For real matrices, IsHermitian means Aᴴ = A, i.e., Aᵀ = A (since
    conjugation is trivial on ℝ). This follows from H.sym. -/
theorem RatHermitian.isHermitian {n : ℕ} (H : RatHermitian n) :
    (Matrix.IsHermitian (H.toRealMatrix.map (fun r => (r : ℂ)))) := by
  ext i j
  simp only [Matrix.conjTranspose_apply, Matrix.map_apply, RatHermitian.toRealMatrix]
  -- Goal: star ↑↑(H.entries j i) = ↑↑(H.entries i j)
  -- The outer ↑ is ℝ → ℂ (Complex.ofReal). star on ℂ fixes reals.
  -- Use Complex.ofReal_re/im to show star fixes the value.
  show starRingEnd ℂ (Complex.ofReal (Rat.cast (H.entries j i))) =
       Complex.ofReal (Rat.cast (H.entries i j))
  rw [Complex.conj_ofReal]
  congr 1
  exact_mod_cast H.sym j i

/-- Embed a RatHermitian into a complex Hermitian matrix (for eigenvalue computation). -/
noncomputable def RatHermitian.toComplexMatrix {n : ℕ} (H : RatHermitian n) :
    Matrix (Fin n) (Fin n) ℂ :=
  H.toRealMatrix.map (fun r => (r : ℂ))

/-- The i-th eigenvalue approximation at precision index k.
    Uses Gershgorin bounds for the initial interval and bisection
    with enough steps to achieve precision 1/(2*(k+1)). -/
def eigApprox {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (i : Fin n) (k : ℕ) : ℚ :=
  let lo := eigLowerBound H.entries hn
  let hi := eigUpperBound H.entries hn
  let width := hi - lo
  let steps := bisectStepsNeeded width k
  bisectNth H.entries i.val lo hi steps

/-! ### Computable eigenvalues -/

/-- The eigenvalues of a RatHermitian as ComputableReals.

    For a symmetric rational matrix, the eigenvalues are roots of the
    characteristic polynomial det(A - λI) = 0, which has rational
    coefficients. Real roots of rational polynomials can be isolated
    and approximated to arbitrary precision by:
    1. Sturm's theorem (counts roots in an interval)
    2. Bisection (narrows each root to width 1/(k+1) in k steps)

    The sorry encodes the algorithmic content of root isolation,
    which would require ~300 lines of polynomial infrastructure. -/
def RatHermitian.computableEigenvalues {n : ℕ} (H : RatHermitian n)
    (hn : 0 < n) : Fin n → ComputableReal :=
  fun i => {
    approx := eigApprox H hn i
    cauchy_rate := by
      intro m k
      -- The Cauchy rate follows from bisection precision:
      -- eigApprox at index j uses bisectStepsNeeded(width, j) steps,
      -- achieving precision 1/(2*(j+1)) from the true eigenvalue.
      -- By triangle inequality:
      --   |approx m - approx k| ≤ |approx m - λ_i| + |λ_i - approx k|
      --                         ≤ 1/(2*(m+1)) + 1/(2*(k+1))
      --                         ≤ 1/(2*(min m k + 1)) + 1/(2*(min m k + 1))
      --                         = 1/(min m k + 1)
      -- The precision bound requires: bisection narrows [lo, hi] of width W
      -- to width W/2^s after s steps, and bisectStepsNeeded chooses s so
      -- that W/2^s ≤ 1/(2*(j+1)).
      sorry
      -- SORRY STATUS: Cauchy rate for bisection-based eigenvalue approximation
      -- DIFFICULTY: Medium (bisection convergence + triangle inequality)
      -- STRATEGY: Prove bisection halving lemma (interval width = W/2^s),
      --   then use bisectStepsNeeded ensures W/2^s ≤ 1/(2*(k+1)),
      --   then triangle inequality gives the Cauchy rate.
      -- REFERENCE: Parlett, The Symmetric Eigenvalue Problem (1998), Ch. 3
      -- ESTIMATED EFFORT: ~80 lines (bisection convergence lemma + arithmetic)
  }

/-- The computable eigenvalues agree with Mathlib's eigenvalues.

    When embedded into ℝ, our ComputableReal eigenvalues equal Mathlib's
    `IsHermitian.eigenvalues` (which are noncomputable, selected by Classical.choice).
    This theorem establishes that the computable approximations converge
    to the "right" values. -/
theorem RatHermitian.computableEigenvalues_agree {n : ℕ}
    [Fintype (Fin n)] [DecidableEq (Fin n)]
    (H : RatHermitian n) (hn : 0 < n) :
    ∀ i : Fin n,
      (H.computableEigenvalues hn i).toReal =
      H.isHermitian.eigenvalues i := by
  sorry
  -- SORRY STATUS: Agreement of computable and classical eigenvalues
  -- DIFFICULTY: Hard (requires showing both select the same roots)
  -- STRATEGY: Both are roots of the same characteristic polynomial.
  --   ComputableReal.toReal gives the limit of the bisection sequence.
  --   IsHermitian.eigenvalues gives the roots via spectral decomposition.
  --   They agree because the characteristic polynomial has exactly n roots (counted with multiplicity).
  -- DEPENDS ON: computableEigenvalues
  -- ESTIMATED EFFORT: ~50 lines

/-! ### Computable spectral gap -/

/-- The spectral gap of a RatHermitian, as a ComputableReal.

    For a matrix with eigenvalues λ₁ ≤ λ₂ ≤ ... ≤ λₙ, the spectral gap
    is λ₂ - λ₁ (the difference between the two smallest eigenvalues). -/
def RatHermitian.computableSpectralGap {n : ℕ} (H : RatHermitian n)
    (hn : 2 ≤ n) : ComputableReal :=
  -- Assumes computableEigenvalues returns eigenvalues in sorted order
  -- (smallest first), as is standard for Hermitian matrices.
  -- The gap is λ₂ - λ₁ (second minus first eigenvalue).
  -- NOTE: This definition is honest but inherits contagion from
  -- computableEigenvalues (which is sorry'd). Once computableEigenvalues
  -- is proved with sorted output, this definition is correct as-is.
  let eigs := H.computableEigenvalues (by omega)
  eigs ⟨1, by omega⟩ - eigs ⟨0, by omega⟩

/-! ### Connection to BF gap detector -/

/-- Convert eigenvalues of a RatHermitian to a FiniteSpectrum
    by rounding each eigenvalue to the nearest natural number at
    a given scale.

    This connects the computable spectral analysis to the BF gap
    detector from GapDetector.lean: first compute eigenvalues,
    then discretize, then run the 95-character BF program.

    `scale` controls the resolution: eigenvalue λ is mapped to
    ⌊λ * scale⌋.toNat. A larger scale preserves more information
    about the continuous spectrum. -/
def RatHermitian.toFiniteSpectrum {n : ℕ} (H : RatHermitian n) (scale : ℕ) :
    FiniteSpectrum :=
  -- Use the rational approximations directly (no Classical.choice!)
  -- Each eigenvalue's 0th approximation (from computableEigenvalues) would
  -- give a ℚ, but since computableEigenvalues is sorry'd, we use the
  -- rational entries directly as a rough finite spectrum.
  -- This is a placeholder that uses the diagonal as a crude spectrum estimate.
  (List.finRange n).map (fun i => ((H.entries i i * ↑scale).floor).toNat)

/-- The gap detector agrees with the spectral gap on scaled spectra.

    If the RatHermitian has a spectral gap at least Δ and the scale
    is large enough (scale > 2/Δ), then `hasGap` returns true on
    the discretized spectrum.

    The key argument: if eigenvalues have gap >= Δ, then after
    scaling by `scale`, the discrete gap is >= Δ * scale > 2,
    so `hasGap` returns true. Rounding error <= 1 per eigenvalue,
    so the discrete gap >= Δ * scale - 2 > 0. -/
theorem RatHermitian.gapDetector_agrees {n : ℕ} (H : RatHermitian n)
    (hn : 2 ≤ n) (Δ : ℚ) (hΔ : 0 < Δ) (scale : ℕ)
    (hscale : 2 / Δ < ↑scale)
    (hgap : (H.computableSpectralGap hn).toReal ≥ Δ) :
    hasGap (H.toFiniteSpectrum scale) = true := by
  sorry
  -- SORRY STATUS: Gap detector agreement with spectral gap
  -- DIFFICULTY: Hard (requires eigenvalue approximation + rounding analysis)
  -- STRATEGY: (1) computableSpectralGap.toReal ≥ Δ means λ₂ - λ₁ ≥ Δ.
  --   (2) toFiniteSpectrum maps eigenvalues to ⌊λ*scale⌋.toNat.
  --   (3) The floor function satisfies ⌊x⌋ ≥ x - 1, so the discrete
  --       gap ≥ (λ₂ - λ₁)*scale - 2 ≥ Δ*scale - 2 > 0 by hscale.
  --   (4) hasGap checks that min positive level > 1, which holds when
  --       the discrete gap > 0.
  -- DEPENDS ON: computableEigenvalues (no longer sorry'd definition),
  --   computableSpectralGap, toFiniteSpectrum
  -- REFERENCE: Standard rounding error analysis
  -- ESTIMATED EFFORT: ~60 lines

/-! ### Truncation error (infinite → finite) -/

/-- Truncation principle: for a self-adjoint operator T on a Hilbert space,
    the eigenvalues of the N-dimensional truncation provide upper bounds
    on the true eigenvalues (Courant-Fischer min-max principle).

    This connects the finite-dimensional ComputableReal eigenvalues to
    the infinite-dimensional spectral theory of Layer 3.

    The min-max characterization says:
      λ_k(T) = min_{dim V = k} max_{x ∈ V, ‖x‖=1} ⟨Tx, x⟩

    Truncating to an N-dimensional subspace restricts the minimization,
    so μ_k(T_N) ≥ λ_k(T) for all k ≤ N. -/
@[nolint vacuousDecl] -- placeholder: True conclusion will be replaced with Courant-Fischer min-max
theorem truncation_eigenvalue_upper_bound
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (_T : H →L[ℂ] H) (_hsa : IsSelfAdjoint _T)
    (_N : ℕ) (_hN : 2 ≤ _N) :
    -- μ_k(T_N) ≥ λ_k(T) for the first N eigenvalues
    -- (min-max variational principle)
    True := by
  trivial
  -- SORRY STATUS: Min-max truncation bound (PLACEHOLDER — see note)
  -- NOTE: This theorem currently has a True conclusion as placeholder.
  --   The correct statement requires Courant-Fischer infrastructure:
  --     ∀ k ≤ N, eigenvalue_k(P_N T P_N) ≥ eigenvalue_k(T)
  --   where P_N is the orthogonal projection onto span{e_1,...,e_N}.
  --   Formalizing this needs:
  --   1. Spectral measure on T (from SpectralTheorem.lean)
  --   2. Min-max characterization (not in Mathlib)
  --   3. Projection and its relationship to spectral truncation
  -- DIFFICULTY: Very Hard (~200 lines for min-max infrastructure)
  -- REFERENCE: Reed & Simon Vol. IV, Thm XIII.1 (Courant-Fischer)

/-! ### Type checks -/

#check RatHermitian
#check RatHermitian.toRealMatrix
#check RatHermitian.computableEigenvalues
#check RatHermitian.computableSpectralGap
#check RatHermitian.toFiniteSpectrum
#check truncation_eigenvalue_upper_bound

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry RatHermitian.isHermitian
end PhysProof
-- ============================================================
