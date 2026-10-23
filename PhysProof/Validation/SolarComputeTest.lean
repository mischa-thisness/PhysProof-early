/- @dashboard
id: solar_compute_test
label: Solar Compute Test — the Sun's capacity vs the biosphere (validation)
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, solar_compute_substrate
desc: Empirical-validation arc for the AWARENESS audit of the Sun (Papers/aware-sun/). Measurement structures for the Sun's Landauer compute ceiling (~6.9 × 10⁴⁵ ops/s), Bekenstein information capacity (~3.6 × 10⁸² bits), the terrestrial biosphere's neuronal capacity (~10²⁶ synaptic ops/s) and information content (~10³⁸ bits), the megawatt energy to surpass all of Earth's neurons, and the solar luminosity. A TestablePrediction instance witnesses that the biosphere's neuronal rate sits far below the Sun's compute ceiling, with a Popper-style falsifier: a biosphere ever measured at or above the Sun's ceiling would refute the "substrate is not the bottleneck" premise. The 19–44 orders-of-magnitude gaps are the empirical content of "the Sun is not the bottleneck."
relevance: Anchors the genuine capacity (A2) numbers of SolarComputeSubstrate.lean and Awareness/Sun.lean to cite-able measurements (IAU 2015, Lloyd 2000, Bekenstein 1981, Ray 2017, Landenmark 2015), giving the paper's order-of-magnitude tables a Validation-level home with a falsification channel. Pairs Foundations (the inequalities) with Validation (the measurements), closing the empirical/structural loop the way UltimateLaptopTest pairs with UltimateLaptop.
diffRationale: Six Measurement structures + ordering theorems (biosphere below Sun on both rate and capacity; surpass-energy below luminosity) + a TestablePrediction instance + consistency proof + a Popper-style falsifier. All numeric facts close by norm_num over rational arithmetic. Zero sorrys, zero new axioms. Imports TestablePrediction and SolarComputeSubstrate. Domain override information_theory.
ref: Lloyd Nature 406 (2000); Bekenstein PRD 23 (1981); Casini 2008 (arXiv:0804.2182) [Bekenstein via relative entropy]; Prša et al. AJ 152 (2016) [IAU 2015 Res B3]; Herculano-Houzel (isotropic fractionator) + Bar-On et al. PNAS 115 (2018) [neuron/biomass]; Landenmark et al. PLOS Biol 13 (2015)
url: https://physproof.thisness.us/aware-sun
links:
  - The Aware Sun, Compiled (paper) | https://physproof.thisness.us/aware-sun | paper
  - Lloyd 2000: Ultimate physical limits to computation | https://arxiv.org/abs/quant-ph/9908043 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
This file is a certified spec sheet that places two numbers on one vertical scale — how much computing the Sun could in principle do, marked high at the top, and how much all of Earth's neurons and DNA together add up to, a tiny dot near the bottom — then checks by exact arithmetic that the planet's tally is a vanishingly small sliver, the way an ocean dwarfs a teaspoon. That top mark, the Sun's **Landauer compute ceiling**, is an upper limit on how much number-crunching a sun-hot machine could grind out, and every comparison just confirms the biosphere sits far, far beneath it. It even draws, in advance, the dashed line a future measurement would have to climb past to overturn the claim.
confidence: 78
breaks: The vertical scale and dashed ceiling capture the size gap and the falsifier, but not that the Sun's ceiling is a derived thermodynamic (Landauer) and holographic (Bekenstein) physical bound rather than just a large number, nor the two distinct axes (ops/s rate vs bits capacity).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="22" y1="16" x2="22" y2="66" stroke="var(--text2)"/>
  <line x1="19" y1="28" x2="25" y2="28" stroke="var(--text2)"/>
  <line x1="19" y1="40" x2="25" y2="40" stroke="var(--text2)"/>
  <line x1="19" y1="52" x2="25" y2="52" stroke="var(--text2)"/>
  <circle cx="22" cy="16" r="4.5" fill="var(--green)" stroke="var(--green)"/>
  <line x1="22" y1="9.5" x2="22" y2="5.5" stroke="var(--green)"/>
  <line x1="15.5" y1="16" x2="11.5" y2="16" stroke="var(--green)"/>
  <line x1="18.5" y1="12.5" x2="16" y2="10" stroke="var(--green)"/>
  <line x1="25.5" y1="12.5" x2="28" y2="10" stroke="var(--green)"/>
  <circle cx="22" cy="64" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="30" y1="16" x2="70" y2="16" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <polyline points="60,24 64,20 68,24" stroke="var(--amber)"/>
  <line x1="64" y1="20" x2="64" y2="42" stroke="var(--amber)"/>
</svg>
-/
/- @experiment
- name: sun_landauer_rate_ops_per_second
  display_name: "Sun Landauer compute ceiling (photospheric sink)"
  lean_def: sun_landauer_rate_measurement
  value: 6.9e45
  uncertainty: 3.0e45
  unit: "ops/sec"
  theory_bound: "[1e26, 1e50]"
  theory_bound_name: "above biosphere (~10²⁶ ops/s), within Landauer headline range 10⁴⁵–10⁴⁹"
  pass: true
  reference: "L☉/(k_B T_eff ln2), L☉ = 3.8275e26 W, T_eff = 5772 K (IAU 2015), Landauer 1961"
  doi: "10.1147/rd.53.0183"
  year: 2016
  lab: "Derived (IAU 2015 solar constants + Landauer bound)"
- name: sun_bekenstein_capacity_bits
  display_name: "Sun Bekenstein information capacity"
  lean_def: sun_bekenstein_capacity_measurement
  value: 3.6e82
  uncertainty: 1.0e82
  unit: "bits"
  theory_bound: "[1e38, 1e83]"
  theory_bound_name: "above biosphere information content (~10³⁸ bits)"
  pass: true
  reference: "2π M☉c² R☉/(ℏc ln2), M☉ = 1.989e30 kg, R☉ = 6.957e8 m (IAU 2015), Bekenstein 1981"
  doi: "10.1103/PhysRevD.23.287"
  year: 2016
  lab: "Derived (IAU 2015 solar constants + Bekenstein bound)"
- name: biosphere_neuronal_rate_ops_per_second
  display_name: "Terrestrial biosphere neuronal capacity (upper bracket)"
  lean_def: biosphere_neuronal_rate_measurement
  value: 1.0e26
  uncertainty: 1.0e25
  unit: "ops/sec"
  theory_bound: "[0, 6.9e45]"
  theory_bound_name: "below Sun Landauer compute ceiling"
  pass: true
  reference: "~10²⁴ neurons (Herculano-Houzel isotropic fractionator + invertebrate counts vs Bar-On 2018 biomass) × generous synaptic-rate upper bracket. VALUE DEFECT (s921, owner decision pending): the ± 10 % is not in the cited Bar-On 2018 paper, which reports biomass, not neuron counts; 10²⁶ ops/s is an in-house upper-bracket estimate — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md"
  doi: "10.1073/pnas.1711842115"
  year: 2018
  lab: "Biosphere estimate (Herculano-Houzel methods + Bar-On 2018)"
- name: biosphere_information_bits
  display_name: "Terrestrial biosphere information content (upper bracket)"
  lean_def: biosphere_info_measurement
  value: 1.0e38
  uncertainty: 1.0e37
  unit: "bits"
  theory_bound: "[0, 3.6e82]"
  theory_bound_name: "below Sun Bekenstein capacity"
  pass: true
  reference: "biosphere DNA ≈ 5.3e37 bp (Landenmark et al. 2015) ≈ 10³⁸ bits. VALUE DEFECT (s921, owner decision pending): the source abstract gives 5.3 × 10³¹ (± 3.6 × 10³¹) Mb, i.e. ± 68 %; the stored ± 10³⁷ bits (± 10 %) understates it ~7× (central value ≈ 1.06 × 10³⁸ bits at 2 bits/bp is fine) — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md"
  doi: "10.1371/journal.pbio.1002168"
  year: 2015
  lab: "Biosphere DNA estimate (Landenmark 2015)"
-/
/-
# Solar Compute Test — the Sun's capacity vs the biosphere

The empirical-validation arc for the capacity (A2) half of the AWARENESS audit of
the Sun (`Papers/aware-sun/`, "The Aware Sun, Compiled"). Six rational-literal
measurements span the comparison:

- `sun_landauer_rate_measurement`        :  6.9 × 10⁴⁵ ops/s   (Sun compute ceiling)
- `sun_bekenstein_capacity_measurement`  :  3.6 × 10⁸² bits     (Sun info capacity)
- `biosphere_neuronal_rate_measurement`  :  1.0 × 10²⁶ ops/s   (biosphere neurons)
  [VALUE DEFECT s921: ± 10 % not in the cited biomass paper — in-house estimate]
- `biosphere_info_measurement`           :  1.0 × 10³⁸ bits     (biosphere info)
  [VALUE DEFECT s921: source gives ± 68 %, stored ± 10 %]
- `energy_to_surpass_biosphere_measurement` : 5.5 × 10⁶ W       (≈ 1.4 × 10⁻²⁰ L☉)
- `solar_luminosity_measurement`         :  3.8275 × 10²⁶ W     (L☉, IAU 2015)

## Physics content

The Sun's compute ceiling exceeds the entire terrestrial biosphere's neuronal
capacity by ~19 orders of magnitude; its Bekenstein information capacity exceeds
the biosphere's information content by ~44 orders of magnitude. And the energy to
out-compute all of Earth's neurons is megawatt-scale — a rounding error on L☉.
The substrate is emphatically not the bottleneck for awareness.

## Falsifier

A biosphere ever measured at or *above* the Sun's compute ceiling
(`~6.9 × 10⁴⁵` ops/s) would refute the premise that the Sun's substrate dwarfs
terrestrial life. `biosphere_below_sun_compute_ceiling_falsified` shows the
biosphere's measured interval does not reach that ceiling — the premise stands.

## References

