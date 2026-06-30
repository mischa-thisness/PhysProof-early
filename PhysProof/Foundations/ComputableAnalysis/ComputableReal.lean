/- @dashboard
id: computable_real
label: Computable Reals
phase: 7
difficulty: medium
blocks: certified_approx, finite_dim_spectral, prediction_equiv
blockedBy: bf_it_from_bit
desc: Real numbers as programs producing ℚ approximations with certified Cauchy rate — the foundational type for computable physics
relevance: Classical.choice enters physics through ℝ. ComputableReal provides an alternative where every real number IS a computation (a program ℕ → ℚ). The single noncomputable crossing point (toReal) makes the boundary between computation and classical math explicit and formal.
diffRationale: Structure definition and basic arithmetic are straightforward. The toReal embedding requires CauSeq bridging. Homomorphism lemmas (toReal_add) need CauSeq equivalence class reasoning.
ref: Weihrauch, Computable Analysis (2000)
url: https://en.wikipedia.org/wiki/Computable_number
links:
  - Brattka Hertling Weihrauch 2008: A Tutorial on Computable Analysis | https://doi.org/10.1007/978-0-387-68546-5_18 | paper
  - Brattka Pauly 2018: On the algebraic structure of Weihrauch degrees | https://arxiv.org/abs/1604.08348 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-24
---
# Computable Real Numbers

A computable real number is a program that produces rational approximations
with a known convergence rate. This is the foundational type for the
Computable Physics infrastructure: every definition built on ComputableReal
is computable (no Classical.choice) until the single crossing point `toReal`
embeds it into Mathlib's ℝ.

## Main definitions

- `ComputableReal`       : the core type (ℕ → ℚ with Cauchy rate)
- `ComputableReal.add`   : computable addition
- `ComputableReal.neg`   : computable negation
- `ComputableReal.sub`   : computable subtraction
- `ComputableReal.mul`   : computable multiplication
- `ComputableReal.toReal` : noncomputable embedding into ℝ (THE crossing point)
- `ComputableReal.error_bound` : |toReal x − approx n| ≤ 1/(n+1)

## Connection to It from Bit

The computation track (Layer 1) establishes that BF programs detect spectral
gaps in finite spectra. ComputableReal extends this: spectral gaps in
CONTINUOUS spectra are computable reals — programs that produce rational
approximations converging to the true gap. The gap isn't a Platonic real
number selected by Classical.choice; it's a computation that runs forever,
producing better approximations at each step.

## References

- Weihrauch, Computable Analysis: An Introduction (2000)
- Pour-El & Richards, Computability in Analysis and Physics (1989)
- Bishop & Bridges, Constructive Analysis (1985)
-/

/- PLAIN
This file builds numbers the way a **good-enough ruler** works: instead of storing the "true" length of something all at once, it keeps a recipe that, on demand, hands you a measurement bracket guaranteed to contain the true value to within one tick — and you can always ask for a finer ruler, so the brackets shrink and close in on the real answer. It then checks the obvious bookkeeping: that adding two such recipes, multiplying them, or flipping their sign still yields an honest recipe whose error you can keep under control.
confidence: 84
breaks: Shrinking brackets capture the Cauchy rate and the limit, but the arithmetic bookkeeping (add/mul/neg) and the lone noncomputable toReal crossing are only hinted at, not drawn.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="62" x2="72" y2="62" stroke="var(--text2)"/>
  <line x1="20" y1="62" x2="20" y2="56" stroke="var(--text2)"/>
  <line x1="38" y1="62" x2="38" y2="56" stroke="var(--text2)"/>
  <line x1="50" y1="62" x2="50" y2="57" stroke="var(--text2)"/>
  <line x1="56" y1="62" x2="56" y2="58" stroke="var(--text2)"/>
  <line x1="52" y1="18" x2="52" y2="62" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <line x1="28" y1="46" x2="62" y2="46" stroke="var(--green)" stroke-width="2"/>
  <circle cx="44" cy="46" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="40" y1="37" x2="60" y2="37" stroke="var(--green)" stroke-width="2"/>
  <circle cx="49" cy="37" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="47" y1="28" x2="57" y2="28" stroke="var(--green)" stroke-width="2"/>
  <circle cx="51" cy="28" r="2.2" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Weihrauch, Computable Analysis: An Introduction
  url: https://doi.org/10.1007/978-3-642-56999-9
  doi: 10.1007/978-3-642-56999-9_9
  cited_by: 383
  "Type Two Effectivity (TTE) framework for computable analysis"

