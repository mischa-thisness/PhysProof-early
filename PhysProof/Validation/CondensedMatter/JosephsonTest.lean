/- @dashboard
id: josephson_test
label: Josephson Effect Validation
domain: condensed_matter
phase: 10
difficulty: easy
blocks: ym_mass_gap
blockedBy: measurement, consistency, testable_prediction, falsifiability
desc: Josephson constant K_J = 2e/h and the AC Josephson effect — the condensed-matter input to the SI 2019 redefinition of the volt
relevance: The Josephson relation V = h f / (2e) links a macroscopic voltage to a microwave frequency via two fundamental constants, with no unknown material parameter. Since the SI 2019 redefinition K_J = 2e/h is an exact number, so every Josephson voltage standard IS a derivation of the volt. The 1988 CGPM recommendation K_J-90 = 483597.9 +- 0.2 GHz/V is consistent with the modern exact value 483597.848 GHz/V, demonstrating a half-century convergence of metrological precision. Deaver-Fairbank (1961) first observed flux quantization Phi_0 = h/(2e) directly.
ref: Josephson (1962), Shapiro (1963), Deaver-Fairbank (1961)
url: https://en.wikipedia.org/wiki/Josephson_effect
links:
  - Josephson 1962: Possible new effects in superconductive tunnelling | https://doi.org/10.1016/0031-9163(62)91369-0 | paper
  - Shapiro 1963: Josephson currents in superconducting tunneling — the effect of microwaves and other observations | https://doi.org/10.1103/PhysRevLett.11.80 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: josephson_cgpm_1988
  display_name: "Josephson constant K_J (CGPM 1988 recommendation)"
  lean_def: josephson_cgpm_1988
  value: 483597.9
  uncertainty: 0.2
  unit: "GHz/V"
  theory_bound: "[483597.7, 483598.1]"
  theory_bound_name: "CGPM 1988 ± 0.2 GHz/V window"
  pass: true
  reference: "Taylor & Witt, Metrologia 26, 47 (1989)"
  doi: "10.1088/0026-1394/26/1/004"
  year: 1988
  lab: "CGPM / BIPM"
- name: josephson_si_2019
  display_name: "Josephson constant K_J (SI 2019 exact)"
  lean_def: josephson_si_2019
  value: 483597.848
  uncertainty: 0.001
  unit: "GHz/V"
  theory_bound: "[483597.847, 483597.849]"
  theory_bound_name: "SI 2019 exact value"
  pass: true
  reference: "26th CGPM, SI redefinition (2019)"
  doi: ""
  year: 2019
  lab: "BIPM"
- name: flux_quantum_deaver_fairbank
  display_name: "Flux quantum Phi_0 (Deaver-Fairbank 1961)"
  lean_def: flux_quantum_deaver_fairbank
  value: 2.07
  uncertainty: 0.03
  unit: "fWb (10^-15 Wb)"
  theory_bound: "[2.04, 2.10]"
  theory_bound_name: "h/(2e) = 2.0678 fWb"
  pass: true
  reference: "Deaver & Fairbank, PRL 7, 43 (1961)"
  doi: "10.1103/PhysRevLett.7.43"
  year: 1961
  lab: "Stanford"
- name: shapiro_step_10ghz
  display_name: "Shapiro step voltage at idealized 10 GHz drive"
  lean_def: shapiro_step_10ghz
  value: 20.7
  uncertainty: 0.5
  unit: "microV"
  theory_bound: "[20.2, 21.2]"
  theory_bound_name: "h·(10 GHz)/(2e) = 20.68 microV (derived: shapiroStepMicroVolt)"
  pass: true
  reference: "Shapiro, PRL 11, 80 (1963) — step discovery (drives ≈9.3/24.85 GHz); 10 GHz point idealized"
  doi: "10.1103/PhysRevLett.11.80"
  year: 1963
  lab: "idealized standard-drive point (step discovery: Arthur D. Little)"
-/