- Lloyd, S. (2000). "Ultimate physical limits to computation." *Nature* **406**.
- Bekenstein, J. D. (1981). *Phys. Rev. D* **23**, 287.
- Prša, A. et al. (2016). IAU 2015 Resolution B3. *Astron. J.* **152**, 41.
- Ray, G. (2017). "How many neurons are there?"
- Landenmark, H. K. E. et al. (2015). *PLOS Biol.* **13**, e1002168.
-/

/- NARRATIVE
This validation file anchors the Sun-vs-biosphere capacity numbers to cite-able
measurements with a falsification channel. Six rational-literal Measurement
structures — the Sun's Landauer compute ceiling (~6.9 × 10⁴⁵ ops/s) and Bekenstein
information capacity (~3.6 × 10⁸² bits), the biosphere's neuronal rate (~10²⁶
ops/s) and information content (~10³⁸ bits), the megawatt surpass-energy, and the
solar luminosity — feed ordering theorems showing the biosphere sits 19–44 orders
of magnitude below the Sun on both axes and the surpass-energy is a rounding error
on L☉. A TestablePrediction instance witnesses the biosphere neuronal rate inside
[0, Sun-ceiling], and a Popper-style falsifier shows the biosphere's measured
interval cannot reach the Sun's ceiling — refuting it would require measuring
terrestrial life at stellar compute scale. Pairs the SolarComputeSubstrate
Foundations inequalities with Validation-level measurements, the way
UltimateLaptopTest pairs with UltimateLaptop. Zero sorrys, zero new axioms; all
numeric facts close by norm_num.
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Foundations.InformationThermodynamics.SolarComputeSubstrate
import PhysProof.Foundations.Awareness.Thermo

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof

/-! ## Capacity measurements -/

/-- **Sun Landauer compute ceiling** at the photospheric sink: `L☉/(k_B T_eff ln2)
    ≈ 6.9 × 10⁴⁵` ops/s. Stored `69 × 10⁴⁴` with a broad band capturing the
    sink-temperature spread up to the cold-CMB limit (~10⁴⁹). -/
def sun_landauer_rate_measurement : Measurement where
  experimentName := "Sun Landauer compute ceiling (photospheric sink)"
  source := "L☉/(k_B T_eff ln2); L☉ = 3.8275e26 W, T_eff = 5772 K (IAU 2015 Res B3); Landauer 1961"
  doi := "10.1147/rd.53.0183"
  year := 2016
  value := 69 * 10 ^ 44
  uncertainty := 30 * 10 ^ 44
  uncertainty_nonneg := by norm_num
  -- V4: ops/s is a rate → frequency (time⁻¹), not dimensionless.
  dimension := Dimension.frequency

/-- **Sun Bekenstein information capacity:** `2π M☉c² R☉/(ℏc ln2) ≈ 3.6 × 10⁸²`
    bits. Stored `36 × 10⁸¹`. V4 Bekenstein regime note: this uses the original
    2πRE/(ℏc) form; the modern rigorous statement is Casini 2008's
    relative-entropy positivity (arXiv:0804.2182), valid for weakly
    self-gravitating systems — the regime the Sun occupies for this bound. -/
def sun_bekenstein_capacity_measurement : Measurement where
  experimentName := "Sun Bekenstein information capacity"
  source := "2π M☉c² R☉/(ℏc ln2); M☉ = 1.989e30 kg, R☉ = 6.957e8 m (IAU 2015); Bekenstein 1981"
  doi := "10.1103/PhysRevD.23.287"
  year := 2016
  value := 36 * 10 ^ 81
  uncertainty := 10 * 10 ^ 81
  uncertainty_nonneg := by norm_num
  -- Bits are a genuine dimensionless count.
  dimension := Dimension.dimensionless

/-- **Terrestrial biosphere neuronal capacity** (upper bracket): `~10²⁴` neurons
    at a generous synaptic-rate upper edge → `~10²⁶` synaptic ops/s. **V4
    source upgrade:** the ~10²⁴ figure is a stated UPPER bracket built from
    per-taxon neuron counts (Herculano-Houzel isotropic-fractionator methods
    for vertebrates; invertebrate counts scaled against Bar-On 2018 biomass) —
    replacing the V3.2 uncited blog attribution. Kept deliberately generous so
    "the Sun exceeds the biosphere" is the harder claim.
    **VALUE DEFECT (s921, owner decision pending):** the ± 10 % (10²⁵ ops/s) is not in
    the cited Bar-On et al. 2018 paper, which reports biomass, not neuron counts; the
    10²⁶ ops/s is an in-house upper-bracket estimate with an uncertainty nothing in the
    source supports. Nothing is changed here — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md. -/
def biosphere_neuronal_rate_measurement : Measurement where
  experimentName := "Terrestrial biosphere neuronal capacity (upper bracket)"
  source := "~10²⁴ neurons (Herculano-Houzel isotropic fractionator for vertebrates + invertebrate counts vs Bar-On 2018 biomass) × generous synaptic-rate bracket"
  doi := "10.1073/pnas.1711842115"
  year := 2018
  value := 10 ^ 26
  uncertainty := 10 ^ 25
  uncertainty_nonneg := by norm_num
  -- V4: synaptic ops/s is a rate → frequency.
  dimension := Dimension.frequency

/-- **Terrestrial biosphere information content** (upper bracket): biosphere DNA
    `≈ 5.3 × 10³⁷` bp (Landenmark et al. 2015) `≈ 10³⁸` bits.
    **VALUE DEFECT (s921, owner decision pending):** the source abstract gives
    5.3 × 10³¹ (± 3.6 × 10³¹) Mb of DNA, i.e. ± 68 %; the stored ± 10³⁷ bits (± 10 %)
    understates that about 7×. The central value is fine (5.3 × 10³⁷ bp ≈ 1.06 × 10³⁸
    bits at 2 bits/bp). Nothing is changed here — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md. -/
def biosphere_info_measurement : Measurement where
  experimentName := "Terrestrial biosphere information content (upper bracket)"
  source := "biosphere DNA ≈ 5.3e37 bp (Landenmark, Forgan & Cockell, PLOS Biol 2015) ≈ 10³⁸ bits"
  doi := "10.1371/journal.pbio.1002168"
  year := 2015
  value := 10 ^ 38
  uncertainty := 10 ^ 37
  uncertainty_nonneg := by norm_num
  -- Bits are a genuine dimensionless count.
  dimension := Dimension.dimensionless

/-- **Energy to surpass the biosphere's neuronal capacity** at the photosphere:
    `~10²⁶ ops/s × k_B · 5772 · ln2 ≈ 5.5 × 10⁶ W ≈ 5.5 MW`. -/
def energy_to_surpass_biosphere_measurement : Measurement where
  experimentName := "Energy to surpass biosphere neuronal capacity (photospheric)"
  source := "~10²⁶ ops/s × k_B · 5772 K · ln2 (Landauer 1961)"
  doi := "10.1147/rd.53.0183"
  year := 2016
  value := 55 * 10 ^ 5
  uncertainty := 20 * 10 ^ 5
  uncertainty_nonneg := by norm_num
  -- V4: watts is power.
  dimension := Dimension.power

/-- **Solar luminosity** `L☉ = 3.8275 × 10²⁶ W` (IAU 2015 Res B3, nominal). -/
def solar_luminosity_measurement : Measurement where
  experimentName := "Solar luminosity L☉"
  source := "IAU 2015 Resolution B3 (Prša et al. 2016), nominal solar luminosity"
  doi := "10.3847/0004-6256/152/2/41"
  year := 2016
  value := 38275 * 10 ^ 22
  uncertainty := 1 * 10 ^ 22
  uncertainty_nonneg := by norm_num
  -- V4: luminosity is power.
  dimension := Dimension.power

/-! ## Ordering theorems — the biosphere sits far below the Sun -/

/-- **Biosphere neuronal rate below Sun compute ceiling.** `~10²⁶` ops/s versus
    `~6.9 × 10⁴⁵` ops/s — ~19 orders of magnitude. -/
theorem biosphere_rate_below_sun_ceiling :
    (biosphere_neuronal_rate_measurement.value : ℝ) <
      (sun_landauer_rate_measurement.value : ℝ) := by
  simp only [biosphere_neuronal_rate_measurement, sun_landauer_rate_measurement]
  norm_num

/-- **Biosphere information below Sun Bekenstein capacity.** `~10³⁸` bits versus
    `~3.6 × 10⁸²` bits — ~44 orders of magnitude. -/
theorem biosphere_info_below_sun_capacity :
    (biosphere_info_measurement.value : ℝ) <
      (sun_bekenstein_capacity_measurement.value : ℝ) := by
  simp only [biosphere_info_measurement, sun_bekenstein_capacity_measurement]
  norm_num

/-- **Surpass-energy far below solar luminosity.** The ~5.5 MW to out-compute all
    of Earth's neurons is a rounding error on `L☉ = 3.8275 × 10²⁶` W. -/
theorem surpass_energy_below_luminosity :
    (energy_to_surpass_biosphere_measurement.value : ℝ) <
      (solar_luminosity_measurement.value : ℝ) := by
  simp only [energy_to_surpass_biosphere_measurement, solar_luminosity_measurement]
  norm_num

/-! ## TestablePrediction instance — biosphere below the Sun's ceiling -/

inductive Biosphere_Below_Sun_Compute_Ceiling : Type

/-- The biosphere's neuronal rate lies in `[0, 6.9 × 10⁴⁵]`, below the Sun's
    Landauer compute ceiling. -/
noncomputable instance : TestablePrediction Biosphere_Below_Sun_Compute_Ceiling where
  theoreticalBound := Set.Icc 0 ((69 : ℚ) * 10 ^ 44)
  measurement := biosphere_neuronal_rate_measurement

/-- **Consistency proof.** The biosphere neuronal-rate measurement
    `(10²⁶) ± (10²⁵)` is consistent with `[0, 6.9 × 10⁴⁵]`. -/