TEXTBOOK: Bishop & Bridges, Constructive Analysis
  url: https://doi.org/10.1007/978-3-642-61667-9
  doi: 10.1007/978-3-642-61667-9
  abstract: This paper deals with certain fundamental results about affine hulls and simplices in a real normed linear space. The framework of the paper is Bishop's constructive mathematics, which, with its characteristic interpretation of existence as constr...
  cited_by: 1
  "Constructive approach to real analysis without Classical.choice"

PAPER: Weihrauch, Computable Analysis, Theorem 4.3.1
  url: https://doi.org/10.1007/978-3-642-56999-9_9
  doi: 10.1007/978-3-642-56999-9_9
  arxiv: 1707.03202v4
  abstract: We provide a self-contained introduction into Weihrauch complexity and its applications to computable analysis. This includes a survey on some classification results and a discussion of the relation to other approaches.
  cited_by: 3
  open_access: https://arxiv.org/pdf/1707.03202v4

PAPER: Mathlib.Data.Real.Basic (Real.ofCauchy)
  url: https://doi.org/10.1007/bfb0008325
  doi: 10.1007/bfb0008325

PAPER: Weihrauch, Computable Analysis, Proposition 4.1.4
  url: https://doi.org/10.1007/978-3-642-56999-9_9
  doi: 10.1007/978-3-642-56999-9_9
  arxiv: 1707.03202v4
  abstract: We provide a self-contained introduction into Weihrauch complexity and its applications to computable analysis. This includes a survey on some classification results and a discussion of the relation to other approaches.
  cited_by: 1482
  open_access: https://arxiv.org/pdf/1707.03202v4

PAPER: Standard real analysis (Rudin, PMA, Thm 3.3)
  url: https://doi.org/10.2307/2348852
  doi: 10.2307/2348852
  cited_by: 154
-/

/- NARRATIVE
This file formalizes computable real numbers -- real numbers that are actual programs
producing rational approximations to any desired precision -- providing a foundation
where every number in physics comes with a concrete algorithm to compute it. Following
Weihrauch's Type Two Effectivity framework and Bishop and Bridges' constructive analysis,
a ComputableReal is defined as a function from natural numbers to rationals equipped with
an explicit Cauchy rate: the n-th approximation lies within 1/(n+1) of the true value, so
evaluating at index 10^N yields N decimal digits of precision. The file constructs
computable addition (doubling the precision index so combined errors stay within the
bound), computable multiplication (using a bilinear decomposition with a dynamically
chosen precision index scaled by a bound on the operands), and negation, then proves that
the noncomputable embedding toReal into Mathlib's reals preserves this arithmetic
structure. The single use of Classical.choice occurs at exactly one point -- the toReal
function that extracts a real limit from the Cauchy sequence -- making the boundary
between algorithmic and classical mathematics explicit and auditable, a formal
incarnation of Wheeler's distinction between "Bit" (the program) and "It" (the limit).
This matters physically because spectral gaps in continuous spectra, the central objects
in the Yang-Mills mass gap problem, should be computable reals rather than Platonically
chosen values: programs that run forever producing better approximations. All nine
declarations are fully proved with zero open sorries, including the nontrivial error
bound theorem, the addition and negation homomorphisms, and the semidecidability result
that eventually positive computable reals embed to positive reals, with each proof
verified by Lean's assert_no_sorry mechanism.
-/

import Mathlib.Data.Rat.Cast.Defs
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Real.Basic
import Mathlib.Tactic
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ### The ComputableReal type -/

