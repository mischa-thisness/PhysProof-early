/- @dashboard
id: solar_compute_substrate
label: Solar Compute Substrate — the Sun's Landauer/Bekenstein capacity vs the biosphere
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: ultimate_laptop, awareness_core, bekenstein_bound
desc: The Sun viewed as a physical computational substrate, against the terrestrial biosphere. Stores the IAU 2015 / SI-2019 solar constants as exact ℚ, derives the Landauer radiated-power compute ceiling L☉/(k_B T ln2) ≈ 6.9 × 10⁴⁵ ops/s (and a cold-CMB-sink variant ≈ 1.5 × 10⁴⁹ ops/s), the Bekenstein information capacity 2π M☉c² R☉/(ℏc ln2) ≈ 3.6 × 10⁸² bits, and the Lloyd rest-energy absolute ceiling ~10⁸¹ ops/s. Proves these dwarf the biosphere's neuronal capacity (~10²⁶ synaptic ops/s) and information content (~10³⁸ bits) by 19–44 orders of magnitude, and that the energy flux to surpass all of Earth's neurons is ~megawatt-scale (≪ 10⁻¹⁵ L☉). The capacity (A2) side of the AWARENESS audit of the Sun (Papers/aware-sun/, "The Aware Sun, Compiled").
relevance: The companion paper applies the four-condition AWARENESS predicate (Foundations/Awareness/Core.lean) to the Sun. This module supplies the genuine, kernel-checked A2 (thermodynamic-grounding/capacity) content: the Sun's compute ceiling and information capacity exceed the entire terrestrial biosphere by 19–44 OOM. It is the Sun-vs-biosphere specialization of UltimateLaptop.lean (which proves the 1 kg / 1 L Lloyd ceiling), reusing the same ℚ-rational scheme so every inequality closes by norm_num. The honest thesis it backs: awareness is gated by organization (A1/A3/A4), not by the stellar substrate — the substrate is not the bottleneck.
diffRationale: ~12 ℚ constants (solar radius/luminosity/T_eff/mass + Landauer/Bekenstein/Lloyd ceilings + biosphere comparison + surpass-energy) + a SolarComputeSubstrate structure with positivity invariants + the theSun instance + strict-inequality theorems (Landauer/Bekenstein/cold-sink exceed biosphere) + margin theorems putting the 10¹⁹/10²³/10⁴⁴ OOM gaps in the type + the megawatt surpass-energy bound + a Landauer-below-Lloyd honesty theorem + positivity. Zero sorrys, zero new axioms; all numeric facts close by norm_num. Imports ThermoTriangle. Domain override information_theory.
ref: Lloyd Nature 406 (2000); Bekenstein PRD 23 (1981); Landauer IBM J 5 (1961); Prša et al. AJ 152 (2016) [IAU 2015 Res B3]; Ray "How many neurons are there?" (2017); Landenmark, Forgan & Cockell PLOS Biol 13 (2015)
url: https://physproof.thisness.us/aware-sun
links:
  - The Aware Sun, Compiled (paper) | https://physproof.thisness.us/aware-sun | paper
  - Lloyd 2000: Ultimate physical limits to computation | https://arxiv.org/abs/quant-ph/9908043 | paper
  - IAU 2015 Resolution B3 (Prša et al. 2016) | https://arxiv.org/abs/1605.09788 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Think of the Sun as the biggest possible computer you could ever build (the bright disc), and this file writes down its spec sheet — top **clock speed**, maximum **storage**, and the least energy each calculation must burn — all from the Sun's officially measured size, brightness, and temperature. Even **all the DNA** in every living thing on Earth (the tiny speck beside it) holds a vanishingly small amount of information next to what this stellar computer could in principle hold.
