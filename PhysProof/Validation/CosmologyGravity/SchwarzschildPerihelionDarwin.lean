import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.Calculus.Deriv.Inverse
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.Topology.Order.MonotoneContinuity
import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest
import PhysProof.Util.AssertPureKernel

/-!
# Mercury's `6πM/p` as the first-order term of the exact Schwarzschild orbit integral

`ClassicalAndPTATest.mercuryGRPrecession_arcsec_per_century` evaluates the
textbook perihelion advance `Δϖ = 6πGM/(c² a (1 − e²))` per orbit on Mercury's
elements and gets `42.9807″` per Julian century. Its section note says the
per-orbit formula is "Cited, NOT derived in Lean". This file derives that
formula as the first-order term of the exact advance of a Schwarzschild
test-particle orbit, with an explicit second-order remainder, and evaluates the
remainder on the same Mercury elements.

Units are `G = c = 1`, so `M` is the gravitational radius `GM/c²` (a length)
and `u = 1/r`.

## The mechanism

The cited first integrals of a timelike Schwarzschild geodesic (energy `E`,
angular momentum `L`, normalisation of the four-velocity) give the orbit
equation in first-integral form

    (du/dφ)² = F(u) := (E² − (1 − 2Mu)(1 + L²u²)) / L²,

a cubic in `u` (`orbitRHS`). For a bound orbit with turning points
`u₁ = (1 − e)/p` and `u₂ = (1 + e)/p`, the coefficients force the third root
`u₃ = 1/(2M) − 2/p`, `L² = Mp²/(p − (3 + e²)M)` and
`E² = ((p − 2M)² − 4e²M²)/(p(p − (3 + e²)M))` (`orbitRHS_darwin_factor`).
Darwin's substitution `u = (1 + e cos χ)/p` then turns the orbit equation into
`dφ/dχ = (1 − y(χ))^(−1/2)` with `y(χ) = 2M(3 + e cos χ)/p`, so the azimuth
swept from one perihelion to the next is `∫₀^{2π} (1 − y)^(−1/2) dχ`. On
`0 ≤ y ≤ 1/2`,

    1 + y/2 ≤ (1 − y)^(−1/2) ≤ 1 + y/2 + y²,

and `∫₀^{2π} cos χ dχ = 0` removes the eccentricity from the linear term, so the
advance is `6πM/p` plus at most `2π((6 + 2e)M/p)²`.

## What is proved (pure kernel, no `sorry`)

* `orbitRHS_darwin_factor`, `darwinL2_pos`, `darwinE2_pos`, `darwinE2_lt_one`:
  the cubic factorisation, and `L² > 0`, `0 < E² < 1` (a bound orbit) whenever
  `M > 0`, `0 ≤ e < 1` and `p > (6 + 2e)M`.
