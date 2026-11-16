/- @dashboard
id: schwarzschild_isotropic_ppn
label: Schwarzschild in Isotropic Coordinates — PPN γ = β = 1 and Surface Gravity κ = 1/(4M)
domain: cosmology_gravity
phase: 8
difficulty: easy
blocks:
blockedBy: photon_sphere_geodesic
desc: Pulls the (cited) Schwarzschild line element back along the isotropic radius r = ρ(1 + M/2ρ)², proves the spatial part is conformally flat ((dr/dρ)²/f = (r/ρ)² = (1 + M/2ρ)⁴ off the isotropic horizon ρ = M/2), that the chart ρ > M/2 covers the exterior r > 2M exactly once, and that the weak-field expansion in U = M/ρ forces the PPN coefficients — the U-coefficient of −g_tt is −2, β = 1 and γ = 1 — each as an iff against a little-o remainder, with explicit remainder bounds. Derives the surface gravity κ = f'(2M)/2 = 1/(4M) from a HasDerivAt of the in-tree lapse, checks the same value from the isotropic chart, and derives T_H = 1/(8πM), dM = (κ/8π) dA, T dS/dM = 1 and the Smarr relation.
relevance: PrecisionGRTest.lean takes γ = β = 1 as the GR prediction and BekensteinTest.lean asserts κ := 1/(4M); this module derives both from the Schwarzschild lapse instead of stating them.
diffRationale: Rational-function identities (field_simp/ring), HasDerivAt calculus, a generic coefficient-uniqueness lemma for little-o expansions (isLittleO_irrefl), transfer along ρ ↦ M/ρ from atTop to 𝓝[>] 0, and an explicit inverse of the isotropic radius via Real.sqrt.
ref: K. Schwarzschild, Sitzungsber. Preuss. Akad. Wiss. Berlin (1916) 189; C. M. Will, Living Rev. Relativ. 17, 4 (2014); J. M. Bardeen, B. Carter, S. W. Hawking, Commun. Math. Phys. 31, 161 (1973); S. W. Hawking, Commun. Math. Phys. 43, 199 (1975)
url: https://doi.org/10.12942/lrr-2014-4
-/

/- NARRATIVE
This module starts from the Schwarzschild lapse f(r) = 1 - 2M/r already in the tree
(PhotonSphere.schwarzschildLapse) and the cited line element
ds^2 = -f dt^2 + dr^2/f + r^2 dOmega^2. It changes the radial coordinate to the isotropic
radius rho with r = rho (1 + M/(2 rho))^2 and proves, with an exact HasDerivAt derivative
dr/drho = (1 + M/(2 rho))(1 - M/(2 rho)), that the pulled-back spatial metric
(dr/drho)^2/f drho^2 + r^2 dOmega^2 equals (1 + M/(2 rho))^4 (drho^2 + rho^2 dOmega^2), so the
three-geometry is conformally flat in these coordinates; the identity needs rho != M/2 and a
mutant without that hypothesis is refuted at M = 2, rho = 1. The chart rho > M/2 is shown to
be a bijection onto the exterior r > 2M (strictly monotone, with an explicit square-root
inverse), and rho -> M^2/(4 rho) is the inversion symmetry that maps the second sheet onto
the same exterior. In isotropic coordinates -g_tt = ((1 - u/2)/(1 + u/2))^2 and
g_ij = (1 + u/2)^4 delta_ij with u = M/rho. The exact identities
((1 - u/2)/(1 + u/2))^2 = 1 - 2u + 2u^2 - u^3 (3 + u)/(2 (1 + u/2)^2) and
(1 + u/2)^4 = 1 + 2u + u^2 (3/2 + u/2 + u^2/16) give little-o expansions, and a generic
uniqueness lemma (two expansions against the same frequently-nonzero gauge have equal
coefficients, by isLittleO_irrefl) turns them into iff theorems: the U-coefficient of
-g_tt is -2 (M is the Newtonian mass), beta = 1 and gamma = 1, both as u -> 0+ and as
rho -> infinity at fixed M > 0. Beta and the Newtonian coefficient come from the lapse
-g_tt = f(r(rho)). Gamma is read off g_rho rho = (dr/drho)^2/f, which carries
Schwarzschild's g_rr = 1/f (dropping 1/f forces gamma = 0 instead), as well as off
g_theta theta/rho^2 = (r/rho)^2, which the chart alone fixes. Conformal flatness by itself
forces no PPN value. Explicit bounds 0 <= (1 - 2u + 2u^2) - (-g_tt) <= (3/2) u^3
for u >= 0 quantify the remainder. The surface gravity is defined as f'(2M)/2 through
Mathlib's deriv and proved equal to 1/(4M); the isotropic normal derivative of the lapse
N = (1 - M/(2 rho))/(1 + M/(2 rho)) divided by sqrt(g_rho rho) at rho = M/2 gives the same
number, and in the Schwarzschild chart sqrt(f) d sqrt(f)/dr tends to it as r -> 2M+.
Hawking's T = kappa/(2 pi) then gives 1/(8 pi M), and the first law
(kappa/(8 pi)) dA/dM = 1, T dS/dM = 1 and the Smarr relation kappa A/(4 pi) = M follow.
-/

