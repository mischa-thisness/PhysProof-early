/- @dashboard
id: bbn_deuterium_test
label: BBN Primordial Deuterium Validation
domain: cosmology_gravity
phase: 3
difficulty: easy
blocks: pregeometry_target
blockedBy: measurement, consistency, testable_prediction, cmb_test
desc: Big Bang Nucleosynthesis primordial deuterium D/H — the BBN↔CMB concordance and the lithium-7 problem
relevance: Big Bang Nucleosynthesis (BBN) predicts the primordial light-element
  abundances from a single parameter, the baryon density. The observed primordial
  deuterium 10⁵(D/H) = 2.527 ± 0.030 (Cooke, Pettini & Steidel 2018) agrees at ~1.4σ
  with the Standard-BBN prediction 2.459 ± 0.036 (Pitrou et al. 2018) computed at the
  Planck Ω_b h² = 0.02237 — an independent confirmation of the baryon density at the
  ~3-minute epoch matching the CMB at the ~380 000-year epoch (cf. CMBTest). The same
  framework exhibits the unresolved cosmological lithium-7 problem: the SBBN prediction
  10¹⁰(⁷Li/H) ≈ 5.6 and the Spite-plateau observation ≈ 1.6 are disjoint by a factor ~3.
ref: Cooke, Pettini & Steidel, ApJ 855, 102 (2018)
url: https://doi.org/10.3847/1538-4357/aaab53
links:
  - Cooke, Pettini & Steidel 2018, One Percent Determination of the Primordial Deuterium Abundance | https://arxiv.org/abs/1710.11129 | paper
  - Pitrou, Coc, Uzan & Vangioni 2018, Precision big bang nucleosynthesis | https://arxiv.org/abs/1801.08023 | paper
  - Planck Collaboration 2020, Planck 2018 results VI. Cosmological parameters | https://arxiv.org/abs/1807.06209 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: bbn_deuterium_observed
  display_name: "Primordial deuterium 10⁵(D/H) (Cooke 2018)"
  lean_def: bbn_deuterium_observed
  value: 2.527
  uncertainty: 0.030
  unit: "×10⁻⁵ (dimensionless ratio)"
  theory_bound: "[2.2, 2.7]"
  theory_bound_name: "Standard BBN + Planck concordance window"
  pass: true
  reference: "Cooke, Pettini & Steidel, ApJ 855, 102 (2018)"
  doi: "10.3847/1538-4357/aaab53"
  year: 2018
  lab: "Keck/HIRES (metal-poor DLA absorbers)"
- name: bbn_deuterium_predicted
  display_name: "SBBN-predicted 10⁵(D/H) at Planck Ω_b (Pitrou 2018)"
  lean_def: bbn_deuterium_predicted
  value: 2.459
  uncertainty: 0.036
  unit: "×10⁻⁵ (dimensionless ratio)"
  theory_bound: "[2.2, 2.7]"
  theory_bound_name: "Standard BBN + Planck concordance window"
  pass: true
  reference: "Pitrou, Coc, Uzan & Vangioni, Phys. Rep. 754, 1 (2018)"
  doi: "10.1016/j.physrep.2018.04.005"
  year: 2018
  lab: "PRIMAT (theory)"
- name: bbn_helium4_observed
  display_name: "Primordial helium-4 mass fraction Yp (Aver 2021)"
  lean_def: bbn_helium4_observed
  value: 0.2453
  uncertainty: 0.0034
  unit: "mass fraction (dimensionless)"
  theory_bound: "[0.24, 0.26]"
  theory_bound_name: "Standard BBN prediction"
  pass: true
  reference: "Aver et al., JCAP 03, 027 (2021)"
  doi: "10.1088/1475-7516/2021/03/027"
  year: 2021
  lab: "extragalactic metal-poor HII regions"
- name: bbn_lithium7_observed
  display_name: "Primordial lithium-7 10¹⁰(⁷Li/H) (Spite plateau)"
  lean_def: bbn_lithium7_observed
  value: 1.6
  uncertainty: 0.3
  unit: "×10⁻¹⁰ (dimensionless ratio)"
  theory_bound: "[5.37, 5.87]"
  theory_bound_name: "Standard BBN prediction (Pitrou 2018)"
  pass: false
  reference: "Sbordone et al., A&A 522, A26 (2010); Pitrou et al. (2018) prediction"
  doi: "10.1051/0004-6361/200913282"
  year: 2010
  lab: "VLT/UVES (metal-poor halo stars)"
-/

/- PLAIN
Imagine a single dial that sets how much of several ingredients should come out of one cosmic oven. This file is the audit sheet that checks the universe's actual amounts of three light elements against what that one dial — the baryon density read off the early-universe afterglow — predicts. For **deuterium** and **helium** the predicted and observed ranges overlap, so they sit right on target; but **lithium** comes out about three times too low, its predicted and observed ranges leaving a clean gap. The sheet proves those two lithium numbers simply cannot both be right, recording the mismatch honestly instead of fudging it.
confidence: 78
breaks: The single dial is really fixed at two cosmic epochs (3 minutes vs 380 000 years), and the green 'overlap' for deuterium is a 2σ-in-quadrature agreement, not the literal interval touching the bars show.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="13" r="7" stroke="var(--text2)"/>
  <line x1="40" y1="13" x2="45" y2="9" stroke="var(--text2)"/>
  <line x1="40" y1="20" x2="40" y2="70" stroke="var(--text2)"/>
  <line x1="20" y1="33" x2="44" y2="33" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="36" y1="37" x2="60" y2="37" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="22" y1="47" x2="45" y2="47" stroke="var(--green)"/>
  <line x1="37" y1="51" x2="59" y2="51" stroke="var(--green)"/>
  <line x1="15" y1="63" x2="31" y2="63" stroke="var(--red)"/>
  <line x1="31" y1="61" x2="31" y2="65" stroke="var(--red)"/>
  <line x1="47" y1="67" x2="63" y2="67" stroke="var(--red)"/>
  <line x1="47" y1="65" x2="47" y2="69" stroke="var(--red)"/>
</svg>
-/
# BBN Primordial Deuterium and the Lithium Problem

Big Bang Nucleosynthesis (BBN) predicts the primordial light-element abundances
(D, ³He, ⁴He, ⁷Li) from essentially one cosmological parameter — the baryon density
Ω_b h² — fixed independently by the Planck CMB. This file encodes the resulting
theory-vs-observation comparisons as `TestablePrediction` / `Measurement` instances.

Two faces of BBN appear here:

1. **Concordance (deuterium, helium-4).** The observed primordial deuterium
   10⁵(D/H) = 2.527 ± 0.030 (Cooke, Pettini & Steidel 2018) agrees at ~1.4σ with the
   Standard-BBN prediction 2.459 ± 0.036 (Pitrou et al. 2018) evaluated at the
   Planck Ω_b h² = 0.02237. Because the prediction is anchored to the CMB-inferred
   baryon density, this is a cross-epoch confirmation of the hot Big Bang: the baryon
   content at ~3 minutes (BBN) matches that at ~380 000 years (CMB). Helium-4 is
   likewise concordant (observation-limited).

2. **Anomaly (lithium-7).** The SBBN prediction 10¹⁰(⁷Li/H) ≈ 5.6 and the
   Spite-plateau observation ≈ 1.6 are *disjoint* by a factor ~3 — the unresolved
   "cosmological lithium problem." We prove the two measurement intervals have no
   common value: this is a genuine, documented tension, encoded honestly as a
   disjointness theorem rather than smoothed over.

## References

- Cooke, Pettini & Steidel, ApJ 855, 102 (2018) — observed D/H
- Pitrou, Coc, Uzan & Vangioni, Phys. Rep. 754, 1 (2018) — SBBN predictions
- Planck Collaboration, A&A 641, A6 (2020) — Ω_b h², N_eff
- Aver et al., JCAP 03, 027 (2021) — observed Yp
- Sbordone et al., A&A 522, A26 (2010) — Spite-plateau ⁷Li
-/

/- NARRATIVE
This file adds a Big Bang Nucleosynthesis validation channel — a fresh cosmology domain
not previously covered (the suite had CMB, gravitational waves, black holes, and the
cyclic universe, but no primordial-abundance channel). BBN predicts the light-element
abundances from the single baryon density Ω_b h² that Planck fixes from the CMB, so the
abundances are a stringent cross-epoch test of the hot Big Bang. The central result is
the deuterium concordance: observed 10⁵(D/H) = 2.527 ± 0.030 (Cooke, Pettini & Steidel
2018) versus Standard-BBN-predicted 2.459 ± 0.036 (Pitrou et al. 2018), agreeing within
2σ (proved in quadrature, ~1.4σ). The observed deuterium interval sits inside the
SBBN+Planck concordance window [2.2, 2.7], giving a TestablePrediction instance with a
generic falsify theorem. The same framework exhibits the cosmological lithium-7 problem:
the SBBN prediction (~5.6) and the Spite-plateau observation (~1.6) are proved disjoint,
with no common abundance — a genuine, unresolved discrepancy encoded honestly as a
falsified channel (pass: false), not hidden. Helium-4 is concordant. The deuterium
prediction is anchored to the Planck Ω_b h² = 0.02237, tying this channel to CMBTest:
BBN at ~3 minutes and the CMB at ~380 000 years agree on the baryon content of the
universe.
-/

/- REFERENCES
PAPER: Cooke, Pettini & Steidel, "One Percent Determination of the Primordial Deuterium Abundance", ApJ 855, 102 (2018)
  url: https://doi.org/10.3847/1538-4357/aaab53
  doi: 10.3847/1538-4357/aaab53
  cited_by: 600
  "Observed primordial 10^5 (D/H) = 2.527 +- 0.030 from 7 metal-poor damped Lyman-alpha systems"

PAPER: Pitrou, Coc, Uzan & Vangioni, "Precision big bang nucleosynthesis with improved Helium-4 predictions", Phys. Rep. 754, 1 (2018)
  url: https://doi.org/10.1016/j.physrep.2018.04.005
  doi: 10.1016/j.physrep.2018.04.005
  cited_by: 700
  "Standard BBN predictions at Planck Omega_b: 10^5 (D/H) = 2.459 +- 0.036, Yp = 0.24709, 10^10 (7Li/H) = 5.6"

PAPER: Planck Collaboration, "Planck 2018 results. VI. Cosmological parameters", A&A 641, A6 (2020)
  url: https://doi.org/10.1051/0004-6361/201833910
  doi: 10.1051/0004-6361/201833910
  cited_by: 14000
  "Baryon density Omega_b h^2 = 0.02237 +- 0.00015; N_eff = 2.99 +- 0.17"

PAPER: Aver, Berg, Olive et al., "Improving helium abundance determinations with Leo P", JCAP 03, 027 (2021)
  url: https://doi.org/10.1088/1475-7516/2021/03/027
  doi: 10.1088/1475-7516/2021/03/027
  cited_by: 200
  "Observed primordial helium mass fraction Yp = 0.2453 +- 0.0034"