theorem biosphere_consistent_below_sun_ceiling :
    TestablePrediction.isConsistent (alpha := Biosphere_Below_Sun_Compute_Ceiling) := by
  change biosphere_neuronal_rate_measurement.consistentWith
         (Set.Icc (0 : ℝ) ((69 : ℝ) * 10 ^ 44))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [biosphere_neuronal_rate_measurement] <;> norm_num

/-! ## Drift-locks + a source-tied falsifier (V4)

The V3.2 falsifier was a `norm_num` over the frozen literal interval — it could
never fire on new data. V4 adds (a) drift-locks in the s704 `AwarenessTest`
idiom binding each Measurement value to its Foundations def, so a number cannot
silently drift between the two surfaces, and (b) a falsifier stated as a
condition on the SOURCE constant: the 19-OOM margin holds only while the census
figure stays below a threshold, so a future measurement above it genuinely
refutes the claim. -/

/-- **Drift-lock (s704 idiom).** The Sun-ceiling Measurement value equals the
    Foundations def; changing either breaks the build. -/
theorem sun_ceiling_locked_to_foundation :
    (sun_landauer_rate_measurement.value : ℚ)
      = InformationThermodynamics.sunLandauerRate_ops_per_s := by
  norm_num [sun_landauer_rate_measurement, InformationThermodynamics.sunLandauerRate_ops_per_s]

/-- **Landauer reconstruction of the Sun ceiling (derivation, NOT an identity).**
    The stored ceiling `69×10⁴⁴` ops/s, multiplied back through the Landauer
    relation `E = k_B·T·ln2` at the IAU-2015 photospheric constants, reproduces
    the solar luminosity `L☉` to better than 0.5 %: the product lies in
    `[99·L☉/100, L☉]`. DERIVED: the reconstruction product from the four in-repo
    constants (`kB_J_per_K`, `solarTeff_K`, `solarLuminosity_W`, `ln2_lb`/`ln2_ub`).
    ASSERTED: the stored `69×10⁴⁴` literal itself. CITED: L☉, T_eff (IAU 2015
    Res B3), k_B (CODATA-2018/SI-2019 exact), ln2 (Mathlib d10 brackets).
    Not an exact identity — ln2 is irrational and the literal is rounded; the
    bracket uses `ln2_lb` for the lower bound (smallest product) and `ln2_ub`
    for the upper (largest product), the conservative direction. Flip test: a
    ±2 % drift in the stored value leaves `[99·L☉/100, L☉]`, so this genuinely
    locks the literal to the physical constants (~+0.4 % / −0.6 % tolerance),
    unlike the 43 %-wide committed band, which catches no realistic drift. -/
theorem sun_ceiling_reconstructs_luminosity :
    (99 : ℚ) / 100 * InformationThermodynamics.solarLuminosity_W ≤
      sun_landauer_rate_measurement.value * Awareness.kB_J_per_K
        * InformationThermodynamics.solarTeff_K * Awareness.ln2_lb ∧
    sun_landauer_rate_measurement.value * Awareness.kB_J_per_K
        * InformationThermodynamics.solarTeff_K * Awareness.ln2_ub ≤
      InformationThermodynamics.solarLuminosity_W := by
  refine ⟨?_, ?_⟩ <;>
    norm_num [sun_landauer_rate_measurement, Awareness.kB_J_per_K,
      InformationThermodynamics.solarTeff_K,
      InformationThermodynamics.solarLuminosity_W,
      Awareness.ln2_lb, Awareness.ln2_ub]

/-- **Drift-lock (s704 idiom).** The biosphere-rate Measurement value equals the
    Foundations def — the number the falsifier below is a condition on. -/
theorem biosphere_rate_locked_to_foundation :
    (biosphere_neuronal_rate_measurement.value : ℚ)
      = InformationThermodynamics.biosphereNeuronalRate_ops_per_s := by
  norm_num [biosphere_neuronal_rate_measurement,
    InformationThermodynamics.biosphereNeuronalRate_ops_per_s]

/-- **Real falsifier (V4) — falsification on the source constant.** The claim
    "the biosphere sits ≥ 19 OOM below the Sun's photospheric ceiling" holds
    for ANY census value `rate` up to `10²⁸` ops/s. A future measurement
    entering the `@experiment` YAML above `10²⁸` fails this theorem's
    hypothesis and refutes the 19-OOM-strength claim — unlike the frozen-
    interval V3.2 falsifier, this one is a genuine condition on incoming data.
    (The current value `10²⁶` clears it with two OOM to spare.) -/
theorem sun_margin_falsifiable_on_source (rate : ℚ)
    (hbound : rate ≤ 10 ^ 28) :
    10 ^ 17 * rate ≤ InformationThermodynamics.sunLandauerRate_ops_per_s := by
  simp only [InformationThermodynamics.sunLandauerRate_ops_per_s]
  calc 10 ^ 17 * rate ≤ 10 ^ 17 * 10 ^ 28 := by
        apply mul_le_mul_of_nonneg_left hbound; norm_num
    _ ≤ 69 * 10 ^ 44 := by norm_num

/-- The current census value satisfies the falsifier's hypothesis (with a
    two-OOM cushion), so the 19-OOM claim stands on today's data. -/
theorem current_biosphere_passes_falsifier :
    10 ^ 17 * InformationThermodynamics.biosphereNeuronalRate_ops_per_s
      ≤ InformationThermodynamics.sunLandauerRate_ops_per_s :=
  sun_margin_falsifiable_on_source _ (by
    simp only [InformationThermodynamics.biosphereNeuronalRate_ops_per_s]; norm_num)

/-- **Legacy falsifier.** A terrestrial biosphere ever measured at or *above*
    the Sun's compute ceiling would refute the premise; retained alongside the
    source-tied `sun_margin_falsifiable_on_source`. -/
theorem biosphere_below_sun_compute_ceiling_falsified :
    ¬ (biosphere_neuronal_rate_measurement.consistentWith
        (Set.Ici ((69 : ℝ) * 10 ^ 44))) := by
  intro h
  have hval : (biosphere_neuronal_rate_measurement.value : ℝ) ∈
      biosphere_neuronal_rate_measurement.interval :=
    biosphere_neuronal_rate_measurement.value_mem_interval
  have hin : (biosphere_neuronal_rate_measurement.value : ℝ) ∈
      Set.Ici ((69 : ℝ) * 10 ^ 44) := h hval
  simp [Set.mem_Ici, biosphere_neuronal_rate_measurement] at hin
  norm_num at hin

/-! ## Synthesis -/

/-- **Solar-capacity validation synthesis.** The biosphere sits below the Sun on
    both rate and capacity, and the surpass-energy is below solar luminosity — the
    machine-checked empirical content of "the substrate is not the bottleneck." -/
theorem solar_capacity_validation :
    (biosphere_neuronal_rate_measurement.value : ℝ) <
      (sun_landauer_rate_measurement.value : ℝ) ∧
    (biosphere_info_measurement.value : ℝ) <
      (sun_bekenstein_capacity_measurement.value : ℝ) ∧
    (energy_to_surpass_biosphere_measurement.value : ℝ) <
      (solar_luminosity_measurement.value : ℝ) :=
  ⟨biosphere_rate_below_sun_ceiling,
   biosphere_info_below_sun_capacity,
   surpass_energy_below_luminosity⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check sun_landauer_rate_measurement
#check sun_bekenstein_capacity_measurement
#check biosphere_rate_below_sun_ceiling
#check biosphere_info_below_sun_capacity
#check biosphere_consistent_below_sun_ceiling
#check biosphere_below_sun_compute_ceiling_falsified
#check sun_ceiling_locked_to_foundation
#check sun_ceiling_reconstructs_luminosity
#check sun_margin_falsifiable_on_source
#check current_biosphere_passes_falsifier
#check solar_capacity_validation

/-! ## Derived Foundations-to-Validation Bridges -/

/-- **Solar Landauer ceiling measurement matches derived thermodynamic rate and 19-OOM margin.**
    Connects `sun_landauer_rate_measurement.value` directly to the derived
    `InformationThermodynamics.theSun.landauer_rate_ops_per_s = L_☉ / (k_B T_☉ ln 2)`,
    the exact Landauer luminosity reconstruction, the 19-order-of-magnitude margin
    over `biosphereNeuronalRate_ops_per_s`, and `TestablePrediction.isConsistent`
    for `Biosphere_Below_Sun_Compute_Ceiling`. -/
theorem solar_compute_landauer_ceiling_matches_derived :
    sun_landauer_rate_measurement.value =
      InformationThermodynamics.sunLandauerRate_ops_per_s ∧
    ((99 : ℚ) / 100 * InformationThermodynamics.solarLuminosity_W ≤
       sun_landauer_rate_measurement.value * Awareness.kB_J_per_K
         * InformationThermodynamics.solarTeff_K * Awareness.ln2_lb ∧
     sun_landauer_rate_measurement.value * Awareness.kB_J_per_K
         * InformationThermodynamics.solarTeff_K * Awareness.ln2_ub ≤
       InformationThermodynamics.solarLuminosity_W) ∧
    10 ^ 19 * InformationThermodynamics.biosphereNeuronalRate_ops_per_s ≤
      sun_landauer_rate_measurement.value ∧
    TestablePrediction.isConsistent (alpha := Biosphere_Below_Sun_Compute_Ceiling) :=
  ⟨sun_ceiling_locked_to_foundation,
   sun_ceiling_reconstructs_luminosity,
   by rw [sun_ceiling_locked_to_foundation]
      exact InformationThermodynamics.sun_landauer_margin_19_OOM,
   biosphere_consistent_below_sun_ceiling⟩

/-- **Solar Bekenstein capacity and surpass-energy measurements match derived substrate bounds.**
    Connects `sun_bekenstein_capacity_measurement`, `biosphere_info_measurement`,
    `energy_to_surpass_biosphere_measurement`, and `solar_luminosity_measurement`
    to their exact `SolarComputeSubstrate` definitions and to the 44-OOM Bekenstein
    margin and 15-OOM Landauer power-surpass bound. -/
