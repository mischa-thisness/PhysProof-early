/- @dashboard
id: peters_mathews_orbit_average
label: Peters–Mathews f(e) as an orbit average, and Ṗ_b from Kepler's energy–period law
domain: cosmology_gravity
phase: 10
difficulty: medium
blocks:
blockedBy: precision_gr_test, classical_and_pta_test
desc: Kepler-weighted average of P(φ) = (32/5)K·f(e), f = (1 + 73/24 e² + 37/96 e⁴)(1 − e²)^(−7/2).
relevance: Turns the transcribed f(e) behind the Hulse–Taylor Ṗ_b into a computed orbit average.
diffRationale: cos^k moments by Mathlib's reduction formula; an arctan primitive; rpow algebra.
ref: P. C. Peters & J. Mathews, Phys. Rev. 131, 435 (1963)
url: https://doi.org/10.1103/PhysRev.131.435
---
For a bound Keplerian orbit (G·M > 0, a > 0, e² < 1) the time average of the cited
Peters–Mathews instantaneous luminosity, taken with the Kepler weight dt/dφ = r²/h, equals
(32/5) G⁴ m₁² m₂² M / (a⁵ c⁵) · f(e), where f is the in-tree petersMathewsEnhancement
(1 + 73/24 e² + 37/96 e⁴)(1 − e²)^(−7/2). The angle integral behind it,
∫₀^{2π} (1 + e cos φ)² (12 (1 + e cos φ)² + e² sin² φ) dφ = 2π (12 + 73/2 e² + 37/8 e⁴),
holds for every real e. The weight integrates to the Kepler period. Differentiating the Kepler
binding energy E(P) = −G m₁ m₂ / (2 a(P)) and imposing dE/dt = −⟨L⟩ gives exactly the in-tree
petersMathewsPbdot with T☉ = G M☉ / c³ (an iff). The instantaneous luminosity, Kepler's laws
and the energy balance are cited inputs, not derived.
-/

/- PLAIN
A pulsar on a stretched orbit sends out most of its gravitational waves while it whips past its
partner, and very little while it drifts at the far end. To get the average output you cannot
simply average over the angle around the orbit, because the star does not spend equal time at
every angle: Kepler's second law says it sweeps equal areas in equal times, so it rushes through
the close passage. This file weights each angle by the time actually spent there and adds up the
output exactly. The famous eccentricity factor f(e) = (1 + 73/24 e² + 37/96 e⁴)/(1 − e²)^(7/2),
which makes the Hulse–Taylor pulsar radiate about twelve times more than a circular orbit with
the same period would, comes out of that sum. At the pulsar's eccentricity the polynomial alone
is about 2.2; the power of (1 − e²) supplies the other factor of about 5.4. Averaging by angle
alone gives a larger, wrong answer, and the file proves that too. Then the energy lost per orbit
is turned into the rate at which the orbital period shrinks, using Kepler's rule linking the
energy of an orbit to its period.
confidence: 78
breaks: The output formula, Kepler's laws and the energy-loss balance are cited, not derived here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6">
  <ellipse cx="46" cy="40" rx="30" ry="18" stroke="var(--text2)"/>
  <circle cx="22" cy="40" r="4" stroke="var(--amber)" fill="var(--amber)" fill-opacity="0.3"/>
  <path d="M16 31 C 12 36, 12 44, 16 49" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M70 34 C 73 37, 73 43, 70 46" stroke="var(--green)" stroke-width="0.8"/>
  <text x="6" y="66" font-size="8" fill="var(--text2)" stroke="none">fast, loud</text>
  <text x="56" y="66" font-size="8" fill="var(--text2)" stroke="none">slow</text>
</svg>
-/

/- REFERENCES
PAPER: P. C. Peters & J. Mathews, Phys. Rev. 131, 435 (1963)
  url: https://doi.org/10.1103/PhysRev.131.435
  doi: 10.1103/PhysRev.131.435
  "Cited for the instantaneous quadrupole luminosity of a Keplerian binary (their Eq. 15) and"
  "its orbit average with f(e) (their Eq. 16). The equation numbers are as quoted by Mead 2015,"
  "Eqs. 41-44; the original paper was not read in this session."

PAPER: C. Mead, "Gravitational Waves in G4v", arXiv:1503.04866v1 (2015)
  url: https://arxiv.org/abs/1503.04866
  arxiv: 1503.04866
  "Secondary source only: quotes Peters & Mathews Eqs. 15 and 16 and the Kepler rate"
  "dψ/dt = sqrt(G M a (1 - e²)) / r² (its Eqs. 35, 36, 41, 42, 44). PDF fetched in session 1062,"
  "sha256 eee9a9eb3d8c125742e6812ddd46638832a517d69a900cc136164fd0363115f8. Its own G4v"
  "theory plays no role here."

PAPER: J. M. Weisberg & Y. Huang, ApJ 829, 55 (2016)
  url: https://doi.org/10.3847/0004-637X/829/1/55
  doi: 10.3847/0004-637X/829/1/55
  "Eq. 22, the Ṗ_b formula encoded as petersMathewsPbdot in HulseTaylorPetersMathews."
-/

import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import PhysProof.Validation.CosmologyGravity.HulseTaylorPetersMathews
import PhysProof.Util.AssertPureKernel

/-!
# The Peters–Mathews factor `f(e)` as an orbit average, and `Ṗ_b` from Kepler

`HulseTaylorPetersMathews` transcribes the eccentricity enhancement
`f(e) = (1 + 73/24 e² + 37/96 e⁴) / (1 − e²)^(7/2)` and the period derivative
`Ṗ_b = −(192π/5) T_⊙^(5/3) (P_b/2π)^(−5/3) f(e) m₁ m₂ (m₁+m₂)^(−1/3)` from WH2016 Eq. 22, with
the note "Cited, not derived from the field equations". This file computes both from cited
inputs one level lower: the instantaneous quadrupole luminosity of a Keplerian binary
(Peters & Mathews 1963, Eq. 15), Newtonian Kepler orbits, and, for `Ṗ_b` only, the
orbit-averaged energy balance `dE/dt = −⟨L⟩`.

## The mechanism

On the relative orbit `r(φ) = a(1 − e²)/(1 + e cos φ)` the cited luminosity is

    P(φ) = (32/5) K (1 − e²)⁻⁵ (1 + e cos φ)⁴ ((1 + e cos φ)² + e²/12 · sin² φ),

with `K = G⁴ m₁² m₂² (m₁+m₂)/(a⁵ c⁵)`. Kepler's second law, `dφ/dt = h/r²` with
`h = √(G M a (1 − e²))`, turns a time average over one period `T = 2π √(a³/GM)` into the angle
integral `(1/T) ∫₀^{2π} P(φ) (r²/h) dφ`. The key identity `h · √(a³/GM) = a² √(1 − e²)` makes
the weight `r²/h = (T/2π) (1 − e²)^(3/2) / (1 + e cos φ)²`. The weight cancels two powers of
`1 + e cos φ` in `P`, leaving a quartic in `cos φ` (after `sin² = 1 − cos²`), which the moments
`∫₀^{2π} cos^k = 2π, 0, π, 0, 3π/4` integrate. The power `(1 − e²)^(−7/2)` in `f` is the
`(1 − e²)⁻⁵` of `P` times the `(1 − e²)^(3/2)` of the clock.