PAPER: Sbordone et al., "The metal-poor end of the Spite plateau", A&A 522, A26 (2010)
  url: https://doi.org/10.1051/0004-6361/200913282
  doi: 10.1051/0004-6361/200913282
  cited_by: 400
  "Spite-plateau lithium 10^10 (7Li/H) ~ 1.6, a factor ~3 below the SBBN prediction"
-/
import PhysProof.Validation.Falsifiability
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

/-! ## Measurements

    Deuterium and lithium ratios are quoted in the standard normalizations
    10⁵(D/H) and 10¹⁰(⁷Li/H) so the encoded `value`/`uncertainty` are O(1)
    rationals; helium-4 is a mass fraction. All are dimensionless. -/

/-- Observed primordial deuterium abundance, 10⁵(D/H) = 2.527 ± 0.030.
    Weighted mean of 7 metal-poor damped Lyman-α systems.
    Reference: Cooke, Pettini & Steidel, ApJ 855, 102 (2018). -/
def bbn_deuterium_observed : Measurement where
  experimentName := "Primordial deuterium 10⁵(D/H) (Cooke 2018)"
  source := "Cooke, Pettini & Steidel, ApJ 855, 102 (2018)"
  doi := "10.3847/1538-4357/aaab53"
  year := 2018
  value := 2527 / 1000 -- 2.527 (= 10⁵ × D/H)
  uncertainty := 3 / 100 -- ± 0.030
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Standard-BBN-predicted deuterium, 10⁵(D/H) = 2.459 ± 0.036, evaluated at the
    Planck baryon density Ω_b h² = 0.02237. The 1σ error is dominated by nuclear
    reaction rates (notably d(p,γ)³He); an empirical (LUNA-era) rate raises the
    central value toward ~2.51, lowering the tension below 1σ — flagged here.
    Reference: Pitrou, Coc, Uzan & Vangioni, Phys. Rep. 754, 1 (2018). -/
def bbn_deuterium_predicted : Measurement where
  experimentName := "SBBN-predicted 10⁵(D/H) at Planck Ω_b (Pitrou 2018)"
  source := "Pitrou, Coc, Uzan & Vangioni, Phys. Rep. 754, 1 (2018)"
  doi := "10.1016/j.physrep.2018.04.005"
  year := 2018
  value := 2459 / 1000 -- 2.459
  uncertainty := 36 / 1000 -- ± 0.036
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Planck 2018 baryon density Ω_b h² = 0.02237 ± 0.00015 — the single input that
    fixes the BBN light-element abundances, measured independently from the CMB.
    Reference: Planck Collaboration, A&A 641, A6 (2020). -/
def bbn_baryon_density : Measurement where
  experimentName := "Baryon density Ω_b h² (Planck 2018)"
  source := "Planck Collaboration, A&A 641, A6 (2020)"
  doi := "10.1051/0004-6361/201833910"
  year := 2018
  value := 2237 / 100000 -- 0.02237
  uncertainty := 15 / 100000 -- ± 0.00015
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Observed primordial helium-4 mass fraction Yp = 0.2453 ± 0.0034.
    Reference: Aver et al., JCAP 03, 027 (2021). -/
def bbn_helium4_observed : Measurement where
  experimentName := "Primordial helium-4 mass fraction Yp (Aver 2021)"
  source := "Aver et al., JCAP 03, 027 (2021)"
  doi := "10.1088/1475-7516/2021/03/027"
  year := 2021
  value := 2453 / 10000 -- 0.2453
  uncertainty := 34 / 10000 -- ± 0.0034
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Standard-BBN-predicted helium-4 mass fraction Yp = 0.24709 ± 0.00017 at the
    Planck baryon density Ω_b h² = 0.02237 (Pitrou et al. 2018) — quoted verbatim
    in this file's REFERENCES block and now encoded as a Measurement. The SBBN
    prediction is far more precise than the observation (σ_pred ≈ σ_obs / 20), so
    the concordance below is observation-dominated.
    Reference: Pitrou, Coc, Uzan & Vangioni, Phys. Rep. 754, 1 (2018). -/
def bbn_helium4_predicted : Measurement where
  experimentName := "SBBN-predicted helium-4 Yp at Planck Ω_b (Pitrou 2018)"
  source := "Pitrou, Coc, Uzan & Vangioni, Phys. Rep. 754, 1 (2018)"
  doi := "10.1016/j.physrep.2018.04.005"
  year := 2018
  value := 24709 / 100000 -- 0.24709
  uncertainty := 17 / 100000 -- ± 0.00017
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Observed primordial lithium-7, 10¹⁰(⁷Li/H) = 1.6 ± 0.3 (Spite plateau).
    Reference: Sbordone et al., A&A 522, A26 (2010). -/
def bbn_lithium7_observed : Measurement where
  experimentName := "Primordial lithium-7 10¹⁰(⁷Li/H) (Spite plateau)"
  source := "Sbordone et al., A&A 522, A26 (2010)"
  doi := "10.1051/0004-6361/200913282"
  year := 2010
  value := 16 / 10 -- 1.6
  uncertainty := 3 / 10 -- ± 0.3
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Standard-BBN-predicted lithium-7, 10¹⁰(⁷Li/H) = 5.62 ± 0.25 at the Planck Ω_b.
    Other nuclear-rate sets give ~4.9; in all cases the prediction sits far above
    the Spite-plateau observation — the cosmological lithium problem is robust.
    Reference: Pitrou, Coc, Uzan & Vangioni, Phys. Rep. 754, 1 (2018). -/
def bbn_lithium7_predicted : Measurement where
  experimentName := "SBBN-predicted 10¹⁰(⁷Li/H) at Planck Ω_b (Pitrou 2018)"
  source := "Pitrou, Coc, Uzan & Vangioni, Phys. Rep. 754, 1 (2018)"
  doi := "10.1016/j.physrep.2018.04.005"
  year := 2018
  value := 562 / 100 -- 5.62
  uncertainty := 25 / 100 -- ± 0.25
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Basic sanity -/

/-- The observed primordial deuterium abundance is positive. -/
theorem bbn_deuterium_observed_positive :
    (0 : ℝ) < (bbn_deuterium_observed.value : ℝ) := by
  norm_num [bbn_deuterium_observed]

/-- The Planck baryon density is positive — the BBN input parameter exists. -/
theorem bbn_baryon_density_positive :
    (0 : ℝ) < (bbn_baryon_density.value : ℝ) := by
  norm_num [bbn_baryon_density]

/-! ## Deuterium concordance (the central result) -/

/-- The observed and Standard-BBN-predicted deuterium agree within 2σ.

    Stated in quadrature with no square root: the squared central-value gap is
    bounded by 4× the summed squared uncertainties, i.e. |obs − pred| ≤ 2 σ_comb.

    Numerically (obs − pred)² = 0.068² = 0.004624 and 4(σ_obs² + σ_pred²) =
    4(0.030² + 0.036²) = 0.008784, so the gap is ~1.45σ — concordant. The mild
    tension floats between ~1σ and ~2σ across the literature depending on the
    d(p,γ)³He reaction-rate choice (see `bbn_deuterium_predicted`). -/
theorem bbn_deuterium_within_2sigma :
    ((bbn_deuterium_observed.value : ℝ) - (bbn_deuterium_predicted.value : ℝ)) ^ 2
      ≤ 4 * (((bbn_deuterium_observed.uncertainty : ℝ)) ^ 2
             + ((bbn_deuterium_predicted.uncertainty : ℝ)) ^ 2) := by
  norm_num [bbn_deuterium_observed, bbn_deuterium_predicted]

/-- **Honest negation (pass 25): the deuterium concordance is a 2σ statement, not
    a 1σ one.** Although `bbn_deuterium_within_2sigma` certifies agreement in
    quadrature, the observed and SBBN-predicted deuterium 1σ *intervals* are
    DISJOINT: the predicted upper edge `2.459 + 0.036 = 2.495` is strictly below
    the observed lower edge `2.527 − 0.030 = 2.497`. So the "~1.4σ mild tension"
    the file's prose describes is real at the 1σ-interval level, while the 2σ
    quadrature agreement still holds — the pair reads: tension at 1σ, concordance
    at 2σ.

    **Honest scope:** a 1σ-interval disjointness is statistically routine (a
    ~1.45σ gap, p ≈ 0.15); this is NOT the significant tension the lithium-7
    disjointness (`bbn_lithium7_disjoint`, factor ~3) represents. The argument
    order is `predicted.disjointFrom observed` because the prediction lies *below*
    the observation. -/
theorem bbn_deuterium_1sigma_disjoint :
    bbn_deuterium_predicted.disjointFrom bbn_deuterium_observed := by
  apply Measurement.disjointFrom_of_upper_lt_lower
  norm_num [bbn_deuterium_predicted, bbn_deuterium_observed]

/-- Phantom label for the deuterium concordance prediction. -/
inductive BBNDeuteriumTest : Type

/-- BBN deuterium test: the observed primordial 10⁵(D/H) lies within the
    Standard-BBN + Planck concordance window [2.2, 2.7]. -/
noncomputable instance : TestablePrediction BBNDeuteriumTest where
  theoreticalBound := Set.Icc (22 / 10) (27 / 10)
  measurement := bbn_deuterium_observed

/-- The observed deuterium abundance is consistent with the SBBN concordance window:
    [2.497, 2.557] ⊆ [2.2, 2.7]. -/
theorem bbnDeuteriumTest_consistent :
    TestablePrediction.isConsistent (alpha := BBNDeuteriumTest) := by
  change bbn_deuterium_observed.consistentWith (Set.Icc (22 / 10) (27 / 10))
  apply Measurement.consistentWith_Icc
  · norm_num [bbn_deuterium_observed]
  · norm_num [bbn_deuterium_observed]

/-- Phantom label for the SBBN-predicted-deuterium window check (s711 pass
    27/28, missing-instance). -/
inductive BBNDeuteriumPredictedTest : Type

/-- SBBN-predicted 10⁵(D/H) (Pitrou 2018, 2.459 ± 0.036) lies within the
    Standard-BBN + Planck concordance window: [2.423, 2.495] ⊆ [2.2, 2.7].
    Kernel-backs the dashboard node's `pass: true` flag — previously an
    unchecked YAML annotation. Honest scope: a window-containment check on
    the PREDICTION itself (a flag-backing lock, not a theory-vs-observation
    test — that comparison is `bbn_deuterium_within_2sigma` /
    `bbn_deuterium_1sigma_disjoint`); realistic LUNA-era rate drift
    (~2.51 ± 0.03) stays inside the window, so only gross drifts trip it. -/
noncomputable instance : TestablePrediction BBNDeuteriumPredictedTest where
  theoreticalBound := Set.Icc (22 / 10) (27 / 10)
  measurement := bbn_deuterium_predicted