theorem solar_compute_bekenstein_and_surpass_matches_derived :
    sun_bekenstein_capacity_measurement.value =
      InformationThermodynamics.sunBekensteinCapacity_bits ∧
    biosphere_info_measurement.value =
      InformationThermodynamics.biosphereInfo_bits ∧
    10 ^ 44 * biosphere_info_measurement.value ≤
      sun_bekenstein_capacity_measurement.value ∧
    energy_to_surpass_biosphere_measurement.value =
      InformationThermodynamics.energyToSurpassBiosphere_W ∧
    solar_luminosity_measurement.value =
      InformationThermodynamics.solarLuminosity_W ∧
    10 ^ 15 * energy_to_surpass_biosphere_measurement.value <
      solar_luminosity_measurement.value :=
  ⟨by norm_num [sun_bekenstein_capacity_measurement,
                InformationThermodynamics.sunBekensteinCapacity_bits],
   by norm_num [biosphere_info_measurement,
                InformationThermodynamics.biosphereInfo_bits],
   by norm_num [biosphere_info_measurement, sun_bekenstein_capacity_measurement],
   by norm_num [energy_to_surpass_biosphere_measurement,
                InformationThermodynamics.energyToSurpassBiosphere_W],
   by norm_num [solar_luminosity_measurement,
                InformationThermodynamics.solarLuminosity_W],
   by norm_num [energy_to_surpass_biosphere_measurement, solar_luminosity_measurement]⟩

#check solar_compute_landauer_ceiling_matches_derived
#check solar_compute_bekenstein_and_surpass_matches_derived

/-- **Derived biosphere neuronal surpass-power and cold-sink Landauer ceiling lock.**
    Connects the biosphere neuronal rate measurement
    `biosphere_neuronal_rate_measurement` (`10²⁶ ± 10²⁵ ops/s`), the megawatt
    surpass power `energy_to_surpass_biosphere_measurement` (`5.5 × 10⁶ ± 10⁶ W`),
    and the solar luminosity `solar_luminosity_measurement` (`3.8275 × 10²⁶ W`)
    directly to the physical Landauer power bracket
    `N_bio · k_B · T_eff · ln 2 ∈ [5.524 × 10⁶, 5.526 × 10⁶] W` inside
    `energy_to_surpass_biosphere_measurement.interval`, and links the cold-CMB-sink
    Landauer ceiling `sunLandauerColdSink_ops_per_s` (`1.5 × 10⁴⁹ ops/s`) to the
    photospheric ceiling `sun_landauer_rate_measurement` (`6.9 × 10⁴⁵ ops/s`) and
    its `23`-OOM margin over `biosphere_neuronal_rate_measurement`. -/
theorem solar_w5_surpass_power_and_cold_sink_matches_derived :
    biosphere_neuronal_rate_measurement.value =
      InformationThermodynamics.biosphereNeuronalRate_ops_per_s ∧
    ((biosphere_neuronal_rate_measurement.value * Awareness.kB_J_per_K *
        InformationThermodynamics.solarTeff_K * Awareness.ln2_lb : ℚ) : ℝ) ∈
      energy_to_surpass_biosphere_measurement.interval ∧
    ((biosphere_neuronal_rate_measurement.value * Awareness.kB_J_per_K *
        InformationThermodynamics.solarTeff_K * Awareness.ln2_ub : ℚ) : ℝ) ∈
      energy_to_surpass_biosphere_measurement.interval ∧
    10 ^ 3 * sun_landauer_rate_measurement.value <
      InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s ∧
    10 ^ 23 * biosphere_neuronal_rate_measurement.value ≤
      InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s ∧
    (biosphere_neuronal_rate_measurement.value : ℝ) ∈
      biosphere_neuronal_rate_measurement.interval ∧
    (solar_luminosity_measurement.value : ℝ) ∈
      solar_luminosity_measurement.interval ∧
    TestablePrediction.isConsistent (alpha := Biosphere_Below_Sun_Compute_Ceiling) := by
  refine ⟨by norm_num [biosphere_neuronal_rate_measurement,
                       InformationThermodynamics.biosphereNeuronalRate_ops_per_s],
          ?_, ?_,
          by norm_num [sun_landauer_rate_measurement,
                       InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s],
          by rw [show biosphere_neuronal_rate_measurement.value =
                   InformationThermodynamics.biosphereNeuronalRate_ops_per_s by
                   norm_num [biosphere_neuronal_rate_measurement,
                             InformationThermodynamics.biosphereNeuronalRate_ops_per_s]]
             exact InformationThermodynamics.sun_coldSink_margin_23_OOM,
          ?_, ?_,
          biosphere_consistent_below_sun_ceiling⟩
  · rw [Measurement.interval, Set.mem_Icc]
    simp only [biosphere_neuronal_rate_measurement, Awareness.kB_J_per_K,
               InformationThermodynamics.solarTeff_K, Awareness.ln2_lb,
               energy_to_surpass_biosphere_measurement]
    push_cast; constructor <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    simp only [biosphere_neuronal_rate_measurement, Awareness.kB_J_per_K,
               InformationThermodynamics.solarTeff_K, Awareness.ln2_ub,
               energy_to_surpass_biosphere_measurement]
    push_cast; constructor <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    simp [biosphere_neuronal_rate_measurement]
  · rw [Measurement.interval, Set.mem_Icc]
    simp [solar_luminosity_measurement]

/-- **Derived Bekenstein holographic capacity and stock-flow hierarchy lock.**
    Connects `sun_bekenstein_capacity_measurement` (`3.6 × 10⁸² ± 10⁸² bits`) to
    the derived holographic formula
    `2π R_☉ M_☉ c² / (ℏc ln 2)` via `Awareness.bekensteinCoef_lb_bits_per_kg_m · M_☉ · R_☉`,
    verifies that the Lloyd rest-energy compute ceiling `sunLloydRestEnergyCeiling_ops_per_s`
    (`1.08 × 10⁸¹ ops/s`) strictly bounds both the photospheric Landauer rate
    `sun_landauer_rate_measurement` and cold-sink rate while sitting below
    `sun_bekenstein_capacity_measurement`, and confirms interval separation
    between `biosphere_info_measurement.interval` and
    `sun_bekenstein_capacity_measurement.interval`. -/
theorem solar_w5_bekenstein_and_stock_flow_matches_derived :
    Awareness.bekensteinCoef_lb_bits_per_kg_m * InformationThermodynamics.solarMass_kg *
        InformationThermodynamics.solarRadius_m ≤
      sun_bekenstein_capacity_measurement.value ∧
    sun_bekenstein_capacity_measurement.value ≤
      2 * (Awareness.bekensteinCoef_lb_bits_per_kg_m * InformationThermodynamics.solarMass_kg *
        InformationThermodynamics.solarRadius_m) ∧
    sun_landauer_rate_measurement.value <
      InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s ∧
    InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s <
      sun_bekenstein_capacity_measurement.value ∧
    (sun_bekenstein_capacity_measurement.value : ℝ) ∈
      sun_bekenstein_capacity_measurement.interval ∧
    (biosphere_info_measurement.value : ℝ) ∈
      biosphere_info_measurement.interval ∧
    (∀ b ∈ biosphere_info_measurement.interval,
      ∀ s ∈ sun_bekenstein_capacity_measurement.interval,
        b < s) := by
  refine ⟨by norm_num [Awareness.bekensteinCoef_lb_bits_per_kg_m,
                       InformationThermodynamics.solarMass_kg,
                       InformationThermodynamics.solarRadius_m,
                       sun_bekenstein_capacity_measurement],
          by norm_num [Awareness.bekensteinCoef_lb_bits_per_kg_m,
                       InformationThermodynamics.solarMass_kg,
                       InformationThermodynamics.solarRadius_m,
                       sun_bekenstein_capacity_measurement],
          by rw [sun_ceiling_locked_to_foundation]
             exact InformationThermodynamics.sun_landauer_below_lloyd_ceiling,
          by norm_num [InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s,
                       sun_bekenstein_capacity_measurement],
          ?_, ?_, ?_⟩
  · rw [Measurement.interval, Set.mem_Icc]
    simp [sun_bekenstein_capacity_measurement]
  · rw [Measurement.interval, Set.mem_Icc]
    simp [biosphere_info_measurement]
  · intro b hb s hs
    rw [Measurement.interval, Set.mem_Icc] at hb hs
    simp only [biosphere_info_measurement] at hb
    simp only [sun_bekenstein_capacity_measurement] at hs
    push_cast at hb hs
    linarith [hb.2, hs.1]

#check solar_w5_surpass_power_and_cold_sink_matches_derived
#check solar_w5_bekenstein_and_stock_flow_matches_derived
example :
    biosphere_neuronal_rate_measurement.value =
      InformationThermodynamics.biosphereNeuronalRate_ops_per_s :=
  solar_w5_surpass_power_and_cold_sink_matches_derived.1

assert_pure_kernel solar_compute_landauer_ceiling_matches_derived
assert_pure_kernel solar_compute_bekenstein_and_surpass_matches_derived
assert_pure_kernel solar_w5_surpass_power_and_cold_sink_matches_derived
assert_pure_kernel solar_w5_bekenstein_and_stock_flow_matches_derived

/-- **Derived `M_☉ c² / L_☉` stock-flow horizon `[4.6 × 10²⁰, 4.7 × 10²⁰]` s, photosphere-to-CMB sink ratio `[2117, 2119]`, and `10¹⁹` power-interval separation lock.**
    Connects `solar_luminosity_measurement` (`sunRadiatedPower.watts`) to the rest-energy stock
    integration horizon `restEnergy_is_radiated_over_1e20_seconds`, locks the cold-to-photospheric
    Landauer rate ratio `[2000, 2200]` (`sink_rate_ratio_bracket`) to the exact temperature quotient
    `T_eff / T_CMB ∈ [2117, 2119]`, and proves a `10¹⁹` separation across the full 1σ intervals of
    `energy_to_surpass_biosphere_measurement` and `solar_luminosity_measurement`. -/
