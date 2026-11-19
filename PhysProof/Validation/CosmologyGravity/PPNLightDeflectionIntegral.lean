/- @dashboard
id: ppn_light_deflection_integral
label: PPN light deflection as an integral — the 4M/b normalisation and Einstein's 1.75″
domain: cosmology_gravity
phase: 10
difficulty: medium
blocks:
blockedBy: precision_gr_test, ppn_schwarzschild_cassini_tie, classical_and_pta_test, solar_compute_substrate, fundamental_constants_test
desc: Evaluates the line-of-sight integral behind weak-field light bending. For every b ≠ 0, ∫_ℝ b/(b² + z²)^{3/2} dz = 2/b (primitive z/(b²√(b² + z²)), Mathlib's whole-line fundamental theorem of calculus; the half-line z > 0 alone gives 1/b). The transverse gradient ∂U/∂b of U = M/√(b² + z²) is computed as a derivative, and the cited weak-field eikonal formula α = (1 + γ)∫(−∂U/∂b)dz then evaluates to 2(1 + γ)M/b = (4M/b)·ppnShapiroFactor(γ − 1). The deflection ratio to general relativity over Cassini's γ interval is exactly [1 − 10⁻⁶, 1 + 2.2 × 10⁻⁵]. At the solar limb, from the in-tree GM☉, c and R☉, the GR value lies in (1.75118″, 1.75120″); over Cassini's γ interval in (1.75118″, 1.75123″); the γ = 0 value in (0.87559″, 0.87560″); and from CODATA G times the in-tree M☉, over G's whole 1σ interval, in (1.75167″, 1.75175″).
relevance: The PPN tie and PrecisionGRTest cite the light-deflection factor (1 + γ)/2 without computing it. Evaluating the line-of-sight integral in the kernel fixes the normalisation 4M/b, so the cited prefactor (1 + γ) becomes the factor (1 + γ)/2 on Einstein's value, and Einstein's 1.75 arcseconds (the value the 1919 Eddington expeditions tested) follows from encoded solar data. The γ dependence itself enters through the cited weak-field eikonal formula, and the ratio α(γ)/α(1) = (1 + γ)/2 needs only that the integral is nonzero.
diffRationale: Whole-line FTC (integral_of_hasDerivAt_of_tendsto) with integrability from integrable_rpow_neg_one_add_norm_sq rescaled by z ↦ z/b; derivative of √ by HasDerivAt.sqrt; the solar brackets are rational inequalities plus Real.pi_gt_d6 / pi_lt_d6.
ref: C. M. Will, Living Rev. Relativ. 17, 4 (2014); F. W. Dyson, A. S. Eddington, C. Davidson, Phil. Trans. R. Soc. A 220, 291 (1920); A. Einstein, Ann. Phys. 354, 769 (1916)
url: https://doi.org/10.12942/lrr-2014-4
-/

/- PLAIN
A ray of starlight passing the Sun feels a tiny sideways pull at every point of its path. This file adds up all those pulls exactly. The sum along the whole straight line, for a ray passing at distance **b**, comes to 2/b times the strength of the pull, and the stretch after closest approach contributes exactly half of that. Gravity bends light through two channels: the slowing of clocks and the stretching of space. A number **γ** measures the second channel, and the total bend is (1 + γ) times the summed pull. With γ = 1, the value the Schwarzschild solution forces, this gives Einstein's 4GM/(c²b). With γ = 0 (clocks slowed, space not stretched) it gives half of that. Feeding in the Sun's mass parameter and radius already stored in the library gives 1.7512 arcseconds for a ray grazing the Sun's edge: the 1.75″ that the 1919 eclipse expeditions set against the half value of 0.875″. The Cassini radio measurement of γ pins the bend to within about two parts in a hundred thousand of Einstein's value.
confidence: 80
breaks: The rule "bend = (1 + γ) × summed pull" is cited from the weak-field theory, not derived from the field equations here; the straight-line path and the point-mass potential are approximations. No measured deflection is encoded, so nothing here is compared with an eclipse or radio-interferometry measurement. The solar mass parameter's literal has a source note in ClassicalAndPTATest saying it was not re-checked.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="52" r="10" stroke="var(--amber)" fill="var(--amber)" fill-opacity="0.2"/>
  <line x1="4" y1="34" x2="76" y2="34" stroke="var(--text2)" stroke-dasharray="2.5 2.5"/>
  <path d="M4 30 C 26 33, 34 35, 40 36 C 46 37, 56 41, 76 48" stroke="var(--green)"/>
  <line x1="40" y1="36" x2="40" y2="42" stroke="var(--text2)"/>
  <text x="43" y="41" font-size="8" fill="var(--text2)" stroke="none">b</text>
  <text x="58" y="30" font-size="8" fill="var(--green)" stroke="none">α</text>
</svg>
-/

/- REFERENCES
PAPER: C. M. Will, "The Confrontation between General Relativity and Experiment", Living Rev. Relativ. 17, 4 (2014)
  url: https://doi.org/10.12942/lrr-2014-4
  doi: 10.12942/lrr-2014-4
  note: Source cited for the weak-field PPN light-deflection result, total deflection (1 + γ)/2 times 4M/b for a ray of impact parameter b past a point mass M. This module encodes it as the eikonal formula α = (1 + γ)∫(−∂U/∂b)dz along the straight path. Cited, not derived; the section and equation numbers were not re-read in this session.

PAPER: F. W. Dyson, A. S. Eddington, C. Davidson, "A Determination of the Deflection of Light by the Sun's Gravitational Field, from Observations Made at the Total Eclipse of May 29, 1919", Phil. Trans. R. Soc. Lond. A 220, 291-333 (1920)
  url: https://doi.org/10.1098/rsta.1920.0009
  doi: 10.1098/rsta.1920.0009
  note: The eclipse test of the 1.75″ limb deflection against the half value. The DOI resolution was checked in session 1062 (it resolves to Phil. Trans. A 220, p. 291). The paper's measured values are NOT encoded here, and no claim is made about them.

PAPER: A. Einstein, "Die Grundlage der allgemeinen Relativitätstheorie", Ann. Phys. 354 (7), 769-822 (1916)
  url: https://doi.org/10.1002/andp.19163540702
  doi: 10.1002/andp.19163540702
  note: General relativity's limb deflection 4GM/(c²R☉). The Crossref metadata (title, volume, pages) was checked in session 1062. Cited for history only; nothing here depends on it.
-/

import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.Analysis.SpecialFunctions.JapaneseBracket
import Mathlib.MeasureTheory.Measure.Haar.NormedSpace
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Real.Pi.Bounds
import PhysProof.Validation.CosmologyGravity.PPNSchwarzschildCassiniTie
import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest
import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Foundations.InformationThermodynamics.SolarComputeSubstrate
import PhysProof.Util.AssertPureKernel

/-!
# PPN light deflection: the eikonal integral and the normalisation of the (1 + γ)/2 factor

One-line answer: for every `b ≠ 0`, `∫_ℝ b/(b² + z²)^{3/2} dz = 2/b`. With this integral the
cited weak-field eikonal formula `α = (1 + γ) ∫ (−∂U/∂b) dz` for `U = M/√(b² + z²)` evaluates
to `2(1 + γ)M/b = (4M/b) · ppnShapiroFactor (γ − 1)`. Over Cassini's encoded γ interval, the
ratio of the deflection to its `γ = 1` value covers exactly `[1 − 10⁻⁶, 1 + 2.2 × 10⁻⁵]`. At
the solar limb the in-tree literals give `1.75118″ < α_GR < 1.75120″`.

## Main definitions

* `impactPrimitive b z = z/(b²√(b² + z²))`, a primitive of `(b² + z²)^{−3/2}` in `z`.
* `pointMassPotential M b z = M/√(b² + z²)`, the Newtonian potential `U` of a point mass in
  geometric units (`G = c = 1`, `U > 0`, Will's sign convention) at transverse distance `b`
  and line-of-sight coordinate `z`.
* `transverseGradient M b z`, the derivative `∂U/∂b` at fixed `z`, defined by `deriv` (the
  closed form is a theorem, `transverseGradient_eq`).
* `eikonalDeflection γ M b = (1 + γ) * ∫ z, −∂U/∂b`, the cited weak-field formula for the
  angle by which a ray at impact parameter `b` bends toward the mass.
* `sunCompactness = GM☉/(c² R☉)`, from `sunGravParam_m3_s2`, `speedOfLight_m_s`
  (ClassicalAndPTATest) and `InformationThermodynamics.solarRadius_m`.
* `solarLimbDeflection_rad γ`, `solarLimbDeflection_arcsec γ`, the deflection of a ray grazing
  the solar limb, the eikonal deflection at `M = GM☉/c²` and `b = R☉`.

## Main results

### The integral (pure analysis, no physics input)

* `hasDerivAt_impactPrimitive`, `tendsto_impactPrimitive_atTop`/`_atBot` (limits `±1/b²`),
  `integrable_inv_rpow_three_halves`.
* `integral_inv_rpow_three_halves`: `∫_ℝ ((b² + z²)^{3/2})⁻¹ dz = 2/b²` for `b ≠ 0`.
* `integral_impact_kernel`: `∫_ℝ b/(b² + z²)^{3/2} dz = 2/b` for `b ≠ 0`.
* `integral_Ioi_impact_kernel`: the outgoing half-line `z > 0` alone gives `1/b`.

### The deflection

* `transverseGradient_eq`: `∂U/∂b = −M b/(b² + z²)^{3/2}` for `b ≠ 0`.
* `deflection_eq`: `eikonalDeflection γ M b = 2(1 + γ)M/b` for `b ≠ 0`.
* `deflection_eq_shapiroFactor`: `= (4M/b) · ppnShapiroFactor (γ − 1)`; and
  `deflection_eq_ppnDeflectionFactor`: `= (4M/b) · pgr_s995_ppnDeflectionFactor γ`. The
  factor PrecisionGRTest defines and calls the "light-deflection / Shapiro factor" is
  the eikonal deflection divided by its GR value. Division of labour: the γ dependence
  `(1 + γ)` is the cited formula's prefactor, and the ratio `α(γ)/α(1) = (1 + γ)/2` needs
  only that the integral is nonzero; the kernel-evaluated integral fixes the absolute
  normalisation `4M/b` at `γ = 1`, hence the coefficient `(1 + γ)/2` on `4M/b` and the
  1.75″.
* `deflection_gr`: `γ = 1` gives `4M/b`. `deflection_gamma_zero`: `γ = 0` gives `2M/b`, half.
* `schwarzschild_admitted_deflection`: every `γ` admitted by the isotropic Schwarzschild
  spatial expansion (`SchwarzschildPPN.ppn_gamma_iff`) gives `4M/b`.
* `bransDicke_deflection_lt_gr`: for `ω > −2`, `M > 0`, `b > 0`, the Brans–Dicke deflection
  is strictly below the GR value (formalises the light-deflection half of the docstring
  remark on `PPNSchwarzschildCassiniTie.bransDickeGamma_lt_one`; the Shapiro-delay half is
  not treated here).

### Against Cassini and at the solar limb

* `deflection_ratio`: for `M ≠ 0`, `b ≠ 0`, `α(γ)/α(1) = ppnShapiroFactor (γ − 1)`.
* `cassini_deflection_window`: for every `γ ∈ ppn_gamma.interval`, the ratio lies in
  `[1 − 1/10⁶, 1 + 22/10⁶]`. `cassini_deflection_window_image`: the image of the interval is
  exactly that interval, so the window is sharp.
* `solar_limb_deflection_bracket`: `1.75118 < α_GR(limb) < 1.75120` arcseconds.
* `solar_limb_deflection_cassini_bracket`: for every `γ ∈ ppn_gamma.interval`,
  `1.75118 < α(limb) < 1.75123` arcseconds.
* `solar_limb_half_deflection_bracket`: `γ = 0` gives `0.87559 < α < 0.87560` arcseconds.
* `solar_limb_deflection_from_G_mass`: with `GM☉` replaced by `G · M☉`, where `G` is any value
  in the CODATA 2022 1σ interval of `gravitational_constant_scaled` and `M☉` is
  `InformationThermodynamics.solarMass_kg` (4 significant figures), the limb deflection lies
  in `(1.75167″, 1.75175″)`.

### Controls (kernel-checked refutations of nearby false claims)

* `integral_impact_kernel_ne_one_sided`: the whole-line integral is not the one-sided value
  `1/b` (at `b = 1` it is `2`, not `1`).
* `deflection_ratio_needs_mass`: without `M ≠ 0` the window statement is false (at `M = 0`
  the ratio is `0/0 = 0`).
* `half_deflection_excluded_by_cassini`: `γ = 0` and its ratio `1/2` both fall outside the
  Cassini interval and window.
* `scout_window_not_sharp`: the window `[1 − 1.1 × 10⁻⁵, 1 + 2.2 × 10⁻⁵]` proposed in the work
  item contains the image but is strictly larger: `1 − 10⁻⁵` lies in it and not in the image.

## Where it breaks (cited inputs and scope)

* **Cited, not derived:** the weak-field eikonal formula `α = (1 + γ)∫(−∇_⊥U)dz` along the
  unperturbed straight path, for the PPN metric `g_00 = −1 + 2U`, `g_ij = (1 + 2γU)δ_ij` at
  linear order in `U` (Will 2014). `eikonalDeflection` encodes that formula as a definition.
  The kernel evaluates its integral; it does not derive the formula from a null geodesic.
  The point-mass potential, the straight unperturbed path and the linear order in `U` are
  the formula's approximations. Higher-order (`M²/b²`) terms and the solar quadrupole are
  not represented.
* **Units:** geometric (`G = c = 1`). At the solar limb, `M` is `GM☉/c²` in metres and `b`
  is `R☉` in metres, so `M/b` is dimensionless. No dimension type is attached.
* **Data:** `GM☉ = 1.32712440018 × 10²⁰ m³ s⁻²` is ClassicalAndPTATest's literal. Its
  source note says the source was not re-checked and that it differs from the fetched DE430
  value by `≈ 1.8 × 10⁻¹⁰` relative, far below the precision used here.
  `R☉ = 6.957 × 10⁸ m` is the IAU 2015 nominal value in SolarComputeSubstrate.
  `M☉ = 1.989 × 10³⁰ kg` (SolarComputeSubstrate) has 4 significant figures. The CODATA `G`
  record carries the s921 dimension-tag defect noted in FundamentalConstantsTest, which
  does not change its number. The `G · M☉` bracket sits `≈ 3 × 10⁻⁴` above the `GM☉` one.
  The cause is the `M☉` literal, not rounding as such: over CODATA's 1σ interval of `G`,
  `GM☉/G` lies strictly between `1.988 × 10³⁰` and `1.9885 × 10³⁰` kg (kernel-checked in
  an `example` after `solar_limb_deflection_from_G_mass`; `≈ 1.98841 × 10³⁰` at the
  central `G`), so its 4-figure rounding is `1.988 × 10³⁰`. The in-tree `1.989 × 10³⁰` is
  `≈ 2.97 × 10⁻⁴` above `GM☉/G`, more than half a unit in the 4th figure: a legacy
  4-figure value, not the 4-figure rounding of `GM☉/G` with CODATA 2022 `G`. (The
  docstring of `solarMass_kg`, "`M☉ = GM☉/G`", therefore holds only to `≈ 3 × 10⁻⁴`
  with that `G`.) That is why `GM☉` is the primary input.
* **No measured deflection is encoded.** There is no deflection measurement literal in the
  tree, so no `Measurement`, `@experiment` or `TestablePrediction` instance is added. The
  1919 and VLBI values are not compared with anything here. The Cassini window is the
  image of the encoded γ interval (a Shapiro-delay measurement) under the deflection ratio.
* `b ≠ 0` excludes only a degenerate case: at `b = 0` both sides of `integral_impact_kernel`
  are `0` in Lean (the integrand vanishes, and `2/0 = 0`). The physical impact parameter is
  `b > 0`. At `b < 0` the formulas describe the mirror-image ray (`α` changes sign).

Provenance: session 1062, task `claude-ppn-weak-field-deflection-integral-2026-11-19`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.PPNLightDeflectionIntegral

open PhysProof
open PhysProof.PPNSchwarzschildCassiniTie
open PhysProof.Physics.Gravity.SchwarzschildPPN
open MeasureTheory Filter Topology Real Asymptotics

noncomputable section

/-! ## 1. The line-of-sight integral -/

/-- `x^{3/2} = x √x` for `x ≥ 0`. -/
theorem rpow_three_halves {x : ℝ} (hx : 0 ≤ x) : x ^ (3 / 2 : ℝ) = x * √x := by
  rw [Real.sqrt_eq_rpow, show (3 / 2 : ℝ) = 1 + 1 / 2 by norm_num,
    Real.rpow_add' hx (by norm_num), Real.rpow_one]

/-- The primitive `z/(b²√(b² + z²))` of `(b² + z²)^{−3/2}` in `z`. -/
def impactPrimitive (b z : ℝ) : ℝ := z / (b ^ 2 * √(b ^ 2 + z ^ 2))

/-- For `b ≠ 0`, `d/dz [z/(b²√(b² + z²))] = ((b² + z²)^{3/2})⁻¹` at every real `z`. -/
theorem hasDerivAt_impactPrimitive {b : ℝ} (hb : b ≠ 0) (z : ℝ) :
    HasDerivAt (impactPrimitive b) ((b ^ 2 + z ^ 2) ^ (3 / 2 : ℝ))⁻¹ z := by
  have hs : 0 < b ^ 2 + z ^ 2 := by positivity
  have hb2 : 0 < b ^ 2 := by positivity
  have hsq : HasDerivAt (fun z => b ^ 2 + z ^ 2) (2 * z) z := by
    simpa using (hasDerivAt_pow 2 z).const_add (b ^ 2)
  have hsqrt := hsq.sqrt hs.ne'
  have hden := hsqrt.const_mul (b ^ 2)
  have hr : 0 < √(b ^ 2 + z ^ 2) := Real.sqrt_pos.mpr hs
  have h := (hasDerivAt_id' z).div hden (by positivity)
  unfold impactPrimitive
  convert h using 1
  rw [rpow_three_halves hs.le]
  have hr2 : √(b ^ 2 + z ^ 2) ^ 2 = b ^ 2 + z ^ 2 := Real.sq_sqrt hs.le
  set r := √(b ^ 2 + z ^ 2) with hr_def
  rw [← hr2]
  field_simp
  linarith

/-- The primitive is odd in `z`. -/
theorem impactPrimitive_neg (b z : ℝ) : impactPrimitive b (-z) = -impactPrimitive b z := by
  unfold impactPrimitive
  rw [neg_sq, neg_div]

/-- For `b ≠ 0`, `z/(b²√(b² + z²)) → 1/b²` as `z → +∞`. -/
theorem tendsto_impactPrimitive_atTop {b : ℝ} (hb : b ≠ 0) :
    Tendsto (impactPrimitive b) atTop (𝓝 (1 / b ^ 2)) := by
  have h1 : Tendsto (fun z : ℝ => b / z) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop tendsto_id
  have hc : ContinuousAt (fun x : ℝ => (b ^ 2 * √(1 + x ^ 2))⁻¹) 0 :=
    ContinuousAt.inv₀ (by fun_prop) (by simp [hb])
  have h2 := hc.tendsto.comp h1
  simp only [Function.comp_def, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow,
    add_zero, Real.sqrt_one, mul_one] at h2
  rw [one_div]
  refine h2.congr' ?_
  filter_upwards [eventually_gt_atTop 0] with z hz
  unfold impactPrimitive
  have hsq : √(b ^ 2 + z ^ 2) = z * √(1 + (b / z) ^ 2) := by
    have hsplit : b ^ 2 + z ^ 2 = z ^ 2 * (1 + (b / z) ^ 2) := by
      field_simp
      ring
    rw [hsplit, Real.sqrt_mul (sq_nonneg z), Real.sqrt_sq hz.le]
  rw [hsq]
  have : 0 < √(1 + (b / z) ^ 2) := Real.sqrt_pos.mpr (by positivity)
  field_simp

/-- For `b ≠ 0`, `z/(b²√(b² + z²)) → −1/b²` as `z → −∞` (oddness). -/
theorem tendsto_impactPrimitive_atBot {b : ℝ} (hb : b ≠ 0) :
    Tendsto (impactPrimitive b) atBot (𝓝 (-(1 / b ^ 2))) := by
  have h := ((tendsto_impactPrimitive_atTop hb).comp tendsto_neg_atBot_atTop).neg
  refine h.congr' (Eventually.of_forall fun z => ?_)
  simp [impactPrimitive_neg]

/-- For `b ≠ 0`, `z ↦ ((b² + z²)^{3/2})⁻¹` is Lebesgue integrable on `ℝ`: it is
    `|b|⁻³ (1 + (z/b)²)^{−3/2}`, a rescaling of Mathlib's
    `integrable_rpow_neg_one_add_norm_sq` at exponent `3 > 1 = dim ℝ`. -/
theorem integrable_inv_rpow_three_halves {b : ℝ} (hb : b ≠ 0) :
    Integrable (fun z : ℝ => ((b ^ 2 + z ^ 2) ^ (3 / 2 : ℝ))⁻¹) := by
  have h0 : Integrable (fun x : ℝ => ((1 : ℝ) + ‖x‖ ^ 2) ^ (-(3 : ℝ) / 2)) :=
    integrable_rpow_neg_one_add_norm_sq (by simp)
  have h1 := (h0.comp_div hb).const_mul ((|b| ^ 3)⁻¹)
  refine h1.congr (Eventually.of_forall fun z => ?_)
  have hw : 0 < 1 + (z / b) ^ 2 := by positivity
  have hs : 0 < b ^ 2 + z ^ 2 := by positivity
  have hab : 0 < |b| := abs_pos.mpr hb
  simp only [Real.norm_eq_abs, sq_abs]
  rw [neg_div, Real.rpow_neg hw.le, rpow_three_halves hw.le, rpow_three_halves hs.le]
  have hsplit : b ^ 2 + z ^ 2 = |b| ^ 2 * (1 + (z / b) ^ 2) := by
    rw [sq_abs]; field_simp
  have hsqrt : √(b ^ 2 + z ^ 2) = |b| * √(1 + (z / b) ^ 2) := by
    rw [hsplit, Real.sqrt_mul (by positivity), Real.sqrt_sq hab.le]
  rw [hsqrt, hsplit]
  have : 0 < √(1 + (z / b) ^ 2) := Real.sqrt_pos.mpr hw
  field_simp

/-- **`∫_ℝ (b² + z²)^{−3/2} dz = 2/b²` for every `b ≠ 0`.** Whole-line FTC
    (`integral_of_hasDerivAt_of_tendsto`) with the primitive `impactPrimitive b`, whose limits
    are `±1/b²`. -/
theorem integral_inv_rpow_three_halves {b : ℝ} (hb : b ≠ 0) :
    ∫ z : ℝ, ((b ^ 2 + z ^ 2) ^ (3 / 2 : ℝ))⁻¹ = 2 / b ^ 2 := by
  rw [integral_of_hasDerivAt_of_tendsto (hasDerivAt_impactPrimitive hb)
    (integrable_inv_rpow_three_halves hb) (tendsto_impactPrimitive_atBot hb)
    (tendsto_impactPrimitive_atTop hb)]
  ring

/-- **The impact-parameter kernel integrates to `2/b`.** For every `b ≠ 0`,
    `∫_ℝ b/(b² + z²)^{3/2} dz = 2/b`. At `b = 0` both sides are `0` in Lean (zero integrand,
    `2/0 = 0`), so `b ≠ 0` excludes only that degenerate case. -/
theorem integral_impact_kernel {b : ℝ} (hb : b ≠ 0) :
    ∫ z : ℝ, b / (b ^ 2 + z ^ 2) ^ (3 / 2 : ℝ) = 2 / b := by
  simp_rw [div_eq_mul_inv b]
  rw [integral_const_mul, integral_inv_rpow_three_halves hb]
  field_simp

/-- **Each half of the ray contributes half.** For every `b ≠ 0`,
    `∫_{z > 0} b/(b² + z²)^{3/2} dz = 1/b` (the primitive vanishes at `z = 0`). -/
theorem integral_Ioi_impact_kernel {b : ℝ} (hb : b ≠ 0) :
    ∫ z in Set.Ioi (0 : ℝ), b / (b ^ 2 + z ^ 2) ^ (3 / 2 : ℝ) = 1 / b := by
  simp_rw [div_eq_mul_inv b]
  rw [integral_const_mul, integral_Ioi_of_hasDerivAt_of_tendsto'
    (fun z _ => hasDerivAt_impactPrimitive hb z)
    (integrable_inv_rpow_three_halves hb).integrableOn (tendsto_impactPrimitive_atTop hb)]
  simp only [impactPrimitive, zero_div, sub_zero]
  field_simp

/-! ## 2. The transverse gradient of the point-mass potential -/

/-- The Newtonian potential of a point mass `M` in geometric units (`G = c = 1`, `U > 0`), at
    transverse distance `b` from the mass and coordinate `z` along the unperturbed ray. -/
def pointMassPotential (M b z : ℝ) : ℝ := M / √(b ^ 2 + z ^ 2)

/-- The transverse gradient `∂U/∂b` at fixed `z`, defined as a derivative. -/
def transverseGradient (M b z : ℝ) : ℝ := deriv (fun b' => pointMassPotential M b' z) b

/-- For `b ≠ 0`, `∂U/∂b = −M b/(b² + z²)^{3/2}` at every `z`. -/
theorem hasDerivAt_pointMassPotential (M : ℝ) {b : ℝ} (hb : b ≠ 0) (z : ℝ) :
    HasDerivAt (fun b' => pointMassPotential M b' z)
      (-(M * (b / (b ^ 2 + z ^ 2) ^ (3 / 2 : ℝ)))) b := by
  have hs : 0 < b ^ 2 + z ^ 2 := by positivity
  have hsq : HasDerivAt (fun b' => b' ^ 2 + z ^ 2) (2 * b) b := by
    simpa using (hasDerivAt_pow 2 b).add_const (z ^ 2)
  have hsqrt := hsq.sqrt hs.ne'
  have hr : 0 < √(b ^ 2 + z ^ 2) := Real.sqrt_pos.mpr hs
  have h := (hasDerivAt_const b M).div hsqrt hr.ne'
  unfold pointMassPotential
  convert h using 1
  rw [rpow_three_halves hs.le]
  have hr2 : √(b ^ 2 + z ^ 2) ^ 2 = b ^ 2 + z ^ 2 := Real.sq_sqrt hs.le
  set r := √(b ^ 2 + z ^ 2) with hr_def
  rw [← hr2]
  field_simp
  ring

/-- Closed form of the transverse gradient for `b ≠ 0`. -/
theorem transverseGradient_eq (M : ℝ) {b : ℝ} (hb : b ≠ 0) (z : ℝ) :
    transverseGradient M b z = -(M * (b / (b ^ 2 + z ^ 2) ^ (3 / 2 : ℝ))) :=
  (hasDerivAt_pointMassPotential M hb z).deriv

/-- For `M > 0` and `b > 0` the transverse gradient is strictly negative: the pull points
    back toward the mass at every point of the ray. -/
theorem transverseGradient_neg {M b : ℝ} (hM : 0 < M) (hb : 0 < b) (z : ℝ) :
    transverseGradient M b z < 0 := by
  rw [transverseGradient_eq M hb.ne' z, neg_lt_zero]
  have : 0 < (b ^ 2 + z ^ 2) ^ (3 / 2 : ℝ) := Real.rpow_pos_of_pos (by positivity) _
  positivity

/-! ## 3. The eikonal deflection (cited formula, evaluated integral) -/

/-- **The weak-field eikonal deflection (cited formula).** The angle by which a ray of impact
    parameter `b` bends toward a point mass `M` in the PPN metric with parameter `γ`, at
    linear order in `U` along the unperturbed straight path:
    `α = (1 + γ) ∫_ℝ (−∂U/∂b) dz` (Will 2014, cited; not derived from a null geodesic here). -/
def eikonalDeflection (γ M b : ℝ) : ℝ := (1 + γ) * ∫ z : ℝ, -transverseGradient M b z

/-- **The deflection integral evaluates to `2(1 + γ)M/b`.** For every real `γ`, `M` and every
    `b ≠ 0`: `(1 + γ) ∫_ℝ (−∂U/∂b) dz = 2(1 + γ)M/b`, by `transverseGradient_eq` and
    `integral_impact_kernel`. -/
theorem deflection_eq (γ M : ℝ) {b : ℝ} (hb : b ≠ 0) :
    eikonalDeflection γ M b = 2 * (1 + γ) * M / b := by
  unfold eikonalDeflection
  have h : (fun z => -transverseGradient M b z) =
      fun z => M * (b / (b ^ 2 + z ^ 2) ^ (3 / 2 : ℝ)) := by
    funext z
    rw [transverseGradient_eq M hb z, neg_neg]
  rw [h, integral_const_mul, integral_impact_kernel hb]
  ring

/-- **The PPN factor is the integral divided by its GR value.** For `b ≠ 0`,
    `eikonalDeflection γ M b = (4M/b) · ppnShapiroFactor (γ − 1)`, with PrecisionGRTest's
    `ppnShapiroFactor γ_dev = 1 + γ_dev/2 = (1 + γ)/2`. -/
theorem deflection_eq_shapiroFactor (γ M : ℝ) {b : ℝ} (hb : b ≠ 0) :
    eikonalDeflection γ M b = 4 * M / b * ppnShapiroFactor (γ - 1) := by
  rw [deflection_eq γ M hb, ppnShapiroFactor]
  ring

/-- The same with PrecisionGRTest's `pgr_s995_ppnDeflectionFactor γ = (1 + γ)/2`. -/
theorem deflection_eq_ppnDeflectionFactor (γ M : ℝ) {b : ℝ} (hb : b ≠ 0) :
    eikonalDeflection γ M b = 4 * M / b * pgr_s995_ppnDeflectionFactor γ := by
  rw [deflection_eq γ M hb, pgr_s995_ppnDeflectionFactor]
  ring

/-- **General relativity (`γ = 1`): `α = 4M/b`.** -/
theorem deflection_gr (M : ℝ) {b : ℝ} (hb : b ≠ 0) : eikonalDeflection 1 M b = 4 * M / b := by
  rw [deflection_eq 1 M hb]
  ring

/-- **`γ = 0` (no spatial curvature): `α = 2M/b`, half the GR value.** -/
theorem deflection_gamma_zero (M : ℝ) {b : ℝ} (hb : b ≠ 0) :
    eikonalDeflection 0 M b = 2 * M / b := by
  rw [deflection_eq 0 M hb]
  ring

/-- For `1 + γ > 0`, `M > 0`, `b > 0` the deflection is strictly positive, i.e. toward the
    mass. -/
theorem eikonalDeflection_pos {γ M b : ℝ} (hγ : 0 < 1 + γ) (hM : 0 < M) (hb : 0 < b) :
    0 < eikonalDeflection γ M b := by
  rw [deflection_eq γ M hb.ne']
  positivity

/-- **The Schwarzschild-admitted γ gives Einstein's `4M/b`.** For every real `γ`: if
    `(1 + u/2)⁴ − (1 + 2γu) = o(u)` as `u → 0⁺` (the isotropic Schwarzschild spatial
    factor, `SchwarzschildPPN.ppn_gamma_iff`), then `eikonalDeflection γ M b = 4M/b` for
    every `M` and every `b ≠ 0`. -/
theorem schwarzschild_admitted_deflection (γ : ℝ)
    (h : (fun u => ppnSpatial u - (1 + 2 * γ * u)) =o[𝓝[>] 0] (fun u => u))
    (M : ℝ) {b : ℝ} (hb : b ≠ 0) :
    eikonalDeflection γ M b = 4 * M / b := by
  rw [(ppn_gamma_iff γ).mp h]
  exact deflection_gr M hb

/-- **Brans–Dicke bends light less than general relativity.** For `ω > −2`, `M > 0`, `b > 0`:
    `eikonalDeflection (bransDickeGamma ω) M b < eikonalDeflection 1 M b`, because
    `γ(ω) < 1` (`bransDickeGamma_lt_one`, with the cited Brans–Dicke formula). -/
theorem bransDicke_deflection_lt_gr {ω M b : ℝ} (hω : -2 < ω) (hM : 0 < M) (hb : 0 < b) :
    eikonalDeflection (bransDickeGamma ω) M b < eikonalDeflection 1 M b := by
  rw [deflection_eq _ M hb.ne', deflection_eq _ M hb.ne']
  have h := bransDickeGamma_lt_one ω hω
  have hMb : 0 < M / b := div_pos hM hb
  have e1 : 2 * (1 + bransDickeGamma ω) * M / b = 2 * (1 + bransDickeGamma ω) * (M / b) := by
    ring
  have e2 : 2 * (1 + 1) * M / b = 2 * (1 + 1) * (M / b) := by ring
  rw [e1, e2]
  have : 2 * (1 + bransDickeGamma ω) < 2 * (1 + 1) := by linarith
  exact mul_lt_mul_of_pos_right this hMb

/-! ## 4. The deflection ratio over Cassini's γ interval -/

/-- **The deflection ratio is the PPN factor.** For `M ≠ 0` and `b ≠ 0`:
    `α(γ)/α(1) = ppnShapiroFactor (γ − 1) = (1 + γ)/2`. -/
theorem deflection_ratio (γ : ℝ) {M b : ℝ} (hM : M ≠ 0) (hb : b ≠ 0) :
    eikonalDeflection γ M b / eikonalDeflection 1 M b = ppnShapiroFactor (γ - 1) := by
  rw [deflection_eq_shapiroFactor γ M hb, deflection_gr M hb]
  have : 4 * M / b ≠ 0 := div_ne_zero (mul_ne_zero (by norm_num) hM) hb
  field_simp

/-- **Cassini's γ interval maps the deflection ratio into `[1 − 10⁻⁶, 1 + 2.2 × 10⁻⁵]`.** For
    `M ≠ 0`, `b ≠ 0` and every `γ ∈ ppn_gamma.interval = [0.999998, 1.000044]`. The window is
    sharp (`cassini_deflection_window_image`). PrecisionGRTest's
    `cassini_shapiro_factor_matches_derived` proves the looser
    `[1 − 22/10⁶, 1 + 44/10⁶]`. -/
theorem cassini_deflection_window {M b : ℝ} (hM : M ≠ 0) (hb : b ≠ 0) (γ : ℝ)
    (hγ : γ ∈ ppn_gamma.interval) :
    eikonalDeflection γ M b / eikonalDeflection 1 M b ∈
      Set.Icc (1 - 1 / 1000000 : ℝ) (1 + 22 / 1000000) := by
  rw [deflection_ratio γ hM hb, ppnShapiroFactor]
  rw [cassini_interval_eq, Set.mem_Icc] at hγ
  rw [Set.mem_Icc]
  constructor <;> linarith [hγ.1, hγ.2]

/-- **The window is exactly the image.** For `M ≠ 0`, `b ≠ 0`, the image of Cassini's γ
    interval under `γ ↦ α(γ)/α(1)` is exactly `[1 − 1/10⁶, 1 + 22/10⁶]`. -/
theorem cassini_deflection_window_image {M b : ℝ} (hM : M ≠ 0) (hb : b ≠ 0) :
    (fun γ => eikonalDeflection γ M b / eikonalDeflection 1 M b) '' ppn_gamma.interval =
      Set.Icc (1 - 1 / 1000000 : ℝ) (1 + 22 / 1000000) := by
  ext t
  constructor
  · rintro ⟨γ, hγ, rfl⟩
    exact cassini_deflection_window hM hb γ hγ
  · intro ht
    rw [Set.mem_Icc] at ht
    refine ⟨2 * t - 1, ?_, ?_⟩
    · rw [cassini_interval_eq, Set.mem_Icc]
      constructor <;> linarith [ht.1, ht.2]
    · simp only
      rw [deflection_ratio _ hM hb, ppnShapiroFactor]
      ring

/-! ## 5. The solar limb -/

/-- The Sun's compactness at its limb, `GM☉/(c² R☉)`, from ClassicalAndPTATest's
    `sunGravParam_m3_s2` and `speedOfLight_m_s` and SolarComputeSubstrate's `solarRadius_m`.
    The geometric mass `GM☉/c²` is about `1476.6 m`. -/
def sunCompactness : ℝ :=
  (sunGravParam_m3_s2 : ℝ) / (speedOfLight_m_s : ℝ) ^ 2 /
    (InformationThermodynamics.solarRadius_m : ℝ)

/-- The PPN deflection, in radians, of a ray grazing the solar limb: the eikonal deflection
    at `M = GM☉/c²` and `b = R☉` (both in metres). -/
def solarLimbDeflection_rad (γ : ℝ) : ℝ :=
  eikonalDeflection γ ((sunGravParam_m3_s2 : ℝ) / (speedOfLight_m_s : ℝ) ^ 2)
    (InformationThermodynamics.solarRadius_m : ℝ)

/-- Arcseconds per radian, `648000/π`. -/
def arcsecPerRad : ℝ := 648000 / π

/-- The solar-limb deflection in arcseconds. -/
def solarLimbDeflection_arcsec (γ : ℝ) : ℝ := solarLimbDeflection_rad γ * arcsecPerRad

/-- `α_limb(γ) = 2(1 + γ) · GM☉/(c² R☉)` radians. -/
theorem solarLimbDeflection_rad_eq (γ : ℝ) :
    solarLimbDeflection_rad γ = 2 * (1 + γ) * sunCompactness := by
  have hR : (InformationThermodynamics.solarRadius_m : ℝ) ≠ 0 := by
    norm_num [InformationThermodynamics.solarRadius_m]
  rw [solarLimbDeflection_rad, deflection_eq γ _ hR, sunCompactness]
  ring

/-- Rational enclosure of the compactness: `2.122502 × 10⁻⁶ < GM☉/(c² R☉) < 2.122503 × 10⁻⁶`. -/
theorem sunCompactness_bounds :
    (2122502 / 10 ^ 12 : ℝ) < sunCompactness ∧ sunCompactness < 2122503 / 10 ^ 12 := by
  unfold sunCompactness sunGravParam_m3_s2 speedOfLight_m_s InformationThermodynamics.solarRadius_m
  constructor <;> norm_num

/-- From radians to an arcsecond bracket: if `lo · 3.141593 < x · 648000 < hi · 3.141592` with
    `lo, hi ≥ 0`, then `lo < x · (648000/π) < hi` (Mathlib's `pi_gt_d6`, `pi_lt_d6`). -/
theorem arcsec_bracket {x lo hi : ℝ} (hlo0 : 0 ≤ lo) (hhi0 : 0 ≤ hi)
    (hlo : lo * 3.141593 < x * 648000) (hhi : x * 648000 < hi * 3.141592) :
    lo < x * arcsecPerRad ∧ x * arcsecPerRad < hi := by
  have hpi1 := Real.pi_gt_d6
  have hpi2 := Real.pi_lt_d6
  rw [arcsecPerRad, ← mul_div_assoc]
  constructor
  · rw [lt_div_iff₀ Real.pi_pos]
    nlinarith
  · rw [div_lt_iff₀ Real.pi_pos]
    nlinarith

/-- **Einstein's 1.75″ from the encoded solar data** (the value the 1919 Eddington
    expeditions tested against the half value). The GR (`γ = 1`) deflection of a ray grazing
    the solar limb lies in `(1.75118″, 1.75120″)`. -/
theorem solar_limb_deflection_bracket :
    (175118 / 100000 : ℝ) < solarLimbDeflection_arcsec 1 ∧
      solarLimbDeflection_arcsec 1 < 175120 / 100000 := by
  obtain ⟨h1, h2⟩ := sunCompactness_bounds
  unfold solarLimbDeflection_arcsec
  rw [solarLimbDeflection_rad_eq]
  apply arcsec_bracket (by norm_num) (by norm_num) <;> nlinarith

/-- **The limb deflection over Cassini's γ interval.** For every `γ ∈ ppn_gamma.interval`,
    `1.75118″ < α_limb(γ) < 1.75123″`. -/
theorem solar_limb_deflection_cassini_bracket (γ : ℝ) (hγ : γ ∈ ppn_gamma.interval) :
    (175118 / 100000 : ℝ) < solarLimbDeflection_arcsec γ ∧
      solarLimbDeflection_arcsec γ < 175123 / 100000 := by
  obtain ⟨h1, h2⟩ := sunCompactness_bounds
  rw [cassini_interval_eq, Set.mem_Icc] at hγ
  obtain ⟨hg1, hg2⟩ := hγ
  unfold solarLimbDeflection_arcsec
  rw [solarLimbDeflection_rad_eq]
  apply arcsec_bracket (by norm_num) (by norm_num) <;> nlinarith

/-- **The half value.** At `γ = 0` the limb deflection lies in `(0.87559″, 0.87560″)`, half of
    the GR value. The 1919 eclipse expeditions tested 1.75″ against this half value. -/
theorem solar_limb_half_deflection_bracket :
    (87559 / 100000 : ℝ) < solarLimbDeflection_arcsec 0 ∧
      solarLimbDeflection_arcsec 0 < 87560 / 100000 := by
  obtain ⟨h1, h2⟩ := sunCompactness_bounds
  unfold solarLimbDeflection_arcsec
  rw [solarLimbDeflection_rad_eq]
  apply arcsec_bracket (by norm_num) (by norm_num) <;> nlinarith

/-- The limb deflection with `GM☉` replaced by `G · M☉`, for `G = g × 10⁻¹¹` in SI units and
    `M☉ = InformationThermodynamics.solarMass_kg`: `4 G M☉/(c² R☉) · 648000/π` arcseconds. -/
def solarLimbDeflectionGM_arcsec (g : ℝ) : ℝ :=
  4 * (g / 10 ^ 11 * (InformationThermodynamics.solarMass_kg : ℝ)) /
      ((speedOfLight_m_s : ℝ) ^ 2 * (InformationThermodynamics.solarRadius_m : ℝ)) * arcsecPerRad

/-- `solarLimbDeflectionGM_arcsec g` is the eikonal GR deflection at `M = G M☉/c²`,
    `b = R☉`, converted to arcseconds. -/
theorem solarLimbDeflectionGM_arcsec_eq (g : ℝ) :
    solarLimbDeflectionGM_arcsec g =
      eikonalDeflection 1 (g / 10 ^ 11 * (InformationThermodynamics.solarMass_kg : ℝ) /
          (speedOfLight_m_s : ℝ) ^ 2) (InformationThermodynamics.solarRadius_m : ℝ) *
        arcsecPerRad := by
  have hR : (InformationThermodynamics.solarRadius_m : ℝ) ≠ 0 := by
    norm_num [InformationThermodynamics.solarRadius_m]
  have hc : (speedOfLight_m_s : ℝ) ≠ 0 := by norm_num [speedOfLight_m_s]
  rw [solarLimbDeflectionGM_arcsec, deflection_gr _ hR]
  field_simp

/-- **Cross-check from `G` and `M☉`, over CODATA's whole 1σ interval of `G`.** For every
    `g ∈ gravitational_constant_scaled.interval = [6.67415, 6.67445]`, the GR limb deflection
    computed from `G = g × 10⁻¹¹`, the 4-significant-figure `M☉ = 1.989 × 10³⁰ kg`, `c` and
    `R☉` lies in `(1.75167″, 1.75175″)`. This is about `3 × 10⁻⁴` above the `GM☉` bracket
    because the in-tree `M☉ = 1.989 × 10³⁰ kg` is `≈ 2.97 × 10⁻⁴` above
    `GM☉/G ≈ 1.98841 × 10³⁰ kg`. It is a legacy 4-figure value, not the 4-figure rounding
    of `GM☉/G`, which is `1.988 × 10³⁰` over the whole 1σ interval of `G` (the `example`
    below). -/
theorem solar_limb_deflection_from_G_mass (g : ℝ)
    (hg : g ∈ gravitational_constant_scaled.interval) :
    (175167 / 100000 : ℝ) < solarLimbDeflectionGM_arcsec g ∧
      solarLimbDeflectionGM_arcsec g < 175175 / 100000 := by
  rw [Measurement.interval, Set.mem_Icc] at hg
  simp only [gravitational_constant_scaled] at hg
  push_cast at hg
  obtain ⟨hg1, hg2⟩ := hg
  unfold solarLimbDeflectionGM_arcsec
  apply arcsec_bracket (by norm_num) (by norm_num)
  · unfold InformationThermodynamics.solarMass_kg speedOfLight_m_s
      InformationThermodynamics.solarRadius_m
    push_cast
    linarith
  · unfold InformationThermodynamics.solarMass_kg speedOfLight_m_s
      InformationThermodynamics.solarRadius_m
    push_cast
    linarith

/-- Why the `G · M☉` bracket sits above the `GM☉` one: for every `G` in CODATA's 1σ
    interval, `1.988 × 10³⁰ < GM☉/G < 1.9885 × 10³⁰` kg. The 4-figure rounding of `GM☉/G` is
    therefore `1.988 × 10³⁰`, and the in-tree `solarMass_kg = 1.989 × 10³⁰` lies more than
    half a unit in the 4th figure above it. -/
example (g : ℝ) (hg : g ∈ gravitational_constant_scaled.interval) :
    (1988 * 10 ^ 27 : ℝ) < (sunGravParam_m3_s2 : ℝ) / (g / 10 ^ 11) ∧
      (sunGravParam_m3_s2 : ℝ) / (g / 10 ^ 11) < 19885 * 10 ^ 26 ∧
      (19885 * 10 ^ 26 : ℝ) < (InformationThermodynamics.solarMass_kg : ℝ) := by
  rw [Measurement.interval, Set.mem_Icc] at hg
  simp only [gravitational_constant_scaled] at hg
  push_cast at hg
  obtain ⟨hg1, hg2⟩ := hg
  have hpos : (0 : ℝ) < g / 10 ^ 11 := by
    apply div_pos _ (by norm_num)
    linarith
  unfold sunGravParam_m3_s2 InformationThermodynamics.solarMass_kg
  push_cast
  refine ⟨?_, ?_, by norm_num⟩
  · rw [lt_div_iff₀ hpos]
    nlinarith
  · rw [div_lt_iff₀ hpos]
    nlinarith

/-! ## 6. Controls -/

/-- **Control: the whole line is not one half-line.** At `b = 1` the whole-line integral is
    `2`, not the one-sided value `1` (`integral_Ioi_impact_kernel`). -/
theorem integral_impact_kernel_ne_one_sided :
    ∫ z : ℝ, (1 : ℝ) / (1 ^ 2 + z ^ 2) ^ (3 / 2 : ℝ) ≠ 1 / 1 := by
  rw [integral_impact_kernel one_ne_zero]
  norm_num

/-- **Control: `M ≠ 0` is load-bearing in `cassini_deflection_window`.** Without it the
    statement is false: at `M = 0`, `b = 1`, `γ = 1` the ratio is `0/0 = 0`, outside the
    window. -/
theorem deflection_ratio_needs_mass :
    ¬ ∀ M b : ℝ, b ≠ 0 → ∀ γ ∈ ppn_gamma.interval,
      eikonalDeflection γ M b / eikonalDeflection 1 M b ∈
        Set.Icc (1 - 1 / 1000000 : ℝ) (1 + 22 / 1000000) := by
  intro h
  have h0 := h 0 1 one_ne_zero 1 gr_prediction_mem_ppn_gamma_interval
  rw [deflection_gr 0 one_ne_zero, Set.mem_Icc] at h0
  norm_num at h0

/-- **Control: Cassini excludes the half deflection.** `γ = 0` is outside
    `ppn_gamma.interval`, and its ratio `1/2` (for any `M ≠ 0`, `b ≠ 0`) is outside the
    window. -/
theorem half_deflection_excluded_by_cassini {M b : ℝ} (hM : M ≠ 0) (hb : b ≠ 0) :
    (0 : ℝ) ∉ ppn_gamma.interval ∧
      eikonalDeflection 0 M b / eikonalDeflection 1 M b ∉
        Set.Icc (1 - 1 / 1000000 : ℝ) (1 + 22 / 1000000) := by
  refine ⟨?_, ?_⟩
  · rw [cassini_interval_eq, Set.mem_Icc]
    norm_num
  · rw [deflection_ratio 0 hM hb, ppnShapiroFactor, Set.mem_Icc]
    norm_num

/-- **Control: the work item's window was not sharp.** `1 − 10⁻⁵` lies in the proposed
    `[1 − 1.1 × 10⁻⁵, 1 + 2.2 × 10⁻⁵]` but not in the image of Cassini's interval (for any
    `M ≠ 0`, `b ≠ 0`). The image's lower edge is `1 − 10⁻⁶` because Cassini's lower edge on
    `γ − 1` is `−2 × 10⁻⁶`. -/
theorem scout_window_not_sharp {M b : ℝ} (hM : M ≠ 0) (hb : b ≠ 0) :
    (1 - 1 / 100000 : ℝ) ∈ Set.Icc (1 - 11 / 1000000 : ℝ) (1 + 22 / 1000000) ∧
      (1 - 1 / 100000 : ℝ) ∉
        (fun γ => eikonalDeflection γ M b / eikonalDeflection 1 M b) '' ppn_gamma.interval := by
  refine ⟨?_, ?_⟩
  · rw [Set.mem_Icc]
    norm_num
  · rw [cassini_deflection_window_image hM hb, Set.mem_Icc]
    norm_num

/-! ## Inline checks and concrete instances -/

#check @integral_inv_rpow_three_halves
#check @integral_impact_kernel
#check @integral_Ioi_impact_kernel
#check @transverseGradient_eq
#check @deflection_eq
#check @deflection_eq_shapiroFactor
#check @cassini_deflection_window
#check @cassini_deflection_window_image
#check @solar_limb_deflection_bracket
#check @solar_limb_deflection_from_G_mass

/-- Concrete instance: at `b = 2` the kernel integrates to `1`. -/
example : ∫ z : ℝ, (2 : ℝ) / (2 ^ 2 + z ^ 2) ^ (3 / 2 : ℝ) = 1 := by
  rw [integral_impact_kernel two_ne_zero]
  norm_num

/-- Concrete instance: at `γ = 1`, `M = 1`, `b = 4` the deflection is `1`. -/
example : eikonalDeflection 1 1 4 = 1 := by
  rw [deflection_gr 1 (by norm_num)]
  norm_num

/-- Concrete instance: at Cassini's central value `γ = 1.000021` the ratio is
    `1 + 1.05 × 10⁻⁵`. -/
example : eikonalDeflection 1.000021 1 1 / eikonalDeflection 1 1 1 = 1 + 105 / 10000000 := by
  rw [deflection_ratio _ one_ne_zero one_ne_zero, ppnShapiroFactor]
  norm_num

/-- Concrete instance: the Brans–Dicke value at `ω = 0` (`γ = 1/2`) bends light by `3/4` of the
    GR value. -/
example : eikonalDeflection (bransDickeGamma 0) 1 1 / eikonalDeflection 1 1 1 = 3 / 4 := by
  rw [deflection_ratio _ one_ne_zero one_ne_zero, ppnShapiroFactor, bransDickeGamma]
  norm_num

assert_pure_kernel rpow_three_halves
assert_pure_kernel hasDerivAt_impactPrimitive
assert_pure_kernel impactPrimitive_neg
assert_pure_kernel tendsto_impactPrimitive_atTop
assert_pure_kernel tendsto_impactPrimitive_atBot
assert_pure_kernel integrable_inv_rpow_three_halves
assert_pure_kernel integral_inv_rpow_three_halves
assert_pure_kernel integral_impact_kernel
assert_pure_kernel integral_Ioi_impact_kernel
assert_pure_kernel hasDerivAt_pointMassPotential
assert_pure_kernel transverseGradient_eq
assert_pure_kernel transverseGradient_neg
assert_pure_kernel deflection_eq
assert_pure_kernel deflection_eq_shapiroFactor
assert_pure_kernel deflection_eq_ppnDeflectionFactor
assert_pure_kernel deflection_gr
assert_pure_kernel deflection_gamma_zero
assert_pure_kernel eikonalDeflection_pos
assert_pure_kernel schwarzschild_admitted_deflection
assert_pure_kernel bransDicke_deflection_lt_gr
assert_pure_kernel deflection_ratio
assert_pure_kernel cassini_deflection_window
assert_pure_kernel cassini_deflection_window_image
assert_pure_kernel solarLimbDeflection_rad_eq
assert_pure_kernel sunCompactness_bounds
assert_pure_kernel arcsec_bracket
assert_pure_kernel solar_limb_deflection_bracket
assert_pure_kernel solar_limb_deflection_cassini_bracket
assert_pure_kernel solar_limb_half_deflection_bracket
assert_pure_kernel solarLimbDeflectionGM_arcsec_eq
assert_pure_kernel solar_limb_deflection_from_G_mass
assert_pure_kernel integral_impact_kernel_ne_one_sided
assert_pure_kernel deflection_ratio_needs_mass
assert_pure_kernel half_deflection_excluded_by_cassini
assert_pure_kernel scout_window_not_sharp

end

end PhysProof.PPNLightDeflectionIntegral