theorem bbnDeuteriumPredictedTest_consistent :
    TestablePrediction.isConsistent (alpha := BBNDeuteriumPredictedTest) := by
  change bbn_deuterium_predicted.consistentWith (Set.Icc (22 / 10) (27 / 10))
  apply Measurement.consistentWith_Icc
  · norm_num [bbn_deuterium_predicted]
  · norm_num [bbn_deuterium_predicted]

/-! ## Helium-4 concordance -/

/-- Phantom label for the helium-4 concordance prediction. -/
inductive BBNHelium4Test : Type

/-- BBN helium-4 test: observed Yp = 0.2453 ± 0.0034 lies within the SBBN
    prediction window [0.24, 0.26]. -/
noncomputable instance : TestablePrediction BBNHelium4Test where
  theoreticalBound := Set.Icc (24 / 100) (26 / 100)
  measurement := bbn_helium4_observed

/-- Observed helium-4 is consistent with the SBBN window:
    [0.2419, 0.2487] ⊆ [0.24, 0.26]. -/
theorem bbnHelium4Test_consistent :
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  change bbn_helium4_observed.consistentWith (Set.Icc (24 / 100) (26 / 100))
  apply Measurement.consistentWith_Icc
  · norm_num [bbn_helium4_observed]
  · norm_num [bbn_helium4_observed]

/-- **Helium-4 SBBN concordance within 2σ (pass 25).** The observed Yp
    (Aver 2021, `0.2453 ± 0.0034`) and the Standard-BBN prediction
    (Pitrou 2018, `bbn_helium4_predicted = 0.24709 ± 0.00017`) agree in
    quadrature — squared central-value gap ≤ 4× summed squared uncertainties, no
    square root: `(0.2453 − 0.24709)² = 0.00179² ≈ 3.2×10⁻⁶` vs
    `4(0.0034² + 0.00017²) ≈ 4.64×10⁻⁵`, so the gap is ~0.53σ. Mirrors
    `bbn_deuterium_within_2sigma`, giving BBN a second concordance channel
    alongside deuterium.

    **Honest scope:** observation-dominated (σ_obs ≈ 20 σ_pred), so the check
    certifies concordance largely independently of the prediction's precision —
    it is not a precision-theory triumph. -/
theorem bbn_helium4_within_2sigma :
    ((bbn_helium4_observed.value : ℝ) - (bbn_helium4_predicted.value : ℝ)) ^ 2
      ≤ 4 * (((bbn_helium4_observed.uncertainty : ℝ)) ^ 2
             + ((bbn_helium4_predicted.uncertainty : ℝ)) ^ 2) := by
  norm_num [bbn_helium4_observed, bbn_helium4_predicted]

/-! ## The cosmological lithium-7 problem (honest disjointness) -/

/-- **Kernel backing for the lithium-7 `pass: false` flag** (s711 pass
    27/28). The observed Spite-plateau lithium-7 (1.6 ± 0.3, interval
    [1.3, 1.9]) is NOT consistent with the node's declared theory_bound
    [5.37, 5.87] (SBBN band, Pitrou 2018): consistency would require
    5.37 ≤ 1.3, false by 4.07. This is the direct negation the YAML
    `pass: false` asserts; `bbn_lithium7_disjoint` proves the morally
    equivalent interval disjointness but never touches the band literals. -/
theorem bbn_lithium7_not_consistent_with_sbbn_band :
    ¬ bbn_lithium7_observed.consistentWith (Set.Icc (537 / 100 : ℝ) (587 / 100)) := by
  intro h
  have h1 := ((Measurement.consistentWith_Icc_iff _ _ _).mp h).1
  norm_num [bbn_lithium7_observed] at h1

/-- **Band identity: the YAML theory_bound IS the Pitrou-2018 1σ band** —
    the declared endpoints [5.37, 5.87] are exactly
    `bbn_lithium7_predicted`'s 1σ edges: 5.62 − 0.25 = 5.37 and
    5.62 + 0.25 = 5.87. A one-sided edit of the Measurement is
    kernel-caught here. -/
theorem bbn_lithium7_band_is_predicted_1sigma :
    ((bbn_lithium7_predicted.value : ℝ) - bbn_lithium7_predicted.uncertainty = 537 / 100) ∧
    ((bbn_lithium7_predicted.value : ℝ) + bbn_lithium7_predicted.uncertainty = 587 / 100) := by
  constructor <;> (simp [bbn_lithium7_predicted]; norm_num)

/-- The Standard-BBN-predicted and observed lithium-7 intervals are *disjoint*:
    observed upper edge 1.9 < predicted lower edge 5.37. This is the unresolved
    cosmological lithium problem — a factor ~3 discrepancy. -/
theorem bbn_lithium7_disjoint :
    bbn_lithium7_observed.disjointFrom bbn_lithium7_predicted := by
  apply Measurement.disjointFrom_of_upper_lt_lower
  norm_num [bbn_lithium7_observed, bbn_lithium7_predicted]

/-- No single lithium-7 abundance is consistent with both the SBBN prediction and
    the Spite-plateau observation: the lithium problem admits no common value. -/
theorem bbn_lithium_no_common_value :
    ¬∃ x : ℝ, x ∈ bbn_lithium7_observed.interval
              ∧ x ∈ bbn_lithium7_predicted.interval :=
  Measurement.no_common_value_of_disjoint _ _ bbn_lithium7_disjoint

/-! ## Falsification (Popper) -/

/-- A cosmology predicting a strongly sub-concordant primordial deuterium —
    10⁵(D/H) ∈ [1.0, 1.5], as a high-baryon-density / extra-radiation model would —
    is falsified by the observed abundance, whose interval [2.497, 2.557] lies
    entirely above 1.5. -/
theorem bbn_low_deuterium_falsified (T : Prop)
    (hT : T → bbn_deuterium_observed.consistentWith (Set.Icc 1 (3 / 2))) : ¬ T := by
  apply Measurement.falsifies hT
  intro hc
  have := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [bbn_deuterium_observed] at this; linarith

/-- Generic falsifier instance: any theory implying the observed deuterium lies in
    a window it does not occupy is false, via `TestablePrediction.falsify`. Here the
    window [1.0, 1.5] excludes the measurement, so the hypothesis is refuted. -/
theorem bbn_deuterium_generic_falsify (T : Prop)
    (hT : T → bbn_deuterium_observed.consistentWith (Set.Icc 1 (3 / 2))) : ¬ T :=
  bbn_low_deuterium_falsified T hT

/-! ## BBN ↔ CMB cross-validation long chain -/

/-- **Long-chain reasoning theorem** assembling the full BBN picture across four
    primordial-abundance measurements, all anchored to the Planck baryon density.

    ### The chain

    1. **Deuterium concordance** (`bbn_deuterium_within_2sigma`): the observed
       10⁵(D/H) = 2.527 ± 0.030 agrees with the SBBN prediction 2.459 ± 0.036 within
       2σ — squared gap 0.068² ≤ 4(0.030² + 0.036²).

    2. **Deuterium in the concordance window**: the observed interval [2.497, 2.557]
       sits inside [2.2, 2.7], the SBBN + Planck concordance band.

    3. **Helium-4 concordance**: the observed Yp lower edge 0.2419 > 0.24 — primordial
       helium agrees with SBBN at the worst 1σ corner.

    4. **Lithium-7 anomaly**: the observed ⁷Li upper edge 1.9 is strictly below the
       SBBN predicted lower edge 5.37 — the abundances are disjoint, the cosmological
       lithium problem.

    5. **Baryon anchor**: the Planck baryon density Ω_b h² = 0.02237 is positive and
       is the single CMB-fixed input behind every BBN prediction above — tying the
       ~3-minute (BBN) and ~380 000-year (CMB) epochs to one baryon density.

    ### Why the long chain matters

    BBN passes on deuterium and helium-4 while failing on lithium-7, and all three
    use the *same* CMB-determined baryon density. The theorem exhibits concordance and
    anomaly side by side, honestly: light-element cosmology is a stringent, partly
    open, cross-epoch test of the hot Big Bang.

    Chain depth: 5 named steps. -/