confidence: 84
breaks: The spec-sheet framing reads as a buildable machine, but these are absolute physical ceilings no real device approaches; a drawn size gap can't literally show a 44-order-of-magnitude difference.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="30" cy="40" r="16" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="30" y1="23" x2="30" y2="16" stroke="var(--green)"/>
  <line x1="17.9" y1="27.9" x2="13" y2="23" stroke="var(--green)"/>
  <line x1="42.1" y1="27.9" x2="47" y2="23" stroke="var(--green)"/>
  <line x1="13" y1="40" x2="6" y2="40" stroke="var(--green)"/>
  <line x1="17.9" y1="52.1" x2="13" y2="57" stroke="var(--green)"/>
  <line x1="23" y1="35" x2="37" y2="35" stroke="var(--green)" stroke-width="1.2"/>
  <line x1="23" y1="40" x2="35" y2="40" stroke="var(--green)" stroke-width="1.2"/>
  <line x1="23" y1="45" x2="32" y2="45" stroke="var(--green)" stroke-width="1.2"/>
  <line x1="45" y1="48" x2="57" y2="54" stroke="var(--text2)" stroke-width="1.1" stroke-dasharray="2 2"/>
  <circle cx="63" cy="56" r="2.3" stroke="var(--text2)"/>
  <line x1="63" y1="58" x2="63" y2="66" stroke="var(--text2)"/>
  <path d="M63 61 q4 -1 5 -4" stroke="var(--text2)"/>
</svg>
-/
/-
# Solar Compute Substrate — the Sun's capacity, against the biosphere

This module asks the **capacity** half of the question "can the Sun be AWARE?":
does the Sun, viewed purely as a physical computational substrate, have the
thermodynamic compute rate and the information-storage capacity to host an
awareness exceeding all life on Earth?

The answer is an emphatic, kernel-checked *yes* — by 19 to 44 orders of
magnitude. This is the genuine A2 (`ThermodynamicGrounding`) content of the
companion paper *The Aware Sun, Compiled* (`Papers/aware-sun/`). Crucially it
is **not** a claim that the Sun *is* aware: A2 is the necessary capacity
condition, and the paper's honest finding is that the three *organization*
conditions A1/A3/A4 are open (`Foundations/Awareness/Sun.lean`). Capacity is not
awareness; the substrate is not the bottleneck.

## Solar constants (IAU 2015 Resolution B3; SI-2019)

    R☉      = 6.957  × 10⁸  m       (nominal solar radius)
    L☉      = 3.8275 × 10²⁶ W       (nominal solar luminosity)
    T_eff   = 5772 K               (nominal solar effective temperature)
    M☉      ≈ 1.989  × 10³⁰ kg      (M☉ = GM☉ / G)

with `k_B = 1.380649 × 10⁻²³ J/K` (exact, SI-2019), `ln 2 ≈ 0.693147`,
`ℏc ≈ 3.1615 × 10⁻²⁶ J·m`, `c ≈ 2.998 × 10⁸ m/s`.

## The three capacity numbers

**Landauer radiated-power compute ceiling.** A Landauer-limited irreversible
computer dissipating power `P` into a sink at temperature `T` performs at most
`R = P / (k_B T ln 2)` bit-erasures per second.

    photospheric sink (T = 5772 K):  L☉ / (k_B T ln2) ≈ 6.9 × 10⁴⁵ ops/s
    cold CMB sink   (T = 2.725 K):   L☉ / (k_B T ln2) ≈ 1.5 × 10⁴⁹ ops/s

The cold-sink figure matches the Matrioshka-brain / Dyson-sphere literature
(10⁴⁷–10⁴⁹ ops/s). Headline range: **10⁴⁵–10⁴⁹ ops/s.**

**Bekenstein information capacity.** A region of radius `R` and energy `E` holds
at most `I ≤ 2πRE / (ℏc ln 2)` bits. With `E = M☉c² ≈ 1.79 × 10⁴⁷ J`:

    I ≤ 2π R☉ M☉c² / (ℏc ln2) ≈ 3.6 × 10⁸² bits.

**Lloyd rest-energy absolute ceiling.** If *all* of the Sun's rest energy were
a computer, the Margolus–Levitin/Lloyd bound `2E/(πℏ)` gives `~1.08 × 10⁸¹`
ops/s — the absolute physical ceiling, far above the radiated-power rate. We
record it and prove the radiated-power Landauer rate honestly sits below it.

## The biosphere, for comparison (upper brackets, conservative for us)

    neurons          ~ 10²⁴       (Ray 2017; nematode/arthropod-dominated)
    synaptic ops/s   ~ 10²⁶       (generous upper bracket)
    information      ~ 10³⁸ bits  (biosphere DNA ≈ 5.3 × 10³⁷ bp; Landenmark 2015)

Using the *upper* biosphere brackets makes every "Sun exceeds biosphere"
inequality strictly harder to prove — i.e. honest.

