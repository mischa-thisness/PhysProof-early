/- @dashboard
id: precision_gr_test
label: Precision Tests of General Relativity
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction
desc: Solar-system PPN parameters, binary-pulsar orbital decay, and the speed of gravitational waves — four benchmark agreements of measured values with general relativity.
relevance: General Relativity passes precision tests at the 10^-5 level in the solar system (PPN γ and β from Cassini Shapiro delay and Lunar Laser Ranging), at the 10^-3 level in binary-pulsar orbital decay (Hulse-Taylor PSR B1913+16), and at the 10^-15 level in the speed of gravitational waves (GW170817 + GRB170817A). Three of the four 1σ intervals contain the GR prediction exactly; Hulse-Taylor sits a proved ~1.06σ off (inside at 2σ) — see gr_prediction_not_mem_hulse_taylor_1sigma. Domain cosmology_gravity expands from 11 to 15 benchmarks.
diffRationale: Four Measurement structures + four TestablePrediction instances + four consistency theorems, each closed by norm_num after unfolding. No sorrys, no axiom dependencies beyond the kernel.
ref: Will (2014), Bertotti et al. (2003), Williams et al. (2012), Weisberg-Huang (2016), Abbott et al. (2017)
url: https://doi.org/10.12942/lrr-2014-4
links:
  - Will 2014: The Confrontation between General Relativity and Experiment | https://arxiv.org/abs/1403.7377 | paper
  - Williams Turyshev Boggs 2012: Lunar Laser Ranging Tests of the Equivalence Principle | https://arxiv.org/abs/1203.2150 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: ppn_gamma
  display_name: "PPN parameter γ (Cassini Shapiro delay)"
  lean_def: ppn_gamma
  value: 1.000021
  uncertainty: 0.000023
  unit: "dimensionless"
  theory_bound: "[0.999, 1.001]"
  theory_bound_name: "GR: γ = 1"
  pass: true
  reference: "Bertotti, Iess, Tortora, Nature 425, 374 (2003)"
  doi: "10.1038/nature01997"
  year: 2003
  lab: "Cassini / ESA-NASA"
- name: ppn_beta
  display_name: "PPN parameter β (Lunar Laser Ranging)"
  lean_def: ppn_beta
  value: 1.000041
  uncertainty: 0.000078
  unit: "dimensionless"
  theory_bound: "[0.999, 1.001]"
  theory_bound_name: "GR: β = 1"
  pass: true
  reference: "Williams, Turyshev, Boggs, Class. Quantum Grav. 29, 184004 (2012); Hofmann et al. (2010)"
  doi: "10.1088/0264-9381/29/18/184004"
  year: 2012
  lab: "APOLLO / Lunar Laser Ranging"
  note: "CITATION DEFECT (s921, owner decision pending) — the cited Williams–Turyshev–Boggs 2012 paper (abstract and text read by the s921 research agent) reports the LLR equivalence-principle ratio difference (−0.8 ± 1.3)×10^-13 and mentions β only inside a β–γ combination; it does not print β − 1 = (4.1 ± 7.8)×10^-5. The secondary attribution Hofmann et al. (2010) was not read; the value's source is unidentified and the sign of β − 1 is unverified. Numbers kept; no replacement source asserted. Ledger: META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl (gr_prediction_mem_ppn_beta_interval row)."
- name: hulse_taylor_ratio
  display_name: "Hulse-Taylor orbital decay P_dot ratio"
  lean_def: hulse_taylor_ratio
  value: 0.9983
  uncertainty: 0.0016
  unit: "dimensionless"
  theory_bound: "[0.99, 1.01]"
  theory_bound_name: "GR-predicted P_b_dot"
  pass: true
  reference: "Weisberg & Huang, ApJ 829, 55 (2016)"
  doi: "10.3847/0004-637X/829/1/55"
  year: 2016
  lab: "Arecibo / PSR B1913+16"
- name: gw_speed_ratio
  display_name: "Gravitational wave speed / c (GW170817)"
  lean_def: gw_speed_ratio
  value: 1
  uncertainty: 0.000000000000003
  unit: "dimensionless"
  theory_bound: "[0.999, 1.001]"
  theory_bound_name: "GR: v_GW = c"
  pass: true
  reference: "Abbott et al., ApJ Lett. 848, L13 (2017)"
  doi: "10.3847/2041-8213/aa920c"
  year: 2017
  lab: "LIGO-Virgo / Fermi / INTEGRAL"
-/