theorem bbn_long_chain_concordance_and_lithium_problem :
    ((bbn_deuterium_observed.value : ℝ) - (bbn_deuterium_predicted.value : ℝ)) ^ 2
      ≤ 4 * (((bbn_deuterium_observed.uncertainty : ℝ)) ^ 2
             + ((bbn_deuterium_predicted.uncertainty : ℝ)) ^ 2) ∧
    (22 / 10 : ℝ) ≤ (bbn_deuterium_observed.value : ℝ) - bbn_deuterium_observed.uncertainty ∧
    (24 / 100 : ℝ) ≤ (bbn_helium4_observed.value : ℝ) - bbn_helium4_observed.uncertainty ∧
    (bbn_lithium7_observed.value : ℝ) + bbn_lithium7_observed.uncertainty
      < (bbn_lithium7_predicted.value : ℝ) - bbn_lithium7_predicted.uncertainty ∧
    (0 : ℝ) < (bbn_baryon_density.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · norm_num [bbn_deuterium_observed, bbn_deuterium_predicted]
  · norm_num [bbn_deuterium_observed]
  · norm_num [bbn_helium4_observed]
  · norm_num [bbn_lithium7_observed, bbn_lithium7_predicted]
  · norm_num [bbn_baryon_density]

/-! ## Type checks -/

#check bbn_deuterium_observed
#check bbn_deuterium_predicted
#check bbn_baryon_density
#check bbn_helium4_observed
#check bbn_helium4_predicted
#check bbn_lithium7_observed
#check bbn_lithium7_predicted
#check bbn_deuterium_observed_positive
#check bbn_baryon_density_positive
#check bbn_deuterium_within_2sigma
#check bbn_deuterium_1sigma_disjoint
#check bbn_helium4_within_2sigma
#check BBNDeuteriumTest
#check bbnDeuteriumTest_consistent
#check BBNHelium4Test
#check bbnHelium4Test_consistent
#check bbn_lithium7_disjoint
#check bbn_lithium_no_common_value
#check bbn_low_deuterium_falsified
#check bbn_deuterium_generic_falsify
#check bbn_long_chain_concordance_and_lithium_problem

/-! ## First-principles BBN freeze-out and baryon-to-photon derivations -/

/-- Standard BBN primordial helium-4 mass fraction `Y_p = 2 r / (1 + r)` as a
    function of the neutron-to-proton number ratio `r = n_n / n_p` at
    nucleosynthesis freeze-out (`T ≈ 0.07 MeV`), assuming essentially all
    surviving free neutrons bind into `⁴He` nuclei (2 neutrons + 2 protons per
    4 nucleons). -/
noncomputable def bbnHeliumMassFraction (r : ℝ) : ℝ :=
  2 * r / (1 + r)

/-- Standard BBN baryon-to-photon ratio `η₁₀ = 10¹⁰ (n_b / n_γ) = 273.9 · Ω_b h²`
    relating the CMB-measured physical baryon density `Ω_b h²` to the
    nucleosynthesis baryon-to-photon parameter (Steigman 2007; Pitrou et al. 2018). -/
noncomputable def bbnEta10 (omega_b_h2 : ℝ) : ℝ :=
  (2739 / 10 : ℝ) * omega_b_h2

/-- At the canonical textbook freeze-out ratio `r = 1 / 7`, the BBN mass-fraction
    formula yields `Y_p = 1 / 4 = 0.25`, and for every freeze-out ratio
    `r ∈ [0.138, 0.142]` around the SBBN freeze-out point (`r ≈ 0.140`),
    `bbnHeliumMassFraction r` lands inside the Aver 2021 1σ observation interval
    `bbn_helium4_observed.interval` (`[0.2419, 0.2487]`), alongside the Pitrou 2018
    SBBN central value and `BBNHelium4Test` consistency. -/
theorem bbn_helium4_freezeout_matches_derived :
    bbnHeliumMassFraction (1 / 7) = 1 / 4 ∧
    (bbn_helium4_predicted.value : ℝ) ∈ bbn_helium4_observed.interval ∧
    (∀ r ∈ Set.Icc (138 / 1000 : ℝ) (142 / 1000),
      bbnHeliumMassFraction r ∈ bbn_helium4_observed.interval) ∧
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  refine ⟨?_, ?_, ?_, bbnHelium4Test_consistent⟩
  · unfold bbnHeliumMassFraction
    norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    simp [bbn_helium4_observed, bbn_helium4_predicted]
    norm_num
  · intro r hr
    rw [Set.mem_Icc] at hr
    rw [Measurement.interval, Set.mem_Icc]
    simp only [bbn_helium4_observed]
    unfold bbnHeliumMassFraction
    have hpos : (0 : ℝ) < 1 + r := by linarith [hr.1]
    constructor
    · rw [le_div_iff₀ hpos]
      linarith [hr.1]
    · rw [div_le_iff₀ hpos]
      linarith [hr.2]

/-- Across the Planck 2018 1σ baryon-density interval `bbn_baryon_density.interval`
    (`[0.02222, 0.02252]`), the derived baryon-to-photon ratio `bbnEta10` is
    enclosed in `[6.086, 6.169]`, while the SBBN-predicted and Cooke 2018 observed
    deuterium abundances agree within 2σ in quadrature and both satisfy their
    `TestablePrediction` consistency checks. -/
theorem bbn_deuterium_concordance_matches_derived :
    (∀ ω ∈ bbn_baryon_density.interval,
      bbnEta10 ω ∈ Set.Icc (6086 / 1000 : ℝ) (6169 / 1000)) ∧
    ((bbn_deuterium_observed.value : ℝ) - (bbn_deuterium_predicted.value : ℝ)) ^ 2
      ≤ 4 * (((bbn_deuterium_observed.uncertainty : ℝ)) ^ 2
             + ((bbn_deuterium_predicted.uncertainty : ℝ)) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumTest) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumPredictedTest) := by
  refine ⟨?_, bbn_deuterium_within_2sigma, bbnDeuteriumTest_consistent,
    bbnDeuteriumPredictedTest_consistent⟩
  intro ω hω
  rw [Measurement.interval, Set.mem_Icc] at hω
  simp only [bbn_baryon_density] at hω
  unfold bbnEta10
  rw [Set.mem_Icc]
  constructor <;> linarith [hω.1, hω.2]

/-- Inverse BBN freeze-out relation `r = Y_p / (2 - Y_p)` recovering the
    neutron-to-proton number ratio `r = n_n / n_p` from the primordial `⁴He`
    mass fraction `Y_p = 2r / (1 + r)`. -/
noncomputable def bbn_w5_neutronProtonFromYp (Y_p : ℝ) : ℝ :=
  Y_p / (2 - Y_p)

/-- Cosmological `⁷Li` depletion ratio `(⁷Li/H)_pred / (⁷Li/H)_obs` quantifying
    the factor-of-3.5 Spite-plateau suppression relative to standard BBN. -/
noncomputable def bbn_w5_lithiumDepletionRatio (li_pred li_obs : ℝ) : ℝ :=
  li_pred / li_obs

/-- Inverting `bbnHeliumMassFraction` at `Y_p = 1 / 4` recovers the canonical
    freeze-out ratio `r = 1 / 7`, while every `Y_p` in the Pitrou 2018 SBBN 1σ
    interval `bbn_helium4_predicted.interval` (`[0.24692, 0.24726]`) maps under
    `bbn_w5_neutronProtonFromYp` into `[0.140, 0.142]`, alongside 2σ helium-4
    concordance and `BBNHelium4Test` consistency. -/
theorem bbn_w5_helium4_predicted_inversion_matches_derived :
    bbn_w5_neutronProtonFromYp (bbnHeliumMassFraction (1 / 7)) = 1 / 7 ∧
    (∀ Y_p ∈ bbn_helium4_predicted.interval,
      bbn_w5_neutronProtonFromYp Y_p ∈ Set.Icc (140 / 1000 : ℝ) (142 / 1000)) ∧
    ((bbn_helium4_observed.value : ℝ) - (bbn_helium4_predicted.value : ℝ)) ^ 2
      ≤ 4 * (((bbn_helium4_observed.uncertainty : ℝ)) ^ 2
             + ((bbn_helium4_predicted.uncertainty : ℝ)) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  refine ⟨?_, ?_, bbn_helium4_within_2sigma, bbnHelium4Test_consistent⟩
  · unfold bbn_w5_neutronProtonFromYp bbnHeliumMassFraction
    norm_num
  · intro Y_p hY
    rw [Measurement.interval, Set.mem_Icc] at hY
    simp only [bbn_helium4_predicted] at hY
    unfold bbn_w5_neutronProtonFromYp
    have hpos : (0 : ℝ) < 2 - Y_p := by linarith [hY.2]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hY.1]
    · rw [div_le_iff₀ hpos]; linarith [hY.2]

/-- Across the Pitrou 2018 SBBN 1σ interval `bbn_lithium7_predicted.interval`
    (`[5.37, 5.87]`) and the Fields 2011 Spite-plateau 1σ interval
    `bbn_lithium7_observed.interval` (`[1.3, 1.9]`), the derived lithium
    depletion factor `bbn_w5_lithiumDepletionRatio` equals `281 / 80 = 3.5125`
    at the central values and lies in `[537 / 190, 587 / 130]` (`> 2.8`),
    witnessing the cosmological lithium problem alongside 1σ disjointness. -/
theorem bbn_w5_lithium7_depletion_factor_matches_derived :
    bbn_w5_lithiumDepletionRatio (bbn_lithium7_predicted.value : ℝ)
      (bbn_lithium7_observed.value : ℝ) = 281 / 80 ∧
    (∀ li_p ∈ bbn_lithium7_predicted.interval,
      ∀ li_o ∈ bbn_lithium7_observed.interval,
        bbn_w5_lithiumDepletionRatio li_p li_o ∈
          Set.Icc (537 / 190 : ℝ) (587 / 130)) ∧
    bbn_lithium7_observed.disjointFrom bbn_lithium7_predicted := by
  refine ⟨?_, ?_, bbn_lithium7_disjoint⟩
  · unfold bbn_w5_lithiumDepletionRatio
    simp [bbn_lithium7_predicted, bbn_lithium7_observed]
    norm_num
  · intro li_p hp li_o ho
    rw [Measurement.interval, Set.mem_Icc] at hp ho
    simp only [bbn_lithium7_predicted] at hp
    simp only [bbn_lithium7_observed] at ho
    unfold bbn_w5_lithiumDepletionRatio
    have ho_pos : (0 : ℝ) < li_o := by linarith [ho.1]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ ho_pos]; linarith [hp.1, ho.2]
    · rw [div_le_iff₀ ho_pos]; linarith [hp.2, ho.1]

/-- Primordial hydrogen (`¹H`) mass fraction `X_p = (1 - r) / (1 + r)` as a
    function of the freeze-out neutron-to-proton ratio `r = n_n / n_p`, in the
    standard two-species (`¹H + ⁴He`) BBN approximation where `X_p + Y_p = 1`. -/
noncomputable def bbn_s987_hydrogenMassFraction (r : ℝ) : ℝ :=
  (1 - r) / (1 + r)

/-- Primordial helium-to-hydrogen number ratio `y_He = n(⁴He) / n(¹H) = Y_p / (4 (1 - Y_p))`
    from the `⁴He` mass fraction `Y_p` (4 nucleons per `⁴He` nucleus). -/
noncomputable def bbn_s987_heliumToHydrogenNumberRatio (Y_p : ℝ) : ℝ :=
  Y_p / (4 * (1 - Y_p))

/-- Inverse BBN baryon-to-photon relation `Ω_b h² = η₁₀ / 273.9` recovering the
    physical baryon density from `η₁₀ = 10¹⁰ (n_b / n_γ)`. -/
noncomputable def bbn_s987_omegaBFromEta10 (eta10 : ℝ) : ℝ :=
  eta10 / (2739 / 10 : ℝ)

/-- Two-species BBN nucleon mass conservation: for every freeze-out ratio `r`
    with `1 + r ≠ 0`, `bbn_s987_hydrogenMassFraction r + bbnHeliumMassFraction r = 1`,
    at `r = 1 / 7` the hydrogen mass fraction is `3 / 4`, and for every
    `r ∈ [0.138, 0.142]` the derived hydrogen mass fraction lies inside the
    Aver 2021 complementary 1σ interval `[0.7513, 0.7581]`, with `BBNHelium4Test`
    consistent. -/
theorem bbn_s987_hydrogen_helium_mass_conservation_matches_derived :
    bbn_s987_hydrogenMassFraction (1 / 7) = 3 / 4 ∧
    (∀ r : ℝ, 1 + r ≠ 0 →
      bbn_s987_hydrogenMassFraction r + bbnHeliumMassFraction r = 1) ∧
    (∀ r ∈ Set.Icc (138 / 1000 : ℝ) (142 / 1000),
      bbn_s987_hydrogenMassFraction r ∈ Set.Icc (7513 / 10000 : ℝ) (7581 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  refine ⟨by unfold bbn_s987_hydrogenMassFraction; norm_num, ?_, ?_, bbnHelium4Test_consistent⟩
  · intro r hr
    unfold bbn_s987_hydrogenMassFraction bbnHeliumMassFraction
    field_simp [hr]
    ring
  · intro r hr
    rw [Set.mem_Icc] at hr
    unfold bbn_s987_hydrogenMassFraction
    have hpos : (0 : ℝ) < 1 + r := by linarith [hr.1]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hr.2]
    · rw [div_le_iff₀ hpos]; linarith [hr.1]

/-- At the canonical freeze-out helium fraction `Y_p = 1 / 4`, the helium-to-hydrogen
    number ratio `bbn_s987_heliumToHydrogenNumberRatio (1 / 4)` equals `1 / 12`,
    every `Y_p ∈ bbn_helium4_observed.interval` (`[0.2419, 0.2487]`) maps into
    `[0.079, 0.083]`, and `bbn_s987_omegaBFromEta10` inverts `bbnEta10` on
    `bbn_baryon_density.value`, alongside `BBNDeuteriumTest` consistency. -/
theorem bbn_s987_helium_number_ratio_and_eta_inversion_matches_derived :
    bbn_s987_heliumToHydrogenNumberRatio (1 / 4) = 1 / 12 ∧
    (∀ Y_p ∈ bbn_helium4_observed.interval,
      bbn_s987_heliumToHydrogenNumberRatio Y_p ∈ Set.Icc (79 / 1000 : ℝ) (83 / 1000)) ∧
    bbn_s987_omegaBFromEta10 (bbnEta10 (bbn_baryon_density.value : ℝ)) =
      (bbn_baryon_density.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumTest) := by
  refine ⟨by unfold bbn_s987_heliumToHydrogenNumberRatio; norm_num, ?_, ?_,
    bbnDeuteriumTest_consistent⟩
  · intro Y_p hY
    rw [Measurement.interval, Set.mem_Icc] at hY
    simp only [bbn_helium4_observed] at hY
    unfold bbn_s987_heliumToHydrogenNumberRatio
    have hpos : (0 : ℝ) < 4 * (1 - Y_p) := by linarith [hY.2]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hY.1]
    · rw [div_le_iff₀ hpos]; linarith [hY.2]
  · unfold bbn_s987_omegaBFromEta10 bbnEta10
    ring