For `Ṗ_b`, Kepler's third law gives `a(P)³ = G M (P/2π)²`, and the binding energy
`E(P) = −G m₁ m₂ / (2 a(P))` has `E'(P) = G m₁ m₂ / (3 a P) > 0`. The energy balance
`d/dt E(P(t)) = −⟨L⟩` (the chain rule) then fixes `Ṗ = −⟨L⟩ / E'(P)`. Writing `G M☉`, `m₁+m₂`
and `P/2π` as cubes of their cube roots turns the result into WH2016 Eq. 22 with
`T_⊙ = G M☉ / c³`.

## What is proved (pure kernel, no `sorry`)

* `integral_cos_pow_moments`: `∫₀^{2π} cos^k φ dφ` for `k = 1, …, 6` is
  `0, π, 0, 3π/4, 0, 5π/8` (`k = 0` gives `2π`, inside `integral_cos_poly`). Every case is a
  corollary of Mathlib's reduction formula `integral_cos_pow` (or `integral_cos` for `k = 1`).
  `integral_cos_poly` integrates any polynomial of degree at most 6 in `cos φ`.
* `petersMathews_angle_integral`: for every real `e`,
  `∫₀^{2π} (1 + e cos φ)² (12 (1 + e cos φ)² + e² sin² φ) dφ = 2π (12 + 73/2 e² + 37/8 e⁴)`.
  The coefficient `73/2` is `1` from the `e² sin² φ` term plus `71/2` from the `cos² φ` moment.
* `keplerTimeWeight_eq`, `keplerTimeWeight_integral`: for `GM > 0`, `a > 0`, `e² < 1`,
  `r²/h = √(a³/GM) (1 − e²)^(3/2) / (1 + e cos φ)²`, and `∫₀^{2π} r²/h dφ = 2π √(a³/GM)`,
  the Kepler period. So the weight `(r²/h)/T` integrates to one over a turn.
  The latter rests on `integral_inv_one_add_mul_cos_sq`:
  `∫₀^{2π} dφ / (1 + e cos φ)² = 2π / ((1 − e²) √(1 − e²))` for `e² < 1`.
* `orbitAverageLuminosity_eq` (main result): for `G (m₁+m₂) > 0`, `a > 0`, `e² < 1` and every
  real `c` (the identity is algebraic in `c`; physically `c > 0`), the Kepler-weighted
  average of `petersMathewsLuminosity` equals
  `(32/5) · G⁴ m₁² m₂² (m₁+m₂)/(a⁵ c⁵) · petersMathewsEnhancement e`.
* `keplerPeriod_keplerSemiMajorAxis`: the semi-major axis that Kepler's third law assigns to
  the period `P > 0` has Kepler period `P`.
* `hasDerivAt_keplerOrbitalEnergy`: `E'(P) = G m₁ m₂ / (3 a(P) P)` for `G M > 0`, `P > 0`.
* `pbdot_iff_energy_balance`: for `G, c, M☉, m₁, m₂ > 0`, `e² < 1`, `P(t) > 0` and
  `HasDerivAt P Ṗ t`: `d/dt E(P(t)) = −⟨L⟩` at `t`, with `⟨L⟩` evaluated at `a(P(t))` and the
  eccentricity `e` at time `t`, holds if and only if
  `Ṗ = petersMathewsPbdot (G M☉ / c³) (P t) e m₁ m₂`. The masses enter as `M☉ m₁`, `M☉ m₂`
  (so `m₁, m₂` are in solar masses), and `T_⊙ = G M☉ / c³` is derived, not assumed.
* `hulseTaylor_energyBalance_pbdot_mem`: in geometric units (`G = c = 1`, `M☉ = T_⊙` in
  seconds) at the WH2016 period, eccentricity and in-tree derived masses, the energy balance
  forces `Ṗ = hulseTaylorPbdotGR ∈ (−2.4026303, −2.4026301) × 10⁻¹²`. An `example` shows the
  balance is satisfiable there (it holds for `P(s) = P_b + s · hulseTaylorPbdotGR`).

## Controls (kernel-checked)

* `petersMathews_angle_integral_ne_mutant`: for every `e ≠ 0` the angle integral is not
  `24π (1 + 73/12 e² + 37/96 e⁴)`, the value a doubled `73/24` would need.
* `hulseTaylor_mutant_enhancement_gt`: with `73/12` in place of `73/24`, the factor at the
  WH2016 eccentricity exceeds `18`, above the upper edge `11.8568366881705` of
  `hulseTaylor_enhancement_bounds` (`f ≈ 11.857`).
* `orbitAverageLuminosity_lt_angleAverage`: dropping the Kepler weight changes the answer. For
  `G, c, m₁, m₂, a > 0`, `e ≠ 0`, `e² < 1`, the uniform-in-angle average
  `(1/2π) ∫₀^{2π} P(φ) dφ` is strictly larger than the time average. It uses
  `uniform_angle_integral`: `∫₀^{2π} (1 + e cos φ)⁴ (12 (1 + e cos φ)² + e² sin² φ) dφ =
  2π (12 + 181/2 e² + 273/4 e⁴ + 61/16 e⁶)`.
* An `example`: at `e = 0` the average is `(32/5) K`, the circular-orbit value (`f(0) = 1`).

## What is cited, not derived

* The instantaneous luminosity `petersMathewsLuminosity` (Peters & Mathews 1963, Eq. 15, the
  quadrupole formula evaluated on a Keplerian orbit). It enters as a definition. Nothing here
  derives it from the quadrupole formula or from the field equations.
