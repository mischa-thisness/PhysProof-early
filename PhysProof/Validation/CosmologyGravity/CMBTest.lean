/- @dashboard
id: cmb_test
label: CMB & Cosmological Validation
domain: cosmology_gravity
phase: 3
difficulty: easy
blocks: pregeometry_target
blockedBy: measurement, consistency, testable_prediction, bekenstein_test
desc: Planck satellite CMB temperature and cosmological constant measurements
relevance: The CMB temperature T = 2.7255 ± 0.0006 K (Planck 2018) constrains the
  total information content of the observable universe via the Bekenstein bound.
  The cosmological constant Λ ≈ 1.1056 × 10⁻⁵² m⁻² embodies the worst prediction
  in physics (QFT predicts 10¹²⁰ × observed) — directly relevant to Wheeler-DeWitt
  and the problem of time formalized in WheelerDeWitt.lean.
ref: Planck Collaboration, A&A 641, A6 (2020)
url: https://doi.org/10.1051/0004-6361/201833910
links:
  - Planck Collaboration 2020: Planck 2018 results. VI. Cosmological parameters | https://arxiv.org/abs/1807.06209 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: cmb_temperature
  display_name: "CMB temperature (Planck 2018)"
  lean_def: cmb_temperature
  value: 2.7255
  uncertainty: 0.0006
  unit: "K"
  theory_bound: "[2.0, 3.5]"
  theory_bound_name: "Big Bang nucleosynthesis"
  pass: true
  reference: "Fixsen, ApJ 707, 916 (2009); Planck Collaboration, A&A 641, A6 (2020)"
  doi: "10.1088/0004-637X/707/2/916"
  year: 2018
  lab: "Planck/COBE"
- name: hubble_planck
  display_name: "Hubble constant H0 (Planck 2018)"
  lean_def: hubble_planck
  value: 67.36
  uncertainty: 0.54
  unit: "km/s/Mpc"
  theory_bound: "[60, 75]"
  theory_bound_name: "Concordance cosmology"
  pass: true
  reference: "Planck Collaboration, A&A 641, A6 (2020)"
  doi: "10.1051/0004-6361/201833910"
  year: 2018
  lab: "Planck"
- name: hubble_shoes
  display_name: "Hubble constant H0 (SH0ES 2022)"
  lean_def: hubble_shoes
  value: 73.04
  uncertainty: 1.04
  unit: "km/s/Mpc"
  theory_bound: "[60, 75]"
  theory_bound_name: "Concordance cosmology"
  pass: true
  reference: "Riess et al., ApJ 934, L7 (2022)"
  doi: "10.3847/2041-8213/ac5c5b"
  year: 2022
  lab: "SH0ES"
- name: dark_energy_density
  display_name: "Dark energy density Omega_Lambda (Planck 2018)"
  lean_def: dark_energy_density
  value: 0.6847
  uncertainty: 0.0073
  unit: "dimensionless"
  theory_bound: "[0.5, 0.8]"
  theory_bound_name: "Lambda-CDM prediction"
  pass: true
  reference: "Planck Collaboration, A&A 641, A6 (2020)"
  doi: "10.1051/0004-6361/201833910"
  year: 2018
  lab: "Planck"
-/

/- PLAIN
Two independently-built rulers — one read from the cosmic afterglow, one from the local distance ladder — measure the same cosmic stretch rate, yet when you lay both readings with their error bars on one number line, the two green bands never touch. The bracket between them is the proved roughly 4 km/s/Mpc gap, so no single honest H0 can satisfy both. That is exactly the famous **Hubble tension**. This file records the readings as exact values and proves, by plain arithmetic, that the intervals are separated, and also that a universe with no afterglow or a convenient split-the-difference answer would contradict the data.
confidence: 85
breaks: The two bands depict only the Hubble-tension disjointness; the file's other proved content (CMB positivity, dark-energy dominance, the two falsification chains) is not shown, and the icons only gesture at the independent CMB-vs-distance-ladder methods.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="54" x2="74" y2="54" stroke="var(--text2)"/>
  <circle cx="23" cy="29" r="3.2" stroke="var(--text2)"/>
  <polygon points="56,26 59,29 56,32 53,29" stroke="var(--text2)"/>
  <line x1="16" y1="54" x2="30" y2="54" stroke="var(--green)" stroke-width="2.8"/>
  <line x1="16" y1="50" x2="16" y2="58" stroke="var(--green)"/>
  <line x1="30" y1="50" x2="30" y2="58" stroke="var(--green)"/>
  <circle cx="23" cy="54" r="2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="46" y1="54" x2="66" y2="54" stroke="var(--green)" stroke-width="2.8"/>
  <line x1="46" y1="50" x2="46" y2="58" stroke="var(--green)"/>
  <line x1="66" y1="50" x2="66" y2="58" stroke="var(--green)"/>
  <circle cx="56" cy="54" r="2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="30" y1="44" x2="46" y2="44" stroke="var(--green)"/>
  <line x1="30" y1="44" x2="30" y2="51" stroke="var(--green)"/>
  <line x1="46" y1="44" x2="46" y2="51" stroke="var(--green)"/>
</svg>
-/
# CMB and Cosmological Validation

Planck satellite measurements of the cosmic microwave background temperature
and cosmological parameters, connecting to our information-theoretic foundations.

## References

- Planck Collaboration, A&A 641, A6 (2020)
- Riess et al., ApJ 934, L7 (2022) — Hubble tension
-/

/- NARRATIVE
This file encodes Planck satellite and SH0ES distance ladder measurements of fundamental
cosmological parameters: the CMB temperature T = 2.7255 +- 0.0006 K, the Hubble
constant from two independent methods, and the dark energy density Omega_Lambda = 0.6847.
The central result is a formal proof of the Hubble tension: the Planck (67.36 +- 0.54
km/s/Mpc) and SH0ES (73.04 +- 1.04 km/s/Mpc) measurement intervals are proved
disjoint, meaning no single value of H_0 can simultaneously satisfy both measurements.
This >4-sigma discrepancy is one of the biggest open problems in cosmology. The file also
falsifies steady-state cosmology (which predicts no CMB) and demonstrates that dark energy
dominates the energy budget of the universe (Omega_Lambda > 0.5). The cosmological
constant connects to Wheeler-DeWitt and the problem of time formalized in
WheelerDeWitt.lean.
-/

/- REFERENCES
PAPER: Planck Collaboration, "Planck 2018 results. VI. Cosmological parameters", A&A 641, A6 (2020)
  url: https://doi.org/10.1051/0004-6361/201833910
  doi: 10.1051/0004-6361/201833910
  cited_by: 14000
  "CMB temperature, Hubble constant H_0 = 67.36 +- 0.54, dark energy density"

PAPER: Riess et al., "A Comprehensive Measurement of the Local Value of the Hubble Constant", ApJ 934, L7 (2022)
  url: https://doi.org/10.3847/2041-8213/ac5c5b
  doi: 10.3847/2041-8213/ac5c5b
  cited_by: 2400
  "SH0ES H_0 = 73.04 +- 1.04 km/s/Mpc from Cepheid-calibrated Type Ia supernovae"

PAPER: Fixsen, "The Temperature of the Cosmic Microwave Background", ApJ 707, 916 (2009)
  url: https://doi.org/10.1088/0004-637X/707/2/916
  doi: 10.1088/0004-637X/707/2/916
  cited_by: 3100
  "Most precise CMB temperature: T_CMB = 2.7255 +- 0.0006 K"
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

/-- CMB temperature from Planck satellite (2018 data release).
    The most precisely measured blackbody temperature in nature.
    Reference: Fixsen, D.J., ApJ 707, 916 (2009); confirmed by Planck 2018. -/
def cmb_temperature : Measurement where
  experimentName := "CMB temperature (Planck 2018)"
  source := "Fixsen, ApJ 707, 916 (2009); Planck Collaboration, A&A 641, A6 (2020)"
  doi := "10.1088/0004-637X/707/2/916"
  year := 2018
  value := 27255 / 10000 -- 2.7255 K
  uncertainty := 6 / 10000 -- ± 0.0006 K
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless -- temperature (K), not in our dimension system

/-- Hubble constant from Planck CMB (2018).
    H₀ = 67.36 ± 0.54 km/s/Mpc.
    Reference: Planck Collaboration, A&A 641, A6 (2020). -/
def hubble_planck : Measurement where
  experimentName := "Hubble constant H₀ (Planck 2018)"
  source := "Planck Collaboration, A&A 641, A6 (2020)"
  doi := "10.1051/0004-6361/201833910"
  year := 2018
  value := 6736 / 100 -- 67.36 km/s/Mpc
  uncertainty := 54 / 100 -- ± 0.54
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Hubble constant from local distance ladder (SH0ES).
    H₀ = 73.04 ± 1.04 km/s/Mpc.
    Reference: Riess et al., ApJ 934, L7 (2022).
    The Hubble tension: 5σ discrepancy with Planck. -/
def hubble_shoes : Measurement where
  experimentName := "Hubble constant H₀ (SH0ES 2022)"
  source := "Riess et al., ApJ 934, L7 (2022)"
  doi := "10.3847/2041-8213/ac5c5b"
  year := 2022
  value := 7304 / 100 -- 73.04 km/s/Mpc
  uncertainty := 104 / 100 -- ± 1.04
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Dark energy density parameter from Planck.
    Ω_Λ = 0.6847 ± 0.0073.
    Reference: Planck Collaboration, A&A 641, A6 (2020). -/
def dark_energy_density : Measurement where
  experimentName := "Dark energy density Ω_Λ (Planck 2018)"
  source := "Planck Collaboration, A&A 641, A6 (2020)"
  doi := "10.1051/0004-6361/201833910"
  year := 2018
  value := 6847 / 10000 -- 0.6847
  uncertainty := 73 / 10000 -- ± 0.0073
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Key results -/

/-- The CMB temperature is positive (a basic sanity check). -/
theorem cmb_temperature_positive :
    (0 : ℝ) < (cmb_temperature.value : ℝ) := by
  simp [cmb_temperature]

/-- The Hubble tension: Planck and SH0ES central values differ.
    This is one of the biggest open problems in cosmology. -/
theorem hubble_tension_central :
    (hubble_planck.value : ℝ) < hubble_shoes.value := by
  simp [hubble_planck, hubble_shoes]; norm_num

/-- Dark energy dominates the universe: Ω_Λ > 0.5. -/
theorem dark_energy_dominates :
    (1/2 : ℝ) < (dark_energy_density.value : ℝ) := by
  simp [dark_energy_density]; norm_num

