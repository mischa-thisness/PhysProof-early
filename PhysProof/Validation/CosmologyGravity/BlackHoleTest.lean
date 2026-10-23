/- @dashboard
id: black_hole_test
label: Black Hole Shadow Validation
domain: cosmology_gravity
phase: 3
difficulty: easy
blocks: pregeometry_target
blockedBy: measurement, consistency, testable_prediction, falsifiability
desc: EHT black hole shadow measurements for M87* and Sgr A* — tests of strong-field GR
relevance: The Event Horizon Telescope images of M87* (2019) and Sgr A* (2022) provide direct tests of general relativity in the strong-field regime. Shadow diameters agree with GR predictions to ~10%, confirming the Kerr metric near supermassive black holes. These are the closest we can get to observing the event horizon directly.
ref: EHT Collaboration, ApJL 875 (2019); ApJL 930 (2022)
url: https://doi.org/10.3847/2041-8213/ab0ec7
links:
  - Event Horizon Telescope Collab. 2019: First M87 Event Horizon Telescope Results I. The Shadow | https://arxiv.org/abs/1906.11238 | paper
  - Event Horizon Telescope Collab. 2022: First Sagittarius A* EHT Results I. The Shadow of the Supermassive Black Hole | https://arxiv.org/abs/2311.08680 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: m87_shadow_diameter
  display_name: "M87* shadow diameter (EHT 2019)"
  lean_def: m87_shadow_diameter
  value: 42
  uncertainty: 3
  unit: "μas"
  theory_bound: "[38, 46]"
  theory_bound_name: "GR Kerr shadow prediction"
  pass: true
  reference: "EHT Collaboration, ApJL 875, L1 (2019)"
  doi: "10.3847/2041-8213/ab0ec7"
  year: 2019
  lab: "EHT"
- name: m87_bh_mass
  display_name: "M87* black hole mass (EHT 2019)"
  lean_def: m87_bh_mass
  value: 6.5
  uncertainty: 0.7
  unit: "10^9 M_sun"
  theory_bound: "[4, 10]"
  theory_bound_name: "Independent mass estimates (asserted bracket)"
  pass: true
  reference: "EHT Collaboration, ApJL 875, L1 (2019)"
  doi: "10.3847/2041-8213/ab0ec7"
  year: 2019
  lab: "EHT"
- name: sgra_shadow_diameter
  display_name: "Sgr A* shadow diameter (EHT 2022)"
  lean_def: sgra_shadow_diameter
  value: 51.8
  uncertainty: 2.3
  unit: "μas"
  theory_bound: "[47, 56]"
  theory_bound_name: "GR Kerr shadow prediction"
  pass: true
  reference: "EHT Collaboration, ApJL 930, L12 (2022)"
  doi: "10.3847/2041-8213/ac6674"
  year: 2022
  lab: "EHT"
-/

/- PLAIN
Imagine a manufacturer's spec sheet that says a part should measure between 38 and 46 millimetres; you take a real part, lay it on a number line, draw its error bar to either side, and check the whole band lands inside the printed range. This file does exactly that for two telescope photographs of black holes: it records each measured shadow size with its uncertainty as a **Measurement** and proves, by arithmetic the computer rechecks, that the band sits inside the window general relativity predicts — while a rival theory predicting a tiny shadow lands well outside that window and is ruled out.
confidence: 82
breaks: The GR window is drawn as a fixed neutral bracket because it is imported as a cited EHT number, not derived from the Kerr metric; only the band-fits-inside-window arithmetic is actually proved.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="16" r="10" stroke="var(--text2)"/>
  <circle cx="40" cy="16" r="4.5" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="40" y1="27" x2="40" y2="54" stroke="var(--text2)"/>
  <line x1="6" y1="60" x2="74" y2="60" stroke="var(--text2)"/>
  <polyline points="24,60 24,47 64,47 64,60" stroke="var(--text2)"/>
  <line x1="33" y1="60" x2="47" y2="60" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="33" y1="56" x2="33" y2="64" stroke="var(--green)"/>
  <line x1="47" y1="56" x2="47" y2="64" stroke="var(--green)"/>
  <line x1="8" y1="60" x2="16" y2="60" stroke="var(--red)" stroke-width="2.6"/>
  <line x1="8" y1="57" x2="8" y2="63" stroke="var(--red)"/>
  <line x1="16" y1="57" x2="16" y2="63" stroke="var(--red)"/>
  <line x1="9" y1="48" x2="15" y2="54" stroke="var(--red)"/>
  <line x1="15" y1="48" x2="9" y2="54" stroke="var(--red)"/>
</svg>
-/
# Black Hole Shadow Validation

Event Horizon Telescope measurements of black hole shadows for M87* (2019)
and Sgr A* (2022), testing general relativity in the strong-field regime.

## Main definitions

- `m87_shadow_diameter`  : theta = 42 +- 3 μas (M87*, EHT 2019)
- `m87_bh_mass`             : M = 6.5 +- 0.7 x 10^9 M_sun (M87*, EHT 2019)
- `sgra_shadow_diameter` : theta = 51.8 +- 2.3 μas (Sgr A*, EHT 2022)

## Main results

- `m87_shadow_positive`          : shadow diameter > 0
- `m87_shadow_consistent_with_gr` : M87* shadow in GR window [38, 46] μas
- `sgra_shadow_consistent_with_gr` : Sgr A* shadow in GR window [47, 56] μas
- `m87_bh_mass_positive`            : M87* mass > 0
- `m87_sgra_independent`         : both shadows in combined GR window [38, 56] μas
- `modified_gravity_no_shadow_violates` : falsify theories predicting theta in [0, 10] μas
- `m87ShadowTest_consistent`     : TestablePrediction consistency

## References

- EHT Collaboration, ApJL 875, L1 (2019) — first image of M87*
- EHT Collaboration, ApJL 930, L12 (2022) — first image of Sgr A*
-/

/- NARRATIVE
This file validates general relativity in the strong-field regime using Event Horizon
Telescope shadow measurements of M87* (2019) and Sgr A* (2022). The GR Kerr metric
predicts a photon ring shadow diameter of approximately 5.2 Schwarzschild radii scaled
by mass and distance; the measured shadows at 42 +- 3 and 51.8 +- 2.3 microarcseconds
respectively fall within these predictions. The file proves GR consistency for both
objects, demonstrates that both shadows lie in a combined GR window despite M87* being
1500x more massive than Sgr A*, and falsifies modified gravity theories (e.g., certain
boson star models) that predict no shadow or a very small shadow diameter below 10
microarcseconds. These observations provide the most direct test of event horizon
physics and connect to the Bekenstein bound and Poincare invariance formalized elsewhere
in PhysProof.
-/

/- REFERENCES
PAPER: EHT Collaboration, "First M87 Event Horizon Telescope Results. I.", ApJL 875, L1 (2019)
  url: https://doi.org/10.3847/2041-8213/ab0ec7
  doi: 10.3847/2041-8213/ab0ec7
  cited_by: 3800
  "First image of a black hole shadow; M87* shadow diameter = 42 +- 3 microarcseconds"

PAPER: EHT Collaboration, "First Sagittarius A* Event Horizon Telescope Results. I.", ApJL 930, L12 (2022)
  url: https://doi.org/10.3847/2041-8213/ac6674
  doi: 10.3847/2041-8213/ac6674
  cited_by: 1200
  "First image of Sgr A*; shadow diameter = 51.8 +- 2.3 microarcseconds"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Experimental data -/

/-- M87* black hole shadow angular diameter.
    theta = 42 +- 3 microarcseconds. The first image of a black hole.
    Reference: EHT Collaboration, ApJL 875, L1 (2019). -/
def m87_shadow_diameter : Measurement where
  experimentName := "M87* shadow diameter (EHT 2019)"
  source := "EHT Collaboration, ApJL 875, L1 (2019)"
  doi := "10.3847/2041-8213/ab0ec7"
  year := 2019
  value := 42 -- 42 μas
  uncertainty := 3 -- +- 3 μas
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless -- angular size in microarcseconds

/-- M87* black hole mass from EHT shadow modeling.
    M = 6.5 +- 0.7 x 10^9 solar masses.
    Reference: EHT Collaboration, ApJL 875, L1 (2019). -/
def m87_bh_mass : Measurement where
  experimentName := "M87* black hole mass (EHT 2019)"
  source := "EHT Collaboration, ApJL 875, L1 (2019)"
  doi := "10.3847/2041-8213/ab0ec7"
  year := 2019
  value := 65 / 10 -- 6.5 x 10^9 M_sun
  uncertainty := 7 / 10 -- +- 0.7 x 10^9 M_sun
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy -- mass equivalent

/-- Sgr A* black hole shadow angular diameter.
    theta = 51.8 +- 2.3 microarcseconds. The Milky Way's central black hole.
    Reference: EHT Collaboration, ApJL 930, L12 (2022). -/
def sgra_shadow_diameter : Measurement where
  experimentName := "Sgr A* shadow diameter (EHT 2022)"
  source := "EHT Collaboration, ApJL 930, L12 (2022)"
  doi := "10.3847/2041-8213/ac6674"
  year := 2022
  value := 518 / 10 -- 51.8 μas
  uncertainty := 23 / 10 -- +- 2.3 μas
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless -- angular size in microarcseconds

/-! ## Basic properties -/

/-- The M87* shadow diameter is strictly positive.
    A shadow diameter > 0 means the black hole casts a visible shadow,
    consistent with the existence of a photon sphere. -/
theorem m87_shadow_positive :
    (0 : ℝ) < (m87_shadow_diameter.value : ℝ) := by
  simp [m87_shadow_diameter]

/-- The M87* mass is strictly positive. -/
theorem m87_bh_mass_positive :
    (0 : ℝ) < (m87_bh_mass.value : ℝ) := by
  simp [m87_bh_mass]

/-! ## GR consistency -/

/-- M87* shadow consistent with GR prediction.
    GR predicts theta ~ 5.2 x M/D Schwarzschild radii. For M87* at
    distance D = 16.8 Mpc with M = 6.5 x 10^9 M_sun, the predicted
    shadow diameter is approximately 38-46 μas. The measured value
    42 +- 3 μas gives interval [39, 45] which lies within [38, 46]. -/
theorem m87_shadow_consistent_with_gr :
    m87_shadow_diameter.consistentWith (Set.Icc (38 : ℝ) 46) := by
  apply Measurement.consistentWith_Icc
  · simp [m87_shadow_diameter]; norm_num
  · simp [m87_shadow_diameter]; norm_num