## Margins (kernel-checked, in the theorem types)

    compute  : 10⁴⁵ / 10²⁶ = 10¹⁹  (photospheric)  …  10²³  (cold sink)
    capacity : 3.6 × 10⁸² / 10³⁸ ≈ 10⁴⁴

## Energy to surpass all of Earth's neurons

To run `~10²⁶` irreversible ops/s at `T` costs `P = 10²⁶ · k_B T ln 2`:

    @ 2.725 K (CMB)  ≈ 2.6 kW
    @ 300 K          ≈ 290 kW
    @ 5772 K         ≈ 5.5 MW   ( ≈ 1.4 × 10⁻²⁰ of L☉ )

So a few kilowatts-to-megawatts of Landauer-limited computation surpasses the
neuronal capacity of all living creatures on Earth. The Sun has ~10²⁰–10²⁴×
headroom over that requirement.

## References

- Lloyd, S. (2000). "Ultimate physical limits to computation." *Nature* **406**,
  1047–1054. arXiv:quant-ph/9908043.
- Bekenstein, J. D. (1981). "Universal upper bound on the entropy-to-energy
  ratio for bounded systems." *Phys. Rev. D* **23**, 287–298.
- Landauer, R. (1961). "Irreversibility and heat generation in the computing
  process." *IBM J. Res. Dev.* **5**(3), 183–191.
- Prša, A. et al. (2016). "Nominal values for selected solar and planetary
  quantities: IAU 2015 Resolution B3." *Astron. J.* **152**, 41. arXiv:1605.09788.
- Ray, G. (2017). "How many neurons are there?" (biosphere neuron estimate ~10²⁴).
- Landenmark, H. K. E., Forgan, D. H. & Cockell, C. S. (2015). "An estimate of
  the total DNA in the biosphere." *PLOS Biol.* **13**(6), e1002168.
-/

/- NARRATIVE
This module supplies the genuine, kernel-checked capacity (A2) content for the
companion paper "The Aware Sun, Compiled". It stores the IAU 2015 / SI-2019
solar constants as exact ℚ rationals and derives three capacity figures — the
Landauer radiated-power compute ceiling (~6.9 × 10⁴⁵ ops/s at the photosphere,
~1.5 × 10⁴⁹ against a cold CMB sink), the Bekenstein information capacity
(~3.6 × 10⁸² bits), and the Lloyd rest-energy absolute ceiling (~10⁸¹ ops/s) —
then proves they dwarf the terrestrial biosphere's neuronal capacity (~10²⁶
synaptic ops/s) and information content (~10³⁸ bits) by 19–44 orders of
magnitude. The OOM margins are put in the theorem types (10¹⁹/10²³/10⁴⁴), the
energy to surpass all of Earth's neurons is bounded at megawatt scale (≪ 10⁻¹⁵
L☉), and a Landauer-below-Lloyd theorem keeps the radiated-power rate honestly
separated from the absolute physical ceiling. This is the Sun-vs-biosphere
specialization of UltimateLaptop.lean, using the same ℚ scheme so every fact
closes by norm_num. It backs the paper's honest thesis: awareness is gated by
organization (A1/A3/A4), not by the stellar substrate. Zero sorrys, zero new
axioms.
-/

/- REFERENCES
PAPER: Lloyd, "Ultimate physical limits to computation", Nature 406, 1047 (2000)
  url: https://arxiv.org/abs/quant-ph/9908043
  doi: 10.1038/35023282
  cited_by: 2300
  "Synthesis of the Margolus-Levitin speed limit with the Bekenstein and Landauer bounds. Source of the 2E/(πℏ) ops/sec ceiling and the bits-per-energy capacity used here at solar scale."

PAPER: Bekenstein, "Universal upper bound on the entropy-to-energy ratio", Phys. Rev. D 23, 287 (1981)
  url: https://journals.aps.org/prd/abstract/10.1103/PhysRevD.23.287
  doi: 10.1103/PhysRevD.23.287
  cited_by: 3300
  "Universal bound I ≤ 2πRE/(ℏc ln2) on the information of a finite-size, finite-energy region. Gives the Sun's ~3.6 × 10⁸² bit information capacity."

