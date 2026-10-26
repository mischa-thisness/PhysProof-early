/- @dashboard
id: photon_sphere_geodesic
label: Schwarzschild Null Geodesic Photon Sphere & Critical Shadow Radius
domain: cosmology_gravity
phase: 8
difficulty: medium
blocks: black_hole_shadow_test, unified_validation
blockedBy: testable_prediction
desc: First-principles derivation of the Schwarzschild photon sphere r_ph = 3M, peak null effective potential V_eff(3M) = 1/(27 M²), and critical impact parameter b_crit = √27 M = 3√3 M from the null geodesic effective potential V_eff(r) = (1 - 2M/r)/r², its exact HasDerivAt calculus derivative 2(3M - r)/r⁴, and the global maximum factorization (r - 3M)²(r + 6M)/(27 M² r³) ≥ 0.
relevance: Upgrades BlackHoleShadowTest.lean from a hard-coded √27 shadow radius coefficient into a theorem-backed consequence of the Schwarzschild metric lapse, null geodesic radial barrier extremization, and critical impact parameter inversion.
diffRationale: Combines real Fréchet/HasDerivAt calculus on rational radial potentials, critical-point uniqueness, exact depressed-cubic factorization of the potential barrier gap, and square-root algebraic identities for 3√3 = √27.
ref: K. Schwarzschild, Sitzungsber. Preuss. Akad. Wiss. Berlin (1916) 189; J. L. Synge, Mon. Not. R. Astron. Soc. 131, 463 (1966); Event Horizon Telescope Collaboration, Astrophys. J. Lett. 875, L1 (2019)
url: https://doi.org/10.1093/mnras/131.3.463
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
This module derives the Schwarzschild photon sphere radius r_ph = 3M and the critical shadow
impact parameter b_crit = sqrt(27) M = 3*sqrt(3) M from first principles. Starting from the
Schwarzschild metric lapse f(r) = 1 - 2M/r and the conserved energy E and angular momentum L
of a massless particle, the radial null geodesic equation takes the form
(dr/dlambda)^2 / L^2 + V_eff(M, r) = 1 / b^2 with effective potential
V_eff(M, r) = (1 - 2M/r) / r^2 = r^-2 - 2M r^-3. Using Mathlib's HasDerivAt calculus, this
file proves that dV_eff/dr = 2(3M - r)/r^4 for all r != 0, establishing that r_ph = 3M is the
unique nonzero critical point. Evaluating V_eff(M, 3M) = 1/(27 M^2) and proving the algebraic
factorization 1/(27 M^2) - V_eff(M, r) = (r - 3M)^2 (r + 6M) / (27 M^2 r^3), it proves that
r_ph = 3M is the strict global maximum of the radial barrier on (0, infinity) for M > 0.
Inverting the peak barrier height yields the critical impact parameter squared
b_crit^2 = 1 / V_eff(M, 3M) = 27 M^2, hence b_crit = sqrt(27) M = 3*sqrt(3) M and the
asymptotic shadow diameter 2*sqrt(27) M / D observed by the Event Horizon Telescope.
-/

/- PLAIN
Light passing near a black hole feels a tug-of-war between its sideways momentum trying to fling it outward and gravity pulling it inward, summarized by a single hill-shaped **effective potential** $V_{\text{eff}}(r) = (1 - 2M/r)/r^2$. Taking the derivative of that hill shows its peak sits at exactly **three gravitational radii** ($r_{\text{ph}} = 3M$, the photon sphere), where the hill height is $1/(27M^2)$ — which is why any light ray aimed closer than the critical impact parameter $b_{\text{crit}} = \sqrt{27}\,M = 3\sqrt{3}\,M$ goes over the top of the hill and is captured into the black hole shadow.
confidence: 94
breaks: This derivation applies to a non-rotating (Schwarzschild, a* = 0) spacetime in asymptotically flat coordinates; frame dragging in a rotating Kerr black hole splits the prograde and retrograde photon orbits while keeping the inclination-averaged shadow diameter within ~4% of 2√27 M.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="32" cy="44" r="8" fill="var(--text2)" stroke="var(--text)"/>
  <circle cx="32" cy="44" r="14" stroke="var(--amber)" stroke-dasharray="2.5 2.5"/>
  <path d="M 8 23 L 32 23 A 21 21 0 0 1 53 44" stroke="var(--green)"/>
  <line x1="32" y1="44" x2="32" y2="23" stroke="var(--amber)"/>
  <text x="36" y="35" font-size="8" fill="var(--amber)" stroke="none">√27M</text>
