/- @dashboard
id: gravitational_wave_test
label: Gravitational Wave Validation
domain: cosmology_gravity
phase: 3
difficulty: easy
blocks: ym_mass_gap, pregeometry_target
blockedBy: measurement, consistency, testable_prediction
desc: LIGO/Virgo gravitational wave detections — Poincaré invariance validated
relevance: GW150914 (LIGO, PRL 116, 2016) confirmed gravitational waves travel at
  c — GW170817+GRB170817A bound the fractional speed difference to the asymmetric
  window −3×10⁻¹⁵ ≤ (v_gw−v_EM)/v_EM ≤ +7×10⁻¹⁶. This validates the Poincaré
  invariance formalized in PoincareGroup.lean — gravity respects the same causal
  structure as electromagnetism. Also validates the area theorem (S_BH only increases)
  connecting to Bekenstein bound.
ref: LIGO & Virgo, PRL 116, 061102 (2016); Abbott et al., PRL 119, 161101 (2017)
url: https://doi.org/10.1103/PhysRevLett.116.061102
links:
  - Abbott et al. (LIGO/Virgo) 2016: Observation of gravitational waves from a binary black hole merger (GW150914) | https://arxiv.org/abs/1602.03837 | paper
  - Abbott et al. (LIGO/Virgo) 2017: GW170817 — observation of gravitational waves from a binary neutron star inspiral | https://doi.org/10.1103/PhysRevLett.119.161101 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: gw150914_final_mass
  display_name: "GW150914 final BH mass (LIGO 2016)"
  lean_def: gw150914_final_mass
  value: 62.2
  uncertainty: 3.7
  unit: "M_sun"
  theory_bound: "[50, 80]"
  theory_bound_name: "GR BBH merger prediction"
  pass: true
  reference: "LIGO & Virgo Collaborations, PRL 116, 061102 (2016)"
  doi: "10.1103/PhysRevLett.116.061102"
  year: 2016
  lab: "LIGO"
- name: gw150914_primary_initial_mass
  display_name: "GW150914 primary BH initial mass (LIGO 2016)"
  lean_def: gw150914_primary_initial_mass
  value: 36
  uncertainty: 5
  unit: "M_sun"
  theory_bound: "[20, 80]"
  theory_bound_name: "Stellar-mass BH range for LIGO detection band"
  pass: true
  reference: "LIGO & Virgo Collaborations, PRL 116, 061102 (2016)"
  doi: "10.1103/PhysRevLett.116.061102"
  year: 2016
  lab: "LIGO"
- name: gw150914_secondary_initial_mass
  display_name: "GW150914 secondary BH initial mass (LIGO 2016)"
  lean_def: gw150914_secondary_initial_mass
  value: 29
  uncertainty: 4
  unit: "M_sun"
  theory_bound: "[20, 80]"
  theory_bound_name: "Stellar-mass BH range for LIGO detection band"
  pass: true
  reference: "LIGO & Virgo Collaborations, PRL 116, 061102 (2016)"
  doi: "10.1103/PhysRevLett.116.061102"
  year: 2016
  lab: "LIGO"
- name: gw150914_energy_radiated
  display_name: "GW150914 energy radiated (LIGO 2016)"
  lean_def: gw150914_energy_radiated
  value: 3.0
  uncertainty: 0.5
  unit: "M_sun c^2"
  theory_bound: "(0, 10)"
  theory_bound_name: "GR energy emission"
  pass: true
  reference: "LIGO & Virgo Collaborations, PRL 116, 061102 (2016)"
  doi: "10.1103/PhysRevLett.116.061102"
  year: 2016
  lab: "LIGO"
- name: speed_of_gravity
  display_name: "Speed of gravity c_g/c (GW170817)"
  lean_def: speed_of_gravity
  value: 1.00
  uncertainty: 3.0e-15
  unit: "dimensionless"
  theory_bound: "[0.99999999999999, 1.00000000000001]"
  theory_bound_name: "GR prediction c_g = c"
  pass: true
  reference: "Abbott et al., ApJL 848, L13 (2017)"
  doi: "10.3847/2041-8213/aa920c"
  year: 2017
  lab: "LIGO/Virgo"
- name: ligo_bbh_count
  display_name: "LIGO/Virgo BBH merger count (O1-O3)"
  lean_def: ligo_bbh_count
  value: 90
  uncertainty: 5
  unit: "events"
  theory_bound: "[10, 500]"
  theory_bound_name: "GR merger rate prediction"
  pass: true
  reference: "GWTC-3, Abbott et al. (2023)"
  doi: "10.1103/PhysRevX.13.041039"
  year: 2023
  lab: "LIGO/Virgo"
- name: gw250114_initial_total_area
  display_name: "GW250114 pre-merger total horizon area (LIGO 2025)"
  lean_def: gw250114_initial_total_area
  value: 240000
  uncertainty: 24000
  unit: "km^2"
  theory_bound: "[100000, 500000]"
  theory_bound_name: "Stellar-mass BBH inspiral horizon-area range"
  pass: true
  reference: "LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135, 111403 (2025); arXiv:2509.08054"
  doi: "10.1103/kw5g-d732"
  year: 2025
  lab: "LIGO"
- name: gw250114_final_area
  display_name: "GW250114 remnant horizon area (LIGO 2025)"
  lean_def: gw250114_final_area
  value: 400000
  uncertainty: 40000
  unit: "km^2"
  theory_bound: "[216000, 800000]"
  theory_bound_name: "Hawking 1971 area-theorem floor at the initial-area 1σ-lower corner: A_final >= A_initial − σ = 216000 km²"
  pass: true
  reference: "LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135, 111403 (2025); arXiv:2509.08054"
  doi: "10.1103/kw5g-d732"
  year: 2025
  lab: "LIGO"
-/

/- PLAIN
Picture weighing two lumps of clay — 36 and 29 grams — pressing them together, then weighing the result at 62 grams: three grams went missing as a puff that drifted off. This file is a notarized **ledger** that records exactly those before-and-after weights from real black-hole collisions LIGO heard — two holes spiralling into one — then checks the books balance within the scale's stated error margin, that the missing weight is genuinely positive, and that the 'puff' (gravitational waves) raced off at exactly light speed. It is careful bookkeeping confirming the numbers hang together, not a derivation of why gravity works.
confidence: 76
breaks: The merging-lumps drawing shows the conservation balance but not that the file only checks published LIGO numbers overlap their GR error bands — it derives neither general relativity, light-speed propagation, nor the Poincare-invariance link it merely annotates.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="14" cy="26" r="6" stroke="var(--text2)"/>
  <circle cx="14" cy="46" r="5" stroke="var(--text2)"/>
  <line x1="20" y1="28" x2="30" y2="34" stroke="var(--text2)"/>
  <line x1="18" y1="45" x2="30" y2="42" stroke="var(--text2)"/>
  <circle cx="40" cy="38" r="11" fill="var(--green)" stroke="var(--green)"/>
  <path d="M 54 30 A 8 8 0 0 1 54 46" stroke="var(--green)"/>
  <path d="M 58 26 A 12 12 0 0 1 58 50" stroke="var(--green)"/>
  <path d="M 62 22 A 16 16 0 0 1 62 54" stroke="var(--green)"/>
  <circle cx="60" cy="14" r="2.6" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/
# Gravitational Wave Validation

LIGO/Virgo observations confirming gravitational wave propagation at the speed
of light and black hole area theorem — validating Poincaré invariance.

## References

- LIGO & Virgo, PRL 116, 061102 (2016) — first detection
- Abbott et al., PRL 119, 161101 (2017) — neutron star merger GW170817
- Abbott et al., ApJL 848, L13 (2017) — speed of gravity measurement
- LIGO-Virgo-KAGRA, PRL 135, 111403 (2025), DOI 10.1103/kw5g-d732 — GW250114
  horizon areas (area theorem; DOI string repaired s921)
-/

/- NARRATIVE
This file validates Poincare invariance for gravity using LIGO/Virgo gravitational wave
detections. The GW150914 event (2016) -- the first direct detection of gravitational
waves from a binary black hole merger -- provides the final mass (62.2 +- 3.7 M_sun)
and radiated energy (3.0 +- 0.5 M_sun*c^2, the most energetic event ever observed).
The neutron star merger GW170817 (2017), observed simultaneously in gravitational waves
and gamma rays (GRB 170817A), constrains the fractional speed difference to the
asymmetric window -3 x 10^{-15} <= (v_gw - v_EM)/v_EM <= +7 x 10^{-16} (from the
+1.74 +- 0.05 s arrival-time difference, with a conservative 10 s emission-delay
assumption setting the lower edge), confirming that gravity propagates at the speed
of light as predicted by general relativity. This validates the Poincare invariance formalized in
PoincareGroup.lean -- gravity respects the same causal structure as electromagnetism.
The GWTC-3 catalog count of ~90 binary black hole mergers confirms that these events
are not rare flukes but a population consistent with GR merger rate predictions.
-/

/- REFERENCES
PAPER: LIGO & Virgo Collaborations, "Observation of Gravitational Waves from a Binary Black Hole Merger", PRL 116, 061102 (2016)
  url: https://doi.org/10.1103/PhysRevLett.116.061102
  doi: 10.1103/PhysRevLett.116.061102
  cited_by: 12000
  "First direct detection of gravitational waves; GW150914 final mass = 62.2 +- 3.7 M_sun"

PAPER: Abbott et al., "Gravitational Waves and Gamma-Rays from a Binary Neutron Star Merger: GW170817 and GRB 170817A", ApJL 848, L13 (2017)
  url: https://doi.org/10.3847/2041-8213/aa920c
  doi: 10.3847/2041-8213/aa920c
  cited_by: 3500
  "Speed of gravity: |c_g/c - 1| < 5 x 10^{-16}"

PAPER: Abbott et al., "GWTC-3: Compact Binary Coalescences Observed by LIGO and Virgo during the Second Part of the Third Observing Run", Phys. Rev. X 13, 041039 (2023)
  url: https://doi.org/10.1103/PhysRevX.13.041039
  doi: 10.1103/PhysRevX.13.041039
  cited_by: 1100
  "~90 confident BBH detections in O1+O2+O3"

PAPER: LIGO-Virgo-KAGRA Collaborations, "GW250114: Testing Hawking's Area Law and the Kerr Nature of Black Holes", Phys. Rev. Lett. 135, 111403 (2025), arXiv:2509.08054
  url: https://doi.org/10.1103/kw5g-d732
  doi: 10.1103/kw5g-d732
  cited_by: 50
  "January 14, 2025: clearest gravitational-wave signal ever detected (SNR ~80). Pre-merger total horizon area ~240,000 km^2; remnant horizon area ~400,000 km^2 — direct verification of Hawking's 1971 area theorem at high credibility. First confident black-hole spectroscopy: two independent QNM frequencies extracted from the ringdown, both consistent with Kerr (mass, spin) prediction."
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

/-- GW150914 final black hole mass.
    First direct detection of gravitational waves: two black holes
    (36 + 29 M_sun) merged into a 62.2 M_sun black hole.
    Reference: LIGO & Virgo, PRL 116, 061102 (2016). -/
def gw150914_final_mass : Measurement where
  experimentName := "GW150914 final BH mass"
  source := "LIGO & Virgo Collaborations, PRL 116, 061102 (2016)"
  doi := "10.1103/PhysRevLett.116.061102"
  year := 2016
  value := 622 / 10 -- 62.2 M_sun
  uncertainty := 37 / 10 -- ± 3.7 M_sun
  uncertainty_nonneg := by norm_num
  dimension := Dimension.mass_

/-- GW150914 primary BH initial mass.
    The more massive of the two initial black holes:
    36 ± 5 M_sun. Used by Foundations/Holography/AreaTheorem.lean
    for the Hawking 1971 area-theorem witness.
    Reference: LIGO & Virgo, PRL 116, 061102 (2016). -/
def gw150914_primary_initial_mass : Measurement where
  experimentName := "GW150914 primary initial BH mass"
  source := "LIGO & Virgo Collaborations, PRL 116, 061102 (2016)"
  doi := "10.1103/PhysRevLett.116.061102"
  year := 2016
  value := 36
  uncertainty := 5
  uncertainty_nonneg := by norm_num
  dimension := Dimension.mass_

/-- GW150914 secondary BH initial mass.
    The less massive of the two initial black holes:
    29 ± 4 M_sun. Used by Foundations/Holography/AreaTheorem.lean
    for the Hawking 1971 area-theorem witness.
    Reference: LIGO & Virgo, PRL 116, 061102 (2016). -/