* Newtonian two-body mechanics: the orbit `r(φ)`, `dφ/dt = h/r²` (Kepler's second law), the
  period `2π √(a³/GM)` and the binding energy `−G m₁ m₂/(2a)`. They enter as definitions.
  That the time average `(1/T) ∫₀^T L dt` equals the angle integral with the weight `r²/h` is
  the change of variables `t ↦ φ(t)`. It is not formalised as an integral over time here; the
  kernel checks only that the weight integrates to `T`.
* The orbit-averaged energy balance `dE/dt = −⟨L⟩` (adiabatic inspiral). It is a hypothesis of
  `pbdot_iff_energy_balance`, not a theorem. The eccentricity also evolves under radiation
  reaction (Peters 1964, named for context only, not read or used here), but `E` depends on
  `a` alone, so `ė` does not enter `Ṗ`.
* Equation numbers of Peters & Mathews 1963 are as quoted by Mead (2015), arXiv:1503.04866v1,
  Eqs. 41–44. The original Phys. Rev. paper was not read in this session.

## Scope limits

* Leading-order (quadrupole) radiation reaction on Newtonian orbits. No post-Newtonian
  corrections to the orbit or to the flux.
* `e² < 1` is the bound-orbit domain. The formulas allow `e < 0`, which describes the same orbit
  with the periastron at `φ = π`; the physical eccentricity is `e ≥ 0`.
* Units: `G`, `c`, `M☉` are positive reals in any consistent system; no dimension types are
  attached. Central values only; no uncertainty is propagated. No `TestablePrediction` or
  measurement is registered; the Hulse–Taylor numbers are memberships inherited from
  `HulseTaylorPetersMathews`.

Provenance: session 1062, task `claude-peters-mathews-orbit-average-2026-11-19`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

noncomputable section

namespace PhysProof.PetersMathewsOrbitAverage

open PhysProof PhysProof.PetersMathews Real

/-! ## 1. Trigonometric moments over a full turn -/

/-- `∫₀^{2π} cos^k φ dφ` for `k = 1, …, 6`: `0, π, 0, 3π/4, 0, 5π/8`. Each value follows from
    Mathlib's reduction formula `integral_cos_pow`, with `sin 0 = sin 2π = 0`. -/
theorem integral_cos_pow_moments :
    (∫ φ in (0 : ℝ)..2 * π, cos φ) = 0 ∧
      (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 2) = π ∧
      (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 3) = 0 ∧
      (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 4) = 3 * π / 4 ∧
      (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 5) = 0 ∧
      (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 6) = 5 * π / 8 := by
  have hrec : ∀ n : ℕ, (∫ φ in (0 : ℝ)..2 * π, cos φ ^ (n + 2)) =
      (n + 1) / (n + 2) * ∫ φ in (0 : ℝ)..2 * π, cos φ ^ n := by
    intro n
    rw [integral_cos_pow]
    simp
  have h1 : (∫ φ in (0 : ℝ)..2 * π, cos φ) = 0 := by simp [integral_cos]
  have h0 : (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 0) = 2 * π := by simp
  have h2 : (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 2) = π := by
    rw [hrec 0, h0]; norm_num; ring
  have h3 : (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 3) = 0 := by
    rw [hrec 1]; simp only [pow_one, h1]; ring
  have h4 : (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 4) = 3 * π / 4 := by
    rw [hrec 2, h2]; norm_num; ring
  have h5 : (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 5) = 0 := by
    rw [hrec 3, h3]; ring
  have h6 : (∫ φ in (0 : ℝ)..2 * π, cos φ ^ 6) = 5 * π / 8 := by
    rw [hrec 4, h4]; norm_num; ring
  exact ⟨h1, h2, h3, h4, h5, h6⟩

/-- The full-turn integral of a polynomial of degree at most 6 in `cos φ`: only the even
    moments survive, `2π a₀ + π a₂ + (3π/4) a₄ + (5π/8) a₆`. -/
theorem integral_cos_poly (a0 a1 a2 a3 a4 a5 a6 : ℝ) :
    (∫ φ in (0 : ℝ)..2 * π, (a0 + a1 * cos φ + a2 * cos φ ^ 2 + a3 * cos φ ^ 3 +
      a4 * cos φ ^ 4 + a5 * cos φ ^ 5 + a6 * cos φ ^ 6)) =
      2 * π * a0 + π * a2 + 3 * π / 4 * a4 + 5 * π / 8 * a6 := by
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := integral_cos_pow_moments
  rw [intervalIntegral.integral_add, intervalIntegral.integral_add,
    intervalIntegral.integral_add, intervalIntegral.integral_add,
    intervalIntegral.integral_add, intervalIntegral.integral_add]
  · simp only [intervalIntegral.integral_const_mul, intervalIntegral.integral_const,
      smul_eq_mul, h1, h2, h3, h4, h5, h6]
    ring
  all_goals (apply Continuous.intervalIntegrable; fun_prop)

/-! ## 2. The Peters–Mathews angle integral -/

/-- **The Peters–Mathews angle integral.** For every real `e`,
    `∫₀^{2π} (1 + e cos φ)² (12 (1 + e cos φ)² + e² sin² φ) dφ = 2π (12 + 73/2 e² + 37/8 e⁴)`,
    i.e. `24π (1 + 73/24 e² + 37/96 e⁴)`. After `sin² = 1 − cos²` the integrand is
    `(12 + e²) + (48e + 2e³) c + (71e² + e⁴) c² + 46e³ c³ + 11e⁴ c⁴` with `c = cos φ`. -/
theorem petersMathews_angle_integral (e : ℝ) :
    (∫ φ in (0 : ℝ)..2 * π,
      (1 + e * cos φ) ^ 2 * (12 * (1 + e * cos φ) ^ 2 + e ^ 2 * sin φ ^ 2)) =
      2 * π * (12 + 73 / 2 * e ^ 2 + 37 / 8 * e ^ 4) := by
  have hpt : ∀ φ : ℝ,
      (1 + e * cos φ) ^ 2 * (12 * (1 + e * cos φ) ^ 2 + e ^ 2 * sin φ ^ 2) =
        (12 + e ^ 2) + (48 * e + 2 * e ^ 3) * cos φ + (71 * e ^ 2 + e ^ 4) * cos φ ^ 2 +
          46 * e ^ 3 * cos φ ^ 3 + 11 * e ^ 4 * cos φ ^ 4 + 0 * cos φ ^ 5 +
          0 * cos φ ^ 6 := by
    intro φ
    rw [sin_sq]
    ring
  rw [intervalIntegral.integral_congr (fun φ _ => hpt φ), integral_cos_poly]
  ring

/-- The same integrand without the Kepler weight's two cancelled powers: for every real `e`,
    `∫₀^{2π} (1 + e cos φ)⁴ (12 (1 + e cos φ)² + e² sin² φ) dφ =
    2π (12 + 181/2 e² + 273/4 e⁴ + 61/16 e⁶)`. Used by the uniform-angle control. -/
theorem uniform_angle_integral (e : ℝ) :
    (∫ φ in (0 : ℝ)..2 * π,
      (1 + e * cos φ) ^ 4 * (12 * (1 + e * cos φ) ^ 2 + e ^ 2 * sin φ ^ 2)) =
      2 * π * (12 + 181 / 2 * e ^ 2 + 273 / 4 * e ^ 4 + 61 / 16 * e ^ 6) := by
  have hpt : ∀ φ : ℝ,
      (1 + e * cos φ) ^ 4 * (12 * (1 + e * cos φ) ^ 2 + e ^ 2 * sin φ ^ 2) =
        (12 + e ^ 2) + (72 * e + 4 * e ^ 3) * cos φ + (179 * e ^ 2 + 6 * e ^ 4) * cos φ ^ 2 +
          (236 * e ^ 3 + 4 * e ^ 5) * cos φ ^ 3 + (174 * e ^ 4 + e ^ 6) * cos φ ^ 4 +
          68 * e ^ 5 * cos φ ^ 5 + 11 * e ^ 6 * cos φ ^ 6 := by
    intro φ
    rw [sin_sq]
    ring
  rw [intervalIntegral.integral_congr (fun φ _ => hpt φ), integral_cos_poly]
  ring

/-! ## 3. Kepler orbits and the orbit average

Cited Newtonian two-body mechanics, as definitions. `GM` stands for `G (m₁ + m₂)`, `φ` is the
true anomaly measured from periastron, and `a` is the semi-major axis of the relative orbit. -/

/-- Relative separation on a Kepler ellipse: `r(φ) = a (1 − e²) / (1 + e cos φ)`. -/
def keplerRadius (a e φ : ℝ) : ℝ := a * (1 - e ^ 2) / (1 + e * cos φ)

/-- Specific angular momentum of the relative orbit: `h = √(GM a (1 − e²))`. -/
def keplerAngularMomentum (GM a e : ℝ) : ℝ := √(GM * a * (1 - e ^ 2))

/-- The Kepler weight `dt/dφ = r²/h`, the reciprocal of Kepler's second law `dφ/dt = h/r²`. -/
def keplerTimeWeight (GM a e φ : ℝ) : ℝ :=
  keplerRadius a e φ ^ 2 / keplerAngularMomentum GM a e

/-- Kepler's third law: the period `T = 2π √(a³/GM)`. -/
def keplerPeriod (GM a : ℝ) : ℝ := 2 * π * √(a ^ 3 / GM)

/-- **Cited instantaneous luminosity** (Peters & Mathews 1963, Eq. 15, numbering as quoted by
    Mead 2015): at true anomaly `φ`,
    `P(φ) = (32/5) G⁴ m₁² m₂² (m₁+m₂) / (a⁵ c⁵ (1 − e²)⁵) · (1 + e cos φ)⁴ ·
    ((1 + e cos φ)² + e²/12 · sin² φ)`. A definition, not derived here. -/
def petersMathewsLuminosity (G c m1 m2 a e φ : ℝ) : ℝ :=
  32 / 5 * G ^ 4 * m1 ^ 2 * m2 ^ 2 * (m1 + m2) / (a ^ 5 * c ^ 5 * (1 - e ^ 2) ^ 5) *
    (1 + e * cos φ) ^ 4 * ((1 + e * cos φ) ^ 2 + e ^ 2 / 12 * sin φ ^ 2)

/-- The time average of the luminosity over one orbit, written with the Kepler weight:
    `⟨P⟩ = (1/T) ∫₀^{2π} P(φ) (r²/h) dφ`, with `GM = G (m₁ + m₂)`. -/
def orbitAverageLuminosity (G c m1 m2 a e : ℝ) : ℝ :=
  (∫ φ in (0 : ℝ)..2 * π,
      petersMathewsLuminosity G c m1 m2 a e φ * keplerTimeWeight (G * (m1 + m2)) a e φ) /
    keplerPeriod (G * (m1 + m2)) a

/-- On a bound orbit the denominator `1 + e cos φ` is positive: `e² < 1` gives
    `|e cos φ| < 1`. -/
theorem one_add_mul_cos_pos {e : ℝ} (he : e ^ 2 < 1) (φ : ℝ) : 0 < 1 + e * cos φ := by
  by_contra h
  have h' := not_lt.mp h
  have hc := cos_sq_le_one φ
  nlinarith [mul_nonneg (sq_nonneg e) (sub_nonneg.2 hc)]

/-- **The Kepler weight in closed form.** For `GM > 0`, `a > 0`, `e² < 1`:
    `r²/h = √(a³/GM) (1 − e²) √(1 − e²) / (1 + e cos φ)²`, which is
    `(T/2π) (1 − e²)^(3/2) / (1 + e cos φ)²`. The hinge is `h · √(a³/GM) = a² √(1 − e²)`. -/
theorem keplerTimeWeight_eq {GM a e : ℝ} (hGM : 0 < GM) (ha : 0 < a) (he : e ^ 2 < 1)
    (φ : ℝ) :
    keplerTimeWeight GM a e φ =
      √(a ^ 3 / GM) * ((1 - e ^ 2) * √(1 - e ^ 2)) / (1 + e * cos φ) ^ 2 := by
  have h1 : 0 < 1 - e ^ 2 := by linarith
  have hu := one_add_mul_cos_pos he φ
  have hh : keplerAngularMomentum GM a e * √(a ^ 3 / GM) = a ^ 2 * √(1 - e ^ 2) := by
    unfold keplerAngularMomentum
    rw [← Real.sqrt_mul (by positivity),
      show GM * a * (1 - e ^ 2) * (a ^ 3 / GM) = (a ^ 2) ^ 2 * (1 - e ^ 2) by
        field_simp,
      Real.sqrt_mul (by positivity), Real.sqrt_sq (by positivity)]
  have hhpos : 0 < keplerAngularMomentum GM a e := by
    unfold keplerAngularMomentum; positivity
  have hw : √(1 - e ^ 2) ^ 2 = 1 - e ^ 2 := Real.sq_sqrt h1.le
  unfold keplerTimeWeight keplerRadius
  rw [div_eq_div_iff (by positivity) (by positivity)]
  field_simp
  linear_combination (-a ^ 2) * hw - √(1 - e ^ 2) * hh

/-- `∫₀^{2π} dφ / (1 + e cos φ)² = 2π / ((1 − e²) √(1 − e²))` for `e² < 1`. The primitive
    `(1 − e²)⁻¹ ((φ − 2 arctan(β sin φ / (1 + β cos φ))) / √(1 − e²) − e sin φ / (1 + e cos φ))`
    with `β = e / (1 + √(1 − e²))` is smooth on all of `ℝ` (`β² < 1`), unlike the
    half-angle form with `tan(φ/2)`. -/
theorem integral_inv_one_add_mul_cos_sq {e : ℝ} (he : e ^ 2 < 1) :
    (∫ φ in (0 : ℝ)..2 * π, 1 / (1 + e * cos φ) ^ 2) =
      2 * π / ((1 - e ^ 2) * √(1 - e ^ 2)) := by
  have h1 : 0 < 1 - e ^ 2 := by linarith
  set s := √(1 - e ^ 2) with hsdef
  have hs : 0 < s := by positivity
  have hs2 : s ^ 2 = 1 - e ^ 2 := Real.sq_sqrt h1.le
  set β := e / (1 + s) with hβdef
  have hb1 : 1 - β ^ 2 = s * (1 + β ^ 2) := by
    rw [hβdef]
    field_simp
    linear_combination (-(1 + s)) * hs2
  have hb2 : (1 - β ^ 2) * e = 2 * β * s := by
    rw [hβdef]
    field_simp
    linear_combination (-e) * hs2
  have hβ1 : β ^ 2 < 1 := by
    rw [hβdef, div_pow, div_lt_one (by positivity)]
    nlinarith
  have hquot : ∀ b : ℝ, b ^ 2 < 1 → ∀ φ : ℝ,
      HasDerivAt (fun x => b * sin x / (1 + b * cos x))
        (b * (cos φ + b) / (1 + b * cos φ) ^ 2) φ := by
    intro b hb φ
    have hne : 1 + b * cos φ ≠ 0 := (one_add_mul_cos_pos hb φ).ne'
    have := ((hasDerivAt_sin φ).const_mul b).div
      (((hasDerivAt_cos φ).const_mul b).const_add 1) hne
    convert this using 1
    congr 1
    linear_combination (-b ^ 2) * sin_sq_add_cos_sq φ
  have hderiv : ∀ φ : ℝ, HasDerivAt
      (fun x => 1 / (1 - e ^ 2) *
        ((x - 2 * arctan (β * sin x / (1 + β * cos x))) / s - e * sin x / (1 + e * cos x)))
      (1 / (1 + e * cos φ) ^ 2) φ := by
    intro φ
    have hu := hquot β hβ1 φ
    have hbpos := one_add_mul_cos_pos hβ1 φ
    have hepos := one_add_mul_cos_pos he φ
    have hden : 0 < 1 + 2 * β * cos φ + β ^ 2 := by
      nlinarith [mul_pos hbpos hbpos,
        mul_nonneg (sq_nonneg β) (sub_nonneg.2 (cos_sq_le_one φ))]
    have hq : 1 + (β * sin φ / (1 + β * cos φ)) ^ 2 =
        (1 + 2 * β * cos φ + β ^ 2) / (1 + β * cos φ) ^ 2 := by
      have hnum : (1 + β * cos φ) ^ 2 + (β * sin φ) ^ 2 = 1 + 2 * β * cos φ + β ^ 2 := by
        linear_combination β ^ 2 * sin_sq_add_cos_sq φ
      rw [← hnum]
      field_simp
    have harc : HasDerivAt (fun x => arctan (β * sin x / (1 + β * cos x)))
        (β * (cos φ + β) / (1 + 2 * β * cos φ + β ^ 2)) φ := by
      convert hu.arctan using 1
      rw [hq]
      field_simp
    have hmain := ((((hasDerivAt_id φ).sub (harc.const_mul 2)).div_const s).sub
      (hquot e he φ)).const_mul (1 / (1 - e ^ 2))
    have hi : (1 - 2 * (β * (cos φ + β) / (1 + 2 * β * cos φ + β ^ 2))) / s =
        1 / (1 + e * cos φ) := by
      rw [div_eq_div_iff hs.ne' hepos.ne']
      field_simp
      linear_combination hb1 + cos φ * hb2
    convert hmain using 1
    · funext x
      simp only [Pi.sub_apply, id]
    · rw [hi]
      field_simp
      ring
  have hcont : Continuous fun φ : ℝ => 1 / (1 + e * cos φ) ^ 2 :=
    continuous_const.div (by fun_prop) (fun φ => (pow_pos (one_add_mul_cos_pos he φ) 2).ne')
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun φ _ => hderiv φ)
    (hcont.intervalIntegrable _ _)]
  simp
  field_simp

