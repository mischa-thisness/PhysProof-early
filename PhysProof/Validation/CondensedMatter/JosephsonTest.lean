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
- `josephson_excludes_zero`                : CGPM 1988 interval [483597.7, 483598.1] excludes 0
- `josephsonCgpmTest_consistent`           : TestablePrediction consistency
- `josephson_constant_matches_derived`     : derived 2e/h value lands in [483597.847, 483597.849] and in the CGPM window (pass 21)
- `josephson_si_literal_encloses_derived`  : SI-2019 literal ± uncertainty encloses the derived 2e/h value (pass 25)
- `flux_quantum_matches_derived`           : derived h/2e value lands in [2.06, 2.08] ⊆ the Deaver-Fairbank band
- `shapiro_step_matches_ac_relation`       : AC-Josephson voltage identity ∧ Shapiro-step band consistency
- `shapiro_step_matches_derived`           : derived 10-GHz step lands in [20.6, 20.8] ⊆ [20.2, 21.2] (pass 21)
- `josephson_cgpm_disjoint_from_classical` : CGPM measurement inconsistent with the classical band [0, 1]
- `josephson_long_chain_metrology_quantization_falsifier` : long-chain falsifier tying SI metrology to flux quantization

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

/-- **Field-enclosure lock (pass 28): the CGPM-1988 Measurement encloses the
    DERIVED Josephson constant.** The derived `josephsonConstantGHzPerVolt = 2e/h`
    (exact rational on SI-2019 `e`, `h`) lies inside the band
    `[josephson_cgpm_1988.value − uncertainty, value + uncertainty]` built from the
    Measurement's OWN fields (value `483597.9`, uncertainty `0.2`), not from
    hand-typed literals. Conjunct 2 of `josephson_constant_matches_derived` already
    puts the derived constant in the fixed-literal window `[483597.7, 483598.1]`;
    this lock ties it to the `josephson_cgpm_1988` fields instead, so uncertainty
    DEFLATION — e.g. `0.2 → 0.05`, giving `[483597.85, 483597.95]`, which excludes
    the exact `483597.84842…` — breaks the build, where every fixed-literal
    theorem in this file would keep passing.

    Proof-route margin: the `mem_band` bracket `[483597.847, 483597.849]` sits
    inside the field band as long as `uncertainty ≥ 0.053 GHz/V`; the statement
    itself becomes false below `0.0516 GHz/V`.

    **Honest scope:** exact arithmetic on SI-*defined* `e`, `h`; the lock is
    one-sided on `uncertainty` (fatal to `value` drift and to uncertainty
    deflation, silent under uncertainty inflation; complementary to
    `consistentWith`, which is fatal to inflation and silent under deflation). -/
theorem josephson_cgpm_literal_encloses_derived :
    josephsonConstantGHzPerVolt ∈
      Set.Icc ((josephson_cgpm_1988.value : ℝ) - josephson_cgpm_1988.uncertainty)
              ((josephson_cgpm_1988.value : ℝ) + josephson_cgpm_1988.uncertainty) := by
  have h := josephsonConstantGHzPerVolt_mem_band
  rw [Set.mem_Icc] at h ⊢
  constructor
  · simp only [josephson_cgpm_1988]; push_cast; linarith [h.1]
  · simp only [josephson_cgpm_1988]; push_cast; linarith [h.2]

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

/-- **Field-enclosure lock (pass 28): the Deaver–Fairbank Measurement encloses
    the DERIVED flux quantum.** The derived `fluxQuantumFemtoWeber = h/(2e)`
    (exact rational on CODATA-exact `h`, `e`) lies inside the band
    `[flux_quantum_deaver_fairbank.value − uncertainty, value + uncertainty]`
    built from the Measurement's OWN fields (value `2.07`, uncertainty `0.03`),
    not from hand-typed literals. Every prior lock in this file uses the fixed
    rational window `[2.04, 2.10]`, so uncertainty DEFLATION — e.g.
    `0.03 → 0.001`, giving `[2.069, 2.071]`, which excludes the derived
    `2.0678…` — is invisible to them (`consistentWith` only shrinks the interval
    and keeps passing); this lock is the theorem that such a deflation breaks.

    Proof-route margin: the `mem_band` bracket `[2.06, 2.08]` sits inside the
    field band as long as `uncertainty ≥ 0.01 fWb`; the statement itself becomes
    false below `0.0022 fWb`.

    **Honest scope:** exact arithmetic on CODATA-*defined* `h`, `e` — not a
    first-principles derivation; the lock is one-sided on `uncertainty` (fatal
    to `value` drift and to uncertainty deflation, silent under uncertainty
    inflation; complementary to `consistentWith`, which is fatal to inflation
    and silent under deflation). -/
theorem flux_quantum_literal_encloses_derived :
    fluxQuantumFemtoWeber ∈
      Set.Icc ((flux_quantum_deaver_fairbank.value : ℝ) - flux_quantum_deaver_fairbank.uncertainty)
              ((flux_quantum_deaver_fairbank.value : ℝ) + flux_quantum_deaver_fairbank.uncertainty) := by
  have h := fluxQuantumFemtoWeber_mem_band
  rw [Set.mem_Icc] at h ⊢
  constructor
  · simp only [flux_quantum_deaver_fairbank]; push_cast; linarith [h.1]
  · simp only [flux_quantum_deaver_fairbank]; push_cast; linarith [h.2]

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

/-- **Field-enclosure lock (pass 28): the Shapiro-step Measurement encloses the
    DERIVED step voltage.** The derived `shapiroStepMicroVolt = 10·h/(2e) = f·Φ₀`
    at the idealized standard drive `f = 10 GHz` (exact rational on CODATA-exact
    `h`, `e`) lies inside the band
    `[shapiro_step_10ghz.value − uncertainty, value + uncertainty]` built from
    the Measurement's OWN fields (value `20.7`, uncertainty `0.5`), not from
    hand-typed literals. Every prior lock uses the fixed window `[20.2, 21.2]`,
    so uncertainty DEFLATION — e.g. `0.5 → 0.01`, giving `[20.69, 20.71]`, which
    excludes the derived `20.678…` — is invisible to them; this lock is the
    theorem that such a deflation breaks.

    Proof-route margin: the `mem_band` bracket `[20.6, 20.8]` sits inside the
    field band as long as `uncertainty ≥ 0.1 µV`; the statement itself becomes
    false below `0.022 µV`.

    **Honest scope:** exact arithmetic on CODATA-*defined* `h`, `e` times a
    *chosen* representative drive frequency — the pass-21 citation correction
    stands: Shapiro 1963 drove at ≈9.3/24.85 GHz, so the `20.7 ± 0.5 µV` node is
    an idealized-drive convention, not a 1963 datum. The lock is one-sided on
    `uncertainty` (fatal to `value` drift and to uncertainty deflation, silent
    under uncertainty inflation; complementary to `consistentWith`, which is
    fatal to inflation and silent under deflation). -/
theorem shapiro_step_literal_encloses_derived :
    shapiroStepMicroVolt ∈
      Set.Icc ((shapiro_step_10ghz.value : ℝ) - shapiro_step_10ghz.uncertainty)
              ((shapiro_step_10ghz.value : ℝ) + shapiro_step_10ghz.uncertainty) := by
  have h := shapiroStepMicroVolt_mem_band
  rw [Set.mem_Icc] at h ⊢
  constructor
  · simp only [shapiro_step_10ghz]; push_cast; linarith [h.1]
  · simp only [shapiro_step_10ghz]; push_cast; linarith [h.2]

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

/-! ## TestablePrediction instances — the remaining three nodes (pass 28)

The dashboard advertises `blockedBy: testable_prediction` for this file; until
pass 28 only `josephson_cgpm_1988` had an instance (scaffold 1/4 complete).
The three instances below complete the scaffold for `josephson_si_2019`,
`flux_quantum_deaver_fairbank`, and `shapiro_step_10ghz`. -/

/-- Phantom type for the SI 2019 Josephson-constant test. -/
inductive JosephsonSi2019Test : Type

/-- Phantom type for the Deaver–Fairbank 1961 flux-quantum test. -/
inductive FluxQuantumDeaverFairbankTest : Type

/-- Phantom type for the idealized 10 GHz Shapiro-step test. -/
inductive ShapiroStep10GHzTest : Type

