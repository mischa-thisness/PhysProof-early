/-
Copyright (c) 2026 Mischa. Apache 2.0.
Authors: Mischa / PhysProof contributors (Claude Code worker, session 1062).
-/

import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.Measure.Cylindrical
import PhysProof.Analysis.Measure.GaussianCylindrical
import PhysProof.Analysis.Measure.RapidDecreaseNuclear
import PhysProof.Util.AssertPureKernel

/-!
# Centred Gaussian measures on `s′` for every tempered diagonal covariance

Charter Layer 3/4 (`docs/YANG-MILLS-CONSTRUCTION.md` §1; the label `GaussianCylindrical.lean`
carries). `RapidDecreaseNuclear.lean` makes the
rapidly decreasing sequence space `s` a separable countably-Hilbert nuclear space, and
`RapidDecreaseWhiteNoise.lean` applies the Gaussian Minlos theorem of
`GaussianCylindrical.lean` to ONE covariance on it, the `ℓ²` form `ell2Cov f g = ∑ₙ fₙ gₙ`.
This module does the same for every covariance that is diagonal in the unit sequences and grows
at most polynomially:

  `diagCov c hc f g = ∑ₙ cₙ fₙ gₙ`, where `Tempered c` means `|cₙ| ≤ C (n+1)^(2k)`
  for some `C` and `k`.

## Construction

* `summable_mul_mul`: for tempered `c`, `∑ₙ cₙ fₙ gₙ` converges absolutely on `s`, from
  `|cₙ fₙ gₙ| ≤ (C/2) (((n+1)^k fₙ)² + ((n+1)^k gₙ)²)` and the `ℓ²` membership
  `memℓp_weight` of the weighted sequences. So `diagCov c hc` is a bilinear form
  (`LinearMap.mk₂` over a `tsum`). Signs of `c` are allowed here.
* `sqrtWeightLp hc : s →ₗ[ℝ] ℓ²(ℕ)` is `f ↦ (√cₙ fₙ)ₙ` (with `√x = 0` for `x ≤ 0`). For any
  bound `|cₙ| ≤ C (n+1)^(2k)`, `norm_sqrtWeightLp_le` gives `‖sqrtWeightLp hc f‖ ≤ √C · pₖ(f)`,
  so the map is continuous (`continuous_sqrtWeightLp`).
* `diagCov_self_eq_norm_sq_sub`: `diagCov c hc f f = ‖S₊ f‖² - ‖S₋ f‖²` with
  `S₊ = sqrtWeightLp hc` and `S₋ = sqrtWeightLp hc.neg` (square roots of the positive and
  negative parts of `c`). Hence `continuous_diagCov_self` holds for every tempered `c`, signed
  or not.

## Main results

* `diagCov_symm`, `diagCov_nonneg` (for `0 ≤ cₙ`), `continuous_diagCov_self`: the three
  hypotheses of `CylindricalMeasure.minlos_gaussian`;
* `diagonalGaussian_exists`: for tempered `c ≥ 0` there is a probability measure `ν` on
  `WeakDual ℝ RapidDecrease` (cylinder σ-algebra) extending the Gaussian cylindrical measure
  `diagGaussian hc hnn = gaussian (diagCov c hc) …`, with characteristic functional
  `∫ exp (i ω(f)) dν(ω) = exp (-(∑ₙ cₙ fₙ²) / 2)`;
* `diagonalGaussian_unique`: exactly one such `ν` extends `diagGaussian hc hnn`;
* `diagGaussian_twoPoint`: the cylindrical two-point function is `∑ₙ cₙ fₙ gₙ`
  (from `gaussian_twoPoint`); on unit sequences it is `cₙ` on the diagonal and `0` off it
  (`diagGaussian_twoPoint_unitSeq`);
* `diagGaussian_marginal_unitSeq`: the marginal on the first `N` unit sequences is
  Mathlib's `multivariateGaussian 0 (diagonal (c 0, …, c (N-1)))`.

## Controls

* `diagGaussian_eq_diracZero_iff`, `eq_dirac_iff_of_extends_diagGaussian`,
  `eq_dirac_of_extends_diagGaussian_zero`: the cylindrical measure is `diracZero`, and its
  extension is the Dirac mass at the zero functional, exactly when `c = 0`; for `c ≠ 0` the
  extension is not `δ₀`;
* `diagGaussian_injective`, `eq_of_extends_diagGaussian`, `ne_of_extends_of_ne`: distinct
  coefficient sequences give distinct cylindrical measures and distinct measures on the dual,
  because the two-point function at `(δₙ, δₙ)` recovers `cₙ`;
* `exists_charFn_iff_nonneg_coeff` (necessity of `0 ≤ cₙ`): for tempered `c`, SOME cylindrical
  measure on `s` has characteristic functional `exp (-(diagCov c f f)/2)` iff every `cₙ ≥ 0`;
* `not_summable_geometric`, `not_tempered_four_pow` (the growth bound is not decorative):
  for `cₙ = 4ⁿ` and `fₙ = 2⁻ⁿ`, `f` lies in `s` but `∑ₙ cₙ fₙ²` diverges, so
  `∑ₙ cₙ fₙ gₙ` is not a covariance on all of `s`, and `Tempered` excludes this `c`;
* `diagGaussian_one`: `c ≡ 1` gives exactly the in-tree white-noise cylindrical measure
  `gaussian ell2Cov …` of `RapidDecreaseWhiteNoise.lean`;
* `diagonalGaussian_weight_sq_one` (positive instance beyond white noise): for `cₙ = (n+1)²`,
  variances growing without bound, exactly one probability measure on `s′` extends the
  cylindrical Gaussian with the stated characteristic functional and is not `δ₀`.
* Mutants recorded in the receipt (`META/claude-rapid-decrease-diagonal-gaussian-2026-11-16`):
  claiming off-diagonal correlation, positivity with `cₙ ≡ -1`, or `ν = δ₀` for `c ≡ 1` each
  fails with the goal reduced to `False`.