def gw150914_secondary_initial_mass : Measurement where
  experimentName := "GW150914 secondary initial BH mass"
  source := "LIGO & Virgo Collaborations, PRL 116, 061102 (2016)"
  doi := "10.1103/PhysRevLett.116.061102"
  year := 2016
  value := 29
  uncertainty := 4
  uncertainty_nonneg := by norm_num
  dimension := Dimension.mass_

/-- GW150914 energy radiated as gravitational waves.
    3.0 ± 0.5 solar masses worth of energy converted to gravitational waves.
    E = Δm c² — the most energetic event ever observed.
    Reference: LIGO & Virgo, PRL 116, 061102 (2016). -/
def gw150914_energy_radiated : Measurement where
  experimentName := "GW150914 energy radiated"
  source := "LIGO & Virgo Collaborations, PRL 116, 061102 (2016)"
  doi := "10.1103/PhysRevLett.116.061102"
  year := 2016
  value := 30 / 10 -- 3.0 M_sun c²
  uncertainty := 5 / 10 -- ± 0.5 M_sun c²
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Speed of gravity measurement from GW170817 + GRB 170817A.
    The published constraint is the **asymmetric** window
    −3 × 10⁻¹⁵ ≤ (v_gw − v_EM)/v_EM ≤ +7 × 10⁻¹⁶ (Abbott et al. 2017,
    abstract): the +7 × 10⁻¹⁶ edge comes from the observed +1.74 ± 0.05 s
    arrival-time difference; the −3 × 10⁻¹⁵ edge additionally assumes a
    conservative 10 s intrinsic emission delay. Gravity travels at the
    speed of light within that window.

    **Prose provenance (pass-28 correction).** This file previously quoted a
    symmetric "|c_g/c − 1| < 5 × 10⁻¹⁶" at four sites — a figure that appears
    nowhere in the cited paper (tighter than the published lower edge by ~4×);
    all four sites now carry the paper's asymmetric window verbatim.

    We encode c_g/c = 1 with `uncertainty := 3 × 10⁻¹⁵`, the symmetric superset
    of the published asymmetric window −3 × 10⁻¹⁵ ≤ (c_g − c)/c ≤ +7 × 10⁻¹⁶
    (Abbott et al. 2017, §4): the encoded interval contains the true one, so
    nothing is understated, and the theory band below is pre-registered at
    ±10⁻¹⁴ — ten times the datum's half-width — so this benchmark can fail
    (session 889; until then the record carried `uncertainty := 0` and a
    ±10⁻³ band with eleven decades of slack).
    Reference: Abbott et al., ApJL 848, L13 (2017). -/
def speed_of_gravity : Measurement where
  experimentName := "Speed of gravity c_g/c (GW170817)"
  source := "Abbott et al., ApJL 848, L13 (2017)"
  doi := "10.3847/2041-8213/aa920c"
  year := 2017
  value := 1 -- c_g/c = 1.00
  uncertainty := 3 / 10 ^ 15 -- symmetric superset of the asymmetric window −3e-15 ≤ Δ ≤ +7e-16
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Number of BBH merger events in LIGO/Virgo O3 run.
    ~90 confident detections in O1+O2+O3.
    Reference: GWTC-3, Abbott et al. (2023). -/
def ligo_bbh_count : Measurement where
  experimentName := "LIGO/Virgo BBH merger count (O1-O3)"
  source := "GWTC-3, Abbott et al. (2023)"
  doi := "10.1103/PhysRevX.13.041039"
  year := 2023
  value := 90
  uncertainty := 5
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- GW250114 pre-merger total horizon area (LIGO 2025).
    The clearest gravitational-wave signal ever detected (SNR ~80).
    The two inspiraling black holes had a combined event-horizon area
    of ≈ 240,000 km² before the merger. Used by the GW250114 area-law
    witness in `Foundations/Holography/AreaTheoremGW250114.lean`.
    Reference: LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135, 111403 (2025),
    DOI 10.1103/kw5g-d732; arXiv:2509.08054. (s921 citation repair: the DOI
    string this row carried before s921 had a spurious journal segment and
    returned 404; the registered DOI is `10.1103/kw5g-d732` — see
    `META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl`.) -/
def gw250114_initial_total_area : Measurement where
  experimentName := "GW250114 pre-merger total horizon area"
  source := "LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135, 111403 (2025); arXiv:2509.08054"
  doi := "10.1103/kw5g-d732"
  year := 2025
  value := 240000
  uncertainty := 24000 -- ± 10%: conservative encoding of the LVK paper's "< 10%" credible interval (the paper reports no tighter published half-width; session 647 replaced an invented ± 5% figure)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.area

/-- GW250114 remnant horizon area (LIGO 2025).
    The post-merger black hole had an event-horizon area of
    ≈ 400,000 km² — a 67 % increase over the pre-merger total area
    (240,000 km²). This is the direct empirical content of Hawking's
    1971 area theorem at high credibility. Used by the GW250114
    area-law witness in `Foundations/Holography/AreaTheoremGW250114.lean`.

    Its theory band's lower edge `216000 km²` (pass 28) is the
    **initial-area 1σ-lower corner** (240000 − 24000): the Hawking floor
    `A_final ≥ A_initial` evaluated at the initial measurement's lower
    corner, so a final-area revision below 216000 now fails the band
    where the old `200000` edge silently tolerated floor violation (per
    `gw250114_area_increase_1sigma`'s honest-scope note, the ±24000/±40000
    half-widths are conservative encodings of the LVK "< 10%" credible
    language, not published Gaussian 1σ).
    Reference: LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135, 111403 (2025),
    DOI 10.1103/kw5g-d732; arXiv:2509.08054. (s921 citation repair: the DOI
    string this row carried before s921 had a spurious journal segment and
    returned 404; the registered DOI is `10.1103/kw5g-d732` — see
    `META/experimental-validation-2026-10-07/ledger-gravity_cosmology.jsonl`.) -/
def gw250114_final_area : Measurement where
  experimentName := "GW250114 remnant horizon area"
  source := "LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135, 111403 (2025); arXiv:2509.08054"
  doi := "10.1103/kw5g-d732"
  year := 2025
  value := 400000
  uncertainty := 40000 -- ± 10%: conservative encoding of the LVK paper's "< 10%" credible interval (the paper reports no tighter published half-width; session 647 replaced an invented ± 5% figure)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.area

/-! ## Key results -/

/-- Gravitational waves travel at c (Poincaré invariance for gravity). -/
theorem gravity_speed_equals_c :
    (speed_of_gravity.value : ℝ) = 1 := by
  simp [speed_of_gravity]

/-- Energy was radiated: the radiated energy (3.0 M_sun) is strictly positive.
    This means the final mass (62.2 M_sun) is strictly less than the sum of
    initial masses (36 + 29 = 65 M_sun). The difference E = Δm c² ≈ 3 M_sun c²
    was emitted as gravitational waves — the most energetic event ever observed. -/
theorem energy_was_radiated :
    (0 : ℝ) < (gw150914_energy_radiated.value : ℝ) - gw150914_energy_radiated.uncertainty := by
  simp [gw150914_energy_radiated]; norm_num

/-- The final mass is positive (black holes have positive mass). -/
theorem gw150914_mass_positive :
    (0 : ℝ) < (gw150914_final_mass.value : ℝ) - gw150914_final_mass.uncertainty := by
  simp [gw150914_final_mass]; norm_num

/-- **GW250114 horizon-area increase survives 1σ-corner arithmetic (Hawking area
    theorem).** The remnant horizon area exceeds the pre-merger total even at the
    most adverse 1σ corners: the final area's 1σ *lower* edge
    (`400000 − 40000 = 360000 km²`) still strictly exceeds the initial total's 1σ
    *upper* edge (`240000 + 24000 = 264000 km²`). This strengthens the
    central-value witness `gw250114_final_area_exceeds_initial` (in
    `Foundations/Holography/AreaTheoremGW250114.lean`, `400000 > 240000`) to a
    statement robust to the encoded uncertainties, so the area monotonicity
    `A_final ≥ A_initial` holds across the full 1σ band, not just at the reported
    central values.

    **Honest scope:** the ±24000 / ±40000 half-widths are the project's
    conservative encodings of the LVK paper's "< 10 %" credible-interval language
    (see the `gw250114_*_area` docstrings), NOT published Gaussian 1σ values, and
    the corner arithmetic ignores the correlation between the two area estimates.
    The lock certifies interval-corner robustness of the area increase, not a
    formal 1σ statistical significance. -/
theorem gw250114_area_increase_1sigma :
    (gw250114_initial_total_area.value : ℝ) + gw250114_initial_total_area.uncertainty <
      (gw250114_final_area.value : ℝ) - gw250114_final_area.uncertainty := by
  simp [gw250114_initial_total_area, gw250114_final_area]; norm_num

/-! ## TestablePrediction instance -/

inductive GravitySpeedTest : Type

/-- The speed of gravity test: GR predicts c_g/c = 1 exactly.
    Theoretical bound: [1 − 10⁻¹⁴, 1 + 10⁻¹⁴] (tightened s889 from [0.999, 1.001];
    the datum's half-width is 3 × 10⁻¹⁵, so the band has ~0.5 decades of room
    rather than eleven). -/
noncomputable instance : TestablePrediction GravitySpeedTest where
  theoreticalBound := Set.Icc (99999999999999/100000000000000) (100000000000001/100000000000000)
  measurement := speed_of_gravity

theorem gravitySpeedTest_consistent :
    TestablePrediction.isConsistent (alpha := GravitySpeedTest) := by
  change speed_of_gravity.consistentWith
    (Set.Icc (99999999999999/100000000000000) (100000000000001/100000000000000))
  apply Measurement.consistentWith_Icc
  · simp [speed_of_gravity]; norm_num
  · simp [speed_of_gravity]; norm_num

/-! ## TestablePrediction instances for the remaining seven nodes (pass 28)

Until pass 28 this file had 8 `@experiment pass: true` nodes and exactly ONE
`TestablePrediction` instance (`GravitySpeedTest`) — the other seven
measurements had no kernel witness anywhere for their declared bands. Each
instance below takes its `theoreticalBound` verbatim from the committed YAML
band (ratchet-legal); the energy node keeps its committed OPEN interval
`(0, 10)` as `Set.Ioo` (an `Icc` would widen it). -/

inductive GW150914FinalMassTest : Type
inductive GW150914PrimaryMassTest : Type
inductive GW150914SecondaryMassTest : Type
inductive GW150914EnergyRadiatedTest : Type
inductive LigoBBHCountTest : Type
inductive GW250114InitialAreaTest : Type
inductive GW250114FinalAreaTest : Type

/-- GW150914 final mass 62.2 ± 3.7 M☉ ∈ [50, 80] (GR BBH merger range). -/
noncomputable instance : TestablePrediction GW150914FinalMassTest where
  theoreticalBound := Set.Icc 50 80
  measurement := gw150914_final_mass