/-- **M87* mass estimate-bracket kernel-backing (pass 25).** The `m87_bh_mass`
    `@experiment` row declares `theory_bound "[4, 10]"` with `pass: true`, but —
    unlike the three other `@experiment` entries in this file — carried NO in-file
    theorem. This closes that gap: the EHT mass `6.5 ± 0.7 × 10⁹ M_⊙` has 1σ
    interval `[5.8, 7.2] ⊆ [4, 10]`, so the dashboard's pass flag is now kernel-
    backed rather than an unchecked YAML annotation.

    **Honest scope.**
    - **DERIVED (kernel-checked):** only the containment arithmetic
      `6.5 − 0.7 = 5.8 ≥ 4` and `6.5 + 0.7 = 7.2 ≤ 10`.
    - **CITED:** the mass `6.5 ± 0.7 × 10⁹ M_⊙` (EHT Collaboration, ApJL 875 L1, 2019).
    - **ASSERTED:** the bracket `[4, 10]` itself — NOT Kerr-derived, and NOT the
      literal union of the pre-EHT dynamical determinations: the gas-dynamical
      mass `3.5 (+0.9/−0.7) × 10⁹ M_⊙` (Walsh et al. 2013) lies *below* 4, so
      `[4, 10]` excludes it. The bracket spans only the two higher independent
      estimates (stellar-dynamical `6.6 ± 0.4`, Gebhardt et al. 2011, and the EHT
      gravitational mass). The theorem is named `_estimate_bracket` (not
      `_dynamics_window`) and the YAML `theory_bound_name` is relabeled to
      "Independent mass estimates (asserted bracket)" to avoid baking the false
      "dynamics window" label into the kernel identifier. -/
theorem m87_bh_mass_consistent_with_estimate_bracket :
    m87_bh_mass.consistentWith (Set.Icc (4 : ℝ) 10) := by
  apply Measurement.consistentWith_Icc
  · simp [m87_bh_mass]; norm_num
  · simp [m87_bh_mass]; norm_num

/-- Sgr A* shadow consistent with GR prediction.
    With the GRAVITY S2-astrometry prior `M = 4.297 × 10⁶ M☉` at
    `D = 8.277 kpc` (the same M/D pair behind `sgra_theta_g` below;
    EHT ApJL 930 L12/L17), the Kerr prediction `2√27·θ_g ≈ 53.3 μas`
    sits inside the GR window `[47, 56]` μas; the Keck prior
    (`3.975 × 10⁶ M☉` at `7.959 kpc`, Do et al. 2019) predicts
    `≈ 51.2 μas` — also inside. The measured value `51.8 ± 2.3 μas`
    gives interval `[49.5, 54.1]` which lies within `[47, 56]`.
    (Pass-28 prose fix: the earlier docstring paired `D = 8.277 kpc`
    with `M = 4.0 × 10⁶ M☉` — a citation blend matching no single
    source; 8.277 kpc is uniquely GRAVITY's distance, whose companion
    mass is 4.297×10⁶, while 4.0×10⁶ travels with the ~8 kpc Keck
    prior. The blend's prediction, `≈ 49.6 μas`, was still in-band —
    the window was never mis-backed, only mis-attributed.) -/
theorem sgra_shadow_consistent_with_gr :
    sgra_shadow_diameter.consistentWith (Set.Icc (47 : ℝ) 56) := by
  apply Measurement.consistentWith_Icc
  · simp [sgra_shadow_diameter]; norm_num
  · simp [sgra_shadow_diameter]; norm_num

/-- Sgr A* angular gravitational radius `θ_g = GM/(c²D) = 5.125 μas` from
    the EHT-independent GRAVITY M/D prior (`M = 4.297×10⁶ M☉`,
    `D = 8.277 kpc`; GRAVITY S2 astrometry as quoted in EHT ApJL 930
    L12/L17, ± 0.009 stat). NOT inferred from the EHT ring. -/
def sgra_theta_g : ℚ := 5125 / 1000

/-- **Asserted → derived: the Kerr prediction `2√27·θ_g` lands in the GR
    window AND inside the measured ring's 1σ interval.** Until pass 28 the
    `[47, 56]` band was backed only by containment of the measured value
    (`sgra_shadow_consistent_with_gr`) — nothing derived it from the Kerr
    geometry. Here the a-priori prediction `2√27·θ_g ∈ [53.1975, 53.30]`
    (via the bracket `5.19 ≤ √27 < 5.20`; true point `53.2606 μas`) is
    proved to lie (i) in the GR window `[47, 56]` and (ii) inside the
    measured `51.8 ± 2.3` interval `[49.5, 54.1]` — upper margin `0.80`.

    **DERIVED vs CITED (honest scope):** DERIVED = the band memberships of
    `2√27·θ_g`. CITED = `θ_g` itself (GRAVITY S2-astrometry M/D prior,
    EHT-independent — non-circular); the `√27` null-geodesic origin
    (Bardeen 1973 / Synge 1966 — no Lorentzian-geometry layer in-repo);
    AND the ring↔shadow calibration: `sgra_shadow_diameter` transcribes the
    EHT **ring**-diameter figure, while `2√27·θ_g` predicts the **shadow**
    diameter (see the `eht_shadow_shared_literal_co_lock` scope note in
    `BlackHoleShadowTest.lean`); their ~10% model-dependent agreement is
    EHT Paper VI's calibration — cited, not derived. Conjunct (ii) silently
    relies on that calibration.

    **Spin caveat:** `2√27` is the Schwarzschild coefficient; Kerr spin +
    inclination lower the diameter coefficient by up to ~7.5% (extremal:
    ~49.2 μas) — absorbed by both band widths.

    **Flip test:** an EHT re-analysis to `51.8 ± 1.3` (`[50.5, 53.1]`)
    breaks conjunct (ii) at `53.1 < 53.1975`; a GRAVITY `θ_g ≥ 5.28` also
    breaks it. -/
theorem sgra_kerr_diameter_matches_derived :
    2 * Real.sqrt 27 * (sgra_theta_g : ℝ) ∈ Set.Icc (47 : ℝ) 56 ∧
      2 * Real.sqrt 27 * (sgra_theta_g : ℝ) ∈
        Set.Icc ((sgra_shadow_diameter.value : ℝ) - (sgra_shadow_diameter.uncertainty : ℝ))
                ((sgra_shadow_diameter.value : ℝ) + (sgra_shadow_diameter.uncertainty : ℝ)) := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  simp only [sgra_theta_g, sgra_shadow_diameter, Set.mem_Icc]
  push_cast
  refine ⟨⟨?_, ?_⟩, ?_, ?_⟩ <;> nlinarith [h1, h2]

/-- Both M87* and Sgr A* shadows fall within the combined GR prediction
    window [38, 56] μas, demonstrating GR consistency across mass scales.
    M87* is ~1500x more massive than Sgr A*, yet both shadows match
    the Kerr metric predictions. -/
theorem m87_sgra_independent :
    m87_shadow_diameter.consistentWith (Set.Icc (38 : ℝ) 56) ∧
    sgra_shadow_diameter.consistentWith (Set.Icc (38 : ℝ) 56) := by
  constructor
  · apply Measurement.consistentWith_Icc
    · simp [m87_shadow_diameter]; norm_num
    · simp [m87_shadow_diameter]; norm_num
  · apply Measurement.consistentWith_Icc
    · simp [sgra_shadow_diameter]; norm_num
    · simp [sgra_shadow_diameter]; norm_num

/-! ## Falsification -/

/-- Certain modified gravity theories (e.g., some boson star models) predict
    no shadow or a very small shadow theta in [0, 10] μas. The M87* measurement
    of 42 +- 3 μas (interval [39, 45]) is NOT consistent with [0, 10],
    since 39 > 10. This falsifies such theories.

    Proof: assume [39, 45] subset of [0, 10]. By Icc decomposition,
    42 + 3 <= 10, i.e., 45 <= 10. Contradiction. -/
theorem modified_gravity_no_shadow_violates :
    ¬ (m87_shadow_diameter.consistentWith (Set.Icc (0 : ℝ) 10)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff m87_shadow_diameter 0 10).mp hc
  simp [m87_shadow_diameter] at this
  linarith [this.2]

/-- Any theory T predicting M87* shadow diameter in [0, 10] μas is falsified
    by the EHT measurement. -/
theorem modified_gravity_no_shadow_falsified (T : Prop)
    (hT : T → m87_shadow_diameter.consistentWith (Set.Icc (0 : ℝ) 10)) : ¬ T :=
  Measurement.falsifies hT modified_gravity_no_shadow_violates

/-! ## TestablePrediction instance -/

/-- Phantom type for the M87* shadow test. -/
inductive M87ShadowTest : Type

/-- M87* shadow test: GR predicts theta in [38, 46] μas for the
    observed mass and distance of M87*. -/
noncomputable instance : TestablePrediction M87ShadowTest where
  theoreticalBound := Set.Icc 38 46
  measurement := m87_shadow_diameter

/-- The M87* shadow measurement is consistent with the GR prediction window. -/
theorem m87ShadowTest_consistent :
    TestablePrediction.isConsistent (alpha := M87ShadowTest) := by
  change m87_shadow_diameter.consistentWith (Set.Icc 38 46)
  apply Measurement.consistentWith_Icc
  · simp [m87_shadow_diameter]; norm_num
  · simp [m87_shadow_diameter]; norm_num

/-- Phantom type for the Sgr A* shadow test (s711 pass 27/28,
    missing-instance). GR Kerr prediction window per the sgra `@experiment`
    node; the sibling `EHTSgrA2022Test` (BlackHoleShadowTest.lean) pins the
    same 51.8 ± 2.3 literal to a wider [40, 60] band on its own node. -/
inductive SgrAShadowTest : Type

noncomputable instance : TestablePrediction SgrAShadowTest where
  theoreticalBound := Set.Icc 47 56
  measurement := sgra_shadow_diameter

theorem sgrAShadowTest_consistent :
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) := by
  change sgra_shadow_diameter.consistentWith (Set.Icc 47 56)
  exact sgra_shadow_consistent_with_gr

/-- Phantom type for the M87* mass estimate-bracket test (s711 pass 27/28,
    missing-instance). The bound [4, 10] (in 10⁹ M☉) is an ASSERTED
    independent-mass-estimate bracket, NOT Kerr-derived and NOT a theory
    prediction — cross-reference `m87_bh_mass_consistent_with_estimate_bracket`
    and the pass-25 honesty rename it records. -/
inductive M87MassTest : Type

noncomputable instance : TestablePrediction M87MassTest where
  theoreticalBound := Set.Icc 4 10
  measurement := m87_bh_mass

theorem m87MassTest_consistent_with_estimate_bracket :
    TestablePrediction.isConsistent (alpha := M87MassTest) := by
  change m87_bh_mass.consistentWith (Set.Icc 4 10)
  apply Measurement.consistentWith_Icc
  · simp [m87_bh_mass]; norm_num
  · simp [m87_bh_mass]; norm_num

/-! ## Type checks -/

#check m87_shadow_diameter
#check m87_bh_mass
#check sgra_shadow_diameter
#check m87_shadow_positive
#check m87_bh_mass_positive
#check m87_shadow_consistent_with_gr
#check m87_bh_mass_consistent_with_estimate_bracket
#check sgrAShadowTest_consistent
#check sgra_theta_g
#check @sgra_kerr_diameter_matches_derived
#check m87MassTest_consistent_with_estimate_bracket
#check sgra_shadow_consistent_with_gr
#check m87_sgra_independent
#check modified_gravity_no_shadow_violates
#check modified_gravity_no_shadow_falsified
#check M87ShadowTest
#check m87ShadowTest_consistent