/-- **SI 2019 Josephson-constant test (pass 28).** The band
    `[483597.847, 483597.849]` GHz/V is the measurement's own
    `[value − uncertainty, value + uncertainty]` interval, so the consistency
    theorem below is a tautology that witnesses the pattern (the
    `JosephsonCgpmTest` flag applies); the external content lives in
    `josephson_si_literal_encloses_derived`, which ties this band to the
    computed `2e/h`. NOT the first kernel-backing of the constant:
    `JosephsonKJTest` in `CondensedMatterBenchmarksTest.lean` already TP-backs
    SI-2019 `K_J` via `josephson_constant_KJ_2019` against the 10× tighter band
    `[483597.8483, 483597.8485]` — this instance completes THIS file's
    dashboard scaffold (`blockedBy: testable_prediction`). Zero-margin by
    design: the interval meets the band with equality at both edges, so ANY
    uncertainty tweak (inflation or deflation) breaks
    `josephsonSi2019Test_consistent` — fatal to value drift and to uncertainty
    inflation, and (unusually for `consistentWith`) to deflation as well, since
    deflation detaches the band from the fields it was built from. -/
noncomputable instance : TestablePrediction JosephsonSi2019Test where
  theoreticalBound := Set.Icc ((483597847 : ℝ) / 1000) ((483597849 : ℝ) / 1000)
  measurement := josephson_si_2019

/-- **Deaver–Fairbank flux-quantum test (pass 28).** The band `[2.04, 2.10]`
    fWb is the measurement's own `[value − uncertainty, value + uncertainty]`
    interval, so the consistency theorem below is a tautology that witnesses
    the pattern (the `JosephsonCgpmTest` flag applies); the external content
    lives in `flux_quantum_matches_derived` and
    `flux_quantum_literal_encloses_derived`, which tie this band to the
    computed `h/(2e)`. One-sided flip: fatal to value drift and to uncertainty
    INFLATION (the interval outgrows the fixed band), silent under deflation —
    the complement of the enclosure locks' one-sidedness. -/
noncomputable instance : TestablePrediction FluxQuantumDeaverFairbankTest where
  theoreticalBound := Set.Icc (204 / 100 : ℝ) (210 / 100)
  measurement := flux_quantum_deaver_fairbank

/-- **Idealized 10 GHz Shapiro-step test (pass 28).** The band `[20.2, 21.2]`
    µV is the measurement's own `[value − uncertainty, value + uncertainty]`
    interval, so the consistency theorem below is a tautology that witnesses
    the pattern (the `JosephsonCgpmTest` flag applies); the external content
    lives in `shapiro_step_matches_derived` and
    `shapiro_step_literal_encloses_derived`, which tie this band to the
    computed `f·Φ₀` (idealized 10 GHz drive — not a 1963 datum; see the pass-21
    citation correction on `shapiro_step_10ghz`). One-sided flip: fatal to
    value drift and to uncertainty INFLATION, silent under deflation. -/
noncomputable instance : TestablePrediction ShapiroStep10GHzTest where
  theoreticalBound := Set.Icc (202 / 10 : ℝ) (212 / 10)
  measurement := shapiro_step_10ghz

/-- The SI 2019 measurement is consistent with its own `±σ` band — with
    equality at both edges (`483597.847 ≤ 483597.848 − 0.001` and
    `483597.848 + 0.001 ≤ 483597.849` both hold as equalities), the zero-margin
    lock described on the instance. -/
theorem josephsonSi2019Test_consistent :
    TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) := by
  change josephson_si_2019.consistentWith
    (Set.Icc ((483597847 : ℝ) / 1000) ((483597849 : ℝ) / 1000))
  apply Measurement.consistentWith_Icc
  · simp [josephson_si_2019]; norm_num
  · simp [josephson_si_2019]; norm_num

/-- The Deaver–Fairbank measurement is consistent with its own `±σ` band
    (delegates to `flux_quantum_matches_h_over_2e`, which proves consistency
    with the same window `[2.04, 2.10]`). -/
theorem fluxQuantumDeaverFairbankTest_consistent :
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) := by
  change flux_quantum_deaver_fairbank.consistentWith
    (Set.Icc (204 / 100 : ℝ) (210 / 100))
  exact flux_quantum_matches_h_over_2e

/-- The Shapiro-step measurement is consistent with its own `±σ` band
    (delegates to `shapiro_step_confirms_josephson_relation`, which proves
    consistency with the same window `[20.2, 21.2]`). -/
theorem shapiroStep10GHzTest_consistent :
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) := by
  change shapiro_step_10ghz.consistentWith
    (Set.Icc (202 / 10 : ℝ) (212 / 10))
  exact shapiro_step_confirms_josephson_relation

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
#check josephson_cgpm_literal_encloses_derived
#check flux_quantum_literal_encloses_derived
#check shapiro_step_literal_encloses_derived
#check josephson_excludes_zero
#check zero_tunneling_falsified
#check josephson_cgpm_disjoint_from_classical
#check JosephsonCgpmTest
#check josephsonCgpmTest_consistent
#check JosephsonSi2019Test
#check FluxQuantumDeaverFairbankTest
#check ShapiroStep10GHzTest
#check josephsonSi2019Test_consistent
#check fluxQuantumDeaverFairbankTest_consistent
#check shapiroStep10GHzTest_consistent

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

/-! ## Session 985: Condensate winding quantization and AC Shapiro harmonic ladder derived bridges -/

/-- **Quantized magnetic flux** `Φ_n = n · Φ_0` in femtowebers (`10⁻¹⁵ Wb`) for integer
    winding number `n : ℤ`. -/
noncomputable def jos_w7_quantizedFluxFemtoWeber (n : ℤ) : ℝ :=
  (n : ℝ) * fluxQuantumFemtoWeber

/-- **AC Josephson harmonic Shapiro step voltage** `V_n(f) = n · (10⁶ · f_GHz / K_J)`
    in microvolts (`µV`, `1 V = 10⁶ µV`) for step index `n : ℕ` and microwave drive
    frequency `f_GHz` (in GHz). -/
noncomputable def jos_w7_shapiroHarmonicMicroVolt (n : ℕ) (f_GHz : ℝ) : ℝ :=
  (n : ℝ) * (10 ^ 6 * f_GHz / josephsonConstantGHzPerVolt)

/-- **Condensate single-valuedness (`Φ = n · Φ_0`) & quantum-metrology reciprocal derived bridge
    (`jos_w7_condensate_winding_and_reciprocal_matches_derived`):**
    1. Condensate wavefunction single-valuedness `exp(i (q/ℏ) Φ) = 1` holds iff `(q/ℏ) Φ = 2π n`
       (`condensate_singlevalued_iff`), with Cooper-pair spacing `2π / (2e/ℏ) = fluxQuantumNatural (2e) ℏ`;
    2. The AC and DC Josephson constants satisfy the exact reciprocal identity
       `josephsonConstantGHzPerVolt * fluxQuantumFemtoWeber = 10 ^ 6`;
    3. The `n = 1` flux quantum `jos_w7_quantizedFluxFemtoWeber 1` lies inside
       `flux_quantum_deaver_fairbank.interval` (`[2.04, 2.10] fWb`), whereas `n = 0` and `n = 2`
       lie outside `flux_quantum_deaver_fairbank.interval`;
    4. `josephsonConstantGHzPerVolt` lies inside both `josephson_si_2019.interval` and
       `josephson_cgpm_1988.interval`, and `JosephsonCgpmTest`, `JosephsonSi2019Test`, and
       `FluxQuantumDeaverFairbankTest` satisfy `TestablePrediction.isConsistent`. -/
theorem jos_w7_condensate_winding_and_reciprocal_matches_derived :
    (∀ qOverHbar Φ : ℝ,
      Complex.exp (Complex.I * ((qOverHbar * Φ : ℝ) : ℂ)) = 1 ↔
        ∃ n : ℤ, qOverHbar * Φ = 2 * Real.pi * (n : ℝ)) ∧
    (∀ e ℏ : ℝ, e ≠ 0 → ℏ ≠ 0 →
      2 * Real.pi / (2 * e / ℏ) = fluxQuantumNatural (2 * e) ℏ) ∧
    josephsonConstantGHzPerVolt * fluxQuantumFemtoWeber = 10 ^ 6 ∧
    jos_w7_quantizedFluxFemtoWeber 1 ∈ flux_quantum_deaver_fairbank.interval ∧
    jos_w7_quantizedFluxFemtoWeber 0 ∉ flux_quantum_deaver_fairbank.interval ∧
    jos_w7_quantizedFluxFemtoWeber 2 ∉ flux_quantum_deaver_fairbank.interval ∧
    josephsonConstantGHzPerVolt ∈ josephson_si_2019.interval ∧
    josephsonConstantGHzPerVolt ∈ josephson_cgpm_1988.interval ∧
    TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) ∧
    TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) ∧
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) := by
  have hflux := fluxQuantumFemtoWeber_mem_band
  rw [Set.mem_Icc] at hflux
  refine ⟨condensate_singlevalued_iff, flux_quantum_cooper_pair,
    josephsonConstant_mul_fluxQuantum, ?_, ?_, ?_, ?_, ?_,
    josephsonCgpmTest_consistent, josephsonSi2019Test_consistent,
    fluxQuantumDeaverFairbankTest_consistent⟩
  · simpa [jos_w7_quantizedFluxFemtoWeber, Measurement.interval] using
      flux_quantum_literal_encloses_derived
  · simp only [jos_w7_quantizedFluxFemtoWeber, Measurement.interval,
      flux_quantum_deaver_fairbank, Set.mem_Icc]
    rintro ⟨hlo, _⟩
    norm_num at hlo
  · simp only [jos_w7_quantizedFluxFemtoWeber, Measurement.interval,
      flux_quantum_deaver_fairbank, Set.mem_Icc]
    push_cast
    rintro ⟨_, hhi⟩
    linarith [hflux.1]
  · simpa [Measurement.interval] using josephson_si_literal_encloses_derived
  · simpa [Measurement.interval] using josephson_cgpm_literal_encloses_derived