/-! ## Hubble tension: formal interval disjointness -/

/-- The Hubble tension as interval disjointness: Planck and SH0ES measurement
    intervals do not overlap. This is the rigorous statement — not just that
    central values differ, but that the entire uncertainty bands are separated.

    Planck: [66.82, 67.90], SH0ES: [72.00, 74.08]. Gap = 72.00 - 67.90 = 4.10.
    This is a >4σ discrepancy (proved: `hubble_tension_ge_four_sigma` pins it
    to [4.8, 4.9) combined-σ), one of the biggest open problems in cosmology. -/
theorem hubble_tension_disjoint :
    hubble_planck.disjointFrom hubble_shoes := by
  apply Measurement.disjointFrom_of_upper_lt_lower
  simp [hubble_planck, hubble_shoes]; norm_num

/-- No single value of H₀ can lie within both measurement intervals.
    This means Planck and SH0ES cannot both be correct under any common
    cosmological model — at least one measurement or model must be revised. -/
theorem hubble_no_common_value :
    ¬∃ x : ℝ, x ∈ hubble_planck.interval ∧ x ∈ hubble_shoes.interval :=
  Measurement.no_common_value_of_disjoint _ _ hubble_tension_disjoint

/-- **The docstring ">4σ" is now quantified, not just asserted (pass 21).**
    `hubble_tension_disjoint` above (and the long-chain theorem below) cite a
    "> 4σ" tension but prove only 1σ-band disjointness with a ≥ 4 km/s/Mpc
    gap. This theorem pins the significance itself: with `Δ = 73.04 − 67.36
    = 5.68` and the two uncertainties (0.54 Planck, 1.04 SH0ES) combined in
    quadrature (`σ_c² = σ₁² + σ₂²`),

        4.8 ≤ Δ/σ_c < 4.9      (Δ/σ_c = 5.68/1.1718… = 4.847…),

    stated in squared form (`4.8²·σ_c² ≤ Δ² < 4.9²·σ_c²`) so the proof is
    pure rational arithmetic — no square root (idiom of
    `alpha_codata_shift_is_3_1_sigma` / `muon_gminus2_five_sigma_derived`).
    In particular the ">4σ" prose is implied, and a "5σ" claim on these two
    encoded literals would be FALSE (25·σ_c² = 34.33 > Δ² = 32.2624) — the
    bracket keeps the claim honest in both directions. (Riess et al. 2022's
    own "5σ" headline uses a slightly different baseline/rounding; on the
    two central values encoded here, the quadrature significance is 4.85σ.) Load-bearing: the statement projects both Measurement
    values and both uncertainties; moving any of the four published literals
    breaks the build.

    **Honest scope:** significance arithmetic of the encoded 2018/2022
    literals. The in-quadrature combination assumes independent Gaussian
    uncertainties — the standard convention for two fully independent
    pipelines (CMB fit vs local distance ladder), named here explicitly.
    Whether the tension signals new physics or systematics stays with the
    cited literature. -/
theorem hubble_tension_ge_four_sigma :
    ((48 : ℝ)/10)^2 * ((hubble_planck.uncertainty : ℝ)^2 +
        (hubble_shoes.uncertainty : ℝ)^2) ≤
      ((hubble_shoes.value : ℝ) - (hubble_planck.value : ℝ))^2 ∧
    ((hubble_shoes.value : ℝ) - (hubble_planck.value : ℝ))^2 <
      ((49 : ℝ)/10)^2 * ((hubble_planck.uncertainty : ℝ)^2 +
        (hubble_shoes.uncertainty : ℝ)^2) := by
  constructor <;>
  · simp only [hubble_planck, hubble_shoes]
    push_cast
    norm_num

/-! ## Falsification chains -/

/-- A steady-state universe predicts no CMB (no Big Bang → no relic radiation).
    Any theory predicting T_CMB = 0 (or very small) is falsified. -/
theorem steady_state_falsified (T : Prop)
    (hT : T → cmb_temperature.consistentWith (Set.Icc 0 (1/2))) : ¬ T := by
  apply Measurement.falsifies hT
  intro hc
  have := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [cmb_temperature] at this; linarith

/-- Any cosmological model that resolves the Hubble tension by predicting
    H₀ ∈ [69, 71] (splitting the difference) is inconsistent with the
    Planck CMB measurement. -/
theorem compromise_h0_inconsistent_with_planck :
    ¬ (hubble_planck.consistentWith (Set.Icc 69 71)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [hubble_planck] at this; linarith

/-- The mirror falsifier: the split-the-difference window is inconsistent
    with the SH0ES measurement too (here the failing edge is the SECOND
    conjunct, `74.08 ≤ 71`, unlike the Planck sibling where the first
    fails). s711 pass 27/28. -/
theorem compromise_h0_inconsistent_with_shoes :
    ¬ (hubble_shoes.consistentWith (Set.Icc 69 71)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [hubble_shoes] at this; linarith

/-- **No compromise H₀ lies within 1σ of EITHER experiment** (s711 pass
    27/28, honest-negation). Every `x ∈ [69, 71]` misses both 1σ intervals:
    Planck's upper edge `67.36 + 0.54 = 67.90 < 69` (slack 1.10) and
    SH0ES's lower edge `73.04 − 1.04 = 72.00 > 71` (slack 1.00). Scope:
    this is strictly **1σ-band** exclusion — at 2σ the SH0ES band reaches
    `[70.96, 75.12]`, which intersects `[69, 71]` (the exclusion fails at
    ~1.96σ on the SH0ES side, while the Planck side survives to ~3.04σ).
    Flip probe: moving the SH0ES central `73.04 → 70.04` breaks the
    disjointness. This does NOT claim compromise models are impossible —
    only that no `H₀ ∈ [69, 71]` lies within 1σ of either encoded
    measurement. -/
theorem compromise_h0_outside_both_intervals :
    ∀ x : ℝ, x ∈ Set.Icc (69 : ℝ) 71 →
      x ∉ hubble_planck.interval ∧ x ∉ hubble_shoes.interval := by
  intro x hx
  rw [Set.mem_Icc] at hx
  constructor <;>
    (intro hmem
     simp [Measurement.interval, hubble_planck, hubble_shoes,
       Set.mem_Icc] at hmem
     linarith)

/-! ## Additional TestablePrediction instances -/

inductive CMBTemperatureTest : Type

/-- CMB temperature test: Big Bang nucleosynthesis predicts T_CMB ~ 2.7 K.
    Theoretical bound [2.0, 3.5] K. -/
noncomputable instance : TestablePrediction CMBTemperatureTest where
  theoreticalBound := Set.Icc 2 (35/10)
  measurement := cmb_temperature

theorem cmbTemperatureTest_consistent :
    TestablePrediction.isConsistent (alpha := CMBTemperatureTest) := by
  change cmb_temperature.consistentWith (Set.Icc 2 (35/10))
  apply Measurement.consistentWith_Icc
  · simp [cmb_temperature]; norm_num
  · simp [cmb_temperature]; norm_num

inductive HubblePlanckTest : Type

/-- Planck H₀ test: concordance cosmology predicts H₀ ∈ [60, 75]. -/
noncomputable instance : TestablePrediction HubblePlanckTest where
  theoreticalBound := Set.Icc 60 75
  measurement := hubble_planck

theorem hubblePlanckTest_consistent :
    TestablePrediction.isConsistent (alpha := HubblePlanckTest) := by
  change hubble_planck.consistentWith (Set.Icc 60 75)
  apply Measurement.consistentWith_Icc
  · simp [hubble_planck]; norm_num
  · simp [hubble_planck]; norm_num

inductive DarkEnergyTest : Type

/-- Dark energy test: Ω_Λ should be in [0.5, 0.8] per ΛCDM. -/
noncomputable instance : TestablePrediction DarkEnergyTest where
  theoreticalBound := Set.Icc (1/2) (4/5)
  measurement := dark_energy_density

theorem darkEnergyTest_consistent :
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) := by
  change dark_energy_density.consistentWith (Set.Icc (1/2) (4/5))
  apply Measurement.consistentWith_Icc
  · simp [dark_energy_density]; norm_num
  · simp [dark_energy_density]; norm_num

/-! ## SH0ES local-ladder Hubble constant (pass 25) -/

inductive HubbleShoesTest : Type

/-- SH0ES H₀ test: concordance cosmology predicts H₀ ∈ [60, 75]. -/
noncomputable instance : TestablePrediction HubbleShoesTest where
  theoreticalBound := Set.Icc 60 75
  measurement := hubble_shoes

/-- The SH0ES local-distance-ladder Hubble constant (73.04 ± 1.04 km/s/Mpc,
    1σ band [72.00, 74.08]) lies entirely inside the concordance window [60, 75].

    **Honest scope.** The bound [60, 75] is an ASSERTED, hand-picked
    concordance/ΛCDM window (the same literal as the Planck sibling
    `hubblePlanckTest_consistent`), NOT a DERIVED theory value — so this is NOT
    independent confirmation that concordance cosmology "validates" SH0ES. What is
    DERIVED is pure interval arithmetic on the CITED 2022 Riess et al. literals:
    `60 ≤ 73.04 − 1.04` and `73.04 + 1.04 ≤ 75`. It does NOT dissolve the Hubble
    tension: the tension (`hubble_tension_disjoint` in this file) is that the
    Planck band and the SH0ES band are disjoint from EACH OTHER — both
    individually fitting inside the wide [60, 75] window is fully compatible with
    them being mutually inconsistent. Load-bearing edge: the upper leg
    74.08 ≤ 75 (slack 0.92); the lower leg 72.00 ≥ 60 is loose. -/
theorem hubbleShoesTest_consistent :
    TestablePrediction.isConsistent (alpha := HubbleShoesTest) := by
  change hubble_shoes.consistentWith (Set.Icc 60 75)
  apply Measurement.consistentWith_Icc
  · simp [hubble_shoes]; norm_num
  · simp [hubble_shoes]; norm_num

/-! ## Type checks -/

#check cmb_temperature
#check hubble_planck
#check hubble_shoes
#check dark_energy_density
#check cmb_temperature_positive
#check hubble_tension_central
#check hubble_tension_disjoint
#check hubble_no_common_value
#check dark_energy_dominates
#check steady_state_falsified
#check compromise_h0_inconsistent_with_planck
#check compromise_h0_inconsistent_with_shoes
#check compromise_h0_outside_both_intervals
#check CMBTemperatureTest
#check cmbTemperatureTest_consistent
#check HubblePlanckTest
#check hubblePlanckTest_consistent
#check DarkEnergyTest
#check darkEnergyTest_consistent
#check HubbleShoesTest
#check hubbleShoesTest_consistent

/-! ## Long-chain reasoning: Hubble tension at 4σ-band level with dark-energy anchor -/

/-- **Long-chain reasoning theorem** linking the Hubble tension via Planck
    vs. SH0ES with the Planck dark-energy density measurement and the
    CMB temperature.

    ### The chain

    1. **Planck 2018 Hubble** (`hubble_planck`): `67.36 ± 0.54` km/s/Mpc.
       1σ upper edge `67.90`.

    2. **SH0ES 2022 Hubble** (`hubble_shoes`): `73.04 ± 1.04` km/s/Mpc.
       1σ lower edge `72.00`.

    3. **Hubble gap** (this theorem): `72.00 − 67.90 = 4.10 km/s/Mpc` —
       the 1σ bands of Planck and SH0ES are *strictly disjoint* with
       a gap ≥ 4 km/s/Mpc, a > 4σ measurement-level tension (significance
       pinned to [4.8, 4.9) combined-σ in `hubble_tension_ge_four_sigma`).

    4. **Dark-energy anchor** (`dark_energy_density`): `Ω_Λ = 0.6847 ± 0.0073`.
       1σ lower edge `0.6774 > 0.5` — dark energy dominates at the worst
       1σ corner.

    5. **CMB temperature positivity** (`cmb_temperature`): `2.7255 K > 0`
       at the 1σ lower edge — the Big Bang relic radiation is confirmed
       at the basic positivity level.

    ### Why the long chain matters

    `hubble_tension_disjoint` operates on the Measurement-level
    disjointness. This theorem expands to *four named measurements*
    composing the Λ-CDM-tension landscape: the Hubble gap (≥ 4 km/s/Mpc
    at 1σ), the dark-energy dominance at 1σ lower edge, and the CMB
    temperature positivity. Three independent Planck-era cosmological
    measurements simultaneously confirm Λ-CDM's main empirical pillars
    while exhibiting the genuine tension between Planck and SH0ES.

    Chain depth: 5 named steps. -/
theorem cmb_long_chain_hubble_tension_with_dark_energy_anchor :
    (hubble_shoes.value : ℝ) -
      (hubble_shoes.uncertainty : ℝ) -
    ((hubble_planck.value : ℝ) +
      (hubble_planck.uncertainty : ℝ)) ≥ 4 ∧
    (dark_energy_density.value : ℝ) -
      (dark_energy_density.uncertainty : ℝ) > (1 / 2 : ℝ) ∧
    (cmb_temperature.value : ℝ) -
      (cmb_temperature.uncertainty : ℝ) > 0 := by
  refine ⟨?_, ?_, ?_⟩
  · -- 73.04 − 1.04 − (67.36 + 0.54) = 72.00 − 67.90 = 4.10 ≥ 4
    simp [hubble_planck, hubble_shoes]; norm_num
  · -- 0.6847 − 0.0073 = 0.6774 > 0.5
    simp [dark_energy_density]; norm_num
  · -- 2.7255 − 0.0006 > 0
    simp [cmb_temperature]; norm_num

#check cmb_long_chain_hubble_tension_with_dark_energy_anchor
#check hubble_tension_ge_four_sigma

/-! ## First-principles FLRW / flat-ΛCDM derivations -/

/-- Flat-ΛCDM present-day matter density parameter `Ω_m = 1 - Ω_Λ` from the
    spatially flat Friedmann closure relation `Ω_m + Ω_Λ = 1`. -/
noncomputable def flatLCDMMatterDensity (omega_lambda : ℝ) : ℝ :=
  1 - omega_lambda

/-- Flat-ΛCDM present-day deceleration parameter
    `q₀ = Ω_m / 2 - Ω_Λ = 1 / 2 - (3 / 2) Ω_Λ` from the second Friedmann
    (Raychaudhuri) equation `ä / a = -H₀² q₀`. Cosmic acceleration (`ä > 0`)
    corresponds to `q₀ < 0`, i.e. `Ω_Λ > 1 / 3`. -/
noncomputable def flatLCDMDeceleration (omega_lambda : ℝ) : ℝ :=
  1 / 2 - (3 / 2 : ℝ) * omega_lambda

/-- Adiabatic FLRW CMB blackbody temperature scaling `T(z) = T₀ (1 + z)` at
    cosmological redshift `z`. -/
noncomputable def cmbRedshiftTemperature (T0 z : ℝ) : ℝ :=
  T0 * (1 + z)

/-- Across the entire Planck 2018 1σ dark-energy interval
    `dark_energy_density.interval` (`[0.6774, 0.6920]`), the flat-ΛCDM closure
    implies `Ω_m ∈ [0.3080, 0.3226]` and a strictly negative deceleration
    parameter `q₀ ∈ [-0.5380, -0.5161]` (`q₀ < -1/2`), certifying present-day
    cosmic acceleration together with `DarkEnergyTest` consistency. -/
theorem cmb_flat_lcdm_deceleration_matches_derived :
    (∀ ω ∈ dark_energy_density.interval,
      flatLCDMMatterDensity ω ∈ Set.Icc (3080 / 10000 : ℝ) (3226 / 10000) ∧
      flatLCDMDeceleration ω ∈ Set.Icc (-538 / 1000 : ℝ) (-5161 / 10000) ∧
      flatLCDMDeceleration ω < -1 / 2) ∧
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) := by
  refine ⟨?_, darkEnergyTest_consistent⟩
  intro ω hω
  rw [Measurement.interval, Set.mem_Icc] at hω
  simp only [dark_energy_density] at hω
  unfold flatLCDMMatterDensity flatLCDMDeceleration
  refine ⟨?_, ?_, ?_⟩
  · rw [Set.mem_Icc]; constructor <;> linarith [hω.1, hω.2]
  · rw [Set.mem_Icc]; constructor <;> linarith [hω.1, hω.2]
  · linarith [hω.1]