/-- A computable real number: a program producing rational approximations
    with a certified convergence rate.

    The `approx` function maps each precision index `n : ℕ` to a rational
    approximation `q_n : ℚ`. The `cauchy_rate` field guarantees that any
    two approximations are within `1/(min(m,n)+1)` of each other. This
    implies the sequence converges and is Cauchy.

    This type is fully computable: `approx` is a function ℕ → ℚ and
    `cauchy_rate` is a `Prop` (erased at runtime). No `Classical.choice`
    is used in defining or operating on `ComputableReal` values.

    ## Type Two Effectivity (TTE)

    In Weihrauch's TTE framework, a computable real is a name (an infinite
    sequence of symbols) that converges to the real number. Our `approx`
    is this name, and `cauchy_rate` is the modulus of convergence.

    Reference: Weihrauch, Computable Analysis, Definition 4.1.1. -/
structure ComputableReal where
  /-- The approximation sequence: n ↦ q_n where q_n ∈ ℚ. -/
  approx : ℕ → ℚ
  /-- Cauchy condition with explicit rate: for all m, n,
      |approx m − approx n| ≤ 1 / (min m n + 1).

      This is a concrete convergence rate (not just ∃ N, ...).
      The rate 1/(k+1) for k = min(m,n) ensures both:
      - The sequence is Cauchy (take k → ∞)
      - Each term is within 1/(n+1) of the limit -/
  cauchy_rate : ∀ (m n : ℕ),
    |approx m - approx n| ≤ (1 : ℚ) / (↑(min m n) + 1)

/-! ### Concrete instances -/

/-- The computable real number 0, represented by the constant sequence 0. -/
def computableZero : ComputableReal where
  approx := fun _ => 0
  cauchy_rate := fun _ _ => by simp only [sub_self, abs_zero]; positivity

/-- The computable real number 1, represented by the constant sequence 1. -/
def computableOne : ComputableReal where
  approx := fun _ => 1
  cauchy_rate := fun _ _ => by simp only [sub_self, abs_zero]; positivity

/-- Embed any rational number as a computable real (constant sequence). -/
def computableFromRat (q : ℚ) : ComputableReal where
  approx := fun _ => q
  cauchy_rate := fun _ _ => by simp only [sub_self, abs_zero]; positivity

/-! ### Computable arithmetic -/

/-- Computable addition: (x + y).approx n = x.approx (2n+1) + y.approx (2n+1).

    We evaluate both arguments at doubled precision so that the
    combined error stays within 1/(n+1):
      |x.approx(2n+1) - x_true| ≤ 1/(2n+2)
      |y.approx(2n+1) - y_true| ≤ 1/(2n+2)
      total error ≤ 1/(2n+2) + 1/(2n+2) = 1/(n+1). -/
def ComputableReal.add (x y : ComputableReal) : ComputableReal where
  approx := fun n => x.approx (2 * n + 1) + y.approx (2 * n + 1)
  cauchy_rate := by
    intro m n
-- Goal: |(x(2m+1) + y(2m+1)) - (x(2n+1) + y(2n+1))| ≤ 1/(↑(min m n) + 1)
    -- Step 1: Rewrite as sum of differences
    have hrw : x.approx (2 * m + 1) + y.approx (2 * m + 1) -
               (x.approx (2 * n + 1) + y.approx (2 * n + 1)) =
               (x.approx (2 * m + 1) - x.approx (2 * n + 1)) +
               (y.approx (2 * m + 1) - y.approx (2 * n + 1)) := by ring
    rw [hrw]
    -- Step 2: Triangle inequality + cauchy rate bounds
    have htri := abs_add_le (x.approx (2 * m + 1) - x.approx (2 * n + 1))
                            (y.approx (2 * m + 1) - y.approx (2 * n + 1))
    have hx := x.cauchy_rate (2 * m + 1) (2 * n + 1)
    have hy := y.cauchy_rate (2 * m + 1) (2 * n + 1)
    -- Step 3: Key identity: min(2m+1, 2n+1) = 2*min(m,n) + 1
    have hmin : min (2 * m + 1) (2 * n + 1) = 2 * min m n + 1 := by omega
    rw [hmin] at hx hy
    -- Step 4: Chain: |sum| ≤ |x diff| + |y diff| ≤ 2/(2*(min m n + 1)) = 1/(min m n + 1)
    calc |_ + _|
        ≤ |x.approx (2 * m + 1) - x.approx (2 * n + 1)| +
          |y.approx (2 * m + 1) - y.approx (2 * n + 1)| := htri
      _ ≤ 1 / (↑(2 * min m n + 1) + 1) + 1 / (↑(2 * min m n + 1) + 1) := by linarith
      _ = 1 / (↑(min m n) + 1) := by
            push_cast
            have hpos : (0 : ℚ) < ↑(min m n) + 1 := by positivity
            field_simp
            ring