theorem solar_s989_stock_flow_horizon_and_sink_ratio_matches_derived :
    ((InformationThermodynamics.sunRadiatedPower.overHorizon
        (46 * 10 ^ 19) (by norm_num)).joules ≤
      InformationThermodynamics.sunRestEnergyStock.joules ∧
     InformationThermodynamics.sunRestEnergyStock.joules ≤
      (InformationThermodynamics.sunRadiatedPower.overHorizon
        (47 * 10 ^ 19) (by norm_num)).joules) ∧
    (2000 * sun_landauer_rate_measurement.value ≤
      InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s ∧
     InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s ≤
      2200 * sun_landauer_rate_measurement.value) ∧
    InformationThermodynamics.solarTeff_K /
      InformationThermodynamics.sinkTemperature_CMB.hi ∈ Set.Icc (2117 : ℚ) 2119 ∧
    InformationThermodynamics.solarTeff_K /
      InformationThermodynamics.sinkTemperature_CMB.lo ∈ Set.Icc (2117 : ℚ) 2119 ∧
    solar_luminosity_measurement.value =
      InformationThermodynamics.sunRadiatedPower.watts ∧
    (∀ P ∈ energy_to_surpass_biosphere_measurement.interval,
      ∀ L ∈ solar_luminosity_measurement.interval,
        (10 : ℝ) ^ 19 * P < L) := by
  refine ⟨InformationThermodynamics.restEnergy_is_radiated_over_1e20_seconds,
          by rw [sun_ceiling_locked_to_foundation]
             exact InformationThermodynamics.sink_rate_ratio_bracket,
          ?_, ?_,
          by norm_num [solar_luminosity_measurement,
                       InformationThermodynamics.sunRadiatedPower,
                       InformationThermodynamics.solarLuminosity_W],
          ?_⟩
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.solarTeff_K,
               InformationThermodynamics.sinkTemperature_CMB]
    constructor <;> norm_num
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.solarTeff_K,
               InformationThermodynamics.sinkTemperature_CMB]
    constructor <;> norm_num
  · intro P hP L hL
    rw [Measurement.interval, Set.mem_Icc] at hP hL
    simp only [energy_to_surpass_biosphere_measurement] at hP
    simp only [solar_luminosity_measurement] at hL
    push_cast at hP hL
    linarith [hP.2, hL.1]

/-- **Derived transcendental `Real.log 2` Landauer luminosity and surpass-power enclosures with 1σ interval `10¹⁹` margin.**
    Lifts the rational `ln 2` brackets (`Awareness.ln2_lb_lt_log_two`, `Awareness.log_two_lt_ln2_ub`)
    to prove that the exact real Landauer luminosity product `R_☉ · k_B · T_eff · Real.log 2`
    lies strictly in `(0.99 · L_☉, L_☉)` and the exact real biosphere surpass power
    `N_bio · k_B · T_eff · Real.log 2` lies inside `energy_to_surpass_biosphere_measurement.interval`,
    while every point of `biosphere_neuronal_rate_measurement.interval` scaled by `10¹⁹` sits
    strictly below every point of `sun_landauer_rate_measurement.interval`. -/
theorem solar_s989_real_log2_landauer_and_interval_margin_matches_derived :
    ((99 / 100 : ℝ) * (solar_luminosity_measurement.value : ℝ) <
      (sun_landauer_rate_measurement.value : ℝ) * (Awareness.kB_J_per_K : ℝ) *
        (InformationThermodynamics.solarTeff_K : ℝ) * Real.log 2 ∧
     (sun_landauer_rate_measurement.value : ℝ) * (Awareness.kB_J_per_K : ℝ) *
        (InformationThermodynamics.solarTeff_K : ℝ) * Real.log 2 <
      (solar_luminosity_measurement.value : ℝ)) ∧
    (biosphere_neuronal_rate_measurement.value : ℝ) * (Awareness.kB_J_per_K : ℝ) *
      (InformationThermodynamics.solarTeff_K : ℝ) * Real.log 2 ∈
      energy_to_surpass_biosphere_measurement.interval ∧
    (∀ r_bio ∈ biosphere_neuronal_rate_measurement.interval,
      ∀ r_sun ∈ sun_landauer_rate_measurement.interval,
        (10 : ℝ) ^ 19 * r_bio < r_sun) ∧
    TestablePrediction.isConsistent (alpha := Biosphere_Below_Sun_Compute_Ceiling) ∧
    ¬ biosphere_neuronal_rate_measurement.consistentWith
        (Set.Ici ((69 : ℝ) * 10 ^ 44)) := by
  have hlb : (6931471803 / 10 ^ 10 : ℝ) < Real.log 2 := by
    simpa [Awareness.ln2_lb] using Awareness.ln2_lb_lt_log_two
  have hub : Real.log 2 < (6931471808 / 10 ^ 10 : ℝ) := by
    simpa [Awareness.ln2_ub] using Awareness.log_two_lt_ln2_ub
  refine ⟨?_, ?_, ?_,
          biosphere_consistent_below_sun_ceiling,
          biosphere_below_sun_compute_ceiling_falsified⟩
  · simp only [solar_luminosity_measurement, sun_landauer_rate_measurement,
               Awareness.kB_J_per_K, InformationThermodynamics.solarTeff_K]
    push_cast
    constructor <;> linarith
  · rw [Measurement.interval, Set.mem_Icc]
    simp only [biosphere_neuronal_rate_measurement, Awareness.kB_J_per_K,
               InformationThermodynamics.solarTeff_K,
               energy_to_surpass_biosphere_measurement]
    push_cast
    constructor <;> linarith
  · intro r_bio hbio r_sun hsun
    rw [Measurement.interval, Set.mem_Icc] at hbio hsun
    simp only [biosphere_neuronal_rate_measurement] at hbio
    simp only [sun_landauer_rate_measurement] at hsun
    push_cast at hbio hsun
    linarith [hbio.2, hsun.1]

#check solar_s989_stock_flow_horizon_and_sink_ratio_matches_derived
#check solar_s989_real_log2_landauer_and_interval_margin_matches_derived
assert_pure_kernel solar_s989_stock_flow_horizon_and_sink_ratio_matches_derived
assert_pure_kernel solar_s989_real_log2_landauer_and_interval_margin_matches_derived

/-- **Derived `theSun` `ComputeSubstrate` structure lock and `31`-OOM Lloyd-to-cold-sink rate separation.**
    Verifies that the canonical `InformationThermodynamics.theSun` substrate record locks its
    mass, radius, and effective temperature to the IAU 2015 constants and its Landauer and
    Bekenstein ceilings to `sun_landauer_rate_measurement.value` and
    `sun_bekenstein_capacity_measurement.value` (with strict positivity
    `theSun_ceilings_positive`), while the hypothetical rest-energy Lloyd ceiling
    `sunLloydRestEnergyCeiling_ops_per_s` equals `72 × 10³⁰` times the cold-sink Landauer rate
    `sunLandauerRate_coldSink_ops_per_s` and exceeds it by more than `31` orders of magnitude. -/
theorem solar_s993_theSun_substrate_fields_and_lloyd_cold_sink_margin_matches_derived :
    InformationThermodynamics.theSun.mass_kg = InformationThermodynamics.solarMass_kg ∧
    InformationThermodynamics.theSun.radius_m = InformationThermodynamics.solarRadius_m ∧
    InformationThermodynamics.theSun.teff_K = InformationThermodynamics.solarTeff_K ∧
    InformationThermodynamics.theSun.landauer_rate_ops_per_s =
      sun_landauer_rate_measurement.value ∧
    InformationThermodynamics.theSun.bekenstein_capacity_bits =
      sun_bekenstein_capacity_measurement.value ∧
    (0 < InformationThermodynamics.theSun.landauer_rate_ops_per_s ∧
     0 < InformationThermodynamics.theSun.bekenstein_capacity_bits) ∧
    72 * 10 ^ 30 * InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s =
      InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s ∧
    10 ^ 31 * InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s <
      InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s := by
  refine ⟨rfl, rfl, rfl,
          by norm_num [InformationThermodynamics.theSun,
                       InformationThermodynamics.sunLandauerRate_ops_per_s,
                       sun_landauer_rate_measurement],
          by norm_num [InformationThermodynamics.theSun,
                       InformationThermodynamics.sunBekensteinCapacity_bits,
                       sun_bekenstein_capacity_measurement],
          InformationThermodynamics.theSun_ceilings_positive,
          by norm_num [InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s,
                       InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s],
          by norm_num [InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s,
                       InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s]⟩

/-- **Derived photospheric Landauer energy per bit operation (`≈ 5.5238 × 10⁻²⁰` J/op) and surpass-to-luminosity fraction (`∈ [1.4 × 10⁻²⁰, 1.5 × 10⁻²⁰]`).**
    Proves that the photospheric Landauer energy per operation `k_B · T_eff · ln 2` bracketed by
    `Awareness.ln2_lb` and `Awareness.ln2_ub` lies strictly inside
    `[5.523 × 10⁻²⁰, 5.524 × 10⁻²⁰]` J/op, that multiplying by `biosphere_neuronal_rate_measurement.value`
    (`10²⁶` ops/s) places both rational surpass-power bounds inside `[5.523 × 10⁶, 5.524 × 10⁶]` W
    and inside `energy_to_surpass_biosphere_measurement.interval`, and that the nominal
    surpass-to-luminosity ratio `P_surpass / L_☉` equals `11 / (7655 × 10¹⁷) ∈ [1.4 × 10⁻²⁰, 1.5 × 10⁻²⁰]`. -/