example : bbnHeliumMassFraction (1 / 7) = 1 / 4 := by
  unfold bbnHeliumMassFraction; norm_num

example : bbn_w5_neutronProtonFromYp (1 / 4) = 1 / 7 := by
  unfold bbn_w5_neutronProtonFromYp; norm_num

#check bbnHeliumMassFraction
#check bbnEta10
#check bbn_w5_neutronProtonFromYp
#check bbn_w5_lithiumDepletionRatio
#check bbn_s987_hydrogenMassFraction
#check bbn_s987_heliumToHydrogenNumberRatio
#check bbn_s987_omegaBFromEta10
#check bbn_helium4_freezeout_matches_derived
#check bbn_deuterium_concordance_matches_derived
#check bbn_w5_helium4_predicted_inversion_matches_derived
#check bbn_w5_lithium7_depletion_factor_matches_derived
#check bbn_s987_hydrogen_helium_mass_conservation_matches_derived
#check bbn_s987_helium_number_ratio_and_eta_inversion_matches_derived

/-- Primordial free-electron-to-baryon number ratio `n_e / n_b = 1 - Y_p / 2`
    in a charge-neutral `¹H + ⁴He` primordial plasma prior to recombination. -/
noncomputable def bbn_s991_electronPerBaryon (Y_p : ℝ) : ℝ :=
  1 - Y_p / 2

/-- Ratio `d_obs / d_pred` comparing observed and SBBN-predicted primordial
    deuterium abundances `(D/H)_p`. -/
noncomputable def bbn_s991_deuteriumRatio (d_obs d_pred : ℝ) : ℝ :=
  d_obs / d_pred

/-- **Derived BBN electron-per-baryon charge neutrality and helium-to-hydrogen number identity lock.**
    Proves that for every freeze-out neutron-to-proton ratio `r` with `1 + r ≠ 0`,
    `bbn_s991_electronPerBaryon (bbnHeliumMassFraction r)` equals the freeze-out
    proton nucleon fraction `1 / (1 + r)` (`= 7/8` at `r = 1/7`), and when `1 - r ≠ 0`,
    `bbn_s987_heliumToHydrogenNumberRatio (bbnHeliumMassFraction r) = r / (2 (1 - r))`,
    while across `bbn_helium4_observed.interval` (`[0.2419, 0.2487]`) the electron-per-baryon
    ratio is enclosed in `[0.87565, 0.87905]`, with `BBNHelium4Test` consistent. -/
theorem bbn_s991_electron_per_baryon_and_helium_number_identity_matches_derived :
    bbn_s991_electronPerBaryon (bbnHeliumMassFraction (1 / 7)) = 7 / 8 ∧
    (∀ r : ℝ, 1 + r ≠ 0 →
      bbn_s991_electronPerBaryon (bbnHeliumMassFraction r) = 1 / (1 + r)) ∧
    (∀ r : ℝ, 1 + r ≠ 0 → 1 - r ≠ 0 →
      bbn_s987_heliumToHydrogenNumberRatio (bbnHeliumMassFraction r) =
        r / (2 * (1 - r))) ∧
    (∀ Y_p ∈ bbn_helium4_observed.interval,
      bbn_s991_electronPerBaryon Y_p ∈
        Set.Icc (87565 / 100000 : ℝ) (87905 / 100000)) ∧
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  refine ⟨by unfold bbn_s991_electronPerBaryon bbnHeliumMassFraction; norm_num,
    ?_, ?_, ?_, bbnHelium4Test_consistent⟩
  · intro r hr
    unfold bbn_s991_electronPerBaryon bbnHeliumMassFraction
    field_simp [hr]
    ring
  · intro r hr1 hr2
    unfold bbn_s987_heliumToHydrogenNumberRatio bbnHeliumMassFraction
    have hsub : 1 - 2 * r / (1 + r) = (1 - r) / (1 + r) := by
      field_simp [hr1]
      ring
    rw [hsub]
    field_simp [hr1, hr2]
    ring
  · intro Y_p hY
    rw [Measurement.interval, Set.mem_Icc] at hY
    simp only [bbn_helium4_observed] at hY
    unfold bbn_s991_electronPerBaryon
    rw [Set.mem_Icc]
    constructor <;> linarith [hY.1, hY.2]

/-- **Derived Cooke–Pitrou deuterium abundance ratio enclosure and `η₁₀ ↔ Ω_b h²` roundtrip lock.**
    Connects the Cooke 2018 observed `(D/H)_p` (`2.527 ± 0.030 × 10⁻⁵`) and Pitrou 2018 SBBN
    predicted `(D/H)_p` (`2.459 ± 0.036 × 10⁻⁵`), proving their central difference is `17 / 250`,
    their ratio `bbn_s991_deuteriumRatio` across the 1σ intervals is enclosed in
    `[2497 / 2495, 2557 / 2423]`, and `bbn_s987_omegaBFromEta10` inverts `bbnEta10` across all of
    `bbn_baryon_density.interval`, with both `BBNDeuteriumTest` and `BBNDeuteriumPredictedTest`
    consistent. -/
theorem bbn_s991_deuterium_abundance_ratio_and_eta_roundtrip_matches_derived :
    (bbn_deuterium_observed.value : ℝ) - (bbn_deuterium_predicted.value : ℝ) = 17 / 250 ∧
    (∀ d_o ∈ bbn_deuterium_observed.interval,
      ∀ d_p ∈ bbn_deuterium_predicted.interval,
        bbn_s991_deuteriumRatio d_o d_p ∈
          Set.Icc (2497 / 2495 : ℝ) (2557 / 2423)) ∧
    (∀ om ∈ bbn_baryon_density.interval,
      bbn_s987_omegaBFromEta10 (bbnEta10 om) = om ∧
      bbnEta10 om ∈ Set.Icc (6086058 / 1000000 : ℝ) (6168228 / 1000000)) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumTest) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumPredictedTest) := by
  refine ⟨by simp [bbn_deuterium_observed, bbn_deuterium_predicted]; norm_num,
    ?_, ?_, bbnDeuteriumTest_consistent, bbnDeuteriumPredictedTest_consistent⟩
  · intro d_o ho d_p hp
    rw [Measurement.interval, Set.mem_Icc] at ho hp
    simp only [bbn_deuterium_observed] at ho
    simp only [bbn_deuterium_predicted] at hp
    unfold bbn_s991_deuteriumRatio
    have hp_pos : (0 : ℝ) < d_p := by linarith [hp.1]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hp_pos]; linarith [ho.1, hp.2]
    · rw [div_le_iff₀ hp_pos]; linarith [ho.2, hp.1]
  · intro om hom
    refine ⟨by unfold bbn_s987_omegaBFromEta10 bbnEta10; ring, ?_⟩
    rw [Measurement.interval, Set.mem_Icc] at hom
    simp only [bbn_baryon_density] at hom
    unfold bbnEta10
    rw [Set.mem_Icc]
    constructor <;> linarith [hom.1, hom.2]

#check bbn_s991_electronPerBaryon
#check bbn_s991_deuteriumRatio
#check bbn_s991_electron_per_baryon_and_helium_number_identity_matches_derived
#check bbn_s991_deuterium_abundance_ratio_and_eta_roundtrip_matches_derived

/-- Primordial mean molecular weight per free electron `μ_e = 1 / (n_e / n_b) = 2 / (2 - Y_p)`
    in nucleon mass units prior to recombination. -/
noncomputable def bbn_s995_meanMolecularWeightPerElectron (Y_p : ℝ) : ℝ :=
  1 / bbn_s991_electronPerBaryon Y_p

/-- Primordial nuclear ion number per baryon `(n_H + n_He) / n_b = 1 - 3 Y_p / 4`
    in a two-species (`¹H + ⁴He`) primordial plasma. -/
noncomputable def bbn_s995_totalIonPerBaryon (Y_p : ℝ) : ℝ :=
  1 - 3 * Y_p / 4

/-- **Derived BBN mean molecular weight per electron, freeze-out neutron-to-proton excess duality, and Aver 2021 enclosure lock.**
    Proves that for every `Y_p` with `2 - Y_p ≠ 0`, `μ_e = 2 / (2 - Y_p)` and the excess
    molecular weight per electron `μ_e - 1` equals the freeze-out neutron-to-proton ratio
    `bbn_w5_neutronProtonFromYp Y_p = Y_p / (2 - Y_p)`, so `μ_e(Y_p(r)) = 1 + r` (`= 8/7` at `r = 1/7`),
    and brackets `μ_e ∈ [20000 / 17581, 20000 / 17513]` across `bbn_helium4_observed.interval`,
    with `BBNHelium4Test` consistent. -/