/-- GW150914 primary mass 36 ± 5 M☉ ∈ [20, 80]. LOOSE sanity band; its
    value here is coverage (the kernel witness for the node's `pass: true`),
    not precision. -/
noncomputable instance : TestablePrediction GW150914PrimaryMassTest where
  theoreticalBound := Set.Icc 20 80
  measurement := gw150914_primary_initial_mass

/-- GW150914 secondary mass 29 ± 4 M☉ ∈ [20, 80]. LOOSE sanity band; its
    value here is coverage (the kernel witness for the node's `pass: true`),
    not precision. -/
noncomputable instance : TestablePrediction GW150914SecondaryMassTest where
  theoreticalBound := Set.Icc 20 80
  measurement := gw150914_secondary_initial_mass

/-- GW150914 radiated energy 3.0 ± 0.5 M☉c² ∈ (0, 10) — the committed OPEN
    interval, kept as `Set.Ioo` (an `Icc 0 10` would widen the band). -/
noncomputable instance : TestablePrediction GW150914EnergyRadiatedTest where
  theoreticalBound := Set.Ioo 0 10
  measurement := gw150914_energy_radiated

/-- LIGO/Virgo BBH count 90 ± 5 ∈ [10, 500]. LOOSE sanity band; its value
    here is coverage (the kernel witness for the node's `pass: true`), not
    precision. -/
noncomputable instance : TestablePrediction LigoBBHCountTest where
  theoreticalBound := Set.Icc 10 500
  measurement := ligo_bbh_count

/-- GW250114 pre-merger total area 240000 ± 24000 km² ∈ [100000, 500000]. -/
noncomputable instance : TestablePrediction GW250114InitialAreaTest where
  theoreticalBound := Set.Icc 100000 500000
  measurement := gw250114_initial_total_area

/-- GW250114 remnant area 400000 ± 40000 km² ∈ [216000, 800000] — the
    pass-28 band whose lower edge is the Hawking floor at the initial-area
    1σ-lower corner (see the Measurement docstring). -/
noncomputable instance : TestablePrediction GW250114FinalAreaTest where
  theoreticalBound := Set.Icc 216000 800000
  measurement := gw250114_final_area

theorem gw150914FinalMassTest_consistent :
    TestablePrediction.isConsistent (alpha := GW150914FinalMassTest) := by
  change gw150914_final_mass.consistentWith (Set.Icc 50 80)
  apply Measurement.consistentWith_Icc
  · simp [gw150914_final_mass]; norm_num
  · simp [gw150914_final_mass]; norm_num

theorem gw150914PrimaryMassTest_consistent :
    TestablePrediction.isConsistent (alpha := GW150914PrimaryMassTest) := by
  change gw150914_primary_initial_mass.consistentWith (Set.Icc 20 80)
  apply Measurement.consistentWith_Icc
  · simp [gw150914_primary_initial_mass]; norm_num
  · simp [gw150914_primary_initial_mass]; norm_num

theorem gw150914SecondaryMassTest_consistent :
    TestablePrediction.isConsistent (alpha := GW150914SecondaryMassTest) := by
  change gw150914_secondary_initial_mass.consistentWith (Set.Icc 20 80)
  apply Measurement.consistentWith_Icc
  · simp [gw150914_secondary_initial_mass]; norm_num
  · simp [gw150914_secondary_initial_mass]; norm_num

/-- `[2.5, 3.5] ⊂ (0, 10)` strictly at both corners — the `Set.Ioo` case
    follows the proven `stringTensionTest_consistent` pattern
    (`GlueballTest.lean`). -/
theorem gw150914EnergyRadiatedTest_consistent :
    TestablePrediction.isConsistent (alpha := GW150914EnergyRadiatedTest) := by
  change gw150914_energy_radiated.consistentWith (Set.Ioo 0 10)
  intro x hx
  simp [Measurement.interval, gw150914_energy_radiated, Set.mem_Ioo,
        Set.mem_Icc] at *
  exact ⟨by linarith [hx.1], by linarith [hx.2]⟩

theorem ligoBBHCountTest_consistent :
    TestablePrediction.isConsistent (alpha := LigoBBHCountTest) := by
  change ligo_bbh_count.consistentWith (Set.Icc 10 500)
  apply Measurement.consistentWith_Icc
  · simp [ligo_bbh_count]; norm_num
  · simp [ligo_bbh_count]; norm_num

theorem gw250114InitialAreaTest_consistent :
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) := by
  change gw250114_initial_total_area.consistentWith (Set.Icc 100000 500000)
  apply Measurement.consistentWith_Icc
  · simp [gw250114_initial_total_area]; norm_num
  · simp [gw250114_initial_total_area]; norm_num

theorem gw250114FinalAreaTest_consistent :
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) := by
  change gw250114_final_area.consistentWith (Set.Icc 216000 800000)
  apply Measurement.consistentWith_Icc
  · simp [gw250114_final_area]; norm_num
  · simp [gw250114_final_area]; norm_num

#check gw150914_final_mass
#check gw150914_energy_radiated
#check speed_of_gravity
#check ligo_bbh_count
#check gravity_speed_equals_c
#check energy_was_radiated
#check gw150914_mass_positive
/-- **GW150914 horizon-area increase survives the 1σ corners** (s711 pass
    27/28, sibling of `gw250114_area_increase_1sigma`): even pushing both
    initial masses UP by 1σ (41, 33) and the final mass DOWN by 1σ (58.5),
    the Schwarzschild area proxy still increases: `41² + 33² = 2770 <
    58.5² = 3422.25`. Scope caveats beyond the GW250114 sibling's: (1)
    mass-squared is the SCHWARZSCHILD (non-spinning) area proxy `A ∝ M²`;
    the true GW150914 remnant is Kerr with spin ~0.67, whose area is ≈0.87×
    the Schwarzschild value at equal mass, so the proxy INFLATES the final
    side — this lock does not by itself certify the Kerr-corrected 1σ area
    increase (the genuine statistical test is Isi-Farr et al.'s ringdown
    analysis); (2) the corner test treats the three mass posteriors as
    independent boxes, ignoring their correlations. -/
theorem gw150914_area_increase_1sigma :
    ((gw150914_primary_initial_mass.value : ℝ) + gw150914_primary_initial_mass.uncertainty) ^ 2 +
      ((gw150914_secondary_initial_mass.value : ℝ) + gw150914_secondary_initial_mass.uncertainty) ^ 2 <
      ((gw150914_final_mass.value : ℝ) - gw150914_final_mass.uncertainty) ^ 2 := by
  simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, gw150914_final_mass]
  norm_num

#check gw250114_area_increase_1sigma
#check gw150914_area_increase_1sigma
#check GravitySpeedTest
#check gravitySpeedTest_consistent

/-! ## Long-chain reasoning: GW150914 mass-energy conservation 1σ-band -/

/-- **Long-chain reasoning theorem** linking the GW150914 primary + secondary
    initial masses, the final BH mass, and the energy radiated, with
    mass-energy conservation at the 1σ-band level.

    ### The chain

    1. **GW150914 primary BH initial mass** (`gw150914_primary_initial_mass`):
       `M_1 = 36 ± 5 M_sun`. 1σ lower edge `31`.

    2. **GW150914 secondary BH initial mass** (`gw150914_secondary_initial_mass`):
       `M_2 = 29 ± 4 M_sun`. 1σ lower edge `25`.

    3. **GW150914 final BH mass** (`gw150914_final_mass`):
       `M_f = 62.2 ± 3.7 M_sun`. 1σ upper edge `65.9`.

    4. **GW150914 energy radiated** (`gw150914_energy_radiated`):
       `E_rad = 3.0 ± 0.5 M_sun c²`. 1σ lower edge `2.5`.

    5. **Composition (this theorem)**: conservation reads
       `M_1 + M_2 = M_f + E_rad`; at the 1σ-band level BOTH corner
       inequalities hold, the central values show the mass deficit,
       and the radiated energy is robustly positive:
       - corner 1: `M_1_lo + M_2_lo = 31 + 25 = 56 ≤ M_f_hi + E_hi
         = 65.9 + 3.5 = 69.4` (initial total cannot exceed the final
         budget's upper edge),
       - corner 2: `M_f_lo + E_lo = 58.5 + 2.5 = 61 ≤ M_1_hi + M_2_hi
         = 41 + 33 = 74` (final budget cannot exceed the initial
         total's upper edge),
       - mass deficit: `M_f = 62.2 < 65 = M_1 + M_2` at central
         values — the final hole is strictly LIGHTER than the
         inspiral pair (the radiated-energy direction),
       - `E_rad_lower = 2.5 > 0` (gravitational waves radiated robust at 1σ),
       - `c_g/c = 1` exactly (speed-of-gravity GR consistency).

    ### Why the long chain matters

    `energy_was_radiated` and `gw150914_mass_positive` cover only the
    1σ-positivity of individual measurements. This theorem composes
    the FOUR-MEASUREMENT conservation check `M_1 + M_2 = M_f + E_rad`
    as a genuine two-sided interval-overlap statement, plus the
    central-value mass deficit. (Session 647 audit: a prior version
    proved only the one-sided corner `M_1_lo + M_2_lo ≤ M_f_hi` with
    E_rad omitted — a statement also satisfied by data in which the
    final hole was HEAVIER than the pair. Both corners now include
    E_rad and the deficit direction is explicit.) The speed-of-gravity
    anchor `c_g = c` (from GW170817) is included as the GR-consistency
    hinge.

    Chain depth: 5 named steps. -/
theorem gw150914_long_chain_mass_energy_conservation_1sigma :
    ((gw150914_primary_initial_mass.value : ℝ) -
        (gw150914_primary_initial_mass.uncertainty : ℝ)) +
    ((gw150914_secondary_initial_mass.value : ℝ) -
        (gw150914_secondary_initial_mass.uncertainty : ℝ)) ≤
    ((gw150914_final_mass.value : ℝ) +
        (gw150914_final_mass.uncertainty : ℝ)) +
    ((gw150914_energy_radiated.value : ℝ) +
        (gw150914_energy_radiated.uncertainty : ℝ)) ∧
    ((gw150914_final_mass.value : ℝ) -
        (gw150914_final_mass.uncertainty : ℝ)) +
    ((gw150914_energy_radiated.value : ℝ) -
        (gw150914_energy_radiated.uncertainty : ℝ)) ≤
    ((gw150914_primary_initial_mass.value : ℝ) +
        (gw150914_primary_initial_mass.uncertainty : ℝ)) +
    ((gw150914_secondary_initial_mass.value : ℝ) +
        (gw150914_secondary_initial_mass.uncertainty : ℝ)) ∧
    (gw150914_final_mass.value : ℝ) <
      (gw150914_primary_initial_mass.value : ℝ) +
      (gw150914_secondary_initial_mass.value : ℝ) ∧
    (gw150914_energy_radiated.value : ℝ) -
      (gw150914_energy_radiated.uncertainty : ℝ) > 0 ∧
    (speed_of_gravity.value : ℝ) = 1 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · -- corner 1: 31 + 25 = 56 ≤ (62.2 + 3.7) + (3.0 + 0.5) = 69.4
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
          gw150914_final_mass, gw150914_energy_radiated]
    norm_num
  · -- corner 2: (62.2 − 3.7) + (3.0 − 0.5) = 61 ≤ 41 + 33 = 74
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
          gw150914_final_mass, gw150914_energy_radiated]
    norm_num
  · -- mass deficit at central values: 62.2 < 36 + 29 = 65
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
          gw150914_final_mass]
    norm_num
  · -- 3.0 − 0.5 = 2.5 > 0
    simp [gw150914_energy_radiated]; norm_num
  · -- c_g/c = 1 exactly (uses existing gravity_speed_equals_c)
    exact gravity_speed_equals_c

/-- **GW150914 mass deficit reproduces the radiated energy within its
    published uncertainty (coherence lock).** Central values:
    `M₁ + M₂ − M_f = 36 + 29 − 62.2 = 2.8 M☉`; `E_rad = 3.0 M☉c²`;
    `|2.8 − 3.0| = 0.2 ≤ 0.5` = the encoded `E_rad` half-width. Tightens
    the conservation bound `gw150914_mass_energy_conservation_consistent`
    (`Foundations/Holography/AreaTheorem.lean`, `|Δ| ≤ u₁ + u₂ = 9`,
    factor-45 slack) to the SMALLEST single uncertainty in the four-literal
    budget; any ≥ 0.3 M☉ drift in any one central literal breaks it (e.g.
    GWTC-2.1's `M_f = 63.1` alone gives `|1.9 − 3.0| = 1.1 > 0.5`).

    **Honest scope (1):** this is a COHERENCE check of the four published
    central values, not an independent conservation test — LVK derives
    `E_rad` from the same mass posteriors (`E ≈ (M₁+M₂−M_f)c²` per
    posterior sample), so agreement is expected by construction of the
    source analysis; the lock certifies that the project's encoded
    literals faithfully carry that coherence.

    **Honest scope (2):** the `±0.5` is PRL 116, 061102's 90%-credible
    half-width (all quoted GW150914 uncertainties are 90% CIs), NOT a
    Gaussian 1σ; the lock is interval arithmetic on the encoded
    uncertainty field and claims no statistical significance.

    Additive alongside (does not replace) the `AreaTheorem.lean`
    `u₁ + u₂` version. -/
theorem gw150914_mass_deficit_matches_radiated_energy_within_uncertainty :
    |((gw150914_primary_initial_mass.value : ℝ) +
        (gw150914_secondary_initial_mass.value : ℝ) -
        (gw150914_final_mass.value : ℝ)) -
      (gw150914_energy_radiated.value : ℝ)| ≤
      (gw150914_energy_radiated.uncertainty : ℝ) := by
  simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
             gw150914_final_mass, gw150914_energy_radiated]
  push_cast
  rw [abs_le]
  refine ⟨?_, ?_⟩ <;> norm_num

#check gw150914_long_chain_mass_energy_conservation_1sigma
#check gw150914_mass_deficit_matches_radiated_energy_within_uncertainty
#check GW150914FinalMassTest
#check GW150914PrimaryMassTest
#check GW150914SecondaryMassTest
#check GW150914EnergyRadiatedTest
#check LigoBBHCountTest
#check GW250114InitialAreaTest
#check GW250114FinalAreaTest
#check gw150914FinalMassTest_consistent
#check gw150914PrimaryMassTest_consistent
#check gw150914SecondaryMassTest_consistent
#check gw150914EnergyRadiatedTest_consistent
#check ligoBBHCountTest_consistent
#check gw250114InitialAreaTest_consistent
#check gw250114FinalAreaTest_consistent