/-- **The Kepler weight integrates to the period.** For `GM > 0`, `a > 0`, `e² < 1`,
    `∫₀^{2π} r²/h dφ = 2π √(a³/GM)`: Kepler's second law and the third-law period agree, so
    `orbitAverageLuminosity` divides by the total weight. -/
theorem keplerTimeWeight_integral {GM a e : ℝ} (hGM : 0 < GM) (ha : 0 < a)
    (he : e ^ 2 < 1) :
    (∫ φ in (0 : ℝ)..2 * π, keplerTimeWeight GM a e φ) = keplerPeriod GM a := by
  have h1 : 0 < 1 - e ^ 2 := by linarith
  have hpt : ∀ φ : ℝ, keplerTimeWeight GM a e φ =
      √(a ^ 3 / GM) * ((1 - e ^ 2) * √(1 - e ^ 2)) * (1 / (1 + e * cos φ) ^ 2) := by
    intro φ
    rw [keplerTimeWeight_eq hGM ha he φ]
    ring
  rw [intervalIntegral.integral_congr (fun φ _ => hpt φ), intervalIntegral.integral_const_mul,
    integral_inv_one_add_mul_cos_sq he]
  unfold keplerPeriod
  have hw : 0 < √(1 - e ^ 2) := by positivity
  field_simp