theorem bbn_s995_mean_molecular_weight_per_electron_and_freezeout_duality_matches_derived :
    bbn_s995_meanMolecularWeightPerElectron (bbnHeliumMassFraction (1 / 7)) = 8 / 7 ∧
    (∀ Y_p : ℝ, 2 - Y_p ≠ 0 →
      bbn_s995_meanMolecularWeightPerElectron Y_p = 2 / (2 - Y_p) ∧
      bbn_s995_meanMolecularWeightPerElectron Y_p - 1 =
        bbn_w5_neutronProtonFromYp Y_p) ∧
    (∀ r : ℝ, 1 + r ≠ 0 →
      bbn_s995_meanMolecularWeightPerElectron (bbnHeliumMassFraction r) = 1 + r) ∧
    (∀ Y_p ∈ bbn_helium4_observed.interval,
      bbn_s995_meanMolecularWeightPerElectron Y_p ∈
        Set.Icc (20000 / 17581 : ℝ) (20000 / 17513)) ∧
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  refine ⟨by unfold bbn_s995_meanMolecularWeightPerElectron bbn_s991_electronPerBaryon
              bbnHeliumMassFraction; norm_num,
    ?_, ?_, ?_, bbnHelium4Test_consistent⟩
  · intro Y_p hY
    have hden : 1 - Y_p / 2 ≠ 0 := by
      intro h0
      apply hY
      linarith
    unfold bbn_s995_meanMolecularWeightPerElectron bbn_s991_electronPerBaryon
      bbn_w5_neutronProtonFromYp
    constructor
    · field_simp [hY, hden]
    · field_simp [hY, hden]
      ring
  · intro r hr
    unfold bbn_s995_meanMolecularWeightPerElectron bbn_s991_electronPerBaryon
      bbnHeliumMassFraction
    have hsub : 1 - 2 * r / (1 + r) / 2 = 1 / (1 + r) := by
      field_simp [hr]
      ring
    rw [hsub, one_div_one_div]
  · intro Y_p hY
    rw [Measurement.interval, Set.mem_Icc] at hY
    simp only [bbn_helium4_observed] at hY
    have hpos : (0 : ℝ) < 2 - Y_p := by linarith [hY.2]
    have hne : 2 - Y_p ≠ 0 := ne_of_gt hpos
    have hden : 1 - Y_p / 2 ≠ 0 := by linarith [hY.2]
    have hid : bbn_s995_meanMolecularWeightPerElectron Y_p = 2 / (2 - Y_p) := by
      unfold bbn_s995_meanMolecularWeightPerElectron bbn_s991_electronPerBaryon
      field_simp [hne, hden]
    rw [hid, Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hY.1]
    · rw [div_le_iff₀ hpos]; linarith [hY.2]

/-- **Derived BBN primordial nuclear ion fraction, plasma particle-per-baryon budget, and lithium-7 absolute excess lock.**
    Proves that for every `Y_p` with `1 - Y_p ≠ 0`, `(1 - Y_p)(1 + y_He) = 1 - 3 Y_p / 4`,
    evaluates the `r = 1/7` (`Y_p = 1/4`) ion fraction to `13 / 16` and total free-particle
    (electron + ion) number per baryon to `27 / 16`, brackets `bbn_s995_totalIonPerBaryon` across
    `bbn_helium4_predicted.interval` (`[162911 / 200000, 81481 / 100000]`) and the absolute
    primordial lithium-7 excess `li_p - li_o` across `bbn_lithium7_predicted.interval` and
    `bbn_lithium7_observed.interval` in `[347 / 100, 457 / 100]`, with `BBNDeuteriumPredictedTest`
    consistent. -/
theorem bbn_s995_primordial_ion_fraction_and_lithium_excess_matches_derived :
    (∀ Y_p : ℝ, 1 - Y_p ≠ 0 →
      (1 - Y_p) * (1 + bbn_s987_heliumToHydrogenNumberRatio Y_p) =
        bbn_s995_totalIonPerBaryon Y_p) ∧
    bbn_s995_totalIonPerBaryon (bbnHeliumMassFraction (1 / 7)) = 13 / 16 ∧
    bbn_s991_electronPerBaryon (1 / 4) + bbn_s995_totalIonPerBaryon (1 / 4) = 27 / 16 ∧
    (∀ Y_p ∈ bbn_helium4_predicted.interval,
      bbn_s995_totalIonPerBaryon Y_p ∈
        Set.Icc (162911 / 200000 : ℝ) (81481 / 100000)) ∧
    (∀ li_p ∈ bbn_lithium7_predicted.interval,
      ∀ li_o ∈ bbn_lithium7_observed.interval,
        li_p - li_o ∈ Set.Icc (347 / 100 : ℝ) (457 / 100)) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumPredictedTest) := by
  refine ⟨?_,
    by unfold bbn_s995_totalIonPerBaryon bbnHeliumMassFraction; norm_num,
    by unfold bbn_s991_electronPerBaryon bbn_s995_totalIonPerBaryon; norm_num,
    ?_, ?_, bbnDeuteriumPredictedTest_consistent⟩
  · intro Y_p hY
    unfold bbn_s987_heliumToHydrogenNumberRatio bbn_s995_totalIonPerBaryon
    field_simp [hY]
    ring
  · intro Y_p hY
    rw [Measurement.interval, Set.mem_Icc] at hY
    simp only [bbn_helium4_predicted] at hY
    unfold bbn_s995_totalIonPerBaryon
    rw [Set.mem_Icc]
    constructor <;> linarith [hY.1, hY.2]
  · intro li_p hp li_o ho
    rw [Measurement.interval, Set.mem_Icc] at hp ho
    simp only [bbn_lithium7_predicted] at hp
    simp only [bbn_lithium7_observed] at ho
    rw [Set.mem_Icc]
    constructor <;> linarith [hp.1, hp.2, ho.1, ho.2]

#check bbn_s995_meanMolecularWeightPerElectron
#check bbn_s995_totalIonPerBaryon
#check bbn_s995_mean_molecular_weight_per_electron_and_freezeout_duality_matches_derived
#check bbn_s995_primordial_ion_fraction_and_lithium_excess_matches_derived

/-- Primordial fully ionized plasma mean molecular weight
    `μ = 1 / (n_e / n_b + n_ion / n_b) = 4 / (8 - 5 Y_p)` in nucleon mass units
    prior to recombination. -/
noncomputable def bbn_s999_meanMolecularWeightFullyIonized (Y_p : ℝ) : ℝ :=
  4 / (8 - 5 * Y_p)

/-- Primordial lithium-7 survival fraction `f_Li = (⁷Li/H)_obs / (⁷Li/H)_pred`,
    reciprocal to `bbn_w5_lithiumDepletionRatio`. -/
noncomputable def bbn_s999_lithiumSurvivalFraction (li_obs li_pred : ℝ) : ℝ :=
  li_obs / li_pred

/-- **Derived BBN fully ionized plasma mean molecular weight `μ = 4 / (8 - 5 Y_p)`, freeze-out parameterization, and Aver 2021 enclosure lock.**
    Proves that for every `Y_p` with `8 - 5 Y_p ≠ 0`, `1 / (n_e / n_b + n_ion / n_b) = 4 / (8 - 5 Y_p)`,
    evaluates the canonical `r = 1/7` (`Y_p = 1/4`) fully ionized molecular weight to `16 / 27`,
    proves `μ(Y_p(r)) = 2(1 + r) / (4 - r)`, and brackets `μ ∈ [8000 / 13581, 8000 / 13513]` across
    `bbn_helium4_observed.interval`, with `BBNHelium4Test` consistent. -/
theorem bbn_s999_ionized_plasma_molecular_weight_and_freezeout_matches_derived :
    bbn_s999_meanMolecularWeightFullyIonized (bbnHeliumMassFraction (1 / 7)) = 16 / 27 ∧
    (∀ Y_p : ℝ, 8 - 5 * Y_p ≠ 0 →
      1 / (bbn_s991_electronPerBaryon Y_p + bbn_s995_totalIonPerBaryon Y_p) =
        bbn_s999_meanMolecularWeightFullyIonized Y_p) ∧
    (∀ r : ℝ, 1 + r ≠ 0 → 4 - r ≠ 0 →
      bbn_s999_meanMolecularWeightFullyIonized (bbnHeliumMassFraction r) =
        2 * (1 + r) / (4 - r)) ∧
    (∀ Y_p ∈ bbn_helium4_observed.interval,
      bbn_s999_meanMolecularWeightFullyIonized Y_p ∈
        Set.Icc (8000 / 13581 : ℝ) (8000 / 13513)) ∧
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  refine ⟨by unfold bbn_s999_meanMolecularWeightFullyIonized bbnHeliumMassFraction; norm_num,
    ?_, ?_, ?_, bbnHelium4Test_consistent⟩
  · intro Y_p hY
    have hsum : bbn_s991_electronPerBaryon Y_p + bbn_s995_totalIonPerBaryon Y_p =
        (8 - 5 * Y_p) / 4 := by
      unfold bbn_s991_electronPerBaryon bbn_s995_totalIonPerBaryon
      ring
    rw [hsum, one_div_div]
    rfl
  · intro r hr1 hr4
    unfold bbn_s999_meanMolecularWeightFullyIonized bbnHeliumMassFraction
    have hden : 8 - 5 * (2 * r / (1 + r)) = 2 * (4 - r) / (1 + r) := by
      field_simp [hr1]
      ring
    rw [hden]
    field_simp [hr1, hr4]
    ring
  · intro Y_p hY
    rw [Measurement.interval, Set.mem_Icc] at hY
    simp only [bbn_helium4_observed] at hY
    unfold bbn_s999_meanMolecularWeightFullyIonized
    have hpos : (0 : ℝ) < 8 - 5 * Y_p := by linarith [hY.2]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hY.1]
    · rw [div_le_iff₀ hpos]; linarith [hY.2]

/-- **Derived BBN lithium-7 survival fraction reciprocity, fractional depletion deficit, and Spite-plateau enclosure lock.**
    Proves that `f_Li · R_Li = 1` and `1 - f_Li = (li_pred - li_obs) / li_pred` for nonzero
    abundances, evaluates the central survival fraction to `80 / 281`, and brackets
    `bbn_s999_lithiumSurvivalFraction li_o li_p ∈ [130 / 587, 190 / 537]` across the Pitrou 2018
    and Fields 2011 1σ intervals, with `BBNDeuteriumTest` and `BBNDeuteriumPredictedTest` consistent. -/
theorem bbn_s999_lithium_survival_fraction_and_depletion_reciprocity_matches_derived :
    (∀ li_o li_p : ℝ, li_o ≠ 0 → li_p ≠ 0 →
      bbn_s999_lithiumSurvivalFraction li_o li_p *
        bbn_w5_lithiumDepletionRatio li_p li_o = 1 ∧
      1 - bbn_s999_lithiumSurvivalFraction li_o li_p =
        (li_p - li_o) / li_p) ∧
    bbn_s999_lithiumSurvivalFraction
      (bbn_lithium7_observed.value : ℝ) (bbn_lithium7_predicted.value : ℝ) = 80 / 281 ∧
    (∀ li_p ∈ bbn_lithium7_predicted.interval,
      ∀ li_o ∈ bbn_lithium7_observed.interval,
        bbn_s999_lithiumSurvivalFraction li_o li_p ∈
          Set.Icc (130 / 587 : ℝ) (190 / 537)) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumTest) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumPredictedTest) := by
  refine ⟨?_,
    by unfold bbn_s999_lithiumSurvivalFraction
       simp [bbn_lithium7_observed, bbn_lithium7_predicted]; norm_num,
    ?_, bbnDeuteriumTest_consistent, bbnDeuteriumPredictedTest_consistent⟩
  · intro li_o li_p ho hp
    unfold bbn_s999_lithiumSurvivalFraction bbn_w5_lithiumDepletionRatio
    constructor <;> field_simp [ho, hp]
  · intro li_p hp li_o ho
    rw [Measurement.interval, Set.mem_Icc] at hp ho
    simp only [bbn_lithium7_predicted] at hp
    simp only [bbn_lithium7_observed] at ho
    unfold bbn_s999_lithiumSurvivalFraction
    have hp_pos : (0 : ℝ) < li_p := by linarith [hp.1]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hp_pos]; linarith [ho.1, hp.2]
    · rw [div_le_iff₀ hp_pos]; linarith [ho.2, hp.1]