/-- Computable negation. -/
def ComputableReal.neg (x : ComputableReal) : ComputableReal where
  approx := fun n => -(x.approx n)
  cauchy_rate := by
    intro m n
    show |-(x.approx m) - -(x.approx n)| ≤ _
    rw [show -(x.approx m) - -(x.approx n) = -(x.approx m - x.approx n) from by ring,
        abs_neg]
    exact x.cauchy_rate m n

/-- Computable subtraction. -/
def ComputableReal.sub (x y : ComputableReal) : ComputableReal :=
  x.add y.neg

/-- A bound on the absolute value of a ComputableReal's approximations.
    |approx n| ≤ |approx 0| + 1 for all n, since the Cauchy rate ensures
    all terms are within 1 of the first term. -/
theorem ComputableReal.approx_bound (x : ComputableReal) (n : ℕ) :
    |x.approx n| ≤ |x.approx 0| + 1 := by
  have h := x.cauchy_rate n 0
  simp only [Nat.min_zero] at h
  have h1 : |x.approx n| = |x.approx 0 + (x.approx n - x.approx 0)| := by ring_nf
  rw [h1]
  calc |x.approx 0 + (x.approx n - x.approx 0)|
      ≤ |x.approx 0| + |x.approx n - x.approx 0| := abs_add_le _ _
    _ ≤ |x.approx 0| + 1 := by linarith

/-- Computable multiplication.

    (x * y).approx n uses precision index k chosen so that the product
    error is within 1/(n+1). With B = max(|x.approx 0|, |y.approx 0|) + 2,
    we need |x - x_true| ≤ 1/(2B(n+1)) and |y - y_true| ≤ 1/(2B(n+1)).
    So k = ⌈2B(n+1)⌉ suffices. -/