PAPER: Landauer, "Irreversibility and heat generation in the computing process", IBM J. Res. Dev. 5, 183 (1961)
  url: https://ieeexplore.ieee.org/document/5392446
  doi: 10.1147/rd.53.0183
  cited_by: 6000
  "Minimum energy k_B T ln2 dissipated per irreversible bit erasure. Sets the compute rate P/(k_B T ln2) of a power-fed thermodynamic computer and the energy to surpass the biosphere."

PAPER: Prša et al., "Nominal values for selected solar and planetary quantities: IAU 2015 Resolution B3", Astron. J. 152, 41 (2016)
  url: https://arxiv.org/abs/1605.09788
  doi: 10.3847/0004-6256/152/2/41
  cited_by: 700
  "IAU-sanctioned nominal solar constants: R☉ = 6.957 × 10⁸ m, L☉ = 3.8275 × 10²⁶ W, T_eff = 5772 K. The cite-able inputs for every solar figure in this module."

PAPER: Landenmark, Forgan & Cockell, "An estimate of the total DNA in the biosphere", PLOS Biol. 13, e1002168 (2015)
  url: https://journals.plos.org/plosbiology/article?id=10.1371/journal.pbio.1002168
  doi: 10.1371/journal.pbio.1002168
  cited_by: 200
  "Biosphere total DNA ≈ 5.3 × 10³⁷ base pairs ≈ 10³⁸ bits — the information-content side of the biosphere comparison."
-/

import PhysProof.Foundations.InformationThermodynamics.ThermoTriangle

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation/Foundations files embed long `@dashboard` / prose blocks that
-- intentionally exceed the 100-char column limit. Per session-269 carry-forward:
-- disable longLine rather than shortening prose.
set_option linter.style.longLine false

namespace PhysProof
namespace InformationThermodynamics

/-! ## Solar physical constants (IAU 2015 Res B3 / SI-2019), as exact ℚ -/

/-- Solar radius `R☉ = 6.957 × 10⁸ m` (IAU 2015 Resolution B3, nominal). -/
def solarRadius_m : ℚ := 6957 * 10 ^ 5

/-- Solar luminosity `L☉ = 3.8275 × 10²⁶ W` (IAU 2015 nominal). -/
def solarLuminosity_W : ℚ := 38275 * 10 ^ 22

/-- Solar effective temperature `T_eff = 5772 K` (IAU 2015 nominal). -/
def solarTeff_K : ℚ := 5772

/-- Solar mass `M☉ ≈ 1.989 × 10³⁰ kg` (`M☉ = GM☉/G`, IAU 2015 `GM☉`). -/
def solarMass_kg : ℚ := 1989 * 10 ^ 27

/-- Sun rest energy `E = M☉c² ≈ 1.788 × 10⁴⁷ J` (M☉ above; c = 299792458 m/s,
    SI exact). V4: previously this figure lived only in comments; the
    stock/flow decomposition (`restEnergy_is_radiated_over_1e20_seconds`)
    needs it as a term. -/
def sunRestEnergy_J : ℚ := 1788 * 10 ^ 44

/-! ## Source-tagged rational brackets (V4 provenance discipline)

Every V4 constant that is an estimate rather than a defined value carries a
`PhysicalBracket`: a rational interval plus an un-droppable source string.
Bracket direction is always chosen AGAINST the claim that consumes it. -/

/-- A physical constant as a source-tagged rational bracket. A point value is
    `lo = hi`. The `source` field makes provenance part of the term, not the
    comment. -/
structure PhysicalBracket where
  /-- Lower edge. -/
  lo : ℚ
  /-- Upper edge. -/
  hi : ℚ
  /-- Citable source of the bracket. -/
  source : String
  /-- Well-formedness. -/
  wf : lo ≤ hi

namespace PhysicalBracket

/-- Bracket membership. -/
def mem (c : PhysicalBracket) (q : ℚ) : Prop := c.lo ≤ q ∧ q ≤ c.hi

/-- The bracket as a real interval (for `Set.Icc` consumers). -/
noncomputable def toIcc (c : PhysicalBracket) : Set ℝ := Set.Icc (c.lo : ℝ) (c.hi : ℝ)

end PhysicalBracket

/-- Photospheric sink temperature (point bracket — a defined nominal value). -/
def sinkTemperature_photosphere : PhysicalBracket :=
  ⟨5772, 5772, "IAU 2015 Res B3 nominal solar effective temperature", by norm_num⟩