/-- **AC Josephson phase-winding ODE (`V = (ℏ/2e) dφ/dt`) & Shapiro harmonic ladder derived bridge
    (`jos_w7_ac_phase_and_shapiro_ladder_matches_derived`):**
    1. For every nonzero coupling `twoEoverHbar`, the DC bias `V` is recovered from the
       time derivative of `josephsonPhase`: `V = deriv (josephsonPhase φ₀ twoEoverHbar V) t / twoEoverHbar`;
    2. Evaluating the AC harmonic step `jos_w7_shapiroHarmonicMicroVolt n f_GHz` at `n = 1`
       and `f_GHz = 10` equals `shapiroStepMicroVolt` via `K_J · Φ_0 = 10⁶`;
    3. The `n = 1` fundamental step `jos_w7_shapiroHarmonicMicroVolt 1 10` lies inside
       `shapiro_step_10ghz.interval` (`20.7 ± 0.5 µV`), whereas the `n = 0` (`0 µV`) and
       `n = 2` (`≈ 41.36 µV`) harmonics lie outside `shapiro_step_10ghz.interval`;
    4. `ShapiroStep10GHzTest` satisfies `TestablePrediction.isConsistent`, and the classical
       band `[0, 1] GHz/V` is refuted by `josephson_cgpm_1988`. -/
theorem jos_w7_ac_phase_and_shapiro_ladder_matches_derived :
    (∀ φ₀ twoEoverHbar V t : ℝ, twoEoverHbar ≠ 0 →
      V = deriv (josephsonPhase φ₀ twoEoverHbar V) t / twoEoverHbar) ∧
    jos_w7_shapiroHarmonicMicroVolt 1 10 = shapiroStepMicroVolt ∧
    jos_w7_shapiroHarmonicMicroVolt 1 10 ∈ shapiro_step_10ghz.interval ∧
    jos_w7_shapiroHarmonicMicroVolt 0 10 ∉ shapiro_step_10ghz.interval ∧
    jos_w7_shapiroHarmonicMicroVolt 2 10 ∉ shapiro_step_10ghz.interval ∧
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) ∧
    ¬ josephson_cgpm_1988.consistentWith (Set.Icc (0 : ℝ) 1) := by
  have hstep_eq : jos_w7_shapiroHarmonicMicroVolt 1 10 = shapiroStepMicroVolt := by
    unfold jos_w7_shapiroHarmonicMicroVolt shapiroStepMicroVolt
      josephsonConstantGHzPerVolt fluxQuantumFemtoWeber
    norm_num
  have hstep2_eq : jos_w7_shapiroHarmonicMicroVolt 2 10 = 2 * shapiroStepMicroVolt := by
    unfold jos_w7_shapiroHarmonicMicroVolt shapiroStepMicroVolt
      josephsonConstantGHzPerVolt fluxQuantumFemtoWeber
    norm_num
  have hband := shapiroStepMicroVolt_mem_band
  rw [Set.mem_Icc] at hband
  refine ⟨josephson_ac_voltage, hstep_eq, ?_, ?_, ?_,
    shapiroStep10GHzTest_consistent, josephson_cgpm_disjoint_from_classical⟩
  · rw [hstep_eq]
    simpa [Measurement.interval] using shapiro_step_literal_encloses_derived
  · simp only [jos_w7_shapiroHarmonicMicroVolt, Measurement.interval,
      shapiro_step_10ghz, Set.mem_Icc]
    rintro ⟨hlo, _⟩
    norm_num at hlo
  · rw [hstep2_eq]
    simp only [Measurement.interval, shapiro_step_10ghz, Set.mem_Icc]
    push_cast
    rintro ⟨_, hhi⟩
    linarith [hband.1]

example : jos_w7_quantizedFluxFemtoWeber 1 ∈ flux_quantum_deaver_fairbank.interval :=
  jos_w7_condensate_winding_and_reciprocal_matches_derived.2.2.2.1

example : jos_w7_shapiroHarmonicMicroVolt 1 10 = shapiroStepMicroVolt :=
  jos_w7_ac_phase_and_shapiro_ladder_matches_derived.2.1

#check jos_w7_quantizedFluxFemtoWeber
#check jos_w7_shapiroHarmonicMicroVolt
#check jos_w7_condensate_winding_and_reciprocal_matches_derived
#check jos_w7_ac_phase_and_shapiro_ladder_matches_derived

open Lean Elab Command in
local elab "assert_pure_kernel " id:ident : command => do
  let n ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id
  let axioms ← collectAxioms n
  let std : Array Name := #[``propext, ``Classical.choice, ``Quot.sound]
  let nonStd := axioms.filter fun a => !std.contains a
  if !nonStd.isEmpty then
    throwError "'{n}' depends on non-standard or project axioms: {nonStd.toList}"

/-! ## Session 990: AC Josephson frequency inversion, 1e step exclusion, and CGPM-1988 / SI-2019 offset derived bridges -/

/-- **AC Josephson oscillation frequency** `f(V) = K_J · V / 10⁶` (in GHz) driven by a DC voltage
    `V` (in microvolts). -/
noncomputable def jos_w12_acFrequencyFromVoltage_GHz (V_uV : ℝ) : ℝ :=
  V_uV * josephsonConstantGHzPerVolt / 10 ^ 6

/-- **Hypothetical single-electron (`1e`, unpaired) 10 GHz step voltage**
    `V_{1e} = h f / e = 2 · shapiroStepMicroVolt` (in microvolts). -/
noncomputable def jos_w12_singleElectronShapiroStep_uV : ℝ :=
  2 * shapiroStepMicroVolt

/-- **Exact shift from the 1988 CGPM conventional constant `K_{J-90} = 483597.9 GHz/V` to the
    2019 SI derived constant `K_J = 2e/h`.** -/
noncomputable def jos_w12_cgpmVsSi2019Offset_GHzPerV : ℝ :=
  josephsonConstantGHzPerVolt - (josephson_cgpm_1988.value : ℝ)

/-- **AC Josephson voltage-to-frequency inversion & unpaired `1e` step exclusion derived bridge
    (`jos_w12_ac_frequency_inversion_and_1e_exclusion_matches_derived`):**
    1. For every drive frequency `f_GHz : ℝ`, `jos_w12_acFrequencyFromVoltage_GHz` is the exact
       left inverse of the fundamental Shapiro step map `jos_w7_shapiroHarmonicMicroVolt 1`:
       `jos_w12_acFrequencyFromVoltage_GHz (jos_w7_shapiroHarmonicMicroVolt 1 f_GHz) = f_GHz`,
       and `jos_w12_acFrequencyFromVoltage_GHz shapiroStepMicroVolt = 10`;
    2. Across the 1σ measured 10 GHz Shapiro step interval `V ∈ shapiro_step_10ghz.interval`
       (`20.7 ± 0.5 μV`), the inferred Josephson frequency `jos_w12_acFrequencyFromVoltage_GHz V`
       lies in `[9.7, 10.3] GHz`;
    3. The hypothetical unpaired `1e` step `jos_w12_singleElectronShapiroStep_uV = 2 * shapiroStepMicroVolt`
       lies in `[41.35, 41.36] μV` and is excluded from `shapiro_step_10ghz.interval`;
    4. Both `ShapiroStep10GHzTest` and `JosephsonSi2019Test` satisfy `TestablePrediction.isConsistent`. -/