/-! ## Long-chain reasoning: mass-scale-independent GR shadow validation -/

/-- **Long-chain reasoning theorem** linking both EHT shadow measurements
    AND the M87* mass into a single mass-scale-independent GR validation.

    ### The chain

    1. **M87* mass positivity** (`m87_bh_mass`): `M = 6.5 ± 0.7 × 10⁹ M_sun`.
       1σ lower edge `5.8 > 0` — the mass anchor for the EHT shadow
       prediction.

    2. **M87* shadow 1σ-band strict containment** (this theorem): the
       `42 ± 3 μas` 1σ band `[39, 45]` is strictly *inside* the
       combined GR window `(38, 56)` μas. Both edges have positive
       margin to the window boundaries.

    3. **Sgr A* shadow 1σ-band strict containment** (this theorem): the
       `51.8 ± 2.3 μas` 1σ band `[49.5, 54.1]` is also strictly
       *inside* the combined GR window `(38, 56)` μas.

    4. **Composition**: across a *1500×* mass-ratio (M87* ~6.5e9 vs
       Sgr A* ~4e6 M_sun), *both* EHT shadow measurements sit
       strictly inside the same universal GR prediction window with
       quantified margin from both edges. The angular-size coincidence
       is real *and* GR-compatible at 1σ on both sources.

    ### Why the long chain matters

    `m87_sgra_independent` already shows both shadows are
    `consistentWith [38, 56]` (Icc-containment). This theorem
    strengthens to a *strict 1σ-band containment* with explicit
    margins on both edges of both bands, plus the M87* mass
    positivity that grounds the entire prediction. The chain
    spans three measurements covering both EHT epochs and the
    underlying mass scale.

    Chain depth: 5 named steps. -/
theorem bh_shadow_long_chain_mass_independent_gr_validation :
    (0 : ℝ) < (m87_bh_mass.value : ℝ) -
      (m87_bh_mass.uncertainty : ℝ) ∧
    (38 : ℝ) < (m87_shadow_diameter.value : ℝ) -
      (m87_shadow_diameter.uncertainty : ℝ) ∧
    (m87_shadow_diameter.value : ℝ) +
      (m87_shadow_diameter.uncertainty : ℝ) < (56 : ℝ) ∧
    (38 : ℝ) < (sgra_shadow_diameter.value : ℝ) -
      (sgra_shadow_diameter.uncertainty : ℝ) ∧
    (sgra_shadow_diameter.value : ℝ) +
      (sgra_shadow_diameter.uncertainty : ℝ) < (56 : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · -- M87 mass lower edge = 5.8 > 0
    simp [m87_bh_mass]; norm_num
  · -- M87 shadow lower edge = 39 > 38
    simp [m87_shadow_diameter]; norm_num
  · -- M87 shadow upper edge = 45 < 56
    simp [m87_shadow_diameter]; norm_num
  · -- Sgr A shadow lower edge = 49.5 > 38
    simp [sgra_shadow_diameter]; norm_num
  · -- Sgr A shadow upper edge = 54.1 < 56
    simp [sgra_shadow_diameter]; norm_num

#check bh_shadow_long_chain_mass_independent_gr_validation

/-! ## Session 982: M87* Kerr shadow derivation and cross-scale Kerr ratio bridges -/

/-- **M87\* angular gravitational radius** `θ_g = GM/(c²D) = 3.8 μas` from EHT
    M87 Paper VI (ApJL 875, L6, 2019), matching the stellar-dynamics mass scale
    `M = 6.5 × 10⁹ M_⊙` at `D = 16.8 Mpc`. -/
def bh_val_m87_theta_g : ℚ := 38 / 10

/-- **Schwarzschild / zero-spin Kerr shadow angular diameter** `d_sh(θ_g) = 2√27 · θ_g`
    for an angular gravitational radius `θ_g = GM/(c²D)` (Synge 1966; Bardeen 1973). -/
noncomputable def bh_val_kerrShadowDiameter (theta_g : ℝ) : ℝ :=
  2 * Real.sqrt 27 * theta_g

/-- **M87\* derived Kerr shadow bridge (`bh_val_m87_kerr_diameter_matches_derived`):**
    Evaluating the analytic photon-ring shadow law `bh_val_kerrShadowDiameter` at
    `bh_val_m87_theta_g = 3.8 μas` places `2√27 · 3.8 ≈ 39.491 μas` simultaneously inside:
    1. the `M87ShadowTest` theoretical bound `[38, 46]` μas,
    2. the measured `m87_shadow_diameter.interval` (`[39, 45]` μas, `42 ± 3`),
    together with the `TestablePrediction.isConsistent` certificate for `M87ShadowTest`. -/
theorem bh_val_m87_kerr_diameter_matches_derived :
    bh_val_kerrShadowDiameter (bh_val_m87_theta_g : ℝ) ∈
      TestablePrediction.theoreticalBound (alpha := M87ShadowTest) ∧
    bh_val_kerrShadowDiameter (bh_val_m87_theta_g : ℝ) ∈
      m87_shadow_diameter.interval ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  refine ⟨?_, ?_, m87ShadowTest_consistent⟩
  · change 2 * Real.sqrt 27 * (bh_val_m87_theta_g : ℝ) ∈ Set.Icc (38 : ℝ) 46
    simp only [bh_val_m87_theta_g, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [h1, h2]
  · simp only [bh_val_kerrShadowDiameter, bh_val_m87_theta_g,
      Measurement.interval, m87_shadow_diameter, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [h1, h2]

/-- **Universal Kerr shadow-to-θ_g ratio and Sgr A\* / M87\* mass-scale bridge
    (`bh_val_combined_kerr_scaling_matches_derived`):**
    1. For every nonzero angular gravitational radius `θ_g`, the normalized shadow
       diameter `bh_val_kerrShadowDiameter θ_g / θ_g` equals the mass-independent
       general-relativistic constant `2√27`;
    2. `2√27` is bracketed in `[10.38, 10.40]` (`10.3923...`);
    3. Evaluating `bh_val_kerrShadowDiameter` at the GRAVITY S2-astrometry prior
       `sgra_theta_g = 5.125 μas` lands inside `sgra_shadow_diameter.interval`;
    4. Both `SgrAShadowTest` and `M87MassTest` satisfy `TestablePrediction.isConsistent`. -/
theorem bh_val_combined_kerr_scaling_matches_derived :
    (∀ theta_g : ℝ, theta_g ≠ 0 →
      bh_val_kerrShadowDiameter theta_g / theta_g = 2 * Real.sqrt 27) ∧
    2 * Real.sqrt 27 ∈ Set.Icc (1038 / 100 : ℝ) (1040 / 100) ∧
    bh_val_kerrShadowDiameter (sgra_theta_g : ℝ) ∈ sgra_shadow_diameter.interval ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) ∧
    TestablePrediction.isConsistent (alpha := M87MassTest) := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  refine ⟨?_, ?_, ?_, sgrAShadowTest_consistent,
    m87MassTest_consistent_with_estimate_bracket⟩
  · intro theta_g hne
    unfold bh_val_kerrShadowDiameter
    exact mul_div_cancel_right₀ (2 * Real.sqrt 27) hne
  · simp only [Set.mem_Icc]
    constructor <;> linarith [h1, h2]
  · simpa [bh_val_kerrShadowDiameter, Measurement.interval] using
      sgra_kerr_diameter_matches_derived.2

example : bh_val_kerrShadowDiameter (bh_val_m87_theta_g : ℝ) ∈ m87_shadow_diameter.interval :=
  bh_val_m87_kerr_diameter_matches_derived.2.1

example : bh_val_kerrShadowDiameter 1 = 2 * Real.sqrt 27 := by
  simp [bh_val_kerrShadowDiameter]

#check bh_val_m87_theta_g
#check bh_val_kerrShadowDiameter
#check bh_val_m87_kerr_diameter_matches_derived
#check bh_val_combined_kerr_scaling_matches_derived

/-! ## Session 985: Photon-sphere lensing geometry, inferred θ_g, and M87* mass-to-shadow scaling derived bridges -/

/-- **Schwarzschild photon-sphere angular radius** `r_ph(θ_g) = 3 · θ_g` in units of the
    angular gravitational radius `θ_g = GM/(c²D)`. -/
noncomputable def bh_w7_photonSphereRadius (theta_g : ℝ) : ℝ :=
  3 * theta_g

/-- **Gravitational-lensing apparent shadow angular radius**
    `r_sh(θ_g) = √3 · r_ph(θ_g) = 3√3 · θ_g = √27 · θ_g`. -/
noncomputable def bh_w7_shadowRadius (theta_g : ℝ) : ℝ :=
  Real.sqrt 3 * bh_w7_photonSphereRadius theta_g

/-- **Inferred angular gravitational radius** `θ_g(d_sh) = d_sh / (2√27)` from a measured
    shadow angular diameter `d_sh`. -/
noncomputable def bh_w7_inferredThetaG (d_sh : ℝ) : ℝ :=
  d_sh / (2 * Real.sqrt 27)

/-- **M87\* angular gravitational radius as a linear function of mass `M_9` (in `10⁹ M_⊙`)**
    at the EHT distance calibration (`3.8 μas` at `6.5 × 10⁹ M_⊙`). -/
noncomputable def bh_w7_m87ThetaGFromMass (M_9 : ℝ) : ℝ :=
  (38 / 65 : ℝ) * M_9

/-- **Photon-sphere lensing (`d_sh = 2√3 r_ph = 2√27 θ_g`) & inferred `θ_g` interval derived bridge
    (`bh_w7_photon_sphere_inferred_thetag_matches_derived`):**
    1. For every `theta_g : ℝ`, twice the lensed photon-sphere shadow radius equals the Kerr
       shadow diameter: `2 * bh_w7_shadowRadius theta_g = bh_val_kerrShadowDiameter theta_g`,
       and `bh_w7_inferredThetaG (bh_val_kerrShadowDiameter theta_g) = theta_g`;
    2. Across the 1σ M87\* shadow interval `d ∈ m87_shadow_diameter.interval` (`[39, 45] μas`),
       the inferred gravitational radius `bh_w7_inferredThetaG d` lies in `[3.7, 4.4] μas`,
       which encloses `bh_val_m87_theta_g = 3.8 μas`;
    3. Across the 1σ Sgr A\* shadow interval `d ∈ sgra_shadow_diameter.interval` (`[49.5, 54.1] μas`),
       the inferred gravitational radius `bh_w7_inferredThetaG d` lies in `[4.7, 5.3] μas`,
       which encloses the GRAVITY S2-astrometry prior `sgra_theta_g = 5.125 μas`;
    4. Both `M87ShadowTest` and `SgrAShadowTest` satisfy `TestablePrediction.isConsistent`, and
       `m87_shadow_diameter` refutes the `[0, 10] μas` no-shadow band. -/
theorem bh_w7_photon_sphere_inferred_thetag_matches_derived :
    (∀ theta_g : ℝ, 2 * bh_w7_shadowRadius theta_g = bh_val_kerrShadowDiameter theta_g) ∧
    (∀ theta_g : ℝ, bh_w7_inferredThetaG (bh_val_kerrShadowDiameter theta_g) = theta_g) ∧
    (∀ d ∈ m87_shadow_diameter.interval,
      bh_w7_inferredThetaG d ∈ Set.Icc (37 / 10 : ℝ) (44 / 10)) ∧
    (bh_val_m87_theta_g : ℝ) ∈ Set.Icc (37 / 10 : ℝ) (44 / 10) ∧
    (∀ d ∈ sgra_shadow_diameter.interval,
      bh_w7_inferredThetaG d ∈ Set.Icc (47 / 10 : ℝ) (53 / 10)) ∧
    (sgra_theta_g : ℝ) ∈ Set.Icc (47 / 10 : ℝ) (53 / 10) ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) ∧
    ¬ m87_shadow_diameter.consistentWith (Set.Icc (0 : ℝ) 10) := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hsqrt27 : Real.sqrt 27 = 3 * Real.sqrt 3 := by
    have h27 : (27 : ℝ) = 3 ^ 2 * 3 := by norm_num
    rw [h27, Real.sqrt_mul (by norm_num), Real.sqrt_sq (by norm_num)]
  have hpos : (0 : ℝ) < 2 * Real.sqrt 27 := by linarith [h1]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, m87ShadowTest_consistent, sgrAShadowTest_consistent,
    modified_gravity_no_shadow_violates⟩
  · intro theta_g
    unfold bh_w7_shadowRadius bh_w7_photonSphereRadius bh_val_kerrShadowDiameter
    rw [hsqrt27]
    ring
  · intro theta_g
    unfold bh_w7_inferredThetaG bh_val_kerrShadowDiameter
    exact mul_div_cancel_left₀ theta_g (ne_of_gt hpos)
  · intro d hd
    simp only [Measurement.interval, m87_shadow_diameter, bh_w7_inferredThetaG,
      Set.mem_Icc] at hd ⊢
    push_cast at hd
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hd.1, h2]
    · rw [div_le_iff₀ hpos]; linarith [hd.2, h1]
  · simp [bh_val_m87_theta_g]; norm_num
  · intro d hd
    simp only [Measurement.interval, sgra_shadow_diameter, bh_w7_inferredThetaG,
      Set.mem_Icc] at hd ⊢
    push_cast at hd
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hd.1, h2]
    · rw [div_le_iff₀ hpos]; linarith [hd.2, h1]
  · simp [sgra_theta_g]; norm_num