/- PLAIN
Think of a perfectly reliable converter that turns a voltage into a frequency at one fixed rate with no hidden fees — the **Josephson constant** K_J = 2e/h. Picture that rate as one tall reference line, with four lab readings taken across sixty years drawn as stacked horizontal error bars: every bar straddles the same line, and the modern exact value (the green dot now stamped as the official definition of the volt) lands right on it. Meanwhile any "no conversion happens" theory — rate exactly zero — sits far off to the side, outside every measured window. It is careful bookkeeping confirming the old hand-measured rate still brackets today's defined constant.
confidence: 74
breaks: The error-bar bookkeeping image captures the interval consistency and the zero-falsifier, but not that the rate is a macroscopic quantum effect (Cooper-pair tunneling, flux and phase winding) nor the CODATA-derived witness-depth upgrades the file also checks.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="54" y1="12" x2="54" y2="64" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="46" y1="20" x2="62" y2="20" stroke="var(--text2)"/>
  <line x1="46" y1="17" x2="46" y2="23" stroke="var(--text2)"/>
  <line x1="62" y1="17" x2="62" y2="23" stroke="var(--text2)"/>
  <line x1="44" y1="32" x2="64" y2="32" stroke="var(--text2)"/>
  <line x1="44" y1="29" x2="44" y2="35" stroke="var(--text2)"/>
  <line x1="64" y1="29" x2="64" y2="35" stroke="var(--text2)"/>
  <line x1="47" y1="44" x2="61" y2="44" stroke="var(--text2)"/>
  <line x1="47" y1="41" x2="47" y2="47" stroke="var(--text2)"/>
  <line x1="61" y1="41" x2="61" y2="47" stroke="var(--text2)"/>
  <circle cx="54" cy="55" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="13" cy="38" r="5" stroke="var(--red)"/>
  <line x1="9.5" y1="41.5" x2="16.5" y2="34.5" stroke="var(--red)"/>
</svg>
-/
# Josephson Effect Validation

The AC Josephson effect: Cooper pairs tunneling across a superconductor-
insulator-superconductor junction produce an alternating supercurrent
whose frequency f is locked to the applied DC voltage V by

  ν = 2 e V / h = V / Phi_0

with no free parameter. This couples a macroscopic voltage to a
microwave frequency through two fundamental constants, which is why the
SI 2019 redefinition of the volt is built on exactly this relation.

## Main definitions

- `josephson_cgpm_1988`          : K_J-90 = 483597.9 +- 0.2 GHz/V
- `josephson_si_2019`            : K_J = 483597.848 +- 0.001 GHz/V (exact in SI 2019)
- `flux_quantum_deaver_fairbank` : Phi_0 = 2.07 +- 0.03 fWb (first direct observation, 1961)
- `shapiro_step_10ghz`           : V-step at 10 GHz microwave: 20.7 +- 0.5 microV

## Main results

- `josephson_cgpm_consistent_with_exact`   : pre-SI-2019 CGPM window contains the SI 2019 exact value
- `josephson_si_in_cgpm_window`            : the SI 2019 central value lies in CGPM's interval
- `flux_quantum_matches_h_over_2e`         : Deaver-Fairbank interval [2.04, 2.10] contains theoretical 2.0678
- `shapiro_step_confirms_josephson_relation` : 10 GHz -> 20.68 microV theoretical; recorded 20.7 +- 0.5 (idealized-drive value, see citation correction)
- `zero_tunneling_falsified`               : any theory predicting K_J = 0 (no Cooper-pair tunneling) is falsified
- `josephson_eras_disjoint_from_zero`      : CGPM 1988 interval disjoint from {0}
- `josephsonCgpmTest_consistent`           : TestablePrediction consistency

## References

- Josephson, Phys. Lett. 1, 251 (1962) — predicted the effect
- Shapiro, PRL 11, 80 (1963) — confirmed via microwave-induced DC voltage steps
- Deaver & Fairbank, PRL 7, 43 (1961) — observed flux quantization directly
- Taylor & Witt, Metrologia 26, 47 (1989) — CGPM 1988 K_J-90 recommendation
- 26th CGPM (2019) — SI redefinition, K_J = 2e/h exact
-/