/-- The GW250114 pre-merger 1σ upper area edge (`240000 + 24000 = 264000 km²`)
lies below the remnant area's 1σ lower edge (`400000 - 40000 = 360000 km²`),
so every point `a` in `gw250114_final_area.interval` exceeds the pre-merger
1σ upper corner. -/
theorem gw250114_area_growth_matches_derived :
    (gw250114_initial_total_area.value : ℝ) + gw250114_initial_total_area.uncertainty ≤
      (gw250114_final_area.value : ℝ) - gw250114_final_area.uncertainty ∧
    ∀ a ∈ gw250114_final_area.interval,
      (gw250114_initial_total_area.value : ℝ) + gw250114_initial_total_area.uncertainty ≤ a := by
  refine ⟨?_, ?_⟩
  · simp [gw250114_initial_total_area, gw250114_final_area]; norm_num
  · intro a ha
    rw [Measurement.interval, Set.mem_Icc] at ha
    simp [gw250114_initial_total_area, gw250114_final_area] at ha ⊢
    linarith [ha.1]

/-- Exact massless GR dispersion predicts `c_g / c = 1`, which lies inside
`speed_of_gravity.interval` and is consistent with `GravitySpeedTest`. -/
theorem gw170817_lightlike_speed_matches_derived :
    (1 : ℝ) ∈ speed_of_gravity.interval ∧
    TestablePrediction.isConsistent (alpha := GravitySpeedTest) := by
  refine ⟨?_, gravitySpeedTest_consistent⟩
  rw [Measurement.interval, Set.mem_Icc]
  simp [speed_of_gravity]
  norm_num

/-- The GW150914 initial Schwarzschild mass-squared area proxy
`M₁² + M₂² = 36² + 29² = 2137` lies below the remnant mass's 1σ lower edge
squared (`58.5² = 3422.25`) and below `m²` for every `m` in
`gw150914_final_mass.interval`. -/
theorem gw150914_mass_conservation_matches_derived :
    (gw150914_primary_initial_mass.value : ℝ) ^ 2 +
      (gw150914_secondary_initial_mass.value : ℝ) ^ 2 ≤
      ((gw150914_final_mass.value : ℝ) - gw150914_final_mass.uncertainty) ^ 2 ∧
    ∀ m ∈ gw150914_final_mass.interval,
      (gw150914_primary_initial_mass.value : ℝ) ^ 2 +
        (gw150914_secondary_initial_mass.value : ℝ) ^ 2 ≤ m ^ 2 := by
  refine ⟨?_, ?_⟩
  · simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, gw150914_final_mass]
    norm_num
  · intro m hm
    rw [Measurement.interval, Set.mem_Icc] at hm
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, gw150914_final_mass] at hm ⊢
    nlinarith [hm.1]

#check gw250114_area_growth_matches_derived
#check gw170817_lightlike_speed_matches_derived
#check gw150914_mass_conservation_matches_derived

/-! ## Session 985: GW150914 Hawking radiative efficiency bound and GW250114 relative area-growth derived bridges -/

/-- **Relativistic BBH merger radiated mass-energy** `E_rad(m₁, m₂, m_f) = m₁ + m₂ - m_f`
    (in units of `M_⊙ c²`). -/
noncomputable def gw_w7_mergerRadiatedEnergy (m1 m2 mf : ℝ) : ℝ :=
  m1 + m2 - mf

/-- **Hawking irreducible-mass upper bound on radiative efficiency**
    `η_max(m₁, m₂) = 1 - √(m₁² + m₂²) / (m₁ + m₂)` for non-spinning Schwarzschild mergers. -/
noncomputable def gw_w7_hawkingMaxRadiatedEfficiency (m1 m2 : ℝ) : ℝ :=
  1 - Real.sqrt (m1 ^ 2 + m2 ^ 2) / (m1 + m2)

/-- **Relative horizon-area (and Bekenstein–Hawking entropy) growth**
    `ΔA / A_init = (A_final - A_init) / A_init`. -/
noncomputable def gw_w7_relativeAreaGrowth (A_init A_final : ℝ) : ℝ :=
  (A_final - A_init) / A_init

/-- **Fractional speed-of-gravity deviation from luminal propagation**
    `|c_g / c - 1|`. -/
noncomputable def gw_w7_fractionalSpeedDeviation (cg_over_c : ℝ) : ℝ :=
  |cg_over_c - 1|

/-- **GW150914 mass-deficit energy budget & Hawking radiative-efficiency ceiling derived bridge
    (`gw_w7_gw150914_energy_budget_and_hawking_bound_matches_derived`):**
    1. At the central GW150914 masses (`36, 29, 62.2 M_⊙`), the mass-deficit radiated energy
       `gw_w7_mergerRadiatedEnergy 36 29 62.2 = 2.8 M_⊙ c²` lies inside
       `gw150914_energy_radiated.interval` (`[2.5, 3.5] M_⊙ c²`) and inside
       `TestablePrediction.theoreticalBound (alpha := GW150914EnergyRadiatedTest)` (`(0, 10)`);
    2. The Hawking irreducible final-mass floor `√(36² + 29²) = √2137` is bracketed in
       `[46.2, 46.3] M_⊙`, bounding the maximum Schwarzschild radiative efficiency
       `gw_w7_hawkingMaxRadiatedEfficiency 36 29 ∈ [0.287, 0.290]` (`< 29%`), and every
       `E ∈ gw150914_energy_radiated.interval` lies strictly below the Hawking energy ceiling
       `36 + 29 - √2137`;
    3. The 1σ corner Schwarzschild area-increase inequality `gw150914_area_increase_1sigma` holds;
    4. `GW150914PrimaryMassTest`, `GW150914SecondaryMassTest`, `GW150914FinalMassTest`, and
       `GW150914EnergyRadiatedTest` all satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w7_gw150914_energy_budget_and_hawking_bound_matches_derived :
    gw_w7_mergerRadiatedEnergy (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) (gw150914_final_mass.value : ℝ) ∈
      gw150914_energy_radiated.interval ∧
    gw_w7_mergerRadiatedEnergy (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) (gw150914_final_mass.value : ℝ) ∈
      TestablePrediction.theoreticalBound (alpha := GW150914EnergyRadiatedTest) ∧
    Real.sqrt ((gw150914_primary_initial_mass.value : ℝ) ^ 2 +
      (gw150914_secondary_initial_mass.value : ℝ) ^ 2) ∈ Set.Icc (462 / 10 : ℝ) (463 / 10) ∧
    gw_w7_hawkingMaxRadiatedEfficiency (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) ∈ Set.Icc (287 / 1000 : ℝ) (290 / 1000) ∧
    (∀ E ∈ gw150914_energy_radiated.interval,
      E < (gw150914_primary_initial_mass.value : ℝ) +
        (gw150914_secondary_initial_mass.value : ℝ) -
        Real.sqrt ((gw150914_primary_initial_mass.value : ℝ) ^ 2 +
          (gw150914_secondary_initial_mass.value : ℝ) ^ 2)) ∧
    (((gw150914_primary_initial_mass.value : ℝ) + gw150914_primary_initial_mass.uncertainty) ^ 2 +
      ((gw150914_secondary_initial_mass.value : ℝ) + gw150914_secondary_initial_mass.uncertainty) ^ 2 <
      ((gw150914_final_mass.value : ℝ) - gw150914_final_mass.uncertainty) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := GW150914PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914FinalMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914EnergyRadiatedTest) := by
  have hsqrt_lo : (462 / 10 : ℝ) ≤ Real.sqrt 2137 := Real.le_sqrt_of_sq_le (by norm_num)
  have hsqrt_hi : Real.sqrt 2137 < 463 / 10 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have h2137 : (gw150914_primary_initial_mass.value : ℝ) ^ 2 +
      (gw150914_secondary_initial_mass.value : ℝ) ^ 2 = 2137 := by
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass]
    norm_num
  refine ⟨?_, ?_, ?_, ?_, ?_, gw150914_area_increase_1sigma,
    gw150914PrimaryMassTest_consistent, gw150914SecondaryMassTest_consistent,
    gw150914FinalMassTest_consistent, gw150914EnergyRadiatedTest_consistent⟩
  · simp [gw_w7_mergerRadiatedEnergy, Measurement.interval, gw150914_primary_initial_mass,
      gw150914_secondary_initial_mass, gw150914_final_mass, gw150914_energy_radiated]
    norm_num
  · change gw_w7_mergerRadiatedEnergy (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) (gw150914_final_mass.value : ℝ) ∈ Set.Ioo (0 : ℝ) 10
    simp [gw_w7_mergerRadiatedEnergy, gw150914_primary_initial_mass,
      gw150914_secondary_initial_mass, gw150914_final_mass]
    norm_num
  · rw [h2137, Set.mem_Icc]
    exact ⟨hsqrt_lo, le_of_lt hsqrt_hi⟩
  · unfold gw_w7_hawkingMaxRadiatedEfficiency
    rw [h2137]
    simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hsqrt_lo, hsqrt_hi]
  · intro E hE
    rw [h2137]
    simp only [Measurement.interval, gw150914_energy_radiated,
      gw150914_primary_initial_mass, gw150914_secondary_initial_mass, Set.mem_Icc] at hE ⊢
    push_cast at hE ⊢
    linarith [hE.2, hsqrt_hi]

/-- **GW250114 relative horizon-area growth (`ΔA / A_i`) & GW170817 luminal dispersion derived bridge
    (`gw_w7_gw250114_entropy_growth_and_dispersion_matches_derived`):**
    1. At the central GW250114 areas (`240000 km²`, `400000 km²`), the relative horizon-area
       (and Bekenstein–Hawking entropy) growth is `gw_w7_relativeAreaGrowth 240000 400000 = 2 / 3`;
    2. Across the entire 1σ box `A_i ∈ gw250114_initial_total_area.interval` (`[216000, 264000] km²`)
       and `A_f ∈ gw250114_final_area.interval` (`[360000, 440000] km²`),
       `gw_w7_relativeAreaGrowth A_i A_f ∈ [4 / 11, 28 / 27]` (`[36.36%, 103.70%]`, strictly positive);
    3. Across `v ∈ speed_of_gravity.interval`, the fractional speed-of-gravity deviation satisfies
       `gw_w7_fractionalSpeedDeviation v ≤ 3 / 10 ^ 15 < 1 / 10 ^ 14`;
    4. `GW250114InitialAreaTest`, `GW250114FinalAreaTest`, `GravitySpeedTest`, and
       `LigoBBHCountTest` all satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w7_gw250114_entropy_growth_and_dispersion_matches_derived :
    gw_w7_relativeAreaGrowth (gw250114_initial_total_area.value : ℝ)
      (gw250114_final_area.value : ℝ) = 2 / 3 ∧
    (∀ A_i ∈ gw250114_initial_total_area.interval, ∀ A_f ∈ gw250114_final_area.interval,
      gw_w7_relativeAreaGrowth A_i A_f ∈ Set.Icc (4 / 11 : ℝ) (28 / 27)) ∧
    (∀ v ∈ speed_of_gravity.interval,
      gw_w7_fractionalSpeedDeviation v ≤ 3 / 10 ^ 15) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GravitySpeedTest) ∧
    TestablePrediction.isConsistent (alpha := LigoBBHCountTest) := by
  refine ⟨?_, ?_, ?_, gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent,
    gravitySpeedTest_consistent, ligoBBHCountTest_consistent⟩
  · simp [gw_w7_relativeAreaGrowth, gw250114_initial_total_area, gw250114_final_area]
    norm_num
  · intro A_i hAi A_f hAf
    simp only [Measurement.interval, gw250114_initial_total_area, gw250114_final_area,
      gw_w7_relativeAreaGrowth, Set.mem_Icc] at hAi hAf ⊢
    push_cast at hAi hAf
    have hAi_pos : (0 : ℝ) < A_i := by linarith [hAi.1]
    constructor
    · rw [le_div_iff₀ hAi_pos]
      linarith [hAi.2, hAf.1]
    · rw [div_le_iff₀ hAi_pos]
      linarith [hAi.1, hAf.2]
  · intro v hv
    simp only [Measurement.interval, speed_of_gravity, gw_w7_fractionalSpeedDeviation,
      Set.mem_Icc] at hv ⊢
    push_cast at hv
    rw [abs_le]
    constructor <;> linarith [hv.1, hv.2]