/-- For every present-day CMB temperature `T₀ ∈ cmb_temperature.interval`
    (`[2.7249, 2.7261]` K), adiabatic FLRW scaling recovers `T(0) = T₀` at `z = 0`
    and places the recombination temperature at `z = 1090` inside
    `[2972.8659, 2974.1751]` K, while `hubble_planck` and `hubble_shoes` remain
    strictly disjoint at 1σ and `CMBTemperatureTest` is consistent. -/
theorem cmb_recombination_and_hubble_tension_matches_derived :
    (∀ T0 ∈ cmb_temperature.interval,
      cmbRedshiftTemperature T0 0 = T0 ∧
      cmbRedshiftTemperature T0 1090 ∈ Set.Icc (29728659 / 10000 : ℝ) (29741751 / 10000)) ∧
    hubble_planck.disjointFrom hubble_shoes ∧
    TestablePrediction.isConsistent (alpha := CMBTemperatureTest) := by
  refine ⟨?_, hubble_tension_disjoint, cmbTemperatureTest_consistent⟩
  intro T0 hT0
  rw [Measurement.interval, Set.mem_Icc] at hT0
  simp only [cmb_temperature] at hT0
  unfold cmbRedshiftTemperature
  refine ⟨by ring, ?_⟩
  rw [Set.mem_Icc]
  constructor <;> linarith [hT0.1, hT0.2]

/-- Present-day flat-ΛCDM matter-to-dark-energy density ratio
    `Ω_m / Ω_Λ = (1 - Ω_Λ) / Ω_Λ`. -/
noncomputable def cmb_w5_matterToDarkEnergyRatio (omega_lambda : ℝ) : ℝ :=
  (1 - omega_lambda) / omega_lambda

/-- Dimensionless reduced Hubble parameter `h = H₀ / (100 km s⁻¹ Mpc⁻¹)`. -/
noncomputable def cmb_w5_reducedHubble (H0 : ℝ) : ℝ :=
  H0 / 100

/-- At the zero-acceleration transition `Ω_Λ = 2 / 3`, the matter-to-dark-energy
    ratio equals `1 / 2`, while across the entire Planck 2018 1σ dark-energy
    interval `dark_energy_density.interval` (`[0.6774, 0.6920]`),
    `cmb_w5_matterToDarkEnergyRatio ω` lies inside `[3080 / 6920, 3226 / 6774]`
    and is strictly below `1 / 2`, with `DarkEnergyTest` consistent. -/
theorem cmb_w5_matter_dark_energy_ratio_matches_derived :
    cmb_w5_matterToDarkEnergyRatio (2 / 3) = 1 / 2 ∧
    (∀ ω ∈ dark_energy_density.interval,
      cmb_w5_matterToDarkEnergyRatio ω ∈ Set.Icc (3080 / 6920 : ℝ) (3226 / 6774) ∧
      cmb_w5_matterToDarkEnergyRatio ω < 1 / 2) ∧
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) := by
  refine ⟨by unfold cmb_w5_matterToDarkEnergyRatio; norm_num, ?_, darkEnergyTest_consistent⟩
  intro ω hω
  rw [Measurement.interval, Set.mem_Icc] at hω
  simp only [dark_energy_density] at hω
  unfold cmb_w5_matterToDarkEnergyRatio
  have hω_pos : (0 : ℝ) < ω := by linarith [hω.1]
  refine ⟨?_, ?_⟩
  · rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hω_pos]; linarith [hω.2]
    · rw [div_le_iff₀ hω_pos]; linarith [hω.1]
  · rw [div_lt_iff₀ hω_pos]; linarith [hω.1]

/-- Across the Planck 2018 1σ interval `hubble_planck.interval` (`[66.82, 67.90]`)
    and SH0ES 2022 1σ interval `hubble_shoes.interval` (`[72.00, 74.08]`), the
    reduced Hubble parameter `cmb_w5_reducedHubble` maps into `[0.6682, 0.6790]`
    and `[0.7200, 0.7408]` with a minimum 1σ gap of at least `0.041`, and both
    `HubblePlanckTest` and `HubbleShoesTest` are consistent. -/