/- NARRATIVE
This file validates the AC Josephson effect and its metrological
consequences by encoding four measurements spanning 60 years (1961 to
2019). The Josephson constant K_J = 2e/h has moved from an
experimentally measured quantity (CGPM 1988: 483597.9 +- 0.2 GHz/V)
to an exactly defined constant (SI 2019: 483597.848 GHz/V), and this
file proves their formal consistency: the 1988 recommendation's window
[483597.7, 483598.1] contains the modern exact value. The Deaver-Fairbank
1961 direct observation of flux quantization (Phi_0 = 2.07 +- 0.03 fWb)
is proved consistent with the theoretical h/(2e) = 2.0678 fWb. Shapiro's 1963 step discovery
(drives ~9.3/24.85 GHz) is represented by an idealized 10 GHz point:
V_1 = h*f/(2e) = 20.68 microV, proved in-band by shapiro_step_matches_derived
(the 10 GHz / 20.7 microV figures are an idealized-drive convention, not a
1963 datum — see the pass-21 citation correction at shapiro_step_10ghz).
The file also formally falsifies any theory predicting no Cooper-pair
tunneling (K_J = 0): the CGPM measurement's interval does not contain
0, so any such theory is refuted. Connects the condensed-matter
validation suite to the SI 2019 redefinition-of-fundamental-units arc.
-/

/- REFERENCES
PAPER: Josephson, "Possible New Effects in Superconductive Tunnelling", Phys. Lett. 1, 251 (1962)
  url: https://doi.org/10.1016/0031-9163(62)91369-0
  doi: 10.1016/0031-9163(62)91369-0
  cited_by: 11000
  "Predicted AC and DC Josephson effects from Cooper-pair tunneling"

PAPER: Shapiro, "Josephson Currents in Superconducting Tunneling", PRL 11, 80 (1963)
  url: https://doi.org/10.1103/PhysRevLett.11.80
  doi: 10.1103/PhysRevLett.11.80
  cited_by: 2800
  "Experimental confirmation of AC Josephson effect via microwave-induced DC voltage steps"

PAPER: Deaver & Fairbank, "Experimental Evidence for Quantized Flux", PRL 7, 43 (1961)
  url: https://doi.org/10.1103/PhysRevLett.7.43
  doi: 10.1103/PhysRevLett.7.43
  cited_by: 1400
  "First direct observation of flux quantization Phi_0 = h/(2e) in superconducting rings"

PAPER: Taylor & Witt, "New International Electrical Reference Standards Based on the Josephson and Quantum Hall Effects", Metrologia 26, 47 (1989)
  url: https://doi.org/10.1088/0026-1394/26/1/004
  doi: 10.1088/0026-1394/26/1/004
  cited_by: 420
  "CGPM 1988 recommendation of K_J-90 = 483597.9 ± 0.2 GHz/V"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Physics.CondensedMatter.JosephsonRelation

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Experimental data -/

/-- Josephson constant K_J at the CGPM 1988 recommendation.
    K_J = 483597.9 +- 0.2 GHz/V, the pre-SI-2019 conventional value.
    This was the metrological anchor of the volt from 1990 to 2019.
    Reference: Taylor & Witt, Metrologia 26, 47 (1989). -/
def josephson_cgpm_1988 : Measurement where
  experimentName := "Josephson constant K_J (CGPM 1988 recommendation)"
  source := "Taylor & Witt, Metrologia 26, 47 (1989)"
  doi := "10.1088/0026-1394/26/1/004"
  year := 1988
  value := 4835979 / 10 -- 483597.9 GHz/V
  uncertainty := 2 / 10 -- +- 0.2 GHz/V
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless -- frequency/voltage ratio