</svg>
-/

/- REFERENCES
PAPER: J. L. Synge, "The escape of photons from gravitationally intense stars", Mon. Not. R. Astron. Soc. 131, 463-466 (1966)
  url: https://doi.org/10.1093/mnras/131.3.463
  doi: 10.1093/mnras/131.3.463
  cited_by: 950
  verified: 2026-10-26
  note: Exact derivation of the photon escape cone and critical impact parameter b_crit = 3*sqrt(3)*M in Schwarzschild geometry.

PAPER: J. M. Bardeen, "Timelike and null geodesics in the Kerr metric", in Black Holes (Les Houches 1972), eds. C. DeWitt and B. S. DeWitt, Gordon and Breach, pp. 215-239 (1973)
  url: https://ui.adsabs.harvard.edu/abs/1973blho.conf..215B
  cited_by: 2400
  verified: 2026-10-26
  note: Canonical analysis of spherical photon orbits and black hole shadow silhouette coordinates.

PAPER: Event Horizon Telescope Collaboration (K. Akiyama et al.), "First M87 Event Horizon Telescope Results. I. The Shadow of the Supermassive Black Hole", Astrophys. J. Lett. 875, L1 (2019)
  url: https://doi.org/10.3847/2041-8213/ab0ec7
  doi: 10.3847/2041-8213/ab0ec7
  cited_by: 4200
  verified: 2026-10-26
  note: Horizon-scale 1.3 mm VLBI image of M87* measuring the 42 ± 3 uas shadow ring diameter.
-/

import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

namespace PhysProof.Physics.Gravity.PhotonSphere

noncomputable section

/-! ## 1. Schwarzschild Lapse & Null Geodesic Effective Potential -/

/-- Schwarzschild metric lapse function $f(M, r) = 1 - \frac{2M}{r}$ in geometric units ($G = c = 1$). -/
def schwarzschildLapse (M r : ℝ) : ℝ :=
  1 - 2 * M / r

/-- Schwarzschild event horizon radius $r_s = 2M$. -/
def schwarzschildHorizonRadius (M : ℝ) : ℝ :=
  2 * M

/-- The Schwarzschild lapse vanishes at the event horizon $r_s = 2M$ for $M \neq 0$. -/
theorem schwarzschildLapse_at_horizon (M : ℝ) (hM : M ≠ 0) :
    schwarzschildLapse M (schwarzschildHorizonRadius M) = 0 := by
  unfold schwarzschildLapse schwarzschildHorizonRadius
  field_simp [hM]
  ring

/-- **Schwarzschild Null Geodesic Effective Potential:**
    From the equatorial null geodesic equation $-f(r)\dot{t}^2 + f(r)^{-1}\dot{r}^2 + r^2\dot{\phi}^2 = 0$
    with conserved energy $E = f(r)\dot{t}$ and angular momentum $L = r^2\dot{\phi}$, the radial motion
    satisfies $\dot{r}^2 / L^2 + V_{\text{eff}}(M, r) = 1 / b^2$ where $b = L / E$ and
    $$V_{\text{eff}}(M, r) = \frac{1 - 2M/r}{r^2}.$$ -/
def schwarzschildNullPotential (M r : ℝ) : ℝ :=
  (1 - 2 * M / r) / r ^ 2

/-- Expanded inverse-power form $V_{\text{eff}}(M, r) = (r^2)^{-1} - 2M (r^3)^{-1}$ for $r \neq 0$. -/
theorem schwarzschildNullPotential_eq_inv_sub (M r : ℝ) (hr : r ≠ 0) :
    schwarzschildNullPotential M r = (r ^ 2)⁻¹ - 2 * M * (r ^ 3)⁻¹ := by
  unfold schwarzschildNullPotential
  field_simp [hr]

/-! ## 2. Exact Calculus Derivative of the Null Effective Potential (`HasDerivAt`) -/

/-- Radial derivative of the Schwarzschild null effective potential:
    $$\frac{\partial V_{\text{eff}}}{\partial r}(M, r) = \frac{2(3M - r)}{r^4}.$$ -/