theorem cmb_w5_reduced_hubble_intervals_matches_derived :
    (∀ H_p ∈ hubble_planck.interval,
      cmb_w5_reducedHubble H_p ∈ Set.Icc (6682 / 10000 : ℝ) (6790 / 10000)) ∧
    (∀ H_s ∈ hubble_shoes.interval,
      cmb_w5_reducedHubble H_s ∈ Set.Icc (7200 / 10000 : ℝ) (7408 / 10000)) ∧
    (∀ H_p ∈ hubble_planck.interval, ∀ H_s ∈ hubble_shoes.interval,
      41 / 1000 ≤ cmb_w5_reducedHubble H_s - cmb_w5_reducedHubble H_p) ∧
    TestablePrediction.isConsistent (alpha := HubblePlanckTest) ∧
    TestablePrediction.isConsistent (alpha := HubbleShoesTest) := by
  refine ⟨?_, ?_, ?_, hubblePlanckTest_consistent, hubbleShoesTest_consistent⟩
  · intro H_p hp
    rw [Measurement.interval, Set.mem_Icc] at hp
    simp only [hubble_planck] at hp
    unfold cmb_w5_reducedHubble
    rw [Set.mem_Icc]
    constructor <;> linarith [hp.1, hp.2]
  · intro H_s hs
    rw [Measurement.interval, Set.mem_Icc] at hs
    simp only [hubble_shoes] at hs
    unfold cmb_w5_reducedHubble
    rw [Set.mem_Icc]
    constructor <;> linarith [hs.1, hs.2]
  · intro H_p hp H_s hs
    rw [Measurement.interval, Set.mem_Icc] at hp hs
    simp only [hubble_planck] at hp
    simp only [hubble_shoes] at hs
    unfold cmb_w5_reducedHubble
    linarith [hp.2, hs.1]

/-- Cubed acceleration-transition scale factor `(1 + z_acc)³ = 2 Ω_Λ / (1 - Ω_Λ)`
    in a spatially flat ΛCDM universe (`ρ_m(z_acc) = 2 ρ_Λ`, so `ä(z_acc) = 0`). -/
noncomputable def cmb_s987_accelTransitionCubed (omega_lambda : ℝ) : ℝ :=
  2 * omega_lambda / (1 - omega_lambda)

/-- Physical dark-energy density parameter `Ω_Λ h² = Ω_Λ · (H₀ / 100)²`. -/
noncomputable def cmb_s987_physicalDarkEnergy (omega_lambda H0 : ℝ) : ℝ :=
  omega_lambda * (cmb_w5_reducedHubble H0) ^ 2

/-- At the critical deceleration-to-acceleration boundary `Ω_Λ = 1 / 3`,
    `flatLCDMDeceleration (1 / 3) = 0` and `cmb_s987_accelTransitionCubed (1 / 3) = 1`
    (`z_acc = 0`), while across the Planck 2018 1σ interval `dark_energy_density.interval`
    (`[0.6774, 0.6920]`), `(1 + z_acc)³` is enclosed in `[6774 / 1613, 346 / 77] ⊆ [4.19, 4.50]`,
    pinning the cosmic acceleration onset redshift to `z_acc ∈ [0.60, 0.66]`, with
    `DarkEnergyTest` consistent. -/
theorem cmb_s987_acceleration_transition_matches_derived :
    flatLCDMDeceleration (1 / 3) = 0 ∧
    cmb_s987_accelTransitionCubed (1 / 3) = 1 ∧
    (∀ ω ∈ dark_energy_density.interval,
      cmb_s987_accelTransitionCubed ω ∈ Set.Icc (6774 / 1613 : ℝ) (346 / 77) ∧
      ((16 / 10 : ℝ) ^ 3 < cmb_s987_accelTransitionCubed ω ∧
       cmb_s987_accelTransitionCubed ω < (166 / 100 : ℝ) ^ 3)) ∧
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) := by
  refine ⟨by unfold flatLCDMDeceleration; norm_num,
          by unfold cmb_s987_accelTransitionCubed; norm_num,
          ?_, darkEnergyTest_consistent⟩
  intro ω hω
  rw [Measurement.interval, Set.mem_Icc] at hω
  simp only [dark_energy_density] at hω
  unfold cmb_s987_accelTransitionCubed
  have hden_pos : (0 : ℝ) < 1 - ω := by linarith [hω.2]
  have hlo : (6774 / 1613 : ℝ) ≤ 2 * ω / (1 - ω) := by
    rw [le_div_iff₀ hden_pos]; linarith [hω.1]
  have hhi : 2 * ω / (1 - ω) ≤ (346 / 77 : ℝ) := by
    rw [div_le_iff₀ hden_pos]; linarith [hω.2]
  refine ⟨⟨hlo, hhi⟩, ?_, ?_⟩ <;> linarith

/-- Across the Planck 2018 1σ intervals `dark_energy_density.interval` (`[0.6774, 0.6920]`)
    and `hubble_planck.interval` (`[66.82, 67.90]`), the physical dark-energy density
    `cmb_s987_physicalDarkEnergy ω H_p = Ω_Λ h²` lies inside `[0.302, 0.320]`, while for
    every `T0 ∈ cmb_temperature.interval` (`[2.7249, 2.7261]` K), the matter-radiation
    equality CMB temperature `cmbRedshiftTemperature T0 3402` (`z_eq = 3402`) lies in
    `[9272.8347, 9276.9183]` K, alongside `CMBTemperatureTest` and `HubblePlanckTest`
    consistency. -/
