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
per-orbit formula is "Cited, NOT derived in Lean". Starting from the cited
Schwarzschild orbit equation, this file derives that formula as the
first-order term of the exact advance of a test-particle orbit, with an
explicit remainder, and evaluates the remainder on the same Mercury elements.

Units are `G = c = 1`, so `M` is the gravitational radius `GM/c²` (a length)
and `u = 1/r`.

## The mechanism

The cited first integrals of a timelike Schwarzschild geodesic (energy `E`,
angular momentum `L`, normalisation of the four-velocity) give the orbit
equation in first-integral form

    (du/dφ)² = F(u) := (E² − (1 − 2Mu)(1 + L²u²)) / L²,

a cubic in `u` (`orbitRHS`). Asking for turning points `u₁ = (1 − e)/p` and
`u₂ = (1 + e)/p` and matching coefficients gives the third root
`u₃ = 1/(2M) − 2/p`, `L² = Mp²/(p − (3 + e²)M)` and
`E² = ((p − 2M)² − 4e²M²)/(p(p − (3 + e²)M))`; `orbitRHS_darwin_factor`
checks the factorisation with these values (the matching itself is the
motivation, not a theorem here).
Darwin's substitution `u = (1 + e cos χ)/p` then turns the orbit equation into
`dφ/dχ = (1 − y(χ))^(−1/2)` with `y(χ) = 2M(3 + e cos χ)/p`, so the azimuth
swept from one perihelion to the next is `∫₀^{2π} (1 − y)^(−1/2) dχ`. On
`0 ≤ y ≤ 1/2`,

    1 + y/2 ≤ (1 − y)^(−1/2) ≤ 1 + y/2 + y²,

and `∫₀^{2π} cos χ dχ = 0` removes the eccentricity from the linear term, so the
advance is `6πM/p` plus at most `2π((6 + 2e)M/p)²`.

## What is proved (pure kernel, every proof complete)

Call `M > 0`, `0 ≤ e ≤ 1`, `p > (6 + 2e)M` the orbit window. For `e < 1` the
condition `p > (6 + 2e)M` is the cited one separating bound orbits with two
turning points from plunging ones (Chandrasekhar, Chapter 3). The window
includes the parabolic edge `e = 1`, which is not a bound orbit: there
`E² = 1` (`darwinE2_eq_one_of_parabolic`) and Darwin's curve reaches `u = 0`
(`r = ∞`) at `χ = π` (`darwinU_parabolic_pi`). The theorems below hold at
`e = 1` as statements about the solution of Binet's equation, but the reading
of `darwinOrbit` as a periodic orbit with perihelia, and of `Δφ` as an advance
per radial period, is physical only for `e < 1`.

* `orbitRHS_darwin_factor`, `darwinL2_pos`, `darwinE2_pos`, `darwinE2_lt_one`:
  the cubic factorisation, `L² > 0` and `E² > 0` on the orbit window, and
  `E² < 1` (a bound orbit) when also `e < 1`.