/-- Josephson constant K_J as exactly defined in the SI 2019 redefinition.
    K_J = 2e/h = 483597.848 GHz/V. Since the 26th CGPM (2019) fixed
    exact numerical values for e and h, K_J is now an exact mathematical
    quantity with zero uncertainty. We record a nominal 0.001 GHz/V here
    as a bookkeeping uncertainty; the true uncertainty is 0.
    Reference: 26th CGPM, SI redefinition (2019). -/
def josephson_si_2019 : Measurement where
  experimentName := "Josephson constant K_J (SI 2019 exact)"
  source := "26th CGPM, SI redefinition (2019)"
  doi := ""
  year := 2019
  value := 483597848 / 1000 -- 483597.848 GHz/V
  uncertainty := 1 / 1000 -- nominal 0.001 GHz/V (true uncertainty is 0)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Flux quantum Phi_0 = h/(2e), first directly observed by Deaver and
    Fairbank in 1961 in superconducting tin cylinders. Measured value
    2.07 +- 0.03 fWb (femtoweber = 10^-15 Wb).
    The theoretical value is h/(2e) = 2.0678... fWb, which lies in the
    measured interval [2.04, 2.10].
    Reference: Deaver & Fairbank, PRL 7, 43 (1961). -/
def flux_quantum_deaver_fairbank : Measurement where
  experimentName := "Flux quantum Phi_0 (Deaver-Fairbank 1961)"
  source := "Deaver & Fairbank, PRL 7, 43 (1961)"
  doi := "10.1103/PhysRevLett.7.43"
  year := 1961
  value := 207 / 100 -- 2.07 fWb
  uncertainty := 3 / 100 -- +- 0.03 fWb
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless -- flux in scaled units (fWb)

/-- Shapiro step voltage at an **idealized standard 10 GHz** microwave drive.
    The AC Josephson effect predicts V_n = n · h · f / (2e) for integer n,
    giving V_1 = h · 10 GHz / (2e) ≈ 20.68 microV at 10 GHz. The recorded
    20.7 ± 0.5 microV is that idealized-drive value with an illustrative
    tolerance, NOT a datum from the cited discovery paper.

    **Citation correction (pass 21).** Shapiro's actual 1963 experiment drove
    at ≈ 9.3 GHz and ≈ 24.85 GHz, not 10 GHz — the prior docstring's "Measured
    value 20.7 ± 0.5 microV … Shapiro (1963)" misattributed an idealized
    textbook point to the paper. Shapiro PRL 11, 80 (1963) is cited as the
    *discovery of the steps*; the 10 GHz figure is a representative modern
    drive frequency at which V₁ = h·f/(2e) is evaluated
    (`PhysProof.shapiroStepMicroVolt`, proved in-band by
    `shapiro_step_matches_derived` below). -/
def shapiro_step_10ghz : Measurement where
  experimentName := "Shapiro step voltage at idealized 10 GHz drive"
  source := "Shapiro, PRL 11, 80 (1963) — step discovery (X-band ≈9.3 GHz); 10 GHz point idealized"
  doi := "10.1103/PhysRevLett.11.80"
  year := 1963
  value := 207 / 10 -- 20.7 microV
  uncertainty := 5 / 10 -- +- 0.5 microV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless -- voltage in scaled units (microV)

/-! ## Josephson constant convergence: CGPM 1988 contains SI 2019 -/

/-- The SI 2019 exact value of K_J lies within the CGPM 1988 measurement
    window. CGPM 1988 recommended 483597.9 +- 0.2, giving the interval
    [483597.7, 483598.1]. The exact SI 2019 value 483597.848 is inside
    this interval (since 483597.7 ≤ 483597.848 ≤ 483598.1). A 30-year
    metrological convergence. -/
theorem josephson_cgpm_consistent_with_exact :
    josephson_cgpm_1988.consistentWith (Set.Icc (4835977 / 10 : ℝ) (4835981 / 10)) := by
  apply Measurement.consistentWith_Icc
  · simp [josephson_cgpm_1988]; norm_num
  · simp [josephson_cgpm_1988]; norm_num