* `darwin_identity` (the item's first target): `u′(χ)² = F(u(χ)) · φ′(χ)²`
  along Darwin's curve, for every `χ`.
* `hasDerivAt_darwinU_eq_W_mul_rate`, `hasDerivAt_darwinW`, `darwinW_sq`: the
  Binet system in the `χ` parametrisation. With `w(χ)` the slope `du/dφ`,
  `u′(χ) = w φ′(χ)` and `w′(χ) = (M/L² + 3Mu² − u) φ′(χ)`, and `w² = F(u)`.
  The second-order equation removes the turning-point ambiguity of the squared
  first integral, whose constant solutions at a root are spurious.
* `darwinOrbit_binet_equation`, `darwinOrbit_first_integral`: with
  `φ(χ) = ∫₀^χ φ′` inverted (`darwinChi`, a continuous inverse, since `φ` is a
  strictly increasing surjection of `ℝ`), the orbit `u(φ)` (`darwinOrbit`)
  satisfies `u″ + u = M/L² + 3Mu²` and `u′² = F(u)` at every azimuth `φ`.
* `darwinOrbit_add_period`, `darwinOrbit_eq_perihelion_iff`: `u(φ)` has
  azimuthal period `2π + Δφ`, and for `0 < e` its maximum `(1 + e)/p` (the
  perihelion) is attained exactly at `φ ∈ (2π + Δφ)ℤ`. So `darwinAdvance` is the
  perihelion advance per radial period, not just a name.
* `darwinAdvance_bounds` (the item's second target): for `0 ≤ e ≤ 1`, `M ≥ 0`
  and `p ≥ (12 + 4e)M`,
  `6πM/p ≤ Δφ ≤ 6πM/p + 2π((6 + 2e)M/p)²`.
* `darwinAdvance_second_order`: on the same window,
  `Δφ − 6πM/p − (3/2)π(18 + e²)(M/p)² ∈ [0, 2π((6 + 2e)M/p)³]`, from
  `1 + y/2 + 3y²/8 ≤ (1 − y)^(−1/2) ≤ 1 + y/2 + 3y²/8 + y³`.
* `darwinAdvance_div_tendsto`: `Δφ / (M/p) → 6π` as `M → 0⁺` at fixed `p`, `e`.
  The first-order coefficient is `6π`, and no other constant is.
* `mercuryDarwin_mem_window` (the item's third target): on the in-file Mercury
  elements of `ClassicalAndPTATest` (`GM_⊙`, `c`, `a`, `e`, `T`), the exact
  advance converted to arcseconds per Julian century lies in
  `[mercuryGRPrecession, mercuryGRPrecession · (1 + 10⁻⁶)]`, and
  `mercuryDarwin_in_node_band` places it in the `MercuryPerihelionTest` band
  `[42.5, 43.5]`.
* `mercuryDarwin_exceeds_first_order`: the exact value is strictly above
  `mercuryGRPrecession · (1 + 10⁻⁷)`, so the first-order formula is not exact
  at that precision. The second-order term is `≈ 1.2 × 10⁻⁷` relative, about
  `5 × 10⁻⁶″` per century.

## What is cited, not derived

* The Schwarzschild metric and the geodesic first integrals that give
  `(du/dφ)² = F(u)`. There is no Lorentzian-manifold layer here. `orbitRHS` is
  a definition, and the theorems are about its solutions.
* The identification of the Schwarzschild-coordinate `p` with the ephemeris
  `a(1 − e²)`. Here `a` is defined as the mean of the two turning radii in
  Schwarzschild coordinates, which gives `p = a(1 − e²)` exactly
  (`darwin_semi_major_axis`). Equating that `a` with the published osculating
  element (a different coordinate system, barycentric, fitted) is cited. A
  coordinate shift of order `M` in `r` changes `p` by about `M/p ≈ 3 × 10⁻⁸`
  relative, which is inside the `10⁻⁶` window but is not a theorem here.
* The per-century conversion: `648000/π` arcseconds per radian times
  `36525/T` orbits per Julian century with Mercury's sidereal period `T`, the
  same conversion `mercuryGRPrecession_arcsec_per_century` uses.

## Scope limits

* A test particle in the exterior Schwarzschild field. Mercury's own mass
  (`≈ 1.7 × 10⁻⁷ M_⊙`), the solar quadrupole, Lense–Thirring and the planetary
  perturbations (`≈ 532″` per century) are not modelled. The result says what
  the Schwarzschild integral gives on these elements. It is not a fit to
  Mercury's observed motion.
* The Park et al. comparison in `ClassicalAndPTATest` is unchanged: the
  second-order shift is about `180` times smaller than the `0.0009″` band, and
  this file does not restate that comparison.

## References

* C. G. Darwin, "The gravity field of a particle", Proc. R. Soc. Lond. A 249,
  180–194 (1959), doi:10.1098/rspa.1959.0015.
* S. Chandrasekhar, The Mathematical Theory of Black Holes (Oxford, 1983), §19
  (bound timelike orbits, `p > 6 + 2e`).
* C. W. Misner, K. S. Thorne, J. A. Wheeler, Gravitation (1973), §25.6 and
  §40.5.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

noncomputable section

namespace PhysProof

namespace SchwarzschildDarwin

open Real Filter Topology

/-! ## The orbit equation and Darwin's parametrisation -/

/-- The right-hand side of the Schwarzschild orbit equation in first-integral
    form, `(du/dφ)² = (E² − (1 − 2Mu)(1 + L²u²))/L²` with `u = 1/r`, written in
    `E2 = E²`, `L2 = L²` (`G = c = 1`). Cited physics: this is what the geodesic
    first integrals give; nothing here derives it from the metric. -/
def orbitRHS (M E2 L2 u : ℝ) : ℝ := (E2 - (1 - 2 * M * u) * (1 + L2 * u ^ 2)) / L2

/-- The Binet force term `M/L² + 3Mu²`: half the `u`-derivative of `orbitRHS`
    plus `u`. The second-order orbit equation reads `u″ + u = binetRHS`. -/
def binetRHS (M L2 u : ℝ) : ℝ := M / L2 + 3 * M * u ^ 2

/-- The squared angular momentum of the bound orbit with semi-latus rectum `p`
    and eccentricity `e`: `L² = Mp²/(p − (3 + e²)M)`. -/
def darwinL2 (M p e : ℝ) : ℝ := M * p ^ 2 / (p - (3 + e ^ 2) * M)

/-- The squared energy of the bound orbit with semi-latus rectum `p` and
    eccentricity `e`: `E² = ((p − 2M)² − 4e²M²)/(p(p − (3 + e²)M))`. -/
def darwinE2 (M p e : ℝ) : ℝ :=
  ((p - 2 * M) ^ 2 - 4 * e ^ 2 * M ^ 2) / (p * (p - (3 + e ^ 2) * M))

/-- Darwin's parametrisation of the inverse radius, `u(χ) = (1 + e cos χ)/p`. -/
def darwinU (p e χ : ℝ) : ℝ := (1 + e * cos χ) / p

/-- The small parameter of the azimuth integrand, `y(χ) = 2M(3 + e cos χ)/p`. -/
def darwinY (M p e χ : ℝ) : ℝ := 2 * M * (3 + e * cos χ) / p

/-- Darwin's azimuth rate `dφ/dχ = (1 − y(χ))^(−1/2)`. -/
def darwinRate (M p e χ : ℝ) : ℝ := 1 / √(1 - darwinY M p e χ)

/-- The orbit slope `du/dφ` along Darwin's curve,
    `w(χ) = −(e sin χ/p) · √(1 − y(χ))`. -/
def darwinW (M p e χ : ℝ) : ℝ := -(e * sin χ / p) * √(1 - darwinY M p e χ)

/-- The azimuth swept from the perihelion `χ = 0`: `φ(χ) = ∫₀^χ dφ/dχ`. -/
def darwinAzimuth (M p e χ : ℝ) : ℝ := ∫ s in (0 : ℝ)..χ, darwinRate M p e s

/-- The perihelion advance per radial period, `Δφ = φ(2π) − 2π`
    (`darwinOrbit_eq_perihelion_iff` shows the perihelia sit at `(2π + Δφ)ℤ`). -/
def darwinAdvance (M p e : ℝ) : ℝ := darwinAzimuth M p e (2 * π) - 2 * π

/-! ## The cubic and the bound-orbit constants -/

/-- **Cubic factorisation.** With Darwin's `E²` and `L²`, the orbit cubic has
    the roots `u₁ = (1 − e)/p`, `u₂ = (1 + e)/p` and `u₃ = 1/(2M) − 2/p`. -/
theorem orbitRHS_darwin_factor (M p e u : ℝ) (hM : M ≠ 0) (hp : p ≠ 0)
    (hq : p - (3 + e ^ 2) * M ≠ 0) :
    orbitRHS M (darwinE2 M p e) (darwinL2 M p e) u =
      2 * M * (u - (1 - e) / p) * (u - (1 + e) / p) * (u - (1 / (2 * M) - 2 / p)) := by
  unfold orbitRHS darwinE2 darwinL2
  generalize hQ : p - (3 + e ^ 2) * M = q at hq ⊢
  field_simp
  subst hQ
  ring

/-- The turning points: `F` vanishes at the aphelion `(1 − e)/p` and the
    perihelion `(1 + e)/p`. -/
theorem orbitRHS_darwin_turning_points (M p e : ℝ) (hM : M ≠ 0) (hp : p ≠ 0)
    (hq : p - (3 + e ^ 2) * M ≠ 0) :
    orbitRHS M (darwinE2 M p e) (darwinL2 M p e) ((1 - e) / p) = 0 ∧
      orbitRHS M (darwinE2 M p e) (darwinL2 M p e) ((1 + e) / p) = 0 := by
  rw [orbitRHS_darwin_factor M p e _ hM hp hq, orbitRHS_darwin_factor M p e _ hM hp hq]
  constructor <;> ring

/-- `p − (3 + e²)M > 0` on the bound-orbit window `p > (6 + 2e)M`, `0 ≤ e ≤ 1`. -/
theorem darwin_q_pos {M p e : ℝ} (hM : 0 < M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) : 0 < p - (3 + e ^ 2) * M := by
  nlinarith [mul_le_mul_of_nonneg_right (by nlinarith : e ^ 2 ≤ 3 + 2 * e) hM.le]

/-- `L² > 0` on the bound-orbit window. -/
theorem darwinL2_pos {M p e : ℝ} (hM : 0 < M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) : 0 < darwinL2 M p e := by
  have hq := darwin_q_pos hM he0 he1 hp
  have hp0 : 0 < p := by nlinarith
  unfold darwinL2
  positivity

/-- `E² > 0` on the bound-orbit window. -/
theorem darwinE2_pos {M p e : ℝ} (hM : 0 < M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) : 0 < darwinE2 M p e := by
  have hq := darwin_q_pos hM he0 he1 hp
  have hp0 : 0 < p := by nlinarith
  unfold darwinE2
  apply div_pos _ (mul_pos hp0 hq)
  have h1 : 0 < p - 2 * M - 2 * e * M := by nlinarith
  have h2 : 0 < p - 2 * M + 2 * e * M := by nlinarith
  nlinarith [mul_pos h1 h2]

/-- `E² < 1`: the orbit is bound. This uses `e < 1`. -/
theorem darwinE2_lt_one {M p e : ℝ} (hM : 0 < M) (he0 : 0 ≤ e) (he1 : e < 1)
    (hp : (6 + 2 * e) * M < p) : darwinE2 M p e < 1 := by
  have hq := darwin_q_pos hM he0 he1.le hp
  have hp0 : 0 < p := by nlinarith
  unfold darwinE2
  rw [div_lt_one (mul_pos hp0 hq)]
  have h1 : 0 < 1 - e ^ 2 := by nlinarith
  have h2 : 0 < p - 4 * M := by nlinarith
  nlinarith [mul_pos h1 h2]

/-- The semi-major axis as the mean of the two turning radii `p/(1 + e)` and
    `p/(1 − e)` (Schwarzschild coordinates) is `p/(1 − e²)`, i.e.
    `p = a(1 − e²)` exactly. Identifying this `a` with an ephemeris element is
    cited, not derived. -/
theorem darwin_semi_major_axis (p e : ℝ) (he0 : 0 ≤ e) (he1 : e < 1) :
    (p / (1 + e) + p / (1 - e)) / 2 = p / (1 - e ^ 2) := by
  have h1 : (1 + e) ≠ 0 := by linarith
  have h2 : (1 - e) ≠ 0 := by linarith
  have h3 : (1 - e ^ 2) ≠ 0 := by nlinarith
  field_simp
  ring

/-! ## Darwin's identity -/

/-- **Darwin's identity** (the item's first target). Along `u(χ) = (1 + e cos χ)/p`
    with `φ′(χ) = (1 − y(χ))^(−1/2)`, `u′(χ)² = F(u(χ)) · φ′(χ)²` at every `χ`
    where `y(χ) < 1`; the explicit `u′(χ) = −e sin χ/p` is
    `hasDerivAt_darwinU`. -/
theorem darwin_identity (M p e χ : ℝ) (hM : M ≠ 0) (hp : p ≠ 0)
    (hq : p - (3 + e ^ 2) * M ≠ 0) (hy : darwinY M p e χ < 1) :
    (-(e * sin χ) / p) ^ 2 =
      orbitRHS M (darwinE2 M p e) (darwinL2 M p e) (darwinU p e χ) *
        darwinRate M p e χ ^ 2 := by
  have h1 : 0 < 1 - darwinY M p e χ := by linarith
  have hr : darwinRate M p e χ ^ 2 = 1 / (1 - darwinY M p e χ) := by
    unfold darwinRate
    rw [div_pow, Real.sq_sqrt h1.le, one_pow]
  rw [hr, orbitRHS_darwin_factor M p e _ hM hp hq]
  have hne : 1 - darwinY M p e χ ≠ 0 := h1.ne'
  unfold darwinY at hne ⊢
  unfold darwinU
  have hs : sin χ ^ 2 = 1 - cos χ ^ 2 := by rw [← sin_sq_add_cos_sq χ]; ring
  have hne' : p - 2 * M * (3 + e * cos χ) ≠ 0 := by
    intro h; apply hne; field_simp; linarith
  field_simp
  rw [hs]
  ring

/-! ## The Binet system along Darwin's curve -/

theorem hasDerivAt_darwinU (p e χ : ℝ) :
    HasDerivAt (darwinU p e) (-(e * sin χ) / p) χ := by
  have := (((hasDerivAt_cos χ).const_mul e).const_add 1).div_const p
  exact this.congr_deriv (by ring)

theorem hasDerivAt_darwinY (M p e χ : ℝ) :
    HasDerivAt (darwinY M p e) (-(2 * M * e * sin χ) / p) χ := by
  have := ((((hasDerivAt_cos χ).const_mul e).const_add 3).const_mul (2 * M)).div_const p
  exact this.congr_deriv (by ring)

/-- Chain rule along Darwin's curve: `u′(χ) = (du/dφ) · φ′(χ)`. -/
theorem hasDerivAt_darwinU_eq_W_mul_rate {M p e χ : ℝ} (hy : darwinY M p e χ < 1) :
    HasDerivAt (darwinU p e) (darwinW M p e χ * darwinRate M p e χ) χ := by
  have hs : √(1 - darwinY M p e χ) ≠ 0 := (Real.sqrt_pos.2 (by linarith)).ne'
  convert hasDerivAt_darwinU p e χ using 1
  unfold darwinW darwinRate
  field_simp

/-- The algebraic hinge of the Binet equation along Darwin's curve:
    `M/L² + 3Mu² − u = −(e cos χ/p)(1 − y) − Me² sin²χ/p²`. -/
theorem binet_darwin_algebra {M p e χ : ℝ} (hM : M ≠ 0) (hp : p ≠ 0)
    (hq : p - (3 + e ^ 2) * M ≠ 0) :
    binetRHS M (darwinL2 M p e) (darwinU p e χ) - darwinU p e χ =
      -(e * cos χ / p) * (1 - darwinY M p e χ) - M * e ^ 2 * sin χ ^ 2 / p ^ 2 := by
  have hs : sin χ ^ 2 = 1 - cos χ ^ 2 := by rw [← sin_sq_add_cos_sq χ]; ring
  rw [hs]
  unfold binetRHS darwinL2 darwinU darwinY
  generalize hQ : p - (3 + e ^ 2) * M = q at hq ⊢
  field_simp
  subst hQ
  ring

/-- **Binet's second-order equation along Darwin's curve.** The slope
    `w = du/dφ` satisfies `w′(χ) = (M/L² + 3Mu² − u) · φ′(χ)`, i.e.
    `d²u/dφ² = M/L² + 3Mu² − u`. -/
theorem hasDerivAt_darwinW {M p e χ : ℝ} (hM : M ≠ 0) (hp : p ≠ 0)
    (hq : p - (3 + e ^ 2) * M ≠ 0) (hy : darwinY M p e χ < 1) :
    HasDerivAt (darwinW M p e)
      ((binetRHS M (darwinL2 M p e) (darwinU p e χ) - darwinU p e χ) *
        darwinRate M p e χ) χ := by
  have h1 : 0 < 1 - darwinY M p e χ := by linarith
  have hsq := ((hasDerivAt_darwinY M p e χ).const_sub 1).sqrt h1.ne'
  have hsin := ((hasDerivAt_sin χ).const_mul e).div_const p
  have hprod := hsin.neg.mul hsq
  have hs : √(1 - darwinY M p e χ) ≠ 0 := (Real.sqrt_pos.2 h1).ne'
  have hs2 : √(1 - darwinY M p e χ) ^ 2 = 1 - darwinY M p e χ := Real.sq_sqrt h1.le
  show HasDerivAt (fun x => -(e * sin x / p) * √(1 - darwinY M p e x)) _ χ
  refine hprod.congr_deriv ?_
  simp only [Pi.neg_apply]
  rw [binet_darwin_algebra hM hp hq]
  unfold darwinRate
  generalize hS : √(1 - darwinY M p e χ) = S at hs hs2 ⊢
  rw [← hs2]
  field_simp
  ring

/-- The first integral along Darwin's curve: `w(χ)² = F(u(χ))`. -/
theorem darwinW_sq {M p e χ : ℝ} (hM : M ≠ 0) (hp : p ≠ 0)
    (hq : p - (3 + e ^ 2) * M ≠ 0) (hy : darwinY M p e χ < 1) :
    darwinW M p e χ ^ 2 = orbitRHS M (darwinE2 M p e) (darwinL2 M p e) (darwinU p e χ) := by
  have h1 : 0 < 1 - darwinY M p e χ := by linarith
  have hs2 : √(1 - darwinY M p e χ) ^ 2 = 1 - darwinY M p e χ := Real.sq_sqrt h1.le
  rw [orbitRHS_darwin_factor M p e _ hM hp hq]
  unfold darwinW
  rw [mul_pow, hs2]
  have hs : sin χ ^ 2 = 1 - cos χ ^ 2 := by rw [← sin_sq_add_cos_sq χ]; ring
  unfold darwinU darwinY
  field_simp
  rw [hs]
  ring

/-! ## The azimuth `φ(χ)` -/

theorem darwinY_nonneg {M p e : ℝ} (hM : 0 ≤ M) (hp : 0 < p) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (χ : ℝ) : 0 ≤ darwinY M p e χ := by
  unfold darwinY
  have : 0 ≤ 3 + e * cos χ := by nlinarith [neg_one_le_cos χ, cos_le_one χ]
  positivity

theorem darwinY_le {M p e : ℝ} (hM : 0 ≤ M) (hp : 0 < p) (he0 : 0 ≤ e)
    (χ : ℝ) : darwinY M p e χ ≤ (6 + 2 * e) * M / p := by
  unfold darwinY
  rw [div_le_div_iff_of_pos_right hp]
  nlinarith [cos_le_one χ, mul_le_mul_of_nonneg_left (cos_le_one χ) he0]

/-- On the bound-orbit window `p > (6 + 2e)M` the integrand is finite everywhere. -/
theorem darwinY_lt_one {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e)
    (hp : (6 + 2 * e) * M < p) (χ : ℝ) : darwinY M p e χ < 1 := by
  have hp0 : 0 < p := by nlinarith
  exact lt_of_le_of_lt (darwinY_le hM hp0 he0 χ) ((div_lt_one hp0).2 hp)

theorem continuous_darwinY (M p e : ℝ) : Continuous (darwinY M p e) := by
  unfold darwinY; fun_prop

theorem continuous_darwinRate {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) :
    Continuous (darwinRate M p e) := by
  unfold darwinRate
  refine Continuous.div continuous_const ?_ ?_
  · exact (continuous_const.sub (continuous_darwinY M p e)).sqrt
  · intro χ; exact (Real.sqrt_pos.2 (by linarith [h χ])).ne'

theorem darwinRate_pos {M p e χ : ℝ} (hy : darwinY M p e χ < 1) : 0 < darwinRate M p e χ := by
  unfold darwinRate
  exact one_div_pos.2 (Real.sqrt_pos.2 (by linarith))

theorem one_le_darwinRate {M p e χ : ℝ} (hy0 : 0 ≤ darwinY M p e χ) (hy : darwinY M p e χ < 1) :
    1 ≤ darwinRate M p e χ := by
  unfold darwinRate
  have hs : 0 < √(1 - darwinY M p e χ) := Real.sqrt_pos.2 (by linarith)
  have hs1 : √(1 - darwinY M p e χ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
  rw [le_div_iff₀ hs, one_mul]
  exact hs1

theorem hasDerivAt_darwinAzimuth {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) (χ : ℝ) :
    HasDerivAt (darwinAzimuth M p e) (darwinRate M p e χ) χ :=
  ((continuous_darwinRate h).integral_hasStrictDerivAt 0 χ).hasDerivAt

theorem continuous_darwinAzimuth {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) :
    Continuous (darwinAzimuth M p e) :=
  continuous_iff_continuousAt.2 fun χ => (hasDerivAt_darwinAzimuth h χ).continuousAt

theorem darwinAzimuth_zero (M p e : ℝ) : darwinAzimuth M p e 0 = 0 := by
  simp [darwinAzimuth]

theorem darwinAzimuth_strictMono {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) :
    StrictMono (darwinAzimuth M p e) :=
  strictMono_of_hasDerivAt_pos (hasDerivAt_darwinAzimuth h) (fun χ => darwinRate_pos (h χ))

theorem darwinRate_periodic (M p e : ℝ) : Function.Periodic (darwinRate M p e) (2 * π) := by
  intro χ
  unfold darwinRate darwinY
  rw [cos_add_two_pi]

/-- The azimuth swept in one radial period does not depend on the start:
    `φ(χ + 2π) = φ(χ) + φ(2π)`. -/
theorem darwinAzimuth_add_two_pi {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) (χ : ℝ) :
    darwinAzimuth M p e (χ + 2 * π) = darwinAzimuth M p e χ + darwinAzimuth M p e (2 * π) := by
  unfold darwinAzimuth
  have := (darwinRate_periodic M p e).intervalIntegral_add_eq_add 0 χ
    (fun a b => (continuous_darwinRate h).intervalIntegrable a b)
  rw [this, zero_add]

/-- `φ(2πn) = n φ(2π)` for every integer `n`. -/
theorem darwinAzimuth_int_mul {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) (n : ℤ) :
    darwinAzimuth M p e (n * (2 * π)) = n * darwinAzimuth M p e (2 * π) := by
  unfold darwinAzimuth
  have := (darwinRate_periodic M p e).intervalIntegral_add_zsmul_eq n 0
    (fun a b => (continuous_darwinRate h).intervalIntegrable a b)
  simpa [zsmul_eq_mul] using this

end SchwarzschildDarwin

end PhysProof