/-- **The Peters–Mathews factor as an orbit average (main result).** For `G (m₁+m₂) > 0`,
    `a > 0` and `e² < 1` (a bound orbit), and every real `c`, the Kepler-weighted time average
    of the cited instantaneous luminosity is
    `(32/5) · G⁴ m₁² m₂² (m₁+m₂)/(a⁵ c⁵) · petersMathewsEnhancement e`, the in-tree
    `f(e) = (1 + 73/24 e² + 37/96 e⁴)/(1 − e²)^(7/2)`. -/
theorem orbitAverageLuminosity_eq {G c m1 m2 a e : ℝ} (hGM : 0 < G * (m1 + m2))
    (ha : 0 < a) (he : e ^ 2 < 1) :
    orbitAverageLuminosity G c m1 m2 a e =
      32 / 5 * (G ^ 4 * m1 ^ 2 * m2 ^ 2 * (m1 + m2) / (a ^ 5 * c ^ 5)) *
        petersMathewsEnhancement e := by
  have h1 : 0 < 1 - e ^ 2 := by linarith
  set K := G ^ 4 * m1 ^ 2 * m2 ^ 2 * (m1 + m2) / (a ^ 5 * c ^ 5) with hK
  set q := √(a ^ 3 / (G * (m1 + m2))) with hq
  set w := √(1 - e ^ 2) with hw
  have hqpos : 0 < q := by rw [hq]; positivity
  have hwpos : 0 < w := by rw [hw]; positivity
  have hw2 : w ^ 2 = 1 - e ^ 2 := Real.sq_sqrt h1.le
  have hpt : ∀ φ : ℝ, petersMathewsLuminosity G c m1 m2 a e φ *
      keplerTimeWeight (G * (m1 + m2)) a e φ =
      (8 / 15 * K * q * w / (1 - e ^ 2) ^ 4) *
        ((1 + e * cos φ) ^ 2 * (12 * (1 + e * cos φ) ^ 2 + e ^ 2 * sin φ ^ 2)) := by
    intro φ
    have hu := one_add_mul_cos_pos he φ
    rw [keplerTimeWeight_eq hGM ha he φ]
    unfold petersMathewsLuminosity
    rw [hK]
    field_simp
    ring
  unfold orbitAverageLuminosity keplerPeriod
  rw [intervalIntegral.integral_congr (fun φ _ => hpt φ), intervalIntegral.integral_const_mul,
    petersMathews_angle_integral, petersMathewsEnhancement_eq_sqrt he, ← hq, ← hw]
  field_simp
  rw [hw2]
  ring

/-! ## 4. `Ṗ_b` from Kepler's energy–period relation -/

/-- `(y^(1/3))^k = y^(k/3)` for `y ≥ 0`. -/
theorem rpow_third_pow {y : ℝ} (hy : 0 ≤ y) (k : ℕ) :
    (y ^ (1 / 3 : ℝ)) ^ k = y ^ ((k : ℝ) / 3) := by
  rw [← Real.rpow_natCast, ← Real.rpow_mul hy]
  ring_nf

/-- Kepler's third law solved for the semi-major axis: `a(P) = (GM (P/2π)²)^(1/3)`. -/
def keplerSemiMajorAxis (GM Pb : ℝ) : ℝ := (GM * (Pb / (2 * π)) ^ 2) ^ (1 / 3 : ℝ)

theorem keplerSemiMajorAxis_cube {GM Pb : ℝ} (hGM : 0 ≤ GM) :
    keplerSemiMajorAxis GM Pb ^ 3 = GM * (Pb / (2 * π)) ^ 2 := by
  unfold keplerSemiMajorAxis
  rw [rpow_third_pow (by positivity)]
  norm_num

/-- The semi-major axis that Kepler's third law assigns to the period `P > 0` has Kepler
    period `P` (for `GM > 0`). -/