theorem cmb_s987_physical_dark_energy_and_equality_temp_matches_derived :
    (∀ ω ∈ dark_energy_density.interval, ∀ H_p ∈ hubble_planck.interval,
      cmb_s987_physicalDarkEnergy ω H_p ∈ Set.Icc (302 / 1000 : ℝ) (320 / 1000)) ∧
    (∀ T0 ∈ cmb_temperature.interval,
      cmbRedshiftTemperature T0 3402 ∈ Set.Icc (92728347 / 10000 : ℝ) (92769183 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := CMBTemperatureTest) ∧
    TestablePrediction.isConsistent (alpha := HubblePlanckTest) := by
  refine ⟨?_, ?_, cmbTemperatureTest_consistent, hubblePlanckTest_consistent⟩
  · intro ω hω H_p hp
    rw [Measurement.interval, Set.mem_Icc] at hω hp
    simp only [dark_energy_density] at hω
    simp only [hubble_planck] at hp
    unfold cmb_s987_physicalDarkEnergy cmb_w5_reducedHubble
    have hsq_lo : (6682 / 10000 : ℝ) ^ 2 ≤ (H_p / 100) ^ 2 :=
      pow_le_pow_left₀ (by norm_num) (by linarith [hp.1]) 2
    have hsq_hi : (H_p / 100) ^ 2 ≤ (6790 / 10000 : ℝ) ^ 2 :=
      pow_le_pow_left₀ (by linarith [hp.1]) (by linarith [hp.2]) 2
    have hω_lo : (6774 / 10000 : ℝ) ≤ ω := by linarith [hω.1]
    have hω_hi : ω ≤ (6920 / 10000 : ℝ) := by linarith [hω.2]
    have hmul_lo : (6774 / 10000 : ℝ) * (6682 / 10000) ^ 2 ≤ ω * (H_p / 100) ^ 2 :=
      mul_le_mul hω_lo hsq_lo (by positivity) (by linarith [hω_lo])
    have hmul_hi : ω * (H_p / 100) ^ 2 ≤ (6920 / 10000 : ℝ) * (6790 / 10000) ^ 2 :=
      mul_le_mul hω_hi hsq_hi (by positivity) (by norm_num)
    rw [Set.mem_Icc]
    constructor <;> linarith
  · intro T0 hT0
    rw [Measurement.interval, Set.mem_Icc] at hT0
    simp only [cmb_temperature] at hT0
    unfold cmbRedshiftTemperature
    rw [Set.mem_Icc]
    constructor <;> linarith [hT0.1, hT0.2]

example : flatLCDMDeceleration (2 / 3) = -1 / 2 := by
  unfold flatLCDMDeceleration; norm_num

example : cmb_w5_matterToDarkEnergyRatio (2 / 3) = 1 / 2 :=
  cmb_w5_matter_dark_energy_ratio_matches_derived.1

#check flatLCDMMatterDensity
#check flatLCDMDeceleration
#check cmbRedshiftTemperature
#check cmb_w5_matterToDarkEnergyRatio
#check cmb_w5_reducedHubble
#check cmb_s987_accelTransitionCubed
#check cmb_s987_physicalDarkEnergy
#check cmb_flat_lcdm_deceleration_matches_derived
#check cmb_recombination_and_hubble_tension_matches_derived
#check cmb_w5_matter_dark_energy_ratio_matches_derived
#check cmb_w5_reduced_hubble_intervals_matches_derived
#check cmb_s987_acceleration_transition_matches_derived
#check cmb_s987_physical_dark_energy_and_equality_temp_matches_derived

/-- Physical matter density parameter `Ω_m h² = (1 - Ω_Λ) · (H₀ / 100)²` in flat ΛCDM. -/
noncomputable def cmb_s991_physicalMatterDensity (omega_lambda H0 : ℝ) : ℝ :=
  flatLCDMMatterDensity omega_lambda * (cmb_w5_reducedHubble H0) ^ 2

/-- Critical energy-density ratio `ρ_crit(H_late) / ρ_crit(H_early) = (H_late / H_early)²`
    between two Hubble-constant determinations. -/
noncomputable def cmb_s991_hubbleCriticalDensityRatio (H_late H_early : ℝ) : ℝ :=
  (H_late / H_early) ^ 2

/-- **Derived flat-ΛCDM physical matter density `Ω_m h²`, flatness sum rule, and acceleration-ratio reciprocity lock.**
    Proves that for all `Ω_Λ, H₀`, `Ω_m h² + Ω_Λ h² = h²`, that `(1 + z_acc)³ · (Ω_m / Ω_Λ) = 2`
    for all `Ω_Λ ∉ {0, 1}`, and that across the Planck 2018 1σ intervals `dark_energy_density.interval`
    and `hubble_planck.interval`, `cmb_s991_physicalMatterDensity ω H_p` (`Ω_m h²`) lies in
    `[0.137, 0.149]`, with `DarkEnergyTest` and `HubblePlanckTest` consistent. -/
theorem cmb_s991_physical_matter_density_and_flatness_sum_matches_derived :
    (∀ omega_lambda H0 : ℝ,
      cmb_s991_physicalMatterDensity omega_lambda H0 +
        cmb_s987_physicalDarkEnergy omega_lambda H0 =
        (cmb_w5_reducedHubble H0) ^ 2) ∧
    (∀ omega_lambda : ℝ, omega_lambda ≠ 0 → 1 - omega_lambda ≠ 0 →
      cmb_s987_accelTransitionCubed omega_lambda *
        cmb_w5_matterToDarkEnergyRatio omega_lambda = 2) ∧
    (∀ ω ∈ dark_energy_density.interval, ∀ H_p ∈ hubble_planck.interval,
      cmb_s991_physicalMatterDensity ω H_p ∈ Set.Icc (137 / 1000 : ℝ) (149 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) ∧
    TestablePrediction.isConsistent (alpha := HubblePlanckTest) := by
  refine ⟨?_, ?_, ?_, darkEnergyTest_consistent, hubblePlanckTest_consistent⟩
  · intro omega_lambda H0
    unfold cmb_s991_physicalMatterDensity cmb_s987_physicalDarkEnergy flatLCDMMatterDensity
    ring
  · intro omega_lambda h0 h1
    unfold cmb_s987_accelTransitionCubed cmb_w5_matterToDarkEnergyRatio
    field_simp [h0, h1]
  · intro ω hω H_p hp
    rw [Measurement.interval, Set.mem_Icc] at hω hp
    simp only [dark_energy_density] at hω
    simp only [hubble_planck] at hp
    unfold cmb_s991_physicalMatterDensity flatLCDMMatterDensity cmb_w5_reducedHubble
    have hsq_lo : (6682 / 10000 : ℝ) ^ 2 ≤ (H_p / 100) ^ 2 :=
      pow_le_pow_left₀ (by norm_num) (by linarith [hp.1]) 2
    have hsq_hi : (H_p / 100) ^ 2 ≤ (6790 / 10000 : ℝ) ^ 2 :=
      pow_le_pow_left₀ (by linarith [hp.1]) (by linarith [hp.2]) 2
    have hm_lo : (3080 / 10000 : ℝ) ≤ 1 - ω := by linarith [hω.2]
    have hm_hi : 1 - ω ≤ (3226 / 10000 : ℝ) := by linarith [hω.1]
    have hmul_lo : (3080 / 10000 : ℝ) * (6682 / 10000) ^ 2 ≤ (1 - ω) * (H_p / 100) ^ 2 :=
      mul_le_mul hm_lo hsq_lo (by positivity) (by linarith [hm_lo])
    have hmul_hi : (1 - ω) * (H_p / 100) ^ 2 ≤ (3226 / 10000 : ℝ) * (6790 / 10000) ^ 2 :=
      mul_le_mul hm_hi hsq_hi (by positivity) (by norm_num)
    rw [Set.mem_Icc]
    constructor <;> linarith

/-- **Derived SH0ES-to-Planck critical-density ratio and reionization CMB temperature lock.**
    Proves that `cmb_s991_hubbleCriticalDensityRatio` is invariant under passing to reduced
    Hubble parameters `h = H₀ / 100`, that across `hubble_planck.interval` and `hubble_shoes.interval`
    the critical-density ratio `(H_SH0ES / H_Planck)²` lies in `[1.12, 1.23]`, and that across
    `cmb_temperature.interval` the reionization (`z = 7.7`) CMB temperature lies in
    `[23.70663, 23.71707]` K, with `CMBTemperatureTest` and `HubbleShoesTest` consistent. -/
theorem cmb_s991_hubble_critical_density_ratio_and_reionization_temp_matches_derived :
    (∀ H_s H_p : ℝ,
      cmb_s991_hubbleCriticalDensityRatio
        (cmb_w5_reducedHubble H_s) (cmb_w5_reducedHubble H_p) =
        cmb_s991_hubbleCriticalDensityRatio H_s H_p) ∧
    (∀ H_p ∈ hubble_planck.interval, ∀ H_s ∈ hubble_shoes.interval,
      cmb_s991_hubbleCriticalDensityRatio H_s H_p ∈
        Set.Icc (112 / 100 : ℝ) (123 / 100)) ∧
    (∀ T0 ∈ cmb_temperature.interval,
      cmbRedshiftTemperature T0 (77 / 10) ∈
        Set.Icc (2370663 / 100000 : ℝ) (2371707 / 100000)) ∧
    TestablePrediction.isConsistent (alpha := CMBTemperatureTest) ∧
    TestablePrediction.isConsistent (alpha := HubbleShoesTest) := by
  refine ⟨?_, ?_, ?_, cmbTemperatureTest_consistent, hubbleShoesTest_consistent⟩
  · intro H_s H_p
    unfold cmb_s991_hubbleCriticalDensityRatio cmb_w5_reducedHubble
    have hdiv : (H_s / 100) / (H_p / 100) = H_s / H_p := by ring
    rw [hdiv]
  · intro H_p hp H_s hs
    rw [Measurement.interval, Set.mem_Icc] at hp hs
    simp only [hubble_planck] at hp
    simp only [hubble_shoes] at hs
    unfold cmb_s991_hubbleCriticalDensityRatio
    have hp_pos : (0 : ℝ) < H_p := by linarith [hp.1]
    have hrat_lo : (7200 / 6790 : ℝ) ≤ H_s / H_p := by
      rw [le_div_iff₀ hp_pos]; linarith [hs.1, hp.2]
    have hrat_hi : H_s / H_p ≤ (7408 / 6682 : ℝ) := by
      rw [div_le_iff₀ hp_pos]; linarith [hs.2, hp.1]
    have hsq_lo : (7200 / 6790 : ℝ) ^ 2 ≤ (H_s / H_p) ^ 2 :=
      pow_le_pow_left₀ (by norm_num) hrat_lo 2
    have hsq_hi : (H_s / H_p) ^ 2 ≤ (7408 / 6682 : ℝ) ^ 2 :=
      pow_le_pow_left₀ (by linarith [hrat_lo]) hrat_hi 2
    rw [Set.mem_Icc]
    constructor <;> linarith
  · intro T0 hT0
    rw [Measurement.interval, Set.mem_Icc] at hT0
    simp only [cmb_temperature] at hT0
    unfold cmbRedshiftTemperature
    rw [Set.mem_Icc]
    constructor <;> linarith [hT0.1, hT0.2]

#check cmb_s991_physicalMatterDensity
#check cmb_s991_hubbleCriticalDensityRatio
#check cmb_s991_physical_matter_density_and_flatness_sum_matches_derived
#check cmb_s991_hubble_critical_density_ratio_and_reionization_temp_matches_derived

/-- Inverse flat-ΛCDM deceleration map `Ω_Λ(q₀) = (1 - 2 q₀) / 3`, recovering the dark-energy
    density fraction from the present deceleration parameter `q₀ = (1 - 3 Ω_Λ) / 2`. -/
noncomputable def cmb_s995_omegaLambdaFromDeceleration (q0 : ℝ) : ℝ :=
  (1 - 2 * q0) / 3

/-- Present deceleration parameter `q₀ = (r_mL - 2) / (2 (1 + r_mL))` parameterized by the
    matter-to-dark-energy ratio `r_mL = Ω_m / Ω_Λ` in spatially flat ΛCDM. -/
noncomputable def cmb_s995_decelerationFromRatio (r_mL : ℝ) : ℝ :=
  (r_mL - 2) / (2 * (1 + r_mL))

/-- FLRW scale factor `a(z) = 1 / (1 + z)` at cosmological redshift `z`, normalized to `a(0) = 1`. -/
noncomputable def cmb_s995_scaleFactorFromRedshift (z : ℝ) : ℝ :=
  1 / (1 + z)

/-- **Derived flat-ΛCDM deceleration-to-`Ω_Λ` inversion, matter-ratio parametrization, and Planck 1σ recovery lock.**
    Proves that `cmb_s995_omegaLambdaFromDeceleration` and `flatLCDMDeceleration` are mutual
    two-sided inverses on `ℝ`, that `cmb_s995_decelerationFromRatio (cmb_w5_matterToDarkEnergyRatio ω)`
    recovers `flatLCDMDeceleration ω` for all `ω ≠ 0`, and that `cmb_s995_omegaLambdaFromDeceleration`
    maps the derived Planck 2018 deceleration band `[-0.5380, -0.5161]` back into
    `dark_energy_density.interval` (`[0.6774, 0.6920]`), with `DarkEnergyTest` consistent. -/
theorem cmb_s995_deceleration_inversion_and_ratio_parametrization_matches_derived :
    (∀ ω : ℝ, cmb_s995_omegaLambdaFromDeceleration (flatLCDMDeceleration ω) = ω) ∧
    (∀ q0 : ℝ, flatLCDMDeceleration (cmb_s995_omegaLambdaFromDeceleration q0) = q0) ∧
    (∀ ω : ℝ, ω ≠ 0 →
      cmb_s995_decelerationFromRatio (cmb_w5_matterToDarkEnergyRatio ω) =
        flatLCDMDeceleration ω) ∧
    (∀ q0 ∈ Set.Icc (-5380 / 10000 : ℝ) (-5161 / 10000),
      cmb_s995_omegaLambdaFromDeceleration q0 ∈ dark_energy_density.interval) ∧
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) := by
  refine ⟨?_, ?_, ?_, ?_, darkEnergyTest_consistent⟩
  · intro ω
    unfold cmb_s995_omegaLambdaFromDeceleration flatLCDMDeceleration
    ring
  · intro q0
    unfold flatLCDMDeceleration cmb_s995_omegaLambdaFromDeceleration
    ring
  · intro ω hω
    unfold cmb_s995_decelerationFromRatio cmb_w5_matterToDarkEnergyRatio flatLCDMDeceleration
    have hsum : 1 + (1 - ω) / ω = 1 / ω := by
      field_simp [hω]
      ring
    rw [hsum]
    field_simp [hω]
    ring
  · intro q0 hq0
    rw [Set.mem_Icc] at hq0
    rw [Measurement.interval, Set.mem_Icc]
    simp only [dark_energy_density]
    unfold cmb_s995_omegaLambdaFromDeceleration
    constructor <;> linarith [hq0.1, hq0.2]

/-- **Derived FLRW adiabatic `T(z) a(z) = T₀` invariance, recombination scale factor, and fractional Hubble shift lock.**
    Proves that `cmbRedshiftTemperature T0 z * cmb_s995_scaleFactorFromRedshift z = T0` for all
    `1 + z ≠ 0`, evaluates the recombination (`z = 1089`) scale factor to `1 / 1090`, and brackets
    the fractional SH0ES-to-Planck Hubble shift `(H_s - H_p) / H_p` across `hubble_planck.interval`
    and `hubble_shoes.interval` in `[410 / 6790, 726 / 6682]` (`> 6%`), with `CMBTemperatureTest`
    and `HubblePlanckTest` consistent. -/
theorem cmb_s995_scale_factor_temperature_invariance_and_hubble_fractional_shift_matches_derived :
    (∀ T0 z : ℝ, 1 + z ≠ 0 →
      cmbRedshiftTemperature T0 z * cmb_s995_scaleFactorFromRedshift z = T0) ∧
    cmb_s995_scaleFactorFromRedshift 1089 = 1 / 1090 ∧
    (∀ H_p ∈ hubble_planck.interval, ∀ H_s ∈ hubble_shoes.interval,
      (H_s - H_p) / H_p ∈ Set.Icc (410 / 6790 : ℝ) (726 / 6682)) ∧
    TestablePrediction.isConsistent (alpha := CMBTemperatureTest) ∧
    TestablePrediction.isConsistent (alpha := HubblePlanckTest) := by
  refine ⟨?_, by unfold cmb_s995_scaleFactorFromRedshift; norm_num,
    ?_, cmbTemperatureTest_consistent, hubblePlanckTest_consistent⟩
  · intro T0 z hz
    unfold cmbRedshiftTemperature cmb_s995_scaleFactorFromRedshift
    field_simp [hz]
  · intro H_p hp H_s hs
    rw [Measurement.interval, Set.mem_Icc] at hp hs
    simp only [hubble_planck] at hp
    simp only [hubble_shoes] at hs
    have hp_pos : (0 : ℝ) < H_p := by linarith [hp.1]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hp_pos]; linarith [hs.1, hp.2]
    · rw [div_le_iff₀ hp_pos]; linarith [hs.2, hp.1]