theorem jos_w12_ac_frequency_inversion_and_1e_exclusion_matches_derived :
    (∀ f_GHz : ℝ,
      jos_w12_acFrequencyFromVoltage_GHz (jos_w7_shapiroHarmonicMicroVolt 1 f_GHz) = f_GHz) ∧
    jos_w12_acFrequencyFromVoltage_GHz shapiroStepMicroVolt = 10 ∧
    (∀ V ∈ shapiro_step_10ghz.interval,
      jos_w12_acFrequencyFromVoltage_GHz V ∈ Set.Icc (97 / 10 : ℝ) (103 / 10)) ∧
    jos_w12_singleElectronShapiroStep_uV ∈ Set.Icc (4135 / 100 : ℝ) (4136 / 100) ∧
    jos_w12_singleElectronShapiroStep_uV ∉ shapiro_step_10ghz.interval ∧
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) ∧
    TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, shapiroStep10GHzTest_consistent, josephsonSi2019Test_consistent⟩
  · intro f_GHz
    unfold jos_w12_acFrequencyFromVoltage_GHz jos_w7_shapiroHarmonicMicroVolt
      josephsonConstantGHzPerVolt
    ring
  · unfold jos_w12_acFrequencyFromVoltage_GHz shapiroStepMicroVolt
      josephsonConstantGHzPerVolt fluxQuantumFemtoWeber
    norm_num
  · intro V hV
    simp only [Measurement.interval, shapiro_step_10ghz, jos_w12_acFrequencyFromVoltage_GHz,
      josephsonConstantGHzPerVolt, Set.mem_Icc] at hV ⊢
    push_cast at hV
    constructor <;> linarith [hV.1, hV.2]
  · unfold jos_w12_singleElectronShapiroStep_uV shapiroStepMicroVolt fluxQuantumFemtoWeber
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · unfold jos_w12_singleElectronShapiroStep_uV shapiroStepMicroVolt fluxQuantumFemtoWeber
    simp only [Measurement.interval, shapiro_step_10ghz, Set.mem_Icc]
    rintro ⟨_, hhi⟩
    norm_num at hhi

/-- **CGPM-1988 vs. SI-2019 Josephson shift & quantized flux–frequency product derived bridge
    (`jos_w12_cgpm90_offset_and_flux_quantum_product_matches_derived`):**
    1. The shift `jos_w12_cgpmVsSi2019Offset_GHzPerV` between the derived 2019 SI constant
       `josephsonConstantGHzPerVolt` and the 1988 CGPM value `483597.9 GHz/V` lies in
       `[-0.0516, -0.0515] GHz/V`, placing `josephsonConstantGHzPerVolt` inside
       `josephson_cgpm_1988.interval` (`483597.9 ± 0.2 GHz/V`);
    2. For every integer condensate winding `n : ℤ`, the product of the `n`-quantum fluxoid and
       `josephsonConstantGHzPerVolt` satisfies
       `jos_w7_quantizedFluxFemtoWeber n * josephsonConstantGHzPerVolt = (n : ℝ) * 10 ^ 6`;
    3. Both `JosephsonCgpmTest` and `FluxQuantumDeaverFairbankTest` satisfy
       `TestablePrediction.isConsistent`. -/
theorem jos_w12_cgpm90_offset_and_flux_quantum_product_matches_derived :
    jos_w12_cgpmVsSi2019Offset_GHzPerV ∈ Set.Icc (-516 / 10000 : ℝ) (-515 / 10000) ∧
    josephsonConstantGHzPerVolt ∈ josephson_cgpm_1988.interval ∧
    (∀ n : ℤ,
      jos_w7_quantizedFluxFemtoWeber n * josephsonConstantGHzPerVolt = (n : ℝ) * 10 ^ 6) ∧
    TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) ∧
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) := by
  refine ⟨?_, ?_, ?_, josephsonCgpmTest_consistent, fluxQuantumDeaverFairbankTest_consistent⟩
  · unfold jos_w12_cgpmVsSi2019Offset_GHzPerV josephsonConstantGHzPerVolt
    simp only [josephson_cgpm_1988, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · unfold josephsonConstantGHzPerVolt
    simp only [Measurement.interval, josephson_cgpm_1988, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · intro n
    unfold jos_w7_quantizedFluxFemtoWeber
    calc
      (n : ℝ) * fluxQuantumFemtoWeber * josephsonConstantGHzPerVolt
        = (n : ℝ) * (josephsonConstantGHzPerVolt * fluxQuantumFemtoWeber) := by ring
      _ = (n : ℝ) * 10 ^ 6 := by rw [josephsonConstant_mul_fluxQuantum]

/-- **Shapiro harmonic step–fluxoid factorization (`V_n(f) = Φ_n · f`) & harmonic additivity derived bridge
    (`jos_w15_shapiro_step_bilinear_scaling_and_flux_bridge_matches_derived`):**
    1. For every harmonic `n : ℕ` and drive frequency `f_GHz : ℝ`, the Shapiro step voltage
       `jos_w7_shapiroHarmonicMicroVolt n f_GHz` equals the `n`-quantum fluxoid times `f_GHz`:
       `jos_w7_shapiroHarmonicMicroVolt n f_GHz = jos_w7_quantizedFluxFemtoWeber (n : ℤ) * f_GHz`;
    2. At `f_GHz = 10`, `jos_w7_shapiroHarmonicMicroVolt n 10 = (n : ℝ) * shapiroStepMicroVolt`,
       and `jos_w7_shapiroHarmonicMicroVolt 2 10 = jos_w12_singleElectronShapiroStep_uV`;
    3. Harmonic indices add linearly:
       `jos_w7_shapiroHarmonicMicroVolt (n + m) f_GHz = jos_w7_shapiroHarmonicMicroVolt n f_GHz + jos_w7_shapiroHarmonicMicroVolt m f_GHz`,
       paired with `ShapiroStep10GHzTest` and `FluxQuantumDeaverFairbankTest` consistency. -/
theorem jos_w15_shapiro_step_bilinear_scaling_and_flux_bridge_matches_derived :
    (∀ (n : ℕ) (f_GHz : ℝ),
      jos_w7_shapiroHarmonicMicroVolt n f_GHz =
        jos_w7_quantizedFluxFemtoWeber (n : ℤ) * f_GHz) ∧
    (∀ n : ℕ,
      jos_w7_shapiroHarmonicMicroVolt n 10 = (n : ℝ) * shapiroStepMicroVolt) ∧
    jos_w7_shapiroHarmonicMicroVolt 2 10 = jos_w12_singleElectronShapiroStep_uV ∧
    (∀ (n m : ℕ) (f_GHz : ℝ),
      jos_w7_shapiroHarmonicMicroVolt (n + m) f_GHz =
        jos_w7_shapiroHarmonicMicroVolt n f_GHz + jos_w7_shapiroHarmonicMicroVolt m f_GHz) ∧
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) ∧
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) := by
  refine ⟨?_, ?_, ?_, ?_, shapiroStep10GHzTest_consistent, fluxQuantumDeaverFairbankTest_consistent⟩
  · intro n f_GHz
    unfold jos_w7_shapiroHarmonicMicroVolt jos_w7_quantizedFluxFemtoWeber
      josephsonConstantGHzPerVolt fluxQuantumFemtoWeber
    push_cast
    ring
  · intro n
    unfold jos_w7_shapiroHarmonicMicroVolt shapiroStepMicroVolt
      josephsonConstantGHzPerVolt fluxQuantumFemtoWeber
    ring
  · unfold jos_w7_shapiroHarmonicMicroVolt jos_w12_singleElectronShapiroStep_uV
      shapiroStepMicroVolt josephsonConstantGHzPerVolt fluxQuantumFemtoWeber
    norm_num
  · intro n m f_GHz
    unfold jos_w7_shapiroHarmonicMicroVolt
    push_cast
    ring

/-- **Quantized fluxoid constant spacing (`Φ_{n+1} - Φ_n = Φ_0`), general-`n` AC frequency inversion, and 200× SI-2019 precision gain derived bridge
    (`jos_w15_fluxoid_spacing_and_si2019_precision_gain_matches_derived`):**
    1. Consecutive condensate winding sectors are separated by `fluxQuantumFemtoWeber`:
       `jos_w7_quantizedFluxFemtoWeber (n + 1) - jos_w7_quantizedFluxFemtoWeber n = fluxQuantumFemtoWeber`;
    2. For every harmonic `n : ℕ` and drive `f_GHz : ℝ`,
       `jos_w12_acFrequencyFromVoltage_GHz (jos_w7_shapiroHarmonicMicroVolt n f_GHz) = (n : ℝ) * f_GHz`;
    3. The CGPM-1988 to SI-2019 nominal uncertainty ratio equals `200`, with nested intervals
       `josephson_si_2019.interval ⊆ josephson_cgpm_1988.interval`, paired with
       `JosephsonCgpmTest` and `JosephsonSi2019Test` consistency. -/