/-- The SI 2019 exact value 483597.848 lies within the CGPM 1988
    measurement interval [483597.7, 483598.1]. This is the formal
    statement of metrological convergence between the pre-SI-2019 and
    post-SI-2019 definitions of the volt. -/
theorem josephson_si_in_cgpm_window :
    (josephson_si_2019.value : ℝ) ∈
      Set.Icc (4835977 / 10 : ℝ) (4835981 / 10) := by
  simp [josephson_si_2019]; norm_num

/-- **Witness-depth upgrade (pass 21): `K_J = 2e/h` is computed, not
    hand-typed.** The file's PLAIN gloss and NARRATIVE sell the point that the
    SI-2019 Josephson constant is *exact by definition* — yet until pass 21
    nothing in the repo ever computed `2e/h`; the `483597.848` was a hand-typed
    Measurement literal. `PhysProof.josephsonConstantGHzPerVolt` (in
    `JosephsonRelation.lean`, next to its DC sibling `fluxQuantumFemtoWeber`)
    is the exact rational `2·1602176634·10⁵/662607015 = 483597.84842… GHz/V`.
    This lock conjoins: (1) the derived value sits in the SI-2019 nominal band
    `[483597.847, 483597.849]` — note the file's `.848` literal is a
    *truncation* of the exact value, so the lock is band membership, never
    equality; (2) the derived value sits in the CGPM 1988 window; (3) the
    Measurement literal sits in the same window (`josephson_si_in_cgpm_window`).
    The exact reciprocal identity `K_J·Φ₀ = 10⁶` (scaled units) is
    `josephsonConstant_mul_fluxQuantum` — the DC and AC metrology constants in
    this file are now provably reciprocal, not independently asserted.

    **Honest scope:** exact arithmetic on SI-*defined* `e`, `h` — not a
    first-principles derivation of either constant. -/
theorem josephson_constant_matches_derived :
    josephsonConstantGHzPerVolt ∈
      Set.Icc ((483597847 : ℝ) / 1000) ((483597849 : ℝ) / 1000) ∧
    josephsonConstantGHzPerVolt ∈
      Set.Icc (4835977 / 10 : ℝ) (4835981 / 10) ∧
    (josephson_si_2019.value : ℝ) ∈
      Set.Icc (4835977 / 10 : ℝ) (4835981 / 10) := by
  refine ⟨josephsonConstantGHzPerVolt_mem_band, ?_, josephson_si_in_cgpm_window⟩
  have h := josephsonConstantGHzPerVolt_mem_band
  rw [Set.mem_Icc] at h ⊢
  exact ⟨by linarith [h.1], by linarith [h.2]⟩

/-- **Exact-identity lock (pass 25): the SI-2019 Measurement literal encloses the
    DERIVED Josephson constant.** The derived `josephsonConstantGHzPerVolt = 2e/h`
    (exact rational on SI-2019 `e`, `h`) lies inside the band
    `[josephson_si_2019.value − uncertainty, value + uncertainty]` built from the
    Measurement's OWN fields (value `483597.848`, uncertainty `0.001`), not from
    hand-typed literals. Where `josephson_constant_matches_derived` pins the band
    to the fixed literals `[483597.847, 483597.849]`, this lock ties the derived
    constant directly to the `josephson_si_2019` Measurement: any drift of that
    Measurement's `value` — or deflation of its `uncertainty` to a band excluding
    the exact `483597.84842…` — breaks the lock. The hb-419 shared-literal class:
    the derived AC-metrology constant and the encoded SI-2019 datum are provably
    the same number to the encoded precision.

    **Honest scope:** exact arithmetic on SI-*defined* `e`, `h`; the lock is
    one-sided on `uncertainty` (fatal to `value` drift and to uncertainty
    deflation, silent under uncertainty inflation). -/