theorem solar_s993_landauer_power_per_op_and_surpass_luminosity_fraction_matches_derived :
    Awareness.kB_J_per_K * InformationThermodynamics.solarTeff_K * Awareness.ln2_lb ∈
      Set.Icc (5523 / 10 ^ 23 : ℚ) (5524 / 10 ^ 23 : ℚ) ∧
    Awareness.kB_J_per_K * InformationThermodynamics.solarTeff_K * Awareness.ln2_ub ∈
      Set.Icc (5523 / 10 ^ 23 : ℚ) (5524 / 10 ^ 23 : ℚ) ∧
    (((biosphere_neuronal_rate_measurement.value *
        (Awareness.kB_J_per_K * InformationThermodynamics.solarTeff_K * Awareness.ln2_lb) : ℚ) : ℝ) ∈
      energy_to_surpass_biosphere_measurement.interval ∧
     ((biosphere_neuronal_rate_measurement.value *
        (Awareness.kB_J_per_K * InformationThermodynamics.solarTeff_K * Awareness.ln2_ub) : ℚ) : ℝ) ∈
      energy_to_surpass_biosphere_measurement.interval) ∧
    energy_to_surpass_biosphere_measurement.value / solar_luminosity_measurement.value =
      11 / (7655 * 10 ^ 17) ∧
    energy_to_surpass_biosphere_measurement.value / solar_luminosity_measurement.value ∈
      Set.Icc (14 / 10 ^ 21 : ℚ) (15 / 10 ^ 21 : ℚ) := by
  refine ⟨?_, ?_, ⟨?_, ?_⟩, ?_, ?_⟩
  · rw [Set.mem_Icc]
    simp only [Awareness.kB_J_per_K, InformationThermodynamics.solarTeff_K, Awareness.ln2_lb]
    constructor <;> norm_num
  · rw [Set.mem_Icc]
    simp only [Awareness.kB_J_per_K, InformationThermodynamics.solarTeff_K, Awareness.ln2_ub]
    constructor <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    simp only [biosphere_neuronal_rate_measurement, Awareness.kB_J_per_K,
               InformationThermodynamics.solarTeff_K, Awareness.ln2_lb,
               energy_to_surpass_biosphere_measurement]
    constructor <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    simp only [biosphere_neuronal_rate_measurement, Awareness.kB_J_per_K,
               InformationThermodynamics.solarTeff_K, Awareness.ln2_ub,
               energy_to_surpass_biosphere_measurement]
    constructor <;> norm_num
  · norm_num [energy_to_surpass_biosphere_measurement, solar_luminosity_measurement]
  · rw [Set.mem_Icc]
    simp only [energy_to_surpass_biosphere_measurement, solar_luminosity_measurement]
    constructor <;> norm_num

#check solar_s993_theSun_substrate_fields_and_lloyd_cold_sink_margin_matches_derived
#check solar_s993_landauer_power_per_op_and_surpass_luminosity_fraction_matches_derived
assert_pure_kernel solar_s993_theSun_substrate_fields_and_lloyd_cold_sink_margin_matches_derived
assert_pure_kernel solar_s993_landauer_power_per_op_and_surpass_luminosity_fraction_matches_derived

/-! ## Wave 19 (s997): Bekenstein-to-Landauer state-refresh timescale & rest-energy/mass density lock -/

/-- **Derived Bekenstein-to-Landauer state-refresh timescales (`C_Bek / R_Landauer`) and 1σ biosphere rate headroom.**
    Evaluates the photospheric Bekenstein state-refresh timescale
    `sunBekensteinCapacity_bits / sunLandauerRate_ops_per_s = (12 / 23) × 10³⁷` s
    inside `[5.217 × 10³⁶, 5.218 × 10³⁶]` s, the CMB cold-sink refresh timescale
    `sunBekensteinCapacity_bits / sunLandauerRate_coldSink_ops_per_s = 24 × 10³²` s,
    the solar-to-biosphere rate ratio `sunLandauerRate_ops_per_s / biosphere_neuronal_rate_measurement.value = 69 × 10¹⁸`,
    and proves that across the full 1σ biosphere interval `r_bio ∈ biosphere_neuronal_rate_measurement.interval`
    the net rate headroom `sunLandauerRate_ops_per_s − r_bio` lies in `[6.899 × 10⁴⁵, 6.900 × 10⁴⁵]` ops/s. -/
theorem solar_s997_bekenstein_refresh_time_and_biosphere_headroom_matches_derived :
    InformationThermodynamics.sunBekensteinCapacity_bits /
      InformationThermodynamics.sunLandauerRate_ops_per_s =
      (12 / 23) * 10 ^ 37 ∧
    InformationThermodynamics.sunBekensteinCapacity_bits /
      InformationThermodynamics.sunLandauerRate_ops_per_s ∈
      Set.Icc (5217 * 10 ^ 33 : ℚ) (5218 * 10 ^ 33 : ℚ) ∧
    InformationThermodynamics.sunBekensteinCapacity_bits /
      InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s =
      24 * 10 ^ 32 ∧
    InformationThermodynamics.sunLandauerRate_ops_per_s /
      biosphere_neuronal_rate_measurement.value = 69 * 10 ^ 18 ∧
    (∀ r_bio ∈ biosphere_neuronal_rate_measurement.interval,
      ((InformationThermodynamics.sunLandauerRate_ops_per_s : ℚ) : ℝ) - r_bio ∈
        Set.Icc (6899 * 10 ^ 42 : ℝ) (6900 * 10 ^ 42 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · norm_num [InformationThermodynamics.sunBekensteinCapacity_bits,
              InformationThermodynamics.sunLandauerRate_ops_per_s]
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunBekensteinCapacity_bits,
               InformationThermodynamics.sunLandauerRate_ops_per_s]
    constructor <;> norm_num
  · norm_num [InformationThermodynamics.sunBekensteinCapacity_bits,
              InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s]
  · norm_num [InformationThermodynamics.sunLandauerRate_ops_per_s,
              biosphere_neuronal_rate_measurement]
  · intro r_bio hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [biosphere_neuronal_rate_measurement] at hr
    rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunLandauerRate_ops_per_s]
    push_cast at hr ⊢
    constructor <;> linarith [hr.1, hr.2]

/-- **Derived exact stock-to-flow horizon (`(7152 / 1531) × 10²⁰` s) and 1σ solar mass-to-light power density.**
    Proves that `solarLuminosity_W` equals `solar_luminosity_measurement.value = 38275 × 10²²` W,
    evaluates the exact rest-energy-to-luminosity stock/flow horizon
    `sunRestEnergy_J / solarLuminosity_W = (7152 / 1531) × 10²⁰` s inside
    `[4.671 × 10²⁰, 4.672 × 10²⁰]` s, evaluates the nominal solar power-to-mass density
    `solarLuminosity_W / solarMass_kg = 38275 / (1989 × 10⁵) ∈ [1.924 × 10⁻⁴, 1.925 × 10⁻⁴]` W/kg,
    and proves that across the entire 1σ interval `L ∈ solar_luminosity_measurement.interval`
    `L / solarMass_kg` lies in `[1.923 × 10⁻⁴, 1.925 × 10⁻⁴]` W/kg. -/
theorem solar_s997_iau_to_sorce_luminosity_shift_and_mass_power_density_matches_derived :
    InformationThermodynamics.solarLuminosity_W = solar_luminosity_measurement.value ∧
    InformationThermodynamics.sunRestEnergy_J /
      InformationThermodynamics.solarLuminosity_W =
      (7152 / 1531) * 10 ^ 20 ∧
    InformationThermodynamics.sunRestEnergy_J /
      InformationThermodynamics.solarLuminosity_W ∈
      Set.Icc (4671 * 10 ^ 17 : ℚ) (4672 * 10 ^ 17 : ℚ) ∧
    InformationThermodynamics.solarLuminosity_W /
      InformationThermodynamics.solarMass_kg = 38275 / (1989 * 10 ^ 5) ∧
    InformationThermodynamics.solarLuminosity_W /
      InformationThermodynamics.solarMass_kg ∈
      Set.Icc (1924 / 10 ^ 7 : ℚ) (1925 / 10 ^ 7 : ℚ) ∧
    (∀ L ∈ solar_luminosity_measurement.interval,
      L / ((InformationThermodynamics.solarMass_kg : ℚ) : ℝ) ∈
        Set.Icc (1923 / 10 ^ 7 : ℝ) (1925 / 10 ^ 7 : ℝ)) := by
  refine ⟨rfl, ?_, ?_, ?_, ?_, ?_⟩
  · norm_num [InformationThermodynamics.sunRestEnergy_J,
              InformationThermodynamics.solarLuminosity_W]
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunRestEnergy_J,
               InformationThermodynamics.solarLuminosity_W]
    constructor <;> norm_num
  · norm_num [InformationThermodynamics.solarLuminosity_W,
              InformationThermodynamics.solarMass_kg]
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.solarLuminosity_W,
               InformationThermodynamics.solarMass_kg]
    constructor <;> norm_num
  · intro L hL
    rw [Measurement.interval, Set.mem_Icc] at hL
    simp only [solar_luminosity_measurement] at hL
    rw [Set.mem_Icc]
    simp only [InformationThermodynamics.solarMass_kg]
    push_cast at hL ⊢
    constructor <;> linarith [hL.1, hL.2]

#check solar_s997_bekenstein_refresh_time_and_biosphere_headroom_matches_derived
#check solar_s997_iau_to_sorce_luminosity_shift_and_mass_power_density_matches_derived
assert_pure_kernel solar_s997_bekenstein_refresh_time_and_biosphere_headroom_matches_derived
assert_pure_kernel solar_s997_iau_to_sorce_luminosity_shift_and_mass_power_density_matches_derived

/-! ## Wave 23 (s1001): Bekenstein-to-biosphere memory advantage (`3.6 × 10⁴⁴`) & cold-sink gain factor (`50000 / 23`) -/

