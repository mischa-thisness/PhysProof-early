import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Real.Pi.Bounds
import PhysProof.Validation.CosmologyGravity.PrecisionGRTest
import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest
import PhysProof.Util.AssertPureKernel

/-!
# Hulse–Taylor orbital decay, computed from the timing elements

The binary pulsar PSR B1913+16 loses orbital energy to gravitational waves, so
its orbital period shrinks. General relativity predicts the rate `Ṗ_b` from the
Peters–Mathews quadrupole formula. `PrecisionGRTest.hulse_taylor_ratio` stores
the published ratio of observed to predicted decay, `0.9983 ± 0.0016`, but the
predicted rate itself was quoted, never computed. This file computes it from
the measured orbital elements of Weisberg & Huang (2016).

## The mechanism

The pulsar's masses are not measured directly. Two relativistic timing
effects, the periastron advance `⟨ω̇⟩` and the Einstein delay `γ`, each depend
on the masses (WH2016 Eqs. 16 and 17). Write the total mass as `M` and the
companion's share as `X = m₂ / M`. Then Eq. 16 fixes
`S := (T_⊙ n M)^(2/3) = ⟨ω̇⟩ (1 − e²) P_b / (6π)`, Eq. 17 fixes
`X (1 + X) = K := 2π γ / (P_b e S)`, and the Peters–Mathews rate (WH2016
Eq. 22) becomes `Ṗ_b = −(192π/5) f(e) X (1 − X) S^(5/2)`. The solar time
constant `T_⊙ = G M_⊙ / c³` cancels: it converts `M` into solar masses but
does not change the predicted decay (WH2016 footnote 6 says the rate follows
from the orbital measurables alone; here the kernel checks the algebra).

## What is proved (pure kernel, no `sorry`)

* `pkMasses_solve_postKeplerian`, `pkMasses_unique`: for any `T_⊙, P_b > 0`,
  `0 < e < 1`, `⟨ω̇⟩ > 0`, `γ ≥ 0`, the closed-form masses solve Eqs. 16–17
  exactly, and they are the only solution with a positive companion mass. No
  sign is assumed for `m₁`, but only because Eq. 16 forces `M = m₁ + m₂ > 0`
  under Mathlib's `rpow` convention for a negative base, which multiplies by
  `cos(2π/3) = −1/2`. With a real cube root, `(m₁+m₂)^(2/3)` is positive for
  `M < 0`, and on the WH2016 data Eqs. 16–17 then have another exact solution
  with `m₂ > 0`: `M ≈ −2.828`, `m₁ ≈ −7.047`, `m₂ ≈ 4.219` (a session-1061
  floating-point check, not a theorem here). Physically, `M > 0` therefore
  remains an assumption. The companion-mass hypothesis is necessary:
  `pkMasses_mirror_solve` gives a second solution with `m₂ < 0`.
* `petersMathewsPbdot_pk`, `hulseTaylorPbdotGR_Tsun_independent`: the
  reduction above, and the `T_⊙`-independence of the predicted rate.
* `hulseTaylorPbdotGR_mem`: on the WH2016 elements,
  `Ṗ_b^GR ∈ (−2.4026303, −2.4026301) × 10⁻¹²`, inside the paper's printed
  `(−2.40263 ± 0.00005) × 10⁻¹²` (`hulseTaylorPbdotGR_within_printed`).
* `hulseTaylorPulsarMass_mem`, `hulseTaylorCompanionMass_mem`: the derived
  masses are `1.43786…` and `1.39049…` M_⊙, which round to the printed `1.438`
  and `1.390` (`hulseTaylorMasses_round_to_printed`).
* `hulse_taylor_ratio_matches_derived_pbdot`: the paper's intrinsic decay
  `−2.398 × 10⁻¹²` divided by the derived rate lies in `(0.99807, 0.99808)`,
  inside the stored 1σ interval `0.9983 ± 0.0016`. This places the derived
  ratio inside the stored measurement's interval. It does not place GR's
  ratio `1` within one uncertainty: `hulse_taylor_derived_ratio_gr_offset`
  puts `1` between `1.2` and `1.21` stored uncertainties above the derived
  ratio, and PrecisionGRTest's `gr_prediction_not_mem_hulse_taylor_1sigma` and
  `hulse_taylor_gr_deviation_eq` put it `17/16` of one above the stored
  `0.9983`, inside 2σ.
* `hulse_taylor_ratio_central_needs_rounding_edge` and
  `hulse_taylor_ratio_central_reachable_within_rounding`: the derived ratio is
  `0.99807`, not the stored `0.9983`. A ratio of at least `0.99825` needs an
  intrinsic decay below `−2.3984 × 10⁻¹²`, the top tenth of the rounding window
  of the printed `−2.398`; such a value exists in that window. The stored ratio
  is not edited.
* Negative control, `hulseTaylor_printedMasses_miss_printed_pbdotGR`: with the
  printed rounded masses `1.438, 1.390` the same formula gives
  `(−2.4022, −2.4020) × 10⁻¹²`, outside the paper's interval. Rounding the
  masses to `10⁻³` moves `Ṗ_b` by about `2 × 10⁻⁴` relative, ten times the
  quoted uncertainty, so quoting the masses does not reproduce the paper.
* `hulseTaylorTsun_matches_sunGravParam`: WH2016's `T_⊙` agrees with the
  in-house `sunGravParam_m3_s2 / c³` (ClassicalAndPTATest) to `2 × 10⁻¹⁵ s`.

## What is cited, not derived

* The Peters–Mathews formula (WH2016 Eq. 22, after Peters & Mathews 1963) and
  the first-post-Newtonian periastron-advance and Einstein-delay formulas
  (WH2016 Eqs. 16 and 17). They enter as definitions. Nothing here derives them
  from Einstein's field equations.
* Every input number: WH2016 Table 2 (`P_b, e, ⟨ω̇⟩, γ, Ṗ_b^obs`), §3.1 after
  Eq. 3 (`T_⊙ = 4.925490947 µs`) and §4.1 (`Ṗ_b^gal = −0.025(4) × 10⁻¹²`). The
  Galactic correction depends on a Galactic model and the pulsar distance.
  Nothing here derives it.

## Scope limits

* Central values only. The paper's `± 0.00005` comes from propagating the
  covariance of the fitted elements; nothing here propagates uncertainties.
* Two unit conventions are assumptions, chosen because they reproduce the
  printed values. (i) `⟨ω̇⟩` is in degrees per Julian year (365.25 d). The
  tropical year (365.2422 d) gives `−2.402757 × 10⁻¹²`, outside the printed
  interval. That number is a session-1061 floating-point observation, not a
  theorem here. (ii) `γ` is read in seconds. Table 2 labels the row `γ (ms)`
  with the value `0.004307`. Read literally in milliseconds, the companion mass
  would come out near `0.002 M_⊙`, not `1.390`.