/- PLAIN
Solar-system tests of gravity describe space and time near the Sun with two numbers, γ (how much space is stretched per unit of gravitational potential) and β (how nonlinearly clocks slow down). This file rewrites the Schwarzschild black-hole geometry in the coordinates those tests use, where space looks the same in every direction, and proves the rewrite forces **γ = 1 and β = 1** exactly — no other values fit the expansion. It also computes how steeply the clock rate drops to zero at the horizon, the **surface gravity** κ = 1/(4M), and from it the Hawking temperature 1/(8πM).
confidence: 85
breaks: The Schwarzschild metric itself is cited (not solved from Einstein's equations here), and the formulas κ = f'(r_h)/2 and T = κ/(2π) are cited physics; the kernel checks the coordinate change, the expansions and the derivatives.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="40" r="6" fill="var(--text2)" stroke="var(--text)"/>
  <circle cx="40" cy="40" r="12" stroke="var(--amber)" stroke-dasharray="2.5 2.5"/>
  <circle cx="40" cy="40" r="22" stroke="var(--green)"/>
  <circle cx="40" cy="40" r="32" stroke="var(--green)" opacity="0.6"/>
  <line x1="40" y1="40" x2="62" y2="40" stroke="var(--amber)"/>
  <text x="46" y="36" font-size="8" fill="var(--amber)" stroke="none">γ=β=1</text>
</svg>
-/

/- REFERENCES
PAPER: K. Schwarzschild, "Über das Gravitationsfeld eines Massenpunktes nach der Einsteinschen Theorie", Sitzungsber. Preuss. Akad. Wiss. Berlin (Math. Phys.) 1916, 189-196
  url: https://arxiv.org/abs/physics/9905030
  verified: 2026-11-15
  note: The exterior line element ds^2 = -(1 - 2M/r) dt^2 + dr^2/(1 - 2M/r) + r^2 dOmega^2 used (cited, not derived) here; the arXiv link is the S. Antoci and A. Loinger English translation.

PAPER: C. M. Will, "The Confrontation between General Relativity and Experiment", Living Rev. Relativ. 17, 4 (2014)
  url: https://doi.org/10.12942/lrr-2014-4
  doi: 10.12942/lrr-2014-4
  verified: 2026-11-15
  note: PPN metric g_00 = -1 + 2U - 2 beta U^2, g_ij = (1 + 2 gamma U) delta_ij in the standard PPN gauge; GR gives gamma = beta = 1.

PAPER: J. M. Bardeen, B. Carter, S. W. Hawking, "The four laws of black hole mechanics", Commun. Math. Phys. 31, 161-170 (1973)
  url: https://doi.org/10.1007/BF01645742
  doi: 10.1007/BF01645742
  verified: 2026-11-15
  note: Surface gravity and the first law dM = (kappa/8 pi) dA.

PAPER: S. W. Hawking, "Particle creation by black holes", Commun. Math. Phys. 43, 199-220 (1975)
  url: https://doi.org/10.1007/BF02345020
  doi: 10.1007/BF02345020
  verified: 2026-11-15
  note: Hawking temperature T = kappa/(2 pi) (cited, not derived here).

TEXTBOOK: R. M. Wald, "General Relativity", University of Chicago Press (1984), Ch. 12
  note: Surface gravity of a Killing horizon; for a static metric -f dt^2 + dr^2/f + r^2 dOmega^2 it reduces to kappa = f'(r_h)/2 (cited, not formalised here).
-/

import PhysProof.Physics.Gravity.PhotonSphere
import Mathlib.Analysis.Asymptotics.Lemmas
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Schwarzschild in isotropic coordinates: PPN `γ = β = 1` and surface gravity `κ = 1/(4M)`

Geometric units `G = c = 1` (and `ħ = k_B = 1` for the Hawking temperature).

## What is proved (kernel-checked, axioms `propext`, `Classical.choice`, `Quot.sound` only)

1. **Isotropic radius.** `isotropicRadius M ρ = ρ (1 + M/(2ρ))²` has derivative
   `(1 + M/(2ρ))(1 − M/(2ρ))` (`hasDerivAt_isotropicRadius`), maps the isotropic horizon
   `ρ = M/2` to `r = 2M`, satisfies `r − 2M = (2ρ − M)²/(4ρ)`, is invariant under
   `ρ ↦ M²/(4ρ)`, and for `M ≥ 0` is a bijection from `ρ > M/2` onto the exterior `r > 2M`
   (`isotropicRadius_bijOn_exterior`, with an explicit square-root inverse).
2. **Conformal flatness.** `isotropic_lapse_eq`: `f(r(ρ)) = ((1 − M/(2ρ))/(1 + M/(2ρ)))²`;
   `isotropic_spatial_conformal`: `(dr/dρ)²/f(r(ρ)) = (1 + M/(2ρ))⁴ = (r/ρ)²` for
   `ρ ≠ 0`, `2ρ ± M ≠ 0`. A mutant without `2ρ − M ≠ 0` is refuted at `M = 2, ρ = 1`
   (`isotropic_spatial_conformal_fails_at_isotropic_horizon`). In Schwarzschild's own areal
   coordinate the spatial metric is not isotropic (`schwarzschild_coords_not_isotropic`).
3. **PPN coefficients.** With `u = M/ρ`: `ppn_gtt_expansion`, `ppn_gij_expansion` (exact
   identities), explicit remainder bounds for `0 ≤ u` (`0 ≤ u ≤ 1` for the spatial one), and
   the little-o characterisations `ppn_newton_iff` (U-coefficient of `−g_tt` is forced to be
   `−2`), `ppn_beta_iff` (`β = 1`), `ppn_gamma_iff` (`γ = 1`), packaged as
   `ppn_coefficients_unique`; the same three iff statements as `ρ → ∞` at fixed `M > 0`
   (`isotropic_ppn_newton_iff`, `isotropic_ppn_beta_iff`, `isotropic_ppn_gamma_iff`).
   β and the Newtonian coefficient are read off `−g_tt = f(r(ρ))`, so they come from the
   Schwarzschild lapse. γ has two readings: `isotropic_ppn_gamma_iff` uses
   `g_θθ/ρ² = (r/ρ)²`, which is fixed by the chart alone, while `isotropic_ppn_gamma_iff_grr`
   uses `g_ρρ = (dr/dρ)²/f`, which carries Schwarzschild's `g_rr = 1/f`; with `1/f` dropped
   the same expansion forces `γ = 0` (`isotropic_grr_without_lapse_gamma_iff`). Conformal
   flatness alone forces nothing: what fixes `γ = β = 1` is the Schwarzschild lapse `f`
   together with the cited PPN-gauge identification.
   The Brans–Dicke value `γ = 1/2` (`ω = 0`) is excluded (`brans_dicke_omega_zero_excluded`).
4. **Surface gravity.** `surfaceGravity M := deriv (schwarzschildLapse M) (2M) / 2`, proved
   equal to `1/(4M)` from `hasDerivAt_schwarzschildLapse`. Cross-checks: the isotropic
   normal derivative `N'(M/2)/√(g_ρρ(M/2))` of `N = (1 − M/(2ρ))/(1 + M/(2ρ))` gives the same
   value (`isotropic_surfaceGravity_eq`), and in the Schwarzschild chart `√f · (√f)'`
   equals `f'/2` for `r > 2M` and tends to `κ` as `r → 2M⁺`.
5. **Thermodynamics.** `hawkingTemperature M := κ/(2π) = 1/(8πM)`, first law
   `κ/(8π) · dA/dM = 1` (`first_law`) and `T · dS/dM = 1` (`first_law_entropy`) for
   `M ≠ 0`; each is proved false at `M = 0` (`first_law_fails_at_zero_mass`,
   `first_law_entropy_fails_at_zero_mass`). Smarr `κ A/(4π) = M` and `2 T S = M`.

## What is NOT proved here (cited inputs and scope limits)

* The Schwarzschild line element `−f dt² + dr²/f + r² dΩ²` is **cited** (Schwarzschild
  1916), not solved from the vacuum Einstein equations. Its pull-back along `r = r(ρ)` is
  described in prose: the module takes `g_ρρ = (dr/dρ)²/f` and `g_θθ/ρ² = (r/ρ)²` as the
  pulled-back components and the kernel checks identities about these expressions, not a
  tensor transformation law.
* The PPN identification `−g_tt = 1 − 2U + 2βU² + …`, `g_ij = (1 + 2γU)δ_ij + …` with
  `U = M/ρ` in the standard PPN gauge (isotropic coordinates for a static point mass) is
  **cited** (Will 2014); the module proves which coefficients the isotropic Schwarzschild
  components admit, not that a general metric theory reduces to this form.
* `κ = f'(r_h)/2` for static metrics `−f dt² + dr²/f + r²dΩ²`, the static-lapse formula
  `κ = |∇N|` at the horizon used in the cross-checks, and `T_H = κ/(2π)` are **cited**
  (Bardeen–Carter–Hawking 1973; Wald 1984, Ch. 12; Hawking 1975). No Killing-horizon
  layer is formalised.
* At `M = 0` the identities `κ = 1/(4M)` and `T_H = 1/(8πM)` hold with both sides `0`:
  the lapse is constant, so `f' = 0`, and `1/(4·0) = 0` is Lean's division convention.
  The physical content is `M > 0` (`surfaceGravity_pos`).
* Nothing here imports `PhysProof.Validation`; `BekensteinTest.bek_s992_surfaceGravity`
  (which asserts `κ := 1/(4M)`) is unchanged.
-/

set_option linter.style.longLine false

namespace PhysProof.Physics.Gravity.SchwarzschildPPN

open PhysProof.Physics.Gravity.PhotonSphere
open Filter Topology Asymptotics

noncomputable section

/-! ## 1. The isotropic radius `r = ρ (1 + M/(2ρ))²` -/

/-- The Schwarzschild areal radius as a function of the isotropic radius `ρ`:
    $r(\rho) = \rho\,(1 + M/(2\rho))^2$. -/
def isotropicRadius (M ρ : ℝ) : ℝ :=
  ρ * (1 + M / (2 * ρ)) ^ 2

/-- The derivative $dr/d\rho = (1 + M/(2\rho))(1 - M/(2\rho))$. -/
def isotropicRadiusDeriv (M ρ : ℝ) : ℝ :=
  (1 + M / (2 * ρ)) * (1 - M / (2 * ρ))

/-- **Exact derivative of the isotropic radius** (`HasDerivAt`), for every `ρ ≠ 0`. -/
theorem hasDerivAt_isotropicRadius (M ρ : ℝ) (hρ : ρ ≠ 0) :
    HasDerivAt (isotropicRadius M) (isotropicRadiusDeriv M ρ) ρ := by
  have hfun : isotropicRadius M = fun x : ℝ => x * (1 + M / 2 * x⁻¹) ^ 2 := by
    funext x
    unfold isotropicRadius
    ring
  rw [hfun]
  have hinv : HasDerivAt (fun x : ℝ => x⁻¹) (-(ρ ^ 2)⁻¹) ρ := hasDerivAt_inv hρ
  have hin : HasDerivAt (fun x : ℝ => 1 + M / 2 * x⁻¹) (M / 2 * (-(ρ ^ 2)⁻¹)) ρ := by
    simpa using (hinv.const_mul (M / 2)).const_add 1
  have hsq := hin.fun_pow 2
  have hprod := (hasDerivAt_id' (x := ρ)).fun_mul hsq
  convert hprod using 1
  unfold isotropicRadiusDeriv
  norm_num
  field_simp
  ring

theorem deriv_isotropicRadius (M ρ : ℝ) (hρ : ρ ≠ 0) :
    deriv (isotropicRadius M) ρ = isotropicRadiusDeriv M ρ :=
  (hasDerivAt_isotropicRadius M ρ hρ).deriv

/-- Distance to the horizon: $r(\rho) - 2M = (2\rho - M)^2/(4\rho)$ for `ρ ≠ 0`. -/
theorem isotropicRadius_sub_horizon (M ρ : ℝ) (hρ : ρ ≠ 0) :
    isotropicRadius M ρ - schwarzschildHorizonRadius M = (2 * ρ - M) ^ 2 / (4 * ρ) := by
  unfold isotropicRadius schwarzschildHorizonRadius
  field_simp
  ring

/-- The isotropic horizon `ρ = M/2` is mapped to the Schwarzschild horizon `r = 2M`. -/
theorem isotropicRadius_at_isotropicHorizon (M : ℝ) (hM : M ≠ 0) :
    isotropicRadius M (M / 2) = schwarzschildHorizonRadius M := by
  unfold isotropicRadius schwarzschildHorizonRadius
  field_simp
  ring

/-- **Inversion symmetry** `ρ ↦ M²/(4ρ)`: the two sheets `ρ > M/2` and `0 < ρ < M/2` of the
    isotropic chart cover the same exterior region. -/
theorem isotropicRadius_inversion (M ρ : ℝ) (hM : M ≠ 0) (hρ : ρ ≠ 0) :
    isotropicRadius M (M ^ 2 / (4 * ρ)) = isotropicRadius M ρ := by
  unfold isotropicRadius
  field_simp
  ring

/-- Strict monotonicity of `r(ρ)` on the outer sheet `ρ > M/2` (for `M ≥ 0`). -/
theorem isotropicRadius_strictMonoOn (M : ℝ) (hM : 0 ≤ M) :
    StrictMonoOn (isotropicRadius M) (Set.Ioi (M / 2)) := by
  intro a ha b hb hab
  simp only [Set.mem_Ioi] at ha hb
  have ha0 : 0 < a := by linarith
  have hb0 : 0 < b := by linarith
  have key : isotropicRadius M b - isotropicRadius M a =
      (b - a) * (4 * a * b - M ^ 2) / (4 * a * b) := by
    unfold isotropicRadius
    field_simp
    ring
  have hprod : M ^ 2 < 4 * a * b := by nlinarith
  rw [← sub_pos, key]
  apply div_pos
  · exact mul_pos (sub_pos.mpr hab) (by linarith)
  · positivity

/-- **The outer isotropic chart covers the exterior exactly once.** For `M ≥ 0`, the map
    `ρ ↦ r(ρ)` is a bijection from `ρ > M/2` onto `r > 2M`; the inverse is
    `ρ = (r − M + √(r² − 2Mr))/2`. -/
theorem isotropicRadius_bijOn_exterior (M : ℝ) (hM : 0 ≤ M) :
    Set.BijOn (isotropicRadius M) (Set.Ioi (M / 2)) (Set.Ioi (schwarzschildHorizonRadius M)) := by
  refine ⟨?_, (isotropicRadius_strictMonoOn M hM).injOn, ?_⟩
  · intro ρ hρ
    simp only [Set.mem_Ioi] at hρ ⊢
    have hρ0 : 0 < ρ := by linarith
    have h := isotropicRadius_sub_horizon M ρ hρ0.ne'
    have hpos : 0 < (2 * ρ - M) ^ 2 / (4 * ρ) := by
      apply div_pos
      · have : 2 * ρ - M ≠ 0 := by linarith
        positivity
      · positivity
    linarith
  · intro r hr
    simp only [Set.mem_Ioi] at hr
    unfold schwarzschildHorizonRadius at hr
    have hr0 : 0 < r := by linarith
    have hdisc : 0 ≤ r ^ 2 - 2 * M * r := by nlinarith
    set s := Real.sqrt (r ^ 2 - 2 * M * r) with hs_def
    have hs : s ^ 2 = r ^ 2 - 2 * M * r := Real.sq_sqrt hdisc
    have hs0 : 0 ≤ s := Real.sqrt_nonneg _
    refine ⟨(r - M + s) / 2, ?_, ?_⟩
    · simp only [Set.mem_Ioi]
      linarith
    · have hden : r - M + s ≠ 0 := by linarith
      unfold isotropicRadius
      field_simp
      linear_combination hs

/-! ## 2. The pulled-back metric is conformally flat -/

/-- `−g_tt` of the Schwarzschild metric written in the isotropic radius: `f(r(ρ))`. -/
def isotropicLapse (M ρ : ℝ) : ℝ :=
  schwarzschildLapse M (isotropicRadius M ρ)

/-- The conformal factor `ψ⁴ = (r/ρ)²` multiplying `dρ² + ρ² dΩ²` in isotropic coordinates
    (the coefficient `g_θθ/ρ²`). -/
def isotropicConformalFactor (M ρ : ℝ) : ℝ :=
  (isotropicRadius M ρ / ρ) ^ 2

/-- **Isotropic lapse:** $f(r(\rho)) = \left(\frac{1 - M/(2\rho)}{1 + M/(2\rho)}\right)^2$
    for `ρ ≠ 0` and `2ρ + M ≠ 0`. -/
theorem isotropic_lapse_eq (M ρ : ℝ) (hρ : ρ ≠ 0) (hplus : 2 * ρ + M ≠ 0) :
    isotropicLapse M ρ = ((1 - M / (2 * ρ)) / (1 + M / (2 * ρ))) ^ 2 := by
  unfold isotropicLapse schwarzschildLapse isotropicRadius
  have h1 : 1 + M / (2 * ρ) ≠ 0 := by
    rw [show 1 + M / (2 * ρ) = (2 * ρ + M) / (2 * ρ) by field_simp]
    exact div_ne_zero hplus (by positivity)
  field_simp
  ring

/-- The isotropic lapse vanishes on the isotropic horizon `ρ = M/2`. -/
theorem isotropicLapse_at_isotropicHorizon (M : ℝ) (hM : M ≠ 0) :
    isotropicLapse M (M / 2) = 0 := by
  unfold isotropicLapse
  rw [isotropicRadius_at_isotropicHorizon M hM]
  exact schwarzschildLapse_at_horizon M hM

/-- **Conformal flatness of the isotropic spatial metric.** Pulling
    `dr²/f + r² dΩ²` back along `r = r(ρ)` gives `g_ρρ = (dr/dρ)²/f(r(ρ))` and
    `g_θθ/ρ² = (r/ρ)²`; both equal `(1 + M/(2ρ))⁴`, so the spatial metric is
    `(1 + M/(2ρ))⁴ (dρ² + ρ² dΩ²)`. Hypotheses: `ρ ≠ 0`, `2ρ + M ≠ 0`, and `2ρ − M ≠ 0`
    (off the isotropic horizon, where `f = 0` and `dr/dρ = 0`). -/
theorem isotropic_spatial_conformal (M ρ : ℝ) (hρ : ρ ≠ 0) (hplus : 2 * ρ + M ≠ 0)
    (hminus : 2 * ρ - M ≠ 0) :
    deriv (isotropicRadius M) ρ ^ 2 / isotropicLapse M ρ = (1 + M / (2 * ρ)) ^ 4 ∧
      isotropicConformalFactor M ρ = (1 + M / (2 * ρ)) ^ 4 := by
  refine ⟨?_, ?_⟩
  · rw [deriv_isotropicRadius M ρ hρ, isotropic_lapse_eq M ρ hρ hplus]
    unfold isotropicRadiusDeriv
    have e1 : 1 + M / (2 * ρ) = (2 * ρ + M) / (2 * ρ) := by field_simp
    have e2 : 1 - M / (2 * ρ) = (2 * ρ - M) / (2 * ρ) := by field_simp
    rw [e1, e2]
    field_simp
  · unfold isotropicConformalFactor isotropicRadius
    field_simp

/-- On the exterior sheet (`M > 0`, `ρ > M/2`) all hypotheses of
    `isotropic_spatial_conformal` hold. -/
theorem isotropic_spatial_conformal_exterior (M ρ : ℝ) (hM : 0 < M) (hρ : M / 2 < ρ) :
    deriv (isotropicRadius M) ρ ^ 2 / isotropicLapse M ρ = (1 + M / (2 * ρ)) ^ 4 ∧
      isotropicConformalFactor M ρ = (1 + M / (2 * ρ)) ^ 4 :=
  isotropic_spatial_conformal M ρ (by linarith) (by linarith) (by linarith)

/-- **Negative control:** the hypothesis `2ρ − M ≠ 0` in `isotropic_spatial_conformal` does
    work. At `M = 2, ρ = 1` (the isotropic horizon) `dr/dρ = 0` and `f = 0`, so the quotient is
    `0` (Lean's `0/0`), while `(1 + M/(2ρ))⁴ = 16`. -/
theorem isotropic_spatial_conformal_fails_at_isotropic_horizon :
    ¬ (deriv (isotropicRadius 2) 1 ^ 2 / isotropicLapse 2 1 = (1 + 2 / (2 * 1)) ^ 4) := by
  rw [deriv_isotropicRadius 2 1 one_ne_zero]
  unfold isotropicRadiusDeriv isotropicLapse schwarzschildLapse isotropicRadius
  norm_num

/-- **Schwarzschild's areal coordinate is not isotropic.** In the chart `(t, r, θ, φ)` the
    spatial metric is `dr²/f + r² dΩ²`; isotropy would need `g_rr = g_θθ/r² = 1`, i.e.
    `1/f(r) = 1`, which fails for every `M ≠ 0`, `r ≠ 0`. This is why the PPN parameters are
    read off in isotropic coordinates. -/
theorem schwarzschild_coords_not_isotropic (M r : ℝ) (hM : M ≠ 0) (hr : r ≠ 0) :
    1 / schwarzschildLapse M r ≠ 1 := by
  intro h
  have hf : schwarzschildLapse M r ≠ 0 := by
    intro h0
    rw [h0] at h
    norm_num at h
  have h1 : schwarzschildLapse M r = 1 := by
    field_simp at h
    linarith
  unfold schwarzschildLapse at h1
  have : 2 * M / r = 0 := by linarith
  rcases div_eq_zero_iff.mp this with h2 | h2
  · exact hM (by linarith)
  · exact hr h2

/-! ## 3. The PPN expansion in `u = M/ρ` -/

/-- `−g_tt` in isotropic coordinates as a function of the Newtonian potential `u = M/ρ`:
    $A(u) = \left(\frac{1 - u/2}{1 + u/2}\right)^2$. -/
def ppnLapse (u : ℝ) : ℝ :=
  ((1 - u / 2) / (1 + u / 2)) ^ 2

/-- The isotropic spatial factor as a function of `u = M/ρ`: $B(u) = (1 + u/2)^4$. -/
def ppnSpatial (u : ℝ) : ℝ :=
  (1 + u / 2) ^ 4

theorem isotropicLapse_eq_ppnLapse (M ρ : ℝ) (hρ : ρ ≠ 0) (hplus : 2 * ρ + M ≠ 0) :
    isotropicLapse M ρ = ppnLapse (M / ρ) := by
  rw [isotropic_lapse_eq M ρ hρ hplus]
  unfold ppnLapse
  congr 2 <;> field_simp

theorem isotropicConformalFactor_eq_ppnSpatial (M ρ : ℝ) (hρ : ρ ≠ 0) :
    isotropicConformalFactor M ρ = ppnSpatial (M / ρ) := by
  unfold isotropicConformalFactor ppnSpatial isotropicRadius
  field_simp

/-- **Exact `g_tt` expansion** (for `2 + u ≠ 0`):
    $A(u) = 1 - 2u + 2u^2 - \frac{u^3(3 + u)}{2(1 + u/2)^2}$. -/
theorem ppn_gtt_expansion (u : ℝ) (hu : 2 + u ≠ 0) :
    ppnLapse u = 1 - 2 * u + 2 * u ^ 2 - u ^ 3 * (3 + u) / (2 * (1 + u / 2) ^ 2) := by
  have h : 1 + u / 2 ≠ 0 := by
    intro h0
    apply hu
    linarith
  unfold ppnLapse
  field_simp
  ring

/-- **Exact `g_ij` expansion:** $B(u) = 1 + 2u + u^2 (3/2 + u/2 + u^2/16)$. -/
theorem ppn_gij_expansion (u : ℝ) :
    ppnSpatial u = 1 + 2 * u + u ^ 2 * (3 / 2 + u / 2 + u ^ 2 / 16) := by
  unfold ppnSpatial
  ring

/-- **Explicit `g_tt` remainder bound** for `u ≥ 0`:
    $0 \le (1 - 2u + 2u^2) - A(u) \le \tfrac32 u^3$. -/
theorem ppn_gtt_remainder_bounds (u : ℝ) (hu : 0 ≤ u) :
    0 ≤ (1 - 2 * u + 2 * u ^ 2) - ppnLapse u ∧
      (1 - 2 * u + 2 * u ^ 2) - ppnLapse u ≤ 3 / 2 * u ^ 3 := by
  have h2 : 2 + u ≠ 0 := by linarith
  have hrem : (1 - 2 * u + 2 * u ^ 2) - ppnLapse u =
      u ^ 3 * (3 + u) / (2 * (1 + u / 2) ^ 2) := by
    rw [ppn_gtt_expansion u h2]
    ring
  rw [hrem]
  have hden : 0 < 2 * (1 + u / 2) ^ 2 := by positivity
  refine ⟨by positivity, ?_⟩
  rw [div_le_iff₀ hden]
  have hu3 : 0 ≤ u ^ 3 := by positivity
  nlinarith [mul_nonneg hu3 hu, mul_nonneg hu3 (mul_nonneg hu hu)]

/-- **Explicit `g_ij` remainder bound** for `0 ≤ u ≤ 1`:
    $0 \le B(u) - (1 + 2u) \le \tfrac{33}{16} u^2$. -/
theorem ppn_gij_remainder_bounds (u : ℝ) (hu0 : 0 ≤ u) (hu1 : u ≤ 1) :
    0 ≤ ppnSpatial u - (1 + 2 * u) ∧ ppnSpatial u - (1 + 2 * u) ≤ 33 / 16 * u ^ 2 := by
  rw [ppn_gij_expansion u]
  have hu2 : 0 ≤ u ^ 2 := by positivity
  refine ⟨by ring_nf; positivity, ?_⟩
  have hq : u / 2 + u ^ 2 / 16 ≤ 1 / 2 + 1 / 16 := by nlinarith
  nlinarith [mul_le_mul_of_nonneg_left hq hu2]

/-! ## 4. Little-o characterisation: the coefficients are forced -/

/-- If `f = u^k · p` near `0` with `p` continuous at `0` and `n < k`, then `f = o(u^n)`. -/
theorem isLittleO_of_eventuallyEq_pow_mul {k n : ℕ} (hkn : n < k) {p f : ℝ → ℝ}
    (hp : ContinuousAt p 0) (hf : ∀ᶠ u in 𝓝 (0 : ℝ), f u = u ^ k * p u) :
    f =o[𝓝 0] (fun u => u ^ n) := by
  have hpO : p =O[𝓝 0] (fun _ => (1 : ℝ)) := hp.tendsto.isBigO_one ℝ
  have h1 : (fun u => u ^ k * p u) =O[𝓝 0] (fun u => u ^ k) := by
    simpa using (isBigO_refl (fun u : ℝ => u ^ k) (𝓝 0)).mul hpO
  exact (h1.trans_isLittleO (isLittleO_pow_pow hkn)).congr'
    (hf.mono fun u hu => hu.symm) EventuallyEq.rfl

/-- **Coefficient uniqueness for little-o expansions.** If `f − a·g = o(g)` and
    `f − b·g = o(g)` along a filter on which `g` is frequently nonzero, then `a = b`. -/
theorem coeff_eq_of_isLittleO {α : Type*} {l : Filter α} {f g : α → ℝ} {a b : ℝ}
    (hg : ∃ᶠ x in l, g x ≠ 0)
    (ha : (fun x => f x - a * g x) =o[l] g) (hb : (fun x => f x - b * g x) =o[l] g) :
    a = b := by
  by_contra hab
  have h2 : (fun x => (b - a) * g x) =o[l] g :=
    (ha.sub hb).congr_left (fun x => by ring)
  rw [isLittleO_const_mul_left_iff (sub_ne_zero.mpr (Ne.symm hab))] at h2
  exact isLittleO_irrefl hg h2

/-- **β = 1 (expansion):** $A(u) - (1 - 2u + 2\cdot 1\cdot u^2) = o(u^2)$ as `u → 0`. -/
theorem ppn_beta_eq_one :
    (fun u => ppnLapse u - (1 - 2 * u + 2 * 1 * u ^ 2)) =o[𝓝 0] (fun u => u ^ 2) := by
  apply isLittleO_of_eventuallyEq_pow_mul (k := 3) (by norm_num)
    (p := fun u => -(3 + u) / (2 * (1 + u / 2) ^ 2))
  · fun_prop (disch := norm_num)
  · have hne : ∀ᶠ u in 𝓝 (0 : ℝ), 2 + u ≠ 0 := by
      have : ContinuousAt (fun u : ℝ => 2 + u) 0 := by fun_prop
      exact this.eventually_ne (by norm_num)
    filter_upwards [hne] with u hu
    rw [ppn_gtt_expansion u hu]
    ring

/-- **γ = 1 (expansion):** $B(u) - (1 + 2\cdot 1\cdot u) = o(u)$ as `u → 0`. -/
theorem ppn_gamma_eq_one :
    (fun u => ppnSpatial u - (1 + 2 * 1 * u)) =o[𝓝 0] (fun u => u) := by
  have h : (fun u => ppnSpatial u - (1 + 2 * 1 * u)) =o[𝓝 0] (fun u => u ^ 1) := by
    apply isLittleO_of_eventuallyEq_pow_mul (k := 2) (by norm_num)
      (p := fun u => 3 / 2 + u / 2 + u ^ 2 / 16)
    · fun_prop
    · filter_upwards with u
      rw [ppn_gij_expansion u]
      ring
  simpa using h

/-- **Newtonian normalisation (expansion):** $A(u) - (1 - 2u) = o(u)$ as `u → 0`. -/
theorem ppn_newton_expansion :
    (fun u => ppnLapse u - (1 - 2 * u)) =o[𝓝 0] (fun u => u) := by
  have h1 : (fun u : ℝ => u ^ 2) =o[𝓝 0] (fun u => u ^ 1) := isLittleO_pow_pow (by norm_num)
  have h2 := (ppn_beta_eq_one.trans h1).add (h1.const_mul_left 2)
  simpa using h2.congr_left (fun _ => by ring)

theorem frequently_pow_ne_zero_nhdsGT (n : ℕ) : ∃ᶠ u in 𝓝[>] (0 : ℝ), u ^ n ≠ 0 := by
  have h : ∀ᶠ u in 𝓝[>] (0 : ℝ), 0 < u := self_mem_nhdsWithin
  exact (h.mono fun _ hu => pow_ne_zero n hu.ne').frequently

/-- **The U-coefficient of `−g_tt` is forced to be `−2`** (so `M` is the Newtonian mass):
    `A(u) − (1 − c·u) = o(u)` as `u → 0⁺` iff `c = 2`. -/
theorem ppn_newton_iff (c : ℝ) :
    (fun u => ppnLapse u - (1 - c * u)) =o[𝓝[>] 0] (fun u => u) ↔ c = 2 := by
  have h1 := ppn_newton_expansion.mono (nhdsWithin_le_nhds (s := Set.Ioi 0))
  constructor
  · intro h
    have := coeff_eq_of_isLittleO (f := fun u => ppnLapse u - 1) (a := -c) (b := -2)
      (by simpa using frequently_pow_ne_zero_nhdsGT 1)
      (h.congr_left fun _ => by ring) (h1.congr_left fun _ => by ring)
    linarith
  · rintro rfl
    exact h1

/-- **β is forced to be 1:** `A(u) − (1 − 2u + 2β u²) = o(u²)` as `u → 0⁺` iff `β = 1`. -/
theorem ppn_beta_iff (β : ℝ) :
    (fun u => ppnLapse u - (1 - 2 * u + 2 * β * u ^ 2)) =o[𝓝[>] 0] (fun u => u ^ 2) ↔
      β = 1 := by
  have h1 := ppn_beta_eq_one.mono (nhdsWithin_le_nhds (s := Set.Ioi 0))
  constructor
  · intro h
    have := coeff_eq_of_isLittleO (f := fun u => ppnLapse u - (1 - 2 * u)) (a := 2 * β)
      (b := 2 * 1) (frequently_pow_ne_zero_nhdsGT 2)
      (h.congr_left fun _ => by ring) (h1.congr_left fun _ => by ring)
    linarith
  · rintro rfl
    exact h1

/-- **γ is forced to be 1:** `B(u) − (1 + 2γ u) = o(u)` as `u → 0⁺` iff `γ = 1`.
    This is a statement about `B(u) = (1 + u/2)⁴`; that `B` is the Schwarzschild spatial factor
    is `isotropic_spatial_conformal` (the `g_ρρ` reading is `isotropic_ppn_gamma_iff_grr`). -/
theorem ppn_gamma_iff (γ : ℝ) :
    (fun u => ppnSpatial u - (1 + 2 * γ * u)) =o[𝓝[>] 0] (fun u => u) ↔ γ = 1 := by
  have h1 := ppn_gamma_eq_one.mono (nhdsWithin_le_nhds (s := Set.Ioi 0))
  constructor
  · intro h
    have := coeff_eq_of_isLittleO (f := fun u => ppnSpatial u - 1) (a := 2 * γ)
      (b := 2 * 1) (by simpa using frequently_pow_ne_zero_nhdsGT 1)
      (h.congr_left fun _ => by ring) (h1.congr_left fun _ => by ring)
    linarith
  · rintro rfl
    exact h1

/-- **PPN coefficient uniqueness.** Any `β, γ` for which the isotropic Schwarzschild
    components admit the PPN expansions `−g_tt = 1 − 2u + 2βu² + o(u²)` and
    `g_ij/δ_ij = 1 + 2γu + o(u)` as `u → 0⁺` satisfy `β = 1` and `γ = 1`. -/
theorem ppn_coefficients_unique (β γ : ℝ)
    (hβ : (fun u => ppnLapse u - (1 - 2 * u + 2 * β * u ^ 2)) =o[𝓝[>] 0] (fun u => u ^ 2))
    (hγ : (fun u => ppnSpatial u - (1 + 2 * γ * u)) =o[𝓝[>] 0] (fun u => u)) :
    β = 1 ∧ γ = 1 :=
  ⟨(ppn_beta_iff β).mp hβ, (ppn_gamma_iff γ).mp hγ⟩

/-- **Negative control (Brans–Dicke, `ω = 0`).** Brans–Dicke theory predicts
    `γ = (1 + ω)/(2 + ω)`, which is `1/2` at `ω = 0`; that value does not fit the isotropic
    Schwarzschild spatial metric. -/
theorem brans_dicke_omega_zero_excluded :
    ¬ (fun u => ppnSpatial u - (1 + 2 * ((1 + 0) / (2 + 0)) * u)) =o[𝓝[>] 0] (fun u => u) := by
  rw [ppn_gamma_iff]
  norm_num

/-! ## 5. The weak-field limit `ρ → ∞` at fixed `M > 0` -/

theorem tendsto_mass_div_atTop (M : ℝ) (hM : 0 < M) :
    Tendsto (fun ρ : ℝ => M / ρ) atTop (𝓝[>] 0) := by
  rw [tendsto_nhdsWithin_iff]
  refine ⟨?_, ?_⟩
  · simpa [div_eq_mul_inv] using tendsto_inv_atTop_zero.const_mul M
  · filter_upwards [eventually_gt_atTop 0] with ρ hρ
    exact div_pos hM hρ

theorem frequently_mass_div_pow_ne_zero (M : ℝ) (hM : 0 < M) (n : ℕ) :
    ∃ᶠ ρ in atTop, (M / ρ) ^ n ≠ 0 :=
  ((eventually_gt_atTop (0 : ℝ)).mono fun _ hρ => pow_ne_zero n (div_pos hM hρ).ne').frequently

/-- Transfer of a `u → 0⁺` little-o statement to `ρ → ∞` along `u = M/ρ`. -/
theorem isLittleO_atTop_of_nhdsGT {M : ℝ} (hM : 0 < M) {F G P g : ℝ → ℝ}
    (hev : ∀ᶠ ρ in atTop, F ρ = G (M / ρ))
    (h : (fun u => G u - P u) =o[𝓝[>] 0] g) :
    (fun ρ => F ρ - P (M / ρ)) =o[atTop] (fun ρ => g (M / ρ)) :=
  (h.comp_tendsto (tendsto_mass_div_atTop M hM)).congr'
    (hev.mono fun ρ hρ => by simp [hρ]) EventuallyEq.rfl

theorem eventually_isotropicLapse_eq (M : ℝ) (hM : 0 < M) :
    ∀ᶠ ρ in atTop, isotropicLapse M ρ = ppnLapse (M / ρ) := by
  filter_upwards [eventually_gt_atTop 0] with ρ hρ
  exact isotropicLapse_eq_ppnLapse M ρ hρ.ne' (by linarith)

theorem eventually_isotropicConformalFactor_eq (M : ℝ) :
    ∀ᶠ ρ in atTop, isotropicConformalFactor M ρ = ppnSpatial (M / ρ) := by
  filter_upwards [eventually_gt_atTop 0] with ρ hρ
  exact isotropicConformalFactor_eq_ppnSpatial M ρ hρ.ne'

/-- **Newtonian limit in the isotropic radius:** at fixed `M > 0`,
    `f(r(ρ)) − (1 − c·M/ρ) = o(M/ρ)` as `ρ → ∞` iff `c = 2`. -/
theorem isotropic_ppn_newton_iff (M : ℝ) (hM : 0 < M) (c : ℝ) :
    (fun ρ => isotropicLapse M ρ - (1 - c * (M / ρ))) =o[atTop] (fun ρ => M / ρ) ↔
      c = 2 := by
  have h1 : (fun ρ => isotropicLapse M ρ - (1 - 2 * (M / ρ))) =o[atTop] (fun ρ => M / ρ) :=
    isLittleO_atTop_of_nhdsGT hM (eventually_isotropicLapse_eq M hM)
      (P := fun u => 1 - 2 * u) (g := fun u => u) ((ppn_newton_iff 2).mpr rfl)
  constructor
  · intro h
    have := coeff_eq_of_isLittleO (f := fun ρ => isotropicLapse M ρ - 1) (a := -c) (b := -2)
      (by simpa using frequently_mass_div_pow_ne_zero M hM 1)
      (h.congr_left fun _ => by ring) (h1.congr_left fun _ => by ring)
    linarith
  · rintro rfl
    exact h1

/-- **β = 1 in the isotropic radius:** at fixed `M > 0`,
    `f(r(ρ)) − (1 − 2M/ρ + 2β(M/ρ)²) = o((M/ρ)²)` as `ρ → ∞` iff `β = 1`. -/
theorem isotropic_ppn_beta_iff (M : ℝ) (hM : 0 < M) (β : ℝ) :
    (fun ρ => isotropicLapse M ρ - (1 - 2 * (M / ρ) + 2 * β * (M / ρ) ^ 2)) =o[atTop]
        (fun ρ => (M / ρ) ^ 2) ↔ β = 1 := by
  have h1 : (fun ρ => isotropicLapse M ρ - (1 - 2 * (M / ρ) + 2 * 1 * (M / ρ) ^ 2)) =o[atTop]
      (fun ρ => (M / ρ) ^ 2) :=
    isLittleO_atTop_of_nhdsGT hM (eventually_isotropicLapse_eq M hM)
      (P := fun u => 1 - 2 * u + 2 * 1 * u ^ 2) (g := fun u => u ^ 2) ((ppn_beta_iff 1).mpr rfl)
  constructor
  · intro h
    have := coeff_eq_of_isLittleO (f := fun ρ => isotropicLapse M ρ - (1 - 2 * (M / ρ)))
      (a := 2 * β) (b := 2 * 1) (frequently_mass_div_pow_ne_zero M hM 2)
      (h.congr_left fun _ => by ring) (h1.congr_left fun _ => by ring)
    linarith
  · rintro rfl
    exact h1

/-- **γ = 1 in the isotropic radius, read off `g_θθ/ρ²`:** at fixed `M > 0`,
    `(r/ρ)² − (1 + 2γ M/ρ) = o(M/ρ)` as `ρ → ∞` iff `γ = 1`.

    Scope: `g_θθ/ρ² = (r(ρ)/ρ)²` is fixed by the choice of chart `r = ρ(1 + M/(2ρ))²` alone;
    this statement uses no Schwarzschild component. The Schwarzschild input `g_rr = 1/f`
    enters through `g_ρρ = (dr/dρ)²/f`; `isotropic_ppn_gamma_iff_grr` states the same iff on
    that component, and `isotropic_grr_without_lapse_gamma_iff` shows that `1/f` is what
    makes it `γ = 1`. -/
theorem isotropic_ppn_gamma_iff (M : ℝ) (hM : 0 < M) (γ : ℝ) :
    (fun ρ => isotropicConformalFactor M ρ - (1 + 2 * γ * (M / ρ))) =o[atTop]
        (fun ρ => M / ρ) ↔ γ = 1 := by
  have h1 : (fun ρ => isotropicConformalFactor M ρ - (1 + 2 * 1 * (M / ρ))) =o[atTop]
      (fun ρ => M / ρ) :=
    isLittleO_atTop_of_nhdsGT hM (eventually_isotropicConformalFactor_eq M)
      (P := fun u => 1 + 2 * 1 * u) (g := fun u => u) ((ppn_gamma_iff 1).mpr rfl)
  constructor
  · intro h
    have := coeff_eq_of_isLittleO (f := fun ρ => isotropicConformalFactor M ρ - 1)
      (a := 2 * γ) (b := 2 * 1) (by simpa using frequently_mass_div_pow_ne_zero M hM 1)
      (h.congr_left fun _ => by ring) (h1.congr_left fun _ => by ring)
    linarith
  · rintro rfl
    exact h1

/-- **The Schwarzschild radial component equals the conformal factor on the exterior.** For
    `M > 0` and every `ρ > M/2` (so eventually as `ρ → ∞`), the pulled-back radial component
    `g_ρρ = (dr/dρ)²/f(r(ρ))`, which carries Schwarzschild's `g_rr = 1/f`, equals
    `(r/ρ)² = g_θθ/ρ²` (from `isotropic_spatial_conformal_exterior`). -/
theorem eventually_isotropic_grr_eq (M : ℝ) (hM : 0 < M) :
    ∀ᶠ ρ in atTop, deriv (isotropicRadius M) ρ ^ 2 / isotropicLapse M ρ =
      isotropicConformalFactor M ρ := by
  filter_upwards [eventually_gt_atTop (M / 2)] with ρ hρ
  obtain ⟨h1, h2⟩ := isotropic_spatial_conformal_exterior M ρ hM hρ
  rw [h1, h2]

/-- **γ = 1 read off the Schwarzschild radial component `g_ρρ`:** at fixed `M > 0`,
    `(dr/dρ)²/f(r(ρ)) − (1 + 2γ M/ρ) = o(M/ρ)` as `ρ → ∞` iff `γ = 1`. Unlike
    `isotropic_ppn_gamma_iff`, whose `g_θθ/ρ²` is fixed by the chart alone, this uses
    Schwarzschild's `g_rr = 1/f` (cited line element) through `eventually_isotropic_grr_eq`. -/
theorem isotropic_ppn_gamma_iff_grr (M : ℝ) (hM : 0 < M) (γ : ℝ) :
    (fun ρ => deriv (isotropicRadius M) ρ ^ 2 / isotropicLapse M ρ - (1 + 2 * γ * (M / ρ)))
        =o[atTop] (fun ρ => M / ρ) ↔ γ = 1 := by
  rw [← isotropic_ppn_gamma_iff M hM γ]
  refine isLittleO_congr ?_ EventuallyEq.rfl
  filter_upwards [eventually_isotropic_grr_eq M hM] with ρ hρ
  rw [hρ]

/-- **Negative control: the factor `1/f` is what makes `γ = 1`.** Drop Schwarzschild's
    `1/f` from `g_ρρ`, i.e. pull back flat `dr²` along the same chart, and the radial
    component `(dr/dρ)² = (1 − (M/ρ)²/4)²` admits the expansion `1 + 2γ M/ρ + o(M/ρ)` iff
    `γ = 0`. (In flat space this chart is not isotropic, since `(dr/dρ)² ≠ (r/ρ)²`, so this
    is a control on `isotropic_ppn_gamma_iff_grr`, not a PPN reading of flat space.) -/
theorem isotropic_grr_without_lapse_gamma_iff (M : ℝ) (hM : 0 < M) (γ : ℝ) :
    (fun ρ => deriv (isotropicRadius M) ρ ^ 2 - (1 + 2 * γ * (M / ρ)))
        =o[atTop] (fun ρ => M / ρ) ↔ γ = 0 := by
  have hev : ∀ᶠ ρ in atTop, deriv (isotropicRadius M) ρ ^ 2 = (1 - (M / ρ) ^ 2 / 4) ^ 2 := by
    filter_upwards [eventually_gt_atTop 0] with ρ hρ
    rw [deriv_isotropicRadius M ρ hρ.ne']
    unfold isotropicRadiusDeriv
    field_simp
    ring
  have h0u : (fun u : ℝ => (1 - u ^ 2 / 4) ^ 2 - (1 + 2 * 0 * u)) =o[𝓝[>] 0] (fun u => u) := by
    have h : (fun u : ℝ => (1 - u ^ 2 / 4) ^ 2 - (1 + 2 * 0 * u)) =o[𝓝 0] (fun u => u ^ 1) := by
      apply isLittleO_of_eventuallyEq_pow_mul (k := 2) (by norm_num)
        (p := fun u => -1 / 2 + u ^ 2 / 16)
      · fun_prop
      · filter_upwards with u
        ring
    simpa using h.mono (nhdsWithin_le_nhds (s := Set.Ioi 0))
  have h0 : (fun ρ => deriv (isotropicRadius M) ρ ^ 2 - (1 + 2 * 0 * (M / ρ)))
      =o[atTop] (fun ρ => M / ρ) :=
    isLittleO_atTop_of_nhdsGT hM hev (P := fun u => 1 + 2 * 0 * u) (g := fun u => u) h0u
  constructor
  · intro h
    have := coeff_eq_of_isLittleO (f := fun ρ => deriv (isotropicRadius M) ρ ^ 2 - 1)
      (a := 2 * γ) (b := 2 * 0) (by simpa using frequently_mass_div_pow_ne_zero M hM 1)
      (h.congr_left fun _ => by ring) (h0.congr_left fun _ => by ring)
    linarith
  · rintro rfl
    exact h0


/-! ## 6. Surface gravity `κ = f'(2M)/2 = 1/(4M)`, derived from the lapse -/

/-- **Exact derivative of the Schwarzschild lapse:** $f'(r) = 2M/r^2$ for `r ≠ 0`. -/
theorem hasDerivAt_schwarzschildLapse (M r : ℝ) (hr : r ≠ 0) :
    HasDerivAt (schwarzschildLapse M) (2 * M / r ^ 2) r := by
  have hfun : schwarzschildLapse M = fun x : ℝ => 1 - 2 * M * x⁻¹ := by
    funext x
    unfold schwarzschildLapse
    ring
  rw [hfun]
  have h := ((hasDerivAt_inv hr).const_mul (2 * M)).const_sub 1
  convert h using 1
  field_simp

/-- **Surface gravity of the Schwarzschild horizon**, defined from the lapse by the static
    formula `κ = f'(r_h)/2` (cited: for metrics `−f dt² + dr²/f + r² dΩ²`), with `f'` the
    Mathlib derivative `deriv`, not a hand-entered value. -/
def surfaceGravity (M : ℝ) : ℝ :=
  deriv (schwarzschildLapse M) (schwarzschildHorizonRadius M) / 2

/-- **κ = 1/(4M)**, derived from `hasDerivAt_schwarzschildLapse` at `r_h = 2M`.
    At `M = 0` both sides are `0` (constant lapse; Lean's `1/0 = 0`). -/
theorem surfaceGravity_eq (M : ℝ) : surfaceGravity M = 1 / (4 * M) := by
  rcases eq_or_ne M 0 with rfl | hM
  · have hconst : schwarzschildLapse 0 = fun _ : ℝ => 1 := by
      funext r
      simp [schwarzschildLapse]
    simp [surfaceGravity, hconst]
  · have hr : schwarzschildHorizonRadius M ≠ 0 := by
      unfold schwarzschildHorizonRadius
      exact mul_ne_zero two_ne_zero hM
    unfold surfaceGravity
    rw [(hasDerivAt_schwarzschildLapse M _ hr).deriv]
    unfold schwarzschildHorizonRadius
    field_simp
    ring

theorem surfaceGravity_pos (M : ℝ) (hM : 0 < M) : 0 < surfaceGravity M := by
  rw [surfaceGravity_eq]
  positivity

/-! ### Cross-check 1: the same κ from the isotropic chart -/

/-- The isotropic lapse `N(ρ) = (1 − M/(2ρ))/(1 + M/(2ρ))`, a signed square root of
    `−g_tt` (`isotropicLapseN_sq`), positive on the outer sheet `ρ > M/2`. -/
def isotropicLapseN (M ρ : ℝ) : ℝ :=
  (1 - M / (2 * ρ)) / (1 + M / (2 * ρ))

theorem isotropicLapseN_sq (M ρ : ℝ) (hρ : ρ ≠ 0) (hplus : 2 * ρ + M ≠ 0) :
    isotropicLapseN M ρ ^ 2 = isotropicLapse M ρ := by
  rw [isotropic_lapse_eq M ρ hρ hplus]
  rfl

theorem isotropicLapseN_pos (M ρ : ℝ) (hM : 0 ≤ M) (hρ : M / 2 < ρ) :
    0 < isotropicLapseN M ρ := by
  have hρ0 : 0 < ρ := by linarith
  unfold isotropicLapseN
  have h1 : M / (2 * ρ) < 1 := by
    rw [div_lt_one (by positivity)]
    linarith
  have h2 : 0 ≤ M / (2 * ρ) := by positivity
  apply div_pos <;> linarith

/-- `N'(ρ) = 4M/(2ρ + M)²` for `ρ ≠ 0`, `2ρ + M ≠ 0`. -/
theorem hasDerivAt_isotropicLapseN (M ρ : ℝ) (hρ : ρ ≠ 0) (hplus : 2 * ρ + M ≠ 0) :
    HasDerivAt (isotropicLapseN M) (4 * M / (2 * ρ + M) ^ 2) ρ := by
  have hev : (fun x : ℝ => (2 * x - M) / (2 * x + M)) =ᶠ[𝓝 ρ] isotropicLapseN M := by
    filter_upwards [isOpen_ne.mem_nhds hρ] with x hx
    unfold isotropicLapseN
    have e1 : 1 - M / (2 * x) = (2 * x - M) / (2 * x) := by field_simp
    have e2 : 1 + M / (2 * x) = (2 * x + M) / (2 * x) := by field_simp
    rw [e1, e2, div_div_div_cancel_right₀ (by positivity)]
  have hnum : HasDerivAt (fun x : ℝ => 2 * x - M) 2 ρ := by
    simpa using ((hasDerivAt_id' (x := ρ)).const_mul 2).sub_const M
  have hden : HasDerivAt (fun x : ℝ => 2 * x + M) 2 ρ := by
    simpa using ((hasDerivAt_id' (x := ρ)).const_mul 2).add_const M
  have hq := hnum.div hden hplus
  refine (hq.congr_of_eventuallyEq hev.symm).congr_deriv ?_
  field_simp
  ring

/-- **The isotropic chart gives the same surface gravity.** With `g_ρρ = ψ⁴`
    (`isotropicConformalFactor`), the static-lapse formula `κ = n^ρ ∂_ρ N` (unit normal
    `n^ρ = 1/√g_ρρ`, cited) evaluated at the isotropic horizon `ρ = M/2` equals
    `surfaceGravity M`, which was defined in the Schwarzschild chart. -/
theorem isotropic_surfaceGravity_eq (M : ℝ) (hM : M ≠ 0) :
    deriv (isotropicLapseN M) (M / 2) / Real.sqrt (isotropicConformalFactor M (M / 2)) =
      surfaceGravity M := by
  have hρ : M / 2 ≠ 0 := by positivity
  have hplus : 2 * (M / 2) + M ≠ 0 := by
    intro h
    apply hM
    linarith
  rw [(hasDerivAt_isotropicLapseN M (M / 2) hρ hplus).deriv, surfaceGravity_eq]
  have hcf : isotropicConformalFactor M (M / 2) = 4 ^ 2 := by
    unfold isotropicConformalFactor
    rw [isotropicRadius_at_isotropicHorizon M hM]
    unfold schwarzschildHorizonRadius
    field_simp
    norm_num
  rw [hcf, Real.sqrt_sq (by norm_num)]
  field_simp
  ring

/-! ### Cross-check 2: `√f · (√f)'` in the Schwarzschild chart tends to κ -/

/-- For `M > 0`, `r > 2M`: the normal derivative of `N = √f` along the unit normal
    `n^r = √f` equals `f'(r)/2`. -/
theorem schwarzschild_normal_lapse_gradient (M r : ℝ) (hM : 0 < M) (hr : 2 * M < r) :
    Real.sqrt (schwarzschildLapse M r) *
        deriv (fun x => Real.sqrt (schwarzschildLapse M x)) r =
      deriv (schwarzschildLapse M) r / 2 := by
  have hr0 : r ≠ 0 := by
    intro h
    rw [h] at hr
    linarith
  have hfpos : 0 < schwarzschildLapse M r := by
    unfold schwarzschildLapse
    have hr0' : 0 < r := by linarith
    have : 2 * M / r < 1 := by
      rw [div_lt_one hr0']
      exact hr
    linarith
  have hf := hasDerivAt_schwarzschildLapse M r hr0
  rw [(hf.sqrt hfpos.ne').deriv, hf.deriv]
  have hs : 0 < Real.sqrt (schwarzschildLapse M r) := Real.sqrt_pos.mpr hfpos
  field_simp

/-- **Horizon limit:** `√f · (√f)' → κ` as `r → 2M⁺`. -/
theorem tendsto_schwarzschild_normal_lapse_gradient (M : ℝ) (hM : 0 < M) :
    Tendsto (fun r => Real.sqrt (schwarzschildLapse M r) *
        deriv (fun x => Real.sqrt (schwarzschildLapse M x)) r)
      (𝓝[>] (schwarzschildHorizonRadius M)) (𝓝 (surfaceGravity M)) := by
  have hev : (fun r => M / r ^ 2) =ᶠ[𝓝[>] (schwarzschildHorizonRadius M)]
      (fun r => Real.sqrt (schwarzschildLapse M r) *
        deriv (fun x => Real.sqrt (schwarzschildLapse M x)) r) := by
    filter_upwards [self_mem_nhdsWithin] with r hr
    simp only [Set.mem_Ioi, schwarzschildHorizonRadius] at hr
    have hr0 : r ≠ 0 := by
      intro h
      rw [h] at hr
      linarith
    rw [schwarzschild_normal_lapse_gradient M r hM hr,
      (hasDerivAt_schwarzschildLapse M r hr0).deriv]
    field_simp
  have hcont : ContinuousAt (fun r : ℝ => M / r ^ 2) (schwarzschildHorizonRadius M) := by
    have : schwarzschildHorizonRadius M ^ 2 ≠ 0 := by
      unfold schwarzschildHorizonRadius
      positivity
    fun_prop (disch := exact this)
  have hval : M / schwarzschildHorizonRadius M ^ 2 = surfaceGravity M := by
    rw [surfaceGravity_eq]
    unfold schwarzschildHorizonRadius
    field_simp
    ring
  rw [← hval]
  exact (hcont.tendsto.mono_left nhdsWithin_le_nhds).congr' hev

/-! ## 7. Hawking temperature and the first law -/

/-- Hawking temperature `T_H = κ/(2π)` (Hawking 1975, cited). -/
def hawkingTemperature (M : ℝ) : ℝ :=
  surfaceGravity M / (2 * Real.pi)

/-- `T_H = 1/(8πM)`, from the derived `κ = 1/(4M)`. At `M = 0` both sides are `0`. -/
theorem hawkingTemperature_eq (M : ℝ) : hawkingTemperature M = 1 / (8 * Real.pi * M) := by
  unfold hawkingTemperature
  rw [surfaceGravity_eq]
  rcases eq_or_ne M 0 with rfl | hM
  · simp
  · field_simp
    ring

/-- Horizon area `A = 4π r_h² = 16πM²`. -/
def horizonArea (M : ℝ) : ℝ :=
  4 * Real.pi * schwarzschildHorizonRadius M ^ 2

theorem hasDerivAt_horizonArea (M : ℝ) : HasDerivAt horizonArea (32 * Real.pi * M) M := by
  have hfun : horizonArea = fun x : ℝ => 16 * Real.pi * x ^ 2 := by
    funext x
    unfold horizonArea schwarzschildHorizonRadius
    ring
  rw [hfun]
  have h := (hasDerivAt_pow 2 M).const_mul (16 * Real.pi)
  convert h using 1
  ring

/-- **First law of black-hole mechanics** for Schwarzschild, `dM = (κ/8π) dA`:
    `κ/(8π) · dA/dM = 1` for `M ≠ 0`. -/
theorem first_law (M : ℝ) (hM : M ≠ 0) :
    surfaceGravity M / (8 * Real.pi) * deriv horizonArea M = 1 := by
  rw [(hasDerivAt_horizonArea M).deriv, surfaceGravity_eq]
  field_simp
  ring

/-- **Negative control:** the first law fails at `M = 0` (no horizon), so `M ≠ 0` does work. -/
theorem first_law_fails_at_zero_mass :
    ¬ (surfaceGravity 0 / (8 * Real.pi) * deriv horizonArea 0 = 1) := by
  rw [(hasDerivAt_horizonArea 0).deriv]
  simp

/-- Bekenstein–Hawking entropy `S = A/4`. -/
def bekensteinHawkingEntropy (M : ℝ) : ℝ :=
  horizonArea M / 4

/-- **Thermodynamic first law** `dM = T dS`: `T_H · dS/dM = 1` for `M ≠ 0`. -/
theorem first_law_entropy (M : ℝ) (hM : M ≠ 0) :
    hawkingTemperature M * deriv bekensteinHawkingEntropy M = 1 := by
  have hS : HasDerivAt bekensteinHawkingEntropy (32 * Real.pi * M / 4) M := by
    have := (hasDerivAt_horizonArea M).div_const 4
    exact this
  rw [hS.deriv, hawkingTemperature_eq]
  field_simp
  ring

/-- **Negative control:** `T dS/dM = 1` fails at `M = 0` (`T_H(0) = 0` under Lean's
    `1/0 = 0`), so `M ≠ 0` in `first_law_entropy` does work. -/
theorem first_law_entropy_fails_at_zero_mass :
    ¬ (hawkingTemperature 0 * deriv bekensteinHawkingEntropy 0 = 1) := by
  rw [hawkingTemperature_eq]
  simp

/-- **Smarr relation** for Schwarzschild: `κ A/(4π) = M`. -/
theorem smarr_relation (M : ℝ) : surfaceGravity M * horizonArea M / (4 * Real.pi) = M := by
  rw [surfaceGravity_eq]
  unfold horizonArea schwarzschildHorizonRadius
  rcases eq_or_ne M 0 with rfl | hM
  · simp
  · field_simp
    ring

/-- **Smarr relation, thermodynamic form:** `2 T_H S = M`. -/
theorem smarr_relation_thermo (M : ℝ) :
    2 * hawkingTemperature M * bekensteinHawkingEntropy M = M := by
  rw [hawkingTemperature_eq]
  unfold bekensteinHawkingEntropy horizonArea schwarzschildHorizonRadius
  rcases eq_or_ne M 0 with rfl | hM
  · simp
  · field_simp
    ring

/-! ## 8. Checks, concrete instances and kernel guards -/

#check @isotropic_spatial_conformal
#check @isotropicRadius_bijOn_exterior
#check @ppn_beta_iff
#check @ppn_gamma_iff
#check @ppn_coefficients_unique
#check @isotropic_ppn_beta_iff
#check @isotropic_ppn_gamma_iff
#check @isotropic_ppn_gamma_iff_grr
#check @isotropic_grr_without_lapse_gamma_iff
#check @surfaceGravity_eq
#check @isotropic_surfaceGravity_eq
#check @first_law

/-- `M = 1, ρ = 1`: `r = 9/4`, `f(9/4) = 1/9 = (1/3)²`, `(r/ρ)² = 81/16 = (3/2)⁴`. -/
example : isotropicRadius 1 1 = 9 / 4 ∧ isotropicLapse 1 1 = 1 / 9 ∧
    isotropicConformalFactor 1 1 = 81 / 16 := by
  unfold isotropicLapse isotropicConformalFactor schwarzschildLapse isotropicRadius
  norm_num

/-- `M = 1, ρ = 1`: `(dr/dρ)²/f = (3/4)²/(1/9) = 81/16`. -/
example : deriv (isotropicRadius 1) 1 ^ 2 / isotropicLapse 1 1 = 81 / 16 := by
  rw [(isotropic_spatial_conformal 1 1 one_ne_zero (by norm_num) (by norm_num)).1]
  norm_num

/-- The isotropic radius of `r = 9/4` at `M = 1` is recovered as `ρ = 1`. -/
example : (9 / 4 : ℝ) - 1 + Real.sqrt ((9 / 4) ^ 2 - 2 * 1 * (9 / 4)) = 2 * 1 := by
  have h : ((9 / 4 : ℝ) ^ 2 - 2 * 1 * (9 / 4)) = (3 / 4) ^ 2 := by norm_num
  rw [h, Real.sqrt_sq (by norm_num)]
  norm_num

/-- The remainder is not zero: `A(1) = 1/9 ≠ 1 = 1 − 2 + 2`, so the quadratic truncation is
    not exact. -/
example : ppnLapse 1 ≠ 1 - 2 * 1 + 2 * 1 ^ 2 := by
  unfold ppnLapse
  norm_num

/-- β = 2 does not fit. -/
example : ¬ (fun u => ppnLapse u - (1 - 2 * u + 2 * 2 * u ^ 2)) =o[𝓝[>] 0] (fun u => u ^ 2) := by
  rw [ppn_beta_iff]
  norm_num

/-- `M = 1`: the Schwarzschild radial component `g_ρρ` fits `γ = 1` as `ρ → ∞` ... -/
example : (fun ρ => deriv (isotropicRadius 1) ρ ^ 2 / isotropicLapse 1 ρ - (1 + 2 * 1 * (1 / ρ)))
    =o[atTop] (fun ρ => 1 / ρ) :=
  (isotropic_ppn_gamma_iff_grr 1 one_pos 1).mpr rfl

/-- ... while the same component without Schwarzschild's `1/f` does not. -/
example : ¬ (fun ρ => deriv (isotropicRadius 1) ρ ^ 2 - (1 + 2 * 1 * (1 / ρ)))
    =o[atTop] (fun ρ => 1 / ρ) := by
  rw [isotropic_grr_without_lapse_gamma_iff 1 one_pos]
  norm_num

/-- Solar-mass black hole in geometric units `M = 1`: `κ = 1/4`, `T_H = 1/(8π)`. -/
example : surfaceGravity 1 = 1 / 4 ∧ hawkingTemperature 1 = 1 / (8 * Real.pi) := by
  rw [surfaceGravity_eq, hawkingTemperature_eq]
  norm_num

assert_pure_kernel hasDerivAt_isotropicRadius
assert_pure_kernel isotropicRadius_sub_horizon
assert_pure_kernel isotropicRadius_at_isotropicHorizon
assert_pure_kernel isotropicRadius_inversion
assert_pure_kernel isotropicRadius_strictMonoOn
assert_pure_kernel isotropicRadius_bijOn_exterior
assert_pure_kernel isotropic_lapse_eq
assert_pure_kernel isotropicLapse_at_isotropicHorizon
assert_pure_kernel isotropic_spatial_conformal
assert_pure_kernel isotropic_spatial_conformal_exterior
assert_pure_kernel isotropic_spatial_conformal_fails_at_isotropic_horizon
assert_pure_kernel schwarzschild_coords_not_isotropic
assert_pure_kernel isotropicLapse_eq_ppnLapse
assert_pure_kernel isotropicConformalFactor_eq_ppnSpatial
assert_pure_kernel ppn_gtt_expansion
assert_pure_kernel ppn_gij_expansion
assert_pure_kernel ppn_gtt_remainder_bounds
assert_pure_kernel ppn_gij_remainder_bounds
assert_pure_kernel isLittleO_of_eventuallyEq_pow_mul
assert_pure_kernel coeff_eq_of_isLittleO
assert_pure_kernel ppn_beta_eq_one
assert_pure_kernel ppn_gamma_eq_one
assert_pure_kernel ppn_newton_expansion
assert_pure_kernel ppn_newton_iff
assert_pure_kernel ppn_beta_iff
assert_pure_kernel ppn_gamma_iff
assert_pure_kernel ppn_coefficients_unique
assert_pure_kernel brans_dicke_omega_zero_excluded
assert_pure_kernel tendsto_mass_div_atTop
assert_pure_kernel isLittleO_atTop_of_nhdsGT
assert_pure_kernel isotropic_ppn_newton_iff
assert_pure_kernel isotropic_ppn_beta_iff
assert_pure_kernel isotropic_ppn_gamma_iff
assert_pure_kernel eventually_isotropic_grr_eq
assert_pure_kernel isotropic_ppn_gamma_iff_grr
assert_pure_kernel isotropic_grr_without_lapse_gamma_iff
assert_pure_kernel hasDerivAt_schwarzschildLapse
assert_pure_kernel surfaceGravity_eq
assert_pure_kernel surfaceGravity_pos
assert_pure_kernel isotropicLapseN_sq
assert_pure_kernel isotropicLapseN_pos
assert_pure_kernel hasDerivAt_isotropicLapseN
assert_pure_kernel isotropic_surfaceGravity_eq
assert_pure_kernel schwarzschild_normal_lapse_gradient
assert_pure_kernel tendsto_schwarzschild_normal_lapse_gradient
assert_pure_kernel hawkingTemperature_eq
assert_pure_kernel hasDerivAt_horizonArea
assert_pure_kernel first_law
assert_pure_kernel first_law_fails_at_zero_mass
assert_pure_kernel first_law_entropy
assert_pure_kernel first_law_entropy_fails_at_zero_mass
assert_pure_kernel smarr_relation
assert_pure_kernel smarr_relation_thermo


end

end PhysProof.Physics.Gravity.SchwarzschildPPN