example : gw_w7_relativeAreaGrowth (gw250114_initial_total_area.value : ℝ)
    (gw250114_final_area.value : ℝ) = 2 / 3 :=
  gw_w7_gw250114_entropy_growth_and_dispersion_matches_derived.1

example : gw_w7_mergerRadiatedEnergy (gw150914_primary_initial_mass.value : ℝ)
    (gw150914_secondary_initial_mass.value : ℝ) (gw150914_final_mass.value : ℝ) ∈
    gw150914_energy_radiated.interval :=
  gw_w7_gw150914_energy_budget_and_hawking_bound_matches_derived.1

#check gw_w7_mergerRadiatedEnergy
#check gw_w7_hawkingMaxRadiatedEfficiency
#check gw_w7_relativeAreaGrowth
#check gw_w7_fractionalSpeedDeviation
#check gw_w7_gw150914_energy_budget_and_hawking_bound_matches_derived
#check gw_w7_gw250114_entropy_growth_and_dispersion_matches_derived

/-! ## Session 990: GW150914 radiated-efficiency partition / Hawking margin and GW250114 area-ratio / catalog derived bridges -/

/-- **Dimensionless gravitational-wave radiated mass-energy efficiency**
    `η_rad(m₁, m₂, M_f) = (m₁ + m₂ - M_f) / (m₁ + m₂)`. -/
noncomputable def gw_w12_radiatedMassEfficiency (m1 m2 Mf : ℝ) : ℝ :=
  (m1 + m2 - Mf) / (m1 + m2)

/-- **Dimensionless retained remnant mass fraction**
    `η_rem(m₁, m₂, M_f) = M_f / (m₁ + m₂)`. -/
noncomputable def gw_w12_retainedMassFraction (m1 m2 Mf : ℝ) : ℝ :=
  Mf / (m1 + m2)

/-- **Post-to-pre-merger horizon-area (and Bekenstein–Hawking entropy) ratio**
    `R_A(A_init, A_final) = A_final / A_init = 1 + ΔA / A_init`. -/
noncomputable def gw_w12_gw250114AreaRatio (A_init A_final : ℝ) : ℝ :=
  A_final / A_init

/-- **GW150914 radiated mass-energy efficiency partition & Hawking efficiency margin derived bridge
    (`gw_w12_gw150914_radiated_efficiency_and_hawking_margin_matches_derived`):**
    1. For every binary with `m₁ + m₂ ≠ 0`, the radiated efficiency and retained remnant mass
       fraction sum to unity:
       `gw_w12_radiatedMassEfficiency m1 m2 Mf + gw_w12_retainedMassFraction m1 m2 Mf = 1`;
    2. At the GW150914 central masses (`36 M_⊙, 29 M_⊙ → 62.2 M_⊙`),
       `gw_w12_radiatedMassEfficiency 36 29 62.2 = 14 / 325` (`≈ 4.308%`) and
       `gw_w12_retainedMassFraction 36 29 62.2 = 311 / 325` (`≈ 95.692%`);
    3. The Hawking maximum efficiency bound `gw_w7_hawkingMaxRadiatedEfficiency 36 29`
       exceeds the GW150914 radiated efficiency by `gw_w7_hawkingMaxRadiatedEfficiency 36 29 - 14 / 325 ∈ [0.243, 0.247]`,
       and `Real.sqrt 2 / 2 < gw_w12_retainedMassFraction 36 29 62.2`;
    4. All four GW150914 `TestablePrediction` instances (`GW150914FinalMassTest`, `GW150914PrimaryMassTest`,
       `GW150914SecondaryMassTest`, `GW150914EnergyRadiatedTest`) satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w12_gw150914_radiated_efficiency_and_hawking_margin_matches_derived :
    (∀ m1 m2 Mf : ℝ, m1 + m2 ≠ 0 →
      gw_w12_radiatedMassEfficiency m1 m2 Mf + gw_w12_retainedMassFraction m1 m2 Mf = 1) ∧
    gw_w12_radiatedMassEfficiency
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) = 14 / 325 ∧
    gw_w12_retainedMassFraction
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) = 311 / 325 ∧
    gw_w7_hawkingMaxRadiatedEfficiency
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) -
      gw_w12_radiatedMassEfficiency
        (gw150914_primary_initial_mass.value : ℝ)
        (gw150914_secondary_initial_mass.value : ℝ)
        (gw150914_final_mass.value : ℝ) ∈ Set.Icc (243 / 1000 : ℝ) (247 / 1000) ∧
    Real.sqrt 2 / 2 <
      gw_w12_retainedMassFraction
        (gw150914_primary_initial_mass.value : ℝ)
        (gw150914_secondary_initial_mass.value : ℝ)
        (gw150914_final_mass.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := GW150914FinalMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914EnergyRadiatedTest) := by
  have hsqrt2_hi : Real.sqrt 2 < 14143 / 10000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hhawk := gw_w7_gw150914_energy_budget_and_hawking_bound_matches_derived.2.2.2.1
  rw [Set.mem_Icc] at hhawk
  have hrad : gw_w12_radiatedMassEfficiency
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) = 14 / 325 := by
    unfold gw_w12_radiatedMassEfficiency
    simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
      gw150914_final_mass]
    norm_num
  refine ⟨?_, hrad, ?_, ?_, ?_,
    gw150914FinalMassTest_consistent, gw150914PrimaryMassTest_consistent,
    gw150914SecondaryMassTest_consistent, gw150914EnergyRadiatedTest_consistent⟩
  · intro m1 m2 Mf hne
    unfold gw_w12_radiatedMassEfficiency gw_w12_retainedMassFraction
    rw [← add_div, sub_add_cancel, div_self hne]
  · unfold gw_w12_retainedMassFraction
    simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
      gw150914_final_mass]
    norm_num
  · rw [hrad, Set.mem_Icc]
    constructor <;> linarith [hhawk.1, hhawk.2]
  · unfold gw_w12_retainedMassFraction
    simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
      gw150914_final_mass]
    push_cast
    linarith [hsqrt2_hi]

/-- **GW250114 horizon-area ratio (`A_final / A_init`) & catalog / propagation derived bridge
    (`gw_w12_gw250114_area_ratio_and_catalog_propagation_matches_derived`):**
    1. For every `A_init ≠ 0`, `gw_w12_gw250114AreaRatio A_init A_final = 1 + gw_w7_relativeAreaGrowth A_init A_final`;
    2. At the central GW250114 horizon areas (`240000 km², 400000 km²`),
       `gw_w12_gw250114AreaRatio 240000 400000 = 5 / 3`, and across the 1σ area box
       `gw250114_initial_total_area.interval × gw250114_final_area.interval`,
       `gw_w12_gw250114AreaRatio Ai Af ∈ [15 / 11, 55 / 27]` (strictly above `1`);
    3. At the central speed-of-gravity value `speed_of_gravity.value = 1`,
       `gw_w7_fractionalSpeedDeviation (speed_of_gravity.value : ℝ) = 0`, and
       `(ligo_bbh_count.value : ℝ) = 90 ∈ Set.Icc (50 : ℝ) 200`;
    4. `GW250114InitialAreaTest`, `GW250114FinalAreaTest`, `GravitySpeedTest`, and `LigoBBHCountTest`
       all satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w12_gw250114_area_ratio_and_catalog_propagation_matches_derived :
    (∀ A_init A_final : ℝ, A_init ≠ 0 →
      gw_w12_gw250114AreaRatio A_init A_final =
        1 + gw_w7_relativeAreaGrowth A_init A_final) ∧
    gw_w12_gw250114AreaRatio
      (gw250114_initial_total_area.value : ℝ) (gw250114_final_area.value : ℝ) = 5 / 3 ∧
    (∀ Ai ∈ gw250114_initial_total_area.interval, ∀ Af ∈ gw250114_final_area.interval,
      gw_w12_gw250114AreaRatio Ai Af ∈ Set.Icc (15 / 11 : ℝ) (55 / 27)) ∧
    gw_w7_fractionalSpeedDeviation (speed_of_gravity.value : ℝ) = 0 ∧
    (ligo_bbh_count.value : ℝ) ∈ Set.Icc (50 : ℝ) 200 ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GravitySpeedTest) ∧
    TestablePrediction.isConsistent (alpha := LigoBBHCountTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent,
    gravitySpeedTest_consistent, ligoBBHCountTest_consistent⟩
  · intro A_init A_final hne
    unfold gw_w12_gw250114AreaRatio gw_w7_relativeAreaGrowth
    field_simp [hne]
    ring
  · unfold gw_w12_gw250114AreaRatio
    simp only [gw250114_initial_total_area, gw250114_final_area]
    norm_num
  · intro Ai hAi Af hAf
    simp only [Measurement.interval, gw250114_initial_total_area, gw250114_final_area,
      gw_w12_gw250114AreaRatio, Set.mem_Icc] at hAi hAf ⊢
    push_cast at hAi hAf
    have hAi_pos : (0 : ℝ) < Ai := by linarith [hAi.1]
    constructor
    · rw [le_div_iff₀ hAi_pos]; linarith [hAi.2, hAf.1]
    · rw [div_le_iff₀ hAi_pos]; linarith [hAi.1, hAf.2]
  · unfold gw_w7_fractionalSpeedDeviation
    simp [speed_of_gravity]
  · simp only [ligo_bbh_count, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

example : gw_w12_radiatedMassEfficiency
    (gw150914_primary_initial_mass.value : ℝ)
    (gw150914_secondary_initial_mass.value : ℝ)
    (gw150914_final_mass.value : ℝ) = 14 / 325 :=
  gw_w12_gw150914_radiated_efficiency_and_hawking_margin_matches_derived.2.1

example : gw_w12_gw250114AreaRatio 240000 400000 = 5 / 3 :=
  gw_w12_gw250114_area_ratio_and_catalog_propagation_matches_derived.2.1

#check gw_w12_radiatedMassEfficiency
#check gw_w12_retainedMassFraction
#check gw_w12_gw250114AreaRatio
#check gw_w12_gw150914_radiated_efficiency_and_hawking_margin_matches_derived
#check gw_w12_gw250114_area_ratio_and_catalog_propagation_matches_derived

/-! ## Session 994: GW150914 symmetric mass ratio / dimensionless area excess and GW250114 irreducible-mass ratio derived bridges -/

/-- **Dimensionless binary symmetric mass ratio**
    `ν(m₁, m₂) = m₁ m₂ / (m₁ + m₂)² ≤ 1 / 4`. -/
noncomputable def gw_w16_symmetricMassRatio (m1 m2 : ℝ) : ℝ :=
  (m1 * m2) / (m1 + m2) ^ 2

/-- **Effective post-to-pre-merger irreducible-mass growth ratio**
    `M_irr,f / M_irr,i = √(A_final / A_init)`. -/
noncomputable def gw_w16_effectiveRemnantMassRatio (A_init A_final : ℝ) : ℝ :=
  Real.sqrt (A_final / A_init)

/-- **GW150914 symmetric mass ratio (`ν = m₁ m₂ / M²`) & normalized Bekenstein–Hawking area excess derived bridge
    (`gw_w16_gw150914_symmetric_mass_ratio_and_squared_area_excess_matches_derived`):**
    1. For every binary with `m₁ + m₂ ≠ 0`, the normalized initial squared-mass sum satisfies
       `(m₁² + m₂²) / (m₁ + m₂)² = 1 - 2 * gw_w16_symmetricMassRatio m1 m2` and
       `gw_w16_symmetricMassRatio m1 m2 ≤ 1 / 4`;
    2. At the central GW150914 initial masses (`36 M_⊙, 29 M_⊙`),
       `gw_w16_symmetricMassRatio 36 29 = 1044 / 4225 ∈ [0.247, 0.248]`, so
       `(36² + 29²) / (36 + 29)² = 2137 / 4225`;
    3. The normalized remnant squared mass `(gw_w12_retainedMassFraction 36 29 62.2)² = 96721 / 105625`
       exceeds `2137 / 4225` by `43296 / 105625 ∈ [0.409, 0.410]`;
    4. `GW150914PrimaryMassTest`, `GW150914SecondaryMassTest`, and `GW150914FinalMassTest`
       satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w16_gw150914_symmetric_mass_ratio_and_squared_area_excess_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      (m1 ^ 2 + m2 ^ 2) / (m1 + m2) ^ 2 = 1 - 2 * gw_w16_symmetricMassRatio m1 m2 ∧
      gw_w16_symmetricMassRatio m1 m2 ≤ 1 / 4) ∧
    gw_w16_symmetricMassRatio
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) = 1044 / 4225 ∧
    gw_w16_symmetricMassRatio
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) ∈ Set.Icc (247 / 1000 : ℝ) (248 / 1000) ∧
    (gw_w12_retainedMassFraction
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ)) ^ 2 -
      (1 - 2 * gw_w16_symmetricMassRatio
        (gw150914_primary_initial_mass.value : ℝ)
        (gw150914_secondary_initial_mass.value : ℝ)) = 43296 / 105625 ∧
    (43296 / 105625 : ℝ) ∈ Set.Icc (409 / 1000 : ℝ) (410 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GW150914PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914FinalMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    gw150914PrimaryMassTest_consistent, gw150914SecondaryMassTest_consistent,
    gw150914FinalMassTest_consistent⟩
  · intro m1 m2 hne
    unfold gw_w16_symmetricMassRatio
    constructor
    · field_simp [hne]; ring
    · have hsq : 0 ≤ (m1 - m2) ^ 2 := sq_nonneg (m1 - m2)
      have hden : 0 < (m1 + m2) ^ 2 := sq_pos_of_ne_zero hne
      rw [div_le_iff₀ hden]
      nlinarith [hsq]
  · unfold gw_w16_symmetricMassRatio
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass]
    norm_num
  · unfold gw_w16_symmetricMassRatio
    simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, Set.mem_Icc]
    push_cast; constructor <;> norm_num
  · unfold gw_w12_retainedMassFraction gw_w16_symmetricMassRatio
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, gw150914_final_mass]
    norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