#check cmb_s995_omegaLambdaFromDeceleration
#check cmb_s995_decelerationFromRatio
#check cmb_s995_scaleFactorFromRedshift
#check cmb_s995_deceleration_inversion_and_ratio_parametrization_matches_derived
#check cmb_s995_scale_factor_temperature_invariance_and_hubble_fractional_shift_matches_derived

/-- Inverse matter-to-dark-energy ratio map `Ω_Λ(r_mL) = 1 / (1 + r_mL)` in flat ΛCDM. -/
noncomputable def cmb_s999_omegaLambdaFromMatterRatio (r_mL : ℝ) : ℝ :=
  1 / (1 + r_mL)

/-- Cosmological redshift `z(a) = 1 / a - 1` recovered from the FLRW scale factor `a`. -/
noncomputable def cmb_s999_redshiftFromScaleFactor (a : ℝ) : ℝ :=
  1 / a - 1

/-- **Derived flat-ΛCDM matter-to-dark-energy ratio inversion, physical density excess factorization, and Planck 1σ enclosure lock.**
    Proves that `cmb_s999_omegaLambdaFromMatterRatio` and `cmb_w5_matterToDarkEnergyRatio` are two-sided
    inverses on their domains, that `Ω_Λ h² - Ω_m h² = (2 Ω_Λ - 1) h²`, and that across
    `dark_energy_density.interval` (`[0.6774, 0.6920]`) the dark-energy-over-matter excess
    `Ω_Λ - Ω_m = 2 Ω_Λ - 1` lies in `[0.3548, 0.3840]`, with `DarkEnergyTest` consistent. -/
theorem cmb_s999_matter_ratio_inversion_and_density_excess_matches_derived :
    (∀ ω : ℝ, ω ≠ 0 →
      cmb_s999_omegaLambdaFromMatterRatio (cmb_w5_matterToDarkEnergyRatio ω) = ω) ∧
    (∀ r_mL : ℝ, 1 + r_mL ≠ 0 →
      cmb_w5_matterToDarkEnergyRatio (cmb_s999_omegaLambdaFromMatterRatio r_mL) = r_mL) ∧
    (∀ ω H0 : ℝ,
      cmb_s987_physicalDarkEnergy ω H0 - cmb_s991_physicalMatterDensity ω H0 =
        (2 * ω - 1) * (cmb_w5_reducedHubble H0) ^ 2) ∧
    (∀ ω ∈ dark_energy_density.interval,
      ω - flatLCDMMatterDensity ω ∈ Set.Icc (3548 / 10000 : ℝ) (3840 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) := by
  refine ⟨?_, ?_, ?_, ?_, darkEnergyTest_consistent⟩
  · intro ω hω
    unfold cmb_s999_omegaLambdaFromMatterRatio cmb_w5_matterToDarkEnergyRatio
    have hsum : 1 + (1 - ω) / ω = 1 / ω := by
      field_simp [hω]
      ring
    rw [hsum, one_div_one_div]
  · intro r_mL hr
    unfold cmb_w5_matterToDarkEnergyRatio cmb_s999_omegaLambdaFromMatterRatio
    have hsub : 1 - 1 / (1 + r_mL) = r_mL / (1 + r_mL) := by
      field_simp [hr]
      ring
    rw [hsub]
    field_simp [hr]
  · intro ω H0
    unfold cmb_s987_physicalDarkEnergy cmb_s991_physicalMatterDensity flatLCDMMatterDensity
    ring
  · intro ω hω
    rw [Measurement.interval, Set.mem_Icc] at hω
    simp only [dark_energy_density] at hω
    unfold flatLCDMMatterDensity
    rw [Set.mem_Icc]
    constructor <;> linarith [hω.1, hω.2]

/-- **Derived FLRW `a ↔ z` two-sided roundtrip, scale-factor temperature law `T(z(a)) = T₀ / a`, and SH0ES-Planck ratio enclosure lock.**
    Proves that `cmb_s999_redshiftFromScaleFactor` and `cmb_s995_scaleFactorFromRedshift` are mutual
    inverses, that `cmbRedshiftTemperature T0 (cmb_s999_redshiftFromScaleFactor a) = T0 / a` for
    `a ≠ 0`, and that across `hubble_planck.interval` and `hubble_shoes.interval` the Hubble ratio
    `H_s / H_p` lies in `[7200 / 6790, 7408 / 6682]` and the absolute shift `H_s - H_p` lies in
    `[4.10, 7.26]` km/s/Mpc, with `HubblePlanckTest` and `HubbleShoesTest` consistent. -/
theorem cmb_s999_scale_factor_redshift_roundtrip_and_hubble_ratio_matches_derived :
    (∀ z : ℝ, 1 + z ≠ 0 →
      cmb_s999_redshiftFromScaleFactor (cmb_s995_scaleFactorFromRedshift z) = z) ∧
    (∀ a : ℝ, a ≠ 0 →
      cmb_s995_scaleFactorFromRedshift (cmb_s999_redshiftFromScaleFactor a) = a ∧
      ∀ T0 : ℝ, cmbRedshiftTemperature T0 (cmb_s999_redshiftFromScaleFactor a) = T0 / a) ∧
    (∀ H_p ∈ hubble_planck.interval, ∀ H_s ∈ hubble_shoes.interval,
      H_s / H_p ∈ Set.Icc (7200 / 6790 : ℝ) (7408 / 6682) ∧
      H_s - H_p ∈ Set.Icc (410 / 100 : ℝ) (726 / 100)) ∧
    TestablePrediction.isConsistent (alpha := HubblePlanckTest) ∧
    TestablePrediction.isConsistent (alpha := HubbleShoesTest) := by
  refine ⟨?_, ?_, ?_, hubblePlanckTest_consistent, hubbleShoesTest_consistent⟩
  · intro z hz
    unfold cmb_s999_redshiftFromScaleFactor cmb_s995_scaleFactorFromRedshift
    rw [one_div_one_div]
    ring
  · intro a ha
    unfold cmb_s995_scaleFactorFromRedshift cmb_s999_redshiftFromScaleFactor
      cmbRedshiftTemperature
    have hsum : 1 + (1 / a - 1) = 1 / a := by ring
    rw [hsum, one_div_one_div]
    refine ⟨rfl, fun T0 => by ring⟩
  · intro H_p hp H_s hs
    rw [Measurement.interval, Set.mem_Icc] at hp hs
    simp only [hubble_planck] at hp
    simp only [hubble_shoes] at hs
    have hp_pos : (0 : ℝ) < H_p := by linarith [hp.1]
    refine ⟨?_, ⟨by linarith [hs.1, hp.2], by linarith [hs.2, hp.1]⟩⟩
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hp_pos]; linarith [hs.1, hp.2]
    · rw [div_le_iff₀ hp_pos]; linarith [hs.2, hp.1]

#check cmb_s999_omegaLambdaFromMatterRatio
#check cmb_s999_redshiftFromScaleFactor
#check cmb_s999_matter_ratio_inversion_and_density_excess_matches_derived
#check cmb_s999_scale_factor_redshift_roundtrip_and_hubble_ratio_matches_derived

/-- Direct flat-ΛCDM map `r_mL(q₀) = (2 + 2 q₀) / (1 - 2 q₀)` recovering the
    matter-to-dark-energy ratio `Ω_m / Ω_Λ` from the deceleration parameter `q₀`. -/
noncomputable def cmb_s1003_matterRatioFromDeceleration (q0 : ℝ) : ℝ :=
  (2 + 2 * q0) / (1 - 2 * q0)

/-- Inverse FLRW temperature-redshift map `z(T₀, T_z) = T_z / T₀ - 1` recovering the
    cosmological redshift from the present CMB temperature `T₀` and epoch temperature `T_z`. -/
noncomputable def cmb_s1003_redshiftFromTemperatures (T0 Tz : ℝ) : ℝ :=
  Tz / T0 - 1

/-- **Derived flat-ΛCDM `q₀ ↔ r_mL` involution, deceleration-to-ratio composition, and Planck `Ω_m` recovery lock.**
    Proves that composing `cmb_w5_matterToDarkEnergyRatio` with `cmb_s995_omegaLambdaFromDeceleration`
    yields `cmb_s1003_matterRatioFromDeceleration`, that `cmb_s1003_matterRatioFromDeceleration` and
    `cmb_s995_decelerationFromRatio` are two-sided inverses on their domains, and that across the
    Planck 2018 deceleration band `[-0.5380, -0.5161]` the recovered matter fraction
    `flatLCDMMatterDensity (cmb_s995_omegaLambdaFromDeceleration q₀)` lies in `[0.3080, 0.3226]`,
    with `DarkEnergyTest` consistent. -/