/-- **M87\* mass-to-shadow calibration & Sgr A\*/M87\* cross-scale ratio derived bridge
    (`bh_w7_mass_to_thetag_and_cross_scale_ratio_matches_derived`):**
    1. At the central EHT mass `m87_bh_mass.value = 6.5` (`10⁹ M_⊙`),
       `bh_w7_m87ThetaGFromMass (m87_bh_mass.value : ℝ) = (bh_val_m87_theta_g : ℝ)` (`3.8 μas`);
    2. Across the 1σ M87\* mass interval `M_9 ∈ m87_bh_mass.interval` (`[5.8, 7.2] × 10⁹ M_⊙`),
       the predicted Kerr shadow diameter `bh_val_kerrShadowDiameter (bh_w7_m87ThetaGFromMass M_9)`
       lies in `[35, 44] μas`;
    3. The ratio of derived Sgr A\* and M87\* Kerr shadow diameters equals the exact rational
       gravitational-radius ratio `205 / 152` (canceling `2√27`), which agrees with the measured
       shadow ratio `sgra_shadow_diameter.value / m87_shadow_diameter.value` within `12 / 100`;
    4. All three `TestablePrediction` instances (`M87ShadowTest`, `SgrAShadowTest`, `M87MassTest`)
       satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w7_mass_to_thetag_and_cross_scale_ratio_matches_derived :
    bh_w7_m87ThetaGFromMass (m87_bh_mass.value : ℝ) = (bh_val_m87_theta_g : ℝ) ∧
    (∀ M_9 ∈ m87_bh_mass.interval,
      bh_val_kerrShadowDiameter (bh_w7_m87ThetaGFromMass M_9) ∈ Set.Icc (35 : ℝ) 44) ∧
    bh_val_kerrShadowDiameter (sgra_theta_g : ℝ) /
      bh_val_kerrShadowDiameter (bh_val_m87_theta_g : ℝ) =
      (sgra_theta_g : ℝ) / (bh_val_m87_theta_g : ℝ) ∧
    |((sgra_shadow_diameter.value : ℝ) / (m87_shadow_diameter.value : ℝ)) -
      ((sgra_theta_g : ℝ) / (bh_val_m87_theta_g : ℝ))| ≤ 12 / 100 ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) ∧
    TestablePrediction.isConsistent (alpha := M87MassTest) := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hpos : (0 : ℝ) < 2 * Real.sqrt 27 := by linarith [h1]
  refine ⟨?_, ?_, ?_, ?_, m87ShadowTest_consistent, sgrAShadowTest_consistent,
    m87MassTest_consistent_with_estimate_bracket⟩
  · simp [bh_w7_m87ThetaGFromMass, m87_bh_mass, bh_val_m87_theta_g]
    norm_num
  · intro M_9 hM
    simp only [Measurement.interval, m87_bh_mass, bh_val_kerrShadowDiameter,
      bh_w7_m87ThetaGFromMass, Set.mem_Icc] at hM ⊢
    push_cast at hM
    constructor <;> nlinarith [h1, h2, hM.1, hM.2]
  · unfold bh_val_kerrShadowDiameter
    exact mul_div_mul_left (sgra_theta_g : ℝ) (bh_val_m87_theta_g : ℝ) (ne_of_gt hpos)
  · simp only [sgra_shadow_diameter, m87_shadow_diameter, sgra_theta_g, bh_val_m87_theta_g]
    push_cast
    rw [abs_le]
    constructor <;> norm_num

example : 2 * bh_w7_shadowRadius (bh_val_m87_theta_g : ℝ) =
    bh_val_kerrShadowDiameter (bh_val_m87_theta_g : ℝ) :=
  bh_w7_photon_sphere_inferred_thetag_matches_derived.1 (bh_val_m87_theta_g : ℝ)

example : bh_w7_m87ThetaGFromMass (m87_bh_mass.value : ℝ) = (bh_val_m87_theta_g : ℝ) :=
  bh_w7_mass_to_thetag_and_cross_scale_ratio_matches_derived.1

#check bh_w7_photonSphereRadius
#check bh_w7_shadowRadius
#check bh_w7_inferredThetaG
#check bh_w7_m87ThetaGFromMass
#check bh_w7_photon_sphere_inferred_thetag_matches_derived
#check bh_w7_mass_to_thetag_and_cross_scale_ratio_matches_derived

open Lean Elab Command in
local elab "assert_pure_kernel " id:ident : command => do
  let n ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id
  let axioms ← collectAxioms n
  let std : Array Name := #[``propext, ``Classical.choice, ``Quot.sound]
  let nonStd := axioms.filter fun a => !std.contains a
  if !nonStd.isEmpty then
    throwError "'{n}' depends on non-standard or project axioms: {nonStd.toList}"

/-! ## Session 990: M87* shadow-to-mass inversion and photon-sphere √3 lensing / Sgr A*–M87* separation derived bridges -/

/-- **Kerr-inferred M87\* black-hole mass** (in `10⁹ M_⊙`) from a shadow diameter `d_sh` (in `μas`)
    at the EHT distance calibration (`6.5 × 10⁹ M_⊙` at `θ_g = 3.8 μas`). -/
noncomputable def bh_w12_m87InferredMassFromShadow_1e9Msun (d_sh : ℝ) : ℝ :=
  (65 / 38 : ℝ) * bh_w7_inferredThetaG d_sh