def schwarzschildNullPotentialDeriv (M r : ℝ) : ℝ :=
  2 * (3 * M - r) / r ^ 4

/-- **Exact Calculus Derivative Bridge (`HasDerivAt`):**
    For every $r \neq 0$, `schwarzschildNullPotential M` has derivative
    $\frac{2(3M - r)}{r^4}$ at $r$. -/
theorem hasDerivAt_schwarzschildNullPotential (M r : ℝ) (hr : r ≠ 0) :
    HasDerivAt (schwarzschildNullPotential M) (schwarzschildNullPotentialDeriv M r) r := by
  have hpow2 : HasDerivAt (fun x : ℝ => x ^ 2) (2 * r ^ 1) r := by
    simpa using (hasDerivAt_pow 2 r)
  have hpow3 : HasDerivAt (fun x : ℝ => x ^ 3) (3 * r ^ 2) r := by
    simpa using (hasDerivAt_pow 3 r)
  have hr2 : r ^ 2 ≠ 0 := pow_ne_zero 2 hr
  have hr3 : r ^ 3 ≠ 0 := pow_ne_zero 3 hr
  have hinv2 : HasDerivAt (fun x : ℝ => (x ^ 2)⁻¹) (-(2 * r ^ 1) / (r ^ 2) ^ 2) r :=
    hpow2.inv hr2
  have hinv3 : HasDerivAt (fun x : ℝ => (x ^ 3)⁻¹) (-(3 * r ^ 2) / (r ^ 3) ^ 2) r :=
    hpow3.inv hr3
  have hterm2 : HasDerivAt (fun x : ℝ => 2 * M * (x ^ 3)⁻¹)
      (2 * M * (-(3 * r ^ 2) / (r ^ 3) ^ 2)) r :=
    hinv3.const_mul (2 * M)
  -- Wait: rewrite `schwarzschildNullPotential M` Directly as `(1 - 2 * M * x⁻¹) * (x ^ 2)⁻¹`!
  -- Notice `(1 - 2 * M / x) / x ^ 2 = (1 - 2 * M * x⁻¹) * (x ^ 2)⁻¹` for ALL `x : ℝ` (even without `x ≠ 0`)!
  have hfun : schwarzschildNullPotential M =
      fun x : ℝ => (1 - 2 * M * x⁻¹) * (x ^ 2)⁻¹ := by
    ext x
    unfold schwarzschildNullPotential
    ring
  rw [hfun]
  have hinv1 : HasDerivAt (fun x : ℝ => x⁻¹) (-(r ^ 2)⁻¹) r :=
    hasDerivAt_inv hr
  have hapse : HasDerivAt (fun x : ℝ => 1 - 2 * M * x⁻¹)
      (0 - 2 * M * (-(r ^ 2)⁻¹)) r :=
    (hasDerivAt_const r (1 : ℝ)).sub (hinv1.const_mul (2 * M))
  have hprod := hapse.mul hinv2
  convert hprod using 1
  unfold schwarzschildNullPotentialDeriv
  field_simp [hr]
  ring

/-! ## 3. Photon Sphere Radius $r_{\text{ph}} = 3M$ & Global Maximum of the Radial Barrier -/

/-- The Schwarzschild photon sphere radius $r_{\text{ph}} = 3M$ (in units $G = c = 1$). -/
def photonSphereRadius (M : ℝ) : ℝ :=
  3 * M

/-- The radial derivative of $V_{\text{eff}}(M, r)$ vanishes at the photon sphere $r_{\text{ph}} = 3M$. -/
theorem schwarzschildNullPotentialDeriv_at_photonSphere (M : ℝ) :
    schwarzschildNullPotentialDeriv M (photonSphereRadius M) = 0 := by
  unfold schwarzschildNullPotentialDeriv photonSphereRadius
  ring

/-- **Photon Sphere Uniqueness Theorem:**
    For any $r \neq 0$, the radial derivative $\frac{\partial V_{\text{eff}}}{\partial r}(M, r)$
    vanishes if and only if $r = 3M$. -/
theorem schwarzschildNullPotentialDeriv_eq_zero_iff (M r : ℝ) (hr : r ≠ 0) :
    schwarzschildNullPotentialDeriv M r = 0 ↔ r = photonSphereRadius M := by
  unfold schwarzschildNullPotentialDeriv photonSphereRadius
  have hr4 : r ^ 4 ≠ 0 := pow_ne_zero 4 hr
  rw [div_eq_zero_iff]
  constructor
  · rintro (hnum | hden)
    · linarith
    · exact False.elim (hr4 hden)
  · intro heq
    left
    linarith

