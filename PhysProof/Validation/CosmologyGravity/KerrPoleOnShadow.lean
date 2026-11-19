/- @dashboard
id: kerr_pole_on_shadow
label: Pole-on Kerr shadow — R² = 8r³/(r² − 1), the spin range [2(1+√2), √27] and the a* ≈ 0.235 edge of the [5.18, 5.21] band
domain: cosmology_gravity
phase: 10
difficulty: medium
blocks:
blockedBy: black_hole_shadow_test, photon_sphere_geodesic
desc: For an observer on the spin axis of a Kerr black hole (M = 1), takes Bardeen's spherical-photon-orbit constants ξ(r), η(r) as cited, checks in the kernel that they make r a double root of Carter's radial potential, and sets ξ = 0. Then a² = r²(3 − r)/(r + 1) and the shadow radius obeys R² = η + a² = 8r³/(r² − 1). With d(a²)/dr = −2r(r² − 3)/(r + 1)² and d(R²)/dr = 8r²(r² − 3)/(r² − 1)², every spin with a² ≤ 1 has exactly one orbit radius r > 1, it lies in [1 + √2, 3], and R runs from √27 (a = 0, r = 3, PhotonSphere's critical impact parameter) down to 2(1 + √2) ≈ 4.828 (a = 1). The registered [5.18, 5.21] coefficient band holds R exactly for |a| ≤ a* with a* ∈ (0.235, 0.236).
relevance: BlackHoleShadowTest registers the shadow coefficient band [5.18, 5.21] and its prose says the Kerr spin dependence stays within ±0.2 or ~5% and is absorbed by that band, with "~5.0-5.2 for extremal Kerr". No module in the tree derived a shadow size for spin a ≠ 0: PhotonSphere derives the Schwarzschild √27, and the 9.6 θ_g corridor edge is asserted. This module does it for the pole-on view, and turns those prose claims into theorems that decide them: the band covers only near-Schwarzschild spins, the extremal pole-on radius is 4.83 (below 5.0, 0.37 below √27, more than 7% down), and the 9.6 θ_g lower edge of the spin corridor does contain every pole-on diameter.
diffRationale: Rational-function identities in r by field_simp and ring (one √2 at the extremal end); monotonicity from HasDerivAt and strictMonoOn_of_deriv_pos / strictAntiOn_of_deriv_neg on [√3, ∞); existence of the orbit radius and of the threshold by intermediate_value_Icc; the threshold bracket from two rational radii, 119/40 and 59503/20000.
ref: J. M. Bardeen, in Black Holes (Les Houches 1972), 215-239 (1973); E. Teo, Gen. Relativ. Gravit. 35, 1909 (2003); B. Carter, Phys. Rev. 174, 1559 (1968)
url: https://doi.org/10.1023/A:1026286607562
-/

/- PLAIN
Look straight down the spin axis of a black hole and its shadow is a perfect circle. How big that circle is depends on how fast the hole spins. For a hole that does not spin, the radius is √27 ≈ 5.196 in units of the hole's mass. For a hole spinning as fast as possible, this file proves the radius shrinks to exactly 2(1 + √2) ≈ 4.828, and that every spin in between gives a radius between those two values, smaller for faster spin. The library already records a narrow window, 5.18 to 5.21, for this number. Seen along the axis, the proof shows that window holds only for slow spins, up to about 0.235 of the maximum. Some prose in the library says spin changes the size by at most about 5%, or by at most 0.2, or puts a maximally spinning hole at about 5.0 to 5.2. Looked at along the axis, the real change is about 7%, or 0.37, and the maximally spinning value is 4.83. The file does not edit that prose; it states the numbers as theorems so whoever owns the prose can correct it. Another range in the library, 9.6 to 10.39 for the diameter, does contain every pole-on value.
confidence: 82
breaks: The two Kerr orbit constants and the rule that a viewer on the axis sees a circle of radius √(η + a²) are cited from the literature, not derived from the Kerr metric (there is no geodesic layer in the library); the kernel only checks that the cited constants are consistent with the cited radial potential. Only the pole-on view is treated, while M87* is seen about 17° off its axis. The ring that telescopes image is not the shadow edge itself.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="40" r="30" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="40" r="27.9" stroke="var(--amber)" stroke-dasharray="2.5 2.5"/>
  <circle cx="40" cy="40" r="5" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="40" y1="40" x2="70" y2="40" stroke="var(--green)"/>
  <line x1="40" y1="40" x2="40" y2="12.1" stroke="var(--amber)"/>
  <text x="50" y="37" font-size="8" fill="var(--green)" stroke="none">√27</text>
  <text x="43" y="24" font-size="8" fill="var(--amber)" stroke="none">4.83</text>
</svg>
-/

/- REFERENCES
PAPER: J. M. Bardeen, "Timelike and null geodesics in the Kerr metric", in Black Holes (Les Houches 1972), eds. C. DeWitt and B. S. DeWitt, Gordon and Breach, pp. 215-239 (1973)
  url: https://ui.adsabs.harvard.edu/abs/1973blho.conf..215B
  note: Source cited for the spherical-photon-orbit constants ξ(r) = L_z/E and η(r) = Q/E² and for the celestial coordinates of the shadow edge, whose pole-on form gives the radius √(η + a²). Not fetched in session 1062; the formulas are written from the standard form and cross-checked in the kernel against the radial potential (photonOrbit_double_root).

PAPER: E. Teo, "Spherical Photon Orbits Around a Kerr Black Hole", Gen. Relativ. Gravit. 35, 1909-1926 (2003)
  url: https://doi.org/10.1023/A:1026286607562
  doi: 10.1023/A:1026286607562
  note: Same ξ(r), η(r) (Teo's Φ, Q at E = 1, M = 1) and the radial potential R(r) = (r² + a² − aΦ)² − Δ(Q + (Φ − a)²). Crossref metadata (title, journal, volume, pages, year) checked in session 1062; the paper text was not fetched.

PAPER: B. Carter, "Global Structure of the Kerr Family of Gravitational Fields", Phys. Rev. 174, 1559-1571 (1968)
  url: https://doi.org/10.1103/PhysRev.174.1559
  doi: 10.1103/PhysRev.174.1559
  note: Separation of the Kerr null geodesic equation with the Carter constant, which gives the radial potential cited above. Crossref metadata checked in session 1062; the paper text was not fetched.
-/

import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Topology.Order.IntermediateValue
import PhysProof.Physics.Gravity.PhotonSphere
import PhysProof.Validation.CosmologyGravity.BlackHoleShadowTest
import PhysProof.Util.AssertPureKernel

/-!
# The pole-on Kerr shadow: radius `R² = 8r³/(r² − 1)` and its exact spin range

One-line answer: for an observer on the spin axis of a Kerr black hole of mass `M = 1`, the
shadow is a circle whose radius `R` runs from `√27` at spin `a = 0` down to `2(1 + √2) ≈ 4.828`
at `|a| = 1`, decreasing in `|a|`. The registered coefficient band `[5.18, 5.21]` of
`KerrShadowCoefficientTest` contains `R` exactly when `|a| ≤ a*`, for one `a* ∈ (0.235, 0.236)`.

Units `G = c = M = 1`; `a` is the spin parameter `J/M` and `r` the Boyer–Lindquist radius.

## The mechanism

A photon on a spherical orbit of radius `r` has (Bardeen 1973; Teo 2003, cited)

    ξ(r) = L_z/E = (r²(3 − r) − a²(r + 1)) / (a(r − 1)),
    η(r) = Q/E²  = r³(4a² − r(r − 3)²) / (a²(r − 1)²),

the values that make `r` a double root of Carter's radial potential
`R(r) = (r² + a² − aξ)² − Δ(η + (ξ − a)²)`, `Δ = r² − 2r + a²`. An observer on the axis
receives only photons with `L_z = 0`, so the shadow edge comes from the orbit with `ξ = 0`, and
the shadow's celestial radius is `√(η + a²)` (cited). Setting `ξ = 0` gives
`a² = r²(3 − r)/(r + 1)`, and substituting into `η + a²` gives `8r³/(r² − 1)`. So both the spin
and the shadow radius are functions of `r` alone, and the spin dependence of `R` is read off
the sign of two derivatives. On `[√3, ∞)` the spin falls and the radius rises with `r`.

## What is proved (pure kernel, every proof complete)

* `photonOrbit_double_root`: for `a ≠ 0`, `r ≠ 1`, the cited `ξ(r)`, `η(r)` make `r` a double
  root of the cited radial potential (`R(r) = 0` and `R′(r) = 0`). This checks the two cited
  formulas against each other; it does not derive either from the Kerr metric.
* `photonXi_eq_zero_iff` (target `poleOn_spin_sq`): for `a ≠ 0`, `r ≠ 1`,
  `ξ(r) = 0 ↔ a² = r²(3 − r)/(r + 1)`.
* `photonEta_add_sq_of_poleOn` (target `poleOn_radius_sq`): for `a ≠ 0`, `r ≠ 1` and
  `ξ(r) = 0`, `η(r) + a² = 8r³/(r² − 1)`.
* `hasDerivAt_poleOnSpinSq`, `hasDerivAt_poleOnRadiusSq`: the derivatives
  `−2r(r² − 3)/(r + 1)²` (for `r ≠ −1`) and `8r²(r² − 3)/(r² − 1)²` (for `r² ≠ 1`).
  `poleOnSpinSq_strictAntiOn`, `poleOnRadiusSq_strictMonoOn`: strict monotonicity on `[√3, ∞)`.
* `poleOn_orbit_mem_Icc`, `poleOn_existsUnique`: for every spin with `a² ≤ 1` there is exactly
  one `r > 1` with `a² = r²(3 − r)/(r + 1)`, and every such `r` lies in `[1 + √2, 3]`.
* `poleOn_endpoints`: `r = 3` gives `a = 0` and `R² = (criticalImpactParameter 1)²` from
  `PhotonSphere.criticalImpactParameter_sq_eq`, so `R = √27`; `r = 1 + √2` gives `a² = 1` and
  `R = 2(1 + √2)`.
* `poleOnRadius_mem_Icc`: for `a² ≤ 1`, `r > 1` and `a² = r²(3 − r)/(r + 1)`,
  `R ∈ [2(1 + √2), √27]`. `poleOnRadius_lt_iff_spinSq_lt`: for `r, r′ ≥ √3`,
  `R(r) < R(r′) ↔ a²(r′) < a²(r)`, so `R` is a strictly decreasing function of `a²`.
* `poleOn_band_iff_spin_le`: there is `a* ∈ (0.235, 0.236)` such that for every `a` with
  `a² ≤ 1` and its pole-on orbit radius `r > 1`, `R ∈ [5.18, 5.21] ↔ |a| ≤ a*`.

## Findings about asserted prose and registered objects (theorems; nothing edited)

* `poleOn_diameter_mem_kerrSpinDiameterWindow`: `9.6 < 4(1 + √2)`, and for every `θ_g ≥ 0`
  every pole-on diameter `2Rθ_g` lies in `bhshad_w20_kerrSpinDiameterWindow θ_g`
  (`[9.6 θ_g, 2√27 θ_g]`, BlackHoleShadowTest). The corridor is consistent with the pole-on view.
* `extremal_poleOn_radius_outside_registered_band`: the extremal pole-on radius `2(1 + √2)` is
  outside `TestablePrediction.theoreticalBound (alpha := KerrShadowCoefficientTest)`
  (`[5.18, 5.21]`), below `5` (against the `@experiment` prose "~5.0-5.2 for extremal Kerr" and
  the `[5, 6]` band docstring of `kerr_coefficient_in_physical_band`), more than `0.36` below
  `√27` (against "within `±0.2` ... across the full range of spin parameters" in the
  `kerr_shadow_radius_coefficient` docstring) and more than `7%` below `√27` (against "within
  ~5% ... for all spin parameters" in the module header and "absorbed by the band width" in
  `kerr_shadow_coefficient_matches_derived`). With `poleOn_band_iff_spin_le`, the band covers
  only `|a| ≤ a* < 0.236`.
* `m87_extremal_poleOn_diameter_below_prose_range`: at `m87_theta_g = 3.8 μas` the extremal
  pole-on diameter `4(1 + √2)·3.8` lies in `(36.69, 36.70)` μas, below the lower end of the
  `@experiment` prose range "37-44 μas (spin-dependent)" for M87*.

Each prose sentence speaks of spin without naming an inclination, so the pole-on view is a
case it covers. Whether to relabel the prose or the band is left to the integrator or Mischa.

## Controls (each an `example`; failing mutants are logged in the receipt)

* `a ≠ 0` and `r ≠ 1` do work in `photonXi_eq_zero_iff`: Lean's `x / 0 = 0` makes `ξ = 0` at
  `a = 0` for every `r`, but `0 = a² ≠ r²(3 − r)/(r + 1)` at `r = 2`; and at `r = 1`, `a = 1/2`
  it makes `ξ = 0` while `a² = 1/4 ≠ 1`.
* `1 < r` does work in `poleOn_orbit_mem_Icc`: `a² = 5/12` is also reached at `r = 1/2`, an
  inner root outside `[1 + √2, 3]` (inside the horizon, `r < 1 ≤ r₊`).
* `a² ≤ 1` does work there too: `r = 2` gives `a² = 4/3`, and `2 ∉ [1 + √2, 3]`.

## What is cited, not derived

* The Kerr metric, Carter's separation and the radial potential `R(r)`; Bardeen's `ξ(r)`,
  `η(r)` for spherical photon orbits. The kernel checks only that the cited `ξ, η` are a double
  root of the cited `R(r)`. That the orbits are unstable (`R″ > 0`), which makes them the
  shadow edge, is cited, not checked.
* The pole-on reduction: an observer at inclination `0` receives only `L_z = 0` photons, and
  the shadow edge is the circle of celestial radius `√(η + a²)` (Bardeen 1973). The theorem
  `photonEta_add_sq_of_poleOn` evaluates `η + a²`; the identification of that number with the
  observed radius is the cited step.
* At `a = 0` the formulas for `ξ` and `η` are singular (division by `a`). The spin-range
  theorems are stated through `poleOnSpinSq` and `poleOnRadius`, which are regular at `r = 3`;
  that `R(3) = √27` is the Schwarzschild shadow radius is supplied by `PhotonSphere`, not by the
  `ξ = 0` route.

## Scope limits

* Pole-on observer only. M87* is viewed about `17°` from its jet axis, where the shadow is not
  a circle and its size depends on inclination as well as spin. Nothing here bounds that case.
* The EHT measures an emission ring, not the shadow edge; the ring-to-shadow calibration is
  cited in BlackHoleShadowTest and not used here. The findings compare numbers with the
  library's own prose and bands, not with EHT data.
* Spins `a² ≤ 1` (black holes, not naked singularities); radii in units of `M`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The `@dashboard`, `PLAIN` and `REFERENCES` blocks above keep one YAML value or paragraph per
-- line, as in the neighbouring Validation files; the Lean code below stays within 100 columns.
set_option linter.style.longLine false

namespace PhysProof.KerrPoleOnShadow

open PhysProof

noncomputable section

/-! ## Cited spherical-photon-orbit constants and the radial potential -/

/-- Bardeen's `ξ(r) = L_z/E` for the spherical photon orbit of Boyer–Lindquist radius `r`
    around a Kerr black hole of mass `1` and spin `a` (cited: Bardeen 1973; Teo 2003). Singular
    at `a = 0` and `r = 1`, where Lean's `x / 0 = 0` gives `0`. -/
def photonXi (a r : ℝ) : ℝ :=
  (r ^ 2 * (3 - r) - a ^ 2 * (r + 1)) / (a * (r - 1))

/-- Bardeen's `η(r) = Q/E²` (Carter constant over energy squared) for the same orbit
    (cited: Bardeen 1973; Teo 2003). Singular at `a = 0` and `r = 1`. -/
def photonEta (a r : ℝ) : ℝ :=
  r ^ 3 * (4 * a ^ 2 - r * (r - 3) ^ 2) / (a ^ 2 * (r - 1) ^ 2)

/-- Carter's radial potential for a null geodesic with constants `ξ`, `η` at `E = 1`, `M = 1`:
    `R(r) = (r² + a² − aξ)² − Δ(η + (ξ − a)²)` with `Δ = r² − 2r + a²` (cited: Carter 1968;
    Teo 2003). A spherical orbit of radius `r` needs `R(r) = R′(r) = 0`. -/
def radialPotential (a ξ η r : ℝ) : ℝ :=
  (r ^ 2 + a ^ 2 - a * ξ) ^ 2 - (r ^ 2 - 2 * r + a ^ 2) * (η + (ξ - a) ^ 2)

/-- The squared spin for which the spherical orbit at `r` has `ξ = 0`:
    `a²(r) = r²(3 − r)/(r + 1)`. -/
def poleOnSpinSq (r : ℝ) : ℝ :=
  r ^ 2 * (3 - r) / (r + 1)

/-- The squared pole-on shadow radius as a function of the orbit radius:
    `R²(r) = 8r³/(r² − 1)`. -/
def poleOnRadiusSq (r : ℝ) : ℝ :=
  8 * r ^ 3 / (r ^ 2 - 1)

/-- The pole-on shadow radius `R(r) = √(8r³/(r² − 1))`, in units of `M`. -/
def poleOnRadius (r : ℝ) : ℝ :=
  Real.sqrt (poleOnRadiusSq r)

/-- **The cited `ξ(r)`, `η(r)` are spherical orbits of the cited radial potential.** For
    `a ≠ 0` and `r ≠ 1`, `r` is a double root of `s ↦ R(s)` built with `ξ(r)` and `η(r)`:
    `R(r) = 0` and `R′(r) = 0`. A transcription check between two cited formulas; neither is
    derived from the Kerr metric here, and the instability `R″(r) > 0` is not checked. -/
theorem photonOrbit_double_root (a r : ℝ) (ha : a ≠ 0) (hr : r ≠ 1) :
    radialPotential a (photonXi a r) (photonEta a r) r = 0 ∧
      HasDerivAt (fun s => radialPotential a (photonXi a r) (photonEta a r) s) 0 r := by
  have hr1 : r - 1 ≠ 0 := sub_ne_zero.mpr hr
  set X := photonXi a r with hX
  set Y := photonEta a r with hY
  have hp : HasDerivAt (fun s : ℝ => s ^ 2) (2 * r) r := by
    simpa using hasDerivAt_pow 2 r
  have hq := (hp.add_const (a ^ 2 - a * X)).pow 2
  have hΔ := ((hp.sub ((hasDerivAt_id r).const_mul 2)).add_const (a ^ 2)).mul_const
    (Y + (X - a) ^ 2)
  have hd := hq.sub hΔ
  have hval : radialPotential a X Y r = 0 := by
    simp only [radialPotential, hX, hY, photonXi, photonEta]
    field_simp
    ring
  have key : 2 * (r ^ 2 + a ^ 2 - a * X) * (2 * r) - (2 * r - 2) * (Y + (X - a) ^ 2) = 0 := by
    simp only [hX, hY, photonXi, photonEta]
    field_simp
    ring
  refine ⟨hval, ?_⟩
  convert hd using 1
  · funext s
    simp only [radialPotential, Pi.pow_apply, Pi.sub_apply, id]
    ring
  · norm_num
    linear_combination (-1 : ℝ) * key

/-! ## The pole-on condition `ξ = 0` and the radius `η + a²` -/

/-- **`poleOn_spin_sq`.** For `a ≠ 0` and `r ≠ 1`, the spherical orbit at `r` has zero axial
    angular momentum exactly when `a² = r²(3 − r)/(r + 1)`. Both hypotheses do work: at `a = 0`
    or `r = 1` Lean's division convention makes `ξ = 0` regardless (see the first control). -/
theorem photonXi_eq_zero_iff (a r : ℝ) (ha : a ≠ 0) (hr : r ≠ 1) :
    photonXi a r = 0 ↔ a ^ 2 = poleOnSpinSq r := by
  have hden : a * (r - 1) ≠ 0 := mul_ne_zero ha (sub_ne_zero.mpr hr)
  have ha2 : a ^ 2 ≠ 0 := pow_ne_zero 2 ha
  unfold photonXi poleOnSpinSq
  rw [div_eq_zero_iff, or_iff_left hden]
  by_cases hr1 : r + 1 = 0
  · have hrm : r = -1 := by linarith
    subst hrm
    norm_num [ha]
  · rw [eq_div_iff hr1]
    constructor <;> intro h <;> linarith

/-- **`poleOn_radius_sq`.** For `a ≠ 0`, `r ≠ 1` and `ξ(r) = 0`,
    `η(r) + a² = 8r³/(r² − 1)`. With the cited pole-on reading `R² = η + a²`, this is the
    squared shadow radius seen from the spin axis. -/
theorem photonEta_add_sq_of_poleOn (a r : ℝ) (ha : a ≠ 0) (hr : r ≠ 1)
    (hξ : photonXi a r = 0) : photonEta a r + a ^ 2 = poleOnRadiusSq r := by
  have h := (photonXi_eq_zero_iff a r ha hr).mp hξ
  have ha2 : a ^ 2 ≠ 0 := pow_ne_zero 2 ha
  have hr1 : r + 1 ≠ 0 := by
    intro h1
    apply ha2
    rw [h, poleOnSpinSq, h1, div_zero]
  have hr0 : r ≠ 0 := by
    intro h0
    apply ha2
    rw [h, poleOnSpinSq, h0]
    ring
  have hr3 : 3 - r ≠ 0 := by
    intro h3
    apply ha2
    rw [h, poleOnSpinSq, h3]
    ring
  have hrm : r - 1 ≠ 0 := sub_ne_zero.mpr hr
  have hsq : r ^ 2 - 1 ≠ 0 := by
    have : r ^ 2 - 1 = (r - 1) * (r + 1) := by ring
    rw [this]
    exact mul_ne_zero hrm hr1
  unfold photonEta poleOnRadiusSq
  rw [h]
  unfold poleOnSpinSq
  field_simp
  ring

/-! ## Derivatives and monotonicity in the orbit radius -/

/-- `d(a²)/dr = −2r(r² − 3)/(r + 1)²` for `r ≠ −1`. -/
theorem hasDerivAt_poleOnSpinSq (r : ℝ) (hr : r + 1 ≠ 0) :
    HasDerivAt poleOnSpinSq (-2 * r * (r ^ 2 - 3) / (r + 1) ^ 2) r := by
  have hn : HasDerivAt (fun s : ℝ => s ^ 2 * (3 - s)) (2 * r * (3 - r) + r ^ 2 * (0 - 1)) r := by
    have hp : HasDerivAt (fun s : ℝ => s ^ 2) (2 * r) r := by
      simpa using hasDerivAt_pow 2 r
    exact hp.mul ((hasDerivAt_const r (3 : ℝ)).sub (hasDerivAt_id r))
  have hd : HasDerivAt (fun s : ℝ => s + 1) 1 r := (hasDerivAt_id r).add_const 1
  change HasDerivAt (fun s : ℝ => s ^ 2 * (3 - s) / (s + 1)) _ r
  convert hn.fun_div hd hr using 1
  congr 1
  ring

/-- `d(R²)/dr = 8r²(r² − 3)/(r² − 1)²` for `r² ≠ 1`. -/
theorem hasDerivAt_poleOnRadiusSq (r : ℝ) (hr : r ^ 2 - 1 ≠ 0) :
    HasDerivAt poleOnRadiusSq (8 * r ^ 2 * (r ^ 2 - 3) / (r ^ 2 - 1) ^ 2) r := by
  have hn : HasDerivAt (fun s : ℝ => 8 * s ^ 3) (8 * (3 * r ^ 2)) r := by
    have hp : HasDerivAt (fun s : ℝ => s ^ 3) (3 * r ^ 2) r := by
      simpa using hasDerivAt_pow 3 r
    exact hp.const_mul 8
  have hd : HasDerivAt (fun s : ℝ => s ^ 2 - 1) (2 * r) r := by
    have hp : HasDerivAt (fun s : ℝ => s ^ 2) (2 * r) r := by
      simpa using hasDerivAt_pow 2 r
    exact hp.sub_const 1
  change HasDerivAt (fun s : ℝ => 8 * s ^ 3 / (s ^ 2 - 1)) _ r
  convert hn.fun_div hd hr using 1
  congr 1
  ring

/-- The pole-on spin `a²(r)` is strictly decreasing on `[√3, ∞)`. -/
theorem poleOnSpinSq_strictAntiOn : StrictAntiOn poleOnSpinSq (Set.Ici (Real.sqrt 3)) := by
  have h3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h0 : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  apply strictAntiOn_of_deriv_neg (convex_Ici _)
  · intro x hx
    have hx1 : x + 1 ≠ 0 := by
      have : Real.sqrt 3 ≤ x := hx
      linarith
    exact (hasDerivAt_poleOnSpinSq x hx1).continuousAt.continuousWithinAt
  · intro x hx
    rw [interior_Ici] at hx
    have hx' : Real.sqrt 3 < x := hx
    have hx1 : x + 1 ≠ 0 := by linarith
    rw [(hasDerivAt_poleOnSpinSq x hx1).deriv]
    have hsq : 3 < x ^ 2 := by nlinarith
    apply div_neg_of_neg_of_pos
    · nlinarith
    · positivity

/-- The squared pole-on radius `R²(r)` is strictly increasing on `[√3, ∞)`. -/
theorem poleOnRadiusSq_strictMonoOn : StrictMonoOn poleOnRadiusSq (Set.Ici (Real.sqrt 3)) := by
  have h3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h0 : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  apply strictMonoOn_of_deriv_pos (convex_Ici _)
  · intro x hx
    have hx' : Real.sqrt 3 ≤ x := hx
    have hx1 : x ^ 2 - 1 ≠ 0 := by nlinarith
    exact (hasDerivAt_poleOnRadiusSq x hx1).continuousAt.continuousWithinAt
  · intro x hx
    rw [interior_Ici] at hx
    have hx' : Real.sqrt 3 < x := hx
    have hsq : 3 < x ^ 2 := by nlinarith
    have hx1 : x ^ 2 - 1 ≠ 0 := by nlinarith
    rw [(hasDerivAt_poleOnRadiusSq x hx1).deriv]
    apply div_pos
    · have : 0 < x ^ 2 := by positivity
      nlinarith
    · have : x ^ 2 - 1 ≠ 0 := hx1
      positivity

/-! ## The orbit radius for each spin, the endpoints and the radius range -/

/-- For a spin with `a² ≤ 1`, every orbit radius `r > 1` with `a² = r²(3 − r)/(r + 1)` lies
    in `[1 + √2, 3]`. The proof: `a² ≥ 0` forces `r ≤ 3`, and `a² ≤ 1` forces
    `(r − 1)(r² − 2r − 1) ≥ 0`, so `r ≥ 1 + √2`. -/
theorem poleOn_orbit_mem_Icc {a r : ℝ} (ha : a ^ 2 ≤ 1) (hr : 1 < r)
    (h : a ^ 2 = poleOnSpinSq r) : r ∈ Set.Icc (1 + Real.sqrt 2) 3 := by
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h0 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  have hr1 : 0 < r + 1 := by linarith
  have hpoly : a ^ 2 * (r + 1) = r ^ 2 * (3 - r) := by
    rw [h, poleOnSpinSq, div_mul_cancel₀ _ hr1.ne']
  have ha0 : 0 ≤ a ^ 2 := sq_nonneg a
  constructor
  · by_contra hlt
    rw [not_le] at hlt
    have hpos : 0 < r - 1 := by linarith
    have hsq : (r - 1) ^ 2 < 2 := by nlinarith
    -- r³ − 3r² + r + 1 = (r − 1)(r² − 2r − 1) < 0, so r²(3 − r) > r + 1 ≥ a²(r + 1)
    have hcub : r + 1 < r ^ 2 * (3 - r) := by nlinarith
    nlinarith
  · by_contra hgt
    rw [not_le] at hgt
    have : r ^ 2 * (3 - r) < 0 := by
      have : 0 < r ^ 2 := by positivity
      nlinarith
    nlinarith

/-- **Endpoints.** `r = 3` is the Schwarzschild end: `a² = 0` and
    `R² = (PhotonSphere.criticalImpactParameter 1)²` (through
    `PhotonSphere.criticalImpactParameter_sq_eq`), so `R = √27`. `r = 1 + √2` is the extremal
    end: `a² = 1` and `R = 2(1 + √2)`, because there `r² − 1 = 2r` and `R² = 4r²`. -/
theorem poleOn_endpoints :
    poleOnSpinSq 3 = 0 ∧
      poleOnRadiusSq 3 = (Physics.Gravity.PhotonSphere.criticalImpactParameter 1) ^ 2 ∧
      poleOnRadius 3 = Real.sqrt 27 ∧
      poleOnSpinSq (1 + Real.sqrt 2) = 1 ∧
      poleOnRadius (1 + Real.sqrt 2) = 2 * (1 + Real.sqrt 2) := by
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h0 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  have hR3 : poleOnRadiusSq 3 = 27 := by norm_num [poleOnRadiusSq]
  refine ⟨by norm_num [poleOnSpinSq], ?_, ?_, ?_, ?_⟩
  · rw [Physics.Gravity.PhotonSphere.criticalImpactParameter_sq_eq 1 one_ne_zero,
      Physics.Gravity.PhotonSphere.criticalImpactParameterSq_eq 1 one_ne_zero, hR3]
    ring
  · rw [poleOnRadius, hR3]
  · unfold poleOnSpinSq
    rw [div_eq_one_iff_eq (by linarith)]
    linear_combination (-Real.sqrt 2) * h2
  · have hR : poleOnRadiusSq (1 + Real.sqrt 2) = (2 * (1 + Real.sqrt 2)) ^ 2 := by
      unfold poleOnRadiusSq
      have hne : (1 + Real.sqrt 2) ^ 2 - 1 ≠ 0 := by nlinarith
      rw [div_eq_iff hne]
      linear_combination (-4 * (1 + Real.sqrt 2) ^ 2) * h2
    rw [poleOnRadius, hR, Real.sqrt_sq (by linarith)]

/-- **One orbit radius per spin.** For every spin with `a² ≤ 1` there is exactly one `r > 1`
    with `a² = r²(3 − r)/(r + 1)` (intermediate value theorem on `[1 + √2, 3]`, uniqueness
    from strict monotonicity). Any other root of `a²(r + 1) = r²(3 − r)` has `r ≤ 1`, so it is
    not outside the outer horizon `r₊ = 1 + √(1 − a²) ≥ 1` (the horizon formula is cited and is
    not used in the proof). -/
theorem poleOn_existsUnique {a : ℝ} (ha : a ^ 2 ≤ 1) :
    ∃! r : ℝ, 1 < r ∧ a ^ 2 = poleOnSpinSq r := by
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h0 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  have h3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h03 : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  have hs3 : Real.sqrt 3 ≤ 1 + Real.sqrt 2 := by nlinarith
  have hle : 1 + Real.sqrt 2 ≤ 3 := by nlinarith
  have hcont : ContinuousOn poleOnSpinSq (Set.Icc (1 + Real.sqrt 2) 3) := fun x hx =>
    (hasDerivAt_poleOnSpinSq x (by linarith [hx.1])).continuousAt.continuousWithinAt
  have hE := poleOn_endpoints
  obtain ⟨r, hrI, hr⟩ := intermediate_value_Icc' hle hcont
    (⟨by rw [hE.1]; exact sq_nonneg a, by rw [hE.2.2.2.1]; exact ha⟩ :
      a ^ 2 ∈ Set.Icc (poleOnSpinSq 3) (poleOnSpinSq (1 + Real.sqrt 2)))
  have hpos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  refine ⟨r, ⟨by linarith [hrI.1], hr.symm⟩, ?_⟩
  rintro r' ⟨hr'1, hr'⟩
  have hI' := poleOn_orbit_mem_Icc ha hr'1 hr'
  have hm' : r' ∈ Set.Ici (Real.sqrt 3) := le_trans hs3 hI'.1
  have hm : r ∈ Set.Ici (Real.sqrt 3) := le_trans hs3 hrI.1
  exact poleOnSpinSq_strictAntiOn.injOn hm' hm (by rw [← hr', hr])

/-- **The spin range of the pole-on shadow.** For `a² ≤ 1`, `r > 1` and
    `a² = r²(3 − r)/(r + 1)`, the pole-on radius lies in `[2(1 + √2), √27] ≈ [4.828, 5.196]`.
    Both ends are attained (`poleOn_endpoints`). -/
theorem poleOnRadius_mem_Icc {a r : ℝ} (ha : a ^ 2 ≤ 1) (hr : 1 < r)
    (h : a ^ 2 = poleOnSpinSq r) :
    poleOnRadius r ∈ Set.Icc (2 * (1 + Real.sqrt 2)) (Real.sqrt 27) := by
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h0 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  have h3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h03 : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  have hs3 : Real.sqrt 3 ≤ 1 + Real.sqrt 2 := by nlinarith
  have hle : 1 + Real.sqrt 2 ≤ 3 := by nlinarith
  obtain ⟨hlo, hhi⟩ := poleOn_orbit_mem_Icc ha hr h
  have mono := poleOnRadiusSq_strictMonoOn.monotoneOn
  have hE := poleOn_endpoints
  have hA : 1 + Real.sqrt 2 ∈ Set.Ici (Real.sqrt 3) := hs3
  have hB : r ∈ Set.Ici (Real.sqrt 3) := le_trans hs3 hlo
  have hC : (3 : ℝ) ∈ Set.Ici (Real.sqrt 3) := le_trans hs3 hle
  constructor
  · rw [← hE.2.2.2.2]
    exact Real.sqrt_le_sqrt (mono hA hB hlo)
  · rw [← hE.2.2.1]
    exact Real.sqrt_le_sqrt (mono hB hC hhi)

/-- **The radius decreases with the spin.** For orbit radii `r, r′ ≥ √3`,
    `R(r) < R(r′) ↔ a²(r′) < a²(r)`: a larger squared spin means a strictly smaller pole-on
    shadow. (On `r > 3` the value `a²(r)` is negative and has no spin; the statement is about the
    two functions there.) -/
theorem poleOnRadius_lt_iff_spinSq_lt {r r' : ℝ} (hr : Real.sqrt 3 ≤ r)
    (hr' : Real.sqrt 3 ≤ r') :
    poleOnRadius r < poleOnRadius r' ↔ poleOnSpinSq r' < poleOnSpinSq r := by
  have h3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h03 : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  have hnn : 0 ≤ poleOnRadiusSq r := by
    unfold poleOnRadiusSq
    have : 0 < r ^ 2 - 1 := by nlinarith
    have : 0 ≤ r := le_trans h03 hr
    positivity
  unfold poleOnRadius
  rw [Real.sqrt_lt_sqrt_iff hnn,
    poleOnRadiusSq_strictMonoOn.lt_iff_lt (Set.mem_Ici.mpr hr) (Set.mem_Ici.mpr hr'),
    poleOnSpinSq_strictAntiOn.lt_iff_gt (Set.mem_Ici.mpr hr') (Set.mem_Ici.mpr hr)]

/-! ## The spin threshold of the registered `[5.18, 5.21]` band -/

/-- **The `[5.18, 5.21]` band holds exactly the spins `|a| ≤ a*`, `a* ∈ (0.235, 0.236)`.**
    There is `a*` in that interval such that for every spin `a` with `a² ≤ 1` and its pole-on
    orbit radius `r > 1` (`a² = r²(3 − r)/(r + 1)`), the pole-on radius lies in the band iff
    `|a| ≤ a*`. In the proof `a* = √(a²(r*))` with `R(r*) = 5.18` and
    `r* ∈ [119/40, 59503/20000]` (intermediate value theorem); the bracket on `a*` comes from
    `a²` at those two rational radii. The upper edge `5.21` never binds: `R ≤ √27 < 5.21`. -/
theorem poleOn_band_iff_spin_le :
    ∃ aStar : ℝ, aStar ∈ Set.Ioo (235 / 1000 : ℝ) (236 / 1000) ∧
      ∀ a r : ℝ, a ^ 2 ≤ 1 → 1 < r → a ^ 2 = poleOnSpinSq r →
        (poleOnRadius r ∈ Set.Icc (518 / 100 : ℝ) (521 / 100) ↔ |a| ≤ aStar) := by
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h0 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  have h3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h03 : 0 ≤ Real.sqrt 3 := Real.sqrt_nonneg 3
  have hs3 : Real.sqrt 3 ≤ 1 + Real.sqrt 2 := by nlinarith
  have hs32 : Real.sqrt 3 < 2 := by nlinarith
  have hR0 : poleOnRadiusSq (119 / 40) < (518 / 100) ^ 2 := by norm_num [poleOnRadiusSq]
  have hR1 : (518 / 100) ^ 2 < poleOnRadiusSq (59503 / 20000) := by
    norm_num [poleOnRadiusSq]
  have hf0 : poleOnSpinSq (119 / 40) < (236 / 1000) ^ 2 := by norm_num [poleOnSpinSq]
  have hf1 : (235 / 1000) ^ 2 < poleOnSpinSq (59503 / 20000) := by norm_num [poleOnSpinSq]
  have hcont : ContinuousOn poleOnRadiusSq (Set.Icc (119 / 40) (59503 / 20000)) :=
    fun x hx => (hasDerivAt_poleOnRadiusSq x (by nlinarith [hx.1])).continuousAt.continuousWithinAt
  obtain ⟨rs, hrsI, hrs⟩ := intermediate_value_Icc (by norm_num) hcont
    (⟨hR0.le, hR1.le⟩ : (518 / 100 : ℝ) ^ 2 ∈
      Set.Icc (poleOnRadiusSq (119 / 40)) (poleOnRadiusSq (59503 / 20000)))
  have hrs3 : rs ∈ Set.Ici (Real.sqrt 3) := by
    have := hrsI.1
    rw [Set.mem_Ici]
    linarith
  have hr0 : (119 / 40 : ℝ) ∈ Set.Ici (Real.sqrt 3) := by rw [Set.mem_Ici]; linarith
  have hr1 : (59503 / 20000 : ℝ) ∈ Set.Ici (Real.sqrt 3) := by rw [Set.mem_Ici]; linarith
  have anti := poleOnSpinSq_strictAntiOn.antitoneOn
  have hlo : poleOnSpinSq (59503 / 20000) ≤ poleOnSpinSq rs := anti hrs3 hr1 hrsI.2
  have hhi : poleOnSpinSq rs ≤ poleOnSpinSq (119 / 40) := anti hr0 hrs3 hrsI.1
  refine ⟨Real.sqrt (poleOnSpinSq rs), ⟨?_, ?_⟩, ?_⟩
  · rw [Real.lt_sqrt (by norm_num)]
    linarith
  · rw [Real.sqrt_lt' (by norm_num)]
    linarith
  · intro a r ha hr h
    have hI := poleOn_orbit_mem_Icc ha hr h
    have hr3 : Real.sqrt 3 ≤ r := le_trans hs3 hI.1
    have h27 : Real.sqrt 27 ≤ 521 / 100 := by
      rw [Real.sqrt_le_left (by norm_num)]
      norm_num
    have hup : poleOnRadius r ≤ 521 / 100 := (poleOnRadius_mem_Icc ha hr h).2.trans h27
    have e1 : poleOnRadius rs = 518 / 100 := by
      rw [poleOnRadius, hrs, Real.sqrt_sq (by norm_num)]
    rw [Set.mem_Icc, and_iff_left hup, ← e1, ← Real.sqrt_sq_eq_abs, h,
      Real.sqrt_le_sqrt_iff (by linarith), ← not_lt, poleOnRadius_lt_iff_spinSq_lt hr3 hrs3,
      not_lt]

/-! ## Findings about BlackHoleShadowTest (stated as theorems; that file is not edited) -/

/-- **The `[9.6 θ_g, 2√27 θ_g]` spin corridor contains every pole-on diameter.** The extremal
    pole-on diameter coefficient `4(1 + √2) ≈ 9.657` exceeds the corridor's lower edge `9.6`,
    and for every `θ_g ≥ 0` and every spin with `a² ≤ 1` (orbit radius `r > 1`,
    `a² = r²(3 − r)/(r + 1)`), `2R(r)·θ_g ∈ bhshad_w20_kerrSpinDiameterWindow θ_g`. -/
theorem poleOn_diameter_mem_kerrSpinDiameterWindow :
    (96 / 10 : ℝ) < 2 * poleOnRadius (1 + Real.sqrt 2) ∧
      ∀ θ : ℝ, 0 ≤ θ → ∀ a r : ℝ, a ^ 2 ≤ 1 → 1 < r → a ^ 2 = poleOnSpinSq r →
        2 * poleOnRadius r * θ ∈ bhshad_w20_kerrSpinDiameterWindow θ := by
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h0 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  have hs : (14 / 10 : ℝ) < Real.sqrt 2 := by nlinarith
  refine ⟨by rw [poleOn_endpoints.2.2.2.2]; linarith, ?_⟩
  intro θ hθ a r ha hr h
  obtain ⟨hlo, hhi⟩ := poleOnRadius_mem_Icc ha hr h
  simp only [bhshad_w20_kerrSpinDiameterWindow, bhshad_w7_kerrRingPrediction,
    bhshad_w7_shadowDiameterCoeff, bhshad_w7_bardeenCriticalImpact, Set.mem_Icc]
  constructor
  · nlinarith
  · nlinarith

/-- **The extremal pole-on radius against the registered band and the spin prose.** The
    extremal (`a² = 1`) pole-on radius `2(1 + √2) ≈ 4.828`
    1. lies outside the registered band `[5.18, 5.21]` of `KerrShadowCoefficientTest`;
    2. is below `5`, against the `@experiment` prose "~5.0-5.2 for extremal Kerr" and the
       `[5, 6]` band docstring of `kerr_coefficient_in_physical_band`;
    3. is more than `0.36` below `√27`, against "within `±0.2` ... across the full range of spin
       parameters" in the `kerr_shadow_radius_coefficient` docstring;
    4. is below `0.93·√27` (more than `7%` down), against "within ~5% ... for all spin
       parameters" in the module header of BlackHoleShadowTest.
    Pole-on view only; the prose does not restrict the inclination. -/
theorem extremal_poleOn_radius_outside_registered_band :
    poleOnRadius (1 + Real.sqrt 2) ∉
        TestablePrediction.theoreticalBound (alpha := KerrShadowCoefficientTest) ∧
      poleOnRadius (1 + Real.sqrt 2) < 5 ∧
      36 / 100 < Real.sqrt 27 - poleOnRadius (1 + Real.sqrt 2) ∧
      poleOnRadius (1 + Real.sqrt 2) < 93 / 100 * Real.sqrt 27 := by
  have hs : Real.sqrt 2 < 141422 / 100000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have h27 : (5196 / 1000 : ℝ) < Real.sqrt 27 := by
    rw [Real.lt_sqrt (by norm_num)]
    norm_num
  rw [poleOn_endpoints.2.2.2.2]
  refine ⟨fun hmem => ?_, by linarith, by linarith, by linarith⟩
  change 2 * (1 + Real.sqrt 2) ∈ Set.Icc (518 / 100 : ℝ) (521 / 100) at hmem
  linarith [hmem.1]

/-- **The extremal pole-on diameter at M87\*'s `θ_g` is below the prose range "37-44 μas".**
    With `m87_theta_g = 3.8 μas` (BlackHoleShadowTest, cited from EHT Paper VI), the extremal
    pole-on diameter `2·2(1 + √2)·3.8` lies in `(36.69, 36.70)` μas, so it is below `37`. -/
theorem m87_extremal_poleOn_diameter_below_prose_range :
    2 * poleOnRadius (1 + Real.sqrt 2) * (m87_theta_g : ℝ) ∈
        Set.Ioo (3669 / 100 : ℝ) (367 / 10) ∧
      2 * poleOnRadius (1 + Real.sqrt 2) * (m87_theta_g : ℝ) < 37 := by
  have hlo : (1414 / 1000 : ℝ) < Real.sqrt 2 := by
    rw [Real.lt_sqrt (by norm_num)]
    norm_num
  have hhi : Real.sqrt 2 < 14144 / 10000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  rw [poleOn_endpoints.2.2.2.2]
  simp only [m87_theta_g, Set.mem_Ioo]
  push_cast
  refine ⟨⟨by linarith, by linarith⟩, by linarith⟩

#check @photonOrbit_double_root
#check @photonXi_eq_zero_iff
#check @photonEta_add_sq_of_poleOn
#check @poleOn_existsUnique
#check @poleOnRadius_mem_Icc
#check @poleOn_band_iff_spin_le
#check @extremal_poleOn_radius_outside_registered_band

/-! ## Controls -/

/-- Control for `photonXi_eq_zero_iff`: without `a ≠ 0`, or without `r ≠ 1`, the iff fails.
    At `a = 0` Lean's division convention gives `ξ = 0`, but `0 ≠ a²(2) = 4/3`; at `r = 1` it
    gives `ξ = 0` for `a = 1/2`, but `1/4 ≠ a²(1) = 1`. -/
example : photonXi 0 2 = 0 ∧ (0 : ℝ) ^ 2 ≠ poleOnSpinSq 2 ∧
    photonXi (1 / 2) 1 = 0 ∧ (1 / 2 : ℝ) ^ 2 ≠ poleOnSpinSq 1 := by
  norm_num [photonXi, poleOnSpinSq]

/-- Control for `poleOn_orbit_mem_Icc`: without `1 < r` it fails. The spin `a² = 5/12` is also
    reached at the inner root `r = 1/2`, which is outside `[1 + √2, 3]`. -/
example : (5 / 12 : ℝ) = poleOnSpinSq (1 / 2) ∧ (1 / 2 : ℝ) ∉ Set.Icc (1 + Real.sqrt 2) 3 := by
  refine ⟨by norm_num [poleOnSpinSq], fun hm => ?_⟩
  linarith [hm.1, Real.sqrt_nonneg 2]

/-- Control for `poleOn_orbit_mem_Icc`: without `a² ≤ 1` it fails. At `r = 2` the pole-on spin
    is `a² = 4/3 > 1` (a naked singularity), and `2 ∉ [1 + √2, 3]`. -/
example : poleOnSpinSq 2 = 4 / 3 ∧ (2 : ℝ) ∉ Set.Icc (1 + Real.sqrt 2) 3 := by
  have h1 : (1 : ℝ) < Real.sqrt 2 := by
    rw [Real.lt_sqrt (by norm_num)]
    norm_num
  refine ⟨by norm_num [poleOnSpinSq], fun hm => ?_⟩
  linarith [hm.1]

assert_pure_kernel photonOrbit_double_root
assert_pure_kernel photonXi_eq_zero_iff
assert_pure_kernel photonEta_add_sq_of_poleOn
assert_pure_kernel hasDerivAt_poleOnSpinSq
assert_pure_kernel hasDerivAt_poleOnRadiusSq
assert_pure_kernel poleOnSpinSq_strictAntiOn
assert_pure_kernel poleOnRadiusSq_strictMonoOn
assert_pure_kernel poleOn_orbit_mem_Icc
assert_pure_kernel poleOn_endpoints
assert_pure_kernel poleOn_existsUnique
assert_pure_kernel poleOnRadius_mem_Icc
assert_pure_kernel poleOnRadius_lt_iff_spinSq_lt
assert_pure_kernel poleOn_band_iff_spin_le
assert_pure_kernel poleOn_diameter_mem_kerrSpinDiameterWindow
assert_pure_kernel extremal_poleOn_radius_outside_registered_band
assert_pure_kernel m87_extremal_poleOn_diameter_below_prose_range

end

end PhysProof.KerrPoleOnShadow