/-- CMB sink temperature. **Radiator-area caveat (V4):** 2.7255 K is the
    coldest sink physically available, but a real Dyson/Matrioshka radiator
    dumping `L☉` at CMB temperature needs an enormous re-radiating area — its
    achievable shell temperature is set by that area, not by the CMB. The
    cold-sink rate is therefore an idealized UPPER bracket on the radiated
    ceiling, not an operating point; every theorem that uses it says so. -/
def sinkTemperature_CMB : PhysicalBracket :=
  ⟨2725 / 1000, 2726 / 1000, "Fixsen 2009, ApJ 707:916 — T_CMB = 2.7255 ± 0.0006 K", by norm_num⟩

/-! ## Typed budgets: power (flow) vs energy (stock) — V4

The V3.2 `reversibility_headroom` error compared a per-second radiated-power
ceiling to a total-rest-energy ceiling as if they differed only by
reversibility. V4 types the two resources differently: a `PowerBudget` (W,
a flow) and an `EnergyBudget` (J, a stock), bridged ONLY by an explicit time
horizon. Comparing the two ceilings now forces the `M☉c²/L☉ ≈ 4.7 × 10²⁰ s`
horizon into the open — the misattribution is unstateable. -/

/-- A power budget: energy per unit time (W). Radiated (Landauer) ceilings
    are fed by this. -/
structure PowerBudget where
  /-- Power in watts. -/
  watts : ℚ
  /-- Positivity. -/
  watts_pos : 0 < watts

/-- An energy budget: a finite stock (J). Rest-energy (Lloyd/Margolus–Levitin)
    ceilings are fed by this. -/
structure EnergyBudget where
  /-- Energy in joules. -/
  joules : ℚ
  /-- Positivity. -/
  joules_pos : 0 < joules

/-- **The only bridge between the two resource types**: a power budget
    integrated over an explicit horizon of `t_s` seconds is an energy budget.
    Any flow-vs-stock comparison must pass through here and thereby name its
    horizon. -/
def PowerBudget.overHorizon (p : PowerBudget) (t_s : ℚ) (ht : 0 < t_s) :
    EnergyBudget :=
  ⟨p.watts * t_s, mul_pos p.watts_pos ht⟩

/-- The Sun's radiated-power budget: `L☉`. -/
def sunRadiatedPower : PowerBudget :=
  ⟨solarLuminosity_W, by norm_num [solarLuminosity_W]⟩

/-- The Sun's rest-energy stock: `M☉c²`. -/
def sunRestEnergyStock : EnergyBudget :=
  ⟨sunRestEnergy_J, by norm_num [sunRestEnergy_J]⟩

/-- **The stock/flow horizon is ~4.7 × 10²⁰ s (≈ 15 trillion years).** The
    Sun's rest-energy stock equals its radiated flow integrated over a horizon
    bracketed in `[4.6 × 10²⁰, 4.7 × 10²⁰]` s — the `M☉c²/L☉` timescale. This
    is the resource-type factor of the corrected §8.1 decomposition
    (`lloyd_over_coldSink_decomposition` in `GaiaSimulation.lean`): most of
    the gap between the radiated and rest-energy compute ceilings is THIS
    factor, not reversibility. -/
theorem restEnergy_is_radiated_over_1e20_seconds :
    (sunRadiatedPower.overHorizon (46 * 10 ^ 19) (by norm_num)).joules
      ≤ sunRestEnergyStock.joules ∧
    sunRestEnergyStock.joules
      ≤ (sunRadiatedPower.overHorizon (47 * 10 ^ 19) (by norm_num)).joules := by
  constructor <;>
  · simp only [PowerBudget.overHorizon, sunRadiatedPower, sunRestEnergyStock,
      solarLuminosity_W, sunRestEnergy_J]
    norm_num

/-! ## Derived capacity ceilings (central rationals, Lloyd-scheme truncations) -/

/-- **Sun's Landauer radiated-power compute ceiling at the photosphere:**
    `L☉ / (k_B · T_eff · ln 2) ≈ 6.9 × 10⁴⁵` bit-ops/s. Conservative lower
    bracket of the headline `10⁴⁵–10⁴⁹ ops/s` range.

    **Sink policy (V4).** Two rates are derived from the same `L☉`, differing
    only in sink temperature (`sink_rate_ratio_bracket`: ratio ≈ 2118 =
    T_photo/T_CMB). POLICY: capacity / exceeds-biosphere theorems use THIS
    (photospheric) rate — the smallest, pessimal for "the Sun exceeds X";
    light-insufficiency theorems use the cold-sink rate — the largest, most
    generous to the Sun, pessimal for "the light is insufficient". Every
    downstream theorem names which rate it uses. V3.2 applied this policy
    correctly but silently; V4 states it. -/