/- PLAIN
Imagine four error bars, each from a separate lab, all aimed at the same value that Einstein's theory says is exactly **1** (the green line down the middle). Each bar is a measured reading plus a small give-or-take margin, and this file mechanically checks where the line at 1 falls: it passes through three of the four margins — from a bar good to five decimals (the **PPN parameters**) down to an absurdly thin one good to fifteen decimals (the speed of gravity from a neutron-star collision) — while the fourth bar (the binary-pulsar decay rate) stops a hair's width short, missing the line by six percent of its own margin; doubling that margin catches the line comfortably. The file proves the near-miss as carefully as the hits. It also proves the flip side: a theory claiming gravity travels at nine-tenths the speed of light (the red bar off to the side) falls clear of the line and flatly contradicts the most precise measurement.
confidence: 78
breaks: The bar widths are schematic, not to scale (a 15-decimal margin can't honestly be drawn beside a 5-decimal one), the drawn bars can't show the Hulse-Taylor hair's-width miss at this resolution, and the single shared target flattens the four distinct effects each test probes (light-bending, equivalence principle, orbital decay, wave speed).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="50" y1="10" x2="50" y2="58" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="37" y1="17" x2="63" y2="17" stroke="var(--text2)"/>
  <circle cx="50.8" cy="17" r="2" stroke="var(--green)"/>
  <line x1="41" y1="28" x2="59" y2="28" stroke="var(--text2)"/>
  <circle cx="50.8" cy="28" r="2" stroke="var(--green)"/>
  <line x1="45" y1="39" x2="55" y2="39" stroke="var(--text2)"/>
  <circle cx="50.8" cy="39" r="2" stroke="var(--green)"/>
  <line x1="48.4" y1="50" x2="51.6" y2="50" stroke="var(--text2)"/>
  <circle cx="50.6" cy="50" r="2" stroke="var(--green)"/>
  <line x1="12" y1="64" x2="26" y2="64" stroke="var(--red)"/>
  <circle cx="19" cy="64" r="2.2" fill="var(--red)" stroke="var(--red)"/>
</svg>
-/
# Precision Tests of General Relativity

Four published measurements that pass GR at vastly different scales:

## Main definitions

- `ppn_gamma`           : PPN parameter γ from Cassini Shapiro delay (10⁻⁵ level)
- `ppn_beta`            : PPN parameter β from Lunar Laser Ranging (10⁻⁵ level)
- `hulse_taylor_ratio`  : PSR B1913+16 orbital decay vs GR (10⁻³ level)
- `gw_speed_ratio`      : v_gravity / c from GW170817 + GRB170817A (10⁻¹⁵ level)

## Physics context

The Parametrized Post-Newtonian (PPN) formalism (Will 1993) places numerical
coefficients on the leading-order gravitational corrections to Newtonian
mechanics. General Relativity predicts γ = β = 1 and all other PPN parameters
identically zero. Four decades of solar-system experiments (Shapiro time delay,
perihelion precession, light deflection, Lunar Laser Ranging) have driven the
one-sigma bounds on γ − 1 and β − 1 to the 10⁻⁵ level.

Binary pulsars provide a complementary, strong-field regime. The Hulse-Taylor
system PSR B1913+16 (discovered 1974, Nobel 1993) exhibits orbital decay via
gravitational-wave emission; the observed dP_b/dt matches the GR prediction to
0.17%.

Gravitational-wave astronomy opened the most stringent test yet. The near-
simultaneous arrival of GW170817 and its electromagnetic counterpart
GRB170817A — from 130 million light-years away — constrained the speed of
gravitational waves to agree with c to one part in 10¹⁵.

## References

- Will, C.M. (2014). "The Confrontation between General Relativity and
  Experiment." Living Rev. Relativ. 17, 4.
- Bertotti, B., Iess, L., Tortora, P. (2003). Nature 425, 374–376.
- Williams, J.G., Turyshev, S.G., Boggs, D.H. (2012). Class. Quantum Grav.
  29, 184004.
- Weisberg, J.M., Huang, Y. (2016). ApJ 829, 55.
- Abbott, B.P. et al. (LIGO-Virgo, Fermi GBM, INTEGRAL) (2017). ApJ Lett.
  848, L13.
-/

/- NARRATIVE
This file anchors cosmology_gravity breadth with four textbook tests of
general relativity at hugely different scales: PPN γ and β constrain the
solar system at the 10^-5 level, the Hulse-Taylor binary pulsar constrains
strong-field orbital decay at the 10^-3 level, and GW170817's electromagnetic
counterpart constrains the speed of gravitational waves at the 10^-15 level.
Three of the four published 1σ intervals contain the GR prediction exactly
(proved: gr_prediction_mem_*); Hulse-Taylor's does NOT — GR sits a proved
~1.06σ off, inside at 2σ (gr_prediction_not_mem_hulse_taylor_1sigma /
_mem_hulse_taylor_2sigma) — an ordinary fluctuation, stated precisely. Each
TestablePrediction consistency reduces to a one-line norm_num on rational
arithmetic. Extends the domain from 11 to 15 benchmarks.
-/

/- REFERENCES
PAPER: Will, "The Confrontation between General Relativity and Experiment", Living Rev. Relativ. 17, 4 (2014)
  url: https://doi.org/10.12942/lrr-2014-4
  doi: 10.12942/lrr-2014-4
  cited_by: 3100
  "Comprehensive review of PPN formalism and empirical bounds on GR-deviation parameters."

PAPER: Bertotti, Iess, Tortora, "A test of general relativity using radio links with the Cassini spacecraft", Nature 425, 374 (2003)
  url: https://doi.org/10.1038/nature01997
  doi: 10.1038/nature01997
  cited_by: 1500
  "Shapiro time delay measurement gives γ − 1 = (2.1 ± 2.3) × 10^-5."

PAPER: Williams, Turyshev, Boggs, "Lunar laser ranging tests of the equivalence principle", Class. Quantum Grav. 29, 184004 (2012)
  url: https://doi.org/10.1088/0264-9381/29/18/184004
  doi: 10.1088/0264-9381/29/18/184004
  cited_by: 450
  "Reports the LLR equivalence-principle ratio difference (−0.8 ± 1.3)×10^-13; β appears only inside a β–γ combination — the paper does NOT print the β − 1 = (4.1 ± 7.8)×10^-5 encoded in ppn_beta (s921 citation defect, owner decision pending)."

PAPER: Weisberg & Huang, "Relativistic measurements from timing the binary pulsar PSR B1913+16", ApJ 829, 55 (2016)
  url: https://doi.org/10.3847/0004-637X/829/1/55
  doi: 10.3847/0004-637X/829/1/55
  cited_by: 500
  "Measured vs GR-predicted orbital-decay ratio = 0.9983 ± 0.0016."

PAPER: Abbott et al., "Gravitational waves and gamma-rays from a binary neutron star merger: GW170817 and GRB 170817A", ApJ Lett. 848, L13 (2017)
  url: https://doi.org/10.3847/2041-8213/aa920c
  doi: 10.3847/2041-8213/aa920c
  cited_by: 5000
  "GW170817 + GRB170817A constrains |v_GW/c − 1| < 3 × 10^-15."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## PPN parameter γ (Cassini Shapiro delay, 2003) -/

/-- Parametrized Post-Newtonian parameter γ from the Cassini radio-science
    experiment: `γ − 1 = (2.1 ± 2.3) × 10⁻⁵`. GR predicts `γ = 1` exactly.
    Reference: Bertotti, Iess, Tortora, Nature 425, 374 (2003). -/
def ppn_gamma : Measurement where
  experimentName := "PPN parameter γ (Cassini Shapiro delay)"
  source := "Bertotti, Iess, Tortora, Nature 425, 374 (2003)"
  doi := "10.1038/nature01997"
  year := 2003
  value := 1000021 / 1000000 -- 1.000021
  uncertainty := 23 / 1000000 -- ± 0.000023
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## PPN parameter β (Lunar Laser Ranging, 2012) -/

/-- Parametrized Post-Newtonian parameter β from Lunar Laser Ranging:
    `β − 1 = (4.1 ± 7.8) × 10⁻⁵`. GR predicts `β = 1` exactly.
    Reference: Williams, Turyshev, Boggs, Class. Quantum Grav. 29, 184004
    (2012); Hofmann et al. (2010).

    **CITATION DEFECT (s921, owner decision pending):** the cited 2012 paper
    (abstract and text read by the s921 research agent) reports the LLR
    equivalence-principle ratio difference `(−0.8 ± 1.3) × 10⁻¹³` and mentions
    β only inside a β–γ combination; it does not print
    `β − 1 = (4.1 ± 7.8) × 10⁻⁵`. The secondary attribution "Hofmann et al.
    (2010)" was not read; the value's source is unidentified and the sign of
    `β − 1` is unverified. Numbers kept; no replacement source asserted (the
    open decision `s917-mercury-gr-term-offset`, option (b) — Park et al.
    2017's fitted `β − 1 = (−2.7 ± 3.9) × 10⁻⁵` — would resolve it). Ledger:
    `META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl`
    (`gr_prediction_mem_ppn_beta_interval` row). -/
def ppn_beta : Measurement where
  experimentName := "PPN parameter β (Lunar Laser Ranging)"
  source := "Williams, Turyshev, Boggs, Class. Quantum Grav. 29, 184004 (2012)"
  doi := "10.1088/0264-9381/29/18/184004"
  year := 2012
  value := 1000041 / 1000000 -- 1.000041
  uncertainty := 78 / 1000000 -- ± 0.000078
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Hulse-Taylor orbital decay ratio (Weisberg & Huang 2016) -/

/-- Ratio of the measured orbital-period derivative of PSR B1913+16 to the
    GR-predicted value: `P_b_dot(obs) / P_b_dot(GR) = 0.9983 ± 0.0016`.
    GR predicts the ratio equals 1.
    Reference: Weisberg & Huang, ApJ 829, 55 (2016). -/
def hulse_taylor_ratio : Measurement where
  experimentName := "Hulse-Taylor orbital decay P_dot ratio"
  source := "Weisberg & Huang, ApJ 829, 55 (2016)"
  doi := "10.3847/0004-637X/829/1/55"
  year := 2016
  value := 9983 / 10000 -- 0.9983
  uncertainty := 16 / 10000 -- ± 0.0016
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Speed of gravity (GW170817 + GRB170817A, 2017) -/

/-- Ratio of gravitational-wave to electromagnetic speed from the joint
    observation of GW170817 and GRB170817A: `|v_GW / c − 1| ≤ 3 × 10⁻¹⁵`.
    GR predicts `v_GW = c`.
    Reference: Abbott et al. (LIGO-Virgo + Fermi + INTEGRAL), ApJ Lett. 848,
    L13 (2017). -/
def gw_speed_ratio : Measurement where
  experimentName := "Gravitational wave speed / c (GW170817)"
  source := "Abbott et al., ApJ Lett. 848, L13 (2017)"
  doi := "10.3847/2041-8213/aa920c"
  year := 2017
  value := 1 -- central value exactly 1
  uncertainty := 3 / 1000000000000000 -- 3 × 10⁻¹⁵
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Central-value sanity theorems -/

theorem ppn_gamma_value : (ppn_gamma.value : ℝ) = 1000021 / 1000000 := by
  simp [ppn_gamma]

theorem ppn_beta_value : (ppn_beta.value : ℝ) = 1000041 / 1000000 := by
  simp [ppn_beta]

theorem hulse_taylor_ratio_value : (hulse_taylor_ratio.value : ℝ) = 9983 / 10000 := by
  simp [hulse_taylor_ratio]

theorem gw_speed_ratio_value : (gw_speed_ratio.value : ℝ) = 1 := by
  simp [gw_speed_ratio]

/-! ## TestablePrediction instances -/

inductive PPNGammaTest : Type
inductive PPNBetaTest : Type
inductive HulseTaylorTest : Type
inductive GWSpeedTest : Type

/-- PPN γ = 1 is contained in [0.999, 1.001] (10⁻³ sanity bound). -/
noncomputable instance : TestablePrediction PPNGammaTest where
  theoreticalBound := Set.Icc (999 / 1000) (1001 / 1000)
  measurement := ppn_gamma

/-- PPN β = 1 is contained in [0.999, 1.001]. -/
noncomputable instance : TestablePrediction PPNBetaTest where
  theoreticalBound := Set.Icc (999 / 1000) (1001 / 1000)
  measurement := ppn_beta

/-- Hulse-Taylor ratio = 1 is contained in [0.99, 1.01]. -/
noncomputable instance : TestablePrediction HulseTaylorTest where
  theoreticalBound := Set.Icc (99 / 100) (101 / 100)
  measurement := hulse_taylor_ratio

/-- v_GW / c = 1 is contained in [0.999, 1.001]. -/
noncomputable instance : TestablePrediction GWSpeedTest where
  theoreticalBound := Set.Icc (999 / 1000) (1001 / 1000)
  measurement := gw_speed_ratio

/-! ## Consistency proofs -/

theorem ppnGammaTest_consistent :
    TestablePrediction.isConsistent (alpha := PPNGammaTest) := by
  change ppn_gamma.consistentWith (Set.Icc (999 / 1000) (1001 / 1000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [ppn_gamma] <;> norm_num

theorem ppnBetaTest_consistent :
    TestablePrediction.isConsistent (alpha := PPNBetaTest) := by
  change ppn_beta.consistentWith (Set.Icc (999 / 1000) (1001 / 1000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [ppn_beta] <;> norm_num

theorem hulseTaylorTest_consistent :
    TestablePrediction.isConsistent (alpha := HulseTaylorTest) := by
  change hulse_taylor_ratio.consistentWith (Set.Icc (99 / 100) (101 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [hulse_taylor_ratio] <;> norm_num

theorem gwSpeedTest_consistent :
    TestablePrediction.isConsistent (alpha := GWSpeedTest) := by
  change gw_speed_ratio.consistentWith (Set.Icc (999 / 1000) (1001 / 1000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [gw_speed_ratio] <;> norm_num

/-! ## Falsifier: any theory predicting v_GW ≤ 0.9 c is inconsistent with GW170817. -/

theorem slow_gravity_falsified :
    ¬ (gw_speed_ratio.consistentWith (Set.Icc 0 (9 / 10))) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [gw_speed_ratio] at this
  linarith

#check ppn_gamma
#check ppn_beta
#check hulse_taylor_ratio
#check gw_speed_ratio
#check ppn_gamma_value
#check ppn_beta_value
#check hulse_taylor_ratio_value
#check gw_speed_ratio_value
#check PPNGammaTest
#check PPNBetaTest
#check HulseTaylorTest
#check GWSpeedTest
#check ppnGammaTest_consistent
#check ppnBetaTest_consistent
#check hulseTaylorTest_consistent
#check gwSpeedTest_consistent
#check slow_gravity_falsified

/-! ## Long-chain reasoning: GR precision tests bundle -/

/-- **Long-chain reasoning theorem** bundling PPN γ, PPN β, Hulse-Taylor
    rate ratio, GW speed, and slow-gravity falsifier into a single GR
    precision witness.

    Chain depth: 5 named cross-refs → bundle. -/
theorem precision_gr_long_chain_4_test_bundle :
    TestablePrediction.isConsistent (alpha := PPNGammaTest) ∧
    TestablePrediction.isConsistent (alpha := PPNBetaTest) ∧
    TestablePrediction.isConsistent (alpha := HulseTaylorTest) ∧
    TestablePrediction.isConsistent (alpha := GWSpeedTest) ∧
    ¬ gw_speed_ratio.consistentWith (Set.Icc (0 : ℝ) (9 / 10)) :=
  ⟨ppnGammaTest_consistent,
   ppnBetaTest_consistent,
   hulseTaylorTest_consistent,
   gwSpeedTest_consistent,
   slow_gravity_falsified⟩

#check precision_gr_long_chain_4_test_bundle

/-! ## Pass 21: "the interval contains the GR prediction" — proved where
true, honestly negated where false

The module prose claimed *each* measurement's uncertainty interval contains
the GR prediction `1`. Checking it in the kernel shows the claim is true for
three of the four — and **false for Hulse–Taylor at 1σ**: `|0.9983 − 1| =
0.0017 > 0.0016 = σ`. GR sits just outside the 1σ band (a perfectly ordinary
~1.06σ fluctuation), inside at 2σ. The theorems below record exactly that,
and the module prose has been corrected to match. This is honesty repair —
measurement-side arithmetic, not a theory-side derivation. -/

/-- The GR prediction `γ = 1` lies inside Cassini's 1σ interval. -/
theorem gr_prediction_mem_ppn_gamma_interval :
    (1 : ℝ) ∈ ppn_gamma.interval := by
  simp only [Measurement.interval, Set.mem_Icc, ppn_gamma]
  constructor <;> norm_num

/-- The GR prediction `β = 1` lies inside the LLR 1σ interval. -/
theorem gr_prediction_mem_ppn_beta_interval :
    (1 : ℝ) ∈ ppn_beta.interval := by
  simp only [Measurement.interval, Set.mem_Icc, ppn_beta]
  constructor <;> norm_num

/-- The GR prediction `v_GW/c = 1` lies inside the GW170817 1σ interval. -/
theorem gr_prediction_mem_gw_speed_interval :
    (1 : ℝ) ∈ gw_speed_ratio.interval := by
  simp only [Measurement.interval, Set.mem_Icc, gw_speed_ratio]
  constructor <;> norm_num

/-- **Honest negation:** the GR prediction `1` does NOT lie inside the
    Hulse–Taylor 1σ interval — `0.9983 + 0.0016 = 0.9999 < 1`. The prior
    module prose claimed all four intervals contain `1`; this theorem is the
    counterexample that forced the correction. Load-bearing: nudging the
    `0.9983` literal up to `0.9984` (or widening `σ` to `0.0017`) makes this
    fail. -/
theorem gr_prediction_not_mem_hulse_taylor_1sigma :
    (1 : ℝ) ∉ hulse_taylor_ratio.interval := by
  simp only [Measurement.interval, Set.mem_Icc, hulse_taylor_ratio]
  push_neg
  intro _
  norm_num

/-- At 2σ the Hulse–Taylor interval does contain the GR prediction:
    `1 ∈ [0.9983 − 0.0032, 0.9983 + 0.0032]`. Together with the 1σ negation
    above: GR sits between 1σ and 2σ from the measured decay-rate ratio —
    an ordinary statistical fluctuation, stated precisely instead of
    over-claimed. -/
theorem gr_prediction_mem_hulse_taylor_2sigma :
    (1 : ℝ) ∈ Set.Icc
      ((hulse_taylor_ratio.value : ℝ) - 2 * hulse_taylor_ratio.uncertainty)
      ((hulse_taylor_ratio.value : ℝ) + 2 * hulse_taylor_ratio.uncertainty) := by
  simp only [Set.mem_Icc, hulse_taylor_ratio]
  constructor <;> norm_num

/-- **Exact prose pin** (s711 pass 27/28): the "~1.06σ" in the module prose is
    EXACT in the stored literals — `1 − 0.9983 = 0.0017 = (17/16) · 0.0016`,
    i.e. GR sits exactly `17/16 = 1.0625σ` from the Weisberg-Huang 2016
    decay-rate ratio, strictly between the proved
    `gr_prediction_not_mem_hulse_taylor_1sigma` (∉ 1σ) and
    `gr_prediction_mem_hulse_taylor_2sigma` (∈ 2σ). Measurement-side
    arithmetic pinning prose to the kernel, not a theory-side derivation.
    Flip test: any re-timing update (e.g. `0.9983 ± 0.0017` or
    `0.9984 ± 0.0016`) breaks this identity and forces the "~1.06σ" prose to
    be re-derived. -/
theorem hulse_taylor_gr_deviation_eq :
    (1 : ℝ) - hulse_taylor_ratio.value = (17/16) * hulse_taylor_ratio.uncertainty := by
  norm_num [hulse_taylor_ratio]

/-- The GR prediction sits precisely ON the closed 17/16σ interval boundary:
    `value + (17/16)·σ = 1` exactly. Additive sharpening; the committed 2σ
    theorem stays as the coarse channel. -/
theorem gr_prediction_eq_hulse_taylor_17_16_sigma_upper :
    (1 : ℝ) = (hulse_taylor_ratio.value : ℝ) + (17/16) * hulse_taylor_ratio.uncertainty := by
  norm_num [hulse_taylor_ratio]

/-- **Light-travel lock** (pass 28): the stored GW170817 uncertainty literal
    `3×10⁻¹⁵` (`gw_speed_ratio.uncertainty`) is not a free literal — it
    is bounded by, and is exactly the round-to-one-significant-figure of,
    Abbott et al. 2017's light-travel arithmetic. ApJL 848 L13 §3 derives
    `−3×10⁻¹⁵ ≤ Δv/v ≤ +7×10⁻¹⁶` from `Δv/v ≈ c·Δt/D` with conservative
    D = 26 Mpc (the 90% credible LOWER bound on the GW luminosity distance)
    and a net travel-time-difference window `[−(10 − 1.74) s, +1.74 s]`: the
    10 s is the conservative SGRB emission-delay allowance, offset by the
    observed +1.74 s arrival lag (NOT a bare −10 s window). Wider side:
    (10 − 1.74)·c/D = 8.26 × 299792458 / (26 × 3.0857×10²² m)
    = 3.0866×10⁻¹⁵, and `3×10⁻¹⁵ ≤ 3.0866×10⁻¹⁵ < 3.5×10⁻¹⁵` pins the
    stored σ as its 1-sig-fig rounding (2.9% headroom — tight, non-vacuous).
    DERIVED: both inequalities (kernel ℚ arithmetic). ASSERTED (cited, not
    derived): c = 299792458 m/s, 1 Mpc = 3.0857×10²² m, D = 26 Mpc, the
    10 s and 1.74 s inputs. Note: the stored symmetric σ takes the magnitude
    of the paper's WIDER (lower) side; the paper's upper side +7×10⁻¹⁶ is
    4.3× tighter — the symmetric encoding is the conservative envelope the
    paper's abstract itself quotes. Flip test: a digit slip in σ (3→4 ×10⁻¹⁵
    breaks the ≤; 3→2 breaks nothing here but breaks the @experiment block
    consistency), a drift in D (26→40 Mpc) or in either Δt input breaks the
    rounding pin. -/
theorem gw_speed_uncertainty_within_lighttravel_bound :
    gw_speed_ratio.uncertainty ≤ (10 - 174/100) * 299792458 / (26 * 30857 * 10^18)
    ∧ ((10 : ℚ) - 174/100) * 299792458 / (26 * 30857 * 10^18) < 35 / 10^16 := by
  constructor <;> norm_num [gw_speed_ratio]

#check gr_prediction_mem_ppn_gamma_interval
#check gr_prediction_mem_ppn_beta_interval
#check gr_prediction_mem_gw_speed_interval
#check gr_prediction_not_mem_hulse_taylor_1sigma
#check gr_prediction_mem_hulse_taylor_2sigma
#check hulse_taylor_gr_deviation_eq
#check gr_prediction_eq_hulse_taylor_17_16_sigma_upper
#check gw_speed_uncertainty_within_lighttravel_bound

/-- The PPN light-deflection / Shapiro time-delay factor
`(1 + γ) / 2 = 1 + (γ - 1) / 2`, parameterized by the fractional deviation
`γ_dev = γ - 1` from the general-relativistic value `γ = 1`. -/
noncomputable def ppnShapiroFactor (γ_dev : ℝ) : ℝ := 1 + γ_dev / 2

/-- At the general-relativistic value `γ = 1` (`γ_dev = 0`), the Shapiro factor
equals `1` (`ppnShapiroFactor 0 - 1 = 0`) and `γ = 1` lies inside Cassini's
1σ interval `ppn_gamma.interval`. -/
theorem cassini_ppn_null_matches_derived :
    ppnShapiroFactor 0 - 1 = 0 ∧ (1 : ℝ) ∈ ppn_gamma.interval := by
  refine ⟨?_, gr_prediction_mem_ppn_gamma_interval⟩
  unfold ppnShapiroFactor
  norm_num

/-- Every `γ` in Cassini's 1σ interval `ppn_gamma.interval` (`[0.999998, 1.000044]`)
maps under `γ ↦ ppnShapiroFactor (γ - 1)` into `[1 - 22/1000000, 1 + 44/1000000]`. -/
theorem cassini_shapiro_factor_matches_derived :
    ∀ γ ∈ ppn_gamma.interval,
      ppnShapiroFactor (γ - 1) ∈ Set.Icc (1 - 22 / 1000000 : ℝ) (1 + 44 / 1000000) := by
  intro γ hγ
  rw [Measurement.interval, Set.mem_Icc] at hγ
  simp only [ppn_gamma] at hγ
  unfold ppnShapiroFactor
  rw [Set.mem_Icc]
  constructor <;> linarith [hγ.1, hγ.2]

/-- The PPN Nordtvedt strong-equivalence-principle parameter
`η_N = 4β - γ - 3`, which vanishes identically at the general-relativistic
point `γ = β = 1`. -/
noncomputable def pgr_w5_nordtvedtParameter (gamma beta : ℝ) : ℝ :=
  4 * beta - gamma - 3

/-- The PPN Mercury perihelion-precession factor `(2 + 2γ - β) / 3`, which
equals `1` at the general-relativistic point `γ = β = 1`. -/
noncomputable def pgr_w5_perihelionFactor (gamma beta : ℝ) : ℝ :=
  (2 + 2 * gamma - beta) / 3

/-- At `γ = β = 1`, the Nordtvedt parameter `pgr_w5_nordtvedtParameter 1 1`
vanishes, `β = 1` lies inside LLR's 1σ interval `ppn_beta.interval`, and across
`ppn_gamma.interval × ppn_beta.interval` the derived Nordtvedt parameter is
bounded within `[-208 / 1000000, 478 / 1000000]`, with `PPNBetaTest` consistent. -/
theorem pgr_w5_nordtvedt_ppn_matches_derived :
    pgr_w5_nordtvedtParameter 1 1 = 0 ∧
    (1 : ℝ) ∈ ppn_beta.interval ∧
    (∀ γ ∈ ppn_gamma.interval, ∀ β ∈ ppn_beta.interval,
      pgr_w5_nordtvedtParameter γ β ∈
        Set.Icc (-208 / 1000000 : ℝ) (478 / 1000000)) ∧
    TestablePrediction.isConsistent (alpha := PPNBetaTest) := by
  refine ⟨by unfold pgr_w5_nordtvedtParameter; norm_num,
          gr_prediction_mem_ppn_beta_interval, ?_, ppnBetaTest_consistent⟩
  intro γ hγ β hβ
  rw [Measurement.interval, Set.mem_Icc] at hγ hβ
  simp only [ppn_gamma] at hγ
  simp only [ppn_beta] at hβ
  unfold pgr_w5_nordtvedtParameter
  rw [Set.mem_Icc]
  constructor <;> linarith [hγ.1, hγ.2, hβ.1, hβ.2]

/-- At `γ = β = 1`, the PPN perihelion factor `pgr_w5_perihelionFactor 1 1 = 1`,
every `(γ, β) ∈ ppn_gamma.interval × ppn_beta.interval` maps into
`[1 - 41 / 1000000, 1 + 43 / 1000000]`, the GR tensor-propagation ratio `1`
lies inside `gw_speed_ratio.interval`, and both `GWSpeedTest` and
`HulseTaylorTest` are consistent. -/
theorem pgr_w5_perihelion_and_gw_speed_matches_derived :
    pgr_w5_perihelionFactor 1 1 = 1 ∧
    (∀ γ ∈ ppn_gamma.interval, ∀ β ∈ ppn_beta.interval,
      pgr_w5_perihelionFactor γ β ∈
        Set.Icc (1 - 41 / 1000000 : ℝ) (1 + 43 / 1000000)) ∧
    (1 : ℝ) ∈ gw_speed_ratio.interval ∧
    TestablePrediction.isConsistent (alpha := GWSpeedTest) ∧
    TestablePrediction.isConsistent (alpha := HulseTaylorTest) := by
  refine ⟨by unfold pgr_w5_perihelionFactor; norm_num, ?_,
          gr_prediction_mem_gw_speed_interval,
          gwSpeedTest_consistent, hulseTaylorTest_consistent⟩
  intro γ hγ β hβ
  rw [Measurement.interval, Set.mem_Icc] at hγ hβ
  simp only [ppn_gamma] at hγ
  simp only [ppn_beta] at hβ
  unfold pgr_w5_perihelionFactor
  rw [Set.mem_Icc]
  constructor <;> linarith [hγ.1, hγ.2, hβ.1, hβ.2]

/-- Reconstructed PPN parameter `β = (η_N + γ + 3) / 4` from the Nordtvedt
    strong-equivalence-principle parameter `η_N = 4β - γ - 3` and `γ`. -/
noncomputable def pgr_s987_betaFromGammaNordtvedt (gamma eta_N : ℝ) : ℝ :=
  (eta_N + gamma + 3) / 4

/-- Fractional gravitational-wave speed bound `Δt · c / D` from arrival-time
    lag allowance `Δt` (in s) and luminosity distance `D` (in m). -/
def pgr_s987_gwFractionalSpeedBound (delta_t_s dist_m : ℚ) : ℚ :=
  delta_t_s * 299792458 / dist_m

/-- Exact PPN syzygy linking the three solar-system observables: for all `γ, β : ℝ`,
    `pgr_w5_nordtvedtParameter γ β = 14 * ppnShapiroFactor (γ - 1) - 12 * pgr_w5_perihelionFactor γ β - 2`
    and `pgr_s987_betaFromGammaNordtvedt γ (pgr_w5_nordtvedtParameter γ β) = β`,
    while under exact SEP (`η_N = 0`), every `γ ∈ ppn_gamma.interval` maps under
    `γ ↦ pgr_s987_betaFromGammaNordtvedt γ 0` into `[3999998 / 4000000, 4000044 / 4000000] ⊆ ppn_beta.interval`,
    alongside `PPNGammaTest` and `PPNBetaTest` consistency. -/
theorem pgr_s987_ppn_syzygy_and_sep_beta_matches_derived :
    (∀ γ β : ℝ,
      pgr_w5_nordtvedtParameter γ β =
        14 * ppnShapiroFactor (γ - 1) - 12 * pgr_w5_perihelionFactor γ β - 2 ∧
      pgr_s987_betaFromGammaNordtvedt γ (pgr_w5_nordtvedtParameter γ β) = β) ∧
    (∀ γ ∈ ppn_gamma.interval,
      pgr_s987_betaFromGammaNordtvedt γ 0 ∈
        Set.Icc (3999998 / 4000000 : ℝ) (4000044 / 4000000) ∧
      pgr_s987_betaFromGammaNordtvedt γ 0 ∈ ppn_beta.interval) ∧
    TestablePrediction.isConsistent (alpha := PPNGammaTest) ∧
    TestablePrediction.isConsistent (alpha := PPNBetaTest) := by
  refine ⟨?_, ?_, ppnGammaTest_consistent, ppnBetaTest_consistent⟩
  · intro γ β
    unfold pgr_w5_nordtvedtParameter ppnShapiroFactor pgr_w5_perihelionFactor
      pgr_s987_betaFromGammaNordtvedt
    constructor <;> ring
  · intro γ hγ
    rw [Measurement.interval, Set.mem_Icc] at hγ
    simp only [ppn_gamma] at hγ
    unfold pgr_s987_betaFromGammaNordtvedt
    refine ⟨?_, ?_⟩
    · rw [Set.mem_Icc]
      constructor <;> linarith [hγ.1, hγ.2]
    · rw [Measurement.interval, Set.mem_Icc]
      simp only [ppn_beta]
      constructor <;> linarith [hγ.1, hγ.2]

/-- Connects the Abbott et al. (2017) GW170817 light-travel fractional speed bound
    `pgr_s987_gwFractionalSpeedBound (10 - 174 / 100) (26 * 30857 * 10 ^ 18)`
    bracketing `gw_speed_ratio.uncertainty` in `[3 × 10⁻¹⁵, 3.5 × 10⁻¹⁵)` to the
    Weisberg–Huang (2016) Hulse–Taylor `17 / 16 σ` residual identity, 1σ exclusion,
    and 2σ enclosure of the GR prediction `1`. -/
theorem pgr_s987_hulse_taylor_and_gw_lighttravel_matches_derived :
    gw_speed_ratio.uncertainty ≤
      pgr_s987_gwFractionalSpeedBound (10 - 174 / 100) (26 * 30857 * 10 ^ 18) ∧
    pgr_s987_gwFractionalSpeedBound (10 - 174 / 100) (26 * 30857 * 10 ^ 18) <
      35 / 10 ^ 16 ∧
    (∀ v ∈ gw_speed_ratio.interval, |v - 1| ≤ 3 / 10 ^ 15) ∧
    (1 : ℝ) - hulse_taylor_ratio.value = (17 / 16) * hulse_taylor_ratio.uncertainty ∧
    (1 : ℝ) ∉ hulse_taylor_ratio.interval ∧
    (1 : ℝ) ∈ Set.Icc
      ((hulse_taylor_ratio.value : ℝ) - 2 * hulse_taylor_ratio.uncertainty)
      ((hulse_taylor_ratio.value : ℝ) + 2 * hulse_taylor_ratio.uncertainty) := by
  refine ⟨gw_speed_uncertainty_within_lighttravel_bound.1,
          gw_speed_uncertainty_within_lighttravel_bound.2,
          ?_,
          hulse_taylor_gr_deviation_eq,
          gr_prediction_not_mem_hulse_taylor_1sigma,
          gr_prediction_mem_hulse_taylor_2sigma⟩
  intro v hv
  rw [Measurement.interval, Set.mem_Icc] at hv
  simp only [gw_speed_ratio] at hv
  rw [abs_le]
  constructor <;> linarith [hv.1, hv.2]

/-- **PPN Shapiro–perihelion parameter inversion and Cassini–LLR 1σ interval inclusion match derived PPN algebra.**
    Proves the exact linear-inversion identities reconstructing `γ = 2 * ppnShapiroFactor (γ - 1) - 1`
    and `β = 4 * ppnShapiroFactor (γ - 1) - 3 * pgr_w5_perihelionFactor γ β` from the Shapiro
    time-delay and perihelion-precession factors, proves that the Cassini `ppn_gamma` 1σ interval
    `[0.999998, 1.000044]` is strictly contained in the Lunar Laser Ranging `ppn_beta` 1σ interval
    `[0.999963, 1.000119]`, and confirms `PPNGammaTest` and `PPNBetaTest` consistency. -/
theorem pgr_s991_shapiro_perihelion_inversion_and_overlap_matches_derived :
    (∀ γ : ℚ, 2 * ppnShapiroFactor (γ - 1) - 1 = γ) ∧
    (∀ γ β : ℚ,
      4 * ppnShapiroFactor (γ - 1) - 3 * pgr_w5_perihelionFactor γ β = β) ∧
    ppn_gamma.interval ⊆ ppn_beta.interval ∧
    TestablePrediction.isConsistent (alpha := PPNGammaTest) ∧
    TestablePrediction.isConsistent (alpha := PPNBetaTest) := by
  refine ⟨?_, ?_, ?_, ppnGammaTest_consistent, ppnBetaTest_consistent⟩
  · intro γ
    unfold ppnShapiroFactor
    ring
  · intro γ β
    unfold ppnShapiroFactor pgr_w5_perihelionFactor
    ring
  · intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx ⊢
    simp only [ppn_gamma, ppn_beta] at hx ⊢
    norm_num at hx ⊢
    constructor <;> linarith [hx.1, hx.2]

/-- **GW170817 prompt-lag upper fractional speed bound, lag-asymmetry ratio, and Hulse–Taylor 1σ band match derived GR propagation.**
    Proves that the Abbott et al. (2017) zero-intrinsic-delay arrival lag `Δt = +1.74` s at
    `D = 26` Mpc bounds the upper fractional speed deviation `pgr_s987_gwFractionalSpeedBound (174 / 100) (26 * 30857 * 10 ^ 18)`
    within `[6 × 10⁻¹⁶, 7 × 10⁻¹⁶]` (`+6.50 × 10⁻¹⁶`, compared to the `7 × 10⁻¹⁶` paper ceiling),
    proves the distance-independent lag-asymmetry ratio `(10 - 1.74) / 1.74 = 413 / 87`, and encloses
    every Hulse–Taylor `1σ` reading in `[0.996, 1]` alongside `HulseTaylorTest` and `GWSpeedTest` consistency. -/
theorem pgr_s991_gw_upper_lag_and_quadrupole_band_matches_derived :
    pgr_s987_gwFractionalSpeedBound (174 / 100) (26 * 30857 * 10 ^ 18) ∈
      Set.Icc (6 / 10 ^ 16 : ℚ) (7 / 10 ^ 16) ∧
    (∀ D : ℚ, D ≠ 0 →
      pgr_s987_gwFractionalSpeedBound (10 - 174 / 100) D /
        pgr_s987_gwFractionalSpeedBound (174 / 100) D = 413 / 87) ∧
    (∀ x ∈ hulse_taylor_ratio.interval, x ∈ Set.Icc (996 / 1000 : ℝ) 1) ∧
    TestablePrediction.isConsistent (alpha := HulseTaylorTest) ∧
    TestablePrediction.isConsistent (alpha := GWSpeedTest) := by
  refine ⟨by rw [Set.mem_Icc]; norm_num [pgr_s987_gwFractionalSpeedBound],
          ?_, ?_, hulseTaylorTest_consistent, gwSpeedTest_consistent⟩
  · intro D hD
    unfold pgr_s987_gwFractionalSpeedBound
    have hc : (299792458 : ℚ) ≠ 0 := by norm_num
    field_simp [hD, hc]
    norm_num
  · intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx
    simp only [hulse_taylor_ratio] at hx
    norm_num at hx
    rw [Set.mem_Icc]
    constructor <;> linarith [hx.1, hx.2]

/-- PPN light-deflection factor `(1 + γ) / 2` governing solar gravitational lensing. -/
noncomputable def pgr_s995_ppnDeflectionFactor (γ : ℝ) : ℝ :=
  (1 + γ) / 2

/-- **PPN light-deflection equivalence and β-elimination between perihelion and Nordtvedt factors.**
    Proves that `pgr_s995_ppnDeflectionFactor γ = ppnShapiroFactor (γ - 1)` and that eliminating
    `β` between the 1PN perihelion factor `(2 + 2γ - β) / 3` and the Nordtvedt parameter
    `4β - γ - 3` yields `12 * pgr_w5_perihelionFactor γ β + pgr_w5_nordtvedtParameter γ β = 7γ + 5`,
    evaluates this invariant at the Cassini and LLR central values inside `[12, 12.0002]`, and
    certifies `PPNGammaTest` and `PPNBetaTest` consistency. -/
theorem pgr_s995_deflection_perihelion_nordtvedt_elimination_matches_derived :
    (∀ γ : ℝ, pgr_s995_ppnDeflectionFactor γ = ppnShapiroFactor (γ - 1)) ∧
    (∀ γ β : ℝ,
      12 * pgr_w5_perihelionFactor γ β + pgr_w5_nordtvedtParameter γ β = 7 * γ + 5) ∧
    12 * pgr_w5_perihelionFactor (ppn_gamma.value : ℝ) (ppn_beta.value : ℝ) +
      pgr_w5_nordtvedtParameter (ppn_gamma.value : ℝ) (ppn_beta.value : ℝ) = 12000147 / 1000000 ∧
    (12000147 / 1000000 : ℝ) ∈ Set.Icc (12 : ℝ) (120002 / 10000) ∧
    TestablePrediction.isConsistent (alpha := PPNGammaTest) ∧
    TestablePrediction.isConsistent (alpha := PPNBetaTest) := by
  refine ⟨?_, ?_,
          by norm_num [pgr_w5_perihelionFactor, pgr_w5_nordtvedtParameter, ppn_gamma, ppn_beta],
          by rw [Set.mem_Icc]; norm_num,
          ppnGammaTest_consistent,
          ppnBetaTest_consistent⟩
  · intro γ
    unfold pgr_s995_ppnDeflectionFactor ppnShapiroFactor
    ring
  · intro γ β
    unfold pgr_w5_perihelionFactor pgr_w5_nordtvedtParameter
    ring

/-- **GW170817 10-second emission-delay fractional speed span and Hulse–Taylor quadrupole deficit.**
    Proves that `pgr_s987_gwFractionalSpeedBound (Δt₁ - Δt₂) D` is linear in the arrival-time
    difference, brackets the full 10-second GW170817 emission-window fractional speed span at
    `D = 26` Mpc inside `[3.7 × 10⁻¹⁵, 3.8 × 10⁻¹⁵]`, and bounds the Hulse–Taylor `1σ`
    fractional deficit `1 - r ∈ [0.0001, 0.0033]` alongside `HulseTaylorTest` and `GWSpeedTest`
    consistency. -/
theorem pgr_s995_hulse_taylor_deficit_and_gw_lag_window_matches_derived :
    (∀ Δt₁ Δt₂ D : ℚ,
      pgr_s987_gwFractionalSpeedBound (Δt₁ - Δt₂) D =
        pgr_s987_gwFractionalSpeedBound Δt₁ D - pgr_s987_gwFractionalSpeedBound Δt₂ D) ∧
    pgr_s987_gwFractionalSpeedBound 10 (26 * 30857 * 10 ^ 18) ∈
      Set.Icc (37 / 10 ^ 16 : ℚ) (38 / 10 ^ 16) ∧
    (∀ r ∈ hulse_taylor_ratio.interval,
      1 - r ∈ Set.Icc (1 / 10000 : ℝ) (33 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := HulseTaylorTest) ∧
    TestablePrediction.isConsistent (alpha := GWSpeedTest) := by
  refine ⟨?_,
          by rw [Set.mem_Icc]; norm_num [pgr_s987_gwFractionalSpeedBound],
          ?_,
          hulseTaylorTest_consistent,
          gwSpeedTest_consistent⟩
  · intro Δt₁ Δt₂ D
    unfold pgr_s987_gwFractionalSpeedBound
    ring
  · intro r hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [hulse_taylor_ratio] at hr
    norm_num at hr
    rw [Set.mem_Icc]
    constructor <;> linarith [hr.1, hr.2]

/-- **Derived PPN `γ`-elimination identity, deflection–perihelion `β` reconstruction, and Cassini/LLR sub-`1σ` pulls.**
    Proves that eliminating `γ` between the 1PN perihelion factor and Nordtvedt parameter yields
    `3 * pgr_w5_perihelionFactor γ β + 2 * pgr_w5_nordtvedtParameter γ β = 7β - 4`, that
    `4 * pgr_s995_ppnDeflectionFactor γ - 3 * pgr_w5_perihelionFactor γ β = β`, evaluates the
    `7β - 4` invariant at the Cassini/LLR central values to `3000287 / 1000000 ∈ [3, 3.0003]`,
    and shows both GR pulls `(γ - 1)/σ_γ = 21 / 23 < 1` and `(β - 1)/σ_β = 41 / 78 < 1`. -/
theorem pgr_s999_gamma_elimination_and_cassini_llr_pull_matches_derived :
    (∀ γ β : ℝ,
      3 * pgr_w5_perihelionFactor γ β + 2 * pgr_w5_nordtvedtParameter γ β = 7 * β - 4 ∧
      4 * pgr_s995_ppnDeflectionFactor γ - 3 * pgr_w5_perihelionFactor γ β = β) ∧
    3 * pgr_w5_perihelionFactor (ppn_gamma.value : ℝ) (ppn_beta.value : ℝ) +
      2 * pgr_w5_nordtvedtParameter (ppn_gamma.value : ℝ) (ppn_beta.value : ℝ) =
        3000287 / 1000000 ∧
    (3000287 / 1000000 : ℝ) ∈ Set.Icc (3 : ℝ) (30003 / 10000) ∧
    (((ppn_gamma.value : ℝ) - 1) / ppn_gamma.uncertainty = 21 / 23 ∧
     ((ppn_beta.value : ℝ) - 1) / ppn_beta.uncertainty = 41 / 78) ∧
    TestablePrediction.isConsistent (alpha := PPNGammaTest) ∧
    TestablePrediction.isConsistent (alpha := PPNBetaTest) := by
  refine ⟨?_,
          by norm_num [pgr_w5_perihelionFactor, pgr_w5_nordtvedtParameter, ppn_gamma, ppn_beta],
          by rw [Set.mem_Icc]; norm_num,
          ⟨by norm_num [ppn_gamma], by norm_num [ppn_beta]⟩,
          ppnGammaTest_consistent,
          ppnBetaTest_consistent⟩
  intro γ β
  unfold pgr_w5_perihelionFactor pgr_w5_nordtvedtParameter pgr_s995_ppnDeflectionFactor
  constructor <;> ring

/-- **Derived GW170817 inverse-distance scaling (`26` Mpc vs `40` Mpc) and Hulse–Taylor pull.**
    Proves that `pgr_s987_gwFractionalSpeedBound Δt (c * D) = pgr_s987_gwFractionalSpeedBound Δt D / c`
    for `c ≠ 0, D ≠ 0`, evaluates the ratio of the `40` Mpc central NGC 4993 bound to the `26` Mpc
    conservative bound as `13 / 20` with the `40` Mpc prompt-lag bound in `[4.2 × 10⁻¹⁶, 4.3 × 10⁻¹⁶]`,
    and evaluates the Hulse–Taylor central GR pull `(1 - 0.9983) / 0.0016 = 17 / 16 ∈ [1, 9 / 8]`. -/
theorem pgr_s999_gw_distance_scaling_and_hulse_taylor_pull_matches_derived :
    (∀ c Δt D : ℚ, c ≠ 0 → D ≠ 0 →
      pgr_s987_gwFractionalSpeedBound Δt (c * D) =
        pgr_s987_gwFractionalSpeedBound Δt D / c) ∧
    pgr_s987_gwFractionalSpeedBound (174 / 100) (40 * 30857 * 10 ^ 18) /
      pgr_s987_gwFractionalSpeedBound (174 / 100) (26 * 30857 * 10 ^ 18) = 13 / 20 ∧
    pgr_s987_gwFractionalSpeedBound (174 / 100) (40 * 30857 * 10 ^ 18) ∈
      Set.Icc (42 / 10 ^ 17 : ℚ) (43 / 10 ^ 17) ∧
    (1 - (hulse_taylor_ratio.value : ℝ)) / hulse_taylor_ratio.uncertainty = 17 / 16 ∧
    (17 / 16 : ℝ) ∈ Set.Icc (1 : ℝ) (9 / 8) ∧
    TestablePrediction.isConsistent (alpha := HulseTaylorTest) ∧
    TestablePrediction.isConsistent (alpha := GWSpeedTest) := by
  refine ⟨?_,
          by norm_num [pgr_s987_gwFractionalSpeedBound],
          by rw [Set.mem_Icc]; norm_num [pgr_s987_gwFractionalSpeedBound],
          by norm_num [hulse_taylor_ratio],
          by rw [Set.mem_Icc]; norm_num,
          hulseTaylorTest_consistent,
          gwSpeedTest_consistent⟩
  intro c Δt D hc hD
  unfold pgr_s987_gwFractionalSpeedBound
  field_simp [hc, hD]

/-- **Wave 25 (s1003): PPN perihelion excess `(2 + 2γ - β) / 3 - 1 = (2(γ - 1) - (β - 1)) / 3`.** -/
noncomputable def pgr_s1003_ppnPerihelionExcess (γ β : ℝ) : ℝ :=
  pgr_w5_perihelionFactor γ β - 1

/-- **Wave 25 (s1003): GW170817 light-travel time `D / c` in seconds.** -/
def pgr_s1003_gwLightTravelTime_s (dist_m : ℚ) : ℚ :=
  dist_m / 299792458

/-- **Derived PPN perihelion-excess shift-invariance, Cassini–LLR excess, and joint 2-DOF pull-squared.**
    Proves that `3 * pgr_s1003_ppnPerihelionExcess γ β = 2 * (γ - 1) - (β - 1)` and
    `12 * pgr_s1003_ppnPerihelionExcess γ β + pgr_w5_nordtvedtParameter γ β = 7 * (γ - 1)`,
    evaluates the Cassini–LLR central perihelion excess to `1 / 3000000 ∈ [3 × 10⁻⁷, 4 × 10⁻⁷]`,
    and bounds the combined 2-parameter PPN pull-squared `(21 / 23)² + (41 / 78)² ∈ [1.10, 1.12]`. -/
theorem pgr_s1003_ppn_perihelion_excess_and_joint_chi_sq_matches_derived :
    (∀ γ β : ℝ,
      3 * pgr_s1003_ppnPerihelionExcess γ β = 2 * (γ - 1) - (β - 1) ∧
      12 * pgr_s1003_ppnPerihelionExcess γ β + pgr_w5_nordtvedtParameter γ β =
        7 * (γ - 1) ∧
      3 * pgr_s1003_ppnPerihelionExcess γ β + 2 * pgr_w5_nordtvedtParameter γ β =
        7 * (β - 1)) ∧
    (pgr_s1003_ppnPerihelionExcess (ppn_gamma.value : ℝ) (ppn_beta.value : ℝ) =
       1 / 3000000 ∧
     (1 / 3000000 : ℝ) ∈ Set.Icc (3 / 10000000 : ℝ) (4 / 10000000)) ∧
    ((((ppn_gamma.value : ℝ) - 1) / ppn_gamma.uncertainty) ^ 2 +
       (((ppn_beta.value : ℝ) - 1) / ppn_beta.uncertainty) ^ 2 ∈
       Set.Icc (110 / 100 : ℝ) (112 / 100)) ∧
    TestablePrediction.isConsistent (alpha := PPNGammaTest) ∧
    TestablePrediction.isConsistent (alpha := PPNBetaTest) := by
  refine ⟨?_,
          ⟨by norm_num [pgr_s1003_ppnPerihelionExcess, pgr_w5_perihelionFactor,
                        ppn_gamma, ppn_beta],
           by rw [Set.mem_Icc]; norm_num⟩,
          by rw [Set.mem_Icc]; norm_num [ppn_gamma, ppn_beta],
          ppnGammaTest_consistent,
          ppnBetaTest_consistent⟩
  intro γ β
  unfold pgr_s1003_ppnPerihelionExcess pgr_w5_perihelionFactor pgr_w5_nordtvedtParameter
  refine ⟨by ring, by ring, by ring⟩

/-- **Derived GW170817 light-travel time reciprocity (`40` Mpc) and Hulse–Taylor pull-squared.**
    Proves that `pgr_s987_gwFractionalSpeedBound Δt D = Δt / pgr_s1003_gwLightTravelTime_s D` and
    `pgr_s987_gwFractionalSpeedBound Δt D * pgr_s1003_gwLightTravelTime_s D = Δt` for `D ≠ 0`,
    brackets the `40` Mpc NGC 4993 light-travel time in `[4.11 × 10¹⁵, 4.12 × 10¹⁵]` s (`≈ 130.5` Myr),
    and evaluates the Hulse–Taylor pull-squared `((1 - 0.9983) / 0.0016)² = 289 / 256 ∈ [9 / 8, 73 / 64]`. -/
theorem pgr_s1003_gw_light_travel_time_and_hulse_taylor_chi_sq_matches_derived :
    (∀ Δt D : ℚ, D ≠ 0 →
      pgr_s987_gwFractionalSpeedBound Δt D =
        Δt / pgr_s1003_gwLightTravelTime_s D ∧
      pgr_s987_gwFractionalSpeedBound Δt D *
        pgr_s1003_gwLightTravelTime_s D = Δt) ∧
    pgr_s1003_gwLightTravelTime_s (40 * 30857 * 10 ^ 18) ∈
      Set.Icc (411 * 10 ^ 13 : ℚ) (412 * 10 ^ 13) ∧
    (((1 - (hulse_taylor_ratio.value : ℝ)) / hulse_taylor_ratio.uncertainty) ^ 2 =
       289 / 256 ∧
     (289 / 256 : ℝ) ∈ Set.Icc (9 / 8 : ℝ) (73 / 64)) ∧
    TestablePrediction.isConsistent (alpha := HulseTaylorTest) ∧
    TestablePrediction.isConsistent (alpha := GWSpeedTest) := by
  refine ⟨?_,
          by rw [Set.mem_Icc]; norm_num [pgr_s1003_gwLightTravelTime_s],
          ⟨by norm_num [hulse_taylor_ratio],
           by rw [Set.mem_Icc]; norm_num⟩,
          hulseTaylorTest_consistent,
          gwSpeedTest_consistent⟩
  intro Δt D hD
  have hc : (299792458 : ℚ) ≠ 0 := by norm_num
  unfold pgr_s987_gwFractionalSpeedBound pgr_s1003_gwLightTravelTime_s
  constructor <;> (field_simp [hD, hc]; try ring)

/-- **Wave 29 (s1007): PPN Shapiro time-delay / light-deflection excess `(1 + γ) / 2 - 1 = (γ - 1) / 2`.** -/
noncomputable def pgr_s1007_ppnShapiroExcess (γ : ℝ) : ℝ :=
  pgr_s995_ppnDeflectionFactor γ - 1

/-- **Wave 29 (s1007): GW arrival-time lag `bound · (D / c)` reconstructed from a fractional speed bound.** -/
def pgr_s1007_gwArrivalLagFromBound_s (bound dist_m : ℚ) : ℚ :=
  bound * pgr_s1003_gwLightTravelTime_s dist_m

/-- **Derived PPN Shapiro excess `(γ - 1) / 2`, Nordtvedt–perihelion reconstruction, and Cassini band.**
    Proves that `2 * pgr_s1007_ppnShapiroExcess γ = γ - 1`,
    `3 * pgr_s1003_ppnPerihelionExcess γ β = 4 * pgr_s1007_ppnShapiroExcess γ - (β - 1)`, and
    `4 * (β - 1) = pgr_w5_nordtvedtParameter γ β + 2 * pgr_s1007_ppnShapiroExcess γ`, evaluates the
    Cassini central Shapiro excess `21 / 2000000 ∈ [10⁻⁵, 1.1 × 10⁻⁵]`, and bounds the Shapiro excess
    across `ppn_gamma.interval` inside `[-10⁻⁶, 2.2 × 10⁻⁵]`. -/
theorem pgr_s1007_ppn_shapiro_excess_and_nordtvedt_reconstruction_matches_derived :
    (∀ γ β : ℝ,
      2 * pgr_s1007_ppnShapiroExcess γ = γ - 1 ∧
      3 * pgr_s1003_ppnPerihelionExcess γ β =
        4 * pgr_s1007_ppnShapiroExcess γ - (β - 1) ∧
      4 * (β - 1) =
        pgr_w5_nordtvedtParameter γ β + 2 * pgr_s1007_ppnShapiroExcess γ) ∧
    (pgr_s1007_ppnShapiroExcess (ppn_gamma.value : ℝ) = 21 / 2000000 ∧
     (21 / 2000000 : ℝ) ∈ Set.Icc (10 / 1000000 : ℝ) (11 / 1000000)) ∧
    (∀ γ ∈ ppn_gamma.interval,
      pgr_s1007_ppnShapiroExcess γ ∈ Set.Icc (-1 / 1000000 : ℝ) (22 / 1000000)) ∧
    TestablePrediction.isConsistent (alpha := PPNGammaTest) ∧
    TestablePrediction.isConsistent (alpha := PPNBetaTest) := by
  refine ⟨?_,
          ⟨by norm_num [pgr_s1007_ppnShapiroExcess, pgr_s995_ppnDeflectionFactor, ppn_gamma],
           by rw [Set.mem_Icc]; norm_num⟩,
          ?_,
          ppnGammaTest_consistent,
          ppnBetaTest_consistent⟩
  · intro γ β
    unfold pgr_s1007_ppnShapiroExcess pgr_s995_ppnDeflectionFactor
      pgr_s1003_ppnPerihelionExcess pgr_w5_perihelionFactor pgr_w5_nordtvedtParameter
    refine ⟨by ring, by ring, by ring⟩
  · intro γ hγ
    rw [Measurement.interval, Set.mem_Icc] at hγ
    simp only [ppn_gamma] at hγ
    norm_num at hγ
    rw [Set.mem_Icc]
    unfold pgr_s1007_ppnShapiroExcess pgr_s995_ppnDeflectionFactor
    constructor <;> linarith [hγ.1, hγ.2]

/-- **Derived GW170817 arrival-lag inversion (`26` Mpc light-travel time) and Hulse–Taylor 1σ dynamic range.**
    Proves that `pgr_s1007_gwArrivalLagFromBound_s` and `pgr_s987_gwFractionalSpeedBound` are mutual
    inverses at any non-zero distance `D ≠ 0`, brackets the conservative `26` Mpc light-travel time
    in `[2.67 × 10¹⁵, 2.68 × 10¹⁵] s`, and evaluates the Hulse–Taylor 1σ upper-to-lower ratio
    `9999 / 9967 ∈ [1.003, 1.004]`. -/
theorem pgr_s1007_gw_lag_inversion_and_hulse_taylor_dynamic_range_matches_derived :
    (∀ Δt b D : ℚ, D ≠ 0 →
      pgr_s1007_gwArrivalLagFromBound_s (pgr_s987_gwFractionalSpeedBound Δt D) D = Δt ∧
      pgr_s987_gwFractionalSpeedBound (pgr_s1007_gwArrivalLagFromBound_s b D) D = b) ∧
    (pgr_s1003_gwLightTravelTime_s (26 * 30857 * 10 ^ 18) ∈
       Set.Icc (267 * 10 ^ 13 : ℚ) (268 * 10 ^ 13) ∧
     pgr_s1003_gwLightTravelTime_s (26 * 30857 * 10 ^ 18) /
       pgr_s1003_gwLightTravelTime_s (40 * 30857 * 10 ^ 18) = 13 / 20) ∧
    ((hulse_taylor_ratio.value + hulse_taylor_ratio.uncertainty) /
       (hulse_taylor_ratio.value - hulse_taylor_ratio.uncertainty) = 9999 / 9967 ∧
     (9999 / 9967 : ℚ) ∈ Set.Icc (1003 / 1000 : ℚ) (1004 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := HulseTaylorTest) ∧
    TestablePrediction.isConsistent (alpha := GWSpeedTest) := by
  refine ⟨?_,
          ⟨by rw [Set.mem_Icc]; norm_num [pgr_s1003_gwLightTravelTime_s],
           by norm_num [pgr_s1003_gwLightTravelTime_s]⟩,
          ⟨by norm_num [hulse_taylor_ratio],
           by rw [Set.mem_Icc]; norm_num⟩,
          hulseTaylorTest_consistent,
          gwSpeedTest_consistent⟩
  intro Δt b D hD
  have hc : (299792458 : ℚ) ≠ 0 := by norm_num
  unfold pgr_s1007_gwArrivalLagFromBound_s pgr_s987_gwFractionalSpeedBound
    pgr_s1003_gwLightTravelTime_s
  constructor <;> (field_simp [hD, hc]; try ring)

/-- **Derived PPN Shapiro–perihelion excess syzygies and Cassini–LLR excess ratio.**
    Proves that `4 * pgr_s1007_ppnShapiroExcess γ - 3 * pgr_s1003_ppnPerihelionExcess γ β = β - 1`,
    `pgr_s995_ppnDeflectionFactor γ + pgr_s1007_ppnShapiroExcess γ = γ`, and
    `6 * pgr_s1003_ppnPerihelionExcess γ β + pgr_w5_nordtvedtParameter γ β = 6 * pgr_s1007_ppnShapiroExcess γ + 2 * (β - 1)`,
    and evaluates the Cassini–LLR Shapiro-to-perihelion excess ratio `63 / 2 ∈ [31, 32]` and
    central Nordtvedt parameter `143 / 1000000 ∈ [14 × 10⁻⁵, 15 × 10⁻⁵]`. -/
theorem pgr_s1011_ppn_excess_sum_matches_derived :
    (∀ γ β : ℝ,
      4 * pgr_s1007_ppnShapiroExcess γ - 3 * pgr_s1003_ppnPerihelionExcess γ β = β - 1 ∧
      pgr_s995_ppnDeflectionFactor γ + pgr_s1007_ppnShapiroExcess γ = γ ∧
      6 * pgr_s1003_ppnPerihelionExcess γ β + pgr_w5_nordtvedtParameter γ β =
        6 * pgr_s1007_ppnShapiroExcess γ + 2 * (β - 1)) ∧
    (pgr_s1007_ppnShapiroExcess (ppn_gamma.value : ℝ) /
       pgr_s1003_ppnPerihelionExcess (ppn_gamma.value : ℝ) (ppn_beta.value : ℝ) = 63 / 2 ∧
     (63 / 2 : ℝ) ∈ Set.Icc (31 : ℝ) 32) ∧
    (pgr_w5_nordtvedtParameter (ppn_gamma.value : ℝ) (ppn_beta.value : ℝ) = 143 / 1000000 ∧
     (143 / 1000000 : ℝ) ∈ Set.Icc (14 / 100000 : ℝ) (15 / 100000)) ∧
    TestablePrediction.isConsistent (alpha := PPNGammaTest) ∧
    TestablePrediction.isConsistent (alpha := PPNBetaTest) := by
  refine ⟨?_,
          ⟨by norm_num [pgr_s1007_ppnShapiroExcess, pgr_s995_ppnDeflectionFactor,
                        pgr_s1003_ppnPerihelionExcess, pgr_w5_perihelionFactor,
                        ppn_gamma, ppn_beta],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [pgr_w5_nordtvedtParameter, ppn_gamma, ppn_beta],
           by rw [Set.mem_Icc]; norm_num⟩,
          ppnGammaTest_consistent,
          ppnBetaTest_consistent⟩
  intro γ β
  unfold pgr_s1007_ppnShapiroExcess pgr_s995_ppnDeflectionFactor
    pgr_s1003_ppnPerihelionExcess pgr_w5_perihelionFactor pgr_w5_nordtvedtParameter
  refine ⟨by ring, by ring, by ring⟩

/-- **Derived GW170817 arrival-lag difference linearity (`40` Mpc vs `26` Mpc) and Hulse–Taylor SNR.**
    Proves lag-difference linearity for `pgr_s987_gwFractionalSpeedBound` and distance-difference
    linearity for `pgr_s1003_gwLightTravelTime_s`, brackets the `14` Mpc light-travel time difference
    between `40` Mpc and `26` Mpc inside `[1.44 × 10¹⁵, 1.45 × 10¹⁵] s`, and evaluates the
    Hulse–Taylor orbital-decay SNR `9983 / 16 ∈ [623, 624]`. -/
theorem pgr_s1011_gw_lag_diff_matches_derived :
    (∀ Δt₁ Δt₂ D₁ D₂ : ℚ,
      pgr_s987_gwFractionalSpeedBound (Δt₁ - Δt₂) D₁ =
        pgr_s987_gwFractionalSpeedBound Δt₁ D₁ - pgr_s987_gwFractionalSpeedBound Δt₂ D₁ ∧
      pgr_s1003_gwLightTravelTime_s D₂ - pgr_s1003_gwLightTravelTime_s D₁ =
        pgr_s1003_gwLightTravelTime_s (D₂ - D₁)) ∧
    pgr_s1003_gwLightTravelTime_s (40 * 30857 * 10 ^ 18) -
      pgr_s1003_gwLightTravelTime_s (26 * 30857 * 10 ^ 18) ∈
      Set.Icc (144 * 10 ^ 13 : ℚ) (145 * 10 ^ 13) ∧
    (hulse_taylor_ratio.value / hulse_taylor_ratio.uncertainty = 9983 / 16 ∧
     (9983 / 16 : ℚ) ∈ Set.Icc (623 : ℚ) 624) ∧
    TestablePrediction.isConsistent (alpha := HulseTaylorTest) ∧
    TestablePrediction.isConsistent (alpha := GWSpeedTest) := by
  refine ⟨?_,
          by rw [Set.mem_Icc]; norm_num [pgr_s1003_gwLightTravelTime_s],
          ⟨by norm_num [hulse_taylor_ratio],
           by rw [Set.mem_Icc]; norm_num⟩,
          hulseTaylorTest_consistent,
          gwSpeedTest_consistent⟩
  intro Δt₁ Δt₂ D₁ D₂
  unfold pgr_s987_gwFractionalSpeedBound pgr_s1003_gwLightTravelTime_s
  constructor <;> ring

example : pgr_w5_nordtvedtParameter 1 1 = 0 :=
  pgr_w5_nordtvedt_ppn_matches_derived.1

#check ppnShapiroFactor
#check pgr_w5_nordtvedtParameter
#check pgr_w5_perihelionFactor
#check pgr_s987_betaFromGammaNordtvedt
#check pgr_s987_gwFractionalSpeedBound
#check pgr_s995_ppnDeflectionFactor
#check pgr_s1003_ppnPerihelionExcess
#check pgr_s1003_gwLightTravelTime_s
#check pgr_s1007_ppnShapiroExcess
#check pgr_s1007_gwArrivalLagFromBound_s
#check cassini_ppn_null_matches_derived
#check cassini_shapiro_factor_matches_derived
#check pgr_w5_nordtvedt_ppn_matches_derived
#check pgr_w5_perihelion_and_gw_speed_matches_derived
#check pgr_s987_ppn_syzygy_and_sep_beta_matches_derived
#check pgr_s987_hulse_taylor_and_gw_lighttravel_matches_derived
#check pgr_s991_shapiro_perihelion_inversion_and_overlap_matches_derived
#check pgr_s991_gw_upper_lag_and_quadrupole_band_matches_derived
#check pgr_s995_deflection_perihelion_nordtvedt_elimination_matches_derived
#check pgr_s995_hulse_taylor_deficit_and_gw_lag_window_matches_derived
#check pgr_s999_gamma_elimination_and_cassini_llr_pull_matches_derived
#check pgr_s999_gw_distance_scaling_and_hulse_taylor_pull_matches_derived
#check pgr_s1003_ppn_perihelion_excess_and_joint_chi_sq_matches_derived
#check pgr_s1003_gw_light_travel_time_and_hulse_taylor_chi_sq_matches_derived
#check pgr_s1007_ppn_shapiro_excess_and_nordtvedt_reconstruction_matches_derived
#check pgr_s1007_gw_lag_inversion_and_hulse_taylor_dynamic_range_matches_derived
#check pgr_s1011_ppn_excess_sum_matches_derived
#check pgr_s1011_gw_lag_diff_matches_derived

assert_pure_kernel cassini_ppn_null_matches_derived
assert_pure_kernel cassini_shapiro_factor_matches_derived
assert_pure_kernel pgr_w5_nordtvedt_ppn_matches_derived
assert_pure_kernel pgr_w5_perihelion_and_gw_speed_matches_derived
assert_pure_kernel pgr_s987_ppn_syzygy_and_sep_beta_matches_derived
assert_pure_kernel pgr_s987_hulse_taylor_and_gw_lighttravel_matches_derived
assert_pure_kernel pgr_s991_shapiro_perihelion_inversion_and_overlap_matches_derived
assert_pure_kernel pgr_s991_gw_upper_lag_and_quadrupole_band_matches_derived
assert_pure_kernel pgr_s995_deflection_perihelion_nordtvedt_elimination_matches_derived
assert_pure_kernel pgr_s995_hulse_taylor_deficit_and_gw_lag_window_matches_derived
assert_pure_kernel pgr_s999_gamma_elimination_and_cassini_llr_pull_matches_derived
assert_pure_kernel pgr_s999_gw_distance_scaling_and_hulse_taylor_pull_matches_derived
assert_pure_kernel pgr_s1003_ppn_perihelion_excess_and_joint_chi_sq_matches_derived
assert_pure_kernel pgr_s1003_gw_light_travel_time_and_hulse_taylor_chi_sq_matches_derived
assert_pure_kernel pgr_s1007_ppn_shapiro_excess_and_nordtvedt_reconstruction_matches_derived
assert_pure_kernel pgr_s1007_gw_lag_inversion_and_hulse_taylor_dynamic_range_matches_derived
assert_pure_kernel pgr_s1011_ppn_excess_sum_matches_derived
assert_pure_kernel pgr_s1011_gw_lag_diff_matches_derived

end PhysProof