* `darwin_identity` (the item's first target): `u′(χ)² = F(u(χ)) · φ′(χ)²`
  along Darwin's curve at every `χ` with `y(χ) < 1`, which is every `χ` on the
  orbit window (`darwinY_lt_one`).
* `hasDerivAt_darwinU_eq_W_mul_rate`, `hasDerivAt_darwinW`, `darwinW_sq`: the
  Binet system in the `χ` parametrisation. With `w(χ)` the slope `du/dφ`,
  `u′(χ) = w φ′(χ)`, `w′(χ) = (M/L² + 3Mu² − u) φ′(χ)` and `w² = F(u)`.
* `darwinOrbit_binet_equation`, `darwinOrbit_first_integral`: on the orbit
  window `φ(χ) = ∫₀^χ φ′` is a strictly increasing surjection of `ℝ` with a
  continuous inverse (`darwinChi`), and the orbit `u(φ)` (`darwinOrbit`)
  satisfies `u″ + u = M/L² + 3Mu²` and `u′² = F(u)` at every azimuth `φ`.
  `constant_perihelion_spurious` shows why the second-order form is the one to
  check: the constant `u ≡ (1 + e)/p` solves `u′² = F(u)` but, for `0 < e`, not
  Binet's equation.
* `darwinOrbit_add_period`, `darwinOrbit_eq_perihelion_iff`: on the orbit
  window `u(φ + 2π + Δφ) = u(φ)`, and for `0 < e` the maximum `(1 + e)/p` (the
  perihelion) is attained exactly at `φ ∈ (2π + Δφ)ℤ`. So `darwinAdvance` is
  the perihelion advance per radial period of this solution (for `e < 1`, see
  above), not just a name. That it is the advance of every orbit with these
  turning points uses uniqueness for Binet's initial-value problem, which is
  cited (see below).
  `darwinOrbit_two_pi_not_perihelion`: for `M > 0`, `0 < e ≤ 1` and
  `p ≥ (12 + 4e)M`, `u(2π) < (1 + e)/p`; after one full turn the orbit is not
  back at perihelion. At `M = 0` it fails: `u(2π) = (1 + e)/p` (an `example`
  below, from `darwinAdvance_zero_mass` and `darwinOrbit_eq_perihelion_iff`).
* `darwinAdvance_bounds` (the item's second target): for `M ≥ 0`, `p > 0`,
  `0 ≤ e ≤ 1` and `p ≥ (12 + 4e)M` (so `y ≤ 1/2`),
  `6πM/p ≤ Δφ ≤ 6πM/p + 2π((6 + 2e)M/p)²`. The lower bound is strict when
  `M > 0` (`first_order_lt_darwinAdvance`).
* `darwinAdvance_second_order`: on the same window,
  `Δφ − 6πM/p − (3/2)π(18 + e²)(M/p)² ∈ [0, 2π((6 + 2e)M/p)³]`, from
  `1 + y/2 + 3y²/8 ≤ (1 − y)^(−1/2) ≤ 1 + y/2 + 3y²/8 + y³`.
* `darwinAdvance_div_tendsto`: `Δφ / (M/p) → 6π` as `M → 0⁺` at fixed `p > 0`
  and `0 ≤ e ≤ 1`. The first-order coefficient is `6π`, and no other constant
  is.
* `mercuryDarwin_mem_window` (the item's third target): on the in-file Mercury
  elements of `ClassicalAndPTATest` (`GM_⊙`, `c`, `a`, `e`, `T`), with
  `M = GM_⊙/c²` and `p = a(1 − e²)`, the exact advance converted to arcseconds
  per Julian century lies in
  `[mercuryGRPrecession, mercuryGRPrecession · (1 + 10⁻⁶)]`, and
  `mercuryDarwin_in_node_band` places it in the `MercuryPerihelionTest` band
  `[42.5, 43.5]`. `mercuryDarwin_first_order_eq` shows the first-order term
  is exactly `mercuryGRPrecession_arcsec_per_century`.
* `mercuryDarwin_second_order_window`, `mercuryDarwin_second_order_arcsec`: the
  value is `mercuryGRPrecession · (1 + δ)` with
  `δ ∈ [1.2009, 1.2010] × 10⁻⁷`, i.e. between `5.16` and `5.17`
  micro-arcseconds per century above the first-order `42.9807″`.

## Controls (each a theorem; failing mutants are logged in the receipt)

* `darwinAdvance_zero_mass`: `M = 0` gives `Δφ = 0`; the advance is not built
  into the definitions.
* `kepler_ellipse_not_schwarzschild_orbit`: for `e ≠ 0` and `p ≠ 0` the closed
  ellipse `u(φ) = (1 + e cos φ)/p` (perihelion at `φ = 0`) does not satisfy
  `u′(φ)² = F(u(φ))` at every `φ`, for any `M`, `E²` and `L²`. For `M ≠ 0`
  the obstruction is the `u³` term of `F` (`2Me³/p³` as the `cos³ φ`
  coefficient), which a quadratic in `cos φ` cannot match; the proof
  compares the two sides at `cos φ = 1, −1, 0, 1/2`.
  `circle_satisfies_first_integral` shows `e ≠ 0` does work: the circle
  `e = 0` satisfies the first integral for suitable `E²`, `L²`.
  `kepler_rate_fails_darwin_identity` is the narrower check that motivated
  it: with Darwin's own `E²`, `L²` (so `p > (3 + e²)M`) and rate `φ′ = 1`,
  Darwin's identity fails at `χ = π/2` whenever `M > 0` and `e ≠ 0`.
* `inv_sqrt_upper_bound_fails_outside_window`: at `y = 9/10` the upper bound
  `1 + y/2 + y²` is false, so the window hypothesis does work.
* `mercuryDarwin_exceeds_first_order`: the exact Mercury value is strictly
  above `mercuryGRPrecession · (1 + 10⁻⁷)`, so the mutant claim that the
  first-order formula is exact to `10⁻⁷` is false.

## What is cited, not derived

* The Schwarzschild metric and the geodesic first integrals that give
  `(du/dφ)² = F(u)`. There is no Lorentzian-manifold layer here. `orbitRHS` is
  a definition, and the theorems are about its solutions.
* That a physical orbit obeys the second-order Binet equation
  `u″ + u = M/L² + 3Mu²` (it follows from the geodesic equation), and that
  Binet's initial-value problem has a unique solution for given `M` and `L²`
  (Picard–Lindelöf; the right-hand side is a polynomial in `u`). Together
  they make any orbit with the same `M`, with `L² = darwinL2 M p e` (the
  value Darwin's construction assigns to the turning points `(1 ± e)/p`) and
  with `u(0) = (1 + e)/p`, `u′(0) = 0` equal to `darwinOrbit`, which is what
  lets `Δφ` be read as the advance of the orbit with these turning points
  rather than of this one solution. The initial data alone do not fix the
  orbit, because they leave `L²` free: for `p > 3(1 + e)M` the circular
  orbit `u ≡ u₀ = (1 + e)/p`, with its own `L² = M/(u₀ − 3Mu₀²)`, has the
  same `u(0)` and `u′(0)` and, for `0 < e`, is not `darwinOrbit`. Neither
  step is proved here.
* The identification of the Schwarzschild-coordinate `p` with the ephemeris
  `a(1 − e²)`. Here `a` is defined as the mean of the two turning radii in
  Schwarzschild coordinates, which gives `p = a(1 − e²)` exactly
  (`darwin_semi_major_axis`). Equating that `a` with the published osculating
  element (other coordinates, barycentric, fitted) is cited. Coordinate
  choices move `r` by amounts of order `M`, which moves `p` and the
  first-order term by a relative amount of order `M/p ≈ 3 × 10⁻⁸` (an
  estimate, not a theorem here).
* The per-century conversion: `648000/π` arcseconds per radian times
  `36525/T` orbits per Julian century with Mercury's sidereal period `T`, the
  same conversion `mercuryGRPrecession_arcsec_per_century` uses. The advance
  per radial period strictly belongs with the anomalistic period, which for
  Mercury differs from the sidereal one by a relative amount of order `10⁻⁶`
  when the full observed precession is counted (an estimate, not a theorem
  here). The theorems are exact for the stated conversion.

## Scope limits

* A test particle in the exterior Schwarzschild field. Mercury's own mass
  (`≈ 1.7 × 10⁻⁷ M_⊙`), the solar quadrupole, Lense–Thirring and the planetary
  perturbations (`≈ 532″` per century) are not modelled. The result says what
  the Schwarzschild integral gives on these elements. It is not a fit to
  Mercury's observed motion.
* The second-order term (`≈ 1.2 × 10⁻⁷` relative) is of the same order as the
  coordinate and period-convention ambiguities above. It is a statement about
  the Schwarzschild integral at `p = a(1 − e²)`, not a separately observable
  correction to Mercury's perihelion rate.
* The Park et al. comparison in `ClassicalAndPTATest` is not restated here. The
  second-order shift is more than `170` times smaller than its `0.0009″` band.

## References

* C. G. Darwin, "The gravity field of a particle", Proc. R. Soc. Lond. A 249
  (1257), 180–194 (1959), doi:10.1098/rspa.1959.0015 (bibliographic record
  checked against Crossref in session 1062; the paper itself was not fetched).
* S. Chandrasekhar, The Mathematical Theory of Black Holes (Oxford, 1983),
  Chapter 3, time-like geodesics of the Schwarzschild space-time (bound orbits
  for `p > 6 + 2e`). Not fetched in session 1062.
* C. W. Misner, K. S. Thorne, J. A. Wheeler, Gravitation (1973), Chapter 25
  (Schwarzschild orbits) and Chapter 40 (perihelion shift). Not fetched in
  session 1062.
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

/-- The squared angular momentum of the orbit with semi-latus rectum `p`
    and eccentricity `e`: `L² = Mp²/(p − (3 + e²)M)`. -/
def darwinL2 (M p e : ℝ) : ℝ := M * p ^ 2 / (p - (3 + e ^ 2) * M)

/-- The squared energy of the orbit with semi-latus rectum `p` and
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
    (`darwinOrbit_eq_perihelion_iff` shows the perihelia sit at `(2π + Δφ)ℤ`).
    The periodic reading is physical for `e < 1`; at `e = 1` the curve reaches
    `u = 0` at `χ = π` (`darwinU_parabolic_pi`). -/
def darwinAdvance (M p e : ℝ) : ℝ := darwinAzimuth M p e (2 * π) - 2 * π

/-! ## The cubic and the orbit constants -/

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

/-- `p − (3 + e²)M > 0` on the orbit window `p > (6 + 2e)M`, `0 ≤ e ≤ 1`. -/
theorem darwin_q_pos {M p e : ℝ} (hM : 0 < M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) : 0 < p - (3 + e ^ 2) * M := by
  nlinarith [mul_le_mul_of_nonneg_right (by nlinarith : e ^ 2 ≤ 3 + 2 * e) hM.le]

/-- `L² > 0` on the orbit window. -/
theorem darwinL2_pos {M p e : ℝ} (hM : 0 < M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) : 0 < darwinL2 M p e := by
  have hq := darwin_q_pos hM he0 he1 hp
  have hp0 : 0 < p := by nlinarith
  unfold darwinL2
  positivity

/-- `E² > 0` on the orbit window. -/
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

/-- **The parabolic edge is not bound.** At `e = 1`, Darwin's `E²` is exactly
    `1`: `((p − 2M)² − 4M²)/(p(p − 4M)) = 1`. So the orbit window's edge
    `e = 1` is the marginally bound (parabolic) orbit. -/
theorem darwinE2_eq_one_of_parabolic {M p : ℝ} (hp : p ≠ 0) (hq : p - 4 * M ≠ 0) :
    darwinE2 M p 1 = 1 := by
  unfold darwinE2
  rw [div_eq_one_iff_eq (mul_ne_zero hp (by convert hq using 1; ring))]
  ring

/-- At `e = 1` Darwin's curve reaches `u = 0` (`r = ∞`) at `χ = π`. -/
theorem darwinU_parabolic_pi (p : ℝ) : darwinU p 1 π = 0 := by
  simp [darwinU]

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

/-- `u′(χ) = −e sin χ / p`. -/
theorem hasDerivAt_darwinU (p e χ : ℝ) :
    HasDerivAt (darwinU p e) (-(e * sin χ) / p) χ := by
  have := (((hasDerivAt_cos χ).const_mul e).const_add 1).div_const p
  exact this.congr_deriv (by ring)

/-- `y′(χ) = −2Me sin χ / p`. -/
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

/-- `y(χ) ≥ 0` for `M ≥ 0`, `p > 0`, `0 ≤ e ≤ 1`. -/
theorem darwinY_nonneg {M p e : ℝ} (hM : 0 ≤ M) (hp : 0 < p) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (χ : ℝ) : 0 ≤ darwinY M p e χ := by
  unfold darwinY
  have : 0 ≤ 3 + e * cos χ := by nlinarith [neg_one_le_cos χ, cos_le_one χ]
  positivity

/-- `y(χ) ≤ (6 + 2e)M/p` for `M ≥ 0`, `p > 0`, `e ≥ 0`. -/
theorem darwinY_le {M p e : ℝ} (hM : 0 ≤ M) (hp : 0 < p) (he0 : 0 ≤ e)
    (χ : ℝ) : darwinY M p e χ ≤ (6 + 2 * e) * M / p := by
  unfold darwinY
  rw [div_le_div_iff_of_pos_right hp]
  nlinarith [cos_le_one χ, mul_le_mul_of_nonneg_left (cos_le_one χ) he0]

/-- On the orbit window `p > (6 + 2e)M` the integrand is finite everywhere. -/
theorem darwinY_lt_one {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e)
    (hp : (6 + 2 * e) * M < p) (χ : ℝ) : darwinY M p e χ < 1 := by
  have hp0 : 0 < p := by nlinarith
  exact lt_of_le_of_lt (darwinY_le hM hp0 he0 χ) ((div_lt_one hp0).2 hp)

/-- `y` is continuous. -/
theorem continuous_darwinY (M p e : ℝ) : Continuous (darwinY M p e) := by
  unfold darwinY; fun_prop

/-- The azimuth rate is continuous where `y < 1` everywhere. -/
theorem continuous_darwinRate {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) :
    Continuous (darwinRate M p e) := by
  unfold darwinRate
  refine Continuous.div continuous_const ?_ ?_
  · exact (continuous_const.sub (continuous_darwinY M p e)).sqrt
  · intro χ; exact (Real.sqrt_pos.2 (by linarith [h χ])).ne'

/-- The azimuth rate is positive where `y < 1`. -/
theorem darwinRate_pos {M p e χ : ℝ} (hy : darwinY M p e χ < 1) : 0 < darwinRate M p e χ := by
  unfold darwinRate
  exact one_div_pos.2 (Real.sqrt_pos.2 (by linarith))

/-- The azimuth rate is at least `1` where `0 ≤ y < 1`. -/
theorem one_le_darwinRate {M p e χ : ℝ} (hy0 : 0 ≤ darwinY M p e χ) (hy : darwinY M p e χ < 1) :
    1 ≤ darwinRate M p e χ := by
  unfold darwinRate
  have hs : 0 < √(1 - darwinY M p e χ) := Real.sqrt_pos.2 (by linarith)
  have hs1 : √(1 - darwinY M p e χ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
  rw [le_div_iff₀ hs, one_mul]
  exact hs1

/-- `φ′(χ) = (1 − y(χ))^(−1/2)` (fundamental theorem of calculus). -/
theorem hasDerivAt_darwinAzimuth {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) (χ : ℝ) :
    HasDerivAt (darwinAzimuth M p e) (darwinRate M p e χ) χ :=
  ((continuous_darwinRate h).integral_hasStrictDerivAt 0 χ).hasDerivAt

/-- `φ` is continuous. -/
theorem continuous_darwinAzimuth {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) :
    Continuous (darwinAzimuth M p e) :=
  continuous_iff_continuousAt.2 fun χ => (hasDerivAt_darwinAzimuth h χ).continuousAt

/-- `φ(0) = 0`: azimuth is measured from the perihelion. -/
theorem darwinAzimuth_zero (M p e : ℝ) : darwinAzimuth M p e 0 = 0 := by
  simp [darwinAzimuth]

/-- `φ` is strictly increasing where `y < 1` everywhere. -/
theorem darwinAzimuth_strictMono {M p e : ℝ} (h : ∀ χ, darwinY M p e χ < 1) :
    StrictMono (darwinAzimuth M p e) :=
  strictMono_of_hasDerivAt_pos (hasDerivAt_darwinAzimuth h) (fun χ => darwinRate_pos (h χ))

/-- The azimuth rate has period `2π` in `χ`. -/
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


/-! ## The orbit as a function of the azimuth -/

/-- For `χ ≥ 0`, `φ(χ) ≥ χ`; for `χ ≤ 0`, `φ(χ) ≤ χ` (the rate is at least 1). -/
theorem darwinAzimuth_sub_self_monotone {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) :
    Monotone (fun χ => darwinAzimuth M p e χ - χ) := by
  have hp0 : 0 < p := by nlinarith
  have h := darwinY_lt_one hM he0 hp
  apply monotone_of_hasDerivAt_nonneg (f' := fun χ => darwinRate M p e χ - 1)
  · intro χ
    exact (hasDerivAt_darwinAzimuth h χ).sub (hasDerivAt_id χ)
  · intro χ
    have := one_le_darwinRate (darwinY_nonneg hM hp0 he0 he1 χ) (h χ)
    show 0 ≤ darwinRate M p e χ - 1
    linarith

/-- On the orbit window `φ` maps `ℝ` onto `ℝ` (it is continuous, `φ(χ) ≥ χ`
    for `χ ≥ 0` and `φ(χ) ≤ χ` for `χ ≤ 0`). -/
theorem darwinAzimuth_surjective {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) :
    Function.Surjective (darwinAzimuth M p e) := by
  have h := darwinY_lt_one hM he0 hp
  have hmono := darwinAzimuth_sub_self_monotone hM he0 he1 hp
  have hge : ∀ χ, 0 ≤ χ → χ ≤ darwinAzimuth M p e χ := fun χ hχ => by
    have := hmono hχ
    simp only [darwinAzimuth_zero, sub_zero] at this
    linarith
  have hle : ∀ χ, χ ≤ 0 → darwinAzimuth M p e χ ≤ χ := fun χ hχ => by
    have := hmono hχ
    simp only [darwinAzimuth_zero, sub_zero] at this
    linarith
  refine (continuous_darwinAzimuth h).surjective ?_ ?_
  · exact tendsto_atTop_mono' atTop (eventually_ge_atTop 0 |>.mono hge) tendsto_id
  · exact tendsto_atBot_mono' atBot (eventually_le_atBot 0 |>.mono hle) tendsto_id

/-- The inverse of the azimuth map: the Darwin angle `χ` at azimuth `φ`. -/
def darwinChi (M p e : ℝ) : ℝ → ℝ := Function.invFun (darwinAzimuth M p e)

/-- The orbit as a function of the azimuth, `u(φ) = u(χ(φ))`. -/
def darwinOrbit (M p e φ : ℝ) : ℝ := darwinU p e (darwinChi M p e φ)

/-- The orbit slope as a function of the azimuth. -/
def darwinOrbitSlope (M p e φ : ℝ) : ℝ := darwinW M p e (darwinChi M p e φ)

/-- `φ(χ(φ)) = φ`. -/
theorem darwinAzimuth_darwinChi {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) (φ : ℝ) :
    darwinAzimuth M p e (darwinChi M p e φ) = φ :=
  Function.invFun_eq (darwinAzimuth_surjective hM he0 he1 hp φ)

/-- `χ(φ(χ)) = χ`. -/
theorem darwinChi_darwinAzimuth {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e)
    (hp : (6 + 2 * e) * M < p) (χ : ℝ) :
    darwinChi M p e (darwinAzimuth M p e χ) = χ :=
  Function.leftInverse_invFun (darwinAzimuth_strictMono (darwinY_lt_one hM he0 hp)).injective χ

/-- `χ(φ)` is strictly increasing. -/
theorem darwinChi_strictMono {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) : StrictMono (darwinChi M p e) := by
  intro a b hab
  have hmono := darwinAzimuth_strictMono (darwinY_lt_one hM he0 hp)
  by_contra hcon
  have := hmono.monotone (not_lt.1 hcon)
  rw [darwinAzimuth_darwinChi hM he0 he1 hp, darwinAzimuth_darwinChi hM he0 he1 hp] at this
  linarith

/-- `χ(φ)` is continuous (a monotone surjection of `ℝ`). -/
theorem continuous_darwinChi {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) : Continuous (darwinChi M p e) := by
  refine (darwinChi_strictMono hM he0 he1 hp).monotone.continuous_of_surjective ?_
  intro χ
  exact ⟨darwinAzimuth M p e χ, darwinChi_darwinAzimuth hM he0 hp χ⟩

/-- `χ′(φ) = 1/φ′(χ(φ))` (inverse function rule). -/
theorem hasDerivAt_darwinChi {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) (φ : ℝ) :
    HasDerivAt (darwinChi M p e) (darwinRate M p e (darwinChi M p e φ))⁻¹ φ := by
  have h := darwinY_lt_one hM he0 hp
  exact HasDerivAt.of_local_left_inverse
    (continuous_darwinChi hM he0 he1 hp).continuousAt
    (hasDerivAt_darwinAzimuth h _) (darwinRate_pos (h _)).ne'
    (Eventually.of_forall (darwinAzimuth_darwinChi hM he0 he1 hp))

/-- `du/dφ` along the orbit is the slope `w`. -/
theorem hasDerivAt_darwinOrbit {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) (φ : ℝ) :
    HasDerivAt (darwinOrbit M p e) (darwinOrbitSlope M p e φ) φ := by
  have h := darwinY_lt_one hM he0 hp
  have hc := hasDerivAt_darwinChi hM he0 he1 hp φ
  have hu := hasDerivAt_darwinU_eq_W_mul_rate (h (darwinChi M p e φ))
  have := hu.comp φ hc
  refine this.congr_deriv ?_
  have hr := (darwinRate_pos (h (darwinChi M p e φ))).ne'
  unfold darwinOrbitSlope
  field_simp

/-- `d²u/dφ² = M/L² + 3Mu² − u` along the orbit. -/
theorem hasDerivAt_darwinOrbitSlope {M p e : ℝ} (hM : 0 < M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) (φ : ℝ) :
    HasDerivAt (darwinOrbitSlope M p e)
      (binetRHS M (darwinL2 M p e) (darwinOrbit M p e φ) - darwinOrbit M p e φ) φ := by
  have h := darwinY_lt_one hM.le he0 hp
  have hp0 : 0 < p := by nlinarith
  have hq := darwin_q_pos hM he0 he1 hp
  have hc := hasDerivAt_darwinChi hM.le he0 he1 hp φ
  have hw := hasDerivAt_darwinW hM.ne' hp0.ne' hq.ne' (h (darwinChi M p e φ))
  have := hw.comp φ hc
  refine this.congr_deriv ?_
  have hr := (darwinRate_pos (h (darwinChi M p e φ))).ne'
  unfold darwinOrbit
  field_simp

/-- **Binet's equation.** On the orbit window, the orbit `u(φ)` satisfies
    `u″(φ) + u(φ) = M/L² + 3M u(φ)²` at every azimuth. -/
theorem darwinOrbit_binet_equation {M p e : ℝ} (hM : 0 < M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) (φ : ℝ) :
    deriv (deriv (darwinOrbit M p e)) φ + darwinOrbit M p e φ =
      M / darwinL2 M p e + 3 * M * darwinOrbit M p e φ ^ 2 := by
  have hd : deriv (darwinOrbit M p e) = darwinOrbitSlope M p e :=
    funext fun ψ => (hasDerivAt_darwinOrbit hM.le he0 he1 hp ψ).deriv
  rw [hd, (hasDerivAt_darwinOrbitSlope hM he0 he1 hp φ).deriv]
  unfold binetRHS
  ring

/-- The first integral along the orbit: `u′(φ)² = F(u(φ))`. -/
theorem darwinOrbit_first_integral {M p e : ℝ} (hM : 0 < M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) (φ : ℝ) :
    deriv (darwinOrbit M p e) φ ^ 2 =
      orbitRHS M (darwinE2 M p e) (darwinL2 M p e) (darwinOrbit M p e φ) := by
  have hp0 : 0 < p := by nlinarith
  rw [(hasDerivAt_darwinOrbit hM.le he0 he1 hp φ).deriv]
  exact darwinW_sq hM.ne' hp0.ne' (darwin_q_pos hM he0 he1 hp).ne'
    (darwinY_lt_one hM.le he0 hp _)

/-- `χ(φ + φ(2π)) = χ(φ) + 2π`. -/
theorem darwinChi_add_period {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) (φ : ℝ) :
    darwinChi M p e (φ + darwinAzimuth M p e (2 * π)) = darwinChi M p e φ + 2 * π := by
  have h := darwinY_lt_one hM he0 hp
  conv_lhs => rw [← darwinAzimuth_darwinChi hM he0 he1 hp φ, ← darwinAzimuth_add_two_pi h]
  exact darwinChi_darwinAzimuth hM he0 hp _

/-- The orbit has azimuthal period `φ(2π) = 2π + Δφ`. -/
theorem darwinOrbit_add_period {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) (φ : ℝ) :
    darwinOrbit M p e (φ + (2 * π + darwinAdvance M p e)) = darwinOrbit M p e φ := by
  have : 2 * π + darwinAdvance M p e = darwinAzimuth M p e (2 * π) := by
    unfold darwinAdvance; ring
  rw [this]
  unfold darwinOrbit
  rw [darwinChi_add_period hM he0 he1 hp]
  unfold darwinU
  rw [cos_add_two_pi]

/-- `u(φ) ≤ (1 + e)/p`: the perihelion value is the maximum of `u`. -/
theorem darwinOrbit_le_perihelion {M p e : ℝ} (hp0 : 0 < p) (he0 : 0 ≤ e) (φ : ℝ) :
    darwinOrbit M p e φ ≤ (1 + e) / p := by
  unfold darwinOrbit darwinU
  rw [div_le_div_iff_of_pos_right hp0]
  nlinarith [cos_le_one (darwinChi M p e φ),
    mul_le_mul_of_nonneg_left (cos_le_one (darwinChi M p e φ)) he0]

/-- **The perihelia sit exactly at `(2π + Δφ)ℤ`.** For `0 < e` on the
    orbit window, `u(φ)` attains its maximum `(1 + e)/p` exactly when
    `φ = n(2π + Δφ)` for an integer `n`. As a statement about perihelia of a
    bound orbit it is physical for `e < 1`; at the parabolic edge `e = 1`
    (`E² = 1`) the solution passes through `u = 0`, i.e. `r = ∞`. -/
theorem darwinOrbit_eq_perihelion_iff {M p e : ℝ} (hM : 0 ≤ M) (he0 : 0 < e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) (φ : ℝ) :
    darwinOrbit M p e φ = (1 + e) / p ↔
      ∃ n : ℤ, φ = n * (2 * π + darwinAdvance M p e) := by
  have hp0 : 0 < p := by nlinarith
  have h := darwinY_lt_one hM he0.le hp
  have hper : 2 * π + darwinAdvance M p e = darwinAzimuth M p e (2 * π) := by
    unfold darwinAdvance; ring
  rw [hper]
  have hcos : darwinOrbit M p e φ = (1 + e) / p ↔ cos (darwinChi M p e φ) = 1 := by
    unfold darwinOrbit darwinU
    constructor
    · intro hh
      field_simp at hh
      have : e * (cos (darwinChi M p e φ) - 1) = 0 := by linarith
      rcases mul_eq_zero.1 this with h1 | h1
      · exact absurd h1 he0.ne'
      · linarith
    · intro hh; rw [hh]; ring
  rw [hcos, cos_eq_one_iff]
  constructor
  · rintro ⟨n, hn⟩
    refine ⟨n, ?_⟩
    rw [← darwinAzimuth_int_mul h, hn, darwinAzimuth_darwinChi hM he0.le he1 hp]
  · rintro ⟨n, hn⟩
    refine ⟨n, ?_⟩
    rw [hn, ← darwinAzimuth_int_mul h, darwinChi_darwinAzimuth hM he0.le hp]

/-! ## Pointwise bounds on `(1 − y)^(−1/2)` -/

/-- `1 + y/2 ≤ (1 − y)^(−1/2)` for `0 ≤ y < 1`, via
    `((1 + y/2)√(1 − y))² = 1 − y²(3 + y)/4`. -/
theorem one_add_half_le_inv_sqrt {y : ℝ} (hy0 : 0 ≤ y) (hy1 : y < 1) :
    1 + y / 2 ≤ 1 / √(1 - y) := by
  have hs : 0 < √(1 - y) := Real.sqrt_pos.2 (by linarith)
  have hss : √(1 - y) ^ 2 = 1 - y := Real.sq_sqrt (by linarith)
  rw [le_div_iff₀ hs]
  have hx0 : 0 ≤ (1 + y / 2) * √(1 - y) := by positivity
  have hx2 : ((1 + y / 2) * √(1 - y)) ^ 2 = 1 - y ^ 2 * (3 + y) / 4 := by
    rw [mul_pow, hss]; ring
  have hx2' : ((1 + y / 2) * √(1 - y)) ^ 2 ≤ 1 := by
    rw [hx2]; have : 0 ≤ y ^ 2 * (3 + y) := by positivity
    linarith
  nlinarith

/-- Strict form of `one_add_half_le_inv_sqrt` for `0 < y < 1`. -/
theorem one_add_half_lt_inv_sqrt {y : ℝ} (hy0 : 0 < y) (hy1 : y < 1) :
    1 + y / 2 < 1 / √(1 - y) := by
  have hs : 0 < √(1 - y) := Real.sqrt_pos.2 (by linarith)
  have hss : √(1 - y) ^ 2 = 1 - y := Real.sq_sqrt (by linarith)
  rw [lt_div_iff₀ hs]
  have hx0 : 0 ≤ (1 + y / 2) * √(1 - y) := by positivity
  have hx2 : ((1 + y / 2) * √(1 - y)) ^ 2 = 1 - y ^ 2 * (3 + y) / 4 := by
    rw [mul_pow, hss]; ring
  have hx2' : ((1 + y / 2) * √(1 - y)) ^ 2 < 1 := by
    rw [hx2]; have : 0 < y ^ 2 * (3 + y) := by positivity
    linarith
  nlinarith

/-- `(1 − y)^(−1/2) ≤ 1 + y/2 + y²` for `0 ≤ y ≤ 1/2`, via
    `((1 + y/2 + y²)√(1 − y))² = 1 + y²(5(1 − y)/4 − y³)`. -/
theorem inv_sqrt_le_one_add_half_add_sq {y : ℝ} (hy0 : 0 ≤ y) (hy1 : y ≤ 1 / 2) :
    1 / √(1 - y) ≤ 1 + y / 2 + y ^ 2 := by
  have hs : 0 < √(1 - y) := Real.sqrt_pos.2 (by linarith)
  have hss : √(1 - y) ^ 2 = 1 - y := Real.sq_sqrt (by linarith)
  rw [div_le_iff₀ hs]
  have hx0 : 0 ≤ (1 + y / 2 + y ^ 2) * √(1 - y) := by positivity
  have hx2 : ((1 + y / 2 + y ^ 2) * √(1 - y)) ^ 2 =
      1 + y ^ 2 * (5 / 4 * (1 - y) - y ^ 3) := by
    rw [mul_pow, hss]; ring
  have hy3 : y ^ 3 ≤ 1 / 8 := by
    calc y ^ 3 ≤ (1 / 2) ^ 3 := pow_le_pow_left₀ hy0 hy1 3
      _ = 1 / 8 := by norm_num
  have key : 0 ≤ y ^ 2 * (5 / 4 * (1 - y) - y ^ 3) := by
    apply mul_nonneg (sq_nonneg y); linarith
  have hx2' : 1 ≤ ((1 + y / 2 + y ^ 2) * √(1 - y)) ^ 2 := by rw [hx2]; linarith
  nlinarith

/-- `1 + y/2 + 3y²/8 ≤ (1 − y)^(−1/2)` for `0 ≤ y < 1`. -/
theorem second_order_le_inv_sqrt {y : ℝ} (hy0 : 0 ≤ y) (hy1 : y < 1) :
    1 + y / 2 + 3 * y ^ 2 / 8 ≤ 1 / √(1 - y) := by
  have hs : 0 < √(1 - y) := Real.sqrt_pos.2 (by linarith)
  have hss : √(1 - y) ^ 2 = 1 - y := Real.sq_sqrt (by linarith)
  rw [le_div_iff₀ hs]
  have hx0 : 0 ≤ (1 + y / 2 + 3 * y ^ 2 / 8) * √(1 - y) := by positivity
  have hx2 : ((1 + y / 2 + 3 * y ^ 2 / 8) * √(1 - y)) ^ 2 =
      1 - y ^ 3 * (40 + 15 * y + 9 * y ^ 2) / 64 := by
    rw [mul_pow, hss]; ring
  have hx2' : ((1 + y / 2 + 3 * y ^ 2 / 8) * √(1 - y)) ^ 2 ≤ 1 := by
    rw [hx2]; have : 0 ≤ y ^ 3 * (40 + 15 * y + 9 * y ^ 2) := by positivity
    linarith
  nlinarith

/-- `(1 − y)^(−1/2) ≤ 1 + y/2 + 3y²/8 + y³` for `0 ≤ y ≤ 1/2`. -/
theorem inv_sqrt_le_second_order_add_cube {y : ℝ} (hy0 : 0 ≤ y) (hy1 : y ≤ 1 / 2) :
    1 / √(1 - y) ≤ 1 + y / 2 + 3 * y ^ 2 / 8 + y ^ 3 := by
  have hs : 0 < √(1 - y) := Real.sqrt_pos.2 (by linarith)
  have hss : √(1 - y) ^ 2 = 1 - y := Real.sq_sqrt (by linarith)
  rw [div_le_iff₀ hs]
  have hx0 : 0 ≤ (1 + y / 2 + 3 * y ^ 2 / 8 + y ^ 3) * √(1 - y) := by positivity
  have hx2 : ((1 + y / 2 + 3 * y ^ 2 / 8 + y ^ 3) * √(1 - y)) ^ 2 =
      1 + y ^ 3 * (11 / 8 - 79 / 64 * y - 25 / 64 * y ^ 2 + y ^ 3 / 4 - y ^ 4) := by
    rw [mul_pow, hss]; ring
  have hy2 : y ^ 2 ≤ 1 / 4 := by nlinarith
  have hy4 : y ^ 4 ≤ 1 / 16 := by nlinarith
  have hb : 0 ≤ 11 / 8 - 79 / 64 * y - 25 / 64 * y ^ 2 + y ^ 3 / 4 - y ^ 4 := by
    have : 0 ≤ y ^ 3 := by positivity
    linarith
  have key : 0 ≤ y ^ 3 * (11 / 8 - 79 / 64 * y - 25 / 64 * y ^ 2 + y ^ 3 / 4 - y ^ 4) :=
    mul_nonneg (by positivity) hb
  have hx2' : 1 ≤ ((1 + y / 2 + 3 * y ^ 2 / 8 + y ^ 3) * √(1 - y)) ^ 2 := by
    rw [hx2]; linarith
  nlinarith

/-! ## The integrals -/

/-- `y` is interval integrable. -/
theorem intervalIntegrable_darwinY (M p e a b : ℝ) :
    IntervalIntegrable (darwinY M p e) MeasureTheory.volume a b :=
  (continuous_darwinY M p e).intervalIntegrable a b

/-- `∫₀^{2π} (1 + y/2) = 2π + 6πM/p`: the `e cos χ` term integrates to zero. -/
theorem integral_first_order (M p e : ℝ) :
    ∫ s in (0 : ℝ)..(2 * π), (1 + darwinY M p e s / 2) = 2 * π + 6 * π * M / p := by
  have h : ∀ s, 1 + darwinY M p e s / 2 = (1 + 3 * M / p) + (M * e / p) * cos s := by
    intro s; unfold darwinY; ring
  simp_rw [h]
  rw [intervalIntegral.integral_add intervalIntegrable_const
    ((continuous_cos.intervalIntegrable _ _).const_mul _)]
  rw [intervalIntegral.integral_const, intervalIntegral.integral_const_mul, integral_cos]
  simp only [sin_two_pi, sin_zero, smul_eq_mul]
  ring

/-- `∫₀^{2π} (1 + y/2 + 3y²/8) = 2π + 6πM/p + (3/2)π(18 + e²)(M/p)²`,
    using `∫₀^{2π} cos = 0` and `∫₀^{2π} cos² = π`. -/
theorem integral_second_order (M p e : ℝ) :
    ∫ s in (0 : ℝ)..(2 * π), (1 + darwinY M p e s / 2 + 3 * darwinY M p e s ^ 2 / 8) =
      2 * π + 6 * π * M / p + 3 / 2 * π * (18 + e ^ 2) * (M / p) ^ 2 := by
  have h : ∀ s, 1 + darwinY M p e s / 2 + 3 * darwinY M p e s ^ 2 / 8 =
      ((1 + 3 * M / p + 27 / 2 * (M / p) ^ 2) + (M * e / p + 9 * e * (M / p) ^ 2) * cos s) +
        (3 / 2 * e ^ 2 * (M / p) ^ 2) * cos s ^ 2 := by
    intro s; unfold darwinY; ring
  simp_rw [h]
  have hc : IntervalIntegrable cos MeasureTheory.volume 0 (2 * π) :=
    continuous_cos.intervalIntegrable _ _
  have hc2 : IntervalIntegrable (fun s => cos s ^ 2) MeasureTheory.volume 0 (2 * π) :=
    (continuous_cos.pow 2).intervalIntegrable _ _
  rw [intervalIntegral.integral_add (intervalIntegrable_const.add (hc.const_mul _))
    (hc2.const_mul _)]
  rw [intervalIntegral.integral_add intervalIntegrable_const (hc.const_mul _)]
  rw [intervalIntegral.integral_const, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const_mul, integral_cos, integral_cos_sq]
  simp only [sin_two_pi, sin_zero, cos_two_pi, cos_zero, smul_eq_mul]
  ring

/-- The window used by the bounds: `p ≥ (12 + 4e)M` gives `y ≤ 1/2`. -/
theorem darwinY_le_half {M p e : ℝ} (hM : 0 ≤ M) (hp : 0 < p) (he0 : 0 ≤ e)
    (hsmall : (12 + 4 * e) * M ≤ p) (χ : ℝ) : darwinY M p e χ ≤ 1 / 2 := by
  have hK : (6 + 2 * e) * M / p ≤ 1 / 2 := by
    rw [div_le_iff₀ hp]; linarith
  exact (darwinY_le hM hp he0 χ).trans hK

/-- **The perihelion advance, first order with a quadratic remainder** (the
    item's second target). For `M ≥ 0`, `0 ≤ e ≤ 1` and `p ≥ (12 + 4e)M`,
    `6πM/p ≤ Δφ ≤ 6πM/p + 2π((6 + 2e)M/p)²`. -/
theorem darwinAdvance_bounds {M p e : ℝ} (hM : 0 ≤ M) (hp : 0 < p) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (hsmall : (12 + 4 * e) * M ≤ p) :
    6 * π * M / p ≤ darwinAdvance M p e ∧
      darwinAdvance M p e ≤ 6 * π * M / p + 2 * π * ((6 + 2 * e) * M / p) ^ 2 := by
  have hhalf := darwinY_le_half hM hp he0 hsmall
  have hy1 : ∀ χ, darwinY M p e χ < 1 := fun χ => by linarith [hhalf χ]
  have h2pi : (0 : ℝ) ≤ 2 * π := by positivity
  have hIlo : IntervalIntegrable (fun s => 1 + darwinY M p e s / 2) MeasureTheory.volume
      0 (2 * π) := intervalIntegrable_const.add ((intervalIntegrable_darwinY M p e _ _).div_const 2)
  have hIhi : IntervalIntegrable (fun s => 1 + darwinY M p e s / 2 + ((6 + 2 * e) * M / p) ^ 2)
      MeasureTheory.volume 0 (2 * π) := hIlo.add intervalIntegrable_const
  have hIr : IntervalIntegrable (darwinRate M p e) MeasureTheory.volume 0 (2 * π) :=
    (continuous_darwinRate hy1).intervalIntegrable _ _
  unfold darwinAdvance darwinAzimuth
  constructor
  · have := intervalIntegral.integral_mono_on h2pi hIlo hIr (fun χ _ =>
      one_add_half_le_inv_sqrt (darwinY_nonneg hM hp he0 he1 χ) (hy1 χ))
    rw [integral_first_order] at this
    linarith
  · have := intervalIntegral.integral_mono_on h2pi hIr hIhi (fun χ _ => by
      have h0 := darwinY_nonneg hM hp he0 he1 χ
      have hrate := inv_sqrt_le_one_add_half_add_sq h0 (hhalf χ)
      have hsq : darwinY M p e χ ^ 2 ≤ ((6 + 2 * e) * M / p) ^ 2 :=
        pow_le_pow_left₀ h0 (darwinY_le hM hp he0 χ) 2
      show darwinRate M p e χ ≤ _
      unfold darwinRate
      linarith)
    rw [intervalIntegral.integral_add hIlo intervalIntegrable_const, integral_first_order,
      intervalIntegral.integral_const, smul_eq_mul] at this
    linarith

/-- The first-order term is strictly below the exact advance when `M > 0`. -/
theorem first_order_lt_darwinAdvance {M p e : ℝ} (hM : 0 < M) (hp : 0 < p) (he0 : 0 ≤ e)
    (he1 : e ≤ 1) (hsmall : (12 + 4 * e) * M ≤ p) :
    6 * π * M / p < darwinAdvance M p e := by
  have hhalf := darwinY_le_half hM.le hp he0 hsmall
  have hy1 : ∀ χ, darwinY M p e χ < 1 := fun χ => by linarith [hhalf χ]
  have hlt := intervalIntegral.integral_lt_integral_of_continuousOn_of_le_of_exists_lt
    (f := fun s => 1 + darwinY M p e s / 2) (g := darwinRate M p e) (a := 0) (b := 2 * π)
    (by positivity)
    ((continuous_const.add ((continuous_darwinY M p e).div_const 2)).continuousOn)
    (continuous_darwinRate hy1).continuousOn
    (fun χ _ => one_add_half_le_inv_sqrt (darwinY_nonneg hM.le hp he0 he1 χ) (hy1 χ))
    ⟨0, ⟨le_refl _, by positivity⟩, by
      have hpos : 0 < darwinY M p e 0 := by
        unfold darwinY; rw [cos_zero]; positivity
      exact one_add_half_lt_inv_sqrt hpos (hy1 0)⟩
  rw [integral_first_order] at hlt
  unfold darwinAdvance darwinAzimuth
  linarith

/-- **Second order.** On the same window,
    `Δφ − 6πM/p − (3/2)π(18 + e²)(M/p)² ∈ [0, 2π((6 + 2e)M/p)³]`. -/
theorem darwinAdvance_second_order {M p e : ℝ} (hM : 0 ≤ M) (hp : 0 < p) (he0 : 0 ≤ e)
    (he1 : e ≤ 1) (hsmall : (12 + 4 * e) * M ≤ p) :
    6 * π * M / p + 3 / 2 * π * (18 + e ^ 2) * (M / p) ^ 2 ≤ darwinAdvance M p e ∧
      darwinAdvance M p e ≤ 6 * π * M / p + 3 / 2 * π * (18 + e ^ 2) * (M / p) ^ 2 +
        2 * π * ((6 + 2 * e) * M / p) ^ 3 := by
  have hhalf := darwinY_le_half hM hp he0 hsmall
  have hy1 : ∀ χ, darwinY M p e χ < 1 := fun χ => by linarith [hhalf χ]
  have h2pi : (0 : ℝ) ≤ 2 * π := by positivity
  have hIlo : IntervalIntegrable (fun s => 1 + darwinY M p e s / 2 + 3 * darwinY M p e s ^ 2 / 8)
      MeasureTheory.volume 0 (2 * π) :=
    ((continuous_const.add ((continuous_darwinY M p e).div_const 2)).add
      (((continuous_darwinY M p e).pow 2).const_mul 3 |>.div_const 8)).intervalIntegrable _ _
  have hIhi : IntervalIntegrable (fun s => 1 + darwinY M p e s / 2 + 3 * darwinY M p e s ^ 2 / 8 +
      ((6 + 2 * e) * M / p) ^ 3) MeasureTheory.volume 0 (2 * π) := hIlo.add intervalIntegrable_const
  have hIr : IntervalIntegrable (darwinRate M p e) MeasureTheory.volume 0 (2 * π) :=
    (continuous_darwinRate hy1).intervalIntegrable _ _
  unfold darwinAdvance darwinAzimuth
  constructor
  · have := intervalIntegral.integral_mono_on h2pi hIlo hIr (fun χ _ =>
      second_order_le_inv_sqrt (darwinY_nonneg hM hp he0 he1 χ) (hy1 χ))
    rw [integral_second_order] at this
    linarith
  · have := intervalIntegral.integral_mono_on h2pi hIr hIhi (fun χ _ => by
      have h0 := darwinY_nonneg hM hp he0 he1 χ
      have hrate := inv_sqrt_le_second_order_add_cube h0 (hhalf χ)
      have hcube : darwinY M p e χ ^ 3 ≤ ((6 + 2 * e) * M / p) ^ 3 :=
        pow_le_pow_left₀ h0 (darwinY_le hM hp he0 χ) 3
      show darwinRate M p e χ ≤ _
      unfold darwinRate
      linarith)
    rw [intervalIntegral.integral_add hIlo intervalIntegrable_const, integral_second_order,
      intervalIntegral.integral_const, smul_eq_mul] at this
    linarith

/-- **The first-order coefficient is `6π`.** At fixed `p > 0` and `0 ≤ e ≤ 1`,
    `Δφ / (M/p) → 6π` as `M → 0⁺`. -/
theorem darwinAdvance_div_tendsto {p e : ℝ} (hp : 0 < p) (he0 : 0 ≤ e) (he1 : e ≤ 1) :
    Tendsto (fun M => darwinAdvance M p e / (M / p)) (𝓝[>] 0) (𝓝 (6 * π)) := by
  have hpos : (0 : ℝ) < p / (12 + 4 * e) := by positivity
  have hev : ∀ᶠ M in 𝓝[>] (0 : ℝ), 0 < M ∧ (12 + 4 * e) * M ≤ p := by
    filter_upwards [Ioo_mem_nhdsGT hpos] with M hM
    refine ⟨hM.1, ?_⟩
    have := hM.2
    rw [lt_div_iff₀ (by positivity)] at this
    linarith
  have hup : Tendsto (fun M : ℝ => 6 * π + 2 * π * (6 + 2 * e) ^ 2 * (M / p)) (𝓝[>] 0)
      (𝓝 (6 * π)) := by
    have : Continuous (fun M : ℝ => 6 * π + 2 * π * (6 + 2 * e) ^ 2 * (M / p)) := by fun_prop
    have h := this.tendsto 0
    simp only [zero_div, mul_zero, add_zero] at h
    exact tendsto_nhdsWithin_of_tendsto_nhds h
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hup ?_ ?_
  · filter_upwards [hev] with M hM
    have hmp : 0 < M / p := div_pos hM.1 hp
    rw [le_div_iff₀ hmp]
    have := (darwinAdvance_bounds hM.1.le hp he0 he1 hM.2).1
    calc 6 * π * (M / p) = 6 * π * M / p := by ring
      _ ≤ _ := this
  · filter_upwards [hev] with M hM
    have hmp : 0 < M / p := div_pos hM.1 hp
    rw [div_le_iff₀ hmp]
    have := (darwinAdvance_bounds hM.1.le hp he0 he1 hM.2).2
    calc darwinAdvance M p e ≤ 6 * π * M / p + 2 * π * ((6 + 2 * e) * M / p) ^ 2 := this
      _ = _ := by ring


/-! ## Controls -/

/-- **Flat space has no advance.** At `M = 0` the integrand is `1` and
    `Δφ = 0`: the advance is not built into the definitions. -/
theorem darwinAdvance_zero_mass (p e : ℝ) : darwinAdvance 0 p e = 0 := by
  have h : darwinRate 0 p e = fun _ => 1 := by
    funext χ; simp [darwinRate, darwinY]
  unfold darwinAdvance darwinAzimuth
  rw [h]
  simp

/-- **Darwin's constants with rate `1` fail.** With the constants fixed by the
    turning points `(1 ± e)/p` (Darwin's `E²`, `L²`, so `p > (3 + e²)M`) and
    `φ = χ` (rate `1`, no advance), Darwin's identity fails at `χ = π/2`
    whenever `M > 0` and `e ≠ 0`: there `u′² = e²/p²` but
    `F(u) = (e²/p²)(1 − 6M/p)`. This fixes `E²` and `L²`;
    `kepler_ellipse_not_schwarzschild_orbit` removes that restriction. -/
theorem kepler_rate_fails_darwin_identity {M p e : ℝ} (hM : 0 < M) (he : e ≠ 0)
    (hq : 0 < p - (3 + e ^ 2) * M) (hp : 0 < p) :
    (-(e * sin (π / 2)) / p) ^ 2 ≠
      orbitRHS M (darwinE2 M p e) (darwinL2 M p e) (darwinU p e (π / 2)) * 1 ^ 2 := by
  rw [orbitRHS_darwin_factor M p e _ hM.ne' hp.ne' hq.ne']
  unfold darwinU
  rw [sin_pi_div_two, cos_pi_div_two]
  intro h
  have hM' : M ≠ 0 := hM.ne'
  have hp' : p ≠ 0 := hp.ne'
  field_simp at h
  have he2 : 0 < e ^ 2 := by positivity
  nlinarith [mul_pos (mul_pos he2 hM) hp]

/-- **The closed Kepler ellipse is not a Schwarzschild orbit, for any
    constants.** For `e ≠ 0` and `p ≠ 0`, the ellipse `u(φ) = (1 + e cos φ)/p`
    (perihelion at `φ = 0`, no advance) does not satisfy
    `u′(φ)² = F(u(φ))` at every `φ`, whatever `M`, `E²` and `L²` are. Every
    equatorial timelike Schwarzschild geodesic obeys `u′² = F(u)` for its own
    `E`, `L` (the cited first integrals), so the ellipse is not one.
    Mechanism: `u′² = e²(1 − cos²φ)/p²` is quadratic in `cos φ`, while for
    `M ≠ 0` and `L² ≠ 0` the cubic `F` contributes `2Me³/p³ · cos³φ`; the
    third divided difference at `cos φ = 1, −1, 0, 1/2` isolates that
    coefficient. At `M = 0` the `cos φ` coefficient `−2e/p²` is the
    obstruction instead (a conic is not a straight line), and at `L² = 0`
    Lean's `x/0 = 0` makes `F ≡ 0` while `u′(π/2)² = e²/p² ≠ 0`. -/
theorem kepler_ellipse_not_schwarzschild_orbit {p e : ℝ} (he : e ≠ 0) (hp : p ≠ 0)
    (M E2 L2 : ℝ) :
    ¬ ∀ φ : ℝ, deriv (darwinU p e) φ ^ 2 = orbitRHS M E2 L2 (darwinU p e φ) := by
  intro h
  have hd : ∀ φ : ℝ, deriv (darwinU p e) φ ^ 2 = e ^ 2 * (1 - cos φ ^ 2) * p⁻¹ ^ 2 := by
    intro φ
    rw [(hasDerivAt_darwinU p e φ).deriv]
    have hs : sin φ ^ 2 = 1 - cos φ ^ 2 := by rw [← sin_sq_add_cos_sq φ]; ring
    rw [div_pow, neg_sq, mul_pow, hs]
    ring
  have hu : ∀ φ : ℝ, darwinU p e φ = (1 + e * cos φ) * p⁻¹ := fun φ => by
    unfold darwinU; ring
  by_cases hL : L2 = 0
  · -- radial `L² = 0`: `orbitRHS` is `x / 0 = 0`, but `u′(π/2)² = e²/p² ≠ 0`
    have h1 := h (π / 2)
    rw [hd, orbitRHS, hL, div_zero, cos_pi_div_two] at h1
    have : e ^ 2 * p⁻¹ ^ 2 ≠ 0 := by positivity
    apply this
    linear_combination h1
  · have key : ∀ φ : ℝ, e ^ 2 * (1 - cos φ ^ 2) * p⁻¹ ^ 2 * L2 =
        E2 - (1 - 2 * M * ((1 + e * cos φ) * p⁻¹)) *
          (1 + L2 * ((1 + e * cos φ) * p⁻¹) ^ 2) := by
      intro φ
      have := h φ
      rw [hd, hu, orbitRHS, eq_div_iff hL] at this
      exact this
    have k0 := key 0
    have k1 := key π
    have k2 := key (π / 2)
    have k3 := key (π / 3)
    rw [cos_zero] at k0
    rw [cos_pi] at k1
    rw [cos_pi_div_two] at k2
    rw [cos_pi_div_three] at k3
    -- third divided difference at the nodes `1, −1, 0, 1/2`: the `cos³` coefficient
    have h3 : 2 * M * L2 * e ^ 3 * p⁻¹ ^ 3 = 0 := by
      linear_combination (-1 : ℝ) * k0 + (1 / 3 : ℝ) * k1 + (-2 : ℝ) * k2 + (8 / 3 : ℝ) * k3
    have hpi : p⁻¹ ≠ 0 := inv_ne_zero hp
    by_cases hM : M = 0
    · -- flat case: the `cos` coefficient must vanish
      subst hM
      have h1 : 2 * L2 * e * p⁻¹ ^ 2 = 0 := by
        linear_combination (1 / 2 : ℝ) * k0 + (-1 / 2 : ℝ) * k1
      have : 2 * L2 * e * p⁻¹ ^ 2 ≠ 0 := by positivity
      exact this h1
    · have : 2 * M * L2 * e ^ 3 * p⁻¹ ^ 3 ≠ 0 := by positivity
      exact this h3

/-- **The hypothesis `e ≠ 0` does work.** The circle `e = 0`, `u ≡ 1/p`,
    satisfies `u′² = F(u)` for suitable `E²`, `L²` (here `L² = 1` and `E²`
    chosen to make `F(1/p) = 0`), at every `M` and `p`. -/
theorem circle_satisfies_first_integral (M p : ℝ) :
    ∃ E2 L2 : ℝ, ∀ φ : ℝ, deriv (darwinU p 0) φ ^ 2 = orbitRHS M E2 L2 (darwinU p 0 φ) := by
  refine ⟨(1 - 2 * M * (1 / p)) * (1 + 1 * (1 / p) ^ 2), 1, fun φ => ?_⟩
  have hc : darwinU p 0 = fun _ => 1 / p := funext fun χ => by simp [darwinU]
  rw [hc, deriv_const]
  unfold orbitRHS
  ring

/-- The `y ≤ 1/2` window is needed for the upper bound: at `y = 9/10`,
    `(1 − y)^(−1/2) > 1 + y/2 + y²`. -/
theorem inv_sqrt_upper_bound_fails_outside_window :
    1 + (9 / 10 : ℝ) / 2 + (9 / 10) ^ 2 < 1 / √(1 - 9 / 10) := by
  have hs : 0 < √(1 - (9 / 10 : ℝ)) := Real.sqrt_pos.2 (by norm_num)
  rw [lt_div_iff₀ hs]
  have : √(1 - (9 / 10 : ℝ)) < 2 / 5 := by
    rw [Real.sqrt_lt' (by norm_num)]; norm_num
  nlinarith

/-- **After one full turn the planet is not yet back at perihelion.** For
    `M > 0`, `0 < e ≤ 1` and `p ≥ (12 + 4e)M`, `u(2π) < (1 + e)/p`. -/
theorem darwinOrbit_two_pi_not_perihelion {M p e : ℝ} (hM : 0 < M) (hp : 0 < p) (he0 : 0 < e)
    (he1 : e ≤ 1) (hsmall : (12 + 4 * e) * M ≤ p) :
    darwinOrbit M p e (2 * π) < (1 + e) / p := by
  have hwin : (6 + 2 * e) * M < p := by nlinarith
  have hadv : 0 < darwinAdvance M p e := by
    have := first_order_lt_darwinAdvance hM hp he0.le he1 hsmall
    have : 0 < 6 * π * M / p := by positivity
    linarith
  refine lt_of_le_of_ne (darwinOrbit_le_perihelion hp he0.le _) ?_
  intro h
  obtain ⟨n, hn⟩ := (darwinOrbit_eq_perihelion_iff hM.le he0 he1 hwin _).1 h
  have hπ : 0 < π := pi_pos
  rcases lt_trichotomy n 1 with hn1 | hn1 | hn1
  · have : (n : ℝ) ≤ 0 := by exact_mod_cast Int.lt_add_one_iff.1 hn1
    nlinarith
  · subst hn1; push_cast at hn; linarith
  · have : (2 : ℝ) ≤ n := by exact_mod_cast hn1
    nlinarith

/-- **Why the second-order equation matters.** The constant `u ≡ (1 + e)/p`
    solves the squared first integral `u′² = F(u)` (both sides vanish), but for
    `0 < e` it does not solve Binet's equation `u″ + u = M/L² + 3Mu²`. Darwin's
    orbit solves both (`darwinOrbit_binet_equation`). -/
theorem constant_perihelion_spurious {M p e : ℝ} (hM : 0 < M) (he0 : 0 < e) (he1 : e ≤ 1)
    (hp : (6 + 2 * e) * M < p) :
    (∀ φ : ℝ, deriv (fun _ : ℝ => (1 + e) / p) φ ^ 2 =
        orbitRHS M (darwinE2 M p e) (darwinL2 M p e) ((1 + e) / p)) ∧
      ¬ (deriv (deriv (fun _ : ℝ => (1 + e) / p)) 0 + (1 + e) / p =
        M / darwinL2 M p e + 3 * M * ((1 + e) / p) ^ 2) := by
  have hp0 : 0 < p := by nlinarith
  have hq := darwin_q_pos hM he0.le he1 hp
  refine ⟨fun φ => ?_, ?_⟩
  · rw [deriv_const, (orbitRHS_darwin_turning_points M p e hM.ne' hp0.ne' hq.ne').2]
    ring
  · have halg := binet_darwin_algebra (χ := 0) hM.ne' hp0.ne' hq.ne'
    have hy := darwinY_lt_one hM.le he0.le hp 0
    have hu : darwinU p e 0 = (1 + e) / p := by simp [darwinU]
    rw [hu, sin_zero, cos_zero] at halg
    unfold binetRHS at halg
    have hd : deriv (fun _ : ℝ => (1 + e) / p) = fun _ => 0 := funext fun _ => deriv_const _ _
    rw [hd, deriv_const]
    have h0 : M * e ^ 2 * (0 : ℝ) ^ 2 / p ^ 2 = 0 := by ring
    rw [h0] at halg
    intro h
    have hneg : -(e * 1 / p) * (1 - darwinY M p e 0) < 0 := by
      have : 0 < e * 1 / p := by positivity
      have : 0 < 1 - darwinY M p e 0 := by linarith
      nlinarith
    linarith

end SchwarzschildDarwin

/-! ## Mercury -/

open Real SchwarzschildDarwin

/-- The Sun's gravitational radius `M = GM_⊙/c²` in metres, from the in-file
    `GM_⊙` and `c` of `ClassicalAndPTATest`. -/
def mercuryDarwinGravRadius_m : ℝ := (sunGravParam_m3_s2 : ℝ) / (speedOfLight_m_s : ℝ) ^ 2

/-- Mercury's semi-latus rectum `p = a(1 − e²)` in metres, from the in-file
    elements. Reading it as the Schwarzschild `p` is the cited identification
    (see the module note). -/
def mercuryDarwinSemiLatus_m : ℝ :=
  (mercurySemiMajorAxis_m : ℝ) * (1 - (mercuryEccentricity : ℝ) ^ 2)

/-- Arcseconds per radian (`648000/π`) times orbits per Julian century
    (`36525/T`, sidereal `T`), the conversion of
    `mercuryGRPrecession_arcsec_per_century`. -/
def mercuryDarwinConversion : ℝ :=
  648000 / π * ((julianCentury_days : ℝ) / (mercuryPeriod_days : ℝ))

/-- The exact Schwarzschild test-particle advance `darwinAdvance` on Mercury's
    in-file elements, in arcseconds per Julian century. -/
def mercuryDarwinAdvance_arcsec_per_century : ℝ :=
  darwinAdvance mercuryDarwinGravRadius_m mercuryDarwinSemiLatus_m mercuryEccentricity *
    mercuryDarwinConversion

/-- The conversion factor is positive. -/
theorem mercuryDarwinConversion_pos : 0 < mercuryDarwinConversion := by
  unfold mercuryDarwinConversion julianCentury_days mercuryPeriod_days
  push_cast
  positivity

/-- Mercury's elements satisfy the hypotheses of the bounds. (`p/M` is about
    `3.8 × 10⁷`, far above `12 + 4e`; that figure is a session-1062 rational
    computation, not a theorem here.) -/
theorem mercuryDarwin_hyps :
    0 < mercuryDarwinGravRadius_m ∧ 0 < mercuryDarwinSemiLatus_m ∧
      0 ≤ (mercuryEccentricity : ℝ) ∧ (mercuryEccentricity : ℝ) ≤ 1 ∧
      (12 + 4 * (mercuryEccentricity : ℝ)) * mercuryDarwinGravRadius_m ≤
        mercuryDarwinSemiLatus_m := by
  unfold mercuryDarwinGravRadius_m mercuryDarwinSemiLatus_m sunGravParam_m3_s2
    speedOfLight_m_s mercurySemiMajorAxis_m mercuryEccentricity
  push_cast
  refine ⟨by norm_num, by norm_num, by norm_num, by norm_num, by norm_num⟩

/-- The first-order term reproduces the in-tree literal exactly (π cancels). -/
theorem mercuryDarwin_first_order_eq :
    6 * π * mercuryDarwinGravRadius_m / mercuryDarwinSemiLatus_m * mercuryDarwinConversion =
      (mercuryGRPrecession_arcsec_per_century : ℝ) := by
  have hπ : π ≠ 0 := pi_ne_zero
  unfold mercuryDarwinGravRadius_m mercuryDarwinSemiLatus_m mercuryDarwinConversion
    mercuryGRPrecession_arcsec_per_century
  unfold sunGravParam_m3_s2 speedOfLight_m_s mercurySemiMajorAxis_m mercuryEccentricity
    julianCentury_days mercuryPeriod_days
  push_cast
  field_simp
  ring

/-- The quadratic remainder bound on Mercury's elements is below `10⁻⁶` of the
    first-order value. (It is about `3.65 × 10⁻⁷` of it; that figure is a
    session-1062 rational computation, not a theorem here.) -/
theorem mercuryDarwin_quadratic_term :
    2 * π * ((6 + 2 * (mercuryEccentricity : ℝ)) * mercuryDarwinGravRadius_m /
        mercuryDarwinSemiLatus_m) ^ 2 * mercuryDarwinConversion ≤
      (mercuryGRPrecession_arcsec_per_century : ℝ) * (1 / 10 ^ 6) := by
  have hπ : π ≠ 0 := pi_ne_zero
  have : 2 * π * ((6 + 2 * (mercuryEccentricity : ℝ)) * mercuryDarwinGravRadius_m /
        mercuryDarwinSemiLatus_m) ^ 2 * mercuryDarwinConversion =
      1296000 * ((6 + 2 * (mercuryEccentricity : ℝ)) * mercuryDarwinGravRadius_m /
        mercuryDarwinSemiLatus_m) ^ 2 * ((julianCentury_days : ℝ) / (mercuryPeriod_days : ℝ)) := by
    unfold mercuryDarwinConversion
    field_simp
    ring
  rw [this]
  unfold mercuryDarwinGravRadius_m mercuryDarwinSemiLatus_m mercuryGRPrecession_arcsec_per_century
  unfold sunGravParam_m3_s2 speedOfLight_m_s mercurySemiMajorAxis_m mercuryEccentricity
    julianCentury_days mercuryPeriod_days
  push_cast
  norm_num

/-- **Mercury, exact Schwarzschild advance** (the item's third target). On the
    in-file elements the exact advance per century lies in
    `[mercuryGRPrecession, mercuryGRPrecession · (1 + 10⁻⁶)]`: the cited
    textbook value is its first-order term, and the remainder is below one
    part in a million. -/
theorem mercuryDarwin_mem_window :
    (mercuryGRPrecession_arcsec_per_century : ℝ) ≤ mercuryDarwinAdvance_arcsec_per_century ∧
      mercuryDarwinAdvance_arcsec_per_century ≤
        (mercuryGRPrecession_arcsec_per_century : ℝ) * (1 + 1 / 10 ^ 6) := by
  obtain ⟨hM, hp, he0, he1, hsmall⟩ := mercuryDarwin_hyps
  obtain ⟨hlo, hhi⟩ := darwinAdvance_bounds hM.le hp he0 he1 hsmall
  have hC := mercuryDarwinConversion_pos
  have h1 := mercuryDarwin_first_order_eq
  have h2 := mercuryDarwin_quadratic_term
  unfold mercuryDarwinAdvance_arcsec_per_century
  constructor
  · rw [← h1]
    exact mul_le_mul_of_nonneg_right hlo hC.le
  · have := mul_le_mul_of_nonneg_right hhi hC.le
    rw [add_mul, h1] at this
    linarith

/-- `mercuryGRPrecession_enclosure`, cast to `ℝ`. -/
theorem mercuryGRPrecession_real_enclosure :
    (4298 / 100 : ℝ) < (mercuryGRPrecession_arcsec_per_century : ℝ) ∧
      (mercuryGRPrecession_arcsec_per_century : ℝ) < 42981 / 1000 := by
  obtain ⟨hlo, hhi⟩ := mercuryGRPrecession_enclosure
  constructor
  · have := (Rat.cast_lt (K := ℝ)).mpr hlo
    push_cast at this ⊢; linarith
  · have := (Rat.cast_lt (K := ℝ)).mpr hhi
    push_cast at this ⊢; linarith

/-- The window lies inside the `MercuryPerihelionTest` band `[42.5, 43.5]`. -/
theorem mercuryDarwin_in_node_band :
    mercuryDarwinAdvance_arcsec_per_century ∈
      TestablePrediction.theoreticalBound (alpha := MercuryPerihelionTest) := by
  show mercuryDarwinAdvance_arcsec_per_century ∈ Set.Icc (425 / 10 : ℝ) (435 / 10)
  obtain ⟨hlo, hhi⟩ := mercuryDarwin_mem_window
  obtain ⟨glo', ghi'⟩ := mercuryGRPrecession_real_enclosure
  constructor <;> nlinarith

/-- The second-order coefficient on Mercury's elements, with π cancelled. -/
theorem mercuryDarwin_second_order_terms :
    (mercuryGRPrecession_arcsec_per_century : ℝ) * (12009 / 10 ^ 11) ≤
        3 / 2 * π * (18 + (mercuryEccentricity : ℝ) ^ 2) *
          (mercuryDarwinGravRadius_m / mercuryDarwinSemiLatus_m) ^ 2 * mercuryDarwinConversion ∧
      3 / 2 * π * (18 + (mercuryEccentricity : ℝ) ^ 2) *
          (mercuryDarwinGravRadius_m / mercuryDarwinSemiLatus_m) ^ 2 * mercuryDarwinConversion +
        2 * π * ((6 + 2 * (mercuryEccentricity : ℝ)) * mercuryDarwinGravRadius_m /
          mercuryDarwinSemiLatus_m) ^ 3 * mercuryDarwinConversion ≤
        (mercuryGRPrecession_arcsec_per_century : ℝ) * (12010 / 10 ^ 11) := by
  have hπ : π ≠ 0 := pi_ne_zero
  have e1 : 3 / 2 * π * (18 + (mercuryEccentricity : ℝ) ^ 2) *
        (mercuryDarwinGravRadius_m / mercuryDarwinSemiLatus_m) ^ 2 * mercuryDarwinConversion =
      972000 * (18 + (mercuryEccentricity : ℝ) ^ 2) *
        (mercuryDarwinGravRadius_m / mercuryDarwinSemiLatus_m) ^ 2 *
          ((julianCentury_days : ℝ) / (mercuryPeriod_days : ℝ)) := by
    unfold mercuryDarwinConversion; field_simp; ring
  have e2 : 2 * π * ((6 + 2 * (mercuryEccentricity : ℝ)) * mercuryDarwinGravRadius_m /
        mercuryDarwinSemiLatus_m) ^ 3 * mercuryDarwinConversion =
      1296000 * ((6 + 2 * (mercuryEccentricity : ℝ)) * mercuryDarwinGravRadius_m /
        mercuryDarwinSemiLatus_m) ^ 3 * ((julianCentury_days : ℝ) / (mercuryPeriod_days : ℝ)) := by
    unfold mercuryDarwinConversion; field_simp; ring
  rw [e1, e2]
  unfold mercuryDarwinGravRadius_m mercuryDarwinSemiLatus_m mercuryGRPrecession_arcsec_per_century
  unfold sunGravParam_m3_s2 speedOfLight_m_s mercurySemiMajorAxis_m mercuryEccentricity
    julianCentury_days mercuryPeriod_days
  push_cast
  constructor <;> norm_num

/-- **Second order on Mercury.** The exact advance exceeds the first-order
    value by a factor in `[1 + 1.2009 × 10⁻⁷, 1 + 1.2010 × 10⁻⁷]`. -/
theorem mercuryDarwin_second_order_window :
    (mercuryGRPrecession_arcsec_per_century : ℝ) * (1 + 12009 / 10 ^ 11) ≤
        mercuryDarwinAdvance_arcsec_per_century ∧
      mercuryDarwinAdvance_arcsec_per_century ≤
        (mercuryGRPrecession_arcsec_per_century : ℝ) * (1 + 12010 / 10 ^ 11) := by
  obtain ⟨hM, hp, he0, he1, hsmall⟩ := mercuryDarwin_hyps
  obtain ⟨hlo, hhi⟩ := darwinAdvance_second_order hM.le hp he0 he1 hsmall
  have hC := mercuryDarwinConversion_pos
  have h1 := mercuryDarwin_first_order_eq
  obtain ⟨t1, t2⟩ := mercuryDarwin_second_order_terms
  unfold mercuryDarwinAdvance_arcsec_per_century
  constructor
  · have := mul_le_mul_of_nonneg_right hlo hC.le
    rw [add_mul, h1] at this
    linarith
  · have := mul_le_mul_of_nonneg_right hhi hC.le
    rw [add_mul, add_mul, h1] at this
    linarith

/-- In arcseconds: the exact Schwarzschild integral adds between `5.16` and
    `5.17` micro-arcseconds per century to the first-order `42.9807″`. -/
theorem mercuryDarwin_second_order_arcsec :
    516 / 10 ^ 8 ≤ mercuryDarwinAdvance_arcsec_per_century -
        (mercuryGRPrecession_arcsec_per_century : ℝ) ∧
      mercuryDarwinAdvance_arcsec_per_century -
        (mercuryGRPrecession_arcsec_per_century : ℝ) ≤ 517 / 10 ^ 8 := by
  obtain ⟨hlo, hhi⟩ := mercuryDarwin_second_order_window
  obtain ⟨glo', ghi'⟩ := mercuryGRPrecession_real_enclosure
  constructor <;> nlinarith

/-- **Negative control: the first-order formula is not exact to `10⁻⁷`.**
    The mutant window `[GR, GR · (1 + 10⁻⁷)]` does not contain the exact
    advance. -/
theorem mercuryDarwin_exceeds_first_order :
    (mercuryGRPrecession_arcsec_per_century : ℝ) * (1 + 1 / 10 ^ 7) <
      mercuryDarwinAdvance_arcsec_per_century := by
  have h := mercuryDarwin_second_order_window.1
  obtain ⟨glo', _⟩ := mercuryGRPrecession_real_enclosure
  nlinarith


/-! ## Examples on concrete orbits -/

/-- A strong-field orbit, `M = 1`, `p = 10`, `e = 1/2` (inside the window
    `p > (6 + 2e)M = 7`): Darwin's constants are `L² = 400/27`, `E² = 14/15`. -/
example : darwinL2 1 10 (1 / 2) = 400 / 27 ∧ darwinE2 1 10 (1 / 2) = 14 / 15 := by
  unfold darwinL2 darwinE2; constructor <;> norm_num

/-- Binet's equation holds exactly on that strong-field orbit, at every azimuth. -/
example (φ : ℝ) :
    deriv (deriv (darwinOrbit 1 10 (1 / 2))) φ + darwinOrbit 1 10 (1 / 2) φ =
      1 / darwinL2 1 10 (1 / 2) + 3 * 1 * darwinOrbit 1 10 (1 / 2) φ ^ 2 :=
  darwinOrbit_binet_equation (by norm_num) (by norm_num) (by norm_num) (by norm_num) φ

/-- The third perihelion of the `M = 1`, `p = 100`, `e = 1/2` orbit sits at
    `φ = 3(2π + Δφ)`. -/
example : darwinOrbit 1 100 (1 / 2) (3 * (2 * π + darwinAdvance 1 100 (1 / 2))) =
    (1 + 1 / 2) / 100 :=
  (darwinOrbit_eq_perihelion_iff (by norm_num) (by norm_num) (by norm_num) (by norm_num) _).2
    ⟨3, by push_cast; ring⟩

/-- The advance bounds at `M = 1`, `p = 100`, `e = 1/2`. -/
example : 6 * π * 1 / 100 ≤ darwinAdvance 1 100 (1 / 2) ∧
    darwinAdvance 1 100 (1 / 2) ≤ 6 * π * 1 / 100 + 2 * π * ((6 + 2 * (1 / 2)) * 1 / 100) ^ 2 :=
  darwinAdvance_bounds (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- Flat space: no advance. -/
example : darwinAdvance 0 1 (1 / 2) = 0 := darwinAdvance_zero_mass 1 (1 / 2)

/-- `M > 0` does work in `darwinOrbit_two_pi_not_perihelion`: at `M = 0`,
    `p > 0`, `0 < e ≤ 1` the orbit is back at perihelion after `2π`. -/
example {p e : ℝ} (hp : 0 < p) (he0 : 0 < e) (he1 : e ≤ 1) :
    darwinOrbit 0 p e (2 * π) = (1 + e) / p :=
  (darwinOrbit_eq_perihelion_iff le_rfl he0 he1 (by simpa using hp) _).2
    ⟨1, by rw [darwinAdvance_zero_mass]; push_cast; ring⟩

/-- The Kepler-ellipse mutant fails at `M = 1`, `p = 100`, `e = 1/2` with
    Darwin's constants. -/
example : (-((1 / 2 : ℝ) * sin (π / 2)) / 100) ^ 2 ≠
    orbitRHS 1 (darwinE2 1 100 (1 / 2)) (darwinL2 1 100 (1 / 2)) (darwinU 100 (1 / 2) (π / 2)) *
      1 ^ 2 :=
  kepler_rate_fails_darwin_identity (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- The ellipse `u = (1 + cos φ/2)/100` solves the orbit equation for no
    choice of `E²`, `L²` at `M = 1`. -/
example : ¬ ∃ E2 L2 : ℝ, ∀ φ : ℝ,
    deriv (darwinU 100 (1 / 2)) φ ^ 2 = orbitRHS 1 E2 L2 (darwinU 100 (1 / 2) φ) := by
  rintro ⟨E2, L2, h⟩
  exact kepler_ellipse_not_schwarzschild_orbit (by norm_num) (by norm_num) 1 E2 L2 h

/-- The parabolic edge at `M = 1`, `p = 10`: `E² = 1`. -/
example : darwinE2 1 10 1 = 1 := darwinE2_eq_one_of_parabolic (by norm_num) (by norm_num)

#check @orbitRHS_darwin_factor
#check @darwin_identity
#check @hasDerivAt_darwinW
#check @darwinW_sq
#check @darwinOrbit_binet_equation
#check @darwinOrbit_first_integral
#check @darwinOrbit_add_period
#check @darwinOrbit_eq_perihelion_iff
#check @darwinAdvance_bounds
#check @darwinAdvance_second_order
#check @darwinAdvance_div_tendsto
#check @first_order_lt_darwinAdvance
#check @darwinOrbit_two_pi_not_perihelion
#check @constant_perihelion_spurious
#check @kepler_ellipse_not_schwarzschild_orbit
#check @kepler_rate_fails_darwin_identity
#check @circle_satisfies_first_integral
#check @darwinE2_eq_one_of_parabolic
#check @inv_sqrt_upper_bound_fails_outside_window
#check mercuryDarwin_mem_window
#check mercuryDarwin_in_node_band
#check mercuryDarwin_second_order_window
#check mercuryDarwin_second_order_arcsec
#check mercuryDarwin_exceeds_first_order

/-! ## Kernel-purity guards -/

assert_pure_kernel orbitRHS_darwin_factor
assert_pure_kernel orbitRHS_darwin_turning_points
assert_pure_kernel darwin_q_pos
assert_pure_kernel darwinL2_pos
assert_pure_kernel darwinE2_pos
assert_pure_kernel darwinE2_lt_one
assert_pure_kernel darwinE2_eq_one_of_parabolic
assert_pure_kernel darwinU_parabolic_pi
assert_pure_kernel darwin_semi_major_axis
assert_pure_kernel darwin_identity
assert_pure_kernel hasDerivAt_darwinU
assert_pure_kernel hasDerivAt_darwinY
assert_pure_kernel hasDerivAt_darwinU_eq_W_mul_rate
assert_pure_kernel binet_darwin_algebra
assert_pure_kernel hasDerivAt_darwinW
assert_pure_kernel darwinW_sq
assert_pure_kernel darwinY_nonneg
assert_pure_kernel darwinY_le
assert_pure_kernel darwinY_lt_one
assert_pure_kernel continuous_darwinY
assert_pure_kernel continuous_darwinRate
assert_pure_kernel darwinRate_pos
assert_pure_kernel one_le_darwinRate
assert_pure_kernel hasDerivAt_darwinAzimuth
assert_pure_kernel continuous_darwinAzimuth
assert_pure_kernel darwinAzimuth_zero
assert_pure_kernel darwinAzimuth_strictMono
assert_pure_kernel darwinRate_periodic
assert_pure_kernel darwinAzimuth_add_two_pi
assert_pure_kernel darwinAzimuth_int_mul
assert_pure_kernel darwinAzimuth_sub_self_monotone
assert_pure_kernel darwinAzimuth_surjective
assert_pure_kernel darwinAzimuth_darwinChi
assert_pure_kernel darwinChi_darwinAzimuth
assert_pure_kernel darwinChi_strictMono
assert_pure_kernel continuous_darwinChi
assert_pure_kernel hasDerivAt_darwinChi
assert_pure_kernel hasDerivAt_darwinOrbit
assert_pure_kernel hasDerivAt_darwinOrbitSlope
assert_pure_kernel darwinOrbit_binet_equation
assert_pure_kernel darwinOrbit_first_integral
assert_pure_kernel darwinChi_add_period
assert_pure_kernel darwinOrbit_add_period
assert_pure_kernel darwinOrbit_le_perihelion
assert_pure_kernel darwinOrbit_eq_perihelion_iff
assert_pure_kernel one_add_half_le_inv_sqrt
assert_pure_kernel one_add_half_lt_inv_sqrt
assert_pure_kernel inv_sqrt_le_one_add_half_add_sq
assert_pure_kernel second_order_le_inv_sqrt
assert_pure_kernel inv_sqrt_le_second_order_add_cube
assert_pure_kernel intervalIntegrable_darwinY
assert_pure_kernel integral_first_order
assert_pure_kernel integral_second_order
assert_pure_kernel darwinY_le_half
assert_pure_kernel darwinAdvance_bounds
assert_pure_kernel first_order_lt_darwinAdvance
assert_pure_kernel darwinAdvance_second_order
assert_pure_kernel darwinAdvance_div_tendsto
assert_pure_kernel darwinAdvance_zero_mass
assert_pure_kernel kepler_ellipse_not_schwarzschild_orbit
assert_pure_kernel kepler_rate_fails_darwin_identity
assert_pure_kernel circle_satisfies_first_integral
assert_pure_kernel inv_sqrt_upper_bound_fails_outside_window
assert_pure_kernel darwinOrbit_two_pi_not_perihelion
assert_pure_kernel constant_perihelion_spurious
assert_pure_kernel mercuryDarwinConversion_pos
assert_pure_kernel mercuryDarwin_hyps
assert_pure_kernel mercuryDarwin_first_order_eq
assert_pure_kernel mercuryDarwin_quadratic_term
assert_pure_kernel mercuryDarwin_mem_window
assert_pure_kernel mercuryGRPrecession_real_enclosure
assert_pure_kernel mercuryDarwin_in_node_band
assert_pure_kernel mercuryDarwin_second_order_terms
assert_pure_kernel mercuryDarwin_second_order_window
assert_pure_kernel mercuryDarwin_second_order_arcsec
assert_pure_kernel mercuryDarwin_exceeds_first_order

end PhysProof