## Scope and what is not proved

* This is discrete. Nothing here concerns Schwartz space, a free field or Yang–Mills: the
  identification `𝓢(ℝ) ≅ s` through Hermite functions is not used, and no claim is made about
  which continuum covariance a given `c` would represent.
* The measures are centred. The σ-algebra on `WeakDual ℝ RapidDecrease` is the cylinder
  σ-algebra of `CylindricalBasic.lean`, not a Borel σ-algebra, and the dual is not identified
  with the slowly increasing sequences. Uniqueness is among probability measures extending the
  centred Gaussian cylindrical measure `diagGaussian hc hnn` (see
  `CylindricalMeasure.minlos_gaussian_unique` for the exact scope); it is not uniqueness among
  all laws with second moment `diagCov c`.
* The two-point statement is about the cylindrical measure (the marginal at `![f, g]`); the
  corresponding statement for `∫ ω(f) ω(g) dν(ω)` is not stated here. No Wick / Isserlis
  (higher-moment) statement is made. Independence of the coordinates `ω(δₙ)` is not stated;
  what is stated is that their joint marginal is a centred Gaussian with diagonal covariance.
* The growth condition is sufficient. Its converse (that `∑ₙ cₙ fₙ²` converging for every
  `f ∈ s` forces `c` to be tempered) is not proved; `not_summable_geometric` is one concrete
  non-tempered `c` that fails.
* An older in-tree diagonal Gaussian, `EllTwoGaussian.ell2Gaussian`
  (`Analysis/FunctionalIntegral/EllTwoGaussian.lean`), lives on `ℓ²` itself with SUMMABLE
  variances (trace class) and the Borel σ-algebra of `ℓ²`. The present one lives on the dual `s′` and
  allows polynomially GROWING variances; neither module is used by the other.
-/

noncomputable section

open MeasureTheory Complex ProbabilityTheory
open scoped BigOperators InnerProductSpace

namespace PhysProof

namespace RapidDecreaseDiagonalGaussian

open RapidDecrease CylindricalMeasure GaussianCylindrical

/-! ### Tempered coefficient sequences -/

/-- A real sequence is **tempered** when it grows at most polynomially:
`|cₙ| ≤ C (n+1)^(2k)` for some constant `C` and order `k` (written with the weight
`rapidWeight k n = (n+1)^k` of `RapidDecreaseNuclear.lean`). -/
def Tempered (c : ℕ → ℝ) : Prop :=
  ∃ C : ℝ, ∃ k : ℕ, ∀ n, |c n| ≤ C * rapidWeight k n ^ 2

/-- The constant in any bound `|cₙ| ≤ C (n+1)^(2k)` is nonnegative (evaluate at `n = 0`). -/
theorem nonneg_of_bound {c : ℕ → ℝ} {C : ℝ} {k : ℕ}
    (hC : ∀ n, |c n| ≤ C * rapidWeight k n ^ 2) : 0 ≤ C := by
  by_contra hneg
  have hw : 0 < rapidWeight k 0 ^ 2 := pow_pos (rapidWeight_pos k 0) 2
  have := mul_neg_of_neg_of_pos (lt_of_not_ge hneg) hw
  linarith [hC 0, abs_nonneg (c 0)]

/-- The constant of a tempered bound is automatically nonnegative. -/
theorem Tempered.exists_nonneg {c : ℕ → ℝ} (hc : Tempered c) :
    ∃ C : ℝ, 0 ≤ C ∧ ∃ k : ℕ, ∀ n, |c n| ≤ C * rapidWeight k n ^ 2 := by
  obtain ⟨C, k, hC⟩ := hc
  exact ⟨C, nonneg_of_bound hC, k, hC⟩

theorem Tempered.neg {c : ℕ → ℝ} (hc : Tempered c) : Tempered fun n => -c n := by
  obtain ⟨C, k, hC⟩ := hc
  exact ⟨C, k, fun n => by rw [abs_neg]; exact hC n⟩

theorem tempered_zero : Tempered fun _ => 0 :=
  ⟨0, 0, fun n => by simp⟩

theorem tempered_one : Tempered fun _ => 1 :=
  ⟨1, 0, fun n => by simp [rapidWeight]⟩

/-- `cₙ = (n+1)^(2j)` is tempered (with `C = 1`, `k = j`). -/
theorem tempered_weight_sq (j : ℕ) : Tempered fun n => rapidWeight j n ^ 2 :=
  ⟨1, j, fun n => by rw [abs_of_nonneg (by positivity), one_mul]⟩

/-! ### The diagonal bilinear form -/

/-- **Absolute convergence of the diagonal series on `s`.** For tempered `c` and `f, g ∈ s`,
`|cₙ fₙ gₙ| ≤ (C/2)(((n+1)^k fₙ)² + ((n+1)^k gₙ)²)`, and both weighted sequences are in `ℓ²`. -/
theorem summable_mul_mul {c : ℕ → ℝ} (hc : Tempered c) (f g : RapidDecrease) :
    Summable fun n => c n * f.seq n * g.seq n := by
  obtain ⟨C, hC0, k, hC⟩ := hc.exists_nonneg
  have hf := lp_summable_sq (weightLp k f)
  have hg := lp_summable_sq (weightLp k g)
  refine Summable.of_norm_bounded ((hf.add hg).mul_left (C / 2)) fun n => ?_
  simp only [weightLp_apply, Real.norm_eq_abs, abs_mul]
  set w := rapidWeight k n
  have hw : 0 ≤ w := (rapidWeight_pos k n).le
  have h1 : |c n| * |f.seq n| * |g.seq n| ≤ C * w ^ 2 * (|f.seq n| * |g.seq n|) := by
    rw [mul_assoc]
    exact mul_le_mul_of_nonneg_right (hC n) (by positivity)
  have h2 : (w * f.seq n) ^ 2 = (w * |f.seq n|) ^ 2 := by rw [mul_pow, mul_pow, sq_abs]
  have h3 : (w * g.seq n) ^ 2 = (w * |g.seq n|) ^ 2 := by rw [mul_pow, mul_pow, sq_abs]
  rw [h2, h3]
  nlinarith [mul_nonneg hC0 (sq_nonneg (w * |f.seq n| - w * |g.seq n|))]