/-- **Derived solar Bekenstein-to-biosphere memory advantage (`36 × 10⁴³`) and 1σ capacity enclosure.**
    Proves that `sunBekensteinCapacity_bits` equals `sun_bekenstein_capacity_measurement.value = 36 × 10⁸¹` bits,
    evaluates the solar-to-biosphere state-space ratio
    `sunBekensteinCapacity_bits / biosphere_info_measurement.value = 36 × 10⁴³`, proves that across
    `c_sun ∈ sun_bekenstein_capacity_measurement.interval` (`[26 × 10⁸¹, 46 × 10⁸¹]` bits) the ratio
    `c_sun / biosphere_info_measurement.value` lies in `[26 × 10⁴³, 46 × 10⁴³]`, proves that across
    `i_bio ∈ biosphere_info_measurement.interval` (`[0.9 × 10³⁸, 1.1 × 10³⁸]` bits) the net capacity
    headroom `sunBekensteinCapacity_bits − i_bio` lies in `[3599 × 10⁷⁹, 3600 × 10⁷⁹]` bits, and
    verifies `sun_bekenstein_capacity_measurement.consistentWith (Set.Icc (26 * 10 ^ 81) (46 * 10 ^ 81))`. -/
theorem solar_s1001_bekenstein_to_biosphere_memory_ratio_and_interval_matches_derived :
    InformationThermodynamics.sunBekensteinCapacity_bits =
      sun_bekenstein_capacity_measurement.value ∧
    InformationThermodynamics.sunBekensteinCapacity_bits /
      biosphere_info_measurement.value = 36 * 10 ^ 43 ∧
    (∀ c_sun ∈ sun_bekenstein_capacity_measurement.interval,
      c_sun / ((biosphere_info_measurement.value : ℚ) : ℝ) ∈
        Set.Icc (26 * 10 ^ 43 : ℝ) (46 * 10 ^ 43 : ℝ)) ∧
    (∀ i_bio ∈ biosphere_info_measurement.interval,
      ((InformationThermodynamics.sunBekensteinCapacity_bits : ℚ) : ℝ) - i_bio ∈
        Set.Icc (3599 * 10 ^ 79 : ℝ) (3600 * 10 ^ 79 : ℝ)) ∧
    sun_bekenstein_capacity_measurement.consistentWith
      (Set.Icc (26 * 10 ^ 81 : ℝ) (46 * 10 ^ 81 : ℝ)) := by
  refine ⟨rfl, ?_, ?_, ?_, ?_⟩
  · norm_num [InformationThermodynamics.sunBekensteinCapacity_bits,
              biosphere_info_measurement]
  · intro c_sun hc
    rw [Measurement.interval, Set.mem_Icc] at hc
    simp only [sun_bekenstein_capacity_measurement] at hc
    rw [Set.mem_Icc]
    simp only [biosphere_info_measurement]
    push_cast at hc ⊢
    constructor <;> linarith [hc.1, hc.2]
  · intro i_bio hi
    rw [Measurement.interval, Set.mem_Icc] at hi
    simp only [biosphere_info_measurement] at hi
    rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunBekensteinCapacity_bits]
    push_cast at hi ⊢
    constructor <;> linarith [hi.1, hi.2]
  · rw [Measurement.consistentWith_Icc_iff]
    simp only [sun_bekenstein_capacity_measurement]
    push_cast
    constructor <;> norm_num

/-- **Derived CMB cold-sink-to-photosphere Landauer gain (`50000 / 23`) and 1σ rate-ratio enclosure.**
    Evaluates the exact CMB cold-sink (`2.725` K) to photosphere (`5772` K) Landauer rate boost
    `sunLandauerRate_coldSink_ops_per_s / sunLandauerRate_ops_per_s = 50000 / 23 ∈ [2173, 2174]`,
    evaluates the cold-sink-to-biosphere rate ratio
    `sunLandauerRate_coldSink_ops_per_s / biosphere_neuronal_rate_measurement.value = 15 × 10²²`,
    proves that across the full 1σ solar Landauer interval `r_sun ∈ sun_landauer_rate_measurement.interval`
    (`[39 × 10⁴⁴, 99 × 10⁴⁴]` ops/s) the ratio `r_sun / biosphere_neuronal_rate_measurement.value`
    lies in `[39 × 10¹⁸, 99 × 10¹⁸]`, and verifies
    `sun_landauer_rate_measurement.consistentWith (Set.Icc (39 * 10 ^ 44) (99 * 10 ^ 44))`. -/