/-- **M87\* shadow-to-mass inversion & 1σ mass-interval agreement derived bridge
    (`bh_w12_m87_mass_inversion_and_interval_enclosure_matches_derived`):**
    1. For every `M_9 : ℝ`, `bh_w12_m87InferredMassFromShadow_1e9Msun` is the exact left inverse of
       the composed map `bh_val_kerrShadowDiameter ∘ bh_w7_m87ThetaGFromMass`;
    2. Across the 1σ M87\* shadow interval `d ∈ m87_shadow_diameter.interval` (`[39, 45] μas`),
       `bh_w12_m87InferredMassFromShadow_1e9Msun d` lies in `[6.4, 7.5] × 10⁹ M_⊙`, inside
       `TestablePrediction.theoreticalBound (alpha := M87MassTest)` (`[4, 10]`);
    3. At the central EHT shadow diameter `m87_shadow_diameter.value = 42 μas`, the inferred mass
       lies inside `m87_bh_mass.interval` (`6.5 ± 0.7 = [5.8, 7.2] × 10⁹ M_⊙`);
    4. Both `M87ShadowTest` and `M87MassTest` satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w12_m87_mass_inversion_and_interval_enclosure_matches_derived :
    (∀ M_9 : ℝ,
      bh_w12_m87InferredMassFromShadow_1e9Msun
        (bh_val_kerrShadowDiameter (bh_w7_m87ThetaGFromMass M_9)) = M_9) ∧
    (∀ d ∈ m87_shadow_diameter.interval,
      bh_w12_m87InferredMassFromShadow_1e9Msun d ∈ Set.Icc (64 / 10 : ℝ) (75 / 10)) ∧
    Set.Icc (64 / 10 : ℝ) (75 / 10) ⊆
      TestablePrediction.theoreticalBound (alpha := M87MassTest) ∧
    bh_w12_m87InferredMassFromShadow_1e9Msun (m87_shadow_diameter.value : ℝ) ∈
      m87_bh_mass.interval ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := M87MassTest) := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hpos : (0 : ℝ) < 2 * Real.sqrt 27 := by linarith [h1]
  refine ⟨?_, ?_, ?_, ?_, m87ShadowTest_consistent,
    m87MassTest_consistent_with_estimate_bracket⟩
  · intro M_9
    unfold bh_w12_m87InferredMassFromShadow_1e9Msun bh_w7_inferredThetaG
      bh_val_kerrShadowDiameter bh_w7_m87ThetaGFromMass
    rw [mul_div_cancel_left₀ ((38 / 65 : ℝ) * M_9) (ne_of_gt hpos)]
    ring
  · intro d hd
    simp only [Measurement.interval, m87_shadow_diameter,
      bh_w12_m87InferredMassFromShadow_1e9Msun, bh_w7_inferredThetaG, Set.mem_Icc] at hd ⊢
    push_cast at hd
    rw [mul_div_assoc']
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hd.1, h2]
    · rw [div_le_iff₀ hpos]; linarith [hd.2, h1]
  · intro x hx
    change x ∈ Set.Icc (4 : ℝ) 10
    rw [Set.mem_Icc] at hx ⊢
    exact ⟨by linarith [hx.1], by linarith [hx.2]⟩
  · simp only [Measurement.interval, m87_bh_mass, m87_shadow_diameter,
      bh_w12_m87InferredMassFromShadow_1e9Msun, bh_w7_inferredThetaG, Set.mem_Icc]
    push_cast
    rw [mul_div_assoc']
    constructor
    · rw [le_div_iff₀ hpos]; linarith [h2]
    · rw [div_le_iff₀ hpos]; linarith [h1]

/-- **Photon-sphere `√3` gravitational lensing factor & Sgr A\*–M87\* 1σ disjointness derived bridge
    (`bh_w12_photon_sphere_lensing_factor_and_sgra_m87_separation_matches_derived`):**
    1. For every `theta_g ≠ 0`, the ratio of lensed shadow radius to unlensed photon-sphere radius
       satisfies `bh_w7_shadowRadius theta_g / bh_w7_photonSphereRadius theta_g = Real.sqrt 3`,
       with square equal to `3`;
    2. Without the `√3` gravitational-lensing amplification, the unlensed photon-sphere diameters
       `2 * bh_w7_photonSphereRadius (bh_val_m87_theta_g : ℝ) = 22.8 μas` and
       `2 * bh_w7_photonSphereRadius (sgra_theta_g : ℝ) = 30.75 μas` both fall outside
       `m87_shadow_diameter.interval` and `sgra_shadow_diameter.interval`;
    3. `m87_shadow_diameter` and `sgra_shadow_diameter` are 1σ-disjoint (`Measurement.disjointFrom`),
       with `d_sgra - d_m87 ∈ [4.5, 15.1] μas` across their 1σ intervals;
    4. Both `M87ShadowTest` and `SgrAShadowTest` satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w12_photon_sphere_lensing_factor_and_sgra_m87_separation_matches_derived :
    (∀ theta_g : ℝ, theta_g ≠ 0 →
      bh_w7_shadowRadius theta_g / bh_w7_photonSphereRadius theta_g = Real.sqrt 3) ∧
    Real.sqrt 3 ^ 2 = 3 ∧
    2 * bh_w7_photonSphereRadius (bh_val_m87_theta_g : ℝ) ∉ m87_shadow_diameter.interval ∧
    2 * bh_w7_photonSphereRadius (sgra_theta_g : ℝ) ∉ sgra_shadow_diameter.interval ∧
    m87_shadow_diameter.disjointFrom sgra_shadow_diameter ∧
    (∀ d_m87 ∈ m87_shadow_diameter.interval, ∀ d_sgra ∈ sgra_shadow_diameter.interval,
      d_sgra - d_m87 ∈ Set.Icc (45 / 10 : ℝ) (151 / 10)) ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) := by
  refine ⟨?_, Real.sq_sqrt (by norm_num), ?_, ?_, ?_, ?_,
    m87ShadowTest_consistent, sgrAShadowTest_consistent⟩
  · intro theta_g hne
    unfold bh_w7_shadowRadius bh_w7_photonSphereRadius
    have h3 : (3 * theta_g) ≠ 0 := mul_ne_zero (by norm_num) hne
    exact mul_div_cancel_right₀ (Real.sqrt 3) h3
  · unfold bh_w7_photonSphereRadius
    simp only [bh_val_m87_theta_g, Measurement.interval, m87_shadow_diameter, Set.mem_Icc]
    rintro ⟨hlo, _⟩; norm_num at hlo
  · unfold bh_w7_photonSphereRadius
    simp only [sgra_theta_g, Measurement.interval, sgra_shadow_diameter, Set.mem_Icc]
    rintro ⟨hlo, _⟩; norm_num at hlo
  · exact Measurement.disjointFrom_of_upper_lt_lower m87_shadow_diameter sgra_shadow_diameter
      (by simp [m87_shadow_diameter, sgra_shadow_diameter]; norm_num)
  · intro d_m87 hm d_sgra hs
    simp only [Measurement.interval, m87_shadow_diameter, sgra_shadow_diameter,
      Set.mem_Icc] at hm hs ⊢
    push_cast at hm hs
    constructor <;> linarith [hm.1, hm.2, hs.1, hs.2]

example : bh_w12_m87InferredMassFromShadow_1e9Msun
    (bh_val_kerrShadowDiameter (bh_w7_m87ThetaGFromMass 6.5)) = 6.5 :=
  bh_w12_m87_mass_inversion_and_interval_enclosure_matches_derived.1 6.5

example : m87_shadow_diameter.disjointFrom sgra_shadow_diameter :=
  bh_w12_photon_sphere_lensing_factor_and_sgra_m87_separation_matches_derived.2.2.2.2.1

#check bh_w12_m87InferredMassFromShadow_1e9Msun
#check bh_w12_m87_mass_inversion_and_interval_enclosure_matches_derived
#check bh_w12_photon_sphere_lensing_factor_and_sgra_m87_separation_matches_derived

/-! ## Session 994: Event-horizon vs. photon-sphere angular hierarchy, Sgr A* θ_g inversion, and shadow solid-angle scaling derived bridges -/

/-- **Unlensed Schwarzschild event-horizon angular radius**
    `r_H(θ_g) = 2 GM / (c² D) = 2 θ_g` (in `μas`). -/
noncomputable def bh_w16_schwarzschildHorizonRadius (theta_g : ℝ) : ℝ :=
  2 * theta_g

/-- **Normalized Kerr/Schwarzschild shadow solid-angle area factor**
    `A_sh(θ_g) / π = r_sh(θ_g)² = 27 θ_g²` (in `μas²`). -/
noncomputable def bh_w16_shadowSolidAngleCoeff (theta_g : ℝ) : ℝ :=
  27 * theta_g ^ 2

/-- **Schwarzschild event-horizon / photon-sphere angular hierarchy & Sgr A\* `θ_g` inversion derived bridge
    (`bh_w16_horizon_photon_sphere_hierarchy_and_sgra_inversion_matches_derived`):**
    1. For every `theta_g : ℝ`, the unlensed photon-sphere radius is `3/2` times the event-horizon
       radius (`bh_w7_photonSphereRadius theta_g = (3 / 2) * bh_w16_schwarzschildHorizonRadius theta_g`),
       and `bh_w7_inferredThetaG (bh_val_kerrShadowDiameter theta_g) = theta_g`;
    2. At the central Sgr A\* EHT shadow diameter `51.8 μas`, the inferred gravitational radius
       `bh_w7_inferredThetaG (sgra_shadow_diameter.value : ℝ)` lies in `[4.98, 5.00] μas`, within
       `0.15 μas` of the stellar-orbit prior `sgra_theta_g = 5.125 μas`;
    3. Across the 1σ Sgr A\* shadow interval `d ∈ sgra_shadow_diameter.interval` (`[49.5, 54.1] μas`),
       `bh_w7_inferredThetaG d` lies in `[4.76, 5.21] μas`;
    4. Both `M87ShadowTest` and `SgrAShadowTest` satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w16_horizon_photon_sphere_hierarchy_and_sgra_inversion_matches_derived :
    (∀ theta_g : ℝ,
      bh_w7_photonSphereRadius theta_g =
        (3 / 2 : ℝ) * bh_w16_schwarzschildHorizonRadius theta_g) ∧
    (∀ theta_g : ℝ, bh_w7_inferredThetaG (bh_val_kerrShadowDiameter theta_g) = theta_g) ∧
    bh_w7_inferredThetaG (sgra_shadow_diameter.value : ℝ) ∈
      Set.Icc (498 / 100 : ℝ) (500 / 100) ∧
    |bh_w7_inferredThetaG (sgra_shadow_diameter.value : ℝ) - (sgra_theta_g : ℝ)| ≤ 15 / 100 ∧
    (∀ d ∈ sgra_shadow_diameter.interval,
      bh_w7_inferredThetaG d ∈ Set.Icc (476 / 100 : ℝ) (521 / 100)) ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) := by
  have h1 : (5196 / 1000 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 5197 / 1000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hpos : (0 : ℝ) < 2 * Real.sqrt 27 := by linarith [h1]
  have hsgra_inv : bh_w7_inferredThetaG (sgra_shadow_diameter.value : ℝ) ∈
      Set.Icc (498 / 100 : ℝ) (500 / 100) := by
    unfold bh_w7_inferredThetaG
    simp only [sgra_shadow_diameter, Set.mem_Icc]
    push_cast
    constructor
    · rw [le_div_iff₀ hpos]; linarith [h2]
    · rw [div_le_iff₀ hpos]; linarith [h1]
  refine ⟨?_, ?_, hsgra_inv, ?_, ?_, m87ShadowTest_consistent, sgrAShadowTest_consistent⟩
  · intro theta_g
    unfold bh_w7_photonSphereRadius bh_w16_schwarzschildHorizonRadius
    ring
  · intro theta_g
    unfold bh_w7_inferredThetaG bh_val_kerrShadowDiameter
    exact mul_div_cancel_left₀ theta_g (ne_of_gt hpos)
  · rw [Set.mem_Icc] at hsgra_inv
    simp only [sgra_theta_g]
    push_cast
    rw [abs_le]
    constructor <;> linarith [hsgra_inv.1, hsgra_inv.2]
  · intro d hd
    simp only [Measurement.interval, sgra_shadow_diameter, bh_w7_inferredThetaG,
      Set.mem_Icc] at hd ⊢
    push_cast at hd
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hd.1, h2]
    · rw [div_le_iff₀ hpos]; linarith [hd.2, h1]