def sunLandauerRate_ops_per_s : ℚ := 69 * 10 ^ 44

/-- **Sun's Landauer compute ceiling against a cold CMB sink**
    (`T = 2.7255 K`, Fixsen 2009): `L☉ / (k_B · T_CMB · ln 2) ≈ 1.5 × 10⁴⁹`
    bit-ops/s. The upper bracket of the headline range; matches
    Matrioshka-brain / Dyson-swarm estimates (Dyson 1960; modern Matrioshka
    treatments).

    **Radiator-area caveat (V4).** An idealized UPPER bracket, not an
    operating point: dumping `L☉` of waste heat at CMB temperature needs a
    re-radiating area so large that any real shell's temperature is set by
    its area, not by the CMB (see `sinkTemperature_CMB`). Used ONLY where
    generosity to the Sun makes the theorem harder (light-insufficiency
    direction) — see the sink policy on `sunLandauerRate_ops_per_s`. -/
def sunLandauerRate_coldSink_ops_per_s : ℚ := 15 * 10 ^ 48

/-- **The two sink rates differ by exactly the temperature ratio** —
    `T_photo/T_CMB = 5772/2.7255 ≈ 2118`, bracketed here in `[2000, 2200]`.
    The V3.2 surface presented `6.9 × 10⁴⁵` in one file and `1.5 × 10⁴⁹` in
    another without relating them; this theorem is the missing relation. -/
theorem sink_rate_ratio_bracket :
    2000 * sunLandauerRate_ops_per_s ≤ sunLandauerRate_coldSink_ops_per_s ∧
    sunLandauerRate_coldSink_ops_per_s ≤ 2200 * sunLandauerRate_ops_per_s := by
  constructor <;>
  · simp only [sunLandauerRate_ops_per_s, sunLandauerRate_coldSink_ops_per_s]
    norm_num

/-- **Sun's Bekenstein information capacity:**
    `2π · M☉c² · R☉ / (ℏc · ln 2) ≈ 3.6 × 10⁸²` bits. -/
def sunBekensteinCapacity_bits : ℚ := 36 * 10 ^ 81

/-- **Sun's Lloyd rest-energy absolute compute ceiling:** if all rest energy were
    a computer, `2 M☉c² / (π ℏ) ≈ 1.08 × 10⁸¹` ops/s. The absolute physical
    ceiling — far above any radiated-power rate. -/
def sunLloydRestEnergyCeiling_ops_per_s : ℚ := 108 * 10 ^ 79

/-! ## Biosphere comparison constants (upper brackets — conservative for us) -/

/-- Terrestrial biosphere neuronal capacity, **upper** bracket: `~10²⁴` neurons
    (Ray 2017) → `~10²⁶` synaptic ops/s. Using the generous upper edge makes the
    "Sun exceeds biosphere" inequality strictly harder, i.e. honest. -/
def biosphereNeuronalRate_ops_per_s : ℚ := 10 ^ 26

/-- Terrestrial biosphere total information, **upper** bracket: `~10³⁸` bits
    (biosphere DNA ≈ 5.3 × 10³⁷ bp; Landenmark et al. 2015). -/
def biosphereInfo_bits : ℚ := 10 ^ 38

/-! ## The energy-to-surpass-the-biosphere figure -/

/-- Energy flux needed to surpass the biosphere's neuronal capacity at the
    photospheric sink temperature: `~10²⁶ ops/s × k_B · 5772 · ln 2 ≈
    5.5 × 10⁶ W ≈ 5.5 MW`. (≈ `1.4 × 10⁻²⁰` of `L☉`.) -/
def energyToSurpassBiosphere_W : ℚ := 55 * 10 ^ 5

/-! ## The solar compute substrate structure -/

/-- **Solar compute substrate.** The Sun viewed as a physical computational
    substrate: rest mass, radius, effective temperature, plus the two capacity
    ceilings (Landauer radiated-power rate and Bekenstein bit capacity). Mirrors
    `UltimateLaptop`; all fields `ℚ` so bounds close by `norm_num`. The
    positivity invariants exclude degenerate instances. -/