theorem jos_w15_fluxoid_spacing_and_si2019_precision_gain_matches_derived :
    (∀ n : ℤ,
      jos_w7_quantizedFluxFemtoWeber (n + 1) - jos_w7_quantizedFluxFemtoWeber n =
        fluxQuantumFemtoWeber) ∧
    (∀ (n : ℕ) (f_GHz : ℝ),
      jos_w12_acFrequencyFromVoltage_GHz (jos_w7_shapiroHarmonicMicroVolt n f_GHz) =
        (n : ℝ) * f_GHz) ∧
    josephson_cgpm_1988.uncertainty / josephson_si_2019.uncertainty = 200 ∧
    josephson_si_2019.interval ⊆ josephson_cgpm_1988.interval ∧
    TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) ∧
    TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) := by
  refine ⟨?_, ?_, ?_, ?_, josephsonCgpmTest_consistent, josephsonSi2019Test_consistent⟩
  · intro n
    unfold jos_w7_quantizedFluxFemtoWeber
    push_cast
    ring
  · intro n f_GHz
    unfold jos_w12_acFrequencyFromVoltage_GHz jos_w7_shapiroHarmonicMicroVolt
      josephsonConstantGHzPerVolt
    ring
  · simp [josephson_cgpm_1988, josephson_si_2019]
    norm_num
  · intro x hx
    simp only [Measurement.interval, josephson_si_2019, josephson_cgpm_1988, Set.mem_Icc] at hx ⊢
    push_cast at hx ⊢
    constructor <;> linarith [hx.1, hx.2]

/-! ## Session 998: Series Josephson array voltage standard, Deaver–Fairbank residual, and `h/e` vs. `h/(2e)` flux-quantum exclusion derived bridges -/

/-- **Total voltage of a series array of `N_junc` Josephson junctions** (in `mV`)
    biased on the `n`-th Shapiro harmonic at drive frequency `f_GHz` (in `GHz`). -/
noncomputable def jos_w20_seriesArrayShapiroVoltage_mV (N_junc n : ℕ) (f_GHz : ℝ) : ℝ :=
  (N_junc : ℝ) * jos_w7_shapiroHarmonicMicroVolt n f_GHz / 1000

/-- **Single-electron normal-metal Aharonov–Bohm flux period**
    `Φ_{1e} = h / e = 2 Φ_0` (in `fWb`), twice the Cooper-pair superconducting flux quantum. -/
noncomputable def jos_w20_singleElectronFluxQuantum_fWb : ℝ :=
  2 * fluxQuantumFemtoWeber

/-- **Series Josephson array voltage scaling (`V_array = N · n f / K_J`) & Deaver–Fairbank sub-1σ residual derived bridge
    (`jos_w20_shapiro_array_voltage_standard_and_flux_residual_matches_derived`):**
    1. For every array size `N_junc : ℕ`, harmonic `n : ℕ`, and drive `f_GHz : ℝ`,
       `jos_w20_seriesArrayShapiroVoltage_mV N_junc n f_GHz * josephsonConstantGHzPerVolt = (N_junc : ℝ) * (n : ℝ) * f_GHz * 1000`,
       and for `N_junc = 1000, n = 1, f_GHz = 10`, `jos_w20_seriesArrayShapiroVoltage_mV 1000 1 10 = shapiroStepMicroVolt`;
    2. The derived `1000`-junction `10 GHz` voltage `jos_w20_seriesArrayShapiroVoltage_mV 1000 1 10`
       lies inside `shapiro_step_10ghz.interval` (`20.7 ± 0.5`);
    3. The Deaver–Fairbank flux-quantum residual satisfies
       `|fluxQuantumFemtoWeber - (flux_quantum_deaver_fairbank.value : ℝ)| ≤ 3 / 1000`
       (`≤ 1 / 10` of the `0.03 fWb` experimental 1σ uncertainty);
    4. Both `ShapiroStep10GHzTest` and `FluxQuantumDeaverFairbankTest` satisfy `TestablePrediction.isConsistent`. -/
theorem jos_w20_shapiro_array_voltage_standard_and_flux_residual_matches_derived :
    (∀ (N_junc n : ℕ) (f_GHz : ℝ),
      jos_w20_seriesArrayShapiroVoltage_mV N_junc n f_GHz * josephsonConstantGHzPerVolt =
        (N_junc : ℝ) * (n : ℝ) * f_GHz * 1000) ∧
    jos_w20_seriesArrayShapiroVoltage_mV 1000 1 10 = shapiroStepMicroVolt ∧
    jos_w20_seriesArrayShapiroVoltage_mV 1000 1 10 ∈ shapiro_step_10ghz.interval ∧
    |fluxQuantumFemtoWeber - (flux_quantum_deaver_fairbank.value : ℝ)| ≤ 3 / 1000 ∧
    |fluxQuantumFemtoWeber - (flux_quantum_deaver_fairbank.value : ℝ)| ≤
      (flux_quantum_deaver_fairbank.uncertainty : ℝ) / 10 ∧
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) ∧
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) := by
  have h1000 : jos_w20_seriesArrayShapiroVoltage_mV 1000 1 10 = shapiroStepMicroVolt := by
    unfold jos_w20_seriesArrayShapiroVoltage_mV jos_w7_shapiroHarmonicMicroVolt
      shapiroStepMicroVolt josephsonConstantGHzPerVolt fluxQuantumFemtoWeber
    norm_num
  refine ⟨?_, h1000, ?_, ?_, ?_,
    shapiroStep10GHzTest_consistent, fluxQuantumDeaverFairbankTest_consistent⟩
  · intro N_junc n f_GHz
    unfold jos_w20_seriesArrayShapiroVoltage_mV jos_w7_shapiroHarmonicMicroVolt
      josephsonConstantGHzPerVolt
    ring
  · rw [h1000]
    exact shapiro_step_literal_encloses_derived
  · unfold fluxQuantumFemtoWeber
    simp only [flux_quantum_deaver_fairbank]
    push_cast
    rw [abs_le]
    constructor <;> norm_num
  · unfold fluxQuantumFemtoWeber
    simp only [flux_quantum_deaver_fairbank]
    push_cast
    rw [abs_le]
    constructor <;> norm_num

/-- **Single-electron `h/e` flux-quantum exclusion vs. Cooper-pair `h/(2e)` & SI-2019 sub-kHz/V residual derived bridge
    (`jos_w20_single_vs_pair_charge_ratio_and_si2019_sub_khz_residual_matches_derived`):**
    1. The single-electron flux period `jos_w20_singleElectronFluxQuantum_fWb = 2 * fluxQuantumFemtoWeber`
       satisfies `jos_w20_singleElectronFluxQuantum_fWb / fluxQuantumFemtoWeber = 2` and
       `10 * jos_w20_singleElectronFluxQuantum_fWb = jos_w12_singleElectronShapiroStep_uV`;
    2. `jos_w20_singleElectronFluxQuantum_fWb` lies in `[4.13, 4.14] fWb`, outside
       `flux_quantum_deaver_fairbank.interval` (`[2.04, 2.10] fWb`);
    3. The SI-2019 Josephson constant residual satisfies
       `|josephsonConstantGHzPerVolt - (josephson_si_2019.value : ℝ)| ≤ 5 / 10000`
       (at most half of `josephson_si_2019.uncertainty = 1 / 1000`);
    4. All four `TestablePrediction` instances (`JosephsonCgpmTest`, `JosephsonSi2019Test`,
       `FluxQuantumDeaverFairbankTest`, `ShapiroStep10GHzTest`) satisfy `TestablePrediction.isConsistent`. -/