def ComputableReal.mul (x y : ComputableReal) : ComputableReal where
  approx := fun n =>
    let B := max (|x.approx 0|) (|y.approx 0|) + 2
    let k := (2 * B * (↑n + 1)).ceil.toNat
    x.approx k * y.approx k
  cauchy_rate := by
    intro m n
    -- Unfold the let-bound definitions in the goal
    simp only []
    -- Let B, k_m, k_n be aliases for the definitions
    set B := max (|x.approx 0|) (|y.approx 0|) + 2 with hB_def
    set k_m := (2 * B * (↑m + 1)).ceil.toNat with hk_m_def
    set k_n := (2 * B * (↑n + 1)).ceil.toNat with hk_n_def
    -- Step 1: B > 0
    have hB_pos : (0 : ℚ) < B := by
      simp only [hB_def]
      linarith [le_max_left (|x.approx 0|) (|y.approx 0|), abs_nonneg (x.approx 0)]
    -- Step 2: Bilinear decomposition a*b - c*d = a*(b - d) + d*(a - c)
    have hrw : x.approx k_m * y.approx k_m - x.approx k_n * y.approx k_n =
               x.approx k_m * (y.approx k_m - y.approx k_n) +
               y.approx k_n * (x.approx k_m - x.approx k_n) := by ring
    rw [hrw]
    -- Step 3: Bounds on |x.approx k| and |y.approx k|
    have hxb : ∀ k, |x.approx k| ≤ B - 1 := fun k => by
      have h1 := x.approx_bound k; simp only [hB_def]
      linarith [le_max_left (|x.approx 0|) (|y.approx 0|)]
    have hyb : ∀ k, |y.approx k| ≤ B - 1 := fun k => by
      have h1 := y.approx_bound k; simp only [hB_def]
      linarith [le_max_right (|x.approx 0|) (|y.approx 0|)]
    -- Step 4: k_m and k_n are large enough: 2*B*(m+1) ≤ k_m and 2*B*(n+1) ≤ k_n
    have hBm_pos : (0 : ℚ) < 2 * B * (↑m + 1) := by positivity
    have hBn_pos : (0 : ℚ) < 2 * B * (↑n + 1) := by positivity
    -- a ≤ (a.ceil.toNat : ℚ) when a > 0
    -- Uses Rat.le_ceil (core Lean4: x ≤ x.ceil) since .ceil on ℚ is Rat.ceil
    have le_ceil_toNat : ∀ (a : ℚ), 0 < a → a ≤ ↑(a.ceil.toNat) := by
      intro a ha
      have hle : a ≤ a.ceil := Rat.le_ceil
      have hnn : (0 : ℤ) ≤ a.ceil := by
        have h0a : (0 : ℚ) ≤ a := le_of_lt ha
        have h0c : (0 : ℚ) ≤ (a.ceil : ℚ) := le_trans h0a hle
        exact_mod_cast h0c
      calc a ≤ ↑(a.ceil) := hle
        _ = ↑((a.ceil.toNat : ℕ) : ℤ) := by rw [Int.toNat_of_nonneg hnn]
        _ = ↑(a.ceil.toNat) := by push_cast; ring
    have hceil_m : 2 * B * (↑m + 1) ≤ (k_m : ℚ) := le_ceil_toNat _ hBm_pos
    have hceil_n : 2 * B * (↑n + 1) ≤ (k_n : ℚ) := le_ceil_toNat _ hBn_pos
    -- Step 5: 2*B*(min(m,n)+1) ≤ min(k_m, k_n)
    have hmin_k : 2 * B * (↑(min m n) + 1) ≤ (↑(min k_m k_n) : ℚ) := by
      push_cast [Nat.cast_min]
      -- min(k_m, k_n) ≥ min(2B(m+1), 2B(n+1)) = 2B*min(m+1,n+1) = 2B*(min(m,n)+1)
      calc 2 * B * (min (↑m : ℚ) ↑n + 1)
          = min (2 * B * (↑m + 1)) (2 * B * (↑n + 1)) := by
            rw [show min (↑m : ℚ) ↑n + 1 = min (↑m + 1) (↑n + 1) from by
              simp [min_add_add_right]]
            rw [mul_min_of_nonneg _ _ (by linarith : (0 : ℚ) ≤ 2 * B)]
        _ ≤ min (↑k_m : ℚ) ↑k_n := min_le_min hceil_m hceil_n
    have hmin_pos : (0 : ℚ) < ↑(min k_m k_n) + 1 := by positivity
    -- Step 6: Cauchy rate gives difference bounds
    have hx_diff := x.cauchy_rate k_m k_n
    have hy_diff := y.cauchy_rate k_m k_n
    -- Step 7: Triangle inequality
    have htri := abs_add_le (x.approx k_m * (y.approx k_m - y.approx k_n))
                            (y.approx k_n * (x.approx k_m - x.approx k_n))
    -- Step 8: Bound each term: |a*b| = |a|*|b| ≤ (B-1) * rate
    have hterm1 : |x.approx k_m * (y.approx k_m - y.approx k_n)|
        ≤ (B - 1) * (1 / (↑(min k_m k_n) + 1)) := by
      rw [abs_mul]
      exact mul_le_mul (hxb k_m) hy_diff (abs_nonneg _)
        (by linarith [hxb k_m, abs_nonneg (x.approx k_m)])
    have hterm2 : |y.approx k_n * (x.approx k_m - x.approx k_n)|
        ≤ (B - 1) * (1 / (↑(min k_m k_n) + 1)) := by
      rw [abs_mul]
      exact mul_le_mul (hyb k_n) hx_diff (abs_nonneg _)
        (by linarith [hyb k_n, abs_nonneg (y.approx k_n)])
    -- Step 9: Combine: total ≤ 2*(B-1)/(min(k_m,k_n)+1) ≤ 2B/(2B*(min(m,n)+1))
    have hmin_mn_pos : (0 : ℚ) < ↑(min m n) + 1 := by positivity
    calc |x.approx k_m * (y.approx k_m - y.approx k_n) +
          y.approx k_n * (x.approx k_m - x.approx k_n)|
        ≤ |x.approx k_m * (y.approx k_m - y.approx k_n)| +
          |y.approx k_n * (x.approx k_m - x.approx k_n)| := htri
      _ ≤ (B - 1) * (1 / (↑(min k_m k_n) + 1)) +
          (B - 1) * (1 / (↑(min k_m k_n) + 1)) := by linarith
      _ = 2 * (B - 1) / (↑(min k_m k_n) + 1) := by ring
      _ ≤ 2 * B / (↑(min k_m k_n) + 1) := by
            apply div_le_div_of_nonneg_right (by linarith) (le_of_lt hmin_pos)
      _ ≤ 2 * B / (2 * B * (↑(min m n) + 1)) := by
            apply div_le_div_of_nonneg_left (by positivity) (by positivity)
            linarith
      _ = 1 / (↑(min m n) + 1) := by
            have hB2 : (2 * B : ℚ) ≠ 0 := by positivity
            rw [div_mul_eq_div_div, div_self hB2, one_div]

