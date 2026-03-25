/- @dashboard
id: computable_real
label: Computable Reals
phase: 6
difficulty: medium
blocks: certified_approx, finite_dim_spectral, prediction_equiv
blockedBy: bf_it_from_bit
desc: Real numbers as programs producing ℚ approximations with certified Cauchy rate — the foundational type for computable physics
relevance: Classical.choice enters physics through ℝ. ComputableReal provides an alternative where every real number IS a computation (a program ℕ → ℚ). The single noncomputable crossing point (toReal) makes the boundary between computation and classical math explicit and formal.
diffRationale: Structure definition and basic arithmetic are straightforward. The toReal embedding requires CauSeq bridging. Homomorphism lemmas (toReal_add) need CauSeq equivalence class reasoning.
ref: Weihrauch, Computable Analysis (2000)
url: https://en.wikipedia.org/wiki/Computable_number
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

/- REFERENCES
TEXTBOOK: Weihrauch, Computable Analysis: An Introduction
  url: https://doi.org/10.1007/978-3-642-56999-9
  "Type Two Effectivity (TTE) framework for computable analysis"

TEXTBOOK: Bishop & Bridges, Constructive Analysis
  "Constructive approach to real analysis without Classical.choice"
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
    sorry
    -- SORRY STATUS: Cauchy rate for computable multiplication
    -- DIFFICULTY: Medium (product error bound calculation)
    -- STRATEGY: |x_m y_m - x_n y_n| = |x_m(y_m - y_n) + y_n(x_m - x_n)|
    --   ≤ |x_m||y_m - y_n| + |y_n||x_m - x_n|
    --   ≤ (B)(1/k_min) + (B)(1/k_min)  where k_min = min(k_m, k_n)
    --   ≤ 2B/k_min ≤ 1/(min(m,n)+1) by choice of k
    -- REFERENCE: Weihrauch, Computable Analysis, Theorem 4.3.1
    -- ESTIMATED EFFORT: ~50 lines of ℚ arithmetic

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
  sorry
  -- SORRY STATUS: toReal preserves addition
  -- DIFFICULTY: Hard (CauSeq equivalence class reasoning)
  -- STRATEGY: Both sides are limits of Cauchy sequences.
  --   LHS: lim (x.approx(2n+1) + y.approx(2n+1))
  --   RHS: lim x.approx(n) + lim y.approx(n)
  --   Show subsequence (2n+1) converges to same limit as (n).
  --   Then limits of sums = sums of limits.
  -- REFERENCE: Standard real analysis (Rudin, PMA, Thm 3.3)
  -- ESTIMATED EFFORT: ~50 lines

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
  sorry
  -- SORRY STATUS: Eventually positive implies toReal positive
  -- DIFFICULTY: Medium
  -- STRATEGY: ∃ n, approx n - 1/(n+1) > 0. By error_bound,
  --   toReal ≥ approx n - 1/(n+1) > 0.
  -- DEPENDS ON: error_bound
  -- ESTIMATED EFFORT: ~15 lines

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
end PhysProof
-- ============================================================