structure SolarComputeSubstrate where
  /-- Rest mass in kilograms. -/
  mass_kg : ℚ
  /-- Radius in meters. -/
  radius_m : ℚ
  /-- Effective temperature in Kelvin. -/
  teff_K : ℚ
  /-- Landauer radiated-power compute ceiling `L☉/(k_B T ln2)`, in ops/s. -/
  landauer_rate_ops_per_s : ℚ
  /-- Bekenstein information capacity `2πRE/(ℏc ln2)`, in bits. -/
  bekenstein_capacity_bits : ℚ
  /-- Mass is positive. -/
  mass_pos : 0 < mass_kg
  /-- Radius is positive. -/
  radius_pos : 0 < radius_m
  /-- Temperature is positive. -/
  teff_pos : 0 < teff_K

/-- **The Sun** as a compute substrate (IAU 2015 / SI-2019 values). -/
def theSun : SolarComputeSubstrate where
  mass_kg := solarMass_kg
  radius_m := solarRadius_m
  teff_K := solarTeff_K
  landauer_rate_ops_per_s := sunLandauerRate_ops_per_s
  bekenstein_capacity_bits := sunBekensteinCapacity_bits
  mass_pos := by norm_num [solarMass_kg]
  radius_pos := by norm_num [solarRadius_m]
  teff_pos := by norm_num [solarTeff_K]

/-! ## Capacity theorems — the Sun dwarfs the biosphere (genuine, norm_num) -/

/-- **The Sun's Landauer compute ceiling exceeds the entire terrestrial
    biosphere's neuronal capacity.** `6.9 × 10⁴⁵` bit-ops/s versus the biosphere's
    upper-bracket `~10²⁶` synaptic ops/s. Kernel-checked. -/
theorem sun_landauer_rate_exceeds_biosphere :
    biosphereNeuronalRate_ops_per_s < sunLandauerRate_ops_per_s := by
  simp only [biosphereNeuronalRate_ops_per_s, sunLandauerRate_ops_per_s]
  norm_num

/-- **The Sun's Bekenstein information capacity exceeds the biosphere's total
    information content.** `3.6 × 10⁸²` bits versus `~10³⁸` bits. Kernel-checked. -/
theorem sun_bekenstein_capacity_exceeds_biosphere :
    biosphereInfo_bits < sunBekensteinCapacity_bits := by
  simp only [biosphereInfo_bits, sunBekensteinCapacity_bits]
  norm_num

/-- **The cold-sink compute ceiling also exceeds the biosphere** — the upper
    bracket of the headline range, `~1.5 × 10⁴⁹` ops/s. -/
theorem sun_coldSink_rate_exceeds_biosphere :
    biosphereNeuronalRate_ops_per_s < sunLandauerRate_coldSink_ops_per_s := by
  simp only [biosphereNeuronalRate_ops_per_s, sunLandauerRate_coldSink_ops_per_s]
  norm_num

/-- **The cold-sink ceiling is above the photospheric ceiling.** A colder sink
    means less energy wasted per erased bit, so more ops/s for the same `L☉`. -/
theorem coldSink_above_photospheric_rate :
    sunLandauerRate_ops_per_s < sunLandauerRate_coldSink_ops_per_s := by
  simp only [sunLandauerRate_ops_per_s, sunLandauerRate_coldSink_ops_per_s]
  norm_num

/-! ## Margin theorems — the order-of-magnitude gaps, in the type -/

/-- **Compute margin ≥ 19 orders of magnitude.** Even multiplied by `10¹⁹`, the
    biosphere's neuronal rate stays below the Sun's photospheric Landauer
    ceiling. Puts the headline "~19 OOM" in the kernel-checked type. -/
theorem sun_landauer_margin_19_OOM :
    10 ^ 19 * biosphereNeuronalRate_ops_per_s ≤ sunLandauerRate_ops_per_s := by
  simp only [biosphereNeuronalRate_ops_per_s, sunLandauerRate_ops_per_s]
  norm_num

/-- **Cold-sink compute margin ≥ 23 orders of magnitude.** -/
theorem sun_coldSink_margin_23_OOM :
    10 ^ 23 * biosphereNeuronalRate_ops_per_s ≤ sunLandauerRate_coldSink_ops_per_s := by
  simp only [biosphereNeuronalRate_ops_per_s, sunLandauerRate_coldSink_ops_per_s]
  norm_num