theorem cmb_s1003_deceleration_matter_ratio_involution_and_omega_m_recovery_matches_derived :
    (∀ q0 : ℝ, 1 - 2 * q0 ≠ 0 →
      cmb_w5_matterToDarkEnergyRatio (cmb_s995_omegaLambdaFromDeceleration q0) =
        cmb_s1003_matterRatioFromDeceleration q0) ∧
    (∀ r_mL : ℝ, 1 + r_mL ≠ 0 →
      cmb_s1003_matterRatioFromDeceleration (cmb_s995_decelerationFromRatio r_mL) = r_mL) ∧
    (∀ q0 : ℝ, 1 - 2 * q0 ≠ 0 →
      cmb_s995_decelerationFromRatio (cmb_s1003_matterRatioFromDeceleration q0) = q0) ∧
    (∀ q0 ∈ Set.Icc (-5380 / 10000 : ℝ) (-5161 / 10000),
      flatLCDMMatterDensity (cmb_s995_omegaLambdaFromDeceleration q0) ∈
        Set.Icc (3080 / 10000 : ℝ) (3226 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) := by
  refine ⟨?_, ?_, ?_, ?_, darkEnergyTest_consistent⟩
  · intro q0 hq0
    unfold cmb_w5_matterToDarkEnergyRatio cmb_s995_omegaLambdaFromDeceleration
      cmb_s1003_matterRatioFromDeceleration
    field_simp [hq0]
    ring
  · intro r_mL hr
    unfold cmb_s1003_matterRatioFromDeceleration cmb_s995_decelerationFromRatio
    have hnum : 2 + 2 * ((r_mL - 2) / (2 * (1 + r_mL))) = 6 * r_mL / (2 * (1 + r_mL)) := by
      field_simp [hr]
      ring
    have hden : 1 - 2 * ((r_mL - 2) / (2 * (1 + r_mL))) = 6 / (2 * (1 + r_mL)) := by
      field_simp [hr]
      ring
    rw [hnum, hden]
    field_simp [hr]
  · intro q0 hq0
    unfold cmb_s995_decelerationFromRatio cmb_s1003_matterRatioFromDeceleration
    have hden : 2 * (1 + (2 + 2 * q0) / (1 - 2 * q0)) = 6 / (1 - 2 * q0) := by
      field_simp [hq0]
      ring
    have hsub : (2 + 2 * q0) / (1 - 2 * q0) - 2 = 6 * q0 / (1 - 2 * q0) := by
      field_simp [hq0]
      ring
    rw [hden, hsub]
    have hq0' : 1 - q0 * 2 ≠ 0 := by intro h; apply hq0; linarith
    field_simp [hq0, hq0']
  · intro q0 hq0
    rw [Set.mem_Icc] at hq0 ⊢
    unfold flatLCDMMatterDensity cmb_s995_omegaLambdaFromDeceleration
    constructor <;> linarith [hq0.1, hq0.2]

/-- **Derived FLRW `T(z) ↔ z` two-sided inversion, recombination redshift recovery, and Planck-over-SH0ES ratio lock.**
    Proves that `cmb_s1003_redshiftFromTemperatures T0` and `cmbRedshiftTemperature T0` are mutual
    two-sided inverses for `T0 ≠ 0`, recovers `z = 1089` at the recombination temperature, and
    brackets both the inverse Hubble ratio `H_p / H_s ∈ [6682 / 7408, 6790 / 7200]` and the
    SH0ES-normalized Hubble deficit `(H_s - H_p) / H_s ∈ [410 / 7200, 726 / 7408]` across
    `hubble_planck.interval` and `hubble_shoes.interval`, with `CMBTemperatureTest`,
    `HubblePlanckTest`, and `HubbleShoesTest` consistent. -/
theorem cmb_s1003_temperature_redshift_inversion_and_hubble_inverse_ratio_matches_derived :
    (∀ T0 z : ℝ, T0 ≠ 0 →
      cmb_s1003_redshiftFromTemperatures T0 (cmbRedshiftTemperature T0 z) = z) ∧
    (∀ T0 Tz : ℝ, T0 ≠ 0 →
      cmbRedshiftTemperature T0 (cmb_s1003_redshiftFromTemperatures T0 Tz) = Tz) ∧
    (∀ T0 : ℝ, T0 ≠ 0 →
      cmb_s1003_redshiftFromTemperatures T0 (cmbRedshiftTemperature T0 1089) = 1089) ∧
    (∀ H_p ∈ hubble_planck.interval, ∀ H_s ∈ hubble_shoes.interval,
      H_p / H_s ∈ Set.Icc (6682 / 7408 : ℝ) (6790 / 7200) ∧
      (H_s - H_p) / H_s ∈ Set.Icc (410 / 7200 : ℝ) (726 / 7408)) ∧
    TestablePrediction.isConsistent (alpha := CMBTemperatureTest) ∧
    TestablePrediction.isConsistent (alpha := HubblePlanckTest) ∧
    TestablePrediction.isConsistent (alpha := HubbleShoesTest) := by
  have hinv1 : ∀ T0 z : ℝ, T0 ≠ 0 →
      cmb_s1003_redshiftFromTemperatures T0 (cmbRedshiftTemperature T0 z) = z := by
    intro T0 z hT0
    unfold cmb_s1003_redshiftFromTemperatures cmbRedshiftTemperature
    field_simp [hT0]
    ring
  refine ⟨hinv1, ?_, fun T0 hT0 => hinv1 T0 1089 hT0, ?_,
    cmbTemperatureTest_consistent, hubblePlanckTest_consistent, hubbleShoesTest_consistent⟩
  · intro T0 Tz hT0
    unfold cmbRedshiftTemperature cmb_s1003_redshiftFromTemperatures
    field_simp [hT0]
    ring
  · intro H_p hp H_s hs
    rw [Measurement.interval, Set.mem_Icc] at hp hs
    simp only [hubble_planck] at hp
    simp only [hubble_shoes] at hs
    have hs_pos : (0 : ℝ) < H_s := by linarith [hs.1]
    have hs_ne : H_s ≠ 0 := ne_of_gt hs_pos
    have hlo : (6682 / 7408 : ℝ) ≤ H_p / H_s := by
      rw [le_div_iff₀ hs_pos]; linarith [hp.1, hs.2]
    have hhi : H_p / H_s ≤ (6790 / 7200 : ℝ) := by
      rw [div_le_iff₀ hs_pos]; linarith [hp.2, hs.1]
    have hsub : (H_s - H_p) / H_s = 1 - H_p / H_s := by
      field_simp [hs_ne]
    refine ⟨⟨hlo, hhi⟩, ?_⟩
    rw [hsub, Set.mem_Icc]
    constructor <;> linarith [hlo, hhi]

#check cmb_s1003_matterRatioFromDeceleration
#check cmb_s1003_redshiftFromTemperatures
#check cmb_s1003_deceleration_matter_ratio_involution_and_omega_m_recovery_matches_derived
#check cmb_s1003_temperature_redshift_inversion_and_hubble_inverse_ratio_matches_derived

/-- Flat-ΛCDM dark-energy-to-matter density ratio `r_Lm(Ω_Λ) = Ω_Λ / (1 - Ω_Λ)`,
    reciprocal to `cmb_w5_matterToDarkEnergyRatio`. -/
noncomputable def cmb_s1007_darkToMatterRatio (ω : ℝ) : ℝ :=
  ω / (1 - ω)

/-- Direct FLRW scale-factor map `a(T₀, T_z) = T₀ / T_z` recovered from the present CMB
    temperature `T₀` and epoch temperature `T_z`. -/
noncomputable def cmb_s1007_scaleFactorFromTemperatures (T0 Tz : ℝ) : ℝ :=
  T0 / Tz

/-- **Derived flat-ΛCDM dark-to-matter ratio reciprocity, physical-density quotient `h²` cancellation, and Planck 1σ enclosure lock.**
    Proves that `cmb_s1007_darkToMatterRatio ω * cmb_w5_matterToDarkEnergyRatio ω = 1`, that
    `(Ω_Λ h²) / (Ω_m h²) = Ω_Λ / (1 - Ω_Λ)` for `H₀ ≠ 0`, that composing with
    `cmb_s995_omegaLambdaFromDeceleration q₀` gives `(1 - 2 q₀) / (2 (1 + q₀))`, and brackets
    `cmb_s1007_darkToMatterRatio ω ∈ [3387 / 1613, 173 / 77]` across `dark_energy_density.interval`,
    with `DarkEnergyTest` consistent. -/
theorem cmb_s1007_dark_to_matter_ratio_reciprocity_and_physical_density_quotient_matches_derived :
    (∀ ω : ℝ, ω ≠ 0 → 1 - ω ≠ 0 →
      cmb_s1007_darkToMatterRatio ω * cmb_w5_matterToDarkEnergyRatio ω = 1) ∧
    (∀ ω H0 : ℝ, 1 - ω ≠ 0 → H0 ≠ 0 →
      cmb_s987_physicalDarkEnergy ω H0 / cmb_s991_physicalMatterDensity ω H0 =
        cmb_s1007_darkToMatterRatio ω) ∧
    (∀ q0 : ℝ, 1 + q0 ≠ 0 →
      cmb_s1007_darkToMatterRatio (cmb_s995_omegaLambdaFromDeceleration q0) =
        (1 - 2 * q0) / (2 * (1 + q0))) ∧
    (∀ ω ∈ dark_energy_density.interval,
      cmb_s1007_darkToMatterRatio ω ∈ Set.Icc (3387 / 1613 : ℝ) (173 / 77)) ∧
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) := by
  refine ⟨?_, ?_, ?_, ?_, darkEnergyTest_consistent⟩
  · intro ω hω h1ω
    unfold cmb_s1007_darkToMatterRatio cmb_w5_matterToDarkEnergyRatio
    field_simp [hω, h1ω]
  · intro ω H0 h1ω hH0
    unfold cmb_s987_physicalDarkEnergy cmb_s991_physicalMatterDensity
      flatLCDMMatterDensity cmb_w5_reducedHubble cmb_s1007_darkToMatterRatio
    field_simp [h1ω, hH0]
  · intro q0 hq0
    unfold cmb_s1007_darkToMatterRatio cmb_s995_omegaLambdaFromDeceleration
    have hsub : 1 - (1 - 2 * q0) / 3 = 2 * (1 + q0) / 3 := by ring
    rw [hsub]
    field_simp [hq0]
  · intro ω hω
    rw [Measurement.interval, Set.mem_Icc] at hω
    simp only [dark_energy_density] at hω
    unfold cmb_s1007_darkToMatterRatio
    have hpos : (0 : ℝ) < 1 - ω := by linarith [hω.2]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hω.1]
    · rw [div_le_iff₀ hpos]; linarith [hω.2]