* Source: arXiv:1606.02744v1, the accepted manuscript ("Accepted by APJ 2016
  Jun 1"). The PDF was fetched in session 1061, sha256
  `5461a5ed567117a4ba16b3d536423c33c0cdfeeaa2c3388f5bf5b89b7c91e0c1`. The
  typeset ApJ 829, 55 was not compared. The stored ratio `0.9983 ± 0.0016`
  matches that manuscript's abstract and Eq. 23.
* The rate is leading-order (quadrupole) general relativity. Nothing here
  includes higher post-Newtonian radiation-reaction terms.

## References

* Weisberg, J. M. & Huang, Y. (2016), "Relativistic Measurements from Timing
  the Binary Pulsar PSR B1913+16", ApJ 829, 55,
  doi:10.3847/0004-637X/829/1/55, arXiv:1606.02744.
* Peters, P. C. & Mathews, J. (1963), "Gravitational Radiation from Point
  Masses in a Keplerian Orbit", Phys. Rev. 131, 435,
  doi:10.1103/PhysRev.131.435.
* Damour, T. & Deruelle, N. (1986), Ann. Inst. Henri Poincaré 44, 263
  (timing formula with the post-Keplerian parameters).
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

noncomputable section

namespace PhysProof

open Real

/-! ## Generic real-analysis helpers -/

namespace PetersMathews

/-- `(P_b / 2π)^(−p) = (2π / P_b)^p` for `P_b > 0`. -/
theorem period_rpow_neg {Pb p : ℝ} (hPb : 0 < Pb) :
    (Pb / (2 * π)) ^ (-p) = (2 * π / Pb) ^ p := by
  rw [Real.rpow_neg (by positivity), ← Real.inv_rpow (by positivity), inv_div]

/-- `(S √S)^(5/3) = S² √S` for `S > 0` (both sides are `S^(5/2)`). -/
theorem mul_sqrt_rpow_five_thirds {S : ℝ} (hS : 0 < S) :
    (S * √S) ^ (5 / 3 : ℝ) = S ^ 2 * √S := by
  have h32 : S * √S = S ^ (3 / 2 : ℝ) := by
    rw [Real.sqrt_eq_rpow, show (3 / 2 : ℝ) = 1 + 1 / 2 by norm_num, Real.rpow_add hS,
      Real.rpow_one]
  rw [h32, ← Real.rpow_mul hS.le, Real.sqrt_eq_rpow,
    show (3 / 2 : ℝ) * (5 / 3) = 2 + 1 / 2 by norm_num, Real.rpow_add hS, Real.rpow_two]

/-- `(S √S)^(2/3) = S` for `S > 0`. -/
theorem mul_sqrt_rpow_two_thirds {S : ℝ} (hS : 0 < S) :
    (S * √S) ^ (2 / 3 : ℝ) = S := by
  have h32 : S * √S = S ^ (3 / 2 : ℝ) := by
    rw [Real.sqrt_eq_rpow, show (3 / 2 : ℝ) = 1 + 1 / 2 by norm_num, Real.rpow_add hS,
      Real.rpow_one]
  rw [h32, ← Real.rpow_mul hS.le, show (3 / 2 : ℝ) * (2 / 3) = 1 by norm_num, Real.rpow_one]

/-- Mathlib's 20-digit bounds on `π`, as rationals. -/
theorem pi_bounds_d20 :
    (314159265358979323846 / 10 ^ 20 : ℝ) < π ∧ π < 314159265358979323847 / 10 ^ 20 := by
  constructor
  · have := Real.pi_gt_d20; norm_num at this ⊢; linarith
  · have := Real.pi_lt_d20; norm_num at this ⊢; linarith

/-- Strict monotonicity of a product of four nonnegative factors. -/
theorem mul4_lt_mul4 {a b c d a' b' c' d' : ℝ} (ha : a < a') (hb : b < b') (hc : c < c')
    (hd : d < d') (ha0 : 0 ≤ a) (hb0 : 0 ≤ b) (hc0 : 0 ≤ c) (hd0 : 0 ≤ d) :
    a * b * c * d < a' * b' * c' * d' := by
  have h1 : a * b < a' * b' := mul_lt_mul'' ha hb ha0 hb0
  have h2 : a * b * c < a' * b' * c' := mul_lt_mul'' h1 hc (by positivity) hc0
  exact mul_lt_mul'' h2 hd (by positivity) hd0

/-- A lower bound on `y^(5/3)` from a comparison of integer powers. -/
theorem rpow_five_thirds_gt {y L : ℝ} (hy : 0 ≤ y) (h : L ^ 3 < y ^ 5) :
    L < y ^ (5 / 3 : ℝ) := by
  apply lt_of_pow_lt_pow_left₀ 3 (Real.rpow_nonneg hy _)
  rw [← Real.rpow_natCast (y ^ (5 / 3 : ℝ)) 3, ← Real.rpow_mul hy,
    show (5 / 3 : ℝ) * ((3 : ℕ) : ℝ) = ((5 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
  exact h

/-- An upper bound on `y^(5/3)` from a comparison of integer powers. -/
theorem rpow_five_thirds_lt {y U : ℝ} (hy : 0 ≤ y) (hU : 0 ≤ U) (h : y ^ 5 < U ^ 3) :
    y ^ (5 / 3 : ℝ) < U := by
  apply lt_of_pow_lt_pow_left₀ 3 hU
  rw [← Real.rpow_natCast (y ^ (5 / 3 : ℝ)) 3, ← Real.rpow_mul hy,
    show (5 / 3 : ℝ) * ((3 : ℕ) : ℝ) = ((5 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
  exact h

end PetersMathews

open PetersMathews

/-! ## The cited general-relativistic formulas (WH2016 Eqs. 16, 17, 22)

Masses are in solar masses, `T_⊙ = G M_⊙ / c³` and `P_b` in seconds, the
periastron advance in radians per second, and `γ` in seconds. These are
definitions transcribed from the cited paper, not derived here. -/

/-- **Peters–Mathews eccentricity enhancement** (WH2016 Eq. 22, Peters &
    Mathews 1963): `f(e) = (1 + 73/24 e² + 37/96 e⁴) / (1 − e²)^(7/2)`. An
    eccentric orbit radiates more strongly than a circular one with the same
    period (`f(0) = 1`, `petersMathewsEnhancement_zero`). For PSR B1913+16,
    `f ≈ 11.857` (`hulseTaylor_enhancement_bounds`). -/
def petersMathewsEnhancement (e : ℝ) : ℝ :=
  (1 + 73 / 24 * e ^ 2 + 37 / 96 * e ^ 4) / (1 - e ^ 2) ^ (7 / 2 : ℝ)

/-- **Peters–Mathews orbital-period derivative** (WH2016 Eq. 22, first form):
    `Ṗ_b = −(192π/5) T_⊙^(5/3) (P_b/2π)^(−5/3) f(e) m₁ m₂ (m₁+m₂)^(−1/3)`.
    Cited, not derived from the field equations. -/
def petersMathewsPbdot (Tsun Pb e m1 m2 : ℝ) : ℝ :=
  -(192 * π / 5) * Tsun ^ (5 / 3 : ℝ) * (Pb / (2 * π)) ^ (-(5 / 3) : ℝ) *
    petersMathewsEnhancement e * m1 * m2 * (m1 + m2) ^ (-(1 / 3) : ℝ)

/-- **General-relativistic periastron advance** (WH2016 Eq. 16), in radians
    per unit time:
    `⟨ω̇⟩ = 3 T_⊙^(2/3) (P_b/2π)^(−5/3) (1 − e²)⁻¹ (m₁+m₂)^(2/3)`. Cited. -/
def periastronAdvanceGR (Tsun Pb e m1 m2 : ℝ) : ℝ :=
  3 * Tsun ^ (2 / 3 : ℝ) * (Pb / (2 * π)) ^ (-(5 / 3) : ℝ) * (1 - e ^ 2)⁻¹ *
    (m1 + m2) ^ (2 / 3 : ℝ)

/-- **General-relativistic Einstein delay amplitude** (WH2016 Eq. 17):
    `γ = T_⊙^(2/3) e (P_b/2π)^(1/3) m₂ (m₁ + 2m₂) (m₁+m₂)^(−4/3)`. Cited. -/
def einsteinDelayGR (Tsun Pb e m1 m2 : ℝ) : ℝ :=
  Tsun ^ (2 / 3 : ℝ) * e * (Pb / (2 * π)) ^ (1 / 3 : ℝ) * m2 * (m1 + 2 * m2) *
    (m1 + m2) ^ (-(4 / 3) : ℝ)

/-! ## Closed-form inversion of Eqs. 16–17 -/

/-- The post-Newtonian velocity parameter `S = (T_⊙ n M)^(2/3) ≈ (v/c)²`, with
    `n = 2π/P_b`, read off from the periastron advance:
    `S = ⟨ω̇⟩ (1 − e²) P_b / (6π)`. -/
def pkVelocitySq (Pb e omdot : ℝ) : ℝ := omdot * (1 - e ^ 2) * Pb / (6 * π)

/-- Total mass (solar masses) from the periastron advance:
    `M = S √S · P_b / (2π T_⊙)`, i.e. `T_⊙ n M = S^(3/2)`. -/
def pkTotalMass (Tsun Pb e omdot : ℝ) : ℝ :=
  pkVelocitySq Pb e omdot * √(pkVelocitySq Pb e omdot) * Pb / (2 * π * Tsun)

/-- The Einstein-delay mass function `K = 2π γ / (P_b e S)`; Eq. 17 reads
    `X (1 + X) = K` for the companion fraction `X = m₂ / M`. -/
def pkMassFunctionK (Pb e omdot gam : ℝ) : ℝ :=
  2 * π * gam / (Pb * e * pkVelocitySq Pb e omdot)

/-- Companion mass fraction `X = m₂/M`, the positive root of
    `X² + X − K = 0`: `X = (√(1 + 4K) − 1)/2`. -/
def pkCompanionFraction (Pb e omdot gam : ℝ) : ℝ :=
  (√(1 + 4 * pkMassFunctionK Pb e omdot gam) - 1) / 2

/-- Companion mass `m₂ = X M` (solar masses). -/
def pkCompanionMass (Tsun Pb e omdot gam : ℝ) : ℝ :=
  pkCompanionFraction Pb e omdot gam * pkTotalMass Tsun Pb e omdot

/-- Pulsar mass `m₁ = (1 − X) M` (solar masses). -/
def pkPulsarMass (Tsun Pb e omdot gam : ℝ) : ℝ :=
  (1 - pkCompanionFraction Pb e omdot gam) * pkTotalMass Tsun Pb e omdot

/-- **Mass-fraction form of Peters–Mathews.** For any total mass `M > 0` split
    as `m₁ = (1 − X) M`, `m₂ = X M`:
    `Ṗ_b = −(192π/5) f(e) X (1 − X) (T_⊙ (2π/P_b) M)^(5/3)`. -/
theorem petersMathewsPbdot_massFraction {Tsun Pb e M X : ℝ} (hT : 0 < Tsun)
    (hPb : 0 < Pb) (hM : 0 < M) :
    petersMathewsPbdot Tsun Pb e ((1 - X) * M) (X * M) =
      -(192 * π / 5) * petersMathewsEnhancement e * (X * (1 - X)) *
        (Tsun * (2 * π / Pb) * M) ^ (5 / 3 : ℝ) := by
  unfold petersMathewsPbdot
  have h1 : (1 - X) * M + X * M = M := by ring
  have hn : 0 < 2 * π / Pb := by positivity
  have h3 : (Tsun * (2 * π / Pb) * M) ^ (5 / 3 : ℝ) =
      Tsun ^ (5 / 3 : ℝ) * (2 * π / Pb) ^ (5 / 3 : ℝ) * M ^ (5 / 3 : ℝ) := by
    rw [Real.mul_rpow (by positivity) hM.le, Real.mul_rpow hT.le hn.le]
  have h4 : M ^ (5 / 3 : ℝ) = M ^ 2 * M ^ (-(1 / 3) : ℝ) := by
    rw [show (5 / 3 : ℝ) = 2 + (-(1 / 3)) by norm_num, Real.rpow_add hM, Real.rpow_two]
  rw [h1, period_rpow_neg hPb, h3, h4]
  ring

/-- Mass-fraction form of the periastron advance (Eq. 16):
    `⟨ω̇⟩ = 3 (1 − e²)⁻¹ (2π/P_b) (T_⊙ (2π/P_b) M)^(2/3)`. -/
theorem periastronAdvanceGR_massFraction {Tsun Pb e M X : ℝ} (hT : 0 < Tsun)
    (hPb : 0 < Pb) (hM : 0 < M) :
    periastronAdvanceGR Tsun Pb e ((1 - X) * M) (X * M) =
      3 * (1 - e ^ 2)⁻¹ * (2 * π / Pb) * (Tsun * (2 * π / Pb) * M) ^ (2 / 3 : ℝ) := by
  unfold periastronAdvanceGR
  have h1 : (1 - X) * M + X * M = M := by ring
  have hn : 0 < 2 * π / Pb := by positivity
  have h3 : (Tsun * (2 * π / Pb) * M) ^ (2 / 3 : ℝ) =
      Tsun ^ (2 / 3 : ℝ) * (2 * π / Pb) ^ (2 / 3 : ℝ) * M ^ (2 / 3 : ℝ) := by
    rw [Real.mul_rpow (by positivity) hM.le, Real.mul_rpow hT.le hn.le]
  have h5 : (2 * π / Pb) ^ (5 / 3 : ℝ) = (2 * π / Pb) * (2 * π / Pb) ^ (2 / 3 : ℝ) := by
    rw [show (5 / 3 : ℝ) = 1 + 2 / 3 by norm_num, Real.rpow_add hn, Real.rpow_one]
  rw [h1, period_rpow_neg hPb, h3, h5]
  ring

/-- Mass-fraction form of the Einstein delay (Eq. 17):
    `γ = e (P_b/2π) X (1 + X) (T_⊙ (2π/P_b) M)^(2/3)`. -/
theorem einsteinDelayGR_massFraction {Tsun Pb e M X : ℝ} (hT : 0 < Tsun)
    (hPb : 0 < Pb) (hM : 0 < M) :
    einsteinDelayGR Tsun Pb e ((1 - X) * M) (X * M) =
      e * (Pb / (2 * π)) * (X * (1 + X)) * (Tsun * (2 * π / Pb) * M) ^ (2 / 3 : ℝ) := by
  unfold einsteinDelayGR
  have h1 : (1 - X) * M + X * M = M := by ring
  have hn : 0 < 2 * π / Pb := by positivity
  have hp : 0 < Pb / (2 * π) := by positivity
  have h3 : (Tsun * (2 * π / Pb) * M) ^ (2 / 3 : ℝ) =
      Tsun ^ (2 / 3 : ℝ) * (2 * π / Pb) ^ (2 / 3 : ℝ) * M ^ (2 / 3 : ℝ) := by
    rw [Real.mul_rpow (by positivity) hM.le, Real.mul_rpow hT.le hn.le]
  have h13 : (Pb / (2 * π)) ^ (1 / 3 : ℝ) = (Pb / (2 * π)) * (2 * π / Pb) ^ (2 / 3 : ℝ) := by
    rw [← period_rpow_neg hPb, show (1 / 3 : ℝ) = 1 + (-(2 / 3)) by norm_num,
      Real.rpow_add hp, Real.rpow_one]
  have h43 : M ^ (2 / 3 : ℝ) = M ^ 2 * M ^ (-(4 / 3) : ℝ) := by
    rw [show (2 / 3 : ℝ) = 2 + (-(4 / 3)) by norm_num, Real.rpow_add hM, Real.rpow_two]
  rw [h1, h3, h13, h43]
  ring

theorem pkTotalMass_scale {Tsun Pb e omdot : ℝ} (hT : 0 < Tsun) (hPb : 0 < Pb) :
    Tsun * (2 * π / Pb) * pkTotalMass Tsun Pb e omdot =
      pkVelocitySq Pb e omdot * √(pkVelocitySq Pb e omdot) := by
  unfold pkTotalMass
  field_simp

theorem pkVelocitySq_pos {Pb e omdot : ℝ} (hPb : 0 < Pb) (he : e ^ 2 < 1)
    (hom : 0 < omdot) : 0 < pkVelocitySq Pb e omdot := by
  unfold pkVelocitySq
  have : 0 < 1 - e ^ 2 := by linarith
  positivity

theorem pkTotalMass_pos {Tsun Pb e omdot : ℝ} (hT : 0 < Tsun) (hPb : 0 < Pb)
    (he : e ^ 2 < 1) (hom : 0 < omdot) : 0 < pkTotalMass Tsun Pb e omdot := by
  have hS := pkVelocitySq_pos hPb he hom
  unfold pkTotalMass
  have : 0 < √(pkVelocitySq Pb e omdot) := Real.sqrt_pos.mpr hS
  positivity

theorem pkCompanionFraction_quadratic {Pb e omdot gam : ℝ}
    (h : 0 ≤ 1 + 4 * pkMassFunctionK Pb e omdot gam) :
    pkCompanionFraction Pb e omdot gam * (1 + pkCompanionFraction Pb e omdot gam) =
      pkMassFunctionK Pb e omdot gam := by
  unfold pkCompanionFraction
  have hq := Real.sq_sqrt h
  linear_combination (1 / 4 : ℝ) * hq

theorem pkMassFunctionK_nonneg {Pb e omdot gam : ℝ} (hPb : 0 < Pb) (he0 : 0 < e)
    (he : e ^ 2 < 1) (hom : 0 < omdot) (hg : 0 ≤ gam) :
    0 ≤ pkMassFunctionK Pb e omdot gam := by
  have hS := pkVelocitySq_pos hPb he hom
  unfold pkMassFunctionK
  positivity

/-- **The closed-form masses solve the two post-Keplerian equations.** For any
    `T_⊙, P_b > 0`, `0 < e`, `e² < 1`, `⟨ω̇⟩ > 0`, `γ ≥ 0`, the masses
    `pkPulsarMass`, `pkCompanionMass` reproduce the given periastron advance
    (Eq. 16) and Einstein delay (Eq. 17) exactly. -/
theorem pkMasses_solve_postKeplerian {Tsun Pb e omdot gam : ℝ} (hT : 0 < Tsun)
    (hPb : 0 < Pb) (he0 : 0 < e) (he : e ^ 2 < 1) (hom : 0 < omdot) (hg : 0 ≤ gam) :
    periastronAdvanceGR Tsun Pb e (pkPulsarMass Tsun Pb e omdot gam)
        (pkCompanionMass Tsun Pb e omdot gam) = omdot ∧
      einsteinDelayGR Tsun Pb e (pkPulsarMass Tsun Pb e omdot gam)
        (pkCompanionMass Tsun Pb e omdot gam) = gam := by
  have hS := pkVelocitySq_pos hPb he hom
  have hM := pkTotalMass_pos hT hPb he hom
  have hK := pkMassFunctionK_nonneg (gam := gam) hPb he0 he hom hg
  have hc : 0 < 1 - e ^ 2 := by linarith
  have hpi : 0 < π := Real.pi_pos
  unfold pkPulsarMass pkCompanionMass
  constructor
  · rw [periastronAdvanceGR_massFraction hT hPb hM, pkTotalMass_scale hT hPb,
      mul_sqrt_rpow_two_thirds hS]
    unfold pkVelocitySq
    field_simp
    norm_num
  · rw [einsteinDelayGR_massFraction hT hPb hM, pkTotalMass_scale hT hPb,
      mul_sqrt_rpow_two_thirds hS, pkCompanionFraction_quadratic (by linarith)]
    unfold pkMassFunctionK
    field_simp

/-- A positive periastron advance forces a positive total mass. For
    `m₁ + m₂ < 0` the real power `(m₁+m₂)^(2/3)` is negative (Mathlib's `rpow`
    of a negative base carries the factor `cos(2π/3) = −1/2`), and for
    `m₁ + m₂ = 0` it vanishes; either way Eq. 16 cannot equal `⟨ω̇⟩ > 0`.

    **Convention dependence.** This lemma is a fact about Mathlib's `rpow`, not
    about physics. With a real cube root, `(m₁+m₂)^(2/3)` is positive for
    `m₁ + m₂ < 0`, and the lemma fails: on the WH2016 data the point
    `M ≈ −2.828`, `m₁ ≈ −7.047`, `m₂ ≈ 4.219` solves Eqs. 16–17 (floating-point
    check in session 1061, not a theorem here). -/
theorem periastronAdvanceGR_totalMass_pos {Tsun Pb e omdot m1 m2 : ℝ} (hT : 0 < Tsun)
    (hPb : 0 < Pb) (he : e ^ 2 < 1) (hom : 0 < omdot)
    (h16 : periastronAdvanceGR Tsun Pb e m1 m2 = omdot) : 0 < m1 + m2 := by
  have hc : 0 < 1 - e ^ 2 := by linarith
  have hpos : 0 < 3 * Tsun ^ (2 / 3 : ℝ) * (Pb / (2 * π)) ^ (-(5 / 3) : ℝ) * (1 - e ^ 2)⁻¹ := by
    positivity
  unfold periastronAdvanceGR at h16
  rcases lt_trichotomy (m1 + m2) 0 with hlt | heq | hgt
  · have hcos : Real.cos (2 / 3 * π) = -(1 / 2) := by
      rw [show 2 / 3 * π = π - π / 3 by ring, Real.cos_pi_sub, Real.cos_pi_div_three]
    have hneg : (m1 + m2) ^ (2 / 3 : ℝ) < 0 := by
      rw [Real.rpow_def_of_neg hlt, hcos]
      have := Real.exp_pos (Real.log (m1 + m2) * (2 / 3))
      linarith
    have := mul_neg_of_pos_of_neg hpos hneg
    linarith
  · rw [heq, Real.zero_rpow (by norm_num), mul_zero] at h16
    linarith
  · exact hgt

/-- **Uniqueness of the post-Keplerian masses.** Any masses with `m₂ > 0` that
    satisfy Eqs. 16 and 17 for the given `⟨ω̇⟩, γ` are the closed forms. No
    sign is assumed for `m₁`: Eq. 16 forces `m₁ + m₂ > 0`
    (`periastronAdvanceGR_totalMass_pos`), but only under Mathlib's `rpow`
    convention for negative bases. With a real cube root, a solution with
    `m₁ + m₂ < 0` and `m₂ > 0` exists on the WH2016 data (`m₁ ≈ −7.047`,
    `m₂ ≈ 4.219`, a floating-point check, not a theorem here), so physically
    `M > 0` remains an assumption. The hypothesis `m₂ > 0` does work:
    Eq. 17 is a quadratic in `X = m₂/M` whose other root `−1 − X` gives a second
    solution with negative companion mass (`pkMasses_mirror_solve`). So the
    predicted `Ṗ_b` is a function of the measurements once the companion mass is
    required to be positive (and, physically, the total mass as well). -/
theorem pkMasses_unique {Tsun Pb e omdot gam m1 m2 : ℝ} (hT : 0 < Tsun) (hPb : 0 < Pb)
    (he0 : 0 < e) (he : e ^ 2 < 1) (hom : 0 < omdot) (hm2 : 0 < m2)
    (h16 : periastronAdvanceGR Tsun Pb e m1 m2 = omdot)
    (h17 : einsteinDelayGR Tsun Pb e m1 m2 = gam) :
    m1 = pkPulsarMass Tsun Pb e omdot gam ∧ m2 = pkCompanionMass Tsun Pb e omdot gam := by
  have hM : 0 < m1 + m2 := periastronAdvanceGR_totalMass_pos hT hPb he hom h16
  have hS := pkVelocitySq_pos hPb he hom
  have hc : 0 < 1 - e ^ 2 := by linarith
  have hpi : 0 < π := Real.pi_pos
  set M := m1 + m2 with hMdef
  set X := m2 / M with hXdef
  have hm1' : m1 = (1 - X) * M := by rw [hXdef]; field_simp; linarith
  have hm2' : m2 = X * M := by rw [hXdef]; field_simp
  have hX0 : 0 < X := by positivity
  rw [hm1', hm2'] at h16 h17
  rw [periastronAdvanceGR_massFraction hT hPb hM] at h16
  rw [einsteinDelayGR_massFraction hT hPb hM] at h17
  set y := Tsun * (2 * π / Pb) * M with hydef
  have hy : 0 < y := by positivity
  have hy23 : y ^ (2 / 3 : ℝ) = pkVelocitySq Pb e omdot := by
    unfold pkVelocitySq
    rw [← h16]
    field_simp
    ring
  have hyS : y = pkVelocitySq Pb e omdot * √(pkVelocitySq Pb e omdot) := by
    have h1 : y = (y ^ (2 / 3 : ℝ)) ^ (3 / 2 : ℝ) := by
      rw [← Real.rpow_mul hy.le, show (2 / 3 : ℝ) * (3 / 2) = 1 by norm_num, Real.rpow_one]
    rw [h1, hy23, Real.sqrt_eq_rpow, show (3 / 2 : ℝ) = 1 + 1 / 2 by norm_num,
      Real.rpow_add hS, Real.rpow_one]
  have hMeq : M = pkTotalMass Tsun Pb e omdot := by
    have h2 := pkTotalMass_scale (e := e) (omdot := omdot) hT hPb
    rw [← hyS, hydef] at h2
    have hk : 0 < Tsun * (2 * π / Pb) := by positivity
    exact mul_left_cancel₀ hk.ne' h2.symm
  have hXK : X * (1 + X) = pkMassFunctionK Pb e omdot gam := by
    unfold pkMassFunctionK
    rw [hy23] at h17
    rw [← h17]
    field_simp
  have hK : 0 ≤ 1 + 4 * pkMassFunctionK Pb e omdot gam := by nlinarith
  have hXeq : X = pkCompanionFraction Pb e omdot gam := by
    unfold pkCompanionFraction
    have : 1 + 4 * pkMassFunctionK Pb e omdot gam = (2 * X + 1) ^ 2 := by
      rw [← hXK]; ring
    rw [this, Real.sqrt_sq (by linarith)]
    ring
  unfold pkPulsarMass pkCompanionMass
  rw [← hXeq, ← hMeq]
  exact ⟨hm1', hm2'⟩

/-- **The mirror root (negative control for `pkMasses_unique`).** The pair
    `m₁ = (2 + X) M`, `m₂ = −(1 + X) M`, from the other root `X' = −1 − X` of
    `X'(1 + X') = K`, also solves Eqs. 16 and 17, with a negative companion
    mass. Dropping `m₂ > 0` from `pkMasses_unique` therefore makes it false. -/
theorem pkMasses_mirror_solve {Tsun Pb e omdot gam : ℝ} (hT : 0 < Tsun) (hPb : 0 < Pb)
    (he0 : 0 < e) (he : e ^ 2 < 1) (hom : 0 < omdot) (hg : 0 ≤ gam) :
    periastronAdvanceGR Tsun Pb e
        ((1 - (-1 - pkCompanionFraction Pb e omdot gam)) * pkTotalMass Tsun Pb e omdot)
        ((-1 - pkCompanionFraction Pb e omdot gam) * pkTotalMass Tsun Pb e omdot) = omdot ∧
      einsteinDelayGR Tsun Pb e
        ((1 - (-1 - pkCompanionFraction Pb e omdot gam)) * pkTotalMass Tsun Pb e omdot)
        ((-1 - pkCompanionFraction Pb e omdot gam) * pkTotalMass Tsun Pb e omdot) = gam ∧
      (-1 - pkCompanionFraction Pb e omdot gam) * pkTotalMass Tsun Pb e omdot < 0 := by
  have hM := pkTotalMass_pos hT hPb he hom
  have hK := pkMassFunctionK_nonneg (gam := gam) hPb he0 he hom hg
  obtain ⟨h16, h17⟩ := pkMasses_solve_postKeplerian (gam := gam) hT hPb he0 he hom hg
  unfold pkPulsarMass pkCompanionMass at h16 h17
  rw [periastronAdvanceGR_massFraction hT hPb hM] at h16 ⊢
  rw [einsteinDelayGR_massFraction hT hPb hM] at h17 ⊢
  have hX : 0 ≤ pkCompanionFraction Pb e omdot gam := by
    unfold pkCompanionFraction
    have : 1 ≤ √(1 + 4 * pkMassFunctionK Pb e omdot gam) := Real.one_le_sqrt.mpr (by linarith)
    linarith
  refine ⟨h16, ?_, ?_⟩
  · linear_combination h17
  · have : -1 - pkCompanionFraction Pb e omdot gam < 0 := by linarith
    exact mul_neg_of_neg_of_pos this hM

/-- **Reduction: `T_⊙` cancels.** With the post-Keplerian masses the
    Peters–Mathews rate is `−(192π/5) f(e) X (1 − X) S² √S`, with no `T_⊙`
    left. -/
theorem petersMathewsPbdot_pk {Tsun Pb e omdot gam : ℝ} (hT : 0 < Tsun) (hPb : 0 < Pb)
    (he : e ^ 2 < 1) (hom : 0 < omdot) :
    petersMathewsPbdot Tsun Pb e (pkPulsarMass Tsun Pb e omdot gam)
        (pkCompanionMass Tsun Pb e omdot gam) =
      -(192 * π / 5) * petersMathewsEnhancement e *
        (pkCompanionFraction Pb e omdot gam * (1 - pkCompanionFraction Pb e omdot gam)) *
        (pkVelocitySq Pb e omdot ^ 2 * √(pkVelocitySq Pb e omdot)) := by
  unfold pkPulsarMass pkCompanionMass
  rw [petersMathewsPbdot_massFraction hT hPb (pkTotalMass_pos hT hPb he hom),
    pkTotalMass_scale hT hPb, mul_sqrt_rpow_five_thirds (pkVelocitySq_pos hPb he hom)]

theorem petersMathewsEnhancement_eq_sqrt {e : ℝ} (he : e ^ 2 < 1) :
    petersMathewsEnhancement e =
      (1 + 73 / 24 * e ^ 2 + 37 / 96 * e ^ 4) / ((1 - e ^ 2) ^ 3 * √(1 - e ^ 2)) := by
  have hc : 0 < 1 - e ^ 2 := by linarith
  unfold petersMathewsEnhancement
  rw [show (7 / 2 : ℝ) = ((3 : ℕ) : ℝ) + 1 / 2 by norm_num, Real.rpow_add hc,
    Real.rpow_natCast, ← Real.sqrt_eq_rpow]

/-- A circular orbit has no eccentricity enhancement: `f(0) = 1`. -/
theorem petersMathewsEnhancement_zero : petersMathewsEnhancement 0 = 1 := by
  unfold petersMathewsEnhancement
  norm_num

/-! ## The PSR B1913+16 elements (Weisberg & Huang 2016)

Transcribed from arXiv:1606.02744v1 (sha256 `5461a5ed…e0c1`), Table 2 and the
text cited per item. Central values only. -/

/-- Orbital period `P_b = 0.322997448918(3)` d (WH2016 Table 2). -/
def hulseTaylorPbDays : ℝ := 322997448918 / 10 ^ 12

/-- Orbital period in seconds (`86400 s/d`). -/
def hulseTaylorPb : ℝ := hulseTaylorPbDays * 86400

/-- Orbital eccentricity `e = 0.6171340(4)` (WH2016 Table 2). -/
def hulseTaylorEcc : ℝ := 6171340 / 10 ^ 7

/-- Mean periastron advance `⟨ω̇⟩ = 4.226585(4)` deg/yr (WH2016 Table 2). -/
def hulseTaylorOmegaDotDegPerYr : ℝ := 4226585 / 10 ^ 6

/-- Julian year in seconds (`365.25 × 86400`). Assumed convention for "yr" in
    WH2016 Table 2. It is the convention that reproduces the printed
    `Ṗ_b^GR`; the tropical year does not (see the module docstring). -/
def julianYearSeconds : ℝ := 36525 / 100 * 86400

/-- `⟨ω̇⟩` converted to radians per second. -/
def hulseTaylorOmegaDot : ℝ := hulseTaylorOmegaDotDegPerYr * (π / 180) / julianYearSeconds

/-- Einstein delay amplitude `γ = 0.004307(4)` s (WH2016 Table 2, whose row is
    labelled "γ (ms)"). Read in seconds; read literally in milliseconds, the
    derived companion mass would be near `0.002 M_⊙` instead of the printed
    `1.390 M_⊙`. -/
def hulseTaylorGamma : ℝ := 4307 / 10 ^ 6

/-- Solar mass in time units, `T_⊙ = G M_⊙ / c³ = 4.925490947 µs`, as stated
    in WH2016 §3.1 after Eq. 3. Enters the masses, not `Ṗ_b^GR`
    (`hulseTaylorPbdotGR_Tsun_independent`). -/
def hulseTaylorTsun : ℝ := 4925490947 / 10 ^ 15

/-- Pulsar mass derived from `⟨ω̇⟩` and `γ` (WH2016 §4.3 prints `1.438(1)`). -/
def hulseTaylorPulsarMass : ℝ :=
  pkPulsarMass hulseTaylorTsun hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma

/-- Companion mass derived from `⟨ω̇⟩` and `γ` (WH2016 §4.3 prints `1.390(1)`). -/
def hulseTaylorCompanionMass : ℝ :=
  pkCompanionMass hulseTaylorTsun hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot
    hulseTaylorGamma

/-- **The GR-predicted orbital decay of PSR B1913+16** (dimensionless, s/s):
    the cited Peters–Mathews formula evaluated at the masses derived from the
    measured `⟨ω̇⟩` and `γ`. WH2016 §5.1 prints `(−2.40263 ± 0.00005) × 10⁻¹²`. -/
def hulseTaylorPbdotGR : ℝ :=
  petersMathewsPbdot hulseTaylorTsun hulseTaylorPb hulseTaylorEcc hulseTaylorPulsarMass
    hulseTaylorCompanionMass

theorem hulseTaylorEcc_sq_lt_one : hulseTaylorEcc ^ 2 < 1 := by
  unfold hulseTaylorEcc; norm_num

theorem hulseTaylorEcc_pos : 0 < hulseTaylorEcc := by
  unfold hulseTaylorEcc; norm_num

theorem hulseTaylorPb_pos : 0 < hulseTaylorPb := by
  unfold hulseTaylorPb hulseTaylorPbDays; norm_num

theorem hulseTaylorTsun_pos : 0 < hulseTaylorTsun := by
  unfold hulseTaylorTsun; norm_num

theorem hulseTaylorOmegaDot_pos : 0 < hulseTaylorOmegaDot := by
  have := Real.pi_pos
  unfold hulseTaylorOmegaDot hulseTaylorOmegaDotDegPerYr julianYearSeconds
  positivity

theorem hulseTaylorGamma_pos : 0 < hulseTaylorGamma := by
  unfold hulseTaylorGamma; norm_num

/-! ## Exact and bracketed intermediate quantities -/

/-- `S = ⟨ω̇⟩ (1 − e²) P_b / (6π)` is an exact rational: the `π` from the
    degree-to-radian conversion cancels the `π` in `n = 2π/P_b`.
    (`S ≈ 2.1427 × 10⁻⁶ ≈ (v/c)²`.) -/
theorem hulseTaylor_velocitySq_eq :
    pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot =
      2347896822406948727940340337 / 1095750000000000000000000000000000 := by
  have hpi : π ≠ 0 := Real.pi_ne_zero
  unfold pkVelocitySq hulseTaylorOmegaDot hulseTaylorOmegaDotDegPerYr julianYearSeconds
    hulseTaylorPb hulseTaylorPbDays hulseTaylorEcc
  field_simp
  norm_num

/-- `K = π κ` with `κ` an exact rational (`K ≈ 0.7333`). -/
theorem hulseTaylor_massFunctionK_eq :
    pkMassFunctionK hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma =
      π * (81933945312500000000000000000000000000000000 /
        351009473153284882637350445157809505669855783) := by
  unfold pkMassFunctionK
  rw [hulseTaylor_velocitySq_eq]
  unfold hulseTaylorPb hulseTaylorPbDays hulseTaylorEcc hulseTaylorGamma
  ring

theorem hulseTaylor_oneSubEccSq_eq :
    1 - hulseTaylorEcc ^ 2 = 154786406511 / 250000000000 := by
  unfold hulseTaylorEcc; norm_num

/-- **The eccentricity enhancement of PSR B1913+16:** `f(0.6171340) ≈ 11.857`.
    The eccentric orbit radiates about twelve times more strongly than a
    circular orbit with the same period. -/
theorem hulseTaylor_enhancement_bounds :
    (118568366881704 / 10 ^ 13 : ℝ) < petersMathewsEnhancement hulseTaylorEcc ∧
      petersMathewsEnhancement hulseTaylorEcc < 118568366881705 / 10 ^ 13 := by
  rw [petersMathewsEnhancement_eq_sqrt hulseTaylorEcc_sq_lt_one, hulseTaylor_oneSubEccSq_eq]
  have hA : 1 + 73 / 24 * hulseTaylorEcc ^ 2 + 37 / 96 * hulseTaylorEcc ^ 4 =
      (13286020574945276098145477 / 6000000000000000000000000 : ℝ) := by
    unfold hulseTaylorEcc; norm_num
  rw [hA]
  have hr1 : (786858072363752 / 10 ^ 15 : ℝ) < √(154786406511 / 250000000000 : ℝ) := by
    rw [Real.lt_sqrt (by norm_num)]; norm_num
  have hr2 : √(154786406511 / 250000000000 : ℝ) < 786858072363753 / 10 ^ 15 := by
    rw [Real.sqrt_lt' (by norm_num)]; norm_num
  set r := √(154786406511 / 250000000000 : ℝ)
  have hr0 : 0 < r := by linarith
  constructor
  · rw [lt_div_iff₀ (by positivity)]
    linarith
  · rw [div_lt_iff₀ (by positivity)]
    linarith

theorem hulseTaylor_sqrtVelocitySq_bounds :
    (146380681368043 / 10 ^ 17 : ℝ) <
        √(pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot) ∧
      √(pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot) <
        146380681368044 / 10 ^ 17 := by
  rw [hulseTaylor_velocitySq_eq]
  constructor
  · rw [Real.lt_sqrt (by norm_num)]; norm_num
  · rw [Real.sqrt_lt' (by norm_num)]; norm_num

/-- `S^(5/2) = S² √S ≈ 6.7208 × 10⁻¹⁵`. -/
theorem hulseTaylor_velocityFactor_bounds :
    (672076673043 / 10 ^ 26 : ℝ) <
        pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot ^ 2 *
          √(pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot) ∧
      pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot ^ 2 *
          √(pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot) <
        672076673044 / 10 ^ 26 := by
  obtain ⟨h1, h2⟩ := hulseTaylor_sqrtVelocitySq_bounds
  set s := √(pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot)
  rw [hulseTaylor_velocitySq_eq]
  constructor <;> nlinarith

theorem hulseTaylor_sqrtDisc_bounds :
    (198325219628232 / 10 ^ 14 : ℝ) <
        √(1 + 4 * pkMassFunctionK hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot
          hulseTaylorGamma) ∧
      √(1 + 4 * pkMassFunctionK hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot
          hulseTaylorGamma) < 198325219628233 / 10 ^ 14 := by
  rw [hulseTaylor_massFunctionK_eq]
  obtain ⟨hp1, hp2⟩ := pi_bounds_d20
  constructor
  · rw [Real.lt_sqrt (by norm_num)]; linarith
  · rw [Real.sqrt_lt' (by norm_num)]; linarith

/-- `X (1 − X) ≈ 0.24993`, close to its maximum `1/4` because the two neutron
    stars have nearly equal masses (`X ≈ 0.4916`). -/
theorem hulseTaylor_fractionProduct_bounds :
    (249929877767658 / 10 ^ 15 : ℝ) <
        pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma *
          (1 - pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot
            hulseTaylorGamma) ∧
      pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma *
          (1 - pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot
            hulseTaylorGamma) < 249929877767659 / 10 ^ 15 := by
  obtain ⟨hq1, hq2⟩ := hulseTaylor_sqrtDisc_bounds
  unfold pkCompanionFraction
  set q := √(1 + 4 * pkMassFunctionK hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot
    hulseTaylorGamma)
  have a1 : 0 < (q - 198325219628232 / 10 ^ 14) * (4 - q - 198325219628232 / 10 ^ 14) :=
    mul_pos (by linarith) (by linarith)
  have a2 : 0 < (198325219628233 / 10 ^ 14 - q) * (4 - 198325219628233 / 10 ^ 14 - q) :=
    mul_pos (by linarith) (by linarith)
  constructor <;> nlinarith

/-! ## The predicted decay -/

theorem hulseTaylorPbdotGR_eq :
    hulseTaylorPbdotGR =
      -(192 * π / 5) * petersMathewsEnhancement hulseTaylorEcc *
        (pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma *
          (1 - pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot
            hulseTaylorGamma)) *
        (pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot ^ 2 *
          √(pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot)) :=
  petersMathewsPbdot_pk hulseTaylorTsun_pos hulseTaylorPb_pos hulseTaylorEcc_sq_lt_one
    hulseTaylorOmegaDot_pos

/-- **The GR orbital decay of PSR B1913+16, computed.** The cited
    Peters–Mathews formula, at the masses derived from WH2016's measured
    `⟨ω̇⟩` and `γ`, gives `Ṗ_b^GR ∈ (−2.4026303, −2.4026301) × 10⁻¹²`. The
    paper prints `−2.40263(5) × 10⁻¹²`. Central values only; the formula and
    the inputs are cited (module docstring). -/
theorem hulseTaylorPbdotGR_mem :
    hulseTaylorPbdotGR ∈ Set.Ioo (-(24026303 / 10 ^ 19) : ℝ) (-(24026301 / 10 ^ 19)) := by
  rw [hulseTaylorPbdotGR_eq]
  obtain ⟨hp1, hp2⟩ := pi_bounds_d20
  obtain ⟨hf1, hf2⟩ := hulseTaylor_enhancement_bounds
  obtain ⟨hP1, hP2⟩ := hulseTaylor_fractionProduct_bounds
  obtain ⟨hW1, hW2⟩ := hulseTaylor_velocityFactor_bounds
  set f := petersMathewsEnhancement hulseTaylorEcc
  set P := pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot
    hulseTaylorGamma * (1 - pkCompanionFraction hulseTaylorPb hulseTaylorEcc
      hulseTaylorOmegaDot hulseTaylorGamma)
  set W := pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot ^ 2 *
    √(pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot)
  have lo := mul4_lt_mul4 hp1 hf1 hP1 hW1 (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)
  have hi := mul4_lt_mul4 hp2 hf2 hP2 hW2 (by linarith) (by linarith) (by linarith)
    (by linarith)
  rw [show -(192 * π / 5) * f * P * W = -(192 / 5) * (π * f * P * W) by ring]
  constructor
  · nlinarith
  · nlinarith

/-- The computed value lies within the paper's printed `± 0.00005 × 10⁻¹²` of
    `−2.40263 × 10⁻¹²`, and rounds to it at six significant figures. -/
theorem hulseTaylorPbdotGR_within_printed :
    |hulseTaylorPbdotGR - (-(240263 / 10 ^ 17))| < 5 / 10 ^ 17 ∧
      hulseTaylorPbdotGR ∈ Set.Ico (-(2402635 / 10 ^ 18) : ℝ) (-(2402625 / 10 ^ 18)) := by
  obtain ⟨h1, h2⟩ := hulseTaylorPbdotGR_mem
  refine ⟨?_, ⟨?_, ?_⟩⟩
  · rw [abs_sub_lt_iff]; constructor <;> linarith
  · linarith
  · linarith

/-- **`T_⊙` is not load-bearing for the decay.** For every positive solar
    time constant `τ`, the Peters–Mathews rate at the `τ`-derived masses equals
    `hulseTaylorPbdotGR`. (The masses themselves scale as `1/τ`.) -/
theorem hulseTaylorPbdotGR_Tsun_independent {τ : ℝ} (hτ : 0 < τ) :
    petersMathewsPbdot τ hulseTaylorPb hulseTaylorEcc
        (pkPulsarMass τ hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma)
        (pkCompanionMass τ hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma) =
      hulseTaylorPbdotGR := by
  rw [petersMathewsPbdot_pk hτ hulseTaylorPb_pos hulseTaylorEcc_sq_lt_one
    hulseTaylorOmegaDot_pos, hulseTaylorPbdotGR_eq]

/-! ## The derived masses -/

theorem hulseTaylor_totalMass_bounds :
    (282836031030156 / 10 ^ 14 : ℝ) <
        pkTotalMass hulseTaylorTsun hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot ∧
      pkTotalMass hulseTaylorTsun hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot <
        28283603103016 / 10 ^ 13 := by
  obtain ⟨hs1, hs2⟩ := hulseTaylor_sqrtVelocitySq_bounds
  obtain ⟨hp1, hp2⟩ := pi_bounds_d20
  unfold pkTotalMass
  set s := √(pkVelocitySq hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot)
  rw [hulseTaylor_velocitySq_eq]
  unfold hulseTaylorPb hulseTaylorPbDays hulseTaylorTsun
  constructor
  · rw [lt_div_iff₀ (by positivity)]; linarith
  · rw [div_lt_iff₀ (by positivity)]; linarith

theorem hulseTaylor_companionFraction_bounds :
    (49162609814116 / 10 ^ 14 : ℝ) <
        pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma ∧
      pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma <
        491626098141165 / 10 ^ 15 := by
  obtain ⟨hq1, hq2⟩ := hulseTaylor_sqrtDisc_bounds
  unfold pkCompanionFraction
  constructor <;> linarith

/-- Companion mass `m₂ ∈ (1.3904957, 1.3904958) M_⊙`. -/
theorem hulseTaylorCompanionMass_mem :
    hulseTaylorCompanionMass ∈ Set.Ioo (13904957 / 10 ^ 7 : ℝ) (13904958 / 10 ^ 7) := by
  obtain ⟨hM1, hM2⟩ := hulseTaylor_totalMass_bounds
  obtain ⟨hX1, hX2⟩ := hulseTaylor_companionFraction_bounds
  unfold hulseTaylorCompanionMass pkCompanionMass
  have lo := mul_lt_mul'' hX1 hM1 (by norm_num) (by norm_num)
  have hi := mul_lt_mul'' hX2 hM2 (by linarith) (by linarith)
  constructor <;> linarith

/-- Pulsar mass `m₁ ∈ (1.4378645, 1.4378647) M_⊙`. -/
theorem hulseTaylorPulsarMass_mem :
    hulseTaylorPulsarMass ∈ Set.Ioo (14378645 / 10 ^ 7 : ℝ) (14378647 / 10 ^ 7) := by
  obtain ⟨hM1, hM2⟩ := hulseTaylor_totalMass_bounds
  obtain ⟨hX1, hX2⟩ := hulseTaylor_companionFraction_bounds
  unfold hulseTaylorPulsarMass pkPulsarMass
  have h1 : 1 - (491626098141165 / 10 ^ 15 : ℝ) < 1 - pkCompanionFraction hulseTaylorPb
      hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma := by linarith
  have h2 : 1 - pkCompanionFraction hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot
      hulseTaylorGamma < 1 - (49162609814116 / 10 ^ 14 : ℝ) := by linarith
  have lo := mul_lt_mul'' h1 hM1 (by norm_num) (by norm_num)
  have hi := mul_lt_mul'' h2 hM2 (by linarith) (by linarith)
  constructor <;> linarith

/-- The derived masses round to WH2016's printed `1.438` and `1.390` at three
    decimals. -/
theorem hulseTaylorMasses_round_to_printed :
    hulseTaylorPulsarMass ∈ Set.Ico (14375 / 10 ^ 4 : ℝ) (14385 / 10 ^ 4) ∧
      hulseTaylorCompanionMass ∈ Set.Ico (13895 / 10 ^ 4 : ℝ) (13905 / 10 ^ 4) := by
  obtain ⟨h1, h2⟩ := hulseTaylorPulsarMass_mem
  obtain ⟨h3, h4⟩ := hulseTaylorCompanionMass_mem
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> linarith

/-- The derived masses reproduce the measured `⟨ω̇⟩` and `γ` exactly. -/
theorem hulseTaylorMasses_solve_postKeplerian :
    periastronAdvanceGR hulseTaylorTsun hulseTaylorPb hulseTaylorEcc hulseTaylorPulsarMass
        hulseTaylorCompanionMass = hulseTaylorOmegaDot ∧
      einsteinDelayGR hulseTaylorTsun hulseTaylorPb hulseTaylorEcc hulseTaylorPulsarMass
        hulseTaylorCompanionMass = hulseTaylorGamma :=
  pkMasses_solve_postKeplerian hulseTaylorTsun_pos hulseTaylorPb_pos hulseTaylorEcc_pos
    hulseTaylorEcc_sq_lt_one hulseTaylorOmegaDot_pos hulseTaylorGamma_pos.le

/-- **Any masses consistent with the measured `⟨ω̇⟩` and `γ`, with a positive
    companion mass, give the same predicted decay** (and, physically, positive
    total mass: `m₁ + m₂ > 0` follows from Eq. 16 only under Mathlib's `rpow`
    convention for negative bases; see `pkMasses_unique`). Combined with
    `hulseTaylorPbdotGR_mem`, every such GR solution of Eqs. 16–17 for
    PSR B1913+16 predicts `Ṗ_b ∈ (−2.4026303, −2.4026301) × 10⁻¹²`. Read with
    real cube roots, the solution `m₁ ≈ −7.047`, `m₂ ≈ 4.219` (`M ≈ −2.828`)
    also satisfies Eqs. 16–17, and the Peters–Mathews formula gives about
    `−3.6 × 10⁻¹¹` there (a floating-point check, not a theorem here). -/
theorem hulseTaylorPbdot_of_postKeplerian {m1 m2 : ℝ} (hm2 : 0 < m2)
    (h16 : periastronAdvanceGR hulseTaylorTsun hulseTaylorPb hulseTaylorEcc m1 m2 =
      hulseTaylorOmegaDot)
    (h17 : einsteinDelayGR hulseTaylorTsun hulseTaylorPb hulseTaylorEcc m1 m2 =
      hulseTaylorGamma) :
    petersMathewsPbdot hulseTaylorTsun hulseTaylorPb hulseTaylorEcc m1 m2 =
      hulseTaylorPbdotGR := by
  obtain ⟨e1, e2⟩ := pkMasses_unique hulseTaylorTsun_pos hulseTaylorPb_pos hulseTaylorEcc_pos
    hulseTaylorEcc_sq_lt_one hulseTaylorOmegaDot_pos hm2 h16 h17
  rw [e1, e2]
  rfl

/-- The mirror root on the PSR B1913+16 data: a solution of Eqs. 16–17 with a
    negative "companion mass" exists, so the positivity in
    `hulseTaylorPbdot_of_postKeplerian` does work. -/
theorem hulseTaylor_mirror_solution_exists :
    ∃ m1 m2 : ℝ, m2 < 0 ∧
      periastronAdvanceGR hulseTaylorTsun hulseTaylorPb hulseTaylorEcc m1 m2 =
        hulseTaylorOmegaDot ∧
      einsteinDelayGR hulseTaylorTsun hulseTaylorPb hulseTaylorEcc m1 m2 = hulseTaylorGamma := by
  obtain ⟨h16, h17, hneg⟩ := pkMasses_mirror_solve hulseTaylorTsun_pos hulseTaylorPb_pos
    hulseTaylorEcc_pos hulseTaylorEcc_sq_lt_one hulseTaylorOmegaDot_pos
    hulseTaylorGamma_pos.le
  exact ⟨_, _, hneg, h16, h17⟩

/-! ## The observed-to-predicted ratio -/

/-- Observed orbital-period derivative `Ṗ_b^obs = −2.423(1) × 10⁻¹²`
    (WH2016 Table 2). -/
def hulseTaylorPbdotObs : ℝ := -(2423 / 10 ^ 15)

/-- Galactic-acceleration correction `Ṗ_b^gal = −(0.025 ± 0.004) × 10⁻¹²`
    (WH2016 §4.1). Quoted; it depends on a Galactic model and the pulsar
    distance, which are not modelled here. -/
def hulseTaylorPbdotGal : ℝ := -(25 / 10 ^ 15)

/-- Intrinsic decay `Ṗ_b^intr = Ṗ_b^obs − Ṗ_b^gal` (WH2016 Eq. 15). -/
def hulseTaylorPbdotIntr : ℝ := hulseTaylorPbdotObs - hulseTaylorPbdotGal

/-- The printed `Ṗ_b^intr = −(2.398 ± 0.004) × 10⁻¹²` (WH2016 §4.1) follows
    from Eq. 15 on the printed components. -/
theorem hulseTaylorPbdotIntr_eq : hulseTaylorPbdotIntr = -(2398 / 10 ^ 15) := by
  unfold hulseTaylorPbdotIntr hulseTaylorPbdotObs hulseTaylorPbdotGal; norm_num

theorem hulseTaylor_derived_ratio_mem :
    hulseTaylorPbdotIntr / hulseTaylorPbdotGR ∈
      Set.Ioo (99807 / 10 ^ 5 : ℝ) (99808 / 10 ^ 5) := by
  obtain ⟨hG1, hG2⟩ := hulseTaylorPbdotGR_mem
  have hG : hulseTaylorPbdotGR < 0 := by linarith
  rw [hulseTaylorPbdotIntr_eq, Set.mem_Ioo, lt_div_iff_of_neg hG, div_lt_iff_of_neg hG]
  constructor <;> linarith

/-- **The stored Hulse–Taylor ratio against the computed prediction.** The
    printed intrinsic decay `−2.398 × 10⁻¹²` divided by the derived
    `hulseTaylorPbdotGR` (≈ `0.99807`) lies within one stored uncertainty of
    the stored central value: `|ratio − 0.9983| < 0.0016`, i.e. inside
    `hulse_taylor_ratio.interval`. The stored ratio is not edited.

    **Scope.** The numerator is quoted, including the Galactic correction. The
    derived ratio is not the stored `0.9983`: see
    `hulse_taylor_ratio_central_needs_rounding_edge`. -/
theorem hulse_taylor_ratio_matches_derived_pbdot :
    |hulseTaylorPbdotIntr / hulseTaylorPbdotGR - (hulse_taylor_ratio.value : ℝ)| <
        (hulse_taylor_ratio.uncertainty : ℝ) ∧
      hulseTaylorPbdotIntr / hulseTaylorPbdotGR ∈ hulse_taylor_ratio.interval := by
  obtain ⟨h1, h2⟩ := hulseTaylor_derived_ratio_mem
  have hval : (hulse_taylor_ratio.value : ℝ) = 9983 / 10000 := hulse_taylor_ratio_value
  have hunc : (hulse_taylor_ratio.uncertainty : ℝ) = 16 / 10000 := by
    simp [hulse_taylor_ratio]
  refine ⟨?_, ?_⟩
  · rw [hval, hunc, abs_sub_lt_iff]
    constructor <;> linarith
  · simp only [Measurement.interval, Set.mem_Icc]
    rw [hval, hunc]
    constructor <;> linarith

/-- **What "inside the stored interval" does not say.** GR predicts the ratio
    `1`. The derived ratio lies between `1.2` and `1.21` stored uncertainties
    below it: `1.2 σ < 1 − ratio < 1.21 σ` with `σ = 0.0016`. So the derived
    ratio is consistent with the stored measurement
    (`hulse_taylor_ratio_matches_derived_pbdot`), but GR's `1` is not within
    one stored uncertainty of it; it is within two. This matches
    PrecisionGRTest, where `gr_prediction_not_mem_hulse_taylor_1sigma` and
    `hulse_taylor_gr_deviation_eq` put `1` at `17/16 σ` above the stored
    `0.9983`. The stored `σ` is the paper's uncertainty on its own ratio; it
    is used here as the yardstick for the derived ratio, and no uncertainty is
    propagated. -/
theorem hulse_taylor_derived_ratio_gr_offset :
    12 / 10 * (hulse_taylor_ratio.uncertainty : ℝ) <
        1 - hulseTaylorPbdotIntr / hulseTaylorPbdotGR ∧
      1 - hulseTaylorPbdotIntr / hulseTaylorPbdotGR <
        121 / 100 * (hulse_taylor_ratio.uncertainty : ℝ) := by
  obtain ⟨h1, h2⟩ := hulseTaylor_derived_ratio_mem
  have hunc : (hulse_taylor_ratio.uncertainty : ℝ) = 16 / 10000 := by
    simp [hulse_taylor_ratio]
  rw [hunc]
  constructor <;> linarith

/-- **Why the computed ratio is `0.99807`, not the stored `0.9983`.** Any
    intrinsic decay `p` whose ratio to the computed prediction is at least
    `0.99825`, the smallest value that rounds to `0.9983`, satisfies
    `p < −2.3984 × 10⁻¹²`. The printed `−2.398` covers the window
    `[−2.3985, −2.3975) × 10⁻¹²`, so the stored ratio requires the unrounded
    intrinsic decay to lie in its top tenth. This is arithmetic on printed
    numbers; it does not say which unrounded value the authors used. -/
theorem hulse_taylor_ratio_central_needs_rounding_edge {p : ℝ}
    (hp : 99825 / 10 ^ 5 ≤ p / hulseTaylorPbdotGR) : p < -(23984 / 10 ^ 16) := by
  obtain ⟨hG1, hG2⟩ := hulseTaylorPbdotGR_mem
  have hG : hulseTaylorPbdotGR < 0 := by linarith
  rw [le_div_iff_of_neg hG] at hp
  linarith

/-- The stored central `0.9983` is reachable inside the rounding window of the
    printed intrinsic decay: `p = −2.39849 × 10⁻¹²` rounds to `−2.398` and has
    ratio in `[0.99825, 0.99835)`. -/
theorem hulse_taylor_ratio_central_reachable_within_rounding :
    ∃ p ∈ Set.Ioo (-(23985 / 10 ^ 16) : ℝ) (-(23975 / 10 ^ 16)),
      p / hulseTaylorPbdotGR ∈ Set.Ico (99825 / 10 ^ 5 : ℝ) (99835 / 10 ^ 5) := by
  obtain ⟨hG1, hG2⟩ := hulseTaylorPbdotGR_mem
  have hG : hulseTaylorPbdotGR < 0 := by linarith
  refine ⟨-(239849 / 10 ^ 17), ⟨by norm_num, by norm_num⟩, ?_⟩
  rw [Set.mem_Ico, le_div_iff_of_neg hG, div_lt_iff_of_neg hG]
  constructor <;> linarith

/-! ## Negative control: the printed rounded masses -/

/-- The cited formula at the **printed rounded masses** `1.438, 1.390` gives
    `Ṗ_b ∈ (−2.4022, −2.4020) × 10⁻¹²`. -/
theorem hulseTaylor_printedMasses_pbdot_mem :
    petersMathewsPbdot hulseTaylorTsun hulseTaylorPb hulseTaylorEcc (1438 / 1000)
        (1390 / 1000) ∈ Set.Ioo (-(24022 / 10 ^ 16) : ℝ) (-(24020 / 10 ^ 16)) := by
  have hm1 : (1438 / 1000 : ℝ) = (1 - 1390 / 2828) * (2828 / 1000) := by norm_num
  have hm2 : (1390 / 1000 : ℝ) = (1390 / 2828) * (2828 / 1000) := by norm_num
  rw [hm1, hm2, petersMathewsPbdot_massFraction hulseTaylorTsun_pos hulseTaylorPb_pos
    (by norm_num)]
  have hy : hulseTaylorTsun * (2 * π / hulseTaylorPb) * (2828 / 1000) =
      π * (3482322099529 / 3488372448314400000000) := by
    unfold hulseTaylorTsun hulseTaylorPb hulseTaylorPbDays
    field_simp
    ring
  rw [hy]
  obtain ⟨hp1, hp2⟩ := pi_bounds_d20
  obtain ⟨hf1, hf2⟩ := hulseTaylor_enhancement_bounds
  set f := petersMathewsEnhancement hulseTaylorEcc
  have hY1 : (671933 / 10 ^ 20 : ℝ) <
      (π * (3482322099529 / 3488372448314400000000)) ^ (5 / 3 : ℝ) := by
    apply rpow_five_thirds_gt (by positivity)
    have h5 : ((314159265358979323846 / 10 ^ 20) *
        (3482322099529 / 3488372448314400000000)) ^ 5 <
          (π * (3482322099529 / 3488372448314400000000 : ℝ)) ^ 5 :=
      pow_lt_pow_left₀ (by nlinarith) (by positivity) (by norm_num)
    have h6 : (671933 / 10 ^ 20 : ℝ) ^ 3 <
        ((314159265358979323846 / 10 ^ 20) * (3482322099529 / 3488372448314400000000)) ^ 5 := by
      norm_num
    linarith
  have hY2 : (π * (3482322099529 / 3488372448314400000000)) ^ (5 / 3 : ℝ) <
      (671935 / 10 ^ 20 : ℝ) := by
    apply rpow_five_thirds_lt (by positivity) (by norm_num)
    have h5 : (π * (3482322099529 / 3488372448314400000000 : ℝ)) ^ 5 <
        ((314159265358979323847 / 10 ^ 20) * (3482322099529 / 3488372448314400000000)) ^ 5 :=
      pow_lt_pow_left₀ (by nlinarith) (by positivity) (by norm_num)
    have h6 : ((314159265358979323847 / 10 ^ 20) *
        (3482322099529 / 3488372448314400000000)) ^ 5 < (671935 / 10 ^ 20 : ℝ) ^ 3 := by
      norm_num
    linarith
  set Y := (π * (3482322099529 / 3488372448314400000000 : ℝ)) ^ (5 / 3 : ℝ)
  have hP : (1390 / 2828 : ℝ) * (1 - 1390 / 2828) = 499705 / 1999396 := by norm_num
  rw [hP]
  have hPl : (2499279782494 / 10 ^ 13 : ℝ) < 499705 / 1999396 := by norm_num
  have hPh : (499705 / 1999396 : ℝ) < 2499279782495 / 10 ^ 13 := by norm_num
  have lo := mul4_lt_mul4 hp1 hf1 hPl hY1 (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)
  have hi := mul4_lt_mul4 hp2 hf2 hPh hY2 (by linarith) (by linarith) (by norm_num)
    (by linarith)
  rw [show -(192 * π / 5) * f * (499705 / 1999396) * Y =
    -(192 / 5) * (π * f * (499705 / 1999396) * Y) by ring]
  constructor <;> nlinarith

/-- **Negative control (proved).** Quoting the printed masses instead of
    deriving them does not reproduce the paper: the result lies above
    `−2.40258 × 10⁻¹²`, the upper end of the printed interval
    `(−2.40263 ± 0.00005) × 10⁻¹²`. The masses are rounded to `10⁻³`, and the
    decay inherits a `≈ 2 × 10⁻⁴` relative shift from that rounding. -/
theorem hulseTaylor_printedMasses_miss_printed_pbdotGR :
    -(240258 / 10 ^ 17 : ℝ) <
      petersMathewsPbdot hulseTaylorTsun hulseTaylorPb hulseTaylorEcc (1438 / 1000)
        (1390 / 1000) := by
  obtain ⟨h1, h2⟩ := hulseTaylor_printedMasses_pbdot_mem
  linarith

/-! ## Cross-check of `T_⊙` against the in-house solar constant -/

/-- WH2016's `T_⊙ = 4.925490947 µs` agrees with `sunGravParam_m3_s2 / c³`
    (ClassicalAndPTATest; `≈ 4.9254909483 µs`) to `2 × 10⁻¹⁵ s`, about
    `3 × 10⁻¹⁰` relative. The provenance caveat on `sunGravParam_m3_s2` stated
    in ClassicalAndPTATest is unchanged. -/
theorem hulseTaylorTsun_matches_sunGravParam :
    |hulseTaylorTsun - (sunGravParam_m3_s2 : ℝ) / (speedOfLight_m_s : ℝ) ^ 3| <
      2 / 10 ^ 15 := by
  unfold hulseTaylorTsun
  simp only [sunGravParam_m3_s2, speedOfLight_m_s]
  rw [abs_sub_lt_iff]
  push_cast
  constructor <;> norm_num

/-! ## Instances and checks -/

/-- Circular orbit: no enhancement. -/
example : petersMathewsEnhancement 0 = 1 := petersMathewsEnhancement_zero

/-- The orbit shrinks: the predicted period derivative is negative. -/
example : hulseTaylorPbdotGR < 0 := by
  obtain ⟨_, h⟩ := hulseTaylorPbdotGR_mem
  linarith

/-- The general inversion on a toy binary (`T_⊙ = P_b = 1`, `e = 1/2`,
    `⟨ω̇⟩ = γ = 1`): the closed-form masses reproduce both inputs. -/
example :
    periastronAdvanceGR 1 1 (1 / 2) (pkPulsarMass 1 1 (1 / 2) 1 1)
        (pkCompanionMass 1 1 (1 / 2) 1 1) = 1 ∧
      einsteinDelayGR 1 1 (1 / 2) (pkPulsarMass 1 1 (1 / 2) 1 1)
        (pkCompanionMass 1 1 (1 / 2) 1 1) = 1 :=
  pkMasses_solve_postKeplerian (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num)

/-- `T_⊙`-independence instantiated at the in-house value
    `sunGravParam_m3_s2 / c³`. -/
example :
    petersMathewsPbdot ((sunGravParam_m3_s2 : ℝ) / (speedOfLight_m_s : ℝ) ^ 3)
        hulseTaylorPb hulseTaylorEcc
        (pkPulsarMass ((sunGravParam_m3_s2 : ℝ) / (speedOfLight_m_s : ℝ) ^ 3)
          hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma)
        (pkCompanionMass ((sunGravParam_m3_s2 : ℝ) / (speedOfLight_m_s : ℝ) ^ 3)
          hulseTaylorPb hulseTaylorEcc hulseTaylorOmegaDot hulseTaylorGamma) =
      hulseTaylorPbdotGR :=
  hulseTaylorPbdotGR_Tsun_independent
    (by simp only [sunGravParam_m3_s2, speedOfLight_m_s]; positivity)

#check petersMathewsEnhancement
#check petersMathewsPbdot
#check periastronAdvanceGR
#check einsteinDelayGR
#check hulseTaylorPbdotGR
#check hulseTaylorPbdotGR_mem
#check hulseTaylorPbdotGR_within_printed
#check hulseTaylorPbdotGR_Tsun_independent
#check pkMasses_solve_postKeplerian
#check pkMasses_unique
#check pkMasses_mirror_solve
#check hulseTaylor_mirror_solution_exists
#check hulseTaylorPbdot_of_postKeplerian
#check hulseTaylorMasses_round_to_printed
#check hulse_taylor_ratio_matches_derived_pbdot
#check hulse_taylor_derived_ratio_gr_offset
#check hulse_taylor_ratio_central_needs_rounding_edge
#check hulseTaylor_printedMasses_miss_printed_pbdotGR
#check hulseTaylorTsun_matches_sunGravParam

/-! ## Kernel-purity guards -/

assert_pure_kernel petersMathewsPbdot_massFraction
assert_pure_kernel periastronAdvanceGR_massFraction
assert_pure_kernel einsteinDelayGR_massFraction
assert_pure_kernel pkMasses_solve_postKeplerian
assert_pure_kernel periastronAdvanceGR_totalMass_pos
assert_pure_kernel pkMasses_unique
assert_pure_kernel pkMasses_mirror_solve
assert_pure_kernel hulseTaylor_mirror_solution_exists
assert_pure_kernel petersMathewsPbdot_pk
assert_pure_kernel petersMathewsEnhancement_zero
assert_pure_kernel hulseTaylor_enhancement_bounds
assert_pure_kernel hulseTaylorPbdotGR_mem
assert_pure_kernel hulseTaylorPbdotGR_within_printed
assert_pure_kernel hulseTaylorPbdotGR_Tsun_independent
assert_pure_kernel hulseTaylorPulsarMass_mem
assert_pure_kernel hulseTaylorCompanionMass_mem
assert_pure_kernel hulseTaylorMasses_round_to_printed
assert_pure_kernel hulseTaylorMasses_solve_postKeplerian
assert_pure_kernel hulseTaylorPbdot_of_postKeplerian
assert_pure_kernel hulse_taylor_ratio_matches_derived_pbdot
assert_pure_kernel hulse_taylor_derived_ratio_gr_offset
assert_pure_kernel hulse_taylor_ratio_central_needs_rounding_edge
assert_pure_kernel hulse_taylor_ratio_central_reachable_within_rounding
assert_pure_kernel hulseTaylor_printedMasses_pbdot_mem
assert_pure_kernel hulseTaylor_printedMasses_miss_printed_pbdotGR
assert_pure_kernel hulseTaylorTsun_matches_sunGravParam

end PhysProof