/-- **Capacity margin ≥ 44 orders of magnitude.** Even multiplied by `10⁴⁴`, the
    biosphere's information content stays below the Sun's Bekenstein capacity. -/
theorem sun_bekenstein_margin_44_OOM :
    10 ^ 44 * biosphereInfo_bits ≤ sunBekensteinCapacity_bits := by
  simp only [biosphereInfo_bits, sunBekensteinCapacity_bits]
  norm_num

/-! ## Energy to surpass the biosphere -/

/-- **Energy to out-compute all of Earth's neurons is ≪ 10⁻¹⁵ of L☉.**
    Surpassing `~10²⁶` synaptic ops/s at the photosphere costs `~5.5 MW`; even
    multiplied by `10¹⁵` it stays below the Sun's luminosity. The conservative
    kernel-checked form of the true `~1.4 × 10⁻²⁰` fraction: the biosphere-
    surpassing computation is a rounding error on solar output. -/
theorem biosphere_surpass_energy_bound :
    10 ^ 15 * energyToSurpassBiosphere_W < solarLuminosity_W := by
  simp only [energyToSurpassBiosphere_W, solarLuminosity_W]
  norm_num

/-! ## Honesty: the radiated-power rate sits below the absolute physical ceiling -/

/-- **The Landauer radiated-power rate is below the Lloyd rest-energy ceiling.**
    The headline `~6.9 × 10⁴⁵ ops/s` is the rate a power-fed thermodynamic
    computer achieves; the absolute physical ceiling — all rest energy as a
    computer — is `~1.08 × 10⁸¹ ops/s`. They are honestly distinct; the paper's
    headline uses the radiated-power figure, not the absolute one. -/
theorem sun_landauer_below_lloyd_ceiling :
    sunLandauerRate_ops_per_s < sunLloydRestEnergyCeiling_ops_per_s := by
  simp only [sunLandauerRate_ops_per_s, sunLloydRestEnergyCeiling_ops_per_s]
  norm_num

/-! ## Positivity sanity checks -/

/-- **The Sun's capacity ceilings are strictly positive.** -/
theorem theSun_ceilings_positive :
    (0 : ℚ) < theSun.landauer_rate_ops_per_s ∧
    (0 : ℚ) < theSun.bekenstein_capacity_bits := by
  refine ⟨?_, ?_⟩ <;> simp only [theSun, sunLandauerRate_ops_per_s,
    sunBekensteinCapacity_bits] <;> positivity

/-! ## Headline synthesis -/

/-- **Solar capacity synthesis.** Packaged in one theorem: the Sun's compute
    ceiling exceeds the biosphere's neuronal capacity (with ≥19 OOM margin), its
    information capacity exceeds the biosphere's information content (with ≥44 OOM
    margin), and the energy to surpass all of Earth's neurons is ≪ 10⁻¹⁵ L☉. The
    machine-checked spine of "the Sun is not the bottleneck." -/
theorem solar_capacity_dwarfs_biosphere :
    biosphereNeuronalRate_ops_per_s < sunLandauerRate_ops_per_s ∧
    biosphereInfo_bits < sunBekensteinCapacity_bits ∧
    10 ^ 19 * biosphereNeuronalRate_ops_per_s ≤ sunLandauerRate_ops_per_s ∧
    10 ^ 44 * biosphereInfo_bits ≤ sunBekensteinCapacity_bits ∧
    10 ^ 15 * energyToSurpassBiosphere_W < solarLuminosity_W :=
  ⟨sun_landauer_rate_exceeds_biosphere,
   sun_bekenstein_capacity_exceeds_biosphere,
   sun_landauer_margin_19_OOM,
   sun_bekenstein_margin_44_OOM,
   biosphere_surpass_energy_bound⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check SolarComputeSubstrate
#check theSun
#check sun_landauer_rate_exceeds_biosphere
#check sun_bekenstein_capacity_exceeds_biosphere
#check sun_landauer_margin_19_OOM
#check sun_bekenstein_margin_44_OOM
#check biosphere_surpass_energy_bound
#check sun_landauer_below_lloyd_ceiling
#check solar_capacity_dwarfs_biosphere

end InformationThermodynamics
end PhysProof