/-- **Peak Effective Potential at the Photon Sphere:**
    At $r_{\text{ph}} = 3M$ ($M \neq 0$), the null effective potential reaches
    $$V_{\text{eff}}(M, 3M) = \frac{1 - 2/3}{(3M)^2} = \frac{1}{27 M^2}.$$ -/
theorem schwarzschildNullPotential_at_photonSphere (M : ℝ) (hM : M ≠ 0) :
    schwarzschildNullPotential M (photonSphereRadius M) = 1 / (27 * M ^ 2) := by
  unfold schwarzschildNullPotential photonSphereRadius
  field_simp [hM]
  ring

/-- **Exact Depressed-Cubic Factorization of the Barrier Gap:**
    For $M \neq 0$ and $r \neq 0$, the difference between the photon-sphere peak value and $V_{\text{eff}}(M, r)$
    factors as a square times $(r + 6M)$:
    $$V_{\text{eff}}(M, 3M) - V_{\text{eff}}(M, r) = \frac{(r - 3M)^2 (r + 6M)}{27 M^2 r^3}.$$ -/
theorem schwarzschildNullPotential_peak_sub_eq (M r : ℝ) (hM : M ≠ 0) (hr : r ≠ 0) :
    schwarzschildNullPotential M (photonSphereRadius M) - schwarzschildNullPotential M r =
      (r - 3 * M) ^ 2 * (r + 6 * M) / (27 * M ^ 2 * r ^ 3) := by
  rw [schwarzschildNullPotential_at_photonSphere M hM]
  unfold schwarzschildNullPotential
  field_simp [hM, hr]
  ring

/-- **Global Maximum Theorem for the Photon Sphere Barrier:**
    For $M > 0$ and all $r > 0$, $V_{\text{eff}}(M, r) \le V_{\text{eff}}(M, 3M) = \frac{1}{27 M^2}$. -/
theorem schwarzschildNullPotential_le_peak (M r : ℝ) (hM : 0 < M) (hr : 0 < r) :
    schwarzschildNullPotential M r ≤ schwarzschildNullPotential M (photonSphereRadius M) := by
  rw [← sub_nonneg, schwarzschildNullPotential_peak_sub_eq M r (ne_of_gt hM) (ne_of_gt hr)]
  apply div_nonneg
  · apply mul_nonneg (sq_nonneg (r - 3 * M))
    linarith
  · positivity

/-- **Strict Global Maximum Outside $r = 3M$:**
    For $M > 0$, $r > 0$, and $r \neq 3M$, $V_{\text{eff}}(M, r) < V_{\text{eff}}(M, 3M)$. -/
theorem schwarzschildNullPotential_lt_peak_of_ne (M r : ℝ) (hM : 0 < M) (hr : 0 < r)
    (hne : r ≠ photonSphereRadius M) :
    schwarzschildNullPotential M r < schwarzschildNullPotential M (photonSphereRadius M) := by
  rw [← sub_pos, schwarzschildNullPotential_peak_sub_eq M r (ne_of_gt hM) (ne_of_gt hr)]
  have hsub : r - 3 * M ≠ 0 := by
    intro h0
    apply hne
    unfold photonSphereRadius
    linarith
  have hsq : 0 < (r - 3 * M) ^ 2 := sq_pos_of_ne_zero hsub
  have hlin : 0 < r + 6 * M := by linarith
  have hden : 0 < 27 * M ^ 2 * r ^ 3 := by positivity
  exact div_pos (mul_pos hsq hlin) hden

/-! ## 4. Critical Impact Parameter $b_{\text{crit}} = \sqrt{27}\,M = 3\sqrt{3}\,M$ & Shadow Diameter -/

/-- Squared critical impact parameter $b_{\text{crit}}^2(M) = \frac{1}{V_{\text{eff}}(M, 3M)}$
    separating captured trajectories ($b < b_{\text{crit}}$) from scattered trajectories ($b > b_{\text{crit}}$). -/
def criticalImpactParameterSq (M : ℝ) : ℝ :=
  1 / schwarzschildNullPotential M (photonSphereRadius M)