/-- **Derived FLRW temperature-to-scale-factor composition `a(z(T₀, T_z)) = T₀ / T_z` and reduced Hubble shift-and-sum enclosure lock.**
    Proves that composing `cmb_s995_scaleFactorFromRedshift` with `cmb_s1003_redshiftFromTemperatures`
    yields `cmb_s1007_scaleFactorFromTemperatures T0 Tz`, that composing with `cmbRedshiftTemperature`
    recovers `cmb_s995_scaleFactorFromRedshift z`, and across `hubble_planck.interval` and
    `hubble_shoes.interval` brackets both the reduced Hubble shift `h_s - h_p ∈ [0.0410, 0.0726]`
    and the reduced Hubble sum `h_s + h_p ∈ [1.3882, 1.4198]`, with `CMBTemperatureTest`,
    `HubblePlanckTest`, and `HubbleShoesTest` consistent. -/
theorem cmb_s1007_temperature_scale_factor_composition_and_reduced_hubble_shift_matches_derived :
    (∀ T0 Tz : ℝ, T0 ≠ 0 → Tz ≠ 0 →
      cmb_s995_scaleFactorFromRedshift (cmb_s1003_redshiftFromTemperatures T0 Tz) =
        cmb_s1007_scaleFactorFromTemperatures T0 Tz) ∧
    (∀ T0 z : ℝ, T0 ≠ 0 → 1 + z ≠ 0 →
      cmb_s1007_scaleFactorFromTemperatures T0 (cmbRedshiftTemperature T0 z) =
        cmb_s995_scaleFactorFromRedshift z) ∧
    (∀ H_p ∈ hubble_planck.interval, ∀ H_s ∈ hubble_shoes.interval,
      cmb_w5_reducedHubble H_s - cmb_w5_reducedHubble H_p ∈
        Set.Icc (410 / 10000 : ℝ) (726 / 10000) ∧
      cmb_w5_reducedHubble H_s + cmb_w5_reducedHubble H_p ∈
        Set.Icc (13882 / 10000 : ℝ) (14198 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := CMBTemperatureTest) ∧
    TestablePrediction.isConsistent (alpha := HubblePlanckTest) ∧
    TestablePrediction.isConsistent (alpha := HubbleShoesTest) := by
  refine ⟨?_, ?_, ?_,
    cmbTemperatureTest_consistent, hubblePlanckTest_consistent, hubbleShoesTest_consistent⟩
  · intro T0 Tz hT0 hTz
    unfold cmb_s995_scaleFactorFromRedshift cmb_s1003_redshiftFromTemperatures
      cmb_s1007_scaleFactorFromTemperatures
    have hsum : 1 + (Tz / T0 - 1) = Tz / T0 := by ring
    rw [hsum, one_div_div]
  · intro T0 z hT0 hz
    unfold cmb_s1007_scaleFactorFromTemperatures cmbRedshiftTemperature
      cmb_s995_scaleFactorFromRedshift
    field_simp [hT0, hz]
  · intro H_p hp H_s hs
    rw [Measurement.interval, Set.mem_Icc] at hp hs
    simp only [hubble_planck] at hp
    simp only [hubble_shoes] at hs
    unfold cmb_w5_reducedHubble
    refine ⟨⟨by linarith [hs.1, hp.2], by linarith [hs.2, hp.1]⟩,
            ⟨by linarith [hs.1, hp.1], by linarith [hs.2, hp.2]⟩⟩

/-- **Derived flat-ΛCDM dark-to-matter ratio density recovery and matter-minus-deceleration enclosure lock.**
    Proves that `1 / (1 + r_Lm(ω)) = Ω_m(ω)` and `r_Lm(ω) / (1 + r_Lm(ω)) = ω` for `1 - ω ≠ 0`,
    establishes `Ω_m(ω) - q₀(ω) = (1 + ω) / 2`, and brackets `Ω_m(ω) - q₀(ω) ∈ [8387 / 10000, 8460 / 10000]`
    across `dark_energy_density.interval`, with `DarkEnergyTest` consistent. -/
theorem cmb_s1011_dark_matter_sum_matches_derived :
    (∀ ω : ℝ, 1 - ω ≠ 0 →
      1 / (1 + cmb_s1007_darkToMatterRatio ω) = flatLCDMMatterDensity ω ∧
      cmb_s1007_darkToMatterRatio ω / (1 + cmb_s1007_darkToMatterRatio ω) = ω) ∧
    (∀ ω : ℝ, flatLCDMMatterDensity ω - flatLCDMDeceleration ω = (1 + ω) / 2) ∧
    (∀ ω ∈ dark_energy_density.interval,
      flatLCDMMatterDensity ω - flatLCDMDeceleration ω ∈
        Set.Icc (8387 / 10000 : ℝ) (8460 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := DarkEnergyTest) := by
  refine ⟨?_, fun ω => by unfold flatLCDMMatterDensity flatLCDMDeceleration; ring,
    ?_, darkEnergyTest_consistent⟩
  · intro ω h1ω
    unfold cmb_s1007_darkToMatterRatio flatLCDMMatterDensity
    have hsum : 1 + ω / (1 - ω) = 1 / (1 - ω) := by
      field_simp [h1ω]
      ring
    rw [hsum, one_div_one_div]
    refine ⟨rfl, ?_⟩
    field_simp [h1ω]
  · intro ω hω
    rw [Measurement.interval, Set.mem_Icc] at hω
    simp only [dark_energy_density] at hω
    unfold flatLCDMMatterDensity flatLCDMDeceleration
    rw [Set.mem_Icc]
    constructor <;> linarith [hω.1, hω.2]

/-- **Derived FLRW temperature-scale-factor redshift commutation, scale-factor reciprocity, and equality-to-recombination ΔT lock.**
    Proves that `cmb_s999_redshiftFromScaleFactor (cmb_s1007_scaleFactorFromTemperatures T0 Tz) = cmb_s1003_redshiftFromTemperatures T0 Tz`
    and `cmb_s1007_scaleFactorFromTemperatures T0 Tz * cmb_s1007_scaleFactorFromTemperatures Tz T0 = 1`
    for nonzero `T0, Tz`, and across `cmb_temperature.interval` brackets the matter-radiation equality
    (`z = 3402`) minus recombination (`z = 1089`) temperature drop `T(3402) - T(1089) = 2313 T₀`
    in `[63026937 / 10000, 63054693 / 10000]` K, with `CMBTemperatureTest` and `HubblePlanckTest`
    consistent. -/
theorem cmb_s1011_temp_scale_id_matches_derived :
    (∀ T0 Tz : ℝ, T0 ≠ 0 → Tz ≠ 0 →
      cmb_s999_redshiftFromScaleFactor (cmb_s1007_scaleFactorFromTemperatures T0 Tz) =
        cmb_s1003_redshiftFromTemperatures T0 Tz ∧
      cmb_s1007_scaleFactorFromTemperatures T0 Tz *
        cmb_s1007_scaleFactorFromTemperatures Tz T0 = 1) ∧
    (∀ T0 ∈ cmb_temperature.interval,
      cmbRedshiftTemperature T0 3402 - cmbRedshiftTemperature T0 1089 ∈
        Set.Icc (63026937 / 10000 : ℝ) (63054693 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := CMBTemperatureTest) ∧
    TestablePrediction.isConsistent (alpha := HubblePlanckTest) := by
  refine ⟨?_, ?_, cmbTemperatureTest_consistent, hubblePlanckTest_consistent⟩
  · intro T0 Tz hT0 hTz
    unfold cmb_s999_redshiftFromScaleFactor cmb_s1007_scaleFactorFromTemperatures
      cmb_s1003_redshiftFromTemperatures
    rw [one_div_div]
    refine ⟨rfl, ?_⟩
    field_simp [hT0, hTz]
  · intro T0 hT0
    rw [Measurement.interval, Set.mem_Icc] at hT0
    simp only [cmb_temperature] at hT0
    unfold cmbRedshiftTemperature
    rw [Set.mem_Icc]
    constructor <;> linarith [hT0.1, hT0.2]

#check cmb_s1007_darkToMatterRatio
#check cmb_s1007_scaleFactorFromTemperatures
#check cmb_s1007_dark_to_matter_ratio_reciprocity_and_physical_density_quotient_matches_derived
#check cmb_s1007_temperature_scale_factor_composition_and_reduced_hubble_shift_matches_derived
#check cmb_s1011_dark_matter_sum_matches_derived
#check cmb_s1011_temp_scale_id_matches_derived

assert_pure_kernel cmb_flat_lcdm_deceleration_matches_derived
assert_pure_kernel cmb_recombination_and_hubble_tension_matches_derived
assert_pure_kernel cmb_w5_matter_dark_energy_ratio_matches_derived
assert_pure_kernel cmb_w5_reduced_hubble_intervals_matches_derived
assert_pure_kernel cmb_s987_acceleration_transition_matches_derived
assert_pure_kernel cmb_s987_physical_dark_energy_and_equality_temp_matches_derived
assert_pure_kernel cmb_s991_physical_matter_density_and_flatness_sum_matches_derived
assert_pure_kernel cmb_s991_hubble_critical_density_ratio_and_reionization_temp_matches_derived
assert_pure_kernel cmb_s995_deceleration_inversion_and_ratio_parametrization_matches_derived
assert_pure_kernel cmb_s995_scale_factor_temperature_invariance_and_hubble_fractional_shift_matches_derived
assert_pure_kernel cmb_s999_matter_ratio_inversion_and_density_excess_matches_derived
assert_pure_kernel cmb_s999_scale_factor_redshift_roundtrip_and_hubble_ratio_matches_derived
assert_pure_kernel cmb_s1003_deceleration_matter_ratio_involution_and_omega_m_recovery_matches_derived
assert_pure_kernel cmb_s1003_temperature_redshift_inversion_and_hubble_inverse_ratio_matches_derived
assert_pure_kernel cmb_s1007_dark_to_matter_ratio_reciprocity_and_physical_density_quotient_matches_derived
assert_pure_kernel cmb_s1007_temperature_scale_factor_composition_and_reduced_hubble_shift_matches_derived
assert_pure_kernel cmb_s1011_dark_matter_sum_matches_derived
assert_pure_kernel cmb_s1011_temp_scale_id_matches_derived

end PhysProof