/-- **Kerr shadow solid-angle area scaling (`27 θ_g²`) & M87\* mass-to-radius enclosure derived bridge
    (`bh_w16_shadow_solid_angle_scaling_and_mass_ratio_matches_derived`):**
    1. For every `theta_g : ℝ`, `(bh_w7_shadowRadius theta_g) ^ 2 = bh_w16_shadowSolidAngleCoeff theta_g`
       and `(bh_val_kerrShadowDiameter theta_g) ^ 2 = 4 * bh_w16_shadowSolidAngleCoeff theta_g`;
    2. At M87\* (`θ_g = 3.8 μas`) and Sgr A\* (`θ_g = 5.125 μas`),
       `bh_w16_shadowSolidAngleCoeff (bh_val_m87_theta_g : ℝ) = 9747 / 25` and
       `bh_w16_shadowSolidAngleCoeff (sgra_theta_g : ℝ) = 45387 / 64`, with solid-angle ratio
       `bh_w16_shadowSolidAngleCoeff (sgra_theta_g : ℝ) / bh_w16_shadowSolidAngleCoeff (bh_val_m87_theta_g : ℝ) = (205 / 152) ^ 2 ∈ [1.81, 1.83]`;
    3. Across the 1σ M87\* mass interval `m ∈ m87_bh_mass.interval` (`[5.8, 7.2] × 10⁹ M_⊙`),
       the shadow radius `bh_w7_shadowRadius (bh_w7_m87ThetaGFromMass m)` lies in `[17, 22] μas`;
    4. Both `M87MassTest` and `M87ShadowTest` satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w16_shadow_solid_angle_scaling_and_mass_ratio_matches_derived :
    (∀ theta_g : ℝ,
      (bh_w7_shadowRadius theta_g) ^ 2 = bh_w16_shadowSolidAngleCoeff theta_g ∧
      (bh_val_kerrShadowDiameter theta_g) ^ 2 = 4 * bh_w16_shadowSolidAngleCoeff theta_g) ∧
    bh_w16_shadowSolidAngleCoeff (bh_val_m87_theta_g : ℝ) = 9747 / 25 ∧
    bh_w16_shadowSolidAngleCoeff (sgra_theta_g : ℝ) = 45387 / 64 ∧
    bh_w16_shadowSolidAngleCoeff (sgra_theta_g : ℝ) /
      bh_w16_shadowSolidAngleCoeff (bh_val_m87_theta_g : ℝ) ∈
      Set.Icc (181 / 100 : ℝ) (183 / 100) ∧
    (∀ m ∈ m87_bh_mass.interval,
      bh_w7_shadowRadius (bh_w7_m87ThetaGFromMass m) ∈ Set.Icc (17 : ℝ) 22) ∧
    TestablePrediction.isConsistent (alpha := M87MassTest) ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) := by
  have hsq3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hsq27 : Real.sqrt 27 ^ 2 = 27 := Real.sq_sqrt (by norm_num)
  have hs3_lo : (1732 / 1000 : ℝ) ≤ Real.sqrt 3 := Real.le_sqrt_of_sq_le (by norm_num)
  have hs3_hi : Real.sqrt 3 < 1733 / 1000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  refine ⟨?_, ?_, ?_, ?_, ?_, m87MassTest_consistent_with_estimate_bracket, m87ShadowTest_consistent⟩
  · intro theta_g
    unfold bh_w7_shadowRadius bh_w7_photonSphereRadius bh_val_kerrShadowDiameter bh_w16_shadowSolidAngleCoeff
    constructor
    · calc
        (Real.sqrt 3 * (3 * theta_g)) ^ 2 = 9 * Real.sqrt 3 ^ 2 * theta_g ^ 2 := by ring
        _ = 27 * theta_g ^ 2 := by rw [hsq3]; ring
    · calc
        (2 * Real.sqrt 27 * theta_g) ^ 2 = 4 * Real.sqrt 27 ^ 2 * theta_g ^ 2 := by ring
        _ = 4 * (27 * theta_g ^ 2) := by rw [hsq27]; ring
  · unfold bh_w16_shadowSolidAngleCoeff
    simp [bh_val_m87_theta_g]; norm_num
  · unfold bh_w16_shadowSolidAngleCoeff
    simp [sgra_theta_g]; norm_num
  · unfold bh_w16_shadowSolidAngleCoeff
    simp only [sgra_theta_g, bh_val_m87_theta_g, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · intro m hm
    simp only [Measurement.interval, m87_bh_mass, bh_w7_shadowRadius,
      bh_w7_photonSphereRadius, bh_w7_m87ThetaGFromMass, Set.mem_Icc] at hm ⊢
    push_cast at hm
    constructor <;> nlinarith [hs3_lo, hs3_hi, hm.1, hm.2]

/-! ## Session 998: Schwarzschild ISCO angular hierarchy (`r_ISCO = 6 θ_g`) and lensing solid-angle excess (`23 θ_g²`) / M87* `θ_g` residual derived bridges -/

/-- **Schwarzschild innermost stable circular orbit (ISCO) angular radius**
    `r_ISCO(θ_g) = 6 GM / (c² D) = 6 θ_g` (in `μas`). -/
noncomputable def bh_w20_schwarzschildIscoRadius (theta_g : ℝ) : ℝ :=
  6 * theta_g

/-- **Lensed-minus-unlensed horizon solid-angle excess coefficient**
    `(A_sh - A_H) / π = r_sh(θ_g)² - r_H(θ_g)² = (27 - 4) θ_g² = 23 θ_g²` (in `μas²`). -/
noncomputable def bh_w20_lensingSolidAngleExcessCoeff (theta_g : ℝ) : ℝ :=
  bh_w16_shadowSolidAngleCoeff theta_g - (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2

/-- **Schwarzschild ISCO angular radius (`r_ISCO = 3 r_H = 2 r_ph`) & `d_sh = √3 r_ISCO` hierarchy derived bridge
    (`bh_w20_isco_angular_radius_and_m87_sgra_hierarchy_matches_derived`):**
    1. For every `theta_g : ℝ`, `bh_w20_schwarzschildIscoRadius theta_g = 3 * bh_w16_schwarzschildHorizonRadius theta_g`,
       `bh_w20_schwarzschildIscoRadius theta_g = 2 * bh_w7_photonSphereRadius theta_g`, and
       `bh_val_kerrShadowDiameter theta_g = Real.sqrt 3 * bh_w20_schwarzschildIscoRadius theta_g`;
    2. At M87\* (`θ_g = 3.8 μas`) and Sgr A\* (`θ_g = 5.125 μas`), the ISCO angular radii are
       `bh_w20_schwarzschildIscoRadius 3.8 = 114 / 5` (`22.8 μas`) and
       `bh_w20_schwarzschildIscoRadius 5.125 = 123 / 4` (`30.75 μas`), both strictly smaller than
       the lensed shadow diameters `bh_val_kerrShadowDiameter`;
    3. Both `M87ShadowTest` and `SgrAShadowTest` satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w20_isco_angular_radius_and_m87_sgra_hierarchy_matches_derived :
    (∀ theta_g : ℝ,
      bh_w20_schwarzschildIscoRadius theta_g =
        3 * bh_w16_schwarzschildHorizonRadius theta_g ∧
      bh_w20_schwarzschildIscoRadius theta_g =
        2 * bh_w7_photonSphereRadius theta_g ∧
      bh_val_kerrShadowDiameter theta_g =
        Real.sqrt 3 * bh_w20_schwarzschildIscoRadius theta_g) ∧
    bh_w20_schwarzschildIscoRadius (bh_val_m87_theta_g : ℝ) = 114 / 5 ∧
    bh_w20_schwarzschildIscoRadius (sgra_theta_g : ℝ) = 123 / 4 ∧
    bh_w20_schwarzschildIscoRadius (bh_val_m87_theta_g : ℝ) <
      bh_val_kerrShadowDiameter (bh_val_m87_theta_g : ℝ) ∧
    bh_w20_schwarzschildIscoRadius (sgra_theta_g : ℝ) <
      bh_val_kerrShadowDiameter (sgra_theta_g : ℝ) ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) := by
  have hsqrt27 : Real.sqrt 27 = 3 * Real.sqrt 3 := by
    have h27 : (27 : ℝ) = 3 ^ 2 * 3 := by norm_num
    rw [h27, Real.sqrt_mul (by norm_num), Real.sqrt_sq (by norm_num)]
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  refine ⟨?_, ?_, ?_, ?_, ?_, m87ShadowTest_consistent, sgrAShadowTest_consistent⟩
  · intro theta_g
    unfold bh_w20_schwarzschildIscoRadius bh_w16_schwarzschildHorizonRadius
      bh_w7_photonSphereRadius bh_val_kerrShadowDiameter
    refine ⟨by ring, by ring, ?_⟩
    rw [hsqrt27]
    ring
  · unfold bh_w20_schwarzschildIscoRadius; simp [bh_val_m87_theta_g]; norm_num
  · unfold bh_w20_schwarzschildIscoRadius; simp [sgra_theta_g]; norm_num
  · unfold bh_w20_schwarzschildIscoRadius bh_val_kerrShadowDiameter
    simp only [bh_val_m87_theta_g]; push_cast; linarith [h1]
  · unfold bh_w20_schwarzschildIscoRadius bh_val_kerrShadowDiameter
    simp only [sgra_theta_g]; push_cast; linarith [h1]

/-- **Gravitational-lensing solid-angle excess (`23 θ_g²`) & M87\* central `θ_g` inversion residual derived bridge
    (`bh_w20_shadow_solid_angle_difference_and_m87_central_thetag_residual_matches_derived`):**
    1. For every `theta_g : ℝ`, `bh_w20_lensingSolidAngleExcessCoeff theta_g = 23 * theta_g ^ 2`
       and `bh_w16_shadowSolidAngleCoeff theta_g = (27 / 4) * (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2`;
    2. At M87\* (`θ_g = 3.8 μas`) and Sgr A\* (`θ_g = 5.125 μas`), the lensing solid-angle excess
       coefficients are `8303 / 25` (`332.12 μas²`) and `38663 / 64` (`604.109375 μas²`);
    3. At the central M87\* shadow diameter `42 μas`, the inferred gravitational radius
       `bh_w7_inferredThetaG (m87_shadow_diameter.value : ℝ)` lies in `[4.04, 4.05] μas`, within
       `0.25 μas` of `bh_val_m87_theta_g = 3.8 μas`;
    4. All three `TestablePrediction` instances (`M87ShadowTest`, `SgrAShadowTest`, `M87MassTest`)
       satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w20_shadow_solid_angle_difference_and_m87_central_thetag_residual_matches_derived :
    (∀ theta_g : ℝ,
      bh_w20_lensingSolidAngleExcessCoeff theta_g = 23 * theta_g ^ 2 ∧
      bh_w16_shadowSolidAngleCoeff theta_g =
        (27 / 4 : ℝ) * (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2) ∧
    bh_w20_lensingSolidAngleExcessCoeff (bh_val_m87_theta_g : ℝ) = 8303 / 25 ∧
    bh_w20_lensingSolidAngleExcessCoeff (sgra_theta_g : ℝ) = 38663 / 64 ∧
    bh_w7_inferredThetaG (m87_shadow_diameter.value : ℝ) ∈
      Set.Icc (404 / 100 : ℝ) (405 / 100) ∧
    |bh_w7_inferredThetaG (m87_shadow_diameter.value : ℝ) - (bh_val_m87_theta_g : ℝ)| ≤ 25 / 100 ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) ∧
    TestablePrediction.isConsistent (alpha := M87MassTest) := by
  have h1 : (5196 / 1000 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 5197 / 1000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hpos : (0 : ℝ) < 2 * Real.sqrt 27 := by linarith [h1]
  have hm87_inv : bh_w7_inferredThetaG (m87_shadow_diameter.value : ℝ) ∈
      Set.Icc (404 / 100 : ℝ) (405 / 100) := by
    unfold bh_w7_inferredThetaG
    simp only [m87_shadow_diameter, Set.mem_Icc]
    push_cast
    constructor
    · rw [le_div_iff₀ hpos]; linarith [h2]
    · rw [div_le_iff₀ hpos]; linarith [h1]
  refine ⟨?_, ?_, ?_, hm87_inv, ?_,
    m87ShadowTest_consistent, sgrAShadowTest_consistent,
    m87MassTest_consistent_with_estimate_bracket⟩
  · intro theta_g
    unfold bh_w20_lensingSolidAngleExcessCoeff bh_w16_shadowSolidAngleCoeff
      bh_w16_schwarzschildHorizonRadius
    exact ⟨by ring, by ring⟩
  · unfold bh_w20_lensingSolidAngleExcessCoeff bh_w16_shadowSolidAngleCoeff
      bh_w16_schwarzschildHorizonRadius
    simp [bh_val_m87_theta_g]; norm_num
  · unfold bh_w20_lensingSolidAngleExcessCoeff bh_w16_shadowSolidAngleCoeff
      bh_w16_schwarzschildHorizonRadius
    simp [sgra_theta_g]; norm_num
  · rw [Set.mem_Icc] at hm87_inv
    simp only [bh_val_m87_theta_g]
    push_cast
    rw [abs_le]
    constructor <;> linarith [hm87_inv.1, hm87_inv.2]

/-! ## Session 1002: ISCO-to-shadow solid-angle ratio (`4/3`), ISCO–photon-sphere angular gap (`3 θ_g`), lensing solid-angle fraction (`23/27`), and Sgr A*/M87* solid-angle ratio (`42025/23104`) derived bridges -/

/-- **Schwarzschild ISCO solid-angle scale**
    `r_ISCO(θ_g)² = 36 θ_g²` (in `μas²`). -/
noncomputable def bh_w24_iscoSolidAngleCoeff (theta_g : ℝ) : ℝ :=
  (bh_w20_schwarzschildIscoRadius theta_g) ^ 2

/-- **Fraction of the shadow solid angle generated by strong-field gravitational lensing**
    `(r_sh² - r_+²) / r_sh² = 23 / 27`. -/
noncomputable def bh_w24_lensingExcessFraction (theta_g : ℝ) : ℝ :=
  bh_w20_lensingSolidAngleExcessCoeff theta_g / bh_w16_shadowSolidAngleCoeff theta_g

/-- **ISCO-to-shadow solid-angle ratio (`3 r_ISCO² = 4 r_sh²`), ISCO–photon-sphere gap (`3 θ_g`), and M87\*/Sgr A\* ISCO solid angles derived bridge
    (`bh_w24_isco_to_shadow_area_ratio_and_photon_sphere_gap_matches_derived`):**
    1. For every `theta_g : ℝ`, `bh_w24_iscoSolidAngleCoeff theta_g = 36 * theta_g ^ 2`,
       `3 * bh_w24_iscoSolidAngleCoeff theta_g = 4 * bh_w16_shadowSolidAngleCoeff theta_g`, and
       `bh_w20_schwarzschildIscoRadius theta_g - bh_w7_photonSphereRadius theta_g = 3 * theta_g`;
    2. At M87\* (`θ_g = 3.8 μas`) and Sgr A\* (`θ_g = 5.125 μas`),
       `bh_w24_iscoSolidAngleCoeff` equals `12996 / 25` (`519.84 μas²`) and `15129 / 16` (`945.5625 μas²`);
    3. Both `M87ShadowTest` and `SgrAShadowTest` satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w24_isco_to_shadow_area_ratio_and_photon_sphere_gap_matches_derived :
    (∀ theta_g : ℝ,
      bh_w24_iscoSolidAngleCoeff theta_g = 36 * theta_g ^ 2 ∧
      3 * bh_w24_iscoSolidAngleCoeff theta_g = 4 * bh_w16_shadowSolidAngleCoeff theta_g ∧
      bh_w20_schwarzschildIscoRadius theta_g - bh_w7_photonSphereRadius theta_g = 3 * theta_g) ∧
    bh_w24_iscoSolidAngleCoeff (bh_val_m87_theta_g : ℝ) = 12996 / 25 ∧
    bh_w24_iscoSolidAngleCoeff (sgra_theta_g : ℝ) = 15129 / 16 ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) := by
  refine ⟨?_, ?_, ?_, m87ShadowTest_consistent, sgrAShadowTest_consistent⟩
  · intro theta_g
    unfold bh_w24_iscoSolidAngleCoeff bh_w20_schwarzschildIscoRadius
      bh_w16_shadowSolidAngleCoeff bh_w7_photonSphereRadius
    exact ⟨by ring, by ring, by ring⟩
  · unfold bh_w24_iscoSolidAngleCoeff bh_w20_schwarzschildIscoRadius
    simp [bh_val_m87_theta_g]; norm_num
  · unfold bh_w24_iscoSolidAngleCoeff bh_w20_schwarzschildIscoRadius
    simp [sgra_theta_g]; norm_num

/-- **Strong-field lensing solid-angle fraction (`23/27`), Sgr A\*/M87\* solid-angle ratio (`42025/23104`), and M87\* mass-to-`θ_g` slope (`65/38`) derived bridge
    (`bh_w24_cross_source_solid_angle_ratio_and_m87_mass_per_uas_matches_derived`):**
    1. For every `theta_g ≠ 0`, `bh_w24_lensingExcessFraction theta_g = 23 / 27` and
       `bh_w24_lensingExcessFraction theta_g + (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2 / bh_w16_shadowSolidAngleCoeff theta_g = 1`;
    2. The Sgr A\*-to-M87\* shadow solid-angle ratio is `42025 / 23104 ∈ [1.81, 1.82]`,
       and the M87\* mass-to-angular-scale ratio is `(m87_bh_mass.value : ℝ) / bh_val_m87_theta_g = 65 / 38`;
    3. `M87MassTest` satisfies `TestablePrediction.isConsistent`. -/
theorem bh_w24_cross_source_solid_angle_ratio_and_m87_mass_per_uas_matches_derived :
    (∀ theta_g : ℝ, theta_g ≠ 0 →
      bh_w24_lensingExcessFraction theta_g = 23 / 27 ∧
      bh_w24_lensingExcessFraction theta_g +
        (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2 /
          bh_w16_shadowSolidAngleCoeff theta_g = 1) ∧
    bh_w16_shadowSolidAngleCoeff (sgra_theta_g : ℝ) /
      bh_w16_shadowSolidAngleCoeff (bh_val_m87_theta_g : ℝ) = 42025 / 23104 ∧
    bh_w16_shadowSolidAngleCoeff (sgra_theta_g : ℝ) /
      bh_w16_shadowSolidAngleCoeff (bh_val_m87_theta_g : ℝ) ∈
      Set.Icc (181 / 100 : ℝ) (182 / 100) ∧
    (m87_bh_mass.value : ℝ) / (bh_val_m87_theta_g : ℝ) = 65 / 38 ∧
    TestablePrediction.isConsistent (alpha := M87MassTest) := by
  have hrat : bh_w16_shadowSolidAngleCoeff (sgra_theta_g : ℝ) /
      bh_w16_shadowSolidAngleCoeff (bh_val_m87_theta_g : ℝ) = 42025 / 23104 := by
    unfold bh_w16_shadowSolidAngleCoeff
    simp [sgra_theta_g, bh_val_m87_theta_g]; norm_num
  refine ⟨?_, hrat, ?_, ?_, m87MassTest_consistent_with_estimate_bracket⟩
  · intro theta_g hne
    have hsq : theta_g ^ 2 ≠ 0 := pow_ne_zero 2 hne
    unfold bh_w24_lensingExcessFraction bh_w20_lensingSolidAngleExcessCoeff
      bh_w16_shadowSolidAngleCoeff bh_w16_schwarzschildHorizonRadius
    refine ⟨by field_simp [hsq]; try ring, by field_simp [hsq]; ring⟩
  · rw [hrat, Set.mem_Icc]; constructor <;> norm_num
  · simp [m87_bh_mass, bh_val_m87_theta_g]; norm_num

example : bh_w7_inferredThetaG (bh_val_kerrShadowDiameter 5.125) = 5.125 :=
  bh_w16_horizon_photon_sphere_hierarchy_and_sgra_inversion_matches_derived.2.1 5.125

example : bh_w16_shadowSolidAngleCoeff (bh_val_m87_theta_g : ℝ) = 9747 / 25 :=
  bh_w16_shadow_solid_angle_scaling_and_mass_ratio_matches_derived.2.1

example : bh_w20_schwarzschildIscoRadius (bh_val_m87_theta_g : ℝ) = 114 / 5 :=
  bh_w20_isco_angular_radius_and_m87_sgra_hierarchy_matches_derived.2.1

/-! ## Session 1006: Photon-sphere solid-angle ladder (`r_sh² = 3 r_ph²`, `r_ISCO² = 4 r_ph²`) and M87*/Sgr A* relative uncertainty & `θ_g` separation derived bridges -/

/-- **Unlensed photon-sphere solid-angle coefficient**
    `r_ph(θ_g)² = (3 θ_g)² = 9 θ_g²` (in `μas²`). -/
noncomputable def bh_w28_photonSphereSolidAngleCoeff (theta_g : ℝ) : ℝ :=
  (bh_w7_photonSphereRadius theta_g) ^ 2

/-- **Relative 1σ uncertainty of the EHT M87\* black-hole mass**
    `δM / M_0 = 0.7 / 6.5 = 7 / 65`. -/
noncomputable def bh_w28_m87MassUncertaintyFraction : ℝ :=
  (m87_bh_mass.uncertainty : ℝ) / (m87_bh_mass.value : ℝ)

/-- **Photon-sphere solid-angle ladder (`r_ph² = 9 θ_g²`, `r_sh² = 3 r_ph²`, `r_ISCO² = 4 r_ph²`) & M87\*/Sgr A\* photon-sphere areas derived bridge
    (`bh_w28_photon_sphere_solid_angle_ladder_and_m87_sgra_areas_matches_derived`):**
    1. For every `theta_g : ℝ`, `bh_w28_photonSphereSolidAngleCoeff theta_g = 9 * theta_g ^ 2`,
       `bh_w16_shadowSolidAngleCoeff theta_g = 3 * bh_w28_photonSphereSolidAngleCoeff theta_g`, and
       `bh_w24_iscoSolidAngleCoeff theta_g = 4 * bh_w28_photonSphereSolidAngleCoeff theta_g`;
    2. At M87\* (`θ_g = 3.8 μas`) and Sgr A\* (`θ_g = 5.125 μas`),
       `bh_w28_photonSphereSolidAngleCoeff` equals `3249 / 25` (`129.96 μas²`) and `15129 / 64` (`236.390625 μas²`);
    3. Both `M87ShadowTest` and `SgrAShadowTest` satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w28_photon_sphere_solid_angle_ladder_and_m87_sgra_areas_matches_derived :
    (∀ theta_g : ℝ,
      bh_w28_photonSphereSolidAngleCoeff theta_g = 9 * theta_g ^ 2 ∧
      bh_w16_shadowSolidAngleCoeff theta_g = 3 * bh_w28_photonSphereSolidAngleCoeff theta_g ∧
      bh_w24_iscoSolidAngleCoeff theta_g = 4 * bh_w28_photonSphereSolidAngleCoeff theta_g) ∧
    bh_w28_photonSphereSolidAngleCoeff (bh_val_m87_theta_g : ℝ) = 3249 / 25 ∧
    bh_w28_photonSphereSolidAngleCoeff (sgra_theta_g : ℝ) = 15129 / 64 ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) := by
  refine ⟨?_, ?_, ?_, m87ShadowTest_consistent, sgrAShadowTest_consistent⟩
  · intro theta_g
    unfold bh_w28_photonSphereSolidAngleCoeff bh_w7_photonSphereRadius
      bh_w16_shadowSolidAngleCoeff bh_w24_iscoSolidAngleCoeff bh_w20_schwarzschildIscoRadius
    exact ⟨by ring, by ring, by ring⟩
  · unfold bh_w28_photonSphereSolidAngleCoeff bh_w7_photonSphereRadius
    simp [bh_val_m87_theta_g]; norm_num
  · unfold bh_w28_photonSphereSolidAngleCoeff bh_w7_photonSphereRadius
    simp [sgra_theta_g]; norm_num

/-- **M87\*/Sgr A\* relative 1σ uncertainties (`7/65`, `1/14`, `23/518`) & Sgr A\*–M87\* Kerr shadow difference (`∈ [13.7, 13.8] μas`) derived bridge
    (`bh_w28_m87_sgra_relative_uncertainties_and_theta_g_difference_matches_derived`):**
    1. `bh_w28_m87MassUncertaintyFraction = 7 / 65`,
       `(m87_shadow_diameter.uncertainty : ℝ) / m87_shadow_diameter.value = 1 / 14`, and
       `(sgra_shadow_diameter.uncertainty : ℝ) / sgra_shadow_diameter.value = 23 / 518`;
    2. The Sgr A\*–M87\* gravitational-radius difference is `(sgra_theta_g : ℝ) - bh_val_m87_theta_g = 53 / 40` (`1.325 μas`),
       and the corresponding Kerr shadow-diameter difference lies in `Set.Icc (137 / 10 : ℝ) (138 / 10)`;
    3. `M87MassTest` satisfies `TestablePrediction.isConsistent`. -/
theorem bh_w28_m87_sgra_relative_uncertainties_and_theta_g_difference_matches_derived :
    bh_w28_m87MassUncertaintyFraction = 7 / 65 ∧
    (m87_shadow_diameter.uncertainty : ℝ) / (m87_shadow_diameter.value : ℝ) = 1 / 14 ∧
    (sgra_shadow_diameter.uncertainty : ℝ) / (sgra_shadow_diameter.value : ℝ) = 23 / 518 ∧
    (sgra_theta_g : ℝ) - (bh_val_m87_theta_g : ℝ) = 53 / 40 ∧
    bh_val_kerrShadowDiameter (sgra_theta_g : ℝ) -
      bh_val_kerrShadowDiameter (bh_val_m87_theta_g : ℝ) ∈
      Set.Icc (137 / 10 : ℝ) (138 / 10) ∧
    TestablePrediction.isConsistent (alpha := M87MassTest) := by
  have h1 : (5196 / 1000 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 5197 / 1000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  refine ⟨?_, ?_, ?_, ?_, ?_, m87MassTest_consistent_with_estimate_bracket⟩
  · unfold bh_w28_m87MassUncertaintyFraction; simp [m87_bh_mass]; norm_num
  · simp [m87_shadow_diameter]; norm_num
  · simp [sgra_shadow_diameter]; norm_num
  · simp [sgra_theta_g, bh_val_m87_theta_g]; norm_num
  · unfold bh_val_kerrShadowDiameter
    simp only [sgra_theta_g, bh_val_m87_theta_g, Set.mem_Icc]
    push_cast
    constructor <;> linarith [h1, h2]

/-! ## Session 1010: Horizon-to-ISCO solid-angle ladder (`9 r_+² = r_ISCO²`, `r_ph² - r_+² = 5 θ_g²`) and ISCO–shadow area gap (`r_ISCO² - r_sh² = r_ph²`) derived bridges -/

/-- **Horizon-to-ISCO solid-angle ladder (`r_+² = 4 θ_g²`, `9 r_+² = r_ISCO²`, `r_ph² - r_+² = 5 θ_g²`) & M87\*/Sgr A\* horizon areas derived bridge
    (`bh_w32_area_ladder_ratio_matches_derived`):**
    1. For every `theta_g : ℝ`, `(bh_w16_schwarzschildHorizonRadius theta_g) ^ 2 = 4 * theta_g ^ 2`,
       `9 * (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2 = bh_w24_iscoSolidAngleCoeff theta_g`, and
       `bh_w28_photonSphereSolidAngleCoeff theta_g - (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2 = 5 * theta_g ^ 2`;
    2. At M87\* (`3.8 μas`) and Sgr A\* (`5.125 μas`), the unlensed horizon solid-angle coefficients are
       `1444 / 25` (`57.76 μas²`) and `1681 / 16` (`105.0625 μas²`);
    3. Both `M87ShadowTest` and `SgrAShadowTest` satisfy `TestablePrediction.isConsistent`. -/
theorem bh_w32_area_ladder_ratio_matches_derived :
    (∀ theta_g : ℝ,
      (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2 = 4 * theta_g ^ 2 ∧
      9 * (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2 =
        bh_w24_iscoSolidAngleCoeff theta_g ∧
      bh_w28_photonSphereSolidAngleCoeff theta_g -
        (bh_w16_schwarzschildHorizonRadius theta_g) ^ 2 = 5 * theta_g ^ 2) ∧
    (bh_w16_schwarzschildHorizonRadius (bh_val_m87_theta_g : ℝ)) ^ 2 = 1444 / 25 ∧
    (bh_w16_schwarzschildHorizonRadius (sgra_theta_g : ℝ)) ^ 2 = 1681 / 16 ∧
    TestablePrediction.isConsistent (alpha := M87ShadowTest) ∧
    TestablePrediction.isConsistent (alpha := SgrAShadowTest) := by
  refine ⟨?_, ?_, ?_, m87ShadowTest_consistent, sgrAShadowTest_consistent⟩
  · intro theta_g
    unfold bh_w16_schwarzschildHorizonRadius bh_w24_iscoSolidAngleCoeff
      bh_w20_schwarzschildIscoRadius bh_w28_photonSphereSolidAngleCoeff
      bh_w7_photonSphereRadius
    exact ⟨by ring, by ring, by ring⟩
  · unfold bh_w16_schwarzschildHorizonRadius; simp [bh_val_m87_theta_g]; norm_num
  · unfold bh_w16_schwarzschildHorizonRadius; simp [sgra_theta_g]; norm_num

/-- **ISCO–shadow solid-angle gap (`r_ISCO² - r_sh² = r_ph²`) & Sgr A\*–M87\* ISCO angular-radius difference (`159/20 μas`) derived bridge
    (`bh_w32_isco_lensing_diff_matches_derived`):**
    1. For every `theta_g : ℝ`, the solid-angle difference between the ISCO (`36 θ_g²`) and the lensed shadow (`27 θ_g²`)
       equals the unlensed photon-sphere solid angle (`9 θ_g²`):
       `bh_w24_iscoSolidAngleCoeff theta_g - bh_w16_shadowSolidAngleCoeff theta_g = bh_w28_photonSphereSolidAngleCoeff theta_g`;
    2. Between Sgr A\* (`5.125 μas`) and M87\* (`3.8 μas`), the ISCO angular-radius difference is
       `bh_w20_schwarzschildIscoRadius 5.125 - bh_w20_schwarzschildIscoRadius 3.8 = 159 / 20 ∈ Set.Icc (79 / 10 : ℝ) (80 / 10)`;
    3. `M87MassTest` satisfies `TestablePrediction.isConsistent`. -/
theorem bh_w32_isco_lensing_diff_matches_derived :
    (∀ theta_g : ℝ,
      bh_w24_iscoSolidAngleCoeff theta_g - bh_w16_shadowSolidAngleCoeff theta_g =
        bh_w28_photonSphereSolidAngleCoeff theta_g) ∧
    bh_w20_schwarzschildIscoRadius (sgra_theta_g : ℝ) -
      bh_w20_schwarzschildIscoRadius (bh_val_m87_theta_g : ℝ) = 159 / 20 ∧
    (159 / 20 : ℝ) ∈ Set.Icc (79 / 10 : ℝ) (80 / 10) ∧
    TestablePrediction.isConsistent (alpha := M87MassTest) := by
  refine ⟨?_, ?_, ?_, m87MassTest_consistent_with_estimate_bracket⟩
  · intro theta_g
    unfold bh_w24_iscoSolidAngleCoeff bh_w20_schwarzschildIscoRadius
      bh_w16_shadowSolidAngleCoeff bh_w28_photonSphereSolidAngleCoeff
      bh_w7_photonSphereRadius
    ring
  · unfold bh_w20_schwarzschildIscoRadius
    simp [sgra_theta_g, bh_val_m87_theta_g]; norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

#check bh_w16_schwarzschildHorizonRadius
#check bh_w16_shadowSolidAngleCoeff
#check bh_w20_schwarzschildIscoRadius
#check bh_w20_lensingSolidAngleExcessCoeff
#check bh_w24_iscoSolidAngleCoeff
#check bh_w24_lensingExcessFraction
#check bh_w28_photonSphereSolidAngleCoeff
#check bh_w28_m87MassUncertaintyFraction
#check bh_w16_horizon_photon_sphere_hierarchy_and_sgra_inversion_matches_derived
#check bh_w16_shadow_solid_angle_scaling_and_mass_ratio_matches_derived
#check bh_w20_isco_angular_radius_and_m87_sgra_hierarchy_matches_derived
#check bh_w20_shadow_solid_angle_difference_and_m87_central_thetag_residual_matches_derived
#check bh_w24_isco_to_shadow_area_ratio_and_photon_sphere_gap_matches_derived
#check bh_w24_cross_source_solid_angle_ratio_and_m87_mass_per_uas_matches_derived
#check bh_w28_photon_sphere_solid_angle_ladder_and_m87_sgra_areas_matches_derived
#check bh_w28_m87_sgra_relative_uncertainties_and_theta_g_difference_matches_derived
#check bh_w32_area_ladder_ratio_matches_derived
#check bh_w32_isco_lensing_diff_matches_derived

assert_pure_kernel sgra_kerr_diameter_matches_derived
assert_pure_kernel bh_val_m87_kerr_diameter_matches_derived
assert_pure_kernel bh_val_combined_kerr_scaling_matches_derived
assert_pure_kernel bh_w7_photon_sphere_inferred_thetag_matches_derived
assert_pure_kernel bh_w7_mass_to_thetag_and_cross_scale_ratio_matches_derived
assert_pure_kernel bh_w12_m87_mass_inversion_and_interval_enclosure_matches_derived
assert_pure_kernel bh_w12_photon_sphere_lensing_factor_and_sgra_m87_separation_matches_derived
assert_pure_kernel bh_w16_horizon_photon_sphere_hierarchy_and_sgra_inversion_matches_derived
assert_pure_kernel bh_w16_shadow_solid_angle_scaling_and_mass_ratio_matches_derived
assert_pure_kernel bh_w20_isco_angular_radius_and_m87_sgra_hierarchy_matches_derived
assert_pure_kernel bh_w20_shadow_solid_angle_difference_and_m87_central_thetag_residual_matches_derived
assert_pure_kernel bh_w24_isco_to_shadow_area_ratio_and_photon_sphere_gap_matches_derived
assert_pure_kernel bh_w24_cross_source_solid_angle_ratio_and_m87_mass_per_uas_matches_derived
assert_pure_kernel bh_w28_photon_sphere_solid_angle_ladder_and_m87_sgra_areas_matches_derived
assert_pure_kernel bh_w28_m87_sgra_relative_uncertainties_and_theta_g_difference_matches_derived
assert_pure_kernel bh_w32_area_ladder_ratio_matches_derived
assert_pure_kernel bh_w32_isco_lensing_diff_matches_derived

end PhysProof