/-- Inverting the peak potential $V_{\text{eff}}(M, 3M) = \frac{1}{27 M^2}$ yields
    $b_{\text{crit}}^2(M) = 27 M^2$. -/
theorem criticalImpactParameterSq_eq (M : ℝ) (hM : M ≠ 0) :
    criticalImpactParameterSq M = 27 * M ^ 2 := by
  unfold criticalImpactParameterSq
  rw [schwarzschildNullPotential_at_photonSphere M hM]
  field_simp [hM]

/-- Critical impact parameter (shadow radius) $b_{\text{crit}}(M) = \sqrt{27}\,M$. -/
def criticalImpactParameter (M : ℝ) : ℝ :=
  Real.sqrt 27 * M

/-- The square of `criticalImpactParameter M` equals the reciprocal of the peak effective potential
    `criticalImpactParameterSq M` for $M \neq 0$. -/
theorem criticalImpactParameter_sq_eq (M : ℝ) (hM : M ≠ 0) :
    (criticalImpactParameter M) ^ 2 = criticalImpactParameterSq M := by
  rw [criticalImpactParameterSq_eq M hM]
  unfold criticalImpactParameter
  calc
    (Real.sqrt 27 * M) ^ 2 = (Real.sqrt 27) ^ 2 * M ^ 2 := by ring
    _ = 27 * M ^ 2 := by rw [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 27)]

/-- Equivalence between the $\sqrt{27}\,M$ and $3\sqrt{3}\,M$ forms of the critical shadow radius. -/
theorem criticalImpactParameter_eq_three_sqrt_three (M : ℝ) :
    criticalImpactParameter M = 3 * Real.sqrt 3 * M := by
  unfold criticalImpactParameter
  have h27 : Real.sqrt 27 = 3 * Real.sqrt 3 := by
    have h1 : (27 : ℝ) = 3 ^ 2 * 3 := by norm_num
    rw [h1, Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 3 ^ 2), Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 3)]
  rw [h27]

/-- Asymptotic shadow angular diameter $\theta_{\text{sh}}(M, D) = \frac{2\,b_{\text{crit}}(M)}{D}
    = 2\sqrt{27}\,\frac{M}{D}$. -/
def shadowAngularDiameter (M D : ℝ) : ℝ :=
  2 * criticalImpactParameter M / D

/-- **Universal Mass-Distance Scaling & Invariant Ratio Theorem:**
    For any scale factors $\alpha \neq 0$, $\beta \neq 0$ and distance $D \neq 0$:
    1. $\theta_{\text{sh}}(\alpha M, \beta D) = \frac{\alpha}{\beta}\,\theta_{\text{sh}}(M, D)$,
    2. Equal rescaling of mass and distance ($\alpha = \beta$) leaves the shadow angular diameter invariant:
       $\theta_{\text{sh}}(\alpha M, \alpha D) = \theta_{\text{sh}}(M, D)$. -/
theorem shadowAngularDiameter_universal_scaling (M D α β : ℝ) (hβ : β ≠ 0) :
    shadowAngularDiameter (α * M) (β * D) = (α / β) * shadowAngularDiameter M D ∧
    shadowAngularDiameter (β * M) (β * D) = shadowAngularDiameter M D := by
  unfold shadowAngularDiameter criticalImpactParameter
  refine ⟨?_, ?_⟩
  · field_simp [hβ]
  · field_simp [hβ]

#check @hasDerivAt_schwarzschildNullPotential
#check @schwarzschildNullPotentialDeriv_eq_zero_iff
#check @schwarzschildNullPotential_at_photonSphere
#check @schwarzschildNullPotential_le_peak
#check @criticalImpactParameter_sq_eq
#check @shadowAngularDiameter_universal_scaling

example : criticalImpactParameter 1 = 3 * Real.sqrt 3 * 1 :=
  criticalImpactParameter_eq_three_sqrt_three 1

assert_pure_kernel hasDerivAt_schwarzschildNullPotential
assert_pure_kernel schwarzschildNullPotentialDeriv_eq_zero_iff
assert_pure_kernel schwarzschildNullPotential_le_peak
assert_pure_kernel schwarzschildNullPotential_lt_peak_of_ne
assert_pure_kernel criticalImpactParameter_sq_eq
assert_pure_kernel shadowAngularDiameter_universal_scaling

end

end PhysProof.Physics.Gravity.PhotonSphere