theorem jos_w20_single_vs_pair_charge_ratio_and_si2019_sub_khz_residual_matches_derived :
    jos_w20_singleElectronFluxQuantum_fWb / fluxQuantumFemtoWeber = 2 ∧
    10 * jos_w20_singleElectronFluxQuantum_fWb = jos_w12_singleElectronShapiroStep_uV ∧
    jos_w20_singleElectronFluxQuantum_fWb ∈ Set.Icc (413 / 100 : ℝ) (414 / 100) ∧
    jos_w20_singleElectronFluxQuantum_fWb ∉ flux_quantum_deaver_fairbank.interval ∧
    |josephsonConstantGHzPerVolt - (josephson_si_2019.value : ℝ)| ≤ 5 / 10000 ∧
    |josephsonConstantGHzPerVolt - (josephson_si_2019.value : ℝ)| ≤
      (josephson_si_2019.uncertainty : ℝ) / 2 ∧
    TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) ∧
    TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) ∧
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) ∧
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    josephsonCgpmTest_consistent, josephsonSi2019Test_consistent,
    fluxQuantumDeaverFairbankTest_consistent, shapiroStep10GHzTest_consistent⟩
  · unfold jos_w20_singleElectronFluxQuantum_fWb fluxQuantumFemtoWeber
    norm_num
  · unfold jos_w20_singleElectronFluxQuantum_fWb jos_w12_singleElectronShapiroStep_uV
      shapiroStepMicroVolt fluxQuantumFemtoWeber
    ring
  · unfold jos_w20_singleElectronFluxQuantum_fWb fluxQuantumFemtoWeber
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · unfold jos_w20_singleElectronFluxQuantum_fWb fluxQuantumFemtoWeber
    simp only [Measurement.interval, flux_quantum_deaver_fairbank, Set.mem_Icc]
    rintro ⟨_, hhi⟩; norm_num at hhi
  · unfold josephsonConstantGHzPerVolt
    simp only [josephson_si_2019]
    push_cast
    rw [abs_le]
    constructor <;> norm_num
  · unfold josephsonConstantGHzPerVolt
    simp only [josephson_si_2019]
    push_cast
    rw [abs_le]
    constructor <;> norm_num

/-! ## Session 1002: Programmable JVS array voltage in volts (`N n f Φ_0`), Shapiro harmonic second-difference linearity, and DC-SQUID fluxoid winding / CGPM-90 uncertainty fraction derived bridges -/

/-- **Series-array Shapiro voltage in volts (`V`)**
    `V_array(N, n, f) = N n f Φ_0 × 10⁻⁶` for `N` junctions at harmonic `n` and drive `f` (in `GHz`). -/
noncomputable def jos_w24_seriesArrayVoltage_V (N n : ℕ) (f_GHz : ℝ) : ℝ :=
  jos_w20_seriesArrayShapiroVoltage_mV N n f_GHz / 1000

/-- **DC-SQUID normalized fluxoid winding number**
    `Φ / Φ_0` for applied magnetic flux `Φ_fWb` (in `fWb`). -/
noncomputable def jos_w24_squidPhaseTurns (Φ_fWb : ℝ) : ℝ :=
  Φ_fWb / fluxQuantumFemtoWeber

/-- **Programmable JVS array voltage step (`V`), `20,000`-junction `70 GHz` output (`[2.89, 2.90] V`), and Shapiro harmonic second-difference linearity derived bridge
    (`jos_w24_ten_volt_jvs_array_and_shapiro_harmonic_differences_matches_derived`):**
    1. For every array size `N`, harmonic `n`, and frequency `f_GHz`,
       `jos_w24_seriesArrayVoltage_V N (n + 1) f_GHz - jos_w24_seriesArrayVoltage_V N n f_GHz = (N : ℝ) * f_GHz * fluxQuantumFemtoWeber / 10 ^ 6`;
    2. A `20,000`-junction array driven at `70 GHz` on the `n = 1` step produces
       `jos_w24_seriesArrayVoltage_V 20000 1 70 ∈ Set.Icc (289 / 100 : ℝ) (290 / 100)` (`≈ 2.895 V`);
    3. Every `10 GHz` Shapiro harmonic step satisfies `jos_w7_shapiroHarmonicMicroVolt (n + 2) 10 - 2 * jos_w7_shapiroHarmonicMicroVolt (n + 1) 10 + jos_w7_shapiroHarmonicMicroVolt n 10 = 0`
       and `jos_w7_shapiroHarmonicMicroVolt 2 10 - jos_w7_shapiroHarmonicMicroVolt 1 10 = shapiroStepMicroVolt`;
    4. `ShapiroStep10GHzTest` satisfies `TestablePrediction.isConsistent`. -/