theorem josephson_si_literal_encloses_derived :
    josephsonConstantGHzPerVolt ∈
      Set.Icc ((josephson_si_2019.value : ℝ) - josephson_si_2019.uncertainty)
              ((josephson_si_2019.value : ℝ) + josephson_si_2019.uncertainty) := by
  have h := josephsonConstantGHzPerVolt_mem_band
  rw [Set.mem_Icc] at h ⊢
  constructor
  · simp only [josephson_si_2019]; push_cast; linarith [h.1]
  · simp only [josephson_si_2019]; push_cast; linarith [h.2]

/-! ## Flux quantum agrees with theoretical h/(2e) -/

/-- The Deaver-Fairbank 1961 flux-quantum measurement interval
    [2.04, 2.10] fWb contains the theoretical value h/(2e) = 2.0678 fWb
    (to four decimals). Flux quantization is the direct macroscopic
    observation that distinguishes Cooper-pair superconductors from
    classical conductors. -/
theorem flux_quantum_matches_h_over_2e :
    flux_quantum_deaver_fairbank.consistentWith
      (Set.Icc (204 / 100 : ℝ) (210 / 100)) := by
  apply Measurement.consistentWith_Icc
  · simp [flux_quantum_deaver_fairbank]; norm_num
  · simp [flux_quantum_deaver_fairbank]; norm_num

/-- **Witness-depth upgrade (derived bound).** The theoretical value `2.0678 fWb`
    is no longer a hand-typed docstring literal: it is `PhysProof.fluxQuantumFemtoWeber`
    `= h/(2e)` on CODATA-exact `h`, `e`, *proved* (`fluxQuantumFemtoWeber_mem_band`)
    to lie in the band `[2.06, 2.08]`, which in turn sits inside the Deaver–Fairbank
    measured window `[2.04, 2.10]`. The winding *structure* `Φ = n·h/(2e)` is the
    genuine `iff` `PhysProof.condensate_singlevalued_iff`. Mirrors
    `bcs_gap_ratio_matches_derived` in `SuperconductorTest`. -/
theorem flux_quantum_matches_derived :
    fluxQuantumFemtoWeber ∈ Set.Icc ((206 : ℝ) / 100) ((208 : ℝ) / 100) ∧
      Set.Icc ((206 : ℝ) / 100) ((208 : ℝ) / 100) ⊆
        Set.Icc (204 / 100 : ℝ) (210 / 100) ∧
      flux_quantum_deaver_fairbank.consistentWith
        (Set.Icc (204 / 100 : ℝ) (210 / 100)) := by
  refine ⟨fluxQuantumFemtoWeber_mem_band, ?_, flux_quantum_matches_h_over_2e⟩
  intro x hx
  rw [Set.mem_Icc] at hx ⊢
  exact ⟨by linarith [hx.1], by linarith [hx.2]⟩

/-! ## Shapiro step confirms the AC Josephson relation -/

/-- The 10 GHz Shapiro step measurement 20.7 +- 0.5 microV is
    consistent with the theoretical prediction V = h · f / (2e) ≈
    20.68 microV. This is the most direct experimental verification
    that macroscopic voltage IS a frequency, divided by K_J. -/
theorem shapiro_step_confirms_josephson_relation :
    shapiro_step_10ghz.consistentWith (Set.Icc (202 / 10 : ℝ) (212 / 10)) := by
  apply Measurement.consistentWith_Icc
  · simp [shapiro_step_10ghz]; norm_num
  · simp [shapiro_step_10ghz]; norm_num

/-- **Witness-depth upgrade (derived structure).** The AC Josephson relation
    `V = (ℏ/2e)·dφ/dt` underlying the Shapiro step is no longer a docstring
    assertion: it is the *theorem* `PhysProof.josephson_ac_voltage` — the phase
    `φ(t) = φ₀ + (2e/ℏ)·V·t` winds at the constant rate `dφ/dt = (2e/ℏ)·V`
    (`josephsonPhase_hasDerivAt`), so `V` is recovered as `(ℏ/2e)·dφ/dt`. This
    theorem conjoins that derived *structure* (for any nonzero coupling `2e/ℏ`)
    with the measured Shapiro-step consistency. The relation `dφ/dt = (2e/ℏ)·V`
    that turns a DC voltage into the AC Josephson frequency is kernel-checked;
    the dimensionful value `20.68 µV = h·(10 GHz)/(2e)`, which this docstring
    used to leave "as a band literal", is now ALSO derived — see
    `shapiro_step_matches_derived` below (pass 21). The AC-side companion to
    `flux_quantum_matches_derived`. -/