theorem keplerPeriod_keplerSemiMajorAxis {GM Pb : ℝ} (hGM : 0 < GM) (hPb : 0 < Pb) :
    keplerPeriod GM (keplerSemiMajorAxis GM Pb) = Pb := by
  unfold keplerPeriod
  rw [keplerSemiMajorAxis_cube hGM.le,
    show GM * (Pb / (2 * π)) ^ 2 / GM = (Pb / (2 * π)) ^ 2 by field_simp,
    Real.sqrt_sq (by positivity)]
  field_simp

/-- Newtonian binding energy of the binary as a function of its period:
    `E(P) = −G m₁ m₂ / (2 a(P))` with `a(P)` from Kepler's third law (cited). -/
def keplerOrbitalEnergy (G m1 m2 Pb : ℝ) : ℝ :=
  -(G * m1 * m2) / (2 * keplerSemiMajorAxis (G * (m1 + m2)) Pb)

/-- Kepler's energy–period relation, differentiated: for `G (m₁+m₂) > 0` and `P > 0`,
    `E'(P) = G m₁ m₂ / (3 a(P) P)`. -/
theorem hasDerivAt_keplerOrbitalEnergy {G m1 m2 Pb : ℝ} (hGM : 0 < G * (m1 + m2))
    (hPb : 0 < Pb) :
    HasDerivAt (keplerOrbitalEnergy G m1 m2)
      (G * m1 * m2 / (3 * keplerSemiMajorAxis (G * (m1 + m2)) Pb * Pb)) Pb := by
  set μ := G * (m1 + m2) with hμ
  have hf : HasDerivAt (fun P : ℝ => μ * (P / (2 * π)) ^ 2)
      (μ * (2 * (Pb / (2 * π)) * (1 / (2 * π)))) Pb := by
    have := (((hasDerivAt_id Pb).div_const (2 * π)).pow 2).const_mul μ
    convert this using 1
    · funext y
      simp
    · simp only [id, Nat.cast_ofNat]
      ring
  have hfpos : 0 < μ * (Pb / (2 * π)) ^ 2 := by positivity
  have ha := hf.rpow_const (p := 1 / 3) (Or.inl hfpos.ne')
  have hE := (hasDerivAt_const Pb (-(G * m1 * m2))).div (ha.const_mul 2)
    (by positivity)
  have hfun : keplerOrbitalEnergy G m1 m2 =
      fun P => -(G * m1 * m2) / (2 * (μ * (P / (2 * π)) ^ 2) ^ (1 / 3 : ℝ)) := by
    funext P; rfl
  rw [hfun]
  convert hE using 1
  have hapos : 0 < (μ * (Pb / (2 * π)) ^ 2) ^ (1 / 3 : ℝ) := by positivity
  have hdef : keplerSemiMajorAxis μ Pb = (μ * (Pb / (2 * π)) ^ 2) ^ (1 / 3 : ℝ) := rfl
  rw [Real.rpow_sub hfpos, Real.rpow_one, hdef]
  field_simp
  ring

/-- **`Ṗ_b` from the orbit-averaged energy balance.** Let `G, c, M☉ > 0`, masses
    `m₁, m₂ > 0` in solar masses (physical masses `M☉ m₁`, `M☉ m₂`), `e² < 1`, and let the
    period `P` be differentiable at `t` with `P t > 0` and derivative `Ṗ`. Then the balance
    `d/dt E(P(t)) = −⟨L⟩`, with `⟨L⟩ = orbitAverageLuminosity` at `a(P(t))` and the
    eccentricity `e` at time `t`, holds if and only if
    `Ṗ = petersMathewsPbdot (G M☉ / c³) (P t) e m₁ m₂`, WH2016 Eq. 22 with
    `T_⊙ = G M☉ / c³`. The balance law itself is a cited physical input. -/
theorem pbdot_iff_energy_balance {G c Msun m1 m2 e t Pdot : ℝ} {P : ℝ → ℝ}
    (hG : 0 < G) (hc : 0 < c) (hMsun : 0 < Msun) (hm1 : 0 < m1) (hm2 : 0 < m2)
    (he : e ^ 2 < 1) (hP : 0 < P t) (hPdot : HasDerivAt P Pdot t) :
    HasDerivAt (fun s => keplerOrbitalEnergy G (Msun * m1) (Msun * m2) (P s))
        (-orbitAverageLuminosity G c (Msun * m1) (Msun * m2)
          (keplerSemiMajorAxis (G * (Msun * m1 + Msun * m2)) (P t)) e) t ↔
      Pdot = petersMathewsPbdot (G * Msun / c ^ 3) (P t) e m1 m2 := by
  have hGM : 0 < G * (Msun * m1 + Msun * m2) := by positivity
  have hchain : HasDerivAt (fun s => keplerOrbitalEnergy G (Msun * m1) (Msun * m2) (P s))
      (G * (Msun * m1) * (Msun * m2) /
        (3 * keplerSemiMajorAxis (G * (Msun * m1 + Msun * m2)) (P t) * P t) * Pdot) t :=
    (hasDerivAt_keplerOrbitalEnergy hGM hP).comp t hPdot
  set p := P t with hp
  set y := keplerSemiMajorAxis (G * (Msun * m1 + Msun * m2)) p with hydef
  have hy3 : y ^ 3 = G * (Msun * m1 + Msun * m2) * (p / (2 * π)) ^ 2 :=
    keplerSemiMajorAxis_cube hGM.le
  have hy : 0 < y := by rw [hydef]; unfold keplerSemiMajorAxis; positivity
  have hslope : G * (Msun * m1) * (Msun * m2) / (3 * y * p) ≠ 0 := by positivity
  have hkey : G * (Msun * m1) * (Msun * m2) / (3 * y * p) *
      petersMathewsPbdot (G * Msun / c ^ 3) p e m1 m2 =
      -orbitAverageLuminosity G c (Msun * m1) (Msun * m2) y e := by
    rw [orbitAverageLuminosity_eq hGM hy he]
    have hx : 0 < p / (2 * π) := by positivity
    set f := petersMathewsEnhancement e
    set α := (G * Msun) ^ (1 / 3 : ℝ) with hαdef
    set β := (m1 + m2) ^ (1 / 3 : ℝ) with hβdef
    set ξ := (p / (2 * π)) ^ (1 / 3 : ℝ) with hξdef
    have hα : 0 < α := by positivity
    have hβ : 0 < β := by positivity
    have hξ : 0 < ξ := by positivity
    have hα3 : α ^ 3 = G * Msun := by rw [hαdef, rpow_third_pow (by positivity)]; norm_num
    have hβ3 : β ^ 3 = m1 + m2 := by rw [hβdef, rpow_third_pow (by positivity)]; norm_num
    have hξ3 : ξ ^ 3 = p / (2 * π) := by rw [hξdef, rpow_third_pow hx.le]; norm_num
    have hα5 : (G * Msun) ^ (5 / 3 : ℝ) = α ^ 5 := by
      rw [hαdef, rpow_third_pow (by positivity)]; norm_num
    have hξ5 : (p / (2 * π)) ^ (5 / 3 : ℝ) = ξ ^ 5 := by
      rw [hξdef, rpow_third_pow hx.le]; norm_num
    have hc5 : (c ^ 3) ^ (5 / 3 : ℝ) = c ^ 5 := by
      rw [← Real.rpow_natCast c 3, ← Real.rpow_mul hc.le,
        show ((3 : ℕ) : ℝ) * (5 / 3) = ((5 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
    have hyαβξ : y = α * β * ξ ^ 2 := by
      have h3 : y ^ 3 = (α * β * ξ ^ 2) ^ 3 := by
        rw [hy3, show (α * β * ξ ^ 2) ^ 3 = α ^ 3 * β ^ 3 * (ξ ^ 3) ^ 2 by ring, hα3, hβ3,
          hξ3]
        ring
      exact (pow_left_inj₀ hy.le (by positivity) (by norm_num)).1 h3
    have hG : G = α ^ 3 / Msun := by rw [hα3]; field_simp
    have hpξ : p = 2 * π * ξ ^ 3 := by rw [hξ3]; field_simp
    unfold petersMathewsPbdot
    rw [Real.div_rpow (by positivity) (by positivity), hα5, hc5,
      Real.rpow_neg hx.le, hξ5, Real.rpow_neg (by positivity), ← hβdef,
      show Msun * m1 + Msun * m2 = Msun * β ^ 3 by rw [hβ3]; ring, hyαβξ]
    rw [hpξ, hG]
    field_simp
    ring
  constructor
  · intro h
    have h2 := h.unique hchain
    apply mul_left_cancel₀ hslope
    rw [← h2, hkey]
  · intro h
    rw [h, hkey] at hchain
    exact hchain

/-- **Hulse–Taylor instance.** In geometric units (`G = c = 1`, the mass unit `M☉ = T_⊙` in
    seconds), at the WH2016 period, eccentricity and the in-tree derived masses, the energy
    balance forces `Ṗ = hulseTaylorPbdotGR`, so `Ṗ ∈ (−2.4026303, −2.4026301) × 10⁻¹²`
    (`hulseTaylorPbdotGR_mem`). A membership of central values, not a measurement test. -/
theorem hulseTaylor_energyBalance_pbdot_mem {P : ℝ → ℝ} {t Pdot : ℝ}
    (hP : P t = hulseTaylorPb) (hPdot : HasDerivAt P Pdot t)
    (hbal : HasDerivAt (fun s => keplerOrbitalEnergy 1 (hulseTaylorTsun * hulseTaylorPulsarMass)
        (hulseTaylorTsun * hulseTaylorCompanionMass) (P s))
      (-orbitAverageLuminosity 1 1 (hulseTaylorTsun * hulseTaylorPulsarMass)
        (hulseTaylorTsun * hulseTaylorCompanionMass)
        (keplerSemiMajorAxis (1 * (hulseTaylorTsun * hulseTaylorPulsarMass +
          hulseTaylorTsun * hulseTaylorCompanionMass)) (P t)) hulseTaylorEcc) t) :
    Pdot = hulseTaylorPbdotGR ∧
      Pdot ∈ Set.Ioo (-(24026303 / 10 ^ 19) : ℝ) (-(24026301 / 10 ^ 19)) := by
  have hm1 : 0 < hulseTaylorPulsarMass := by
    have := hulseTaylorPulsarMass_mem.1; linarith
  have hm2 : 0 < hulseTaylorCompanionMass := by
    have := hulseTaylorCompanionMass_mem.1; linarith
  have hPt : 0 < P t := by rw [hP]; exact hulseTaylorPb_pos
  have h := (pbdot_iff_energy_balance one_pos one_pos hulseTaylorTsun_pos hm1 hm2
    hulseTaylorEcc_sq_lt_one hPt hPdot).1 hbal
  have hEq : Pdot = hulseTaylorPbdotGR := by
    rw [h, hP]
    unfold hulseTaylorPbdotGR
    norm_num
  exact ⟨hEq, hEq ▸ hulseTaylorPbdotGR_mem⟩

/-! ## 5. Controls -/

/-- **Mutant control.** For every `e ≠ 0` the angle integral is not
    `24π (1 + 73/12 e² + 37/96 e⁴)`, the value a doubled coefficient `73/12` would need. -/
theorem petersMathews_angle_integral_ne_mutant {e : ℝ} (he : e ≠ 0) :
    (∫ φ in (0 : ℝ)..2 * π,
      (1 + e * cos φ) ^ 2 * (12 * (1 + e * cos φ) ^ 2 + e ^ 2 * sin φ ^ 2)) ≠
      24 * π * (1 + 73 / 12 * e ^ 2 + 37 / 96 * e ^ 4) := by
  rw [petersMathews_angle_integral]
  intro h
  have he2 : 0 < e ^ 2 := by positivity
  nlinarith [Real.pi_pos]

/-- **Mutant control on the Hulse–Taylor bracket.** With `73/12` in place of `73/24`, the
    factor at the WH2016 eccentricity exceeds `18`, above the upper edge `11.8568366881705` of
    `hulseTaylor_enhancement_bounds`. The bracket therefore rules out this mutant. -/
theorem hulseTaylor_mutant_enhancement_gt :
    (118568366881705 / 10 ^ 13 : ℝ) < 18 ∧
      18 < (1 + 73 / 12 * hulseTaylorEcc ^ 2 + 37 / 96 * hulseTaylorEcc ^ 4) /
        (1 - hulseTaylorEcc ^ 2) ^ (7 / 2 : ℝ) := by
  refine ⟨by norm_num, ?_⟩
  have hc : 0 < 1 - hulseTaylorEcc ^ 2 := by linarith [hulseTaylorEcc_sq_lt_one]
  rw [show (7 / 2 : ℝ) = ((3 : ℕ) : ℝ) + 1 / 2 by norm_num, Real.rpow_add hc,
    Real.rpow_natCast, ← Real.sqrt_eq_rpow, hulseTaylor_oneSubEccSq_eq]
  have hA : 1 + 73 / 12 * hulseTaylorEcc ^ 2 + 37 / 96 * hulseTaylorEcc ^ 4 =
      (6745537633214092032715159 / 2000000000000000000000000 : ℝ) := by
    unfold hulseTaylorEcc; norm_num
  rw [hA]
  have hr2 : √(154786406511 / 250000000000 : ℝ) < 786858072363753 / 10 ^ 15 := by
    rw [Real.sqrt_lt' (by norm_num)]; norm_num
  have hr0 : 0 < √(154786406511 / 250000000000 : ℝ) := by positivity
  rw [lt_div_iff₀ (by positivity)]
  nlinarith

/-- **The Kepler weight does work.** For `G, c, m₁, m₂, a > 0`, `e ≠ 0` and `e² < 1`, the
    uniform-in-angle average `(1/2π) ∫₀^{2π} P(φ) dφ` is strictly larger than the time
    average: the binary spends less time near periastron, where `P` peaks, than uniform
    angle weighting assumes. -/
theorem orbitAverageLuminosity_lt_angleAverage {G c m1 m2 a e : ℝ} (hG : 0 < G) (hc : 0 < c)
    (hm1 : 0 < m1) (hm2 : 0 < m2) (ha : 0 < a) (he0 : e ≠ 0) (he : e ^ 2 < 1) :
    orbitAverageLuminosity G c m1 m2 a e <
      (∫ φ in (0 : ℝ)..2 * π, petersMathewsLuminosity G c m1 m2 a e φ) / (2 * π) := by
  have h1 : 0 < 1 - e ^ 2 := by linarith
  have he2 : 0 < e ^ 2 := by positivity
  have hGM : 0 < G * (m1 + m2) := by positivity
  set K := G ^ 4 * m1 ^ 2 * m2 ^ 2 * (m1 + m2) / (a ^ 5 * c ^ 5) with hKdef
  have hK : 0 < K := by positivity
  set w := √(1 - e ^ 2) with hwdef
  have hw : 0 < w := by positivity
  have hw2 : w ^ 2 = 1 - e ^ 2 := Real.sq_sqrt h1.le
  have hw1 : w ≤ 1 := by nlinarith
  have hw3 : w ^ 3 ≤ 1 := pow_le_one₀ hw.le hw1
  set F := 1 + 73 / 24 * e ^ 2 + 37 / 96 * e ^ 4 with hF
  set Q := 12 + 181 / 2 * e ^ 2 + 273 / 4 * e ^ 4 + 61 / 16 * e ^ 6 with hQ
  have hF0 : 0 < F := by positivity
  have he4 : 0 ≤ e ^ 4 := by positivity
  have he6 : 0 ≤ e ^ 6 := by positivity
  have hFQ : 12 * F < Q := by rw [hF, hQ]; linarith
  have key : 12 * F * w ^ 3 < Q := by nlinarith [mul_le_mul_of_nonneg_left hw3 hF0.le]
  have hpt : ∀ φ : ℝ, petersMathewsLuminosity G c m1 m2 a e φ =
      8 / 15 * K / (1 - e ^ 2) ^ 5 *
        ((1 + e * cos φ) ^ 4 * (12 * (1 + e * cos φ) ^ 2 + e ^ 2 * sin φ ^ 2)) := by
    intro φ
    unfold petersMathewsLuminosity
    rw [hKdef]
    field_simp
    ring
  have hRHS : (∫ φ in (0 : ℝ)..2 * π, petersMathewsLuminosity G c m1 m2 a e φ) / (2 * π) =
      8 / 15 * K * Q / (w ^ 2) ^ 5 := by
    rw [intervalIntegral.integral_congr (fun φ _ => hpt φ), intervalIntegral.integral_const_mul,
      uniform_angle_integral, hw2]
    field_simp
    rw [hQ]
    ring
  have hLHS : orbitAverageLuminosity G c m1 m2 a e = 32 / 5 * K * F / ((w ^ 2) ^ 3 * w) := by
    rw [orbitAverageLuminosity_eq hGM ha he, petersMathewsEnhancement_eq_sqrt he, hw2]
    ring
  rw [hLHS, hRHS, div_lt_div_iff₀ (by positivity) (by positivity)]
  calc 32 / 5 * K * F * (w ^ 2) ^ 5 = 8 / 15 * K * w ^ 7 * (12 * F * w ^ 3) := by ring
    _ < 8 / 15 * K * w ^ 7 * Q := mul_lt_mul_of_pos_left key (by positivity)
    _ = 8 / 15 * K * Q * ((w ^ 2) ^ 3 * w) := by ring

/-! ## 6. Instances and checks -/

/-- Circular orbit: the average is the circular-orbit luminosity `(32/5) K` (`f(0) = 1`). -/
example {G c m1 m2 a : ℝ} (hGM : 0 < G * (m1 + m2)) (ha : 0 < a) :
    orbitAverageLuminosity G c m1 m2 a 0 =
      32 / 5 * (G ^ 4 * m1 ^ 2 * m2 ^ 2 * (m1 + m2) / (a ^ 5 * c ^ 5)) := by
  rw [orbitAverageLuminosity_eq hGM ha (by norm_num), petersMathewsEnhancement_zero, mul_one]

/-- The energy-balance hypothesis of `hulseTaylor_energyBalance_pbdot_mem` is satisfiable:
    it holds for the period history `P(s) = P_b + s · hulseTaylorPbdotGR` at `s = 0`. -/
example :
    HasDerivAt (fun s => keplerOrbitalEnergy 1 (hulseTaylorTsun * hulseTaylorPulsarMass)
        (hulseTaylorTsun * hulseTaylorCompanionMass) (hulseTaylorPb + s * hulseTaylorPbdotGR))
      (-orbitAverageLuminosity 1 1 (hulseTaylorTsun * hulseTaylorPulsarMass)
        (hulseTaylorTsun * hulseTaylorCompanionMass)
        (keplerSemiMajorAxis (1 * (hulseTaylorTsun * hulseTaylorPulsarMass +
          hulseTaylorTsun * hulseTaylorCompanionMass)) (hulseTaylorPb + 0 * hulseTaylorPbdotGR))
        hulseTaylorEcc) 0 := by
  have hm1 : 0 < hulseTaylorPulsarMass := by
    have := hulseTaylorPulsarMass_mem.1; linarith
  have hm2 : 0 < hulseTaylorCompanionMass := by
    have := hulseTaylorCompanionMass_mem.1; linarith
  have hPdot : HasDerivAt (fun s : ℝ => hulseTaylorPb + s * hulseTaylorPbdotGR)
      hulseTaylorPbdotGR 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).mul_const hulseTaylorPbdotGR).const_add hulseTaylorPb
  refine (pbdot_iff_energy_balance (P := fun s : ℝ => hulseTaylorPb + s * hulseTaylorPbdotGR)
    one_pos one_pos hulseTaylorTsun_pos hm1 hm2 hulseTaylorEcc_sq_lt_one
    (by simpa using hulseTaylorPb_pos) hPdot).2 ?_
  simp only [zero_mul, add_zero]
  unfold hulseTaylorPbdotGR
  norm_num

#check integral_cos_pow_moments
#check petersMathews_angle_integral
#check keplerTimeWeight_integral
#check orbitAverageLuminosity_eq
#check pbdot_iff_energy_balance
#check hulseTaylor_energyBalance_pbdot_mem
#check petersMathews_angle_integral_ne_mutant
#check hulseTaylor_mutant_enhancement_gt
#check orbitAverageLuminosity_lt_angleAverage

/-! ## Kernel-purity guards -/

assert_pure_kernel integral_cos_pow_moments
assert_pure_kernel integral_cos_poly
assert_pure_kernel petersMathews_angle_integral
assert_pure_kernel uniform_angle_integral
assert_pure_kernel one_add_mul_cos_pos
assert_pure_kernel keplerTimeWeight_eq
assert_pure_kernel integral_inv_one_add_mul_cos_sq
assert_pure_kernel keplerTimeWeight_integral
assert_pure_kernel orbitAverageLuminosity_eq
assert_pure_kernel rpow_third_pow
assert_pure_kernel keplerSemiMajorAxis_cube
assert_pure_kernel keplerPeriod_keplerSemiMajorAxis
assert_pure_kernel hasDerivAt_keplerOrbitalEnergy
assert_pure_kernel pbdot_iff_energy_balance
assert_pure_kernel hulseTaylor_energyBalance_pbdot_mem
assert_pure_kernel petersMathews_angle_integral_ne_mutant
assert_pure_kernel hulseTaylor_mutant_enhancement_gt
assert_pure_kernel orbitAverageLuminosity_lt_angleAverage

end PhysProof.PetersMathewsOrbitAverage