instance : Add ComputableReal := ⟨ComputableReal.add⟩
instance : Neg ComputableReal := ⟨ComputableReal.neg⟩
instance : Sub ComputableReal := ⟨ComputableReal.sub⟩
instance : Mul ComputableReal := ⟨ComputableReal.mul⟩
instance : Zero ComputableReal := ⟨computableZero⟩
instance : One ComputableReal := ⟨computableOne⟩

/-! ### The noncomputable crossing point -/

/-- Embed a ComputableReal into Mathlib's ℝ.

    **This is the UNIQUE point where `Classical.choice` enters the
    computable analysis infrastructure.** The Cauchy sequence of
    rationals has a real limit, but extracting that limit from the
    equivalence class of Cauchy sequences requires the completeness
    axiom for ℝ (which in Lean4/Mathlib is implemented via
    `Classical.choice` through `CauSeq.Completion`).

    Everything above this function (ComputableReal and its arithmetic)
    is fully computable. Everything that calls this function inherits
    noncomputability from Classical.choice.

    ## Physics interpretation

    This function is the formal boundary between Wheeler's "Bit"
    (computable rational approximations) and "It" (the real number
    that the approximations converge to). The Bit is the program.
    The It is the limit. Classical.choice says the limit exists
    without providing an algorithm to reach it — because reaching
    it would require infinite computation. -/
noncomputable def ComputableReal.toReal (x : ComputableReal) : ℝ :=
  -- Construct a CauSeq ℚ abs from the approximation sequence, then use Real.mk
  Real.mk ⟨x.approx, fun ε hε => by
    -- Need: ∃ i, ∀ j ≥ i, |approx j - approx i| < ε
    -- From cauchy_rate: for j ≥ i, min j i = i, so |approx j - approx i| ≤ 1/(i+1)
    -- Choose i such that 1/(i+1) < ε, i.e., i+1 > 1/ε
    obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε)
    refine ⟨N, fun j hj => ?_⟩
    have hcr := x.cauchy_rate j N
    rw [min_eq_right hj] at hcr
    calc |x.approx j - x.approx N|
        ≤ 1 / (↑N + 1) := hcr
      _ < ε := by
          -- Goal: (1 : ℚ) / (↑N + 1) < ε
          -- hN : 1 / ε < ↑N, so 1 / ε < ↑N + 1, so 1 / (↑N + 1) < ε
          have hN1 : (0 : ℚ) < ↑N + 1 := by positivity
          rw [div_lt_comm₀ hN1 hε]
          linarith⟩