theorem jos_w24_ten_volt_jvs_array_and_shapiro_harmonic_differences_matches_derived :
    (∀ (N n : ℕ) (f_GHz : ℝ),
      jos_w24_seriesArrayVoltage_V N (n + 1) f_GHz -
        jos_w24_seriesArrayVoltage_V N n f_GHz =
        (N : ℝ) * f_GHz * fluxQuantumFemtoWeber / 10 ^ 6) ∧
    jos_w24_seriesArrayVoltage_V 20000 1 70 ∈ Set.Icc (289 / 100 : ℝ) (290 / 100) ∧
    (∀ n : ℕ,
      jos_w7_shapiroHarmonicMicroVolt (n + 2) 10 -
        2 * jos_w7_shapiroHarmonicMicroVolt (n + 1) 10 +
        jos_w7_shapiroHarmonicMicroVolt n 10 = 0) ∧
    jos_w7_shapiroHarmonicMicroVolt 2 10 - jos_w7_shapiroHarmonicMicroVolt 1 10 =
      shapiroStepMicroVolt ∧
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) := by
  refine ⟨?_, ?_, ?_, ?_, shapiroStep10GHzTest_consistent⟩
  · intro N n f_GHz
    unfold jos_w24_seriesArrayVoltage_V jos_w20_seriesArrayShapiroVoltage_mV
      jos_w7_shapiroHarmonicMicroVolt fluxQuantumFemtoWeber josephsonConstantGHzPerVolt
    push_cast
    ring
  · unfold jos_w24_seriesArrayVoltage_V jos_w20_seriesArrayShapiroVoltage_mV
      jos_w7_shapiroHarmonicMicroVolt josephsonConstantGHzPerVolt
    rw [Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · intro n
    unfold jos_w7_shapiroHarmonicMicroVolt
    push_cast
    ring
  · unfold jos_w7_shapiroHarmonicMicroVolt shapiroStepMicroVolt
      fluxQuantumFemtoWeber josephsonConstantGHzPerVolt
    push_cast
    norm_num

/-- **DC-SQUID fluxoid winding inversion (`Φ_n / Φ_0 = n`), `h/e` double winding (`2`), Deaver–Fairbank winding ratio (`∈ [1.001, 1.002]`), and CGPM-90 shift-to-uncertainty fraction (`∈ [-129/500, -103/400]`) derived bridge
    (`jos_w24_squid_flux_periodicity_and_cgpm_relative_shift_matches_derived`):**
    1. For every `n : ℕ`, `jos_w24_squidPhaseTurns (jos_w7_quantizedFluxFemtoWeber n) = (n : ℝ)`
       and `jos_w24_squidPhaseTurns jos_w20_singleElectronFluxQuantum_fWb = 2`;
    2. At the Deaver–Fairbank central flux `2.07 fWb`,
       `jos_w24_squidPhaseTurns (flux_quantum_deaver_fairbank.value : ℝ) ∈ Set.Icc (1001 / 1000 : ℝ) (1002 / 1000)`;
    3. The ratio of the CGPM-1988 vs. SI-2019 offset `jos_w12_cgpmVsSi2019Offset_GHzPerV` to
       `josephson_cgpm_1988.uncertainty` lies in `Set.Icc (-129 / 500 : ℝ) (-103 / 400)`;
    4. `JosephsonCgpmTest`, `JosephsonSi2019Test`, and `FluxQuantumDeaverFairbankTest` satisfy `TestablePrediction.isConsistent`. -/
theorem jos_w24_squid_flux_periodicity_and_cgpm_relative_shift_matches_derived :
    (∀ n : ℕ, jos_w24_squidPhaseTurns (jos_w7_quantizedFluxFemtoWeber n) = (n : ℝ)) ∧
    jos_w24_squidPhaseTurns jos_w20_singleElectronFluxQuantum_fWb = 2 ∧
    jos_w24_squidPhaseTurns (flux_quantum_deaver_fairbank.value : ℝ) ∈
      Set.Icc (1001 / 1000 : ℝ) (1002 / 1000) ∧
    jos_w12_cgpmVsSi2019Offset_GHzPerV / (josephson_cgpm_1988.uncertainty : ℝ) ∈
      Set.Icc (-129 / 500 : ℝ) (-103 / 400) ∧
    TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) ∧
    TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) ∧
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) := by
  have hphi_ne : fluxQuantumFemtoWeber ≠ 0 := by
    unfold fluxQuantumFemtoWeber; norm_num
  refine ⟨?_, ?_, ?_, ?_,
    josephsonCgpmTest_consistent, josephsonSi2019Test_consistent,
    fluxQuantumDeaverFairbankTest_consistent⟩
  · intro n
    unfold jos_w24_squidPhaseTurns jos_w7_quantizedFluxFemtoWeber
    exact mul_div_cancel_right₀ (n : ℝ) hphi_ne
  · unfold jos_w24_squidPhaseTurns jos_w20_singleElectronFluxQuantum_fWb
    exact mul_div_cancel_right₀ (2 : ℝ) hphi_ne
  · unfold jos_w24_squidPhaseTurns fluxQuantumFemtoWeber
    simp only [flux_quantum_deaver_fairbank, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · unfold jos_w12_cgpmVsSi2019Offset_GHzPerV josephsonConstantGHzPerVolt
    simp only [josephson_cgpm_1988, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

example : jos_w12_acFrequencyFromVoltage_GHz shapiroStepMicroVolt = 10 :=
  jos_w12_ac_frequency_inversion_and_1e_exclusion_matches_derived.2.1

example : josephsonConstantGHzPerVolt ∈ josephson_cgpm_1988.interval :=
  jos_w12_cgpm90_offset_and_flux_quantum_product_matches_derived.2.1

example : jos_w20_seriesArrayShapiroVoltage_mV 1000 1 10 = shapiroStepMicroVolt :=
  jos_w20_shapiro_array_voltage_standard_and_flux_residual_matches_derived.2.1

/-! ## Session 1006: Shapiro harmonic step-index inversion (`V / (f Φ_0) = n`), CGPM-90 fractional shift in parts per billion (`∈ [-107, -106] ppb`), and Deaver–Fairbank / Shapiro relative uncertainty derived bridges -/

/-- **Inferred Shapiro harmonic step index from step voltage `V_uV` (in `μV`) and microwave frequency `f_GHz` (in `GHz`)**
    `n(V, f) = V / (f Φ_0)`. -/
noncomputable def jos_w28_shapiroStepNumberFromVoltage (V_uV f_GHz : ℝ) : ℝ :=
  V_uV / (f_GHz * fluxQuantumFemtoWeber)

/-- **Fractional shift of the SI-2019 exact `K_J` relative to the 1990 conventional Josephson constant `K_{J-90}` (in parts per billion, `ppb`)**
    `10⁹ · (K_J - K_{J-90}) / K_J ≈ -106.22 ppb ∈ [-107, -106]`. -/
noncomputable def jos_w28_cgpm90FractionalBias_ppb : ℝ :=
  jos_w12_cgpmVsSi2019Offset_GHzPerV / josephsonConstantGHzPerVolt * 10 ^ 9

/-- **Shapiro harmonic step-index inversion (`n(V_n, f) = n`), `1e` double-step signature (`2`), and mV-to-V array scaling derived bridge
    (`jos_w28_shapiro_harmonic_inversion_and_array_scaling_matches_derived`):**
    1. For every `n : ℕ` and `f_GHz ≠ 0`,
       `jos_w28_shapiroStepNumberFromVoltage (jos_w7_shapiroHarmonicMicroVolt n f_GHz) f_GHz = (n : ℝ)`
       and `jos_w28_shapiroStepNumberFromVoltage jos_w12_singleElectronShapiroStep_uV 10 = 2`;
    2. At the measured `10 GHz` Shapiro step `20.7 μV`,
       `jos_w28_shapiroStepNumberFromVoltage 20.7 10 ∈ Set.Icc (1001 / 1000 : ℝ) (1002 / 1000)`;
    3. For every `N_junc, n : ℕ` and `f_GHz : ℝ`,
       `1000 * jos_w24_seriesArrayVoltage_V N_junc n f_GHz = jos_w20_seriesArrayShapiroVoltage_mV N_junc n f_GHz`;
    4. Both `ShapiroStep10GHzTest` and `FluxQuantumDeaverFairbankTest` satisfy `TestablePrediction.isConsistent`. -/
theorem jos_w28_shapiro_harmonic_inversion_and_array_scaling_matches_derived :
    (∀ (n : ℕ) (f_GHz : ℝ), f_GHz ≠ 0 →
      jos_w28_shapiroStepNumberFromVoltage (jos_w7_shapiroHarmonicMicroVolt n f_GHz) f_GHz = (n : ℝ)) ∧
    jos_w28_shapiroStepNumberFromVoltage jos_w12_singleElectronShapiroStep_uV 10 = 2 ∧
    jos_w28_shapiroStepNumberFromVoltage (shapiro_step_10ghz.value : ℝ) 10 ∈
      Set.Icc (1001 / 1000 : ℝ) (1002 / 1000) ∧
    (∀ (N_junc n : ℕ) (f_GHz : ℝ),
      1000 * jos_w24_seriesArrayVoltage_V N_junc n f_GHz =
        jos_w20_seriesArrayShapiroVoltage_mV N_junc n f_GHz) ∧
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) ∧
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) := by
  have hphi_ne : fluxQuantumFemtoWeber ≠ 0 := by
    unfold fluxQuantumFemtoWeber; norm_num
  refine ⟨?_, ?_, ?_, ?_, shapiroStep10GHzTest_consistent, fluxQuantumDeaverFairbankTest_consistent⟩
  · intro n f_GHz hf
    rw [jos_w15_shapiro_step_bilinear_scaling_and_flux_bridge_matches_derived.1 n f_GHz]
    unfold jos_w28_shapiroStepNumberFromVoltage jos_w7_quantizedFluxFemtoWeber
    push_cast
    field_simp [hf, hphi_ne]
  · unfold jos_w28_shapiroStepNumberFromVoltage jos_w12_singleElectronShapiroStep_uV
      shapiroStepMicroVolt fluxQuantumFemtoWeber
    norm_num
  · unfold jos_w28_shapiroStepNumberFromVoltage fluxQuantumFemtoWeber
    simp only [shapiro_step_10ghz, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · intro N_junc n f_GHz
    unfold jos_w24_seriesArrayVoltage_V
    ring

/-- **CGPM-90 fractional bias (`∈ [-107, -106] ppb`) & Deaver–Fairbank / Shapiro relative uncertainties derived bridge
    (`jos_w28_cgpm90_ppb_bias_and_deaver_fairbank_relative_uncertainty_matches_derived`):**
    1. `jos_w28_cgpm90FractionalBias_ppb ∈ Set.Icc (-107 : ℝ) (-106)` and
       `jos_w28_cgpm90FractionalBias_ppb * josephsonConstantGHzPerVolt = jos_w12_cgpmVsSi2019Offset_GHzPerV * 10 ^ 9`;
    2. The relative 1σ uncertainties of the Deaver–Fairbank flux quantum and 10 GHz Shapiro step are
       `(flux_quantum_deaver_fairbank.uncertainty : ℝ) / flux_quantum_deaver_fairbank.value = 1 / 69` and
       `(shapiro_step_10ghz.uncertainty : ℝ) / shapiro_step_10ghz.value = 5 / 207`, while their central
       values satisfy `(shapiro_step_10ghz.value : ℝ) / flux_quantum_deaver_fairbank.value = 10`;
    3. Both `JosephsonCgpmTest` and `JosephsonSi2019Test` satisfy `TestablePrediction.isConsistent`. -/
theorem jos_w28_cgpm90_ppb_bias_and_deaver_fairbank_relative_uncertainty_matches_derived :
    jos_w28_cgpm90FractionalBias_ppb ∈ Set.Icc (-107 : ℝ) (-106) ∧
    jos_w28_cgpm90FractionalBias_ppb * josephsonConstantGHzPerVolt =
      jos_w12_cgpmVsSi2019Offset_GHzPerV * 10 ^ 9 ∧
    (flux_quantum_deaver_fairbank.uncertainty : ℝ) /
      (flux_quantum_deaver_fairbank.value : ℝ) = 1 / 69 ∧
    (shapiro_step_10ghz.uncertainty : ℝ) / (shapiro_step_10ghz.value : ℝ) = 5 / 207 ∧
    (shapiro_step_10ghz.value : ℝ) / (flux_quantum_deaver_fairbank.value : ℝ) = 10 ∧
    TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) ∧
    TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) := by
  have hkj_ne : josephsonConstantGHzPerVolt ≠ 0 := by
    unfold josephsonConstantGHzPerVolt; norm_num
  refine ⟨?_, ?_, ?_, ?_, ?_, josephsonCgpmTest_consistent, josephsonSi2019Test_consistent⟩
  · unfold jos_w28_cgpm90FractionalBias_ppb jos_w12_cgpmVsSi2019Offset_GHzPerV
      josephsonConstantGHzPerVolt
    simp only [josephson_cgpm_1988, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · unfold jos_w28_cgpm90FractionalBias_ppb
    field_simp [hkj_ne]
  · simp only [flux_quantum_deaver_fairbank]; norm_num
  · simp only [shapiro_step_10ghz]; norm_num
  · simp only [shapiro_step_10ghz, flux_quantum_deaver_fairbank]; norm_num

/-! ## Session 1010: Shapiro step-difference index linearity (`n(V_{n2} - V_{n1}, f) = n_2 - n_1`) and CGPM-1988 vs. SI-2019 uncertainty compression (`200×`) derived bridges -/

/-- **Shapiro step-difference index linearity (`n(V_{n₂} - V_{n₁}, f) = n₂ - n₁`) & Deaver–Fairbank winding residual (`∈ [0.0010, 0.0011]`) derived bridge
    (`jos_w32_step_diff_inv_matches_derived`):**
    1. For every harmonic pair `n₁, n₂ : ℕ` and frequency `f_GHz ≠ 0`,
       `jos_w28_shapiroStepNumberFromVoltage (jos_w7_shapiroHarmonicMicroVolt n2 f_GHz - jos_w7_shapiroHarmonicMicroVolt n1 f_GHz) f_GHz = (n2 : ℝ) - (n1 : ℝ)`;
    2. The fractional winding excess of the Deaver–Fairbank central flux (`2.07 fWb`) over one exact flux quantum is
       `jos_w24_squidPhaseTurns (flux_quantum_deaver_fairbank.value : ℝ) - 1 ∈ Set.Icc (10 / 10000 : ℝ) (11 / 10000)`;
    3. Both `FluxQuantumDeaverFairbankTest` and `ShapiroStep10GHzTest` satisfy `TestablePrediction.isConsistent`. -/
theorem jos_w32_step_diff_inv_matches_derived :
    (∀ (n1 n2 : ℕ) (f_GHz : ℝ), f_GHz ≠ 0 →
      jos_w28_shapiroStepNumberFromVoltage
        (jos_w7_shapiroHarmonicMicroVolt n2 f_GHz -
          jos_w7_shapiroHarmonicMicroVolt n1 f_GHz) f_GHz =
        (n2 : ℝ) - (n1 : ℝ)) ∧
    jos_w24_squidPhaseTurns (flux_quantum_deaver_fairbank.value : ℝ) - 1 ∈
      Set.Icc (10 / 10000 : ℝ) (11 / 10000) ∧
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) ∧
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) := by
  have hphi_ne : fluxQuantumFemtoWeber ≠ 0 := by
    unfold fluxQuantumFemtoWeber; norm_num
  refine ⟨?_, ?_, fluxQuantumDeaverFairbankTest_consistent, shapiroStep10GHzTest_consistent⟩
  · intro n1 n2 f_GHz hf
    rw [jos_w15_shapiro_step_bilinear_scaling_and_flux_bridge_matches_derived.1 n2 f_GHz,
        jos_w15_shapiro_step_bilinear_scaling_and_flux_bridge_matches_derived.1 n1 f_GHz]
    unfold jos_w28_shapiroStepNumberFromVoltage jos_w7_quantizedFluxFemtoWeber
    push_cast
    field_simp [hf, hphi_ne]
  · unfold jos_w24_squidPhaseTurns fluxQuantumFemtoWeber
    simp only [flux_quantum_deaver_fairbank, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

/-- **CGPM-1988 to SI-2019 uncertainty compression (`200×`), central measurement shift (`-13/250 GHz/V`), and SI-uncertainty-normalized shift (`∈ [-51.6, -51.5]`) derived bridge
    (`jos_w32_si2019_unc_ratio_matches_derived`):**
    1. The ratio of the CGPM-1988 uncertainty (`0.2 GHz/V`) to the SI-2019 benchmark uncertainty (`0.001 GHz/V`) is `200`;
    2. The central measurement shift `(josephson_si_2019.value : ℝ) - (josephson_cgpm_1988.value : ℝ)` equals `-13 / 250` (`-0.052 GHz/V`),
       which is `-52` in units of `josephson_si_2019.uncertainty`;
    3. In units of `josephson_si_2019.uncertainty`, the derived shift `jos_w12_cgpmVsSi2019Offset_GHzPerV / (josephson_si_2019.uncertainty : ℝ)`
       lies in `Set.Icc (-516 / 10 : ℝ) (-515 / 10)`;
    4. Both `JosephsonCgpmTest` and `JosephsonSi2019Test` satisfy `TestablePrediction.isConsistent`. -/
theorem jos_w32_si2019_unc_ratio_matches_derived :
    (josephson_cgpm_1988.uncertainty : ℝ) / (josephson_si_2019.uncertainty : ℝ) = 200 ∧
    (josephson_si_2019.value : ℝ) - (josephson_cgpm_1988.value : ℝ) = -13 / 250 ∧
    ((josephson_si_2019.value : ℝ) - (josephson_cgpm_1988.value : ℝ)) /
      (josephson_si_2019.uncertainty : ℝ) = -52 ∧
    jos_w12_cgpmVsSi2019Offset_GHzPerV / (josephson_si_2019.uncertainty : ℝ) ∈
      Set.Icc (-516 / 10 : ℝ) (-515 / 10) ∧
    TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) ∧
    TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) := by
  refine ⟨?_, ?_, ?_, ?_, josephsonCgpmTest_consistent, josephsonSi2019Test_consistent⟩
  · simp [josephson_cgpm_1988, josephson_si_2019]; norm_num
  · simp [josephson_cgpm_1988, josephson_si_2019]; norm_num
  · simp [josephson_cgpm_1988, josephson_si_2019]; norm_num
  · unfold jos_w12_cgpmVsSi2019Offset_GHzPerV josephsonConstantGHzPerVolt
    simp only [josephson_cgpm_1988, josephson_si_2019, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

#check jos_w12_acFrequencyFromVoltage_GHz
#check jos_w12_singleElectronShapiroStep_uV
#check jos_w12_cgpmVsSi2019Offset_GHzPerV
#check jos_w20_seriesArrayShapiroVoltage_mV
#check jos_w20_singleElectronFluxQuantum_fWb
#check jos_w24_seriesArrayVoltage_V
#check jos_w24_squidPhaseTurns
#check jos_w28_shapiroStepNumberFromVoltage
#check jos_w28_cgpm90FractionalBias_ppb
#check jos_w12_ac_frequency_inversion_and_1e_exclusion_matches_derived
#check jos_w12_cgpm90_offset_and_flux_quantum_product_matches_derived
#check jos_w15_shapiro_step_bilinear_scaling_and_flux_bridge_matches_derived
#check jos_w15_fluxoid_spacing_and_si2019_precision_gain_matches_derived
#check jos_w20_shapiro_array_voltage_standard_and_flux_residual_matches_derived
#check jos_w20_single_vs_pair_charge_ratio_and_si2019_sub_khz_residual_matches_derived
#check jos_w24_ten_volt_jvs_array_and_shapiro_harmonic_differences_matches_derived
#check jos_w24_squid_flux_periodicity_and_cgpm_relative_shift_matches_derived
#check jos_w28_shapiro_harmonic_inversion_and_array_scaling_matches_derived
#check jos_w28_cgpm90_ppb_bias_and_deaver_fairbank_relative_uncertainty_matches_derived
#check jos_w32_step_diff_inv_matches_derived
#check jos_w32_si2019_unc_ratio_matches_derived

assert_pure_kernel josephson_constant_matches_derived
assert_pure_kernel flux_quantum_matches_derived
assert_pure_kernel shapiro_step_matches_derived
assert_pure_kernel jos_w7_condensate_winding_and_reciprocal_matches_derived
assert_pure_kernel jos_w7_ac_phase_and_shapiro_ladder_matches_derived
assert_pure_kernel jos_w12_ac_frequency_inversion_and_1e_exclusion_matches_derived
assert_pure_kernel jos_w12_cgpm90_offset_and_flux_quantum_product_matches_derived
assert_pure_kernel jos_w15_shapiro_step_bilinear_scaling_and_flux_bridge_matches_derived
assert_pure_kernel jos_w15_fluxoid_spacing_and_si2019_precision_gain_matches_derived
assert_pure_kernel jos_w20_shapiro_array_voltage_standard_and_flux_residual_matches_derived
assert_pure_kernel jos_w20_single_vs_pair_charge_ratio_and_si2019_sub_khz_residual_matches_derived
assert_pure_kernel jos_w24_ten_volt_jvs_array_and_shapiro_harmonic_differences_matches_derived
assert_pure_kernel jos_w24_squid_flux_periodicity_and_cgpm_relative_shift_matches_derived
assert_pure_kernel jos_w28_shapiro_harmonic_inversion_and_array_scaling_matches_derived
assert_pure_kernel jos_w28_cgpm90_ppb_bias_and_deaver_fairbank_relative_uncertainty_matches_derived
assert_pure_kernel jos_w32_step_diff_inv_matches_derived
assert_pure_kernel jos_w32_si2019_unc_ratio_matches_derived

end PhysProof