/-- **The diagonal covariance on `s`:** `diagCov c hc f g = ∑ₙ cₙ fₙ gₙ` for a tempered
coefficient sequence `c` (`diagCov_apply`). Bilinearity uses the absolute convergence
`summable_mul_mul`; no sign condition on `c` is needed for the form itself. -/
def diagCov (c : ℕ → ℝ) (hc : Tempered c) : LinearMap.BilinForm ℝ RapidDecrease :=
  LinearMap.mk₂ ℝ (fun f g => ∑' n, c n * f.seq n * g.seq n)
    (fun f f' g => by
      simp only [seq_add, Pi.add_apply, mul_add, add_mul]
      exact (summable_mul_mul hc f g).tsum_add (summable_mul_mul hc f' g))
    (fun r f g => by
      simp only [seq_smul, Pi.smul_apply, smul_eq_mul]
      rw [← tsum_mul_left]
      exact tsum_congr fun n => by ring)
    (fun f g g' => by
      simp only [seq_add, Pi.add_apply, mul_add]
      exact (summable_mul_mul hc f g).tsum_add (summable_mul_mul hc f g'))
    (fun r f g => by
      simp only [seq_smul, Pi.smul_apply, smul_eq_mul]
      rw [← tsum_mul_left]
      exact tsum_congr fun n => by ring)

variable (c : ℕ → ℝ) (hc : Tempered c)

theorem diagCov_apply (f g : RapidDecrease) :
    diagCov c hc f g = ∑' n, c n * f.seq n * g.seq n := rfl

theorem diagCov_self (f : RapidDecrease) :
    diagCov c hc f f = ∑' n, c n * f.seq n ^ 2 :=
  tsum_congr fun n => by ring

/-- Symmetry: the `hsymm` hypothesis of `minlos_gaussian`. -/
theorem diagCov_symm (f g : RapidDecrease) : diagCov c hc f g = diagCov c hc g f :=
  tsum_congr fun n => by ring

/-- Positivity for nonnegative coefficients: the `hpos` hypothesis of `minlos_gaussian`. -/
theorem diagCov_nonneg {c : ℕ → ℝ} (hc : Tempered c) (hnn : ∀ n, 0 ≤ c n) (f : RapidDecrease) :
    0 ≤ diagCov c hc f f := by
  rw [diagCov_self]
  exact tsum_nonneg fun n => mul_nonneg (hnn n) (sq_nonneg _)

/-- On unit sequences the form is diagonal: `diagCov c (δₘ) (δₙ) = cₙ` if `m = n`, else `0`. -/
theorem diagCov_unitSeq (m n : ℕ) :
    diagCov c hc (unitSeq m) (unitSeq n) = if m = n then c n else 0 := by
  rw [diagCov_apply, tsum_eq_single n]
  · by_cases h : m = n
    · subst h; simp
    · simp [Ne.symm h, h]
  · intro k hk
    simp [Pi.single_apply, hk]

/-- The diagonal entries: `diagCov c (δₙ) (δₙ) = cₙ`. -/
theorem diagCov_unitSeq_self (n : ℕ) : diagCov c hc (unitSeq n) (unitSeq n) = c n := by
  rw [diagCov_unitSeq]; simp

/-! ### The square-root map into `ℓ²` and continuity -/

theorem sqrt_le_sqrt_mul {C x w : ℝ} (hC0 : 0 ≤ C) (hw : 0 ≤ w) (h : |x| ≤ C * w ^ 2) :
    Real.sqrt x ≤ Real.sqrt C * w :=
  calc Real.sqrt x ≤ Real.sqrt (C * w ^ 2) := Real.sqrt_le_sqrt ((le_abs_self x).trans h)
    _ = Real.sqrt C * w := by rw [Real.sqrt_mul hC0, Real.sqrt_sq hw]

/-- `n ↦ √cₙ fₙ` is in `ℓ²` for tempered `c` and `f ∈ s` (comparison with `√C (n+1)^k fₙ`). -/
theorem memℓp_sqrtWeight {c : ℕ → ℝ} (hc : Tempered c) (f : RapidDecrease) :
    Memℓp (fun n => Real.sqrt (c n) * f.seq n) 2 := by
  obtain ⟨C, hC0, k, hC⟩ := hc.exists_nonneg
  refine ((f.memℓp_weight k).const_mul (Real.sqrt C)).mono' fun n => ?_
  rw [Real.norm_eq_abs, Real.norm_eq_abs, abs_mul, abs_mul, abs_mul,
    abs_of_nonneg (Real.sqrt_nonneg _), abs_of_nonneg (Real.sqrt_nonneg _),
    abs_of_pos (rapidWeight_pos k n), ← mul_assoc]
  exact mul_le_mul_of_nonneg_right
    (sqrt_le_sqrt_mul hC0 (rapidWeight_pos k n).le (hC n)) (abs_nonneg _)

/-- **The square-root map** `f ↦ (√cₙ fₙ)ₙ` from `s` into `ℓ²(ℕ)`. For `cₙ ≤ 0` the entry is
`0` (`Real.sqrt` of a nonpositive number), so this is the square root of the positive part. -/
def sqrtWeightLp {c : ℕ → ℝ} (hc : Tempered c) : RapidDecrease →ₗ[ℝ] lp (fun _ : ℕ => ℝ) 2 where
  toFun f := ⟨fun n => Real.sqrt (c n) * f.seq n, memℓp_sqrtWeight hc f⟩
  map_add' f g := lp.ext (by funext n; simp [mul_add]; rfl)
  map_smul' r f := lp.ext (by funext n; simp [smul_eq_mul]; ring)

theorem sqrtWeightLp_apply {c : ℕ → ℝ} (hc : Tempered c) (f : RapidDecrease) (n : ℕ) :
    sqrtWeightLp hc f n = Real.sqrt (c n) * f.seq n := rfl

theorem summable_sqrtWeight_sq {c : ℕ → ℝ} (hc : Tempered c) (f : RapidDecrease) :
    Summable fun n => (Real.sqrt (c n) * f.seq n) ^ 2 :=
  lp_summable_sq (sqrtWeightLp hc f)

theorem norm_sq_sqrtWeightLp {c : ℕ → ℝ} (hc : Tempered c) (f : RapidDecrease) :
    ‖sqrtWeightLp hc f‖ ^ 2 = ∑' n, (Real.sqrt (c n) * f.seq n) ^ 2 :=
  lp_norm_sq_eq_tsum _

/-- **The square-root map is bounded by one seminorm:** for any bound
`|cₙ| ≤ C (n+1)^(2k)` (all `n`), `‖sqrtWeightLp hc f‖ ≤ √C · pₖ(f)` for every `f ∈ s`. The
proof compares squares: `‖sqrtWeightLp hc f‖² = ∑ₙ (√cₙ)² fₙ² ≤ C ∑ₙ ((n+1)^k fₙ)² = C pₖ(f)²`. -/
theorem norm_sqrtWeightLp_le {c : ℕ → ℝ} (hc : Tempered c) {C : ℝ} {k : ℕ}
    (hC : ∀ n, |c n| ≤ C * rapidWeight k n ^ 2) (f : RapidDecrease) :
    ‖sqrtWeightLp hc f‖ ≤ Real.sqrt C * rapidSeminorm k f := by
  have hC0 : 0 ≤ C := nonneg_of_bound hC
  have hsq : ‖sqrtWeightLp hc f‖ ^ 2 ≤ (Real.sqrt C * rapidSeminorm k f) ^ 2 := by
    rw [norm_sq_sqrtWeightLp, mul_pow, Real.sq_sqrt hC0, rapidSeminorm_sq_eq_tsum,
      ← tsum_mul_left]
    refine Summable.tsum_le_tsum (fun n => ?_) (summable_sqrtWeight_sq hc f)
      ((lp_summable_sq (weightLp k f)).mul_left C)
    have h1 : Real.sqrt (c n) ^ 2 ≤ C * rapidWeight k n ^ 2 :=
      calc Real.sqrt (c n) ^ 2 ≤ Real.sqrt |c n| ^ 2 :=
            pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (le_abs_self _)) 2
        _ = |c n| := Real.sq_sqrt (abs_nonneg _)
        _ ≤ C * rapidWeight k n ^ 2 := hC n
    calc (Real.sqrt (c n) * f.seq n) ^ 2 = Real.sqrt (c n) ^ 2 * f.seq n ^ 2 := by ring
      _ ≤ C * rapidWeight k n ^ 2 * f.seq n ^ 2 := mul_le_mul_of_nonneg_right h1 (sq_nonneg _)
      _ = C * (rapidWeight k n * f.seq n) ^ 2 := by ring
  exact (pow_le_pow_iff_left₀ (norm_nonneg _)
    (mul_nonneg (Real.sqrt_nonneg _) (apply_nonneg _ _)) (by norm_num)).1 hsq

/-- **Continuity of the square-root map** for the topology of `s`: by `norm_sqrtWeightLp_le`
it is bounded by the single seminorm `√C · pₖ` of a tempered bound for `c`. -/
theorem continuous_sqrtWeightLp {c : ℕ → ℝ} (hc : Tempered c) :
    Continuous (sqrtWeightLp hc) := by
  obtain ⟨C, k, hC⟩ := hc
  refine withSeminorms_rapidSeminorm.continuous_normedSpace_rng _ (sqrtWeightLp _)
    ⟨{k}, ⟨Real.sqrt C, Real.sqrt_nonneg C⟩, fun f => ?_⟩
  simp only [Finset.sup_singleton, Seminorm.comp_apply, coe_normSeminorm]
  exact norm_sqrtWeightLp_le _ hC f

/-- `(√x)² - (√(-x))² = x` for every real `x` (one of the two square roots is `0`). -/
theorem sqrt_sq_sub_sqrt_neg_sq (x : ℝ) : Real.sqrt x ^ 2 - Real.sqrt (-x) ^ 2 = x := by
  rcases le_total 0 x with hx | hx
  · rw [Real.sq_sqrt hx, Real.sqrt_eq_zero'.2 (by linarith)]; ring
  · rw [Real.sqrt_eq_zero'.2 hx, Real.sq_sqrt (show (0 : ℝ) ≤ -x by linarith)]; ring

/-- **The quadratic form through the square-root maps:**
`diagCov c hc f f = ‖sqrtWeightLp hc f‖² - ‖sqrtWeightLp hc.neg f‖²`, where `hc.neg` is the
tempered bound for `-c`. For `c ≥ 0` the second term vanishes. -/
theorem diagCov_self_eq_norm_sq_sub (f : RapidDecrease) :
    diagCov c hc f f = ‖sqrtWeightLp hc f‖ ^ 2 - ‖sqrtWeightLp hc.neg f‖ ^ 2 := by
  rw [norm_sq_sqrtWeightLp, norm_sq_sqrtWeightLp,
    ← (summable_sqrtWeight_sq hc f).tsum_sub (summable_sqrtWeight_sq hc.neg f), diagCov_self]
  refine tsum_congr fun n => ?_
  have h := sqrt_sq_sub_sqrt_neg_sq (c n)
  calc c n * f.seq n ^ 2 = (Real.sqrt (c n) ^ 2 - Real.sqrt (-c n) ^ 2) * f.seq n ^ 2 := by
        rw [h]
    _ = _ := by ring

/-- **Continuity of the quadratic form** `f ↦ ∑ₙ cₙ fₙ²` on `s`, for every tempered `c`
(signed or not): the `hcont` hypothesis of `minlos_gaussian`. -/
theorem continuous_diagCov_self : Continuous fun f => diagCov c hc f f := by
  have h : (fun f => diagCov c hc f f) =
      fun f => ‖sqrtWeightLp hc f‖ ^ 2 - ‖sqrtWeightLp hc.neg f‖ ^ 2 :=
    funext (diagCov_self_eq_norm_sq_sub c hc)
  rw [h]
  exact ((continuous_sqrtWeightLp hc).norm.pow 2).sub
    ((continuous_sqrtWeightLp hc.neg).norm.pow 2)

/-! ### The Gaussian cylindrical measure and its extension to `s′` -/

/-- The centred Gaussian cylindrical measure on `s` with covariance `diagCov c hc`, i.e.
`CylindricalMeasure.gaussian (diagCov c hc) …` (an `abbrev`). -/
abbrev diagGaussian {c : ℕ → ℝ} (hc : Tempered c) (hnn : ∀ n, 0 ≤ c n) :
    CylindricalMeasure RapidDecrease :=
  gaussian (diagCov c hc) (diagCov_symm c hc) (diagCov_nonneg hc hnn)

variable {c}

/-- **Existence.** For every tempered `c ≥ 0` there is a probability measure `ν` on
`WeakDual ℝ RapidDecrease` (cylinder σ-algebra) extending the centred Gaussian cylindrical
measure `diagGaussian hc hnn`, with characteristic functional
`∫ exp (i ω(f)) dν(ω) = exp (-(∑ₙ cₙ fₙ²) / 2)`. It is `minlos_gaussian` with the three
hypotheses `diagCov_symm`, `diagCov_nonneg` and `continuous_diagCov_self`. -/
theorem diagonalGaussian_exists (hnn : ∀ n, 0 ≤ c n) :
    ∃ ν : Measure (WeakDual ℝ RapidDecrease), IsProbabilityMeasure ν ∧
      Extends ν (diagGaussian hc hnn) ∧
      ∀ f, charFunctional ν f = exp (-((∑' n, c n * f.seq n ^ 2 : ℝ) : ℂ) / 2) := by
  obtain ⟨ν, hprob, hν, hchar⟩ := minlos_gaussian (diagCov c hc) (diagCov_symm c hc)
    (diagCov_nonneg hc hnn) (continuous_diagCov_self c hc)
  exact ⟨ν, hprob, hν, fun f => by rw [hchar, diagCov_self]⟩

/-- **Uniqueness.** For every tempered `c ≥ 0`, exactly one probability measure on
`WeakDual ℝ RapidDecrease` (cylinder σ-algebra) extends `diagGaussian hc hnn`. The scope is
that of `minlos_gaussian_unique`: uniqueness among extensions of this centred Gaussian
cylindrical measure, for the cylinder σ-algebra. -/
theorem diagonalGaussian_unique (hnn : ∀ n, 0 ≤ c n) :
    ∃! ν : Measure (WeakDual ℝ RapidDecrease), IsProbabilityMeasure ν ∧
      Extends ν (diagGaussian hc hnn) :=
  minlos_gaussian_unique _ _ _ (continuous_diagCov_self c hc)

/-- **Cylindrical two-point function:** the second moment `∫ v₀ v₁` of the marginal of
`diagGaussian hc hnn` at `![f, g]` is `∑ₙ cₙ fₙ gₙ` (from `gaussian_twoPoint`). -/
theorem diagGaussian_twoPoint (hnn : ∀ n, 0 ≤ c n) (f g : RapidDecrease) :
    (diagGaussian hc hnn).twoPoint f g = ∑' n, c n * f.seq n * g.seq n :=
  gaussian_twoPoint _ _ _ f g

/-- On unit sequences the cylindrical two-point function is `cₙ` on the diagonal and `0`
off it. -/
theorem diagGaussian_twoPoint_unitSeq (hnn : ∀ n, 0 ≤ c n) (m n : ℕ) :
    (diagGaussian hc hnn).twoPoint (unitSeq m) (unitSeq n) = if m = n then c n else 0 := by
  rw [gaussian_twoPoint, diagCov_unitSeq]

/-- The Gram matrix of the first `N` unit sequences is the diagonal matrix of `c`. -/
theorem bilinGram_diagCov_unitSeq (N : ℕ) :
    bilinGram (diagCov c hc) (fun i : Fin N => unitSeq i) = Matrix.diagonal fun i : Fin N => c i := by
  ext i j
  rw [bilinGram, Matrix.of_apply, diagCov_unitSeq, Matrix.diagonal_apply]
  by_cases h : i = j
  · subst h; simp
  · have h' : (i : ℕ) ≠ j := fun h' => h (Fin.ext h')
    simp [h, h']

/-- **The marginal on `δ₀, …, δ_{N-1}`** is Mathlib's centred multivariate Gaussian with the
diagonal covariance matrix `diagonal (c 0, …, c (N-1))`, pushed to `Fin N → ℝ`. -/
theorem diagGaussian_marginal_unitSeq (hnn : ∀ n, 0 ≤ c n) (N : ℕ) :
    (diagGaussian hc hnn).marginal N (fun i => unitSeq i) =
      (multivariateGaussian 0 (Matrix.diagonal fun i : Fin N => c i)).map WithLp.ofLp := by
  rw [gaussian_marginal, bilinGram_diagCov_unitSeq]

/-! ### Controls -/

/-- **Degenerate control.** The cylindrical measure is `diracZero` exactly when `c = 0`. -/
theorem diagGaussian_eq_diracZero_iff (hnn : ∀ n, 0 ≤ c n) :
    diagGaussian hc hnn = diracZero ↔ ∀ n, c n = 0 := by
  rw [gaussian_eq_diracZero_iff]
  constructor
  · intro h n
    have := h (unitSeq n)
    rwa [diagCov_unitSeq_self] at this
  · intro h f
    rw [diagCov_apply]
    simp [h]

/-- **The extension is `δ₀` exactly when `c = 0`.** If `ν` extends `diagGaussian hc hnn`, then
`ν` is the Dirac mass at the zero functional iff every `cₙ` vanishes. Forward: a nonzero `cₙ`
makes `ν ≠ δ₀` (`ne_dirac_of_extends_gaussian` at `δₙ`). Backward: the cylindrical measure is
`diracZero`, which `δ₀` extends (`extends_dirac_zero`), and extensions are unique. -/
theorem eq_dirac_iff_of_extends_diagGaussian (hnn : ∀ n, 0 ≤ c n)
    (ν : Measure (WeakDual ℝ RapidDecrease)) [IsProbabilityMeasure ν]
    (hν : Extends ν (diagGaussian hc hnn)) :
    ν = Measure.dirac 0 ↔ ∀ n, c n = 0 := by
  constructor
  · intro h0 n
    by_contra hn
    refine ne_dirac_of_extends_gaussian _ _ _ ν hν (f := unitSeq n) ?_ h0
    rw [diagCov_unitSeq_self]
    exact hn
  · intro h
    have hd : diagGaussian hc hnn = diracZero := (diagGaussian_eq_diracZero_iff hc hnn).2 h
    rw [hd] at hν
    exact eq_of_extends diracZero hν CylindricalMeasure.extends_dirac_zero

/-- **`c = 0` gives the Dirac mass.** The unique extension of the zero-covariance cylindrical
measure is `δ₀` on the weak dual. -/
theorem eq_dirac_of_extends_diagGaussian_zero (ν : Measure (WeakDual ℝ RapidDecrease))
    [IsProbabilityMeasure ν]
    (hν : Extends ν (diagGaussian tempered_zero fun _ => le_refl (0 : ℝ))) :
    ν = Measure.dirac 0 :=
  (eq_dirac_iff_of_extends_diagGaussian _ _ ν hν).2 fun _ => rfl

/-- **Injectivity in `c`.** Distinct coefficient sequences give distinct cylindrical measures:
the two-point function at `(δₙ, δₙ)` recovers `cₙ`. -/
theorem diagGaussian_injective {c c' : ℕ → ℝ} {hc : Tempered c} {hc' : Tempered c'}
    {hnn : ∀ n, 0 ≤ c n} {hnn' : ∀ n, 0 ≤ c' n}
    (h : diagGaussian hc hnn = diagGaussian hc' hnn') : c = c' := by
  funext n
  have := congrArg (fun μ : CylindricalMeasure RapidDecrease =>
    μ.twoPoint (unitSeq n) (unitSeq n)) h
  simpa [diagGaussian_twoPoint_unitSeq] using this

/-- A single measure on the dual cannot extend two diagonal Gaussians with different
coefficients. -/
theorem eq_of_extends_diagGaussian {c c' : ℕ → ℝ} {hc : Tempered c} {hc' : Tempered c'}
    {hnn : ∀ n, 0 ≤ c n} {hnn' : ∀ n, 0 ≤ c' n}
    {ν : Measure (WeakDual ℝ RapidDecrease)} [IsProbabilityMeasure ν]
    (h₁ : Extends ν (diagGaussian hc hnn)) (h₂ : Extends ν (diagGaussian hc' hnn')) :
    c = c' :=
  diagGaussian_injective
    ((ofMeasure_eq_of_extends ν _ h₁).symm.trans (ofMeasure_eq_of_extends ν _ h₂))

/-- **Distinct `c` give distinct measures on `s′`.** -/
theorem ne_of_extends_of_ne {c c' : ℕ → ℝ} {hc : Tempered c} {hc' : Tempered c'}
    {hnn : ∀ n, 0 ≤ c n} {hnn' : ∀ n, 0 ≤ c' n} (hne : c ≠ c')
    (ν ν' : Measure (WeakDual ℝ RapidDecrease)) [IsProbabilityMeasure ν]
    (h₁ : Extends ν (diagGaussian hc hnn)) (h₂ : Extends ν' (diagGaussian hc' hnn')) :
    ν ≠ ν' := by
  rintro rfl
  exact hne (eq_of_extends_diagGaussian h₁ h₂)

/-- **Necessity of `0 ≤ cₙ`.** For tempered `c`, some cylindrical measure on `s` has
characteristic functional `f ↦ exp (-(diagCov c hc f f) / 2)` iff every `cₙ ≥ 0`. A single
negative `cₙ` rules out every cylindrical measure (`exists_charFn_iff_nonneg` at `δₙ`). -/
theorem exists_charFn_iff_nonneg_coeff (hc : Tempered c) :
    (∃ μ : CylindricalMeasure RapidDecrease,
      ∀ f, μ.charFn f = exp (-((diagCov c hc f f : ℝ) : ℂ) / 2)) ↔ ∀ n, 0 ≤ c n := by
  rw [exists_charFn_iff_nonneg]
  constructor
  · intro h n
    have := h (unitSeq n)
    rwa [diagCov_unitSeq_self] at this
  · exact fun h f => diagCov_nonneg hc h f

theorem gaussian_congr {E : Type*} [AddCommGroup E] [Module ℝ E]
    {B B' : LinearMap.BilinForm ℝ E} (h : B = B') (hs : ∀ f g, B f g = B g f)
    (hp : ∀ f, 0 ≤ B f f) (hs' : ∀ f g, B' f g = B' g f) (hp' : ∀ f, 0 ≤ B' f f) :
    gaussian B hs hp = gaussian B' hs' hp' := by
  subst h; rfl

/-- `c ≡ 1` gives the `ℓ²` covariance `ell2Cov` of `RapidDecreaseNuclear.lean`. -/
theorem diagCov_one : diagCov (fun _ => 1) tempered_one = ell2Cov := by
  refine LinearMap.ext₂ fun f g => ?_
  rw [diagCov_apply, ell2Cov_eq_tsum]
  exact tsum_congr fun n => by ring

/-- **Agreement control.** `c ≡ 1` gives exactly the white-noise cylindrical measure
`gaussian ell2Cov …` whose extension is `RapidDecreaseWhiteNoise.whiteNoise_exists`. -/
theorem diagGaussian_one :
    diagGaussian tempered_one (fun _ => zero_le_one) =
      gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg :=
  gaussian_congr diagCov_one _ _ _ _

/-! ### The growth bound is not decorative -/

/-- `n ↦ (n+1)^k 2⁻ⁿ` is in `ℓ²` for every `k`: its square `(n+1)^(2k) 4⁻ⁿ` is a shifted
`n^(2k) 4⁻ⁿ`, summable by `summable_pow_mul_geometric_of_norm_lt_one`. -/
theorem memℓp_weight_halfPow (k : ℕ) :
    Memℓp (fun n => rapidWeight k n * (1 / 2 : ℝ) ^ n) 2 := by
  rw [memℓp_gen_iff (by simp)]
  have h2 : ((2 : ENNReal).toReal) = (2 : ℝ) := by simp
  simp only [h2]
  have hfun : (fun n : ℕ => ‖rapidWeight k n * (1 / 2 : ℝ) ^ n‖ ^ (2 : ℝ)) =
      fun n : ℕ => ((n : ℝ) + 1) ^ (2 * k) * (1 / 4 : ℝ) ^ n := by
    funext n
    rw [Real.norm_eq_abs, abs_of_nonneg (by unfold rapidWeight; positivity), Real.rpow_two,
      rapidWeight, mul_pow, ← pow_mul, mul_comm k 2]
    congr 1
    rw [← pow_mul, mul_comm n 2, pow_mul]
    norm_num
  rw [hfun]
  have hg := (summable_nat_add_iff 1).2
    (summable_pow_mul_geometric_of_norm_lt_one (R := ℝ) (2 * k) (r := 1 / 4) (by norm_num))
  refine (hg.mul_left 4).congr fun n => ?_
  push_cast
  ring

/-- The geometric sequence `fₙ = 2⁻ⁿ`, an element of `s`. -/
def halfPow : RapidDecrease := mk (fun n => (1 / 2 : ℝ) ^ n) memℓp_weight_halfPow

/-- **The growth bound cannot be dropped (one witness).** For `cₙ = 4ⁿ` and `f = halfPow`
(`fₙ = 2⁻ⁿ`, an element of `s`), every term `cₙ fₙ²` equals `1`, so the series `∑ₙ cₙ fₙ²`
diverges. Hence `∑ₙ cₙ fₙ gₙ` is not a covariance on all of `s` for this one `c`. This is a
single counterexample, not a characterisation: that `Tempered` is necessary in general is not
proved (see the module's Scope section). -/
theorem not_summable_geometric :
    ¬ Summable fun n => (4 : ℝ) ^ n * halfPow.seq n ^ 2 := by
  have hone : (fun n => (4 : ℝ) ^ n * halfPow.seq n ^ 2) = fun _ => (1 : ℝ) := by
    funext n
    simp only [halfPow, seq_mk]
    rw [← pow_mul, mul_comm n 2, pow_mul, ← mul_pow]
    norm_num
  rw [hone]
  intro h
  have := Finite.of_summable_const one_pos h
  exact not_finite ℕ

/-- `cₙ = 4ⁿ` is not tempered: otherwise `summable_mul_mul` would make the series of
`not_summable_geometric` converge. So `Tempered` excludes this `c`. -/
theorem not_tempered_four_pow : ¬ Tempered fun n => (4 : ℝ) ^ n := by
  intro hc
  apply not_summable_geometric
  refine (summable_mul_mul hc halfPow halfPow).congr fun n => ?_
  ring

/-! ### A non-degenerate instance with growing variances -/

theorem weight_sq_nonneg (j : ℕ) : ∀ n, 0 ≤ rapidWeight j n ^ 2 := fun _ => sq_nonneg _

/-- **Positive instance.** For `cₙ = (n+1)²` (variances growing without bound) there is exactly
one probability measure `ν` on `s′` (cylinder σ-algebra) that extends the centred cylindrical
Gaussian `diagGaussian`, has characteristic functional `exp (-(∑ₙ (n+1)² fₙ²)/2)` and is not
the Dirac mass at the zero functional. Existence is `diagonalGaussian_exists` plus
`eq_dirac_iff_of_extends_diagGaussian` at `n = 0`; uniqueness is that of the extension
(`eq_of_extends`, the scope of `diagonalGaussian_unique`). -/
theorem diagonalGaussian_weight_sq_one :
    ∃! ν : Measure (WeakDual ℝ RapidDecrease), IsProbabilityMeasure ν ∧
      Extends ν (diagGaussian (tempered_weight_sq 1) (weight_sq_nonneg 1)) ∧
      (∀ f, charFunctional ν f =
        exp (-((∑' n, rapidWeight 1 n ^ 2 * f.seq n ^ 2 : ℝ) : ℂ) / 2)) ∧
      ν ≠ Measure.dirac 0 := by
  obtain ⟨ν, hprob, hν, hchar⟩ := diagonalGaussian_exists (tempered_weight_sq 1)
    (weight_sq_nonneg 1)
  refine ⟨ν, ⟨hprob, hν, hchar, fun h0 => ?_⟩, fun ν' hν' => eq_of_extends _ hν'.2.1 hν⟩
  have h := ((eq_dirac_iff_of_extends_diagGaussian _ _ ν hν).1 h0) 0
  norm_num [rapidWeight] at h

/-! ### Checks, examples and guards -/

#check @diagCov
#check @norm_sqrtWeightLp_le
#check @continuous_diagCov_self
#check @diagonalGaussian_exists
#check @diagonalGaussian_unique
#check @diagGaussian_twoPoint
#check @eq_dirac_iff_of_extends_diagGaussian
#check @ne_of_extends_of_ne
#check @not_tempered_four_pow

/-- Instance: for `cₙ = (n+1)²` the two-point function at `(δ₂, δ₂)` is `9`. -/
example : (diagGaussian (tempered_weight_sq 1) (weight_sq_nonneg 1)).twoPoint
    (unitSeq 2) (unitSeq 2) = 9 := by
  rw [diagGaussian_twoPoint_unitSeq]
  norm_num [rapidWeight]

/-- Instance: for `cₙ = (n+1)²`, `diagCov c (δ₁ + δ₃) (δ₁ + δ₃) = 4 + 16 = 20`. -/
example : diagCov _ (tempered_weight_sq 1) (unitSeq 1 + unitSeq 3) (unitSeq 1 + unitSeq 3) =
    20 := by
  simp only [map_add, LinearMap.add_apply, diagCov_unitSeq]
  norm_num [rapidWeight]

/-- Control against the naive "every pair is correlated" variant: off the diagonal the
two-point function of white noise (`c ≡ 1`) is `0`, not `1`. -/
example : (diagGaussian tempered_one (fun _ => zero_le_one)).twoPoint
    (unitSeq 0) (unitSeq 1) ≠ 1 := by
  rw [diagGaussian_twoPoint_unitSeq]
  norm_num

/-- Instance of `norm_sqrtWeightLp_le`: for `c ≡ 1` (`C = 1`, `k = 0`) the square-root map is
bounded by the `ℓ²` seminorm `p₀`. -/
example (f : RapidDecrease) :
    ‖sqrtWeightLp tempered_one f‖ ≤ Real.sqrt 1 * rapidSeminorm 0 f :=
  norm_sqrtWeightLp_le _ (fun n => by simp [rapidWeight]) f

/-- The square-root map is not the zero map: for `c ≡ 1`, `‖sqrtWeightLp (δ₀)‖² = 1`. -/
example : ‖sqrtWeightLp tempered_one (unitSeq 0)‖ ^ 2 = 1 := by
  rw [norm_sq_sqrtWeightLp, tsum_eq_single 0 (fun n hn => by simp [hn])]
  simp

/-- Control: the bound of `norm_sqrtWeightLp_le` needs its hypothesis. With `C = 0` (which no
bound `|1| ≤ 0 · (n+1)^0` supports) the inequality fails at `c ≡ 1`, `f = δ₀`. -/
example : ¬ ‖sqrtWeightLp tempered_one (unitSeq 0)‖ ≤ Real.sqrt 0 * rapidSeminorm 0 (unitSeq 0) := by
  intro h
  have h1 : ‖sqrtWeightLp tempered_one (unitSeq 0)‖ ^ 2 = 1 := by
    rw [norm_sq_sqrtWeightLp, tsum_eq_single 0 (fun n hn => by simp [hn])]
    simp
  rw [Real.sqrt_zero, zero_mul] at h
  have h0 : ‖sqrtWeightLp tempered_one (unitSeq 0)‖ = 0 := le_antisymm h (norm_nonneg _)
  rw [h0] at h1
  norm_num at h1

/-- Instance of the `0 ≤ cₙ` necessity: with `cₙ ≡ -1` NO cylindrical measure on `s` has
characteristic functional `exp (-(diagCov c f f)/2)`. -/
example : ¬ ∃ μ : CylindricalMeasure RapidDecrease,
    ∀ f, μ.charFn f = exp (-((diagCov _ tempered_one.neg f f : ℝ) : ℂ) / 2) := by
  rw [exists_charFn_iff_nonneg_coeff]
  intro h
  have := h 0
  norm_num at this

assert_no_sorry diagonalGaussian_exists
assert_no_sorry diagonalGaussian_unique

assert_pure_kernel nonneg_of_bound
assert_pure_kernel Tempered.exists_nonneg
assert_pure_kernel summable_mul_mul
assert_pure_kernel diagCov_symm
assert_pure_kernel diagCov_nonneg
assert_pure_kernel diagCov_unitSeq
assert_pure_kernel norm_sqrtWeightLp_le
assert_pure_kernel continuous_sqrtWeightLp
assert_pure_kernel diagCov_self_eq_norm_sq_sub
assert_pure_kernel continuous_diagCov_self
assert_pure_kernel diagonalGaussian_exists
assert_pure_kernel diagonalGaussian_unique
assert_pure_kernel diagGaussian_twoPoint
assert_pure_kernel diagGaussian_twoPoint_unitSeq
assert_pure_kernel bilinGram_diagCov_unitSeq
assert_pure_kernel diagGaussian_marginal_unitSeq
assert_pure_kernel diagGaussian_eq_diracZero_iff
assert_pure_kernel eq_dirac_iff_of_extends_diagGaussian
assert_pure_kernel eq_dirac_of_extends_diagGaussian_zero
assert_pure_kernel diagGaussian_injective
assert_pure_kernel eq_of_extends_diagGaussian
assert_pure_kernel ne_of_extends_of_ne
assert_pure_kernel exists_charFn_iff_nonneg_coeff
assert_pure_kernel diagCov_one
assert_pure_kernel diagGaussian_one
assert_pure_kernel memℓp_weight_halfPow
assert_pure_kernel not_summable_geometric
assert_pure_kernel not_tempered_four_pow
assert_pure_kernel diagonalGaussian_weight_sq_one

#print axioms norm_sqrtWeightLp_le
#print axioms continuous_diagCov_self
#print axioms diagonalGaussian_exists
#print axioms diagonalGaussian_unique
#print axioms diagGaussian_twoPoint
#print axioms diagGaussian_marginal_unitSeq
#print axioms eq_dirac_iff_of_extends_diagGaussian
#print axioms ne_of_extends_of_ne
#print axioms exists_charFn_iff_nonneg_coeff
#print axioms diagGaussian_one
#print axioms not_tempered_four_pow
#print axioms diagonalGaussian_weight_sq_one

end RapidDecreaseDiagonalGaussian

end PhysProof