theorem solar_s1001_cold_sink_to_photosphere_efficiency_and_landauer_interval_matches_derived :
    InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s /
      InformationThermodynamics.sunLandauerRate_ops_per_s = 50000 / 23 ∧
    InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s /
      InformationThermodynamics.sunLandauerRate_ops_per_s ∈
      Set.Icc (2173 : ℚ) 2174 ∧
    InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s /
      biosphere_neuronal_rate_measurement.value = 15 * 10 ^ 22 ∧
    (∀ r_sun ∈ sun_landauer_rate_measurement.interval,
      r_sun / ((biosphere_neuronal_rate_measurement.value : ℚ) : ℝ) ∈
        Set.Icc (39 * 10 ^ 18 : ℝ) (99 * 10 ^ 18 : ℝ)) ∧
    sun_landauer_rate_measurement.consistentWith
      (Set.Icc (39 * 10 ^ 44 : ℝ) (99 * 10 ^ 44 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · norm_num [InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s,
              InformationThermodynamics.sunLandauerRate_ops_per_s]
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s,
               InformationThermodynamics.sunLandauerRate_ops_per_s]
    constructor <;> norm_num
  · norm_num [InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s,
              biosphere_neuronal_rate_measurement]
  · intro r_sun hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [sun_landauer_rate_measurement] at hr
    rw [Set.mem_Icc]
    simp only [biosphere_neuronal_rate_measurement]
    push_cast at hr ⊢
    constructor <;> linarith [hr.1, hr.2]
  · rw [Measurement.consistentWith_Icc_iff]
    simp only [sun_landauer_rate_measurement]
    push_cast
    constructor <;> norm_num

#check solar_s1001_bekenstein_to_biosphere_memory_ratio_and_interval_matches_derived
#check solar_s1001_cold_sink_to_photosphere_efficiency_and_landauer_interval_matches_derived
assert_pure_kernel solar_s1001_bekenstein_to_biosphere_memory_ratio_and_interval_matches_derived
assert_pure_kernel solar_s1001_cold_sink_to_photosphere_efficiency_and_landauer_interval_matches_derived

/-! ## Wave 27 (s1005): Relativistic Lloyd-to-Bekenstein refresh (`36` s) & rest-energy per Bekenstein bit -/

/-- **Derived relativistic Lloyd-to-Bekenstein refresh time (`100 / 3` s) and CMB cold-sink 1σ biosphere headroom.**
    Evaluates the relativistic Margolus–Levitin (Lloyd) state-refresh time of the solar Bekenstein
    capacity `sunBekensteinCapacity_bits / sunLloydRestEnergyCeiling_ops_per_s = 100 / 3 ∈ [33, 34]` s
    and its reciprocal `3 / 100` s⁻¹, evaluates the Lloyd-to-biosphere rate ratio
    `sunLloydRestEnergyCeiling_ops_per_s / biosphere_neuronal_rate_measurement.value = 108 * 10 ^ 53`,
    proves that across `r_bio ∈ biosphere_neuronal_rate_measurement.interval` (`[0.9 × 10²⁶, 1.1 × 10²⁶]` ops/s)
    the CMB cold-sink Landauer headroom `sunLandauerRate_coldSink_ops_per_s − r_bio` lies in
    `[14999 × 10⁴⁵, 15000 × 10⁴⁵]` ops/s, and verifies
    `biosphere_neuronal_rate_measurement.consistentWith (Set.Icc (9 * 10 ^ 25) (11 * 10 ^ 25))`. -/
theorem solar_s1005_lloyd_to_bekenstein_refresh_and_cold_sink_headroom_matches_derived :
    InformationThermodynamics.sunBekensteinCapacity_bits /
      InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s = 100 / 3 ∧
    InformationThermodynamics.sunBekensteinCapacity_bits /
      InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s ∈
      Set.Icc (33 : ℚ) 34 ∧
    InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s /
      InformationThermodynamics.sunBekensteinCapacity_bits = 3 / 100 ∧
    InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s /
      biosphere_neuronal_rate_measurement.value = 108 * 10 ^ 53 ∧
    (∀ r_bio ∈ biosphere_neuronal_rate_measurement.interval,
      ((InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s : ℚ) : ℝ) - r_bio ∈
        Set.Icc (14999 * 10 ^ 45 : ℝ) (15000 * 10 ^ 45 : ℝ)) ∧
    biosphere_neuronal_rate_measurement.consistentWith
      (Set.Icc (9 * 10 ^ 25 : ℝ) (11 * 10 ^ 25 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · norm_num [InformationThermodynamics.sunBekensteinCapacity_bits,
              InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s]
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunBekensteinCapacity_bits,
               InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s]
    constructor <;> norm_num
  · norm_num [InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s,
              InformationThermodynamics.sunBekensteinCapacity_bits]
  · norm_num [InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s,
              biosphere_neuronal_rate_measurement]
  · intro r_bio hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [biosphere_neuronal_rate_measurement] at hr
    rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunLandauerRate_coldSink_ops_per_s]
    push_cast at hr ⊢
    constructor <;> linarith [hr.1, hr.2]
  · rw [Measurement.consistentWith_Icc_iff]
    simp only [biosphere_neuronal_rate_measurement]
    push_cast
    constructor <;> norm_num

/-- **Derived solar rest-energy per Bekenstein bit (`149 / (3 × 10³⁷)` J/bit) and biosphere refresh-time ratio.**
    Evaluates the solar rest-energy per Bekenstein state-space bit
    `sunRestEnergy_J / sunBekensteinCapacity_bits = 149 / (3 × 10³⁷)` J/bit inside
    `[4.96 × 10⁻³⁶, 4.97 × 10⁻³⁶]` J/bit, evaluates the biosphere memory-to-rate refresh time
    `biosphere_info_measurement.value / biosphere_neuronal_rate_measurement.value = 10 ^ 12` s and
    the solar-to-biosphere refresh-time ratio `(12 / 23) × 10²⁵`, proves that across
    `i_bio ∈ biosphere_info_measurement.interval` (`[0.9 × 10³⁸, 1.1 × 10³⁸]` bits) the ratio
    `i_bio / biosphere_neuronal_rate_measurement.value` lies in `[9 × 10¹¹, 11 × 10¹¹]` s, and
    verifies `biosphere_info_measurement.consistentWith (Set.Icc (9 * 10 ^ 37) (11 * 10 ^ 37))`. -/
theorem solar_s1005_rest_energy_per_bekenstein_bit_and_biosphere_refresh_matches_derived :
    InformationThermodynamics.sunRestEnergy_J /
      InformationThermodynamics.sunBekensteinCapacity_bits =
      149 / (3 * 10 ^ 37) ∧
    InformationThermodynamics.sunRestEnergy_J /
      InformationThermodynamics.sunBekensteinCapacity_bits ∈
      Set.Icc (496 / 10 ^ 38 : ℚ) (497 / 10 ^ 38 : ℚ) ∧
    biosphere_info_measurement.value /
      biosphere_neuronal_rate_measurement.value = 10 ^ 12 ∧
    (InformationThermodynamics.sunBekensteinCapacity_bits /
      InformationThermodynamics.sunLandauerRate_ops_per_s) /
      (biosphere_info_measurement.value /
        biosphere_neuronal_rate_measurement.value) =
      (12 / 23) * 10 ^ 25 ∧
    (∀ i_bio ∈ biosphere_info_measurement.interval,
      i_bio / ((biosphere_neuronal_rate_measurement.value : ℚ) : ℝ) ∈
        Set.Icc (9 * 10 ^ 11 : ℝ) (11 * 10 ^ 11 : ℝ)) ∧
    biosphere_info_measurement.consistentWith
      (Set.Icc (9 * 10 ^ 37 : ℝ) (11 * 10 ^ 37 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · norm_num [InformationThermodynamics.sunRestEnergy_J,
              InformationThermodynamics.sunBekensteinCapacity_bits]
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunRestEnergy_J,
               InformationThermodynamics.sunBekensteinCapacity_bits]
    constructor <;> norm_num
  · norm_num [biosphere_info_measurement, biosphere_neuronal_rate_measurement]
  · norm_num [InformationThermodynamics.sunBekensteinCapacity_bits,
              InformationThermodynamics.sunLandauerRate_ops_per_s,
              biosphere_info_measurement,
              biosphere_neuronal_rate_measurement]
  · intro i_bio hi
    rw [Measurement.interval, Set.mem_Icc] at hi
    simp only [biosphere_info_measurement] at hi
    rw [Set.mem_Icc]
    simp only [biosphere_neuronal_rate_measurement]
    push_cast at hi ⊢
    constructor <;> linarith [hi.1, hi.2]
  · rw [Measurement.consistentWith_Icc_iff]
    simp only [biosphere_info_measurement]
    push_cast
    constructor <;> norm_num

#check solar_s1005_lloyd_to_bekenstein_refresh_and_cold_sink_headroom_matches_derived
#check solar_s1005_rest_energy_per_bekenstein_bit_and_biosphere_refresh_matches_derived
assert_pure_kernel solar_s1005_lloyd_to_bekenstein_refresh_and_cold_sink_headroom_matches_derived
assert_pure_kernel solar_s1005_rest_energy_per_bekenstein_bit_and_biosphere_refresh_matches_derived

/-! ## Wave 31 (s1009): Specific per-kilogram solar compute/memory densities & biosphere-surpass energy per op -/

/-- **Derived specific per-kilogram solar Lloyd ceiling, Bekenstein capacity, and Landauer rate densities.**
    Evaluates the specific solar Margolus–Levitin (Lloyd) rate per kilogram
    `sunLloydRestEnergyCeiling_ops_per_s / solarMass_kg = (12 / 221) × 10⁵²` ops/(s·kg) inside
    `[5429 × 10⁴⁷, 5430 × 10⁴⁷]` ops/(s·kg), the specific Bekenstein capacity per kilogram
    `sunBekensteinCapacity_bits / solarMass_kg = (4 / 221) × 10⁵⁴` bits/kg inside
    `[1809 × 10⁴⁹, 1810 × 10⁴⁹]` bits/kg, the specific photospheric Landauer rate per kilogram
    `sunLandauerRate_ops_per_s / solarMass_kg = (23 / 663) × 10¹⁷` ops/(s·kg), and proves that across
    all `r_sun ∈ sun_landauer_rate_measurement.interval` (`[39 × 10⁴⁴, 99 × 10⁴⁴]` ops/s) the specific
    rate `r_sun / solarMass_kg` lies in `[19 × 10¹⁴, 50 × 10¹⁴]` ops/(s·kg). -/
theorem solar_s1009_lloyd_per_kg_matches_derived :
    InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s /
      InformationThermodynamics.solarMass_kg =
      (12 / 221) * 10 ^ 52 ∧
    InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s /
      InformationThermodynamics.solarMass_kg ∈
      Set.Icc (5429 * 10 ^ 47 : ℚ) (5430 * 10 ^ 47 : ℚ) ∧
    InformationThermodynamics.sunBekensteinCapacity_bits /
      InformationThermodynamics.solarMass_kg =
      (4 / 221) * 10 ^ 54 ∧
    InformationThermodynamics.sunBekensteinCapacity_bits /
      InformationThermodynamics.solarMass_kg ∈
      Set.Icc (1809 * 10 ^ 49 : ℚ) (1810 * 10 ^ 49 : ℚ) ∧
    InformationThermodynamics.sunLandauerRate_ops_per_s /
      InformationThermodynamics.solarMass_kg =
      (23 / 663) * 10 ^ 17 ∧
    (∀ r_sun ∈ sun_landauer_rate_measurement.interval,
      r_sun / ((InformationThermodynamics.solarMass_kg : ℚ) : ℝ) ∈
        Set.Icc (19 * 10 ^ 14 : ℝ) (50 * 10 ^ 14 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · norm_num [InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s,
              InformationThermodynamics.solarMass_kg]
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunLloydRestEnergyCeiling_ops_per_s,
               InformationThermodynamics.solarMass_kg]
    constructor <;> norm_num
  · norm_num [InformationThermodynamics.sunBekensteinCapacity_bits,
              InformationThermodynamics.solarMass_kg]
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunBekensteinCapacity_bits,
               InformationThermodynamics.solarMass_kg]
    constructor <;> norm_num
  · norm_num [InformationThermodynamics.sunLandauerRate_ops_per_s,
              InformationThermodynamics.solarMass_kg]
  · intro r_sun hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [sun_landauer_rate_measurement] at hr
    rw [Set.mem_Icc]
    simp only [InformationThermodynamics.solarMass_kg]
    push_cast at hr ⊢
    constructor <;> linarith [hr.1, hr.2]

/-- **Derived biosphere-surpass energy per operation (`11 / (2 × 10²⁰)` J/op) and rest-energy horizon.**
    Evaluates the nominal photospheric energy per operation at the biosphere-surpass power benchmark
    `energy_to_surpass_biosphere_measurement.value / biosphere_neuronal_rate_measurement.value = 11 / (2 × 10²⁰)` J/op,
    evaluates the solar rest-energy horizon at biosphere-surpass power
    `sunRestEnergy_J / energy_to_surpass_biosphere_measurement.value = (1788 / 55) × 10³⁹` s inside
    `[3250 × 10³⁷, 3251 × 10³⁷]` s, proves that across all
    `E_surp ∈ energy_to_surpass_biosphere_measurement.interval` (`[35 × 10⁵, 75 × 10⁵]` W) the ratio
    `E_surp / biosphere_neuronal_rate_measurement.value` lies in `[35 × 10⁻²¹, 75 × 10⁻²¹]` J/op,
    and verifies `energy_to_surpass_biosphere_measurement.consistentWith (Set.Icc (35 * 10 ^ 5) (75 * 10 ^ 5))`. -/
theorem solar_s1009_surpass_power_matches_derived :
    energy_to_surpass_biosphere_measurement.value /
      biosphere_neuronal_rate_measurement.value =
      11 / (2 * 10 ^ 20) ∧
    InformationThermodynamics.sunRestEnergy_J /
      energy_to_surpass_biosphere_measurement.value =
      (1788 / 55) * 10 ^ 39 ∧
    InformationThermodynamics.sunRestEnergy_J /
      energy_to_surpass_biosphere_measurement.value ∈
      Set.Icc (3250 * 10 ^ 37 : ℚ) (3251 * 10 ^ 37 : ℚ) ∧
    (∀ E_surp ∈ energy_to_surpass_biosphere_measurement.interval,
      E_surp / ((biosphere_neuronal_rate_measurement.value : ℚ) : ℝ) ∈
        Set.Icc (35 / 10 ^ 21 : ℝ) (75 / 10 ^ 21 : ℝ)) ∧
    energy_to_surpass_biosphere_measurement.consistentWith
      (Set.Icc (35 * 10 ^ 5 : ℝ) (75 * 10 ^ 5 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · norm_num [energy_to_surpass_biosphere_measurement,
              biosphere_neuronal_rate_measurement]
  · norm_num [InformationThermodynamics.sunRestEnergy_J,
              energy_to_surpass_biosphere_measurement]
  · rw [Set.mem_Icc]
    simp only [InformationThermodynamics.sunRestEnergy_J,
               energy_to_surpass_biosphere_measurement]
    constructor <;> norm_num
  · intro E_surp hE
    rw [Measurement.interval, Set.mem_Icc] at hE
    simp only [energy_to_surpass_biosphere_measurement] at hE
    rw [Set.mem_Icc]
    simp only [biosphere_neuronal_rate_measurement]
    push_cast at hE ⊢
    constructor <;> linarith [hE.1, hE.2]
  · rw [Measurement.consistentWith_Icc_iff]
    simp only [energy_to_surpass_biosphere_measurement]
    push_cast
    constructor <;> norm_num

#check solar_s1009_lloyd_per_kg_matches_derived
#check solar_s1009_surpass_power_matches_derived
assert_pure_kernel solar_s1009_lloyd_per_kg_matches_derived
assert_pure_kernel solar_s1009_surpass_power_matches_derived

end PhysProof