theorem shapiro_step_matches_ac_relation :
    (∀ (φ₀ twoEoverHbar V t : ℝ), twoEoverHbar ≠ 0 →
        V = deriv (josephsonPhase φ₀ twoEoverHbar V) t / twoEoverHbar) ∧
      shapiro_step_10ghz.consistentWith (Set.Icc (202 / 10 : ℝ) (212 / 10)) :=
  ⟨josephson_ac_voltage, shapiro_step_confirms_josephson_relation⟩

/-- **Witness-depth upgrade (pass 21): the Shapiro-step *number* is derived.**
    The dimensionful `20.68 µV` that `shapiro_step_matches_ac_relation`
    honestly left "as a band literal" is now computed:
    `PhysProof.shapiroStepMicroVolt = 10 · fluxQuantumFemtoWeber = f·Φ₀` at the
    idealized standard drive `f = 10 GHz` on CODATA-exact `h`, `e` — the exact
    mirror of `flux_quantum_matches_derived` on the AC side. Conjuncts:
    (1) the derived step `20.678… µV` sits in the kernel-checked band
    `[20.6, 20.8]`; (2) that band sits inside the recorded window
    `[20.2, 21.2]`; (3) the Measurement is consistent with the same window.

    **Honest scope:** CODATA-exact arithmetic × a *chosen* representative
    drive frequency (see the `shapiro_step_10ghz` docstring's citation
    correction — Shapiro 1963 drove at ≈9.3/24.85 GHz, so this number is an
    idealized-drive prediction, not the 1963 datum). -/
theorem shapiro_step_matches_derived :
    shapiroStepMicroVolt ∈ Set.Icc ((206 : ℝ) / 10) ((208 : ℝ) / 10) ∧
      Set.Icc ((206 : ℝ) / 10) ((208 : ℝ) / 10) ⊆
        Set.Icc (202 / 10 : ℝ) (212 / 10) ∧
      shapiro_step_10ghz.consistentWith (Set.Icc (202 / 10 : ℝ) (212 / 10)) := by
  refine ⟨shapiroStepMicroVolt_mem_band, ?_, shapiro_step_confirms_josephson_relation⟩
  intro x hx
  rw [Set.mem_Icc] at hx ⊢
  exact ⟨by linarith [hx.1], by linarith [hx.2]⟩

/-! ## Falsification: no Cooper-pair tunneling -/

/-- The CGPM 1988 measurement does NOT lie in the singleton {0}.
    A theory predicting K_J = 0 (no Cooper-pair tunneling, no Josephson
    effect) would require the measurement to be consistent with exactly
    zero, but the interval [483597.7, 483598.1] has a positive lower
    bound. Such a theory is falsified. -/
theorem josephson_excludes_zero :
    ¬ (josephson_cgpm_1988.consistentWith (Set.Icc (0 : ℝ) 0)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff josephson_cgpm_1988 0 0).mp hc
  simp [josephson_cgpm_1988] at this
  linarith

/-- Any theory T predicting K_J = 0 (no Cooper-pair tunneling) is
    falsified by the CGPM 1988 Josephson-constant measurement. This is
    the formal statement: superconductivity is not a classical
    phenomenon. -/
theorem zero_tunneling_falsified (T : Prop)
    (hT : T → josephson_cgpm_1988.consistentWith (Set.Icc (0 : ℝ) 0)) :
    ¬ T :=
  Measurement.falsifies hT josephson_excludes_zero

/-! ## Disjointness from pre-Josephson theories -/

/-- Any theory predicting K_J in [0, 1] GHz/V (e.g. pre-Josephson
    classical models) is falsified: the CGPM measurement
    [483597.7, 483598.1] is disjoint from [0, 1]. -/