/-- **GW250114 effective irreducible-mass growth ratio (`√(A_final / A_init)`) & absolute area-gain derived bridge
    (`gw_w16_gw250114_irreducible_mass_ratio_and_area_gain_matches_derived`):**
    1. For every `A_init > 0` and `A_final ≥ 0`,
       `(gw_w16_effectiveRemnantMassRatio A_init A_final) ^ 2 = gw_w12_gw250114AreaRatio A_init A_final`
       and `(gw_w16_effectiveRemnantMassRatio A_init A_final) ^ 2 - 1 = gw_w7_relativeAreaGrowth A_init A_final`;
    2. At the central GW250114 areas (`240000 km², 400000 km²`),
       `gw_w16_effectiveRemnantMassRatio 240000 400000 = Real.sqrt (5 / 3) ∈ [1.29, 1.30]`;
    3. Across the 1σ area box `Ai ∈ gw250114_initial_total_area.interval` and `Af ∈ gw250114_final_area.interval`,
       the absolute horizon-area increase `Af - Ai` lies in `[96000, 224000] km²` and
       `gw_w16_effectiveRemnantMassRatio Ai Af` lies in `[1.16, 1.43]`;
    4. Both `GW250114InitialAreaTest` and `GW250114FinalAreaTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w16_gw250114_irreducible_mass_ratio_and_area_gain_matches_derived :
    (∀ A_init A_final : ℝ, 0 < A_init → 0 ≤ A_final →
      (gw_w16_effectiveRemnantMassRatio A_init A_final) ^ 2 =
        gw_w12_gw250114AreaRatio A_init A_final ∧
      (gw_w16_effectiveRemnantMassRatio A_init A_final) ^ 2 - 1 =
        gw_w7_relativeAreaGrowth A_init A_final) ∧
    gw_w16_effectiveRemnantMassRatio
      (gw250114_initial_total_area.value : ℝ) (gw250114_final_area.value : ℝ) ∈
      Set.Icc (129 / 100 : ℝ) (130 / 100) ∧
    (∀ Ai ∈ gw250114_initial_total_area.interval, ∀ Af ∈ gw250114_final_area.interval,
      Af - Ai ∈ Set.Icc (96000 : ℝ) 224000 ∧
      gw_w16_effectiveRemnantMassRatio Ai Af ∈ Set.Icc (116 / 100 : ℝ) (143 / 100)) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) := by
  refine ⟨?_, ?_, ?_, gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent⟩
  · intro A_init A_final hAi hAf
    unfold gw_w16_effectiveRemnantMassRatio gw_w12_gw250114AreaRatio gw_w7_relativeAreaGrowth
    have hq : 0 ≤ A_final / A_init := div_nonneg hAf (le_of_lt hAi)
    rw [Real.sq_sqrt hq]
    refine ⟨rfl, ?_⟩
    have hne : A_init ≠ 0 := ne_of_gt hAi
    field_simp [hne]
  · unfold gw_w16_effectiveRemnantMassRatio
    simp only [gw250114_initial_total_area, gw250114_final_area, Set.mem_Icc]
    push_cast
    constructor
    · exact Real.le_sqrt_of_sq_le (by norm_num)
    · rw [Real.sqrt_le_iff]; norm_num
  · intro Ai hAi Af hAf
    have hrat := gw_w12_gw250114_area_ratio_and_catalog_propagation_matches_derived.2.2.1 Ai hAi Af hAf
    rw [gw_w12_gw250114AreaRatio, Set.mem_Icc] at hrat
    simp only [Measurement.interval, gw250114_initial_total_area, gw250114_final_area,
      gw_w16_effectiveRemnantMassRatio, Set.mem_Icc] at hAi hAf ⊢
    push_cast at hAi hAf
    refine ⟨⟨by linarith [hAi.2, hAf.1], by linarith [hAi.1, hAf.2]⟩, ?_, ?_⟩
    · exact Real.le_sqrt_of_sq_le (by linarith [hrat.1])
    · rw [Real.sqrt_le_iff]
      exact ⟨by norm_num, by linarith [hrat.2]⟩

/-! ## Session 998: GW150914 reduced mass / chirp-mass fifth power (`M_c^5 = η^3 M^5`) and GW250114 irreversible entropy-production fraction / luminal margin derived bridges -/

/-- **Binary Newtonian reduced mass**
    `μ(m₁, m₂) = m₁ m₂ / (m₁ + m₂)` (in `M_⊙`). -/
noncomputable def gw_w20_binaryReducedMass (m1 m2 : ℝ) : ℝ :=
  (m1 * m2) / (m1 + m2)

/-- **Fifth power of the binary chirp mass**
    `M_c(m₁, m₂)⁵ = (m₁ m₂)³ / (m₁ + m₂) = η³ M_tot⁵` (in `M_⊙⁵`), governing leading-order
    quadrupole gravitational-wave phase evolution and inspiral luminosity. -/
noncomputable def gw_w20_chirpMassFifthPower (m1 m2 : ℝ) : ℝ :=
  (m1 * m2) ^ 3 / (m1 + m2)

/-- **Pre-to-post-merger horizon-area (and Bekenstein–Hawking entropy) fraction**
    `A_init / A_final = S_{BH,init} / S_{BH,final}`. -/
noncomputable def gw_w20_initialToFinalAreaFraction (A_init A_final : ℝ) : ℝ :=
  A_init / A_final

/-- **GW150914 reduced mass (`μ = η M`), chirp-mass fifth power (`M_c⁵ ∈ [28⁵, 29⁵] M_⊙⁵`), and radiated-to-reduced mass ratio derived bridge
    (`gw_w20_gw150914_chirp_mass_cubed_and_reduced_mass_matches_derived`):**
    1. For every binary with `m₁ + m₂ ≠ 0`, `gw_w20_binaryReducedMass m1 m2 = (m1 + m2) * gw_w16_symmetricMassRatio m1 m2`
       and `gw_w20_chirpMassFifthPower m1 m2 = (m1 + m2) ^ 5 * (gw_w16_symmetricMassRatio m1 m2) ^ 3`;
    2. At the central GW150914 initial masses (`36 M_⊙, 29 M_⊙`), `gw_w20_binaryReducedMass 36 29 = 1044 / 65 ∈ [16.06, 16.07] M_⊙`
       and `gw_w20_chirpMassFifthPower 36 29 = 1137893184 / 65 ∈ [(28 : ℝ) ^ 5, (29 : ℝ) ^ 5]`
       (bounding the GW150914 chirp mass inside `[28, 29] M_⊙`);
    3. The ratio of radiated mass-energy `gw_w7_mergerRadiatedEnergy 36 29 62.2 = 14 / 5 M_⊙` to
       `gw_w20_binaryReducedMass 36 29` equals `91 / 522 ∈ [0.174, 0.175]`;
    4. All four GW150914 `TestablePrediction` instances (`GW150914PrimaryMassTest`,
       `GW150914SecondaryMassTest`, `GW150914FinalMassTest`, `GW150914EnergyRadiatedTest`)
       satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w20_gw150914_chirp_mass_cubed_and_reduced_mass_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      gw_w20_binaryReducedMass m1 m2 = (m1 + m2) * gw_w16_symmetricMassRatio m1 m2 ∧
      gw_w20_chirpMassFifthPower m1 m2 =
        (m1 + m2) ^ 5 * (gw_w16_symmetricMassRatio m1 m2) ^ 3) ∧
    gw_w20_binaryReducedMass
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) = 1044 / 65 ∧
    gw_w20_binaryReducedMass
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) ∈ Set.Icc (1606 / 100 : ℝ) (1607 / 100) ∧
    gw_w20_chirpMassFifthPower
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) = 1137893184 / 65 ∧
    gw_w20_chirpMassFifthPower
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) ∈ Set.Icc ((28 : ℝ) ^ 5) ((29 : ℝ) ^ 5) ∧
    gw_w7_mergerRadiatedEnergy
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) /
      gw_w20_binaryReducedMass
        (gw150914_primary_initial_mass.value : ℝ)
        (gw150914_secondary_initial_mass.value : ℝ) = 91 / 522 ∧
    (91 / 522 : ℝ) ∈ Set.Icc (174 / 1000 : ℝ) (175 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GW150914PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914FinalMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914EnergyRadiatedTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_,
    gw150914PrimaryMassTest_consistent, gw150914SecondaryMassTest_consistent,
    gw150914FinalMassTest_consistent, gw150914EnergyRadiatedTest_consistent⟩
  · intro m1 m2 hne
    unfold gw_w20_binaryReducedMass gw_w20_chirpMassFifthPower gw_w16_symmetricMassRatio
    constructor <;> field_simp [hne]
  · unfold gw_w20_binaryReducedMass
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass]; norm_num
  · unfold gw_w20_binaryReducedMass
    simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, Set.mem_Icc]
    push_cast; constructor <;> norm_num
  · unfold gw_w20_chirpMassFifthPower
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass]; norm_num
  · unfold gw_w20_chirpMassFifthPower
    simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, Set.mem_Icc]
    push_cast; constructor <;> norm_num
  · unfold gw_w7_mergerRadiatedEnergy gw_w20_binaryReducedMass
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, gw150914_final_mass]
    norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

/-- **GW250114 irreversible Bekenstein–Hawking entropy fraction (`1 - A_init / A_final = 2/5`) & GW170817 luminal margin derived bridge
    (`gw_w20_gw250114_bekenstein_entropy_gain_and_luminal_margin_matches_derived`):**
    1. For every `A_init ≠ 0` and `A_final ≠ 0`,
       `gw_w20_initialToFinalAreaFraction A_init A_final * gw_w12_gw250114AreaRatio A_init A_final = 1`
       and `1 - gw_w20_initialToFinalAreaFraction A_init A_final = gw_w7_relativeAreaGrowth A_init A_final / gw_w12_gw250114AreaRatio A_init A_final`;
    2. At the central GW250114 areas (`240000 km², 400000 km²`),
       `gw_w20_initialToFinalAreaFraction 240000 400000 = 3 / 5` and
       `1 - gw_w20_initialToFinalAreaFraction 240000 400000 = 2 / 5` (`40%` irreversible entropy fraction),
       while across `Ai ∈ gw250114_initial_total_area.interval` and `Af ∈ gw250114_final_area.interval`,
       `gw_w20_initialToFinalAreaFraction Ai Af ∈ Set.Icc (27 / 55 : ℝ) (11 / 15)`;
    3. The GW170817 speed-of-gravity uncertainty `speed_of_gravity.uncertainty = 3 / 10 ^ 15` leaves
       `7 / 10 ^ 15` margin inside `[1 - 10⁻¹⁴, 1 + 10⁻¹⁴]`, and across `N ∈ ligo_bbh_count.interval`, `N ∈ Set.Icc (85 : ℝ) 95`;
    4. `GW250114InitialAreaTest`, `GW250114FinalAreaTest`, `GravitySpeedTest`, and `LigoBBHCountTest`
       all satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w20_gw250114_bekenstein_entropy_gain_and_luminal_margin_matches_derived :
    (∀ A_init A_final : ℝ, A_init ≠ 0 → A_final ≠ 0 →
      gw_w20_initialToFinalAreaFraction A_init A_final *
        gw_w12_gw250114AreaRatio A_init A_final = 1 ∧
      1 - gw_w20_initialToFinalAreaFraction A_init A_final =
        gw_w7_relativeAreaGrowth A_init A_final /
          gw_w12_gw250114AreaRatio A_init A_final) ∧
    gw_w20_initialToFinalAreaFraction
      (gw250114_initial_total_area.value : ℝ) (gw250114_final_area.value : ℝ) = 3 / 5 ∧
    1 - gw_w20_initialToFinalAreaFraction
      (gw250114_initial_total_area.value : ℝ) (gw250114_final_area.value : ℝ) = 2 / 5 ∧
    (∀ Ai ∈ gw250114_initial_total_area.interval, ∀ Af ∈ gw250114_final_area.interval,
      gw_w20_initialToFinalAreaFraction Ai Af ∈ Set.Icc (27 / 55 : ℝ) (11 / 15)) ∧
    1 / 10 ^ 14 - (speed_of_gravity.uncertainty : ℝ) = 7 / 10 ^ 15 ∧
    (∀ N ∈ ligo_bbh_count.interval, N ∈ Set.Icc (85 : ℝ) 95) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GravitySpeedTest) ∧
    TestablePrediction.isConsistent (alpha := LigoBBHCountTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent,
    gravitySpeedTest_consistent, ligoBBHCountTest_consistent⟩
  · intro A_init A_final hAi hAf
    unfold gw_w20_initialToFinalAreaFraction gw_w12_gw250114AreaRatio gw_w7_relativeAreaGrowth
    constructor <;> field_simp [hAi, hAf]
  · unfold gw_w20_initialToFinalAreaFraction
    simp [gw250114_initial_total_area, gw250114_final_area]; norm_num
  · unfold gw_w20_initialToFinalAreaFraction
    simp [gw250114_initial_total_area, gw250114_final_area]; norm_num
  · intro Ai hAi Af hAf
    simp only [Measurement.interval, gw250114_initial_total_area, gw250114_final_area,
      gw_w20_initialToFinalAreaFraction, Set.mem_Icc] at hAi hAf ⊢
    push_cast at hAi hAf
    have hAf_pos : (0 : ℝ) < Af := by linarith [hAf.1]
    constructor
    · rw [le_div_iff₀ hAf_pos]; linarith [hAi.1, hAf.2]
    · rw [div_le_iff₀ hAf_pos]; linarith [hAi.2, hAf.1]
  · simp [speed_of_gravity]; norm_num
  · intro N hN
    simp only [Measurement.interval, ligo_bbh_count, Set.mem_Icc] at hN ⊢
    push_cast at hN
    exact ⟨by linarith [hN.1], by linarith [hN.2]⟩

/-! ## Session 1002: Post-Newtonian mass-asymmetry identity (`δ² + 4η = 1`), GW150914 remnant retention fraction (`311/325`), and GW250114 area-doubling deficit (`1/3`) derived bridges -/

/-- **Post-Newtonian dimensionless binary mass-asymmetry parameter**
    `δ(m₁, m₂) = (m₁ - m₂) / (m₁ + m₂)`. -/
noncomputable def gw_w24_dimensionlessMassDifference (m1 m2 : ℝ) : ℝ :=
  (m1 - m2) / (m1 + m2)

/-- **Remnant mass-retention fraction**
    `M_final / (m₁ + m₂) = 1 - ε_rad`. -/
noncomputable def gw_w24_remnantMassRetentionFraction (m1 m2 m_final : ℝ) : ℝ :=
  m_final / (m1 + m2)

/-- **Horizon-area doubling deficit**
    `2 - A_final / A_init = 1 - (A_final - A_init) / A_init`. -/
noncomputable def gw_w24_areaDoublingDeficit (A_init A_final : ℝ) : ℝ :=
  2 - gw_w12_gw250114AreaRatio A_init A_final

/-- **Post-Newtonian `δ² + 4η = 1` identity, GW150914 mass asymmetry (`7/65`), and remnant mass-retention fraction (`311/325`) derived bridge
    (`gw_w24_gw150914_mass_asymmetry_and_remnant_retention_matches_derived`):**
    1. For every binary with `m₁ + m₂ ≠ 0`,
       `(gw_w24_dimensionlessMassDifference m1 m2) ^ 2 + 4 * gw_w16_symmetricMassRatio m1 m2 = 1`;
    2. At the central GW150914 initial masses (`36 M_⊙, 29 M_⊙`),
       `gw_w24_dimensionlessMassDifference 36 29 = 7 / 65` with square `49 / 4225`;
    3. At `M_final = 62.2 M_⊙`, the remnant retention fraction is
       `gw_w24_remnantMassRetentionFraction 36 29 62.2 = 311 / 325 ∈ [0.956, 0.957]`;
    4. All four GW150914 `TestablePrediction` instances (`GW150914PrimaryMassTest`,
       `GW150914SecondaryMassTest`, `GW150914FinalMassTest`, `GW150914EnergyRadiatedTest`)
       satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w24_gw150914_mass_asymmetry_and_remnant_retention_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      (gw_w24_dimensionlessMassDifference m1 m2) ^ 2 +
        4 * gw_w16_symmetricMassRatio m1 m2 = 1) ∧
    gw_w24_dimensionlessMassDifference
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) = 7 / 65 ∧
    (gw_w24_dimensionlessMassDifference
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)) ^ 2 = 49 / 4225 ∧
    gw_w24_remnantMassRetentionFraction
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) = 311 / 325 ∧
    gw_w24_remnantMassRetentionFraction
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) ∈ Set.Icc (956 / 1000 : ℝ) (957 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GW150914PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914FinalMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914EnergyRadiatedTest) := by
  have hdelta : gw_w24_dimensionlessMassDifference
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) = 7 / 65 := by
    unfold gw_w24_dimensionlessMassDifference
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass]; norm_num
  have hret : gw_w24_remnantMassRetentionFraction
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) = 311 / 325 := by
    unfold gw_w24_remnantMassRetentionFraction
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, gw150914_final_mass]
    norm_num
  refine ⟨?_, hdelta, by rw [hdelta]; norm_num, hret, ?_,
    gw150914PrimaryMassTest_consistent, gw150914SecondaryMassTest_consistent,
    gw150914FinalMassTest_consistent, gw150914EnergyRadiatedTest_consistent⟩
  · intro m1 m2 hne
    unfold gw_w24_dimensionlessMassDifference gw_w16_symmetricMassRatio
    field_simp [hne]
    ring
  · rw [hret, Set.mem_Icc]; constructor <;> norm_num

/-- **GW250114 horizon-area doubling deficit (`2 - A_final/A_init = 1/3`) & LIGO BBH catalog relative uncertainty (`1/18`) derived bridge
    (`gw_w24_gw250114_entropy_doubling_deficit_and_catalog_relative_span_matches_derived`):**
    1. For every `A_init ≠ 0` and `A_final : ℝ`,
       `gw_w24_areaDoublingDeficit A_init A_final + gw_w7_relativeAreaGrowth A_init A_final = 1`;
    2. At the central GW250114 areas (`240000 km², 400000 km²`),
       `gw_w24_areaDoublingDeficit 240000 400000 = 1 / 3`, and across
       `Ai ∈ gw250114_initial_total_area.interval`, `Af ∈ gw250114_final_area.interval`,
       `gw_w24_areaDoublingDeficit Ai Af ∈ Set.Icc (-1 / 27 : ℝ) (7 / 11)`;
    3. The LIGO BBH catalog relative uncertainty is `(ligo_bbh_count.uncertainty : ℝ) / ligo_bbh_count.value = 1 / 18`;
    4. `GW250114InitialAreaTest`, `GW250114FinalAreaTest`, `GravitySpeedTest`, and `LigoBBHCountTest`
       all satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w24_gw250114_entropy_doubling_deficit_and_catalog_relative_span_matches_derived :
    (∀ A_init A_final : ℝ, A_init ≠ 0 →
      gw_w24_areaDoublingDeficit A_init A_final +
        gw_w7_relativeAreaGrowth A_init A_final = 1) ∧
    gw_w24_areaDoublingDeficit
      (gw250114_initial_total_area.value : ℝ) (gw250114_final_area.value : ℝ) = 1 / 3 ∧
    (∀ Ai ∈ gw250114_initial_total_area.interval, ∀ Af ∈ gw250114_final_area.interval,
      gw_w24_areaDoublingDeficit Ai Af ∈ Set.Icc (-1 / 27 : ℝ) (7 / 11)) ∧
    (ligo_bbh_count.uncertainty : ℝ) / (ligo_bbh_count.value : ℝ) = 1 / 18 ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GravitySpeedTest) ∧
    TestablePrediction.isConsistent (alpha := LigoBBHCountTest) := by
  refine ⟨?_, ?_, ?_, ?_,
    gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent,
    gravitySpeedTest_consistent, ligoBBHCountTest_consistent⟩
  · intro A_init A_final hne
    unfold gw_w24_areaDoublingDeficit gw_w12_gw250114AreaRatio gw_w7_relativeAreaGrowth
    field_simp [hne]
    ring
  · unfold gw_w24_areaDoublingDeficit gw_w12_gw250114AreaRatio
    simp [gw250114_initial_total_area, gw250114_final_area]; norm_num
  · intro Ai hAi Af hAf
    have hrat := gw_w12_gw250114_area_ratio_and_catalog_propagation_matches_derived.2.2.1 Ai hAi Af hAf
    rw [Set.mem_Icc] at hrat ⊢
    unfold gw_w24_areaDoublingDeficit
    exact ⟨by linarith [hrat.2], by linarith [hrat.1]⟩
  · simp [ligo_bbh_count]; norm_num

example : gw_w16_symmetricMassRatio
    (gw150914_primary_initial_mass.value : ℝ)
    (gw150914_secondary_initial_mass.value : ℝ) = 1044 / 4225 :=
  gw_w16_gw150914_symmetric_mass_ratio_and_squared_area_excess_matches_derived.2.1

example : gw_w16_effectiveRemnantMassRatio
    (gw250114_initial_total_area.value : ℝ) (gw250114_final_area.value : ℝ) ∈
    Set.Icc (129 / 100 : ℝ) (130 / 100) :=
  gw_w16_gw250114_irreducible_mass_ratio_and_area_gain_matches_derived.2.1

example : gw_w20_binaryReducedMass
    (gw150914_primary_initial_mass.value : ℝ)
    (gw150914_secondary_initial_mass.value : ℝ) = 1044 / 65 :=
  gw_w20_gw150914_chirp_mass_cubed_and_reduced_mass_matches_derived.2.1

/-! ## Session 1006: GW150914 radiated-to-remnant mass ratio (`14/311`), GW250114 `10%` relative-uncertainty symmetry, and 1σ irreversible entropy-fraction bounds (`[4/15, 28/55]`) derived bridges -/

/-- **Ratio of radiated gravitational-wave energy to remnant mass**
    `E_rad / M_f = (m₁ + m₂ - M_f) / M_f = η_rad / η_rem`. -/
noncomputable def gw_w28_radiatedToRemnantRatio (m1 m2 Mf : ℝ) : ℝ :=
  gw_w7_mergerRadiatedEnergy m1 m2 Mf / Mf

/-- **Relative 1σ uncertainty of a `Measurement` record**
    `δx / x_0`. -/
noncomputable def gw_w28_gw250114RelativeAreaUncertainty (m : Measurement) : ℝ :=
  (m.uncertainty : ℝ) / (m.value : ℝ)

/-- **GW150914 radiated-to-remnant mass ratio (`14/311 ∈ [0.045, 0.046]`) & component mass-ratio (`29/36`) derived bridge
    (`gw_w28_gw150914_radiated_to_remnant_odds_and_mass_ratio_identities_matches_derived`):**
    1. For every binary with `m₁ + m₂ ≠ 0` and `M_f ≠ 0`,
       `gw_w28_radiatedToRemnantRatio m1 m2 Mf = gw_w12_radiatedMassEfficiency m1 m2 Mf / gw_w12_retainedMassFraction m1 m2 Mf`;
    2. At the central GW150914 parameters (`36, 29, 62.2 M_⊙`),
       `gw_w28_radiatedToRemnantRatio 36 29 62.2 = 14 / 311 ∈ Set.Icc (45 / 1000 : ℝ) (46 / 1000)`;
    3. The GW150914 secondary-to-primary mass ratio is `29 / 36` and `(1 - 29 / 36) / (1 + 29 / 36) = gw_w24_dimensionlessMassDifference 36 29`;
    4. All four GW150914 `TestablePrediction` instances (`GW150914PrimaryMassTest`,
       `GW150914SecondaryMassTest`, `GW150914FinalMassTest`, `GW150914EnergyRadiatedTest`)
       satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w28_gw150914_radiated_to_remnant_odds_and_mass_ratio_identities_matches_derived :
    (∀ m1 m2 Mf : ℝ, m1 + m2 ≠ 0 → Mf ≠ 0 →
      gw_w28_radiatedToRemnantRatio m1 m2 Mf =
        gw_w12_radiatedMassEfficiency m1 m2 Mf /
          gw_w12_retainedMassFraction m1 m2 Mf) ∧
    gw_w28_radiatedToRemnantRatio
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) = 14 / 311 ∧
    gw_w28_radiatedToRemnantRatio
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) ∈ Set.Icc (45 / 1000 : ℝ) (46 / 1000) ∧
    (gw150914_secondary_initial_mass.value : ℝ) /
      (gw150914_primary_initial_mass.value : ℝ) = 29 / 36 ∧
    (1 - (29 / 36 : ℝ)) / (1 + (29 / 36 : ℝ)) =
      gw_w24_dimensionlessMassDifference
        (gw150914_primary_initial_mass.value : ℝ)
        (gw150914_secondary_initial_mass.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := GW150914PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914FinalMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914EnergyRadiatedTest) := by
  have hodds : gw_w28_radiatedToRemnantRatio
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) = 14 / 311 := by
    unfold gw_w28_radiatedToRemnantRatio gw_w7_mergerRadiatedEnergy
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, gw150914_final_mass]
    norm_num
  refine ⟨?_, hodds, ?_, ?_, ?_,
    gw150914PrimaryMassTest_consistent, gw150914SecondaryMassTest_consistent,
    gw150914FinalMassTest_consistent, gw150914EnergyRadiatedTest_consistent⟩
  · intro m1 m2 Mf hsum hMf
    unfold gw_w28_radiatedToRemnantRatio gw_w7_mergerRadiatedEnergy
      gw_w12_radiatedMassEfficiency gw_w12_retainedMassFraction
    field_simp [hsum, hMf]
  · rw [hodds, Set.mem_Icc]; constructor <;> norm_num
  · simp only [gw150914_secondary_initial_mass, gw150914_primary_initial_mass]; norm_num
  · unfold gw_w24_dimensionlessMassDifference
    simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass]; norm_num

/-- **GW250114 `10%` relative-uncertainty symmetry & 1σ irreversible entropy-fraction bounds (`[4/15, 28/55]`) derived bridge
    (`gw_w28_gw250114_ten_percent_uncertainty_symmetry_and_irreversible_entropy_bounds_matches_derived`):**
    1. Both `gw250114_initial_total_area` and `gw250114_final_area` have exact `1 / 10` (`10%`)
       relative 1σ uncertainty (`gw_w28_gw250114RelativeAreaUncertainty`);
    2. Across the 1σ area box `Ai ∈ gw250114_initial_total_area.interval` and `Af ∈ gw250114_final_area.interval`,
       the irreversible Bekenstein–Hawking entropy production fraction `1 - gw_w20_initialToFinalAreaFraction Ai Af`
       lies in `Set.Icc (4 / 15 : ℝ) (28 / 55)`;
    3. `GW250114InitialAreaTest`, `GW250114FinalAreaTest`, `GravitySpeedTest`, and `LigoBBHCountTest`
       all satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w28_gw250114_ten_percent_uncertainty_symmetry_and_irreversible_entropy_bounds_matches_derived :
    gw_w28_gw250114RelativeAreaUncertainty gw250114_initial_total_area = 1 / 10 ∧
    gw_w28_gw250114RelativeAreaUncertainty gw250114_final_area = 1 / 10 ∧
    (∀ Ai ∈ gw250114_initial_total_area.interval, ∀ Af ∈ gw250114_final_area.interval,
      1 - gw_w20_initialToFinalAreaFraction Ai Af ∈ Set.Icc (4 / 15 : ℝ) (28 / 55)) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GravitySpeedTest) ∧
    TestablePrediction.isConsistent (alpha := LigoBBHCountTest) := by
  refine ⟨?_, ?_, ?_,
    gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent,
    gravitySpeedTest_consistent, ligoBBHCountTest_consistent⟩
  · unfold gw_w28_gw250114RelativeAreaUncertainty
    simp only [gw250114_initial_total_area]; norm_num
  · unfold gw_w28_gw250114RelativeAreaUncertainty
    simp only [gw250114_final_area]; norm_num
  · intro Ai hAi Af hAf
    have hfrac := gw_w20_gw250114_bekenstein_entropy_gain_and_luminal_margin_matches_derived.2.2.2.1 Ai hAi Af hAf
    rw [Set.mem_Icc] at hfrac ⊢
    exact ⟨by linarith [hfrac.2], by linarith [hfrac.1]⟩

/-! ## Session 1010: Radiated-to-remnant odds inversion (`1 + E_rad/M_f = 1/η_rem`) and GW150914 relative uncertainty budget (`5/36, 4/29, 37/622, 1/6`) derived bridges -/

/-- **Radiated-to-remnant mass-odds inversion (`1 + E_rad/M_f = 1/η_rem = 325/311`) derived bridge
    (`gw_w32_odds_inversion_matches_derived`):**
    1. For every binary with `m₁ + m₂ ≠ 0` and `M_f ≠ 0`,
       `1 + gw_w28_radiatedToRemnantRatio m1 m2 Mf = 1 / gw_w12_retainedMassFraction m1 m2 Mf`
       and `gw_w28_radiatedToRemnantRatio m1 m2 Mf * gw_w12_retainedMassFraction m1 m2 Mf = gw_w12_radiatedMassEfficiency m1 m2 Mf`;
    2. At the central GW150914 masses (`36, 29, 62.2 M_⊙`),
       `1 + gw_w28_radiatedToRemnantRatio 36 29 62.2 = 325 / 311 ∈ Set.Icc (1045 / 1000 : ℝ) (1046 / 1000)`;
    3. All four GW150914 `TestablePrediction` instances satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w32_odds_inversion_matches_derived :
    (∀ m1 m2 Mf : ℝ, m1 + m2 ≠ 0 → Mf ≠ 0 →
      1 + gw_w28_radiatedToRemnantRatio m1 m2 Mf =
        1 / gw_w12_retainedMassFraction m1 m2 Mf ∧
      gw_w28_radiatedToRemnantRatio m1 m2 Mf *
        gw_w12_retainedMassFraction m1 m2 Mf =
        gw_w12_radiatedMassEfficiency m1 m2 Mf) ∧
    1 + gw_w28_radiatedToRemnantRatio
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) = 325 / 311 ∧
    (325 / 311 : ℝ) ∈ Set.Icc (1045 / 1000 : ℝ) (1046 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GW150914PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914FinalMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW150914EnergyRadiatedTest) := by
  refine ⟨?_, ?_, ?_,
    gw150914PrimaryMassTest_consistent, gw150914SecondaryMassTest_consistent,
    gw150914FinalMassTest_consistent, gw150914EnergyRadiatedTest_consistent⟩
  · intro m1 m2 Mf hsum hMf
    unfold gw_w28_radiatedToRemnantRatio gw_w7_mergerRadiatedEnergy
      gw_w12_retainedMassFraction gw_w12_radiatedMassEfficiency
    refine ⟨?_, ?_⟩
    · field_simp [hsum, hMf]; ring
    · field_simp [hsum, hMf]
  · unfold gw_w28_radiatedToRemnantRatio gw_w7_mergerRadiatedEnergy
    simp [gw150914_primary_initial_mass, gw150914_secondary_initial_mass, gw150914_final_mass]
    norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

/-- **GW150914 relative uncertainty budget (`5/36`, `4/29`, `37/622 ∈ [0.059, 0.060]`, `1/6`) derived bridge
    (`gw_w32_gw150914_rel_unc_matches_derived`):**
    1. Evaluating `gw_w28_gw250114RelativeAreaUncertainty` on the four GW150914 mass-energy measurements yields
       `5 / 36` (primary), `4 / 29` (secondary), `37 / 622 ∈ Set.Icc (59 / 1000 : ℝ) (60 / 1000)` (remnant), and `1 / 6` (radiated energy);
    2. Both `GW250114InitialAreaTest` and `GW250114FinalAreaTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gw_w32_gw150914_rel_unc_matches_derived :
    gw_w28_gw250114RelativeAreaUncertainty gw150914_primary_initial_mass = 5 / 36 ∧
    gw_w28_gw250114RelativeAreaUncertainty gw150914_secondary_initial_mass = 4 / 29 ∧
    gw_w28_gw250114RelativeAreaUncertainty gw150914_final_mass = 37 / 622 ∧
    gw_w28_gw250114RelativeAreaUncertainty gw150914_energy_radiated = 1 / 6 ∧
    (37 / 622 : ℝ) ∈ Set.Icc (59 / 1000 : ℝ) (60 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent⟩
  · unfold gw_w28_gw250114RelativeAreaUncertainty
    simp only [gw150914_primary_initial_mass]; norm_num
  · unfold gw_w28_gw250114RelativeAreaUncertainty
    simp only [gw150914_secondary_initial_mass]; norm_num
  · unfold gw_w28_gw250114RelativeAreaUncertainty
    simp only [gw150914_final_mass]; norm_num
  · unfold gw_w28_gw250114RelativeAreaUncertainty
    simp only [gw150914_energy_radiated]; norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

#check gw_w16_symmetricMassRatio
#check gw_w16_effectiveRemnantMassRatio
#check gw_w20_binaryReducedMass
#check gw_w20_chirpMassFifthPower
#check gw_w20_initialToFinalAreaFraction
#check gw_w24_dimensionlessMassDifference
#check gw_w24_remnantMassRetentionFraction
#check gw_w24_areaDoublingDeficit
#check gw_w28_radiatedToRemnantRatio
#check gw_w28_gw250114RelativeAreaUncertainty
#check gw_w16_gw150914_symmetric_mass_ratio_and_squared_area_excess_matches_derived
#check gw_w16_gw250114_irreducible_mass_ratio_and_area_gain_matches_derived
#check gw_w20_gw150914_chirp_mass_cubed_and_reduced_mass_matches_derived
#check gw_w20_gw250114_bekenstein_entropy_gain_and_luminal_margin_matches_derived
#check gw_w24_gw150914_mass_asymmetry_and_remnant_retention_matches_derived
#check gw_w24_gw250114_entropy_doubling_deficit_and_catalog_relative_span_matches_derived
#check gw_w28_gw150914_radiated_to_remnant_odds_and_mass_ratio_identities_matches_derived
#check gw_w28_gw250114_ten_percent_uncertainty_symmetry_and_irreversible_entropy_bounds_matches_derived
#check gw_w32_odds_inversion_matches_derived
#check gw_w32_gw150914_rel_unc_matches_derived

assert_pure_kernel gw250114_area_growth_matches_derived
assert_pure_kernel gw170817_lightlike_speed_matches_derived
assert_pure_kernel gw150914_mass_conservation_matches_derived
assert_pure_kernel gw_w7_gw150914_energy_budget_and_hawking_bound_matches_derived
assert_pure_kernel gw_w7_gw250114_entropy_growth_and_dispersion_matches_derived
assert_pure_kernel gw_w12_gw150914_radiated_efficiency_and_hawking_margin_matches_derived
assert_pure_kernel gw_w12_gw250114_area_ratio_and_catalog_propagation_matches_derived
assert_pure_kernel gw_w16_gw150914_symmetric_mass_ratio_and_squared_area_excess_matches_derived
assert_pure_kernel gw_w16_gw250114_irreducible_mass_ratio_and_area_gain_matches_derived
assert_pure_kernel gw_w20_gw150914_chirp_mass_cubed_and_reduced_mass_matches_derived
assert_pure_kernel gw_w20_gw250114_bekenstein_entropy_gain_and_luminal_margin_matches_derived
assert_pure_kernel gw_w24_gw150914_mass_asymmetry_and_remnant_retention_matches_derived
assert_pure_kernel gw_w24_gw250114_entropy_doubling_deficit_and_catalog_relative_span_matches_derived
assert_pure_kernel gw_w28_gw150914_radiated_to_remnant_odds_and_mass_ratio_identities_matches_derived
assert_pure_kernel gw_w28_gw250114_ten_percent_uncertainty_symmetry_and_irreversible_entropy_bounds_matches_derived
assert_pure_kernel gw_w32_odds_inversion_matches_derived
assert_pure_kernel gw_w32_gw150914_rel_unc_matches_derived

end PhysProof