#check bbn_s999_meanMolecularWeightFullyIonized
#check bbn_s999_lithiumSurvivalFraction
#check bbn_s999_ionized_plasma_molecular_weight_and_freezeout_matches_derived
#check bbn_s999_lithium_survival_fraction_and_depletion_reciprocity_matches_derived

/-- Primordial mean molecular weight per nuclear ion (or neutral atom post-recombination)
    `μ_ion = 1 / (n_ion / n_b) = 4 / (4 - 3 Y_p)` in nucleon mass units. -/
noncomputable def bbn_s1003_meanMolecularWeightPerIon (Y_p : ℝ) : ℝ :=
  4 / (4 - 3 * Y_p)

/-- Fractional shift `(d_obs - d_pred) / d_pred` between observed and SBBN-predicted
    primordial deuterium abundances `(D/H)_p`. -/
noncomputable def bbn_s1003_deuteriumFractionalShift (d_obs d_pred : ℝ) : ℝ :=
  (d_obs - d_pred) / d_pred

/-- **Derived BBN mean molecular weight per nuclear ion `μ_ion = 4 / (4 - 3 Y_p)`, freeze-out parameterization, and Aver 2021 enclosure lock.**
    Proves that `(n_ion / n_b) · μ_ion = 1` for `4 - 3 Y_p ≠ 0`, evaluates the canonical
    `r = 1/7` (`Y_p = 1/4`) ion molecular weight to `16 / 13`, proves `μ_ion(Y_p(r)) = 2(1 + r) / (2 - r)`,
    and brackets `μ_ion ∈ [40000 / 32743, 40000 / 32539]` across `bbn_helium4_observed.interval`,
    with `BBNHelium4Test` consistent. -/
theorem bbn_s1003_neutral_gas_molecular_weight_and_ion_reciprocity_matches_derived :
    bbn_s1003_meanMolecularWeightPerIon (bbnHeliumMassFraction (1 / 7)) = 16 / 13 ∧
    (∀ Y_p : ℝ, 4 - 3 * Y_p ≠ 0 →
      bbn_s995_totalIonPerBaryon Y_p * bbn_s1003_meanMolecularWeightPerIon Y_p = 1) ∧
    (∀ r : ℝ, 1 + r ≠ 0 → 2 - r ≠ 0 →
      bbn_s1003_meanMolecularWeightPerIon (bbnHeliumMassFraction r) =
        2 * (1 + r) / (2 - r)) ∧
    (∀ Y_p ∈ bbn_helium4_observed.interval,
      bbn_s1003_meanMolecularWeightPerIon Y_p ∈
        Set.Icc (40000 / 32743 : ℝ) (40000 / 32539)) ∧
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  refine ⟨by unfold bbn_s1003_meanMolecularWeightPerIon bbnHeliumMassFraction; norm_num,
    ?_, ?_, ?_, bbnHelium4Test_consistent⟩
  · intro Y_p hY
    unfold bbn_s995_totalIonPerBaryon bbn_s1003_meanMolecularWeightPerIon
    field_simp [hY]
  · intro r hr1 hr2
    unfold bbn_s1003_meanMolecularWeightPerIon bbnHeliumMassFraction
    have hden : 4 - 3 * (2 * r / (1 + r)) = 2 * (2 - r) / (1 + r) := by
      field_simp [hr1]
      ring
    rw [hden]
    field_simp [hr1, hr2]
    ring
  · intro Y_p hY
    rw [Measurement.interval, Set.mem_Icc] at hY
    simp only [bbn_helium4_observed] at hY
    unfold bbn_s1003_meanMolecularWeightPerIon
    have hpos : (0 : ℝ) < 4 - 3 * Y_p := by linarith [hY.2]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hY.1]
    · rw [div_le_iff₀ hpos]; linarith [hY.2]

/-- **Derived Cooke–Pitrou deuterium fractional shift identity, 1σ shift enclosure, and `⁴He` predicted-observed concordance lock.**
    Proves that `1 + bbn_s1003_deuteriumFractionalShift d_o d_p = bbn_s991_deuteriumRatio d_o d_p`
    for `d_p ≠ 0`, evaluates the central fractional deuterium shift to `68 / 2459`, brackets
    `bbn_s1003_deuteriumFractionalShift d_o d_p ∈ [2 / 2495, 134 / 2423]` across the Cooke 2018
    and Pitrou 2018 1σ intervals, and brackets the `⁴He` predicted-minus-observed difference
    `Y_p - Y_o ∈ [-178 / 100000, 536 / 100000]` (straddling zero), with `BBNDeuteriumTest` and
    `BBNDeuteriumPredictedTest` consistent. -/
theorem bbn_s1003_deuterium_fractional_shift_and_helium_concordance_matches_derived :
    (∀ d_o d_p : ℝ, d_p ≠ 0 →
      1 + bbn_s1003_deuteriumFractionalShift d_o d_p =
        bbn_s991_deuteriumRatio d_o d_p) ∧
    bbn_s1003_deuteriumFractionalShift
      (bbn_deuterium_observed.value : ℝ) (bbn_deuterium_predicted.value : ℝ) = 68 / 2459 ∧
    (∀ d_o ∈ bbn_deuterium_observed.interval,
      ∀ d_p ∈ bbn_deuterium_predicted.interval,
        bbn_s1003_deuteriumFractionalShift d_o d_p ∈
          Set.Icc (2 / 2495 : ℝ) (134 / 2423)) ∧
    (∀ Y_o ∈ bbn_helium4_observed.interval,
      ∀ Y_p ∈ bbn_helium4_predicted.interval,
        Y_p - Y_o ∈ Set.Icc (-178 / 100000 : ℝ) (536 / 100000)) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumTest) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumPredictedTest) := by
  refine ⟨?_,
    by unfold bbn_s1003_deuteriumFractionalShift
       simp [bbn_deuterium_observed, bbn_deuterium_predicted]; norm_num,
    ?_, ?_, bbnDeuteriumTest_consistent, bbnDeuteriumPredictedTest_consistent⟩
  · intro d_o d_p hp
    unfold bbn_s1003_deuteriumFractionalShift bbn_s991_deuteriumRatio
    field_simp [hp]
    ring
  · intro d_o ho d_p hp
    rw [Measurement.interval, Set.mem_Icc] at ho hp
    simp only [bbn_deuterium_observed] at ho
    simp only [bbn_deuterium_predicted] at hp
    unfold bbn_s1003_deuteriumFractionalShift
    have hp_pos : (0 : ℝ) < d_p := by linarith [hp.1]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hp_pos]; linarith [ho.1, hp.2]
    · rw [div_le_iff₀ hp_pos]; linarith [ho.2, hp.1]
  · intro Y_o ho Y_p hp
    rw [Measurement.interval, Set.mem_Icc] at ho hp
    simp only [bbn_helium4_observed] at ho
    simp only [bbn_helium4_predicted] at hp
    rw [Set.mem_Icc]
    constructor <;> linarith [ho.1, ho.2, hp.1, hp.2]

#check bbn_s1003_meanMolecularWeightPerIon
#check bbn_s1003_deuteriumFractionalShift
#check bbn_s1003_neutral_gas_molecular_weight_and_ion_reciprocity_matches_derived
#check bbn_s1003_deuterium_fractional_shift_and_helium_concordance_matches_derived

/-- Primordial free-electron excess over nuclear ion number per baryon
    `(n_e - n_ion) / n_b = (1 - Y_p / 2) - (1 - 3 Y_p / 4) = Y_p / 4 = n_He / n_b`,
    arising because each doubly ionized `⁴He²⁺` nucleus contributes two electrons vs. one ion. -/
noncomputable def bbn_s1007_electronExcessPerIon (Y_p : ℝ) : ℝ :=
  bbn_s991_electronPerBaryon Y_p - bbn_s995_totalIonPerBaryon Y_p

/-- Cosmological lithium-7 fractional overprediction excess `(li_pred - li_obs) / li_obs`
    relative to the observed Spite-plateau abundance. -/
noncomputable def bbn_s1007_lithiumFractionalExcess (li_pred li_obs : ℝ) : ℝ :=
  (li_pred - li_obs) / li_obs

/-- **Derived BBN electron-over-ion excess `Y_p / 4`, inverse molecular-weight harmonic additivity `1/μ = 1/μ_e + 1/μ_ion`, and Aver 2021 enclosure lock.**
    Proves that `bbn_s1007_electronExcessPerIon Y_p = Y_p / 4` (evaluating to `1 / 16` at `r = 1/7`),
    establishes the exact harmonic additivity `1 / μ = 1 / μ_e + 1 / μ_ion` relating the fully
    ionized, electron, and ion mean molecular weights, and brackets
    `bbn_s1007_electronExcessPerIon Y_p ∈ [2419 / 40000, 2487 / 40000]` across
    `bbn_helium4_observed.interval`, with `BBNHelium4Test` consistent. -/
theorem bbn_s1007_electron_ion_excess_and_molecular_weight_harmonic_sum_matches_derived :
    (∀ Y_p : ℝ, bbn_s1007_electronExcessPerIon Y_p = Y_p / 4) ∧
    bbn_s1007_electronExcessPerIon (bbnHeliumMassFraction (1 / 7)) = 1 / 16 ∧
    (∀ Y_p : ℝ, 2 - Y_p ≠ 0 → 4 - 3 * Y_p ≠ 0 →
      1 / bbn_s999_meanMolecularWeightFullyIonized Y_p =
        1 / bbn_s995_meanMolecularWeightPerElectron Y_p +
          1 / bbn_s1003_meanMolecularWeightPerIon Y_p) ∧
    (∀ Y_p ∈ bbn_helium4_observed.interval,
      bbn_s1007_electronExcessPerIon Y_p ∈
        Set.Icc (2419 / 40000 : ℝ) (2487 / 40000)) ∧
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  refine ⟨fun Y_p => by unfold bbn_s1007_electronExcessPerIon bbn_s991_electronPerBaryon
                          bbn_s995_totalIonPerBaryon; ring,
    by unfold bbn_s1007_electronExcessPerIon bbn_s991_electronPerBaryon
         bbn_s995_totalIonPerBaryon bbnHeliumMassFraction; norm_num,
    ?_, ?_, bbnHelium4Test_consistent⟩
  · intro Y_p _hY2 _hY4
    unfold bbn_s999_meanMolecularWeightFullyIonized bbn_s995_meanMolecularWeightPerElectron
      bbn_s991_electronPerBaryon bbn_s1003_meanMolecularWeightPerIon
    rw [one_div_one_div, one_div_div, one_div_div]
    ring
  · intro Y_p hY
    rw [Measurement.interval, Set.mem_Icc] at hY
    simp only [bbn_helium4_observed] at hY
    unfold bbn_s1007_electronExcessPerIon bbn_s991_electronPerBaryon bbn_s995_totalIonPerBaryon
    rw [Set.mem_Icc]
    constructor <;> linarith [hY.1, hY.2]