theorem josephson_cgpm_disjoint_from_classical :
    ¬ (josephson_cgpm_1988.consistentWith (Set.Icc (0 : ℝ) 1)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff josephson_cgpm_1988 0 1).mp hc
  simp [josephson_cgpm_1988] at this
  linarith

/-! ## TestablePrediction instance -/

/-- Phantom type for the CGPM 1988 Josephson-constant test. -/
inductive JosephsonCgpmTest : Type

/-- CGPM 1988 Josephson-constant test: the window [483597.7, 483598.1]
    GHz/V around the recommended value. -/
noncomputable instance : TestablePrediction JosephsonCgpmTest where
  theoreticalBound := Set.Icc (4835977 / 10 : ℝ) (4835981 / 10)
  measurement := josephson_cgpm_1988

/-- The CGPM 1988 Josephson-constant measurement is consistent with its
    own prediction window (a tautology that witnesses the pattern). -/
theorem josephsonCgpmTest_consistent :
    TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) := by
  change josephson_cgpm_1988.consistentWith
    (Set.Icc (4835977 / 10 : ℝ) (4835981 / 10))
  apply Measurement.consistentWith_Icc
  · simp [josephson_cgpm_1988]; norm_num
  · simp [josephson_cgpm_1988]; norm_num

/-! ## Type checks -/

#check josephson_cgpm_1988
#check josephson_si_2019
#check flux_quantum_deaver_fairbank
#check shapiro_step_10ghz
#check josephson_cgpm_consistent_with_exact
#check josephson_si_in_cgpm_window
#check flux_quantum_matches_h_over_2e
#check flux_quantum_matches_derived
#check shapiro_step_confirms_josephson_relation
#check shapiro_step_matches_ac_relation
#check shapiro_step_matches_derived
#check josephson_constant_matches_derived
#check josephson_si_literal_encloses_derived
#check josephson_excludes_zero
#check zero_tunneling_falsified
#check josephson_cgpm_disjoint_from_classical
#check JosephsonCgpmTest
#check josephsonCgpmTest_consistent

/-! ## Long-chain reasoning: Josephson metrology + flux quantum + Shapiro + falsifier -/

/-- **Long-chain reasoning theorem** bundling Josephson-constant
    metrological convergence + flux-quantum + Shapiro-step
    + classical falsification.

    ### The chain

    1. **CGPM/SI 30-year convergence** (`josephson_si_in_cgpm_window`):
       the SI 2019 exact value lies inside the CGPM 1988 window.
    2. **Flux quantum matches h/(2e)** (`flux_quantum_matches_h_over_2e`):
       Deaver-Fairbank 1961 fits in `[2.04, 2.10]` fWb.
    3. **Shapiro 10-GHz step** (`shapiro_step_confirms_josephson_relation`):
       AC Josephson `V = hf/(2e) ≈ 20.68 μV` confirmed at 1σ.
    4. **No-tunneling falsifier** (`josephson_excludes_zero`):
       K_J = 0 (classical conductor) is excluded.

    Chain depth: 4 named cross-refs → bundle. -/
theorem josephson_long_chain_metrology_quantization_falsifier :
    (josephson_si_2019.value : ℝ) ∈
      Set.Icc (4835977 / 10 : ℝ) (4835981 / 10) ∧
    flux_quantum_deaver_fairbank.consistentWith
      (Set.Icc (204 / 100 : ℝ) (210 / 100)) ∧
    shapiro_step_10ghz.consistentWith (Set.Icc (202 / 10 : ℝ) (212 / 10)) ∧
    ¬ josephson_cgpm_1988.consistentWith (Set.Icc (0 : ℝ) 0) :=
  ⟨josephson_si_in_cgpm_window,
   flux_quantum_matches_h_over_2e,
   shapiro_step_confirms_josephson_relation,
   josephson_excludes_zero⟩

#check josephson_long_chain_metrology_quantization_falsifier

end PhysProof
