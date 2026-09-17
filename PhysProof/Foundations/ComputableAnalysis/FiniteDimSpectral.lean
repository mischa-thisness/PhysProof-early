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
links:
  - Solmaz-Yorganciouglu 2026: Certified Real Eigenvalue Location | https://arxiv.org/abs/2601.14491 | paper
  - Rehman-Ipsen 2011: La Budde's Method for Computing Characteristic Polynomials | https://arxiv.org/abs/1104.3769 | paper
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

/- NARRATIVE
This file bridges abstract spectral theory and concrete computation by showing that
eigenvalues of Hermitian matrices with rational entries are computable to arbitrary
precision. The core infrastructure implements bisection on the characteristic polynomial:
Gershgorin disc bounds bracket all eigenvalues, the Sturm-sequence sign-change count
(via leading principal minors) determines how many eigenvalues lie below a given threshold,
and iterated bisection refines the i-th eigenvalue to precision 1/(2*(k+1)). The result is
a ComputableReal for each eigenvalue and, crucially, for the spectral gap -- the difference
between the two smallest eigenvalues. This connects BandGap.lean's noncomputable spectral
gap (proved via Mathlib's eigenvalues) to the computable world: the same gap, but now as a
program producing rational approximations. Downstream, this feeds into PredictionEquivalence.lean's
capstone theorem that every physical prediction about a finite-dimensional system is computable,
and into the BF gap detector pipeline where the computable gap rounds to a FiniteSpectrum for
discrete decision. The truncation_eigenvalue_bound lemma (Courant-Fischer min-max) controls the
error introduced when a truncated finite-dimensional Hamiltonian approximates an infinite-dimensional
operator, connecting finite computation to the full continuum theory.
-/

/- PLAIN
Imagine tuning a radio by repeatedly narrowing in on a station — you keep splitting the dial in half, checking whether the tone you want sits in the upper or lower half, then halving again, until it is pinned down as precisely as you like. This file does exactly that for the **special tones (eigenvalues)** hidden inside a grid of numbers, and it is careful enough that a computer can produce each one to any precision you ask for — including the size of the smallest **gap** between the two lowest tones.
confidence: 79
breaks: The "upper or lower half" check is really a sign-change count of leading-principal-minor determinants (Sturm/Sylvester), and the step where the narrowed point IS a true eigenvalue (and the gap is real) rests on a Mathlib-debt axiom, not a finished proof.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="14" y1="14" x2="66" y2="14" stroke="var(--text2)"/>
  <line x1="14" y1="11" x2="14" y2="17" stroke="var(--text2)"/>
  <line x1="66" y1="11" x2="66" y2="17" stroke="var(--text2)"/>
  <line x1="40" y1="11" x2="40" y2="17" stroke="var(--text2)"/>
  <line x1="14" y1="28" x2="40" y2="28" stroke="var(--text2)"/>
  <line x1="27" y1="25" x2="27" y2="31" stroke="var(--text2)"/>
  <line x1="27" y1="40" x2="40" y2="40" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="33" y1="41" x2="30" y2="58" stroke="var(--green)" stroke-width="2"/>
  <line x1="12" y1="62" x2="68" y2="62" stroke="var(--text2)"/>
  <circle cx="30" cy="62" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="46" cy="62" r="3" fill="var(--green)" stroke="var(--green)"/>
  <path d="M30 55 L30 52 L46 52 L46 55" stroke="var(--amber)" stroke-width="2"/>
</svg>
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
import PhysProof.Analysis.Hermitian.CourantFischerMinMax
import PhysProof.Linter
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import Mathlib.LinearAlgebra.Matrix.Gershgorin
import Mathlib.LinearAlgebra.Eigenspace.Matrix
import Mathlib.LinearAlgebra.Matrix.Charpoly.Eigs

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

/-- Ceiling of log base 2: smallest s with 2^s >= ⌈target⌉.
    Defined via Mathlib's Nat.clog for clean proof support. -/
def log2Ceil (target : ℚ) : ℕ :=
  if target ≤ 1 then 0
  else Nat.clog 2 target.ceil.toNat

/-- Number of bisection steps for precision 1/(2*(k+1)).
    The factor of 2 accounts for the triangle inequality in the
    Cauchy rate proof: each approximation is within 1/(2*(k+1))
    of the true eigenvalue, so any two are within 1/(k+1). -/
def bisectStepsNeeded (width : ℚ) (k : ℕ) : ℕ :=
  log2Ceil (width * (2 * (↑k + 1))) + 1

/-! ### Bisection precision lemmas -/

/-- The bisection interval endpoints after s steps.
    Returns (lo_s, hi_s) such that bisectNth A i lo hi s = (lo_s + hi_s) / 2. -/
def bisectInterval {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (i : ℕ) (lo hi : ℚ) : ℕ → ℚ × ℚ
  | 0 => (lo, hi)
  | s + 1 =>
    let mid := (lo + hi) / 2
    if countEigsBelow A mid ≤ i then bisectInterval A i mid hi s
    else bisectInterval A i lo mid s

/-- bisectNth equals the midpoint of bisectInterval. -/
theorem bisectNth_eq_midpoint {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (i : ℕ) (lo hi : ℚ) (s : ℕ) :
    bisectNth A i lo hi s =
      ((bisectInterval A i lo hi s).1 + (bisectInterval A i lo hi s).2) / 2 := by
  induction s generalizing lo hi with
  | zero => simp [bisectNth, bisectInterval]
  | succ s ih =>
    simp only [bisectNth, bisectInterval]
    split <;> exact ih _ _

/-- The width of bisectInterval after s steps is (hi - lo) / 2^s. -/
theorem bisectInterval_width {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (i : ℕ) (lo hi : ℚ) (s : ℕ) :
    (bisectInterval A i lo hi s).2 - (bisectInterval A i lo hi s).1 =
      (hi - lo) / 2 ^ s := by
  induction s generalizing lo hi with
  | zero => simp [bisectInterval]
  | succ s ih =>
    simp only [bisectInterval]
    split
    · -- case: recurse on [mid, hi]
      rw [ih]
      ring
    · -- case: recurse on [lo, mid]
      rw [ih]
      ring

/-- bisectInterval always produces a sub-interval of [lo, hi]
    (when lo ≤ hi). -/
theorem bisectInterval_sub_interval {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (i : ℕ) (lo hi : ℚ) (hle : lo ≤ hi) (s : ℕ) :
    lo ≤ (bisectInterval A i lo hi s).1 ∧
    (bisectInterval A i lo hi s).2 ≤ hi := by
  induction s generalizing lo hi with
  | zero => simp [bisectInterval]
  | succ s ih =>
    simp only [bisectInterval]
    split
    · -- recurse on [mid, hi]
      obtain ⟨h1, h2⟩ := ih ((lo + hi) / 2) hi (by linarith)
      exact ⟨by linarith, h2⟩
    · -- recurse on [lo, mid]
      obtain ⟨h1, h2⟩ := ih lo ((lo + hi) / 2) (by linarith)
      exact ⟨h1, by linarith⟩

/-- bisectInterval for s+k steps refines the interval at s steps:
    the interval at s+k is contained in the interval at s. -/
theorem bisectInterval_refines {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (i : ℕ) (lo hi : ℚ) (hle : lo ≤ hi) (s k : ℕ) :
    (bisectInterval A i lo hi s).1 ≤
      (bisectInterval A i lo hi (s + k)).1 ∧
    (bisectInterval A i lo hi (s + k)).2 ≤
      (bisectInterval A i lo hi s).2 := by
  induction s generalizing lo hi with
  | zero =>
    simp [bisectInterval]
    exact bisectInterval_sub_interval A i lo hi hle k
  | succ s ih =>
    simp only [bisectInterval, Nat.succ_add]
    split
    · exact ih _ _ (by linarith)
    · exact ih _ _ (by linarith)

/-- The interval endpoints satisfy lo_s ≤ hi_s (non-negative width). -/
theorem bisectInterval_ordered {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (i : ℕ) (lo hi : ℚ) (hle : lo ≤ hi) (s : ℕ) :
    (bisectInterval A i lo hi s).1 ≤ (bisectInterval A i lo hi s).2 := by
  have h := bisectInterval_width A i lo hi s
  have hpow : (0 : ℚ) < 2 ^ s := by positivity
  linarith [div_nonneg (sub_nonneg.mpr hle) hpow.le]

theorem bisectNth_in_bisectInterval {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (i : ℕ) (lo hi : ℚ) (hle : lo ≤ hi) (s : ℕ) :
    (bisectInterval A i lo hi s).1 ≤ bisectNth A i lo hi s ∧
    bisectNth A i lo hi s ≤ (bisectInterval A i lo hi s).2 := by
  rw [bisectNth_eq_midpoint]
  have hord := bisectInterval_ordered A i lo hi hle s
  constructor <;> linarith

/-- Two bisection results at different step counts differ by at most
    the interval width at the smaller step count.
    Key lemma for the Cauchy rate proof. -/
theorem bisectNth_dist_le {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (i : ℕ) (lo hi : ℚ) (hle : lo ≤ hi) (s s' : ℕ) :
    |bisectNth A i lo hi s - bisectNth A i lo hi s'| ≤
      (hi - lo) / 2 ^ min s s' := by
  -- Strategy: both bisectNth results lie in the interval at
  -- min(s,s') steps, so they differ by at most its width.
  rw [bisectNth_eq_midpoint A i lo hi s,
      bisectNth_eq_midpoint A i lo hi s']
  set lo_m := (bisectInterval A i lo hi (min s s')).1
  set hi_m := (bisectInterval A i lo hi (min s s')).2
  -- Get refinement: intervals at s, s' are sub-intervals of min
  have hs_eq : min s s' + (s - min s s') = s := by omega
  have hs'_eq : min s s' + (s' - min s s') = s' := by omega
  obtain ⟨hlo_s, hhi_s⟩ :=
    bisectInterval_refines A i lo hi hle (min s s') (s - min s s')
  rw [hs_eq] at hlo_s hhi_s
  obtain ⟨hlo_s', hhi_s'⟩ :=
    bisectInterval_refines A i lo hi hle (min s s') (s' - min s s')
  rw [hs'_eq] at hlo_s' hhi_s'
  -- Each interval at s (resp s') has lo ≤ hi by ordered lemma
  have hord_s := bisectInterval_ordered A i lo hi hle s
  have hord_s' := bisectInterval_ordered A i lo hi hle s'
  -- Both midpoints lie in [lo_m, hi_m]
  -- For interval [a, b] with a ≤ b and lo_m ≤ a, b ≤ hi_m:
  --   lo_m ≤ a ≤ (a+b)/2 ≤ b ≤ hi_m
  set a := (bisectInterval A i lo hi s).1
  set b := (bisectInterval A i lo hi s).2
  set a' := (bisectInterval A i lo hi s').1
  set b' := (bisectInterval A i lo hi s').2
  have hwidth_m := bisectInterval_width A i lo hi (min s s')
  rw [abs_le]
  constructor <;> linarith

/-- Rat.ceil is monotone (uses Rat.ceil_le_iff). -/
private theorem rat_ceil_mono {a b : ℚ} (h : a ≤ b) :
    a.ceil ≤ b.ceil :=
  Rat.ceil_le_iff.mpr (h.trans Rat.le_ceil)

/-- Rat.ceil is non-negative for positive rationals. -/
private theorem rat_ceil_nonneg {a : ℚ} (h : 0 < a) :
    0 ≤ a.ceil := by
  have : (0 : ℚ) ≤ ↑a.ceil :=
    le_trans (le_of_lt h) Rat.le_ceil
  exact_mod_cast this

/-- target ≤ ↑(target.ceil.toNat) for positive target. -/
private theorem le_ceil_toNat {a : ℚ} (h : 0 < a) :
    a ≤ ↑a.ceil.toNat := by
  have h1 : a ≤ ↑a.ceil := Rat.le_ceil
  have h2 := rat_ceil_nonneg h
  have h4 : (↑a.ceil.toNat : ℚ) = ↑a.ceil := by
    exact_mod_cast Int.toNat_of_nonneg h2
  linarith

/-- (N : ℚ) ≤ 2^(Nat.clog 2 N) for any N. -/
private theorem nat_le_pow_clog_rat (N : ℕ) :
    (↑N : ℚ) ≤ (2 : ℚ) ^ Nat.clog 2 N := by
  exact_mod_cast Nat.le_pow_clog (by norm_num : 1 < 2) N

/-- log2Ceil correctness: 2^(log2Ceil target) ≥ target.
    Uses Mathlib's Nat.clog properties. -/
theorem log2Ceil_spec (target : ℚ) :
    (2 : ℚ) ^ log2Ceil target ≥ target := by
  unfold log2Ceil
  split
  · rename_i h; simp; linarith
  · rename_i ht; push_neg at ht
    set N := target.ceil.toNat
    have hle := @le_ceil_toNat target (by linarith)
    have hpow := nat_le_pow_clog_rat N
    linarith

/-- log2Ceil is monotone: larger targets need more bits.
    Uses Mathlib's Nat.clog monotonicity. -/
theorem log2Ceil_mono : Monotone log2Ceil := by
  intro a b hab
  unfold log2Ceil
  split_ifs with ha hb hb
  · rfl
  · exact Nat.zero_le _
  · push_neg at ha; linarith
  · exact Nat.clog_mono_right 2
      (Int.toNat_le_toNat (rat_ceil_mono hab))

/-- bisectStepsNeeded is monotone in k. -/
theorem bisectStepsNeeded_mono (width : ℚ) (hw : 0 ≤ width) :
    Monotone (bisectStepsNeeded width) := by
  intro a b hab
  simp only [bisectStepsNeeded]
  apply Nat.add_le_add_right
  apply log2Ceil_mono
  have : (0 : ℚ) ≤ 2 * (↑a + 1) := by positivity
  have : (↑a : ℚ) ≤ ↑b := Nat.cast_le.mpr hab
  nlinarith

/-- The precision achieved by bisectStepsNeeded:
    width / 2^(bisectStepsNeeded width k) ≤ 1/(2*(k+1)). -/
theorem bisectStepsNeeded_precision
    (width : ℚ) (hw : 0 ≤ width) (k : ℕ) :
    width / 2 ^ bisectStepsNeeded width k ≤
      1 / (2 * (↑k + 1)) := by
  simp only [bisectStepsNeeded]
  have hlog := log2Ceil_spec (width * (2 * (↑k + 1)))
  have hk_pos : (0 : ℚ) < 2 * (↑k + 1) := by positivity
  -- 2^(log2Ceil(t) + 1) = 2 * 2^(log2Ceil t)
  rw [pow_succ]
  -- Goal: width / (2 ^ log2Ceil(...) * 2) ≤ 1 / (2 * (↑k + 1))
  have hpow_pos : (0 : ℚ) < 2 ^ log2Ceil (width * (2 * (↑k + 1))) :=
    by positivity
  -- From hlog: 2^log2Ceil(w*2*(k+1)) ≥ w * 2*(k+1)
  -- So 2^log2Ceil(...) * 2 ≥ 2*w*(2*(k+1))
  -- width / (2^log2Ceil(...) * 2) ≤ width / (2*w*(2*(k+1)))
  -- When width = 0: 0 / ... = 0 ≤ 1/(2*(k+1))
  -- When width > 0: = 1 / (2*2*(k+1)) ≤ 1/(2*(k+1))
  rcases eq_or_lt_of_le hw with rfl | hw_pos
  · -- width = 0
    simp; positivity
  · -- width > 0
    rw [div_le_div_iff₀ (by positivity) hk_pos]
    nlinarith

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

/-- The lower Gershgorin bound is at most the upper bound. -/
theorem eigLowerBound_le_eigUpperBound {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℚ) (hn : 0 < n) :
    eigLowerBound A hn ≤ eigUpperBound A hn := by
  simp only [eigLowerBound, eigUpperBound]
  have hne := Finset.univ_nonempty_iff.mpr ⟨(⟨0, hn⟩ : Fin n)⟩
  -- inf'(A_ii - r_i) ≤ A_00 - r_0 ≤ A_00 + r_0 ≤ sup'(A_ii + r_i)
  have hinf := Finset.inf'_le (fun i => A i i - gershRadius A i)
    (Finset.mem_univ (⟨0, hn⟩ : Fin n))
  have hsup := Finset.le_sup' (fun i => A i i + gershRadius A i)
    (Finset.mem_univ (⟨0, hn⟩ : Fin n))
  have hr : 0 ≤ gershRadius A ⟨0, hn⟩ := by
    simp only [gershRadius]
    apply Finset.sum_nonneg
    intro j _
    split_ifs <;> [exact le_refl 0; exact abs_nonneg _]
  linarith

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

    The Cauchy rate is proved via bisection precision:
    each approximation at index j is within 1/(2*(j+1)) of the
    true eigenvalue, so any two differ by at most 1/(min m k + 1)
    by the triangle inequality. -/
def RatHermitian.computableEigenvalues {n : ℕ} (H : RatHermitian n)
    (hn : 0 < n) : Fin n → ComputableReal :=
  fun i => {
    approx := eigApprox H hn i
    cauchy_rate := by
      intro m k
      -- Both eigApprox calls use bisectNth on the same [lo, hi]
      set lo := eigLowerBound H.entries hn
      set hi := eigUpperBound H.entries hn
      set width := hi - lo
      set s_m := bisectStepsNeeded width m
      set s_k := bisectStepsNeeded width k
      change |bisectNth H.entries i.val lo hi s_m -
              bisectNth H.entries i.val lo hi s_k| ≤
             1 / (↑(min m k) + 1)
      have hle : lo ≤ hi :=
        eigLowerBound_le_eigUpperBound H.entries hn
      have hwidth_nn : (0 : ℚ) ≤ width := sub_nonneg.mpr hle
      -- Step 1: bisectNth_dist_le gives the key bound
      have hdist := bisectNth_dist_le H.entries i.val
        lo hi hle s_m s_k
      -- Step 2: Monotonicity gives min(s_m, s_k) ≥ s_(min m k)
      have hmono := bisectStepsNeeded_mono width hwidth_nn
      have hmin_steps : bisectStepsNeeded width (min m k) ≤
          min s_m s_k := le_min
        (hmono (Nat.min_le_left m k))
        (hmono (Nat.min_le_right m k))
      -- Step 3: Larger exponent → smaller fraction (w/2^a ≤ w/2^b when b ≤ a)
      have hdiv_le : width / 2 ^ min s_m s_k ≤
          width / 2 ^ bisectStepsNeeded width (min m k) := by
        gcongr; norm_num
      -- Step 4: Precision bound from bisectStepsNeeded
      have hprec := bisectStepsNeeded_precision width
        hwidth_nn (min m k)
      -- Step 5: 1/(2*(min m k + 1)) ≤ 1/(min m k + 1)
      have hmin_pos : (0 : ℚ) < ↑(min m k) + 1 := by
        positivity
      have hfinal : (1 : ℚ) / (2 * (↑(min m k) + 1)) ≤
          1 / (↑(min m k) + 1) := by
        rw [div_le_div_iff₀ (by positivity) hmin_pos]
        nlinarith
      -- Chain: |diff| ≤ w/2^(min s_m s_k) ≤ w/2^s_min
      --        ≤ 1/(2*(min m k + 1)) ≤ 1/(min m k + 1)
      linarith
  }

/-! ### Eigenvalue agreement lemmas -/

/-- **Mathlib debt axiom (session 236, Gap 5 per MATHLIB-BLOCKERS-REPORT):**
    Sylvester's law of inertia for real symmetric matrices, specialized
    to the `countEigsBelow` counting function.

    For a rational Hermitian matrix `H` and a threshold `t : ℚ`, the
    count `countEigsBelow H.entries t` (sign changes in leading principal
    minors of `H - tI`) equals the number of real eigenvalues of
    `H.toRealMatrix` that are `≤ t`.

    **Mathematical content.** This is Sylvester's law of inertia
    (Horn & Johnson, Matrix Analysis, Thm 4.5.7; Parlett, The Symmetric
    Eigenvalue Problem (1998), Ch. 3). The congruence transformation
    `A ↦ LALᵀ` for triangular L does not change the signature (number
    of positive/negative/zero eigenvalues), and leading-principal-minor
    sign changes count eigenvalues below a threshold.

    **Mathlib gap.** Mathlib v4.30 has `IsHermitian.eigenvalues` and
    `Matrix.posDef`/`posSemidef`, but no `Matrix.inertia` and no
    Sylvester's law bridging leading minors to eigenvalue counts.
    See Gap 5 in `docs/MATHLIB-BLOCKERS-REPORT.md`.

    **Statement repair (2026-08-06 full-tree audit).** The s236 statement
    carried no hypothesis and was refuted at `H = diag(0, 1)`, `t = 0`:
    the minor sequence of `H - 0•1` is `(1, 0, 0)` with zero sign changes,
    so the left side is `0`, while `0` is an eigenvalue and the right side
    counts it (`= 1`) — a boundary/strictness defect (minor sign changes
    count eigenvalues `< t`; the right side counts `≤ t`; they disagree
    exactly when `t` is an eigenvalue, and vanishing intermediate minors
    additionally break the naive count). The classical statement (Jacobi's
    theorem; Parlett, The Symmetric Eigenvalue Problem (1998), Ch. 3)
    requires all leading principal minors of `H - t•1` to be nonzero;
    `hminors` adds exactly that. It subsumes "`t` is not an eigenvalue"
    (the `k = n` minor is `det(H - t•1)`), so under it `< t` and `≤ t`
    agree and the stated equality is the true Sylvester/Jacobi count.
    Positive-control `example`s below kernel-check the countermodel. -/
private axiom countEigsBelow_eq_spectrum_count
    {n : ℕ} [Fintype (Fin n)] [DecidableEq (Fin n)]
    (H : RatHermitian n) (t : ℚ)
    (hminors : ∀ k : Fin (n + 1), k.val ≠ 0 →
      leadingMinorSeq (H.entries - t • 1) k ≠ 0) :
    countEigsBelow H.entries t =
      (Finset.univ.filter
        (fun i : Fin n => H.isHermitian.eigenvalues i ≤ (t : ℝ))).card

/-- Helper for the positive control below: at `H = diag(0, 1)`, `t = 0`
    the leading-minor sequence of `H - 0•1 = diag(0, 1)` is exactly
    `(1, 0, 0)` — computed here entry-by-entry via `det_fin_one` /
    `det_fin_two` (`Matrix.det` does not kernel-reduce, so `decide`
    cannot check this directly). -/
private lemma leadingMinorSeq_diag01_eq :
    leadingMinorSeq
      ((Matrix.diagonal (fun i : Fin 2 => (i.val : ℚ))) - (0 : ℚ) • 1) =
    fun k => if k.val = 0 then (1 : ℚ) else 0 := by
  funext k
  rcases k with ⟨kv, hkv⟩
  interval_cases kv
  · simp [leadingMinorSeq]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_one]
    simp [Fin.castLE]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_two]
    simp

/-- **Positive control for the 2026-08-06 repair of
    `countEigsBelow_eq_spectrum_count`.** At `H = diag(0, 1)`, `t = 0`
    the leading-minor sequence of `H - 0•1 = diag(0, 1)` is `(1, 0, 0)`,
    so `countEigsBelow` reports `0` — but `0` IS an eigenvalue of
    `diag(0, 1)`, so the true count of eigenvalues `≤ 0` is `1`. The
    pre-repair axiom asserted `0 = 1` on this instance. This example
    machine-checks the left side of that refutation. -/
example :
    countEigsBelow (Matrix.diagonal (fun i : Fin 2 => (i.val : ℚ))) 0 = 0 := by
  unfold countEigsBelow
  rw [leadingMinorSeq_diag01_eq]
  unfold signChanges
  rw [List.countP_eq_zero]
  intro k hk
  fin_cases k <;> simp

/-- **The repaired hypothesis trips exactly at the countermodel:** the
    first leading principal minor of `diag(0, 1) - 0•1` vanishes, so the
    repaired `countEigsBelow_eq_spectrum_count` cannot be instantiated at
    `(diag(0, 1), t = 0)` — the two-sided guard that turns the s236
    counterexample into a permanent regression check. -/
example :
    leadingMinorSeq
      ((Matrix.diagonal (fun i : Fin 2 => (i.val : ℚ))) - (0 : ℚ) • 1)
      ⟨1, by omega⟩ = 0 := by
  simpa using congrFun leadingMinorSeq_diag01_eq ⟨1, by omega⟩

/-! ### ⚠ `countEigsBelow` is not an eigenvalue counter (session 802)

The 2026-08-06 repair added `hminors` to `countEigsBelow_eq_spectrum_count`,
with `diag(0, 1)` at `t = 0` as its countermodel. **The two axioms below did not
inherit that hypothesis**, while both docstrings say they "follow from
`countEigsBelow_eq_spectrum_count`". This section is the mechanical check on
that stated reason, and it comes out worse than "the derivation needs a
hypothesis you did not carry".

The witness is
`A = !![-1, 0, -2; 0, -2, 0; -2, 0, 1]`, whose middle row and column decouple,
so its real spectrum is `{-2, -√5, +√5}`. Its leading-minor sequence at `t` is
`(1, -1-t, (1+t)(2+t), (-2-t)(t²-5))`. At `t = -1` that is `(1, 0, 0, 4)` — two
consecutive zeros, which `signChanges` steps over, counting **1**. A thousandth
below, at `t = -1001/1000`, the signs are `(+, +, -, +)` and it counts **2**.

A smaller threshold with a larger count. Whatever `countEigsBelow` computes, it
is **not** the number of eigenvalues `≤ t` — for any assignment of eigenvalues
whatsoever, because that quantity is monotone in `t` by construction. That is
`no_eigenvalue_labelling_matches_countEigsBelow`, and it needs no spectral
theory, no real algebra, and not even the eigenvalues of this particular matrix:
monotonicity alone refutes it. Everything here is pure kernel — no
`native_decide`.

**What this does and does not settle.** It settles the *stated reason* of both
axioms below: the derivation they claim cannot run, because the parent is now
hypothesis-guarded and the guard fails exactly where a bisection with vanishing
minors lands. It does **not** settle whether the axioms are themselves false —
that needs `computableEigenvalues` evaluated to its limit at this matrix, which
is left open and named. Cf. the s801 rule that an agent-reported lead is a lead
until the kernel says otherwise.
-/

/-- The countermodel matrix: middle row/column decoupled, spectrum
`{-2, -√5, +√5}`. Chosen because its leading minors *both* vanish at `t = -1`,
which is the configuration `signChanges` mishandles. -/
private def sturmCounterexampleMatrix : Matrix (Fin 3) (Fin 3) ℚ :=
  !![-1, 0, -2; 0, -2, 0; -2, 0, 1]

/-- Leading minors at `t = -1`: `(1, 0, 0, 4)` — the two consecutive zeros. -/
private lemma leadingMinorSeq_sturm_neg_one :
    leadingMinorSeq (sturmCounterexampleMatrix - (-1 : ℚ) • 1) = ![1, 0, 0, 4] := by
  funext k
  rcases k with ⟨kv, hkv⟩
  interval_cases kv
  · simp [leadingMinorSeq]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_one]; simp [sturmCounterexampleMatrix]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_two]; simp [sturmCounterexampleMatrix]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_three]; simp [sturmCounterexampleMatrix]; norm_num

/-- Leading minors a thousandth lower: signs `(+, +, -, +)`, no zeros. -/
private lemma leadingMinorSeq_sturm_below :
    leadingMinorSeq (sturmCounterexampleMatrix - (-1001/1000 : ℚ) • 1)
      = ![1, 1/1000, -999/1000000, 3994001001/1000000000] := by
  funext k
  rcases k with ⟨kv, hkv⟩
  interval_cases kv
  · simp [leadingMinorSeq]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_one]; simp [sturmCounterexampleMatrix]; norm_num
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_two]; simp [sturmCounterexampleMatrix]; norm_num
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_three]; simp [sturmCounterexampleMatrix]; norm_num

/-- `countEigsBelow` reports **1** at `t = -1`, stepping over the double zero. -/
theorem countEigsBelow_sturm_neg_one :
    countEigsBelow sturmCounterexampleMatrix (-1) = 1 := by
  unfold countEigsBelow
  rw [leadingMinorSeq_sturm_neg_one]
  unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp

/-- `countEigsBelow` reports **2** a thousandth *below* `t = -1`. -/
theorem countEigsBelow_sturm_below :
    countEigsBelow sturmCounterexampleMatrix (-1001/1000) = 2 := by
  unfold countEigsBelow
  rw [leadingMinorSeq_sturm_below]
  unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp [List.countP_cons]; norm_num

/-- **`countEigsBelow` is not monotone in the threshold.** A counter of
"eigenvalues `≤ t`" cannot decrease as `t` rises; this one does. -/
theorem countEigsBelow_not_monotone :
    ∃ (A : Matrix (Fin 3) (Fin 3) ℚ) (s t : ℚ),
      s < t ∧ countEigsBelow A t < countEigsBelow A s :=
  ⟨sturmCounterexampleMatrix, -1001/1000, -1, by norm_num,
    by rw [countEigsBelow_sturm_neg_one, countEigsBelow_sturm_below]; norm_num⟩

/-- **No assignment of eigenvalues reproduces `countEigsBelow`.**

The strongest honest form of the finding, and the one that bit the two axioms
that used to stand below (deleted 2026-09-08, see the banner): there is no
function `e : Fin 3 → ℝ` — the true spectrum, a mislabelled
spectrum, any list of three reals at all — whose counting function agrees with
`countEigsBelow` on this matrix at every rational threshold. The proof uses only
that `{i | e i ≤ t}` grows with `t`, so it does not depend on which reals `e`
names, nor on any spectral theory.

Consequently the sentence "this follows from `countEigsBelow_eq_spectrum_count`",
which both deleted axioms' docstrings carried, was not available as written:
since the 2026-08-06 repair that parent holds only under `hminors`, and at the
threshold this matrix's bisection can reach, `hminors` fails. s802 stopped
there, at "the stated reason is gone"; s903 went the rest of the way and
refuted the statements themselves. -/
theorem no_eigenvalue_labelling_matches_countEigsBelow :
    ¬ ∃ e : Fin 3 → ℝ, ∀ t : ℚ,
      countEigsBelow sturmCounterexampleMatrix t
        = (Finset.univ.filter (fun i => e i ≤ (t : ℝ))).card := by
  rintro ⟨e, he⟩
  have hle : ((-1001/1000 : ℚ) : ℝ) ≤ ((-1 : ℚ) : ℝ) := by norm_num
  have hsub : (Finset.univ.filter (fun i => e i ≤ ((-1001/1000 : ℚ) : ℝ)))
      ⊆ (Finset.univ.filter (fun i => e i ≤ ((-1 : ℚ) : ℝ))) := by
    intro i hi
    simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hi ⊢
    exact le_trans hi hle
  have hcard := Finset.card_le_card hsub
  rw [← he, ← he, countEigsBelow_sturm_neg_one, countEigsBelow_sturm_below] at hcard
  omega

assert_no_sorry no_eigenvalue_labelling_matches_countEigsBelow
assert_no_sorry countEigsBelow_not_monotone
-- Pure kernel: the refutation must not itself rest on project debt, and in
-- particular must not use `native_decide` — a compiler-trusted countermodel
-- against a Sturm-sequence claim would be exactly the wrong instrument.
assert_pure_kernel no_eigenvalue_labelling_matches_countEigsBelow
assert_pure_kernel countEigsBelow_not_monotone
assert_pure_kernel countEigsBelow_sturm_neg_one
assert_pure_kernel countEigsBelow_sturm_below

/-! ### ⚠ Both bisection axioms were KERNEL-REFUTED and deleted (session 903)

`bisectLimit_is_eigenvalue_axiom` and `bisectNth_converges_to_ith_axiom` stood
here from session 236 to 2026-09-08. The s802 note above said the *stated
reason* for each was gone but that "what this axiom asserts may still be true …
kernel-refuting it needs `computableEigenvalues` evaluated to its limit at
`sturmCounterexampleMatrix`". The 2026-09-05 audit (unit S3) performed that
evaluation. Each axiom is FALSE **on its own** — `False` derives from each
alone, with no other project axiom in either closure.

The refutations below are stated in **hypothesis form**, taking each axiom's
statement as an argument, so they survive the axioms' deletion and are checkable
without them. Both are `assert_pure_kernel`. The two public wrappers keep their
names and their conclusions and now carry the classical Sturm hypothesis; they
follow the refutation section. -/

/-- The countermodel matrix as a `RatHermitian`. -/
private def sturmHermitian : RatHermitian 3 := ⟨sturmCounterexampleMatrix, by decide⟩

/-- The leading-minor sequence of the countermodel at an ARBITRARY threshold. -/
private lemma leadingMinorSeq_sturm_general (t : ℚ) :
    leadingMinorSeq (sturmCounterexampleMatrix - t • 1) =
      ![1, -1 - t, (1 + t) * (2 + t), -(2 + t) * (t ^ 2 - 5)] := by
  funext k
  rcases k with ⟨kv, hkv⟩
  interval_cases kv
  · simp [leadingMinorSeq]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_one]
    simp [sturmCounterexampleMatrix, Matrix.submatrix, Fin.castLE]
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_two]
    simp [sturmCounterexampleMatrix, Matrix.submatrix, Fin.castLE]
    ring
  · rw [leadingMinorSeq, dif_neg (by simp)]
    rw [Matrix.det_fin_three]
    simp [sturmCounterexampleMatrix, Matrix.submatrix, Fin.castLE]
    ring

-- (`countEigsBelow_sturm_neg_one` already exists at :712 — reused, not re-added.)

private lemma countEigsBelow_sturm_zero :
    countEigsBelow sturmCounterexampleMatrix 0 = 2 := by
  unfold countEigsBelow; rw [leadingMinorSeq_sturm_general]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp

private lemma countEigsBelow_sturm_neg_two :
    countEigsBelow sturmCounterexampleMatrix (-2) = 0 := by
  unfold countEigsBelow; rw [leadingMinorSeq_sturm_general]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  simp

private lemma countEigsBelow_sturm_open (t : ℚ) (h1 : -1 < t) (h2 : t < 0) :
    countEigsBelow sturmCounterexampleMatrix t = 2 := by
  unfold countEigsBelow; rw [leadingMinorSeq_sturm_general]; unfold signChanges
  rw [show (List.finRange 3) = [0, 1, 2] from rfl]
  have hp1 : 0 < (1 + t) * (2 + t) := mul_pos (by linarith) (by linarith)
  have hp2 : 0 < (-t + -2) * (t ^ 2 - 5) := mul_pos_of_neg_of_neg (by linarith) (by nlinarith)
  have hp2' : 0 < -(2 + t) * (t ^ 2 - 5) := mul_pos_of_neg_of_neg (by linarith) (by nlinarith)
  have hP : 0 < (1 + t) * (2 + t) * ((-t + -2) * (t ^ 2 - 5)) := mul_pos hp1 hp2
  have hb : (-1 - t) * ((1 + t) * (2 + t)) < 0 := mul_neg_of_neg_of_pos (by linarith) hp1
  have hb0 : (1 + t) * (2 + t) ≠ 0 := ne_of_gt hp1
  simp [List.countP_cons, hb0, hb]
  split_ifs <;> first | omega | (exfalso; linarith)

private lemma bisectInterval_sturm_tail (s : ℕ) : ∀ hi : ℚ, -1 < hi → hi ≤ 0 →
    bisectInterval sturmCounterexampleMatrix 1 (-1) hi s = (-1, -1 + (hi + 1) / 2 ^ s) := by
  induction s with
  | zero => intro hi _ _; simp [bisectInterval]
  | succ s ih =>
    intro hi h1 h2
    simp only [bisectInterval]
    have hmid1 : -1 < (-1 + hi) / 2 := by linarith
    have hmid2 : (-1 + hi) / 2 < 0 := by linarith
    rw [countEigsBelow_sturm_open _ hmid1 hmid2]
    simp only [show ¬ (2 ≤ 1) from by omega, if_false]
    rw [ih _ hmid1 hmid2.le]
    congr 1
    rw [pow_succ]; field_simp; ring

private lemma bisectInterval_sturm_head (s : ℕ) :
    bisectInterval sturmCounterexampleMatrix 1 (-4) 4 (s + 3) = (-1, -1 + 1 / 2 ^ s) := by
  simp only [bisectInterval]
  rw [show ((-4 : ℚ) + 4) / 2 = 0 from by norm_num, countEigsBelow_sturm_zero]
  simp only [show ¬ (2 ≤ 1) from by omega, if_false]
  rw [show ((-4 : ℚ) + 0) / 2 = -2 from by norm_num, countEigsBelow_sturm_neg_two]
  simp only [show (0 ≤ 1) from by omega, if_true]
  rw [show ((-2 : ℚ) + 0) / 2 = -1 from by norm_num, countEigsBelow_sturm_neg_one]
  simp only [le_refl, if_true]
  rw [bisectInterval_sturm_tail s 0 (by norm_num) le_rfl]
  norm_num

private lemma eigLowerBound_sturm : eigLowerBound sturmCounterexampleMatrix (by omega) = -4 := by
  decide +kernel

private lemma eigUpperBound_sturm : eigUpperBound sturmCounterexampleMatrix (by omega) = 4 := by
  decide +kernel

private lemma eigApprox_sturm_one (k : ℕ) :
    |eigApprox sturmHermitian (by omega) ⟨1, by omega⟩ k - (-1)| ≤ 1 / (2 * ((k : ℚ) + 1)) := by
  unfold eigApprox
  simp only
  change |bisectNth sturmCounterexampleMatrix 1
      (eigLowerBound sturmCounterexampleMatrix _) (eigUpperBound sturmCounterexampleMatrix _)
      (bisectStepsNeeded (eigUpperBound sturmCounterexampleMatrix _
        - eigLowerBound sturmCounterexampleMatrix _) k) - (-1)| ≤ _
  rw [eigLowerBound_sturm, eigUpperBound_sturm]
  have hprec := bisectStepsNeeded_precision (4 - (-4)) (by norm_num) k
  generalize hst : bisectStepsNeeded (4 - (-4)) k = st at hprec ⊢
  have hst3 : 3 ≤ st := by
    by_contra hlt
    push Not at hlt
    have h2 : (2 : ℚ) ^ st ≤ 4 := by
      interval_cases st <;> norm_num
    have hk : (1 : ℚ) / (2 * ((k : ℚ) + 1)) ≤ 1 / 2 := by
      rw [div_le_div_iff₀ (by positivity) (by norm_num)]
      have : (0 : ℚ) ≤ k := by positivity
      nlinarith
    have hpos : (0 : ℚ) < 2 ^ st := by positivity
    have : (4 - (-4) : ℚ) / 2 ^ st ≥ 2 := by
      rw [ge_iff_le, le_div_iff₀ hpos]; linarith
    linarith
  obtain ⟨s, rfl⟩ : ∃ s, st = s + 3 := ⟨st - 3, by omega⟩
  rw [bisectNth_eq_midpoint, bisectInterval_sturm_head s]
  simp only
  have hpow : (0 : ℚ) < 2 ^ s := by positivity
  have hprec' : (8 : ℚ) / 2 ^ (s + 3) ≤ 1 / (2 * ((k : ℚ) + 1)) := by
    have : (4 - (-4) : ℚ) = 8 := by norm_num
    rw [this] at hprec; exact hprec
  have heq : (-1 + (-1 + 1 / 2 ^ s)) / 2 - (-1 : ℚ) = 8 / 2 ^ (s + 3) / 2 := by
    rw [pow_add]; field_simp; ring
  rw [heq, abs_of_nonneg (by positivity)]
  have h8 : (0 : ℚ) ≤ 8 / 2 ^ (s + 3) := by positivity
  linarith

/-- **The bisection limit at index 1 is exactly `-1`.** -/
private lemma computableEigenvalues_sturm_one :
    (sturmHermitian.computableEigenvalues (by omega) ⟨1, by omega⟩).toReal = -1 := by
  set x := sturmHermitian.computableEigenvalues (by omega) ⟨1, by omega⟩ with hx
  have hb : ∀ k : ℕ, |x.toReal - (-1)| ≤ 3 / (2 * ((k : ℝ) + 1)) := by
    intro k
    have h1 := x.error_bound k
    have h2 : |(x.approx k : ℝ) - (-1)| ≤ 1 / (2 * ((k : ℝ) + 1)) := by
      have := eigApprox_sturm_one k
      have hcast : ((|eigApprox sturmHermitian (by omega) ⟨1, by omega⟩ k - (-1)| : ℚ) : ℝ)
          ≤ ((1 / (2 * ((k : ℚ) + 1)) : ℚ) : ℝ) := by exact_mod_cast this
      push_cast at hcast
      exact hcast
    calc |x.toReal - (-1)| = |(x.toReal - (x.approx k : ℝ)) + ((x.approx k : ℝ) - (-1))| := by
          ring_nf
      _ ≤ |x.toReal - (x.approx k : ℝ)| + |(x.approx k : ℝ) - (-1)| := abs_add_le _ _
      _ ≤ 1 / ((k : ℝ) + 1) + 1 / (2 * ((k : ℝ) + 1)) := add_le_add h1 h2
      _ = 3 / (2 * ((k : ℝ) + 1)) := by field_simp; ring
  by_contra hne
  have hpos : 0 < |x.toReal - (-1)| := abs_pos.mpr (sub_ne_zero.mpr hne)
  obtain ⟨N, hN⟩ := exists_nat_gt (3 / (2 * |x.toReal - (-1)|))
  have := hb N
  have hN1 : (0 : ℝ) < (N : ℝ) + 1 := by positivity
  have : 3 / (2 * ((N : ℝ) + 1)) < |x.toReal - (-1)| := by
    rw [div_lt_iff₀ (by positivity)]
    have : 3 / (2 * |x.toReal - (-1)|) < (N : ℝ) + 1 := by linarith
    rw [div_lt_iff₀ (by positivity)] at this
    linarith
  linarith

/-- The real spectrum of the countermodel is the root set of `(l+2)(l²-5)`. -/
private lemma mem_spectrum_sturm_iff (l : ℝ) :
    l ∈ spectrum ℝ sturmHermitian.toRealMatrix ↔ (l + 2) * (l ^ 2 - 5) = 0 := by
  rw [spectrum.mem_iff, Matrix.isUnit_iff_isUnit_det, isUnit_iff_ne_zero, not_not]
  rw [Matrix.algebraMap_eq_diagonal, Matrix.det_fin_three]
  simp [RatHermitian.toRealMatrix, sturmHermitian, sturmCounterexampleMatrix, Matrix.diagonal]
  constructor
  · intro h
    have h' : (l + 2) * (l ^ 2 - 5) = 0 := by linear_combination h
    rcases mul_eq_zero.mp h' with h1 | h1
    · exact Or.inl h1
    · exact Or.inr h1
  · intro h
    have h' : (l + 2) * (l ^ 2 - 5) = 0 := by rcases h with h1 | h1 <;> simp [h1]
    linear_combination h'

/-- `-1` is NOT an eigenvalue of the countermodel. -/
private lemma neg_one_notMem_spectrum_sturm :
    (-1 : ℝ) ∉ spectrum ℝ sturmHermitian.toRealMatrix := by
  rw [mem_spectrum_sturm_iff]
  norm_num

/-- The true spectrum of the countermodel, in increasing order. -/
private noncomputable def sturmSpectrumSorted : Fin 3 → ℝ :=
  ![-Real.sqrt 5, -2, Real.sqrt 5]

private lemma two_lt_sqrt_five : (2 : ℝ) < Real.sqrt 5 := by
  rw [show (2 : ℝ) = Real.sqrt 4 by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
  exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)

private lemma sturmSpectrumSorted_mem :
    ∀ j, sturmSpectrumSorted j ∈ spectrum ℝ sturmHermitian.toRealMatrix := by
  intro j
  rw [mem_spectrum_sturm_iff]
  fin_cases j <;> simp [sturmSpectrumSorted]

private lemma sturmSpectrumSorted_monotone : Monotone sturmSpectrumSorted := by
  have h := two_lt_sqrt_five
  rw [Fin.monotone_iff_le_succ]
  intro i
  fin_cases i <;> simp [sturmSpectrumSorted] <;> linarith

private lemma sturmSpectrumSorted_count :
    ∀ j : Fin 3, Finset.card
      (Finset.univ.filter (fun k => sturmSpectrumSorted k ≤ sturmSpectrumSorted j)) = j.val + 1 := by
  have h := two_lt_sqrt_five
  have h1 : ¬ (-2 : ℝ) ≤ -Real.sqrt 5 := by push Not; linarith
  have h2 : ¬ Real.sqrt 5 ≤ -Real.sqrt 5 := by push Not; linarith
  have h3 : ¬ Real.sqrt 5 ≤ -2 := by push Not; linarith
  have h4 : -Real.sqrt 5 ≤ -2 := by linarith
  have h5 : -Real.sqrt 5 ≤ Real.sqrt 5 := by linarith
  have h6 : (-2 : ℝ) ≤ Real.sqrt 5 := by linarith
  intro j
  rw [Finset.card_filter, Fin.sum_univ_three]
  fin_cases j <;> simp [sturmSpectrumSorted, h1, h2, h3, h4, h5, h6]

/-! ### The two hypothesis-form refutations -/

theorem bisectLimit_is_eigenvalue_hypothesis_yields_false
    (h : ∀ {n : ℕ} (H : RatHermitian n) (hn : 0 < n) (i : Fin n),
      (H.computableEigenvalues hn i).toReal ∈ spectrum ℝ (H.toRealMatrix)) :
    False :=
  neg_one_notMem_spectrum_sturm
    (computableEigenvalues_sturm_one ▸ h sturmHermitian (by omega) ⟨1, by omega⟩)

theorem bisectNth_converges_to_ith_hypothesis_yields_false
    (h : ∀ {n : ℕ} (H : RatHermitian n) (hn : 0 < n) (i : Fin n)
      (eigenvalues_sorted : Fin n → ℝ),
      Monotone eigenvalues_sorted →
      (∀ j, eigenvalues_sorted j ∈ spectrum ℝ (H.toRealMatrix)) →
      (∀ j, Finset.card
        (Finset.univ.filter (fun k => eigenvalues_sorted k ≤
            eigenvalues_sorted j)) = j.val + 1) →
      (H.computableEigenvalues hn i).toReal = eigenvalues_sorted i) :
    False := by
  have hh := h sturmHermitian (by omega) ⟨1, by omega⟩ sturmSpectrumSorted
    sturmSpectrumSorted_monotone sturmSpectrumSorted_mem sturmSpectrumSorted_count
  rw [computableEigenvalues_sturm_one] at hh
  simp [sturmSpectrumSorted] at hh

assert_no_sorry bisectLimit_is_eigenvalue_hypothesis_yields_false
assert_no_sorry bisectNth_converges_to_ith_hypothesis_yields_false
assert_pure_kernel bisectLimit_is_eigenvalue_hypothesis_yields_false
assert_pure_kernel bisectNth_converges_to_ith_hypothesis_yields_false
assert_pure_kernel computableEigenvalues_sturm_one
assert_pure_kernel neg_one_notMem_spectrum_sturm
assert_pure_kernel sturmSpectrumSorted_mem
assert_pure_kernel sturmSpectrumSorted_count

/-! ### The classical Sturm hypothesis

`signChanges` counts a `(0, nonzero)` pair as one change and a `(0, 0)` pair as
none.  For a general symmetric matrix that convention is simply wrong at a
threshold where a leading minor vanishes, which is what
`no_eigenvalue_labelling_matches_countEigsBelow` (above) and the two
`*_hypothesis_yields_false` theorems record.  For an **unreduced tridiagonal**
matrix it is exactly right: the leading minors then satisfy the three-term
recurrence `p (k+1) = (a k - t) * p k - (b k)^2 * p (k-1)`, so `p k = 0` forces
`p (k+1) = -(b k)^2 * p (k-1)` — consecutive zeros are impossible and the
neighbours of a zero always have opposite signs, which is precisely the case in
which this implementation's convention agrees with the classical
"a zero inherits the sign of its predecessor" rule.

This is the hypothesis the two theorems below carry, and it is the hypothesis
the classical algorithm has always carried (Parlett, *The Symmetric Eigenvalue
Problem* (1998), §8.4; Golub & Van Loan, *Matrix Computations*, §8.4.1). -/

/-- `A` is tridiagonal with no vanishing off-diagonal neighbour entry. -/
def IsUnreducedTridiagonal {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) : Prop :=
  (∀ i j : Fin n, i.val + 1 < j.val ∨ j.val + 1 < i.val → A i j = 0) ∧
  (∀ i : Fin n, ∀ h : i.val + 1 < n, A i ⟨i.val + 1, h⟩ ≠ 0)

instance {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) :
    Decidable (IsUnreducedTridiagonal A) := by
  unfold IsUnreducedTridiagonal; infer_instance

/-- **The countermodel fails the hypothesis**, so the restatements below are
not refuted by it: `A 0 2 = -2 ≠ 0` while `0 + 1 < 2`. -/
theorem sturmCounterexample_not_unreducedTridiagonal :
    ¬ IsUnreducedTridiagonal sturmCounterexampleMatrix := by
  decide

/-- **The hypothesis is not vacuous.**  Without this the restatements would be
a `sorry` on an unsatisfiable premise, which is the trap the `∀ t` lift of
`countEigsBelow_eq_spectrum_count`'s `hminors` falls into
(`hminors_forall_threshold_unsatisfiable`, below). -/
def pathTridiag3 : Matrix (Fin 3) (Fin 3) ℚ := !![0, 1, 0; 1, 0, 1; 0, 1, 0]

theorem pathTridiag3_isUnreducedTridiagonal :
    IsUnreducedTridiagonal pathTridiag3 := by
  decide

/-- **Why the obvious repair is not available.**  The parent
`countEigsBelow_eq_spectrum_count` was guarded on 2026-08-06 with
`hminors : ∀ k : Fin (n + 1), k.val ≠ 0 → leadingMinorSeq (H.entries - t • 1) k ≠ 0`
at a FIXED `t`.  The two theorems below quantify over no `t`, so the only way to
carry that guard is to demand it at every threshold — and that demand is
unsatisfiable for every rational Hermitian matrix of positive dimension, because
the `k = 1` minor is `H 0 0 - t` and vanishes at the rational `t = H 0 0`.
A `sorry` under it would be a `sorry` under `False`. -/
theorem hminors_forall_threshold_unsatisfiable
    {n : ℕ} (hn : 0 < n) (H : RatHermitian n) :
    ¬ (∀ t : ℚ, ∀ k : Fin (n + 1), k.val ≠ 0 →
        leadingMinorSeq (H.entries - t • 1) k ≠ 0) := by
  intro h
  refine h (H.entries ⟨0, hn⟩ ⟨0, hn⟩) ⟨1, by omega⟩ (by simp) ?_
  rw [leadingMinorSeq, dif_neg (by simp)]
  rw [Matrix.det_fin_one]
  simp [Fin.castLE]

assert_no_sorry sturmCounterexample_not_unreducedTridiagonal
assert_no_sorry pathTridiag3_isUnreducedTridiagonal
assert_no_sorry hminors_forall_threshold_unsatisfiable
assert_pure_kernel sturmCounterexample_not_unreducedTridiagonal
assert_pure_kernel pathTridiag3_isUnreducedTridiagonal
assert_pure_kernel hminors_forall_threshold_unsatisfiable

/-- **RESTATED 2026-09-08 (audit unit S3, `prop-2026-09-08-001`).**  The
2026-04 form of this theorem quantified over every `RatHermitian` and was
discharged against `bisectLimit_is_eigenvalue_axiom`.  Both are gone: the axiom
is kernel-refuted (`bisectLimit_is_eigenvalue_hypothesis_yields_false`) and was
deleted, and the unhypothesised statement is FALSE — at
`sturmCounterexampleMatrix` the bisection at index 1 converges to `-1`, which is
not an eigenvalue.

The conclusion is unchanged.  What changed is that the theorem now carries the
classical hypothesis under which the algorithm it describes is the classical
algorithm.  `sturmCounterexample_not_unreducedTridiagonal` records that the
countermodel does not satisfy it; `pathTridiag3_isUnreducedTridiagonal` records
that something does.

-- NOTE: open. Proving this needs, in order: (i) the Sturm-sequence count
--   `countEigsBelow A t = (Finset.univ.filter (fun i => eigenvalues i < t)).card`
--   for unreduced tridiagonal `A` — the three-term recurrence for the leading
--   minors, consecutive-zero impossibility, and induction on the leading
--   principal submatrices (~600-900 LOC in-house, charter-style; Mathlib has no
--   Sturm sequence and no `Matrix.inertia`); (ii) the Gershgorin bracket lemma
--   `μ ∈ spectrum ℝ H.toRealMatrix → eigLowerBound H.entries hn < μ ∧
--   μ < eigUpperBound H.entries hn`, which the file does not yet have
--   (~60 LOC over Mathlib's `eigenvalue_mem_ball`); (iii) the bisection
--   invariant `count lo ≤ i < count hi` and its Archimedean limit
--   (~150-250 LOC; the template is in the refutation lemmas above).
--   A compiler `#eval` smoke sweep supports the statement but does NOT
--   establish it: `countEigsBelow` is monotone and runs `0 → n` on four
--   unreduced tridiagonal matrices and non-monotone on the countermodel.
--   s904: (ii) and (iii) landed sorry-free in the decomposition section below
--   (`spectrum_mem_gershgorin_bracket`, `bisectInterval_count_invariant`,
--   `ComputableReal.toReal_eq_of_approx_near`), and
--   `bisectLimit_is_eigenvalue_of_sturm` closes this statement from
--   `IsSturmCount H.entries H.isHermitian.eigenvalues` alone. Only (i), the
--   Sturm count for unreduced tridiagonal matrices, remains. -/
theorem bisectLimit_is_eigenvalue {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (htri : IsUnreducedTridiagonal H.entries) (i : Fin n) :
    (H.computableEigenvalues hn i).toReal ∈
      spectrum ℝ (H.toRealMatrix) := by
  sorry

/-- **RESTATED 2026-09-08 (audit unit S3, `prop-2026-09-08-001`).**  Same
treatment as its sibling above, and the refutation here was sharper: the axiom's
own three hypotheses (`hsorted`, `hspec`, `hcount`) are all satisfiable at the
countermodel by the TRUE sorted spectrum `![-√5, -2, √5]`, and the axiom then
forced `-2` where the bisection actually converges to `-1`
(`bisectNth_converges_to_ith_hypothesis_yields_false`).  The visible cost of
that falsity: `RatHermitian.computableSpectralGap` returns `1` on this matrix
while the true gap is `√5 - 2`.

`hcount` forces `eigenvalues_sorted` injective, i.e. `n` distinct eigenvalues.
That is consistent with `htri` rather than in tension with it: an unreduced
symmetric tridiagonal matrix has simple eigenvalues.

-- NOTE: open. Same three prerequisites as `bisectLimit_is_eigenvalue`; this
--   statement is the stronger of the two and implies it.
--   s904: `bisectNth_converges_to_ith_of_sturm` closes this statement from
--   `IsSturmCount H.entries H.isHermitian.eigenvalues` — the same canonical
--   hypothesis as its sibling (`hcount` transfers it to the sorted
--   enumeration, `isSturmCount_of_eigenvalues`); only brick (i) remains. -/
theorem bisectNth_converges_to_ith {n : ℕ} (H : RatHermitian n)
    (hn : 0 < n) (htri : IsUnreducedTridiagonal H.entries) (i : Fin n)
    (eigenvalues_sorted : Fin n → ℝ)
    (hsorted : Monotone eigenvalues_sorted)
    (hspec : ∀ j, eigenvalues_sorted j ∈ spectrum ℝ (H.toRealMatrix))
    (hcount : ∀ j, Finset.card
      (Finset.univ.filter (fun k => eigenvalues_sorted k ≤
          eigenvalues_sorted j)) = j.val + 1) :
    (H.computableEigenvalues hn i).toReal = eigenvalues_sorted i := by
  sorry

/-! ### The bisection decomposition (session 904)

The NOTEs on the two restated theorems above name three prerequisites. This
section lands two of them sorry-free — **(ii)** the Gershgorin bracket and
**(iii)** the bisection invariant with its Archimedean limit — and reduces both
theorems to the third, **(i)** the Sturm count, which is stated here as the
hypothesis `IsSturmCount` and NOT proved (it is the ~600-900 LOC in-house brick).
The reductions `bisectLimit_is_eigenvalue_of_sturm` and
`bisectNth_converges_to_ith_of_sturm` are pure kernel; the two `sorry`s above
are untouched and route through nothing here.

Two things turned out simpler than the s903 pricing assumed.

* The invariant `countEigsBelow lo_s ≤ i < countEigsBelow hi_s` is preserved by
  `bisectInterval` with **no hypothesis on `countEigsBelow` at all**: the
  `if` condition is exactly the new left half and its negation exactly the new
  right half (`bisectInterval_count_invariant`). Monotonicity — which the
  countermodel refutes in general and which `IsSturmCount` restores — is needed
  only to seed the invariant at the Gershgorin endpoints.
* `bisectLimit_is_eigenvalue` needs no sorted enumeration. Under `IsSturmCount`
  the count strictly increases from `lo_s` to `hi_s`, so *some* eigenvalue lies
  in every `[lo_s, hi_s)`; the limit is therefore within `3/(2(k+1))` of the
  finite set of eigenvalues for every `k`, hence is one of them. Sorting enters
  only for the indexed statement `bisectNth_converges_to_ith`.

Both public reductions carry ONE hypothesis,
`IsSturmCount H.entries H.isHermitian.eigenvalues`: the indexed theorem's own
`hspec`/`hcount` transfer it to the sorted enumeration
(`isSturmCount_of_eigenvalues`), because an injective enumeration of `n`
spectrum points forces the spectrum to be simple and equal to `range e`. -/

/-- The Gershgorin radius, cast to `ℝ`, is the off-diagonal row sum of norms that
Mathlib's `eigenvalue_mem_ball` speaks about. -/
theorem gershRadius_cast {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) (k : Fin n) :
    ((gershRadius A k : ℚ) : ℝ) =
      ∑ j ∈ Finset.univ.erase k, ‖(A.map (fun q : ℚ => (q : ℝ))) k j‖ := by
  unfold gershRadius
  rw [← Finset.filter_ne' Finset.univ k, Finset.sum_filter, Rat.cast_sum]
  apply Finset.sum_congr rfl
  intro j _
  by_cases h : k = j
  · subst h; simp
  · rw [if_neg h, if_pos (Ne.symm h)]
    simp only [Matrix.map_apply, Real.norm_eq_abs, Rat.cast_abs]

/-- **(ii) Gershgorin bracket.** Every point of the real spectrum lies strictly
between `eigLowerBound` and `eigUpperBound`; the `∓ 1` slack in those two
definitions is what turns Mathlib's closed disc into strict inequalities.
Route: `spectrum ℝ A = spectrum ℝ A.toLin'` (`Matrix.spectrum_toLin'`),
spectrum-to-eigenvalue in finite dimension
(`Module.End.hasEigenvalue_iff_mem_spectrum`), then `eigenvalue_mem_ball`. -/
theorem spectrum_mem_gershgorin_bracket {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (μ : ℝ) (hμ : μ ∈ spectrum ℝ H.toRealMatrix) :
    (eigLowerBound H.entries hn : ℝ) < μ ∧ μ < (eigUpperBound H.entries hn : ℝ) := by
  have hev : Module.End.HasEigenvalue (Matrix.toLin' H.toRealMatrix) μ := by
    rw [Module.End.hasEigenvalue_iff_mem_spectrum, Matrix.spectrum_toLin']
    exact hμ
  obtain ⟨k, hk⟩ := eigenvalue_mem_ball hev
  rw [Metric.mem_closedBall, Real.dist_eq] at hk
  have hrad : ∑ j ∈ Finset.univ.erase k, ‖H.toRealMatrix k j‖ =
      (gershRadius H.entries k : ℝ) := (gershRadius_cast H.entries k).symm
  have hdiag : H.toRealMatrix k k = (H.entries k k : ℝ) := rfl
  rw [hrad, hdiag] at hk
  have hlo : eigLowerBound H.entries hn ≤ H.entries k k - gershRadius H.entries k - 1 := by
    unfold eigLowerBound
    have := Finset.inf'_le (fun i => H.entries i i - gershRadius H.entries i)
      (Finset.mem_univ k)
    linarith
  have hhi : H.entries k k + gershRadius H.entries k + 1 ≤ eigUpperBound H.entries hn := by
    unfold eigUpperBound
    have := Finset.le_sup' (fun i => H.entries i i + gershRadius H.entries i)
      (Finset.mem_univ k)
    linarith
  have hlo' : (eigLowerBound H.entries hn : ℝ) ≤
      (H.entries k k : ℝ) - (gershRadius H.entries k : ℝ) - 1 := by exact_mod_cast hlo
  have hhi' : (H.entries k k : ℝ) + (gershRadius H.entries k : ℝ) + 1 ≤
      (eigUpperBound H.entries hn : ℝ) := by exact_mod_cast hhi
  rw [abs_le] at hk
  constructor <;> linarith [hk.1, hk.2]

/-- The real spectrum of the complexified matrix is the real spectrum of the
real matrix. This is the bridge between Mathlib's `IsHermitian.eigenvalues`
(which live in `spectrum ℝ H.toComplexMatrix` via
`eigenvalues_mem_spectrum_real`) and the vocabulary of the two restated
theorems (`spectrum ℝ H.toRealMatrix`). Proof: both sides are "root of the
characteristic polynomial", and `charpoly` commutes with `map` along the
injective `ℝ →+* ℂ`. -/
theorem RatHermitian.mem_spectrum_toComplexMatrix_iff {n : ℕ} (H : RatHermitian n) (μ : ℝ) :
    μ ∈ spectrum ℝ H.toComplexMatrix ↔ μ ∈ spectrum ℝ H.toRealMatrix := by
  have hC : H.toComplexMatrix = H.toRealMatrix.map (Complex.ofRealHom : ℝ →+* ℂ) := by
    ext i j; simp [RatHermitian.toComplexMatrix]
  rw [hC, ← spectrum.algebraMap_mem_iff ℂ, Matrix.mem_spectrum_iff_isRoot_charpoly,
    Matrix.mem_spectrum_iff_isRoot_charpoly, Matrix.charpoly_map,
    Polynomial.IsRoot.def, Polynomial.IsRoot.def, Polynomial.eval_map,
    show (algebraMap ℝ ℂ μ) = Complex.ofRealHom μ from rfl, Polynomial.eval₂_hom]
  exact map_eq_zero_iff Complex.ofRealHom Complex.ofReal_injective

/-- **(iii) The bisection invariant.** If `countEigsBelow A lo ≤ i < countEigsBelow A hi`
holds at the start, it holds at every step: the `if` branch of `bisectInterval`
moves `lo` to a midpoint whose count is `≤ i` and the `else` branch moves `hi` to
one whose count is `> i`. No property of `countEigsBelow` is used — in
particular not monotonicity, which `countEigsBelow_not_monotone` refutes for a
general matrix. -/
theorem bisectInterval_count_invariant {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) (i : ℕ)
    (lo hi : ℚ) (hlo : countEigsBelow A lo ≤ i) (hhi : i < countEigsBelow A hi) (s : ℕ) :
    countEigsBelow A (bisectInterval A i lo hi s).1 ≤ i ∧
      i < countEigsBelow A (bisectInterval A i lo hi s).2 := by
  induction s generalizing lo hi with
  | zero => exact ⟨hlo, hhi⟩
  | succ s ih =>
    simp only [bisectInterval]
    split_ifs with h
    · exact ih _ _ h hhi
    · exact ih _ _ hlo (Nat.lt_of_not_le h)

/-- **(i) The Sturm count, as a hypothesis.** `e` is a *Sturm enumeration* for
`A` when, at every rational threshold `t`, `countEigsBelow A t` equals the number
of indices `j` with `e j < t` — **strictly** below. The strictness is forced by
`signChanges`' treatment of a trailing zero: at `t` an eigenvalue the last minor
`det(A - tI)` vanishes and the pair `(p_{n-1}, 0)` registers no change, so `t`
itself is not counted (the `1 × 1` case: minors `(1, a - t)`, count `1` iff
`a < t`).

**Why this is true for unreduced tridiagonal `A`** (Parlett, *The Symmetric
Eigenvalue Problem* (1998), §7.4/§8.4 (Sturm sequences); Golub & Van Loan,
*Matrix Computations*, Thm 8.4.1): the leading minors `p_k(t) = det(A_k - tI)`
obey `p_{k+1} = (a_k - t) p_k - b_k² p_{k-1}` with every `b_k ≠ 0`, so
`p_k = 0` forces `p_{k+1} = -b_k² p_{k-1} ≠ 0` with the sign opposite to
`p_{k-1}`: consecutive zeros never occur, and around an interior zero the
sequence crosses exactly once — which is exactly what `signChanges` counts for the
pair `(p_{k-1}, 0), (0, p_{k+1})` (no change, one change). With that convention
the classical theorem says the number of changes in `(p_0, …, p_n)(t)` is the
number of eigenvalues of `A` strictly below `t`, counted with multiplicity (all
`1` here, since unreduced tridiagonal matrices have simple spectrum).

**Why it is not vacuous.** `pathTridiag3 = !![0,1,0; 1,0,1; 0,1,0]` has
eigenvalues `-√2, 0, √2` and minor sequence `(1, -t, t² - 1, -t(t² - 2))`. At
`t = 0` that is `(1, 0, -1, 0)`: one change (`(0,-1)`), one eigenvalue below `0`.
At `t = 1`: `(1, -1, 0, 1)`, two changes, two eigenvalues below. At `t = 2`:
`(1, -2, 3, -4)`, three changes; at `t = -2`: `(1, 2, 3, 4)`, none. The
hypothesis is satisfiable with `e = ![-√2, 0, √2]` (and with Mathlib's own
`pathTridiag3`-Hermitian `eigenvalues`, up to the opaque permutation, which the
count does not see). It is, by contrast, provably FALSE at
`sturmCounterexampleMatrix` for every `e`
(`no_eigenvalue_labelling_matches_countEigsBelow`), so the two reductions
below are exactly as strong as the classical hypothesis and no stronger.

This is the hypothesis form of the parent `countEigsBelow_eq_spectrum_count`
with two corrections that the 2026-08-06 repair's `hminors` guard could not
make: strict `<` instead of `≤`, and quantification over every `t` (which
`hminors_forall_threshold_unsatisfiable` shows the guard cannot survive). -/
def IsSturmCount {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) (e : Fin n → ℝ) : Prop :=
  ∀ t : ℚ, countEigsBelow A t = (Finset.univ.filter (fun j => e j < (t : ℝ))).card

/-- Under a Sturm enumeration `countEigsBelow` is monotone in the threshold —
the property the countermodel lacks (`countEigsBelow_not_monotone`). -/
theorem countEigsBelow_mono_of_sturm {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) (e : Fin n → ℝ)
    (h : IsSturmCount A e) : Monotone (countEigsBelow A) := by
  intro s t hst
  rw [h s, h t]
  apply Finset.card_le_card
  intro j hj
  simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hj ⊢
  exact lt_of_lt_of_le hj (by exact_mod_cast hst)

/-- Under a Sturm enumeration the count never exceeds the dimension. -/
theorem countEigsBelow_le_of_sturm {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) (e : Fin n → ℝ)
    (h : IsSturmCount A e) (t : ℚ) : countEigsBelow A t ≤ n := by
  rw [h t]
  exact (Finset.card_filter_le _ _).trans (by simp)

/-- Sorted sandwich, lower half: if at most `i` entries of a monotone `e` lie
strictly below `t`, then `t ≤ e i` (else `e 0, …, e i` are `i + 1` of them). -/
theorem le_of_card_filter_lt_le {n : ℕ} (e : Fin n → ℝ) (he : Monotone e) (i : Fin n) (t : ℝ)
    (h : (Finset.univ.filter (fun j => e j < t)).card ≤ i.val) : t ≤ e i := by
  by_contra hlt
  push Not at hlt
  have hsub : Finset.Iic i ⊆ Finset.univ.filter (fun j => e j < t) := by
    intro j hj
    rw [Finset.mem_Iic] at hj
    simp only [Finset.mem_filter, Finset.mem_univ, true_and]
    exact lt_of_le_of_lt (he hj) hlt
  have := Finset.card_le_card hsub
  rw [Fin.card_Iic] at this
  omega

/-- Sorted sandwich, upper half: if more than `i` entries of a monotone `e` lie
strictly below `t`, then `e i < t` (else only `e 0, …, e (i-1)` can). -/
theorem lt_of_lt_card_filter_lt {n : ℕ} (e : Fin n → ℝ) (he : Monotone e) (i : Fin n) (t : ℝ)
    (h : i.val < (Finset.univ.filter (fun j => e j < t)).card) : e i < t := by
  by_contra hge
  push Not at hge
  have hsub : Finset.univ.filter (fun j => e j < t) ⊆ Finset.Iio i := by
    intro j hj
    simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hj
    rw [Finset.mem_Iio]
    by_contra hij
    push Not at hij
    exact absurd (lt_of_le_of_lt (he hij) hj) (not_lt.mpr hge)
  have := Finset.card_le_card hsub
  rw [Fin.card_Iio] at this
  omega

/-- **The Archimedean limit.** A `ComputableReal` whose approximations are
within `C/(k+1)` of `L` for every `k` has `toReal = L`. Generalises the inline
argument of `computableEigenvalues_sturm_one` (s903) from `L = -1, C = 1/2`. -/
theorem ComputableReal.toReal_eq_of_approx_near (x : ComputableReal) (L C : ℝ)
    (h : ∀ k : ℕ, |(x.approx k : ℝ) - L| ≤ C / ((k : ℝ) + 1)) : x.toReal = L := by
  have hb : ∀ k : ℕ, |x.toReal - L| ≤ (1 + C) / ((k : ℝ) + 1) := by
    intro k
    have h1 := x.error_bound k
    have h2 := h k
    calc |x.toReal - L|
        = |(x.toReal - (x.approx k : ℝ)) + ((x.approx k : ℝ) - L)| := by ring_nf
      _ ≤ |x.toReal - (x.approx k : ℝ)| + |(x.approx k : ℝ) - L| := abs_add_le _ _
      _ ≤ 1 / ((k : ℝ) + 1) + C / ((k : ℝ) + 1) := add_le_add h1 h2
      _ = (1 + C) / ((k : ℝ) + 1) := by ring
  by_contra hne
  have hpos : 0 < |x.toReal - L| := abs_pos.mpr (sub_ne_zero.mpr hne)
  obtain ⟨N, hN⟩ := exists_nat_gt ((1 + C) / |x.toReal - L|)
  have hbN := hb N
  have hN1 : (0 : ℝ) < (N : ℝ) + 1 := by positivity
  have hlt : (1 + C) / ((N : ℝ) + 1) < |x.toReal - L| := by
    rw [div_lt_iff₀ hpos] at hN
    rw [div_lt_iff₀ hN1]
    nlinarith
  linarith

/-- Seeding the invariant, left end: nothing lies below the Gershgorin floor. -/
theorem countEigsBelow_eigLowerBound_of_sturm {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (e : Fin n → ℝ) (hspec : ∀ j, e j ∈ spectrum ℝ H.toRealMatrix)
    (hsturm : IsSturmCount H.entries e) :
    countEigsBelow H.entries (eigLowerBound H.entries hn) = 0 := by
  rw [hsturm, Finset.card_eq_zero, Finset.filter_eq_empty_iff]
  intro j _
  exact not_lt.mpr (spectrum_mem_gershgorin_bracket H hn (e j) (hspec j)).1.le

/-- Seeding the invariant, right end: everything lies below the Gershgorin ceiling. -/
theorem countEigsBelow_eigUpperBound_of_sturm {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (e : Fin n → ℝ) (hspec : ∀ j, e j ∈ spectrum ℝ H.toRealMatrix)
    (hsturm : IsSturmCount H.entries e) :
    countEigsBelow H.entries (eigUpperBound H.entries hn) = n := by
  rw [hsturm]
  have : Finset.univ.filter (fun j => e j < (eigUpperBound H.entries hn : ℝ)) =
      Finset.univ := by
    rw [Finset.filter_eq_self]
    intro j _
    exact (spectrum_mem_gershgorin_bracket H hn (e j) (hspec j)).2
  rw [this, Finset.card_univ, Fintype.card_fin]

/-- `eigApprox` unfolded: bisection from the Gershgorin bracket for
`bisectStepsNeeded` steps. -/
theorem eigApprox_eq {n : ℕ} (H : RatHermitian n) (hn : 0 < n) (i : Fin n) (k : ℕ) :
    eigApprox H hn i k =
      bisectNth H.entries i.val (eigLowerBound H.entries hn) (eigUpperBound H.entries hn)
        (bisectStepsNeeded (eigUpperBound H.entries hn - eigLowerBound H.entries hn) k) := rfl

/-- The approximation sequence of `computableEigenvalues` is `eigApprox`. -/
theorem computableEigenvalues_approx {n : ℕ} (H : RatHermitian n) (hn : 0 < n) (i : Fin n)
    (k : ℕ) : (H.computableEigenvalues hn i).approx k = eigApprox H hn i k := rfl

/-- Under a monotone Sturm enumeration, the `i`-th entry lies in every bisection
interval `[lo_s, hi_s)` — the invariant read through the two sandwich lemmas. -/
theorem bisectInterval_sandwich_of_sturm {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (i : Fin n) (e : Fin n → ℝ) (he : Monotone e)
    (hspec : ∀ j, e j ∈ spectrum ℝ H.toRealMatrix) (hsturm : IsSturmCount H.entries e)
    (s : ℕ) :
    ((bisectInterval H.entries i.val (eigLowerBound H.entries hn)
        (eigUpperBound H.entries hn) s).1 : ℝ) ≤ e i ∧
      e i < ((bisectInterval H.entries i.val (eigLowerBound H.entries hn)
        (eigUpperBound H.entries hn) s).2 : ℝ) := by
  obtain ⟨hlo, hhi⟩ := bisectInterval_count_invariant H.entries i.val
    (eigLowerBound H.entries hn) (eigUpperBound H.entries hn)
    (by rw [countEigsBelow_eigLowerBound_of_sturm H hn e hspec hsturm]; exact Nat.zero_le _)
    (by rw [countEigsBelow_eigUpperBound_of_sturm H hn e hspec hsturm]; exact i.isLt) s
  rw [hsturm] at hlo hhi
  exact ⟨le_of_card_filter_lt_le e he i _ hlo, lt_of_lt_card_filter_lt e he i _ hhi⟩

/-- Under a monotone Sturm enumeration, `eigApprox` at precision index `k` is
within `1/(2(k+1))` of the `i`-th entry: midpoint and entry share an interval of
that width (`bisectStepsNeeded_precision`). -/
theorem eigApprox_near_of_sturm {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (i : Fin n) (e : Fin n → ℝ) (he : Monotone e)
    (hspec : ∀ j, e j ∈ spectrum ℝ H.toRealMatrix) (hsturm : IsSturmCount H.entries e)
    (k : ℕ) :
    |(eigApprox H hn i k : ℝ) - e i| ≤ (1 / 2) / ((k : ℝ) + 1) := by
  rw [eigApprox_eq]
  set lo := eigLowerBound H.entries hn
  set hi := eigUpperBound H.entries hn
  set st := bisectStepsNeeded (hi - lo) k
  have hle : lo ≤ hi := eigLowerBound_le_eigUpperBound H.entries hn
  obtain ⟨hlo_s, hhi_s⟩ := bisectInterval_sandwich_of_sturm H hn i e he hspec hsturm st
  have hmid := bisectNth_in_bisectInterval H.entries i.val lo hi hle st
  have hw := bisectInterval_width H.entries i.val lo hi st
  have hprec := bisectStepsNeeded_precision (hi - lo) (sub_nonneg.mpr hle) k
  have hmid1 : ((bisectInterval H.entries i.val lo hi st).1 : ℝ) ≤
      (bisectNth H.entries i.val lo hi st : ℝ) := by exact_mod_cast hmid.1
  have hmid2 : ((bisectNth H.entries i.val lo hi st : ℚ) : ℝ) ≤
      ((bisectInterval H.entries i.val lo hi st).2 : ℝ) := by exact_mod_cast hmid.2
  have hwidth : ((bisectInterval H.entries i.val lo hi st).2 : ℝ) -
      ((bisectInterval H.entries i.val lo hi st).1 : ℝ) ≤ 1 / (2 * ((k : ℝ) + 1)) := by
    have : (bisectInterval H.entries i.val lo hi st).2 -
        (bisectInterval H.entries i.val lo hi st).1 ≤ 1 / (2 * ((k : ℚ) + 1)) := by
      rw [hw]; exact hprec
    have h' := (Rat.cast_le (K := ℝ)).mpr this
    push_cast at h'
    exact h'
  have hid : (1 / 2 : ℝ) / ((k : ℝ) + 1) = 1 / (2 * ((k : ℝ) + 1)) := div_div 1 2 _
  rw [abs_le]
  constructor <;> linarith

/-- **Reduction of `bisectNth_converges_to_ith` to the Sturm count on the
sorted enumeration.** Same signature as the open theorem plus `hsturm`, stated
for the sorted enumeration the theorem already carries. `hcount` is not
consulted here — only monotonicity and spectrum membership are used — and is
retained for signature parity; it does the work in
`bisectNth_converges_to_ith_of_sturm` below, which trades this enumeration-
relative hypothesis for the canonical one. Pure kernel. -/
theorem bisectNth_converges_to_ith_of_sturm_enum {n : ℕ} (H : RatHermitian n)
    (hn : 0 < n) (i : Fin n)
    (eigenvalues_sorted : Fin n → ℝ)
    (hsorted : Monotone eigenvalues_sorted)
    (hspec : ∀ j, eigenvalues_sorted j ∈ spectrum ℝ (H.toRealMatrix))
    (_hcount : ∀ j, Finset.card
      (Finset.univ.filter (fun k => eigenvalues_sorted k ≤
          eigenvalues_sorted j)) = j.val + 1)
    (hsturm : IsSturmCount H.entries eigenvalues_sorted) :
    (H.computableEigenvalues hn i).toReal = eigenvalues_sorted i := by
  apply ComputableReal.toReal_eq_of_approx_near _ _ (1 / 2)
  intro k
  rw [computableEigenvalues_approx]
  exact eigApprox_near_of_sturm H hn i eigenvalues_sorted hsorted hspec hsturm k

/-- **The unsorted limit.** For ANY Sturm enumeration `e` valued in the spectrum
— no ordering, no injectivity — the bisection limit at every index is a spectrum
point. Each step's interval `[lo_s, hi_s)` contains some `e j` because the count
strictly increases across it; so the limit is within `3/(2(k+1))` of the finite
set `range e` for every `k`, and a positive minimum distance would contradict
that. -/
theorem bisectLimit_mem_spectrum_of_sturm_enum {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (i : Fin n) (e : Fin n → ℝ)
    (hspec : ∀ j, e j ∈ spectrum ℝ H.toRealMatrix) (hsturm : IsSturmCount H.entries e) :
    (H.computableEigenvalues hn i).toReal ∈ spectrum ℝ H.toRealMatrix := by
  set L := (H.computableEigenvalues hn i).toReal with hL
  have hnear : ∀ k : ℕ, ∃ j, |e j - L| ≤ (3 / 2) * (1 / ((k : ℝ) + 1)) := by
    intro k
    set lo := eigLowerBound H.entries hn
    set hi := eigUpperBound H.entries hn
    set st := bisectStepsNeeded (hi - lo) k
    have hle : lo ≤ hi := eigLowerBound_le_eigUpperBound H.entries hn
    obtain ⟨hlo_s, hhi_s⟩ := bisectInterval_count_invariant H.entries i.val lo hi
      (by rw [countEigsBelow_eigLowerBound_of_sturm H hn e hspec hsturm]; exact Nat.zero_le _)
      (by rw [countEigsBelow_eigUpperBound_of_sturm H hn e hspec hsturm]; exact i.isLt) st
    rw [hsturm] at hlo_s hhi_s
    obtain ⟨j, hj2, hj1⟩ :=
      Finset.exists_mem_notMem_of_card_lt_card (lt_of_le_of_lt hlo_s hhi_s)
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, not_lt] at hj2 hj1
    refine ⟨j, ?_⟩
    have hmid := bisectNth_in_bisectInterval H.entries i.val lo hi hle st
    have hw := bisectInterval_width H.entries i.val lo hi st
    have hprec := bisectStepsNeeded_precision (hi - lo) (sub_nonneg.mpr hle) k
    have herr := (H.computableEigenvalues hn i).error_bound k
    rw [computableEigenvalues_approx, eigApprox_eq] at herr
    have hmid1 : ((bisectInterval H.entries i.val lo hi st).1 : ℝ) ≤
        (bisectNth H.entries i.val lo hi st : ℝ) := by exact_mod_cast hmid.1
    have hmid2 : ((bisectNth H.entries i.val lo hi st : ℚ) : ℝ) ≤
        ((bisectInterval H.entries i.val lo hi st).2 : ℝ) := by exact_mod_cast hmid.2
    have hwidth : ((bisectInterval H.entries i.val lo hi st).2 : ℝ) -
        ((bisectInterval H.entries i.val lo hi st).1 : ℝ) ≤ 1 / (2 * ((k : ℝ) + 1)) := by
      have : (bisectInterval H.entries i.val lo hi st).2 -
          (bisectInterval H.entries i.val lo hi st).1 ≤ 1 / (2 * ((k : ℚ) + 1)) := by
        rw [hw]; exact hprec
      have h' := (Rat.cast_le (K := ℝ)).mpr this
      push_cast at h'
      exact h'
    have hid : (1 / 2 : ℝ) * (1 / ((k : ℝ) + 1)) = 1 / (2 * ((k : ℝ) + 1)) :=
      one_div_mul_one_div 2 _
    rw [abs_le] at herr ⊢
    constructor <;> linarith [herr.1, herr.2]
  by_contra hL_notin
  have hne : ∀ j, e j ≠ L := fun j h => hL_notin (h ▸ hspec j)
  have hne' : (Finset.univ : Finset (Fin n)).Nonempty := ⟨i, Finset.mem_univ i⟩
  set δ := Finset.univ.inf' hne' (fun j => |e j - L|) with hδ
  have hδpos : 0 < δ := by
    rw [hδ, Finset.lt_inf'_iff]
    intro j _
    exact abs_pos.mpr (sub_ne_zero.mpr (hne j))
  obtain ⟨N, hN⟩ := exists_nat_gt ((3 / 2) / δ)
  obtain ⟨j, hj⟩ := hnear N
  have hδle : δ ≤ |e j - L| := Finset.inf'_le (fun j => |e j - L|) (Finset.mem_univ j)
  have hN1 : (0 : ℝ) < (N : ℝ) + 1 := by positivity
  have hlt : (3 / 2) * (1 / ((N : ℝ) + 1)) < δ := by
    rw [div_lt_iff₀ hδpos] at hN
    rw [mul_one_div, div_lt_iff₀ hN1]
    nlinarith
  linarith

/-- **Reduction of `bisectLimit_is_eigenvalue` to the Sturm count**, with the
count taken against Mathlib's own `IsHermitian.eigenvalues` of the complexified
matrix — the canonical enumeration (with multiplicity) that the in-house Sturm
brick will be proved for. The `IsUnreducedTridiagonal` hypothesis of the open
theorem is deliberately NOT a parameter here: this reduction holds for every
`RatHermitian`, and tridiagonality enters only in discharging `hsturm`. Pure
kernel. -/
theorem bisectLimit_is_eigenvalue_of_sturm {n : ℕ} (H : RatHermitian n) (hn : 0 < n)
    (i : Fin n) (hsturm : IsSturmCount H.entries H.isHermitian.eigenvalues) :
    (H.computableEigenvalues hn i).toReal ∈ spectrum ℝ H.toRealMatrix :=
  bisectLimit_mem_spectrum_of_sturm_enum H hn i H.isHermitian.eigenvalues
    (fun j => (H.mem_spectrum_toComplexMatrix_iff _).mp
      (H.isHermitian.eigenvalues_mem_spectrum_real j))
    hsturm

/-- Mathlib's `IsHermitian.eigenvalues` of the complexified matrix enumerate
exactly the real spectrum of the real matrix
(`spectrum_real_eq_range_eigenvalues` through the real/complex bridge). -/
theorem RatHermitian.range_eigenvalues_eq_spectrum {n : ℕ} (H : RatHermitian n) :
    Set.range H.isHermitian.eigenvalues = spectrum ℝ H.toRealMatrix := by
  rw [← H.isHermitian.spectrum_real_eq_range_eigenvalues]
  ext μ
  exact H.mem_spectrum_toComplexMatrix_iff μ

/-- The `hcount` hypothesis of `bisectNth_converges_to_ith` forces the sorted
enumeration to be injective: equal values give equal `≤`-filters, hence equal
indices. -/
theorem injective_of_card_filter_le {n : ℕ} (e : Fin n → ℝ)
    (hcount : ∀ j, Finset.card
      (Finset.univ.filter (fun k => e k ≤ e j)) = j.val + 1) :
    Function.Injective e := by
  intro a b hab
  have ha := hcount a
  have hb := hcount b
  rw [hab] at ha
  exact Fin.ext (by omega)

/-- **Strict-below counts do not depend on the enumeration.** An injective
`e : Fin n → ℝ` valued in the spectrum takes `n` distinct spectrum values, so
`range e = range eigenvalues` (the latter has at most `n` points) — which also
forces Mathlib's `eigenvalues` to be injective, i.e. the spectrum to be simple.
Both filters are then images of the same set under injective maps. This is
where `hcount` earns its place in the signature of the open theorem. -/
theorem card_filter_lt_eq_eigenvalues {n : ℕ} (H : RatHermitian n) (e : Fin n → ℝ)
    (hspec : ∀ j, e j ∈ spectrum ℝ H.toRealMatrix) (hinj : Function.Injective e) (t : ℝ) :
    (Finset.univ.filter (fun j => e j < t)).card =
      (Finset.univ.filter (fun j => H.isHermitian.eigenvalues j < t)).card := by
  set ev := H.isHermitian.eigenvalues with hev
  have hsub : Finset.univ.image e ⊆ Finset.univ.image ev := by
    intro x hx
    rw [Finset.mem_image] at hx ⊢
    obtain ⟨j, _, rfl⟩ := hx
    have : e j ∈ Set.range ev := by rw [H.range_eigenvalues_eq_spectrum]; exact hspec j
    obtain ⟨k, hk⟩ := this
    exact ⟨k, Finset.mem_univ k, hk⟩
  have hcard_e : (Finset.univ.image e).card = n := by
    rw [Finset.card_image_of_injective _ hinj, Finset.card_univ, Fintype.card_fin]
  have hcard_ev : (Finset.univ.image ev).card ≤ n := by
    calc (Finset.univ.image ev).card ≤ (Finset.univ : Finset (Fin n)).card :=
          Finset.card_image_le
      _ = n := by rw [Finset.card_univ, Fintype.card_fin]
  have himg : Finset.univ.image e = Finset.univ.image ev :=
    Finset.eq_of_subset_of_card_le hsub (by rw [hcard_e]; exact hcard_ev)
  have hev_inj : Function.Injective ev := by
    have h1 : (Finset.univ.image ev).card = (Finset.univ : Finset (Fin n)).card := by
      rw [← himg, hcard_e, Finset.card_univ, Fintype.card_fin]
    have h2 := Finset.card_image_iff.mp h1
    rw [Finset.coe_univ] at h2
    exact Set.injOn_univ.mp h2
  calc (Finset.univ.filter (fun j => e j < t)).card
      = ((Finset.univ.filter (fun j => e j < t)).image e).card :=
        (Finset.card_image_of_injective _ hinj).symm
    _ = ((Finset.univ.image e).filter (fun x => x < t)).card := by
        rw [Finset.filter_image]
    _ = ((Finset.univ.image ev).filter (fun x => x < t)).card := by rw [himg]
    _ = ((Finset.univ.filter (fun j => ev j < t)).image ev).card := by
        rw [Finset.filter_image]
    _ = (Finset.univ.filter (fun j => ev j < t)).card :=
        Finset.card_image_of_injective _ hev_inj

/-- The canonical Sturm hypothesis transfers to any sorted enumeration that
satisfies the open theorem's `hspec` and `hcount`. -/
theorem isSturmCount_of_eigenvalues {n : ℕ} (H : RatHermitian n) (e : Fin n → ℝ)
    (hspec : ∀ j, e j ∈ spectrum ℝ H.toRealMatrix)
    (hcount : ∀ j, Finset.card
      (Finset.univ.filter (fun k => e k ≤ e j)) = j.val + 1)
    (hsturm : IsSturmCount H.entries H.isHermitian.eigenvalues) :
    IsSturmCount H.entries e := by
  intro t
  rw [hsturm t]
  exact (card_filter_lt_eq_eigenvalues H e hspec (injective_of_card_filter_le e hcount) t).symm

/-- **Reduction of `bisectNth_converges_to_ith` to the Sturm count** — the same
canonical hypothesis as `bisectLimit_is_eigenvalue_of_sturm`, against Mathlib's
`IsHermitian.eigenvalues`. Once brick (i) proves
`IsSturmCount H.entries H.isHermitian.eigenvalues` for unreduced tridiagonal
`H.entries`, BOTH open theorems above close through these two reductions. Pure
kernel. -/
theorem bisectNth_converges_to_ith_of_sturm {n : ℕ} (H : RatHermitian n)
    (hn : 0 < n) (i : Fin n)
    (eigenvalues_sorted : Fin n → ℝ)
    (hsorted : Monotone eigenvalues_sorted)
    (hspec : ∀ j, eigenvalues_sorted j ∈ spectrum ℝ (H.toRealMatrix))
    (hcount : ∀ j, Finset.card
      (Finset.univ.filter (fun k => eigenvalues_sorted k ≤
          eigenvalues_sorted j)) = j.val + 1)
    (hsturm : IsSturmCount H.entries H.isHermitian.eigenvalues) :
    (H.computableEigenvalues hn i).toReal = eigenvalues_sorted i :=
  bisectNth_converges_to_ith_of_sturm_enum H hn i eigenvalues_sorted hsorted hspec hcount
    (isSturmCount_of_eigenvalues H eigenvalues_sorted hspec hcount hsturm)

#check @IsSturmCount
#check @spectrum_mem_gershgorin_bracket
#check @bisectInterval_count_invariant
#check @bisectLimit_is_eigenvalue_of_sturm
#check @bisectNth_converges_to_ith_of_sturm

assert_no_sorry spectrum_mem_gershgorin_bracket
assert_no_sorry RatHermitian.mem_spectrum_toComplexMatrix_iff
assert_no_sorry bisectInterval_count_invariant
assert_no_sorry ComputableReal.toReal_eq_of_approx_near
assert_no_sorry bisectLimit_mem_spectrum_of_sturm_enum
assert_no_sorry bisectLimit_is_eigenvalue_of_sturm
assert_no_sorry bisectNth_converges_to_ith_of_sturm_enum
assert_no_sorry card_filter_lt_eq_eigenvalues
assert_no_sorry bisectNth_converges_to_ith_of_sturm
-- The reductions must not rest on project debt: `sorryAx`-free AND free of every
-- in-house axiom (the parent `countEigsBelow_eq_spectrum_count` in particular).
assert_pure_kernel spectrum_mem_gershgorin_bracket
assert_pure_kernel RatHermitian.mem_spectrum_toComplexMatrix_iff
assert_pure_kernel bisectInterval_count_invariant
assert_pure_kernel countEigsBelow_mono_of_sturm
assert_pure_kernel ComputableReal.toReal_eq_of_approx_near
assert_pure_kernel bisectLimit_mem_spectrum_of_sturm_enum
assert_pure_kernel bisectLimit_is_eigenvalue_of_sturm
assert_pure_kernel bisectNth_converges_to_ith_of_sturm_enum
assert_pure_kernel RatHermitian.range_eigenvalues_eq_spectrum
assert_pure_kernel card_filter_lt_eq_eigenvalues
assert_pure_kernel bisectNth_converges_to_ith_of_sturm


/-- Each Mathlib eigenvalue of a RatHermitian is in the real spectrum of the
    complex matrix. Direct application of Mathlib's eigenvalues_mem_spectrum_real. -/
theorem eigenvalue_in_spectrum {n : ℕ} [Fintype (Fin n)] [DecidableEq (Fin n)]
    (H : RatHermitian n) (i : Fin n) :
    H.isHermitian.eigenvalues i ∈ spectrum ℝ H.toComplexMatrix :=
  H.isHermitian.eigenvalues_mem_spectrum_real i

/-- Mathlib's `eigenvalues₀` (sorted in decreasing order, indexed by `Fin (card (Fin n))`)
    can be reversed to an increasing sequence by composing with `Fin.revPerm`.

    We use `eigenvalues₀` rather than `eigenvalues` because `eigenvalues` is defined as
    `eigenvalues₀ ∘ equivOfCardEq.symm` where `equivOfCardEq` uses `Classical.choice`
    (via `Trunc.out`), making the permutation opaque and its ordering behavior unprovable.
    In contrast, `eigenvalues₀` is directly proved `Antitone` by Mathlib, so composing
    with the antitone `Fin.revPerm` yields a `Monotone` function. -/
theorem eigenvalues₀_rev_monotone {n : ℕ} [Fintype (Fin n)] [DecidableEq (Fin n)]
    (H : RatHermitian n) :
    Monotone (H.isHermitian.eigenvalues₀ ∘ ⇑Fin.revPerm) :=
  H.isHermitian.eigenvalues₀_antitone.comp (fun _ _ h => Fin.rev_le_rev.mpr h)

/-! **DELETED (session 239): `RatHermitian.computableEigenvalues_agree`.**

    The theorem claimed
      `(H.computableEigenvalues hn i).toReal = H.isHermitian.eigenvalues i`.
    Mathlib defines `eigenvalues i = eigenvalues₀ ((equivOfCardEq _).symm i)`
    where `Fintype.equivOfCardEq` uses `Classical.choice` (via `Trunc.out`).
    The resulting permutation is opaque, so pointwise equality between our
    bisection (which produces the i-th *smallest* eigenvalue, deterministic)
    and Mathlib's `eigenvalues i` (which permutes by an opaque bijection)
    cannot be proved without reasoning about the opaque permutation.

    **Session 238 audit.** Attempted restatement against
    `eigenvalues₀ ∘ Fin.rev` (explicit ascending enumeration) hit a
    `Fin n` vs `Fin (Fintype.card (Fin n))` coercion wall that cascades
    through `Fintype.equivOfCardEq` (which itself invokes
    `Classical.choice`). Three restatement approaches failed. Rebuilding
    against a custom `sortedEigenvalues` helper without the choice-based
    bridge is a 100+ line task (out of scope).

    **Session 239 decision.** The theorem was unreferenced by any other
    code in PhysProof. Keeping a sorry on a known-malformed statement
    (CLAUDE.md §5 — "NEVER fake a proof") is worse than removing it.
    Deleted.

    To restore: write a `RatHermitian.sortedEigenvalues : Fin n → ℝ`
    helper that bypasses `Fintype.equivOfCardEq`, then state and prove
    `(H.computableEigenvalues hn i).toReal = H.sortedEigenvalues i`
    from the restated `bisectNth_converges_to_ith` — which now carries
    `IsUnreducedTridiagonal` and is itself open. **Not** from the axiom that
    used to sit under it: that axiom was kernel-refuted and deleted on
    2026-09-08, so the s239 restoration route as written would have imported a
    false statement. -/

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
    then discretize, then run the 102-character BF program.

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

/-! **DELETED (session 239): `RatHermitian.gapDetector_agrees`.**

    The theorem statement was FALSE as written, with a documented
    n=2 Pauli-X counterexample (session 203 audit):
      H.entries = !!![[0, 1], [1, 0]]; eigenvalues {−1, +1}, gap = 2.
      All hypotheses satisfied with Δ = 1, scale = 3, but
      `toFiniteSpectrum 3 = [⌊0·3⌋.toNat, ⌊0·3⌋.toNat] = [0, 0]`
      (because `toFiniteSpectrum` uses diagonal entries, not
      eigenvalues). `hasGap [0, 0]` returns `false`, refuting the
      conclusion.

    The theorem was unreferenced by any downstream code (only
    comment mentions in PredictionEquivalence.lean and this file).
    Since the statement was false, unreferenced, and blocked on a
    `toFiniteSpectrum` redesign that is out of scope, it is
    deleted rather than kept as an open sorry on a false claim.

    To restore the intended content (gap-detector agreement after
    fixing `toFiniteSpectrum` to use `eigApprox`): redesign
    `toFiniteSpectrum` per the fix plan in the session-203 audit,
    then restate against the new definition. -/

/-! ### Truncation error (infinite → finite)

The full Courant-Fischer min-max principle states:
  λ_k(T) = inf_{dim V = k} sup_{x ∈ V, ‖x‖=1} ⟨Tx, x⟩
       = sup_{codim W = k-1} inf_{x ∈ W, ‖x‖=1} ⟨Tx, x⟩

The "trivial direction" packaged here is: for any nonzero vector x in any
subspace V, the global Rayleigh-quotient infimum (over all nonzero vectors
in H) is at most the Rayleigh quotient at x. This is the *easy* half of
the min-max inequality — restriction to a smaller set can only raise the
infimum. The hard half (constructing the witnessing subspace at each k
that matches the k-th eigenvalue from above) remains open as the
`_unconditional` companion.

Reference: Reed & Simon Vol IV, Thm XIII.1; Bhatia *Matrix Analysis* Ch III. -/

/-- **Trivial direction of Courant-Fischer (provable).**

    For any continuous linear operator `T` on a Hilbert space `H` and any
    natural-number cap `N`, the global infimum of `T`'s Rayleigh quotient
    over all nonzero vectors of `H` is at most the Rayleigh quotient at
    any nonzero vector inside any subspace `V` of dimension at most `N`.

    Mathematical content: this is the "easy half" of Courant-Fischer
    min-max — the smallest eigenvalue (= iInf of the Rayleigh quotient)
    of a self-adjoint operator is bounded above by every Rayleigh
    quotient achieved on every subspace. Combined with the (harder) tight
    direction it gives the full min-max characterization.

    Replaces the session-244 `opaque ... ; axiom .placeholder` which had
    no Lean content. The new statement is concrete, vacuous-checked
    against `V = ⊤, x ≠ 0` (then both sides reduce to the same iInf and
    the bound holds with equality on a witness), and provable in ~5 lines
    via `ciInf_le` plus the `bddBelow` consequence of
    `ContinuousLinearMap.rayleighQuotient_le_norm`. -/
def TruncationEigenvalueUpperBoundHolds
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : H →L[ℂ] H) (N : ℕ) : Prop :=
  ∀ (V : Submodule ℂ H), Module.finrank ℂ V ≤ N →
    ∀ (x : V), (x : H) ≠ 0 →
      (⨅ y : { y : H // y ≠ 0 }, T.rayleighQuotient y.val) ≤
        T.rayleighQuotient (x : H)

/-- The Rayleigh-quotient infimum is bounded below by `-‖T‖`.
    Helper for `truncation_eigenvalue_upper_bound`: gives the `BddBelow`
    hypothesis required by `ciInf_le`. -/
private theorem rayleighQuotient_bddBelow
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (T : H →L[ℂ] H) :
    BddBelow (Set.range fun y : { y : H // y ≠ 0 } => T.rayleighQuotient y.val) := by
  refine ⟨-‖T‖, ?_⟩
  rintro r ⟨y, rfl⟩
  -- |T.rayleighQuotient y.val| ≤ ‖T‖, so -‖T‖ ≤ T.rayleighQuotient y.val.
  have hle : |T.rayleighQuotient y.val| ≤ ‖T‖ := T.rayleighQuotient_le_norm y.val
  linarith [abs_le.mp hle]

/-- **Truncation upper bound (easy direction of Courant-Fischer).**

    For a self-adjoint continuous operator `T` on a Hilbert space and any
    natural `N`, the global Rayleigh-quotient infimum is bounded above by
    every Rayleigh-quotient value attained on every subspace of dimension
    `≤ N`. This is the trivial "restriction raises the inf" half; see the
    `_unconditional` companion below for the harder tight direction.

    Self-adjointness and `2 ≤ N` are not strictly required for the easy
    direction (which is purely set-theoretic via `ciInf_le`), but they
    are kept as documentary hypotheses recording the intended physical
    setting (self-adjoint Hamiltonian, at least 2-dim truncation for a
    spectral gap). -/
theorem truncation_eigenvalue_upper_bound
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : H →L[ℂ] H) (_hsa : IsSelfAdjoint T)
    (N : ℕ) (_hN : 2 ≤ N) :
    TruncationEigenvalueUpperBoundHolds T N := by
  intro V _hV x hx
  -- Apply `ciInf_le` with the bounded-below witness from the helper
  -- `rayleighQuotient_bddBelow`, instantiated at the nonzero subtype
  -- element `⟨(x : H), hx⟩`.
  exact ciInf_le (rayleighQuotient_bddBelow T) (⟨(x : H), hx⟩)

-- `courant_fischer_intermediate_k_axiom` RETIRED s476.
-- The L2 Mathlib-debt axiom for the intermediate-k Courant-Fischer
-- min-max was closed sorry-free in
-- `PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean` via
-- `courant_fischer_min_max` (commit 6c4432411). The theorem
-- `truncation_eigenvalue_upper_bound_unconditional` below now references
-- the proved theorem directly (commit ba8181d59).

/-- **UNCONDITIONAL Courant-Fischer min-max — axiom-discharged (session 396).**

    The full min-max characterization: for a self-adjoint operator `T` on
    a finite-dim Hilbert space `H`, the `k+1`-dim Courant-Fischer
    inf-sup of the Rayleigh quotient *is itself an eigenvalue* of `T`
    — the hard direction generalizing Mathlib's smallest/largest cases.

    **Session 394 reformulation.** The pre-394 conclusion `∃ (lam : ℝ),
    lam = X` for a fixed expression `X` was VACUOUS — provable by
    `⟨X, rfl⟩` without using any hypothesis about `T`. The honest form
    asserts that the inf-sup IS an eigenvalue of `T`, mirroring
    Mathlib's `LinearMap.IsSymmetric.hasEigenvalue_iInf_of_finiteDimensional`
    for the smallest case (which is `k = 0`). The conclusion no longer
    factors through a trivial existential.

    **Session 396 discharge.** Replaced the `sorry` body with a call to
    `courant_fischer_intermediate_k_axiom` — the named Mathlib-debt
    axiom keying off the intermediate-`k` min-max gap. Mirrors s394's
    `clebschGordanDecomp_unconditional` pattern: the honesty boundary
    sits at an explicit, named, registered axiom rather than a silent
    `sorry`. This moves the theorem from the `open` honest-count bucket
    to the `axiom-discharged` bucket, where it is visible to
    `#print axioms` and tracked in `mathlibDebtItems`.

    Reference: Reed & Simon Vol IV, Thm XIII.1; Bhatia *Matrix Analysis*
    Thm III.1.2. Mathlib v4.30.0-rc1 has the smallest-eigenvalue case
    (`LinearMap.IsSymmetric.hasEigenvalue_iInf_of_finiteDimensional`) and
    largest-eigenvalue case (`...iSup_of_finiteDimensional`), but no
    intermediate-`k` min-max for arbitrary index. Companion to the
    conditional-form `truncation_eigenvalue_upper_bound` above. -/
theorem truncation_eigenvalue_upper_bound_unconditional
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    [FiniteDimensional ℂ H]
    (T : H →L[ℂ] H) (hsa : IsSelfAdjoint T)
    (k : ℕ) (hk : k < Module.finrank ℂ H) :
    -- Courant-Fischer: the inf over (k+1)-dim subspaces V of the sup over
    -- nonzero x in V of the Rayleigh quotient *is* an eigenvalue of T
    -- (cast to ℂ since `T : H →ₗ[ℂ] H` carries ℂ-valued eigenvalues).
    Module.End.HasEigenvalue (T : H →ₗ[ℂ] H)
      (((⨅ V : { V : Submodule ℂ H // Module.finrank ℂ V = k + 1 },
          ⨆ x : { x : V.val // (x : H) ≠ 0 },
            T.rayleighQuotient (x : H)) : ℝ) : ℂ) :=
  -- ST-A8 retirement (s476): replaced
  -- `courant_fischer_intermediate_k_axiom T hsa k hk`
  -- with the now-proved `PhysProof.Analysis.Hermitian.courant_fischer_min_max`,
  -- which composes 21 sub-helpers (≤ direction via weighted-avg-bound,
  -- ≥ direction via Cauchy-interlacing pigeonhole, both `le_antisymm`-combined
  -- in courant_fischer_min_max_step). The expression
  -- `⨅ V, ⨆ x, T.rayleighQuotient` matches `courantFischerValue T k`
  -- definitionally.
  PhysProof.Analysis.Hermitian.courant_fischer_min_max T hsa k hk

/-! ### Type checks -/

#check RatHermitian
#check RatHermitian.toRealMatrix
#check RatHermitian.computableEigenvalues
#check RatHermitian.computableSpectralGap
#check RatHermitian.toFiniteSpectrum
#check TruncationEigenvalueUpperBoundHolds
#check truncation_eigenvalue_upper_bound
#check truncation_eigenvalue_upper_bound_unconditional
#print axioms truncation_eigenvalue_upper_bound

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry RatHermitian.isHermitian
assert_no_sorry truncation_eigenvalue_upper_bound
assert_no_sorry truncation_eigenvalue_upper_bound_unconditional
end PhysProof
-- ============================================================