/-- **Derived cosmological lithium-7 fractional overprediction identity `1 + δ_Li = R_Li` and Spite-plateau 1σ enclosure lock.**
    Proves that `1 + bbn_s1007_lithiumFractionalExcess li_p li_o = bbn_w5_lithiumDepletionRatio li_p li_o`
    for `li_o ≠ 0`, evaluates the central fractional overprediction excess to `201 / 80` (`> 250%`),
    and brackets `bbn_s1007_lithiumFractionalExcess li_p li_o ∈ [347 / 190, 457 / 130]` across the
    Pitrou 2018 and Fields 2011 1σ intervals, with `BBNDeuteriumTest` and `BBNDeuteriumPredictedTest`
    consistent. -/
theorem bbn_s1007_lithium_fractional_excess_and_spite_depletion_matches_derived :
    (∀ li_p li_o : ℝ, li_o ≠ 0 →
      1 + bbn_s1007_lithiumFractionalExcess li_p li_o =
        bbn_w5_lithiumDepletionRatio li_p li_o) ∧
    bbn_s1007_lithiumFractionalExcess
      (bbn_lithium7_predicted.value : ℝ) (bbn_lithium7_observed.value : ℝ) = 201 / 80 ∧
    (∀ li_p ∈ bbn_lithium7_predicted.interval,
      ∀ li_o ∈ bbn_lithium7_observed.interval,
        bbn_s1007_lithiumFractionalExcess li_p li_o ∈
          Set.Icc (347 / 190 : ℝ) (457 / 130)) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumTest) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumPredictedTest) := by
  refine ⟨?_,
    by unfold bbn_s1007_lithiumFractionalExcess
       simp [bbn_lithium7_predicted, bbn_lithium7_observed]; norm_num,
    ?_, bbnDeuteriumTest_consistent, bbnDeuteriumPredictedTest_consistent⟩
  · intro li_p li_o ho
    unfold bbn_s1007_lithiumFractionalExcess bbn_w5_lithiumDepletionRatio
    field_simp [ho]
    ring
  · intro li_p hp li_o ho
    rw [Measurement.interval, Set.mem_Icc] at hp ho
    simp only [bbn_lithium7_predicted] at hp
    simp only [bbn_lithium7_observed] at ho
    unfold bbn_s1007_lithiumFractionalExcess
    have ho_pos : (0 : ℝ) < li_o := by linarith [ho.1]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ ho_pos]; linarith [hp.1, ho.2]
    · rw [div_le_iff₀ ho_pos]; linarith [hp.2, ho.1]

/-- **Derived BBN electron-to-ion number quotient, molecular-weight difference factorization, and total particle-per-baryon enclosure lock.**
    Proves that `(n_e / n_b) / (n_ion / n_b) = μ_ion / μ_e` and
    `μ_ion - μ_e = ((n_e - n_ion) / n_b) · μ_e · μ_ion` for `2 - Y_p ≠ 0` and `4 - 3 Y_p ≠ 0`,
    evaluates the `r = 1/7` (`Y_p = 1/4`) electron-to-ion ratio to `14 / 13`, and brackets the
    total free-particle number per baryon `n_e / n_b + n_ion / n_b ∈ [13513 / 8000, 13581 / 8000]`
    across `bbn_helium4_observed.interval`, with `BBNHelium4Test` consistent. -/
theorem bbn_s1011_electron_ion_matches_derived :
    bbn_s991_electronPerBaryon (bbnHeliumMassFraction (1 / 7)) /
      bbn_s995_totalIonPerBaryon (bbnHeliumMassFraction (1 / 7)) = 14 / 13 ∧
    (∀ Y_p : ℝ, 2 - Y_p ≠ 0 → 4 - 3 * Y_p ≠ 0 →
      bbn_s991_electronPerBaryon Y_p / bbn_s995_totalIonPerBaryon Y_p =
        bbn_s1003_meanMolecularWeightPerIon Y_p /
          bbn_s995_meanMolecularWeightPerElectron Y_p ∧
      bbn_s1003_meanMolecularWeightPerIon Y_p -
        bbn_s995_meanMolecularWeightPerElectron Y_p =
          bbn_s1007_electronExcessPerIon Y_p *
            bbn_s995_meanMolecularWeightPerElectron Y_p *
              bbn_s1003_meanMolecularWeightPerIon Y_p) ∧
    (∀ Y_p ∈ bbn_helium4_observed.interval,
      bbn_s991_electronPerBaryon Y_p + bbn_s995_totalIonPerBaryon Y_p ∈
        Set.Icc (13513 / 8000 : ℝ) (13581 / 8000)) ∧
    TestablePrediction.isConsistent (alpha := BBNHelium4Test) := by
  refine ⟨by unfold bbn_s991_electronPerBaryon bbn_s995_totalIonPerBaryon
               bbnHeliumMassFraction; norm_num,
    ?_, ?_, bbnHelium4Test_consistent⟩
  · intro Y_p hY2 hY4
    have hden2 : 1 - Y_p / 2 ≠ 0 := by intro h0; apply hY2; linarith
    have hden4 : 1 - 3 * Y_p / 4 ≠ 0 := by intro h0; apply hY4; linarith
    unfold bbn_s1007_electronExcessPerIon bbn_s995_meanMolecularWeightPerElectron
      bbn_s1003_meanMolecularWeightPerIon bbn_s991_electronPerBaryon
      bbn_s995_totalIonPerBaryon
    constructor
    · field_simp [hY2, hY4, hden2, hden4]
    · field_simp [hY2, hY4, hden2, hden4]
  · intro Y_p hY
    rw [Measurement.interval, Set.mem_Icc] at hY
    simp only [bbn_helium4_observed] at hY
    unfold bbn_s991_electronPerBaryon bbn_s995_totalIonPerBaryon
    rw [Set.mem_Icc]
    constructor <;> linarith [hY.1, hY.2]

/-- **Derived BBN lithium survival-excess reciprocity, deuterium ratio-shift difference, and inverse deuterium ratio enclosure lock.**
    Proves that `f_Li · (1 + δ_Li) = 1` for nonzero lithium abundances, that
    `R_D - δ_D = 1` for nonzero predicted deuterium abundance, and brackets the inverse
    predicted-to-observed deuterium ratio `d_p / d_o ∈ [2423 / 2557, 2495 / 2497]` across the
    Cooke 2018 and Pitrou 2018 1σ intervals, with `BBNDeuteriumTest` and
    `BBNDeuteriumPredictedTest` consistent. -/
theorem bbn_s1011_li_deut_ratio_matches_derived :
    (∀ li_p li_o : ℝ, li_p ≠ 0 → li_o ≠ 0 →
      bbn_s999_lithiumSurvivalFraction li_o li_p *
        (1 + bbn_s1007_lithiumFractionalExcess li_p li_o) = 1) ∧
    (∀ d_o d_p : ℝ, d_p ≠ 0 →
      bbn_s991_deuteriumRatio d_o d_p -
        bbn_s1003_deuteriumFractionalShift d_o d_p = 1) ∧
    (∀ d_o ∈ bbn_deuterium_observed.interval,
      ∀ d_p ∈ bbn_deuterium_predicted.interval,
        d_p / d_o ∈ Set.Icc (2423 / 2557 : ℝ) (2495 / 2497)) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumTest) ∧
    TestablePrediction.isConsistent (alpha := BBNDeuteriumPredictedTest) := by
  refine ⟨?_, ?_, ?_, bbnDeuteriumTest_consistent, bbnDeuteriumPredictedTest_consistent⟩
  · intro li_p li_o hp ho
    unfold bbn_s999_lithiumSurvivalFraction bbn_s1007_lithiumFractionalExcess
    field_simp [hp, ho]
    ring
  · intro d_o d_p hp
    unfold bbn_s991_deuteriumRatio bbn_s1003_deuteriumFractionalShift
    field_simp [hp]
    ring
  · intro d_o ho d_p hp
    rw [Measurement.interval, Set.mem_Icc] at ho hp
    simp only [bbn_deuterium_observed] at ho
    simp only [bbn_deuterium_predicted] at hp
    have ho_pos : (0 : ℝ) < d_o := by linarith [ho.1]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ ho_pos]; linarith [hp.1, ho.2]
    · rw [div_le_iff₀ ho_pos]; linarith [hp.2, ho.1]

#check bbn_s1007_electronExcessPerIon
#check bbn_s1007_lithiumFractionalExcess
#check bbn_s1007_electron_ion_excess_and_molecular_weight_harmonic_sum_matches_derived
#check bbn_s1007_lithium_fractional_excess_and_spite_depletion_matches_derived
#check bbn_s1011_electron_ion_matches_derived
#check bbn_s1011_li_deut_ratio_matches_derived

assert_pure_kernel bbn_helium4_freezeout_matches_derived
assert_pure_kernel bbn_deuterium_concordance_matches_derived
assert_pure_kernel bbn_w5_helium4_predicted_inversion_matches_derived
assert_pure_kernel bbn_w5_lithium7_depletion_factor_matches_derived
assert_pure_kernel bbn_s987_hydrogen_helium_mass_conservation_matches_derived
assert_pure_kernel bbn_s987_helium_number_ratio_and_eta_inversion_matches_derived
assert_pure_kernel bbn_s991_electron_per_baryon_and_helium_number_identity_matches_derived
assert_pure_kernel bbn_s991_deuterium_abundance_ratio_and_eta_roundtrip_matches_derived
assert_pure_kernel bbn_s995_mean_molecular_weight_per_electron_and_freezeout_duality_matches_derived
assert_pure_kernel bbn_s995_primordial_ion_fraction_and_lithium_excess_matches_derived
assert_pure_kernel bbn_s999_ionized_plasma_molecular_weight_and_freezeout_matches_derived
assert_pure_kernel bbn_s999_lithium_survival_fraction_and_depletion_reciprocity_matches_derived
assert_pure_kernel bbn_s1003_neutral_gas_molecular_weight_and_ion_reciprocity_matches_derived
assert_pure_kernel bbn_s1003_deuterium_fractional_shift_and_helium_concordance_matches_derived
assert_pure_kernel bbn_s1007_electron_ion_excess_and_molecular_weight_harmonic_sum_matches_derived
assert_pure_kernel bbn_s1007_lithium_fractional_excess_and_spite_depletion_matches_derived
assert_pure_kernel bbn_s1011_electron_ion_matches_derived
assert_pure_kernel bbn_s1011_li_deut_ratio_matches_derived

end PhysProof