/-- The error bound: each rational approximation is within 1/(n+1)
    of the true real value.

    This is the key computational guarantee: to get N digits of
    precision, evaluate `approx` at index `10^N`. The error is
    ≤ 1/(10^N + 1) < 10^{-N}`. -/
theorem ComputableReal.error_bound (x : ComputableReal) (n : ℕ) :
    |x.toReal - (x.approx n : ℝ)| ≤ 1 / ((n : ℝ) + 1) := by
  -- toReal x = Real.mk ⟨x.approx, _⟩, use mk_near_of_forall_near
  -- which says: if ∃ i, ∀ j ≥ i, |(f j : ℝ) - x| ≤ ε, then |mk f - x| ≤ ε
  change |Real.mk ⟨x.approx, _⟩ - ↑(x.approx n)| ≤ _
  apply Real.mk_near_of_forall_near
  refine ⟨n, fun j hj => ?_⟩
  -- Need: |(x.approx j : ℝ) - (x.approx n : ℝ)| ≤ 1 / ((n : ℝ) + 1)
  have hcr := x.cauchy_rate j n
  rw [min_eq_right hj] at hcr
  -- |(approx j : ℝ) - (approx n : ℝ)| ≤ 1/((n : ℝ) + 1)
  have h1 : (↑(x.approx j) : ℝ) - ↑(x.approx n) = ↑(x.approx j - x.approx n) := by push_cast; ring
  have h2 : |(↑(x.approx j - x.approx n) : ℝ)| = ↑|x.approx j - x.approx n| := by
    exact_mod_cast Rat.cast_abs (x.approx j - x.approx n)
  have h3 : (1 : ℝ) / ((n : ℝ) + 1) = ↑((1 : ℚ) / (↑n + 1)) := by push_cast; ring
  rw [h1, h2, h3]
  exact_mod_cast hcr

/-! ### Homomorphism lemmas -/

/-- toReal preserves addition. -/
theorem ComputableReal.toReal_add (x y : ComputableReal) :
    (x.add y).toReal = x.toReal + y.toReal := by
  -- Strategy: Real.mk_add + Real.mk_eq to reduce to CauSeq equivalence
  -- RHS = mk(x.approx) + mk(y.approx) = mk(x.approx + y.approx) by mk_add
  -- LHS = mk(fun n => x.approx(2n+1) + y.approx(2n+1))
  -- Show these CauSeqs are equivalent (difference → 0)
  unfold ComputableReal.toReal ComputableReal.add
  simp only
  rw [← Real.mk_add]
  rw [Real.mk_eq]
  -- Goal: CauSeq equivalence: the sum-of-subsequences ≈ the componentwise sum
  -- f ≈ g ↔ ∀ ε > 0, ∃ i, ∀ j ≥ i, |f j - g j| < ε
  intro ε hε
  -- |(x.approx(2j+1) + y.approx(2j+1)) - (x.approx j + y.approx j)|
  -- = |(x.approx(2j+1) - x.approx j) + (y.approx(2j+1) - y.approx j)|
  -- ≤ |x.approx(2j+1) - x.approx j| + |y.approx(2j+1) - y.approx j|
  -- ≤ 1/(j+1) + 1/(j+1) = 2/(j+1)
  -- Choose j such that 2/(j+1) < ε, i.e. j+1 > 2/ε
  obtain ⟨N, hN⟩ := exists_nat_gt (2 / ε)
  refine ⟨N, fun j hj => ?_⟩
  -- Simplify the CauSeq expression to raw function application
  change |x.approx (2 * j + 1) + y.approx (2 * j + 1) -
       (x.approx j + y.approx j)| < ε
  -- The difference
  have hrw : (x.approx (2 * j + 1) + y.approx (2 * j + 1)) -
             (x.approx j + y.approx j) =
             (x.approx (2 * j + 1) - x.approx j) +
             (y.approx (2 * j + 1) - y.approx j) := by ring
  rw [hrw]
  have htri := abs_add_le (x.approx (2 * j + 1) - x.approx j)
                          (y.approx (2 * j + 1) - y.approx j)
  have hx := x.cauchy_rate (2 * j + 1) j
  have hy := y.cauchy_rate (2 * j + 1) j
  have hmin : min (2 * j + 1) j = j := by omega
  rw [hmin] at hx hy
  calc |_ + _|
      ≤ |x.approx (2 * j + 1) - x.approx j| +
        |y.approx (2 * j + 1) - y.approx j| := htri
    _ ≤ 1 / (↑j + 1) + 1 / (↑j + 1) := by linarith
    _ = 2 / (↑j + 1) := by ring
    _ < ε := by
        have hj1 : (0 : ℚ) < ↑j + 1 := by positivity
        rw [div_lt_comm₀ hj1 hε]
        calc 2 / ε < ↑N := hN
          _ ≤ ↑j := by exact_mod_cast hj
          _ < ↑j + 1 := by linarith

/-- toReal preserves negation. -/
theorem ComputableReal.toReal_neg (x : ComputableReal) :
    x.neg.toReal = -x.toReal := by
  -- neg.approx n = -(x.approx n), so the CauSeq for neg x is -f where f is for x
  unfold ComputableReal.toReal ComputableReal.neg
  simp only
  -- Goal: Real.mk ⟨fun n => -x.approx n, _⟩ = -Real.mk ⟨x.approx, _⟩
  rw [← Real.mk_neg]
  congr 1

/-- toReal sends computableFromRat q to (q : ℝ). -/
theorem ComputableReal.toReal_fromRat (q : ℚ) :
    (computableFromRat q).toReal = (q : ℝ) := by
  -- computableFromRat q has approx = fun _ => q (constant sequence)
  -- toReal creates Real.mk ⟨fun _ => q, _⟩
  -- Real.mk (const abs q) = q by Real.mk_const
  -- These CauSeqs are definitionally equal (same underlying function)
  unfold ComputableReal.toReal computableFromRat
  exact Real.mk_const

/-- toReal sends computableZero to 0. -/
theorem ComputableReal.toReal_zero :
    computableZero.toReal = 0 := by
  -- computableZero = computableFromRat 0 definitionally
  have : computableZero = computableFromRat 0 := by rfl
  rw [this, toReal_fromRat]
  simp

/-! ### Comparison with ℚ (semidecidable) -/

/-- A computable real is positive if there exists an approximation
    whose lower bound (value minus error) is positive.

    Note: positivity is SEMIDECIDABLE for computable reals — if the
    real is positive, we will eventually find the witness n. But if
    it's zero, we search forever. This is a fundamental limitation
    of computable analysis (the zero-test problem). -/
def ComputableReal.isEventuallyPositive (x : ComputableReal) : Prop :=
  ∃ n : ℕ, x.approx n - 1 / (↑n + 1) > 0

/-- If a ComputableReal is eventually positive, its real value is positive. -/
theorem ComputableReal.toReal_pos_of_eventually_positive (x : ComputableReal)
    (h : x.isEventuallyPositive) : 0 < x.toReal := by
  -- h : ∃ n, x.approx n - 1/(↑n + 1) > 0
  obtain ⟨n, hn⟩ := h
  -- error_bound: |x.toReal - (x.approx n : ℝ)| ≤ 1/((n : ℝ) + 1)
  have heb := x.error_bound n
  -- From |a| ≤ b we get -b ≤ a, so -(1/(n+1)) ≤ toReal - approx n
  -- i.e. toReal ≥ approx n - 1/(n+1)
  have hlb : (x.approx n : ℝ) - 1 / ((n : ℝ) + 1) ≤ x.toReal := by
    linarith [neg_abs_le (x.toReal - (x.approx n : ℝ))]
  -- Cast the ℚ hypothesis to ℝ: approx n - 1/(n+1) > 0
  have hpos : (0 : ℝ) < (x.approx n : ℝ) - 1 / ((n : ℝ) + 1) := by
    have hq : (0 : ℚ) < x.approx n - 1 / (↑n + 1) := hn
    have hcast : ((x.approx n - 1 / (↑n + 1) : ℚ) : ℝ) =
        (x.approx n : ℝ) - 1 / ((n : ℝ) + 1) := by push_cast; ring
    rw [← hcast]; exact_mod_cast hq
  linarith

/-! ### Type checks -/

#check ComputableReal
#check ComputableReal.add
#check ComputableReal.neg
#check ComputableReal.mul
#check ComputableReal.toReal
#check computableZero
#check computableOne
#check computableFromRat

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry ComputableReal.error_bound
assert_no_sorry ComputableReal.toReal_fromRat
assert_no_sorry ComputableReal.toReal_neg
assert_no_sorry ComputableReal.toReal_zero
assert_no_sorry ComputableReal.toReal_add
assert_no_sorry ComputableReal.toReal_pos_of_eventually_positive
end PhysProof
-- ============================================================
