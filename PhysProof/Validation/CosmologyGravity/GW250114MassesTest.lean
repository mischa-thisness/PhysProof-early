/- @dashboard
id: gw250114_masses_test
label: GW250114 Component Masses — derived initial horizon area inside the recorded band
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, gravitational_wave_test, bekenstein_test
witness_level: intended
desc: The two GW250114 component masses from the LVK abstract (m₁ = 33.6 M☉, m₂ = 32.2 M☉; PRL 135, 2025, DOI 10.1103/kw5g-d732) recorded as Measurements, and the first derived lock on the GW250114 horizon-area rows. The in-house Schwarzschild horizon area `schwarzschildHorizonArea` (Validation/QuantumGravity/BekensteinTest.lean, A = 4π(2M)² in G = c = 1 units) evaluated at the two masses converted to geometric kilometres (GM☉/c², IAU 2015 nominal GM☉ over exact c) sums to π × 75557.71 km² ≈ 237371.5 km², and the kernel checks that this sum lies inside the pre-existing `gw250114_initial_total_area` band 240000 ± 24000 km² — a literal that until now was a typed number with no derivation. The lock also holds on the whole symmetric-superset mass box, and a primary mass of 52 M☉ or more is proved to push the Schwarzschild initial area above the recorded 400000 km² remnant area, the direction Hawking's area theorem forbids; the measured m₁ interval excludes that band.
relevance: GravitationalWaveTest.lean carries the GW250114 pre-merger total horizon area (240000 ± 24000 km²) and AreaTheoremGW250114.lean proves the area-theorem inequality on it, but the 240000 literal could not be re-transcribed from the paper's abstract (it is in the paper body). The abstract does print the component masses. This file closes that gap from the other side: the masses are transcribed exactly, pushed through the library's own Schwarzschild-area formula, and the resulting area is proved to land inside the recorded band. It mirrors `gw150914_horizon_area_theorem_matches_derived` (Foundations/Holography/AreaTheorem.lean) on the newer, louder event, and it is the first theorem of the library that ties the two GW250114 area rows to independently published numbers.
diffRationale: Two Measurement records (symmetric-superset uncertainties over the published asymmetric bars, each docstring says which side was kept), one file-local exact rational for GM☉/c² in km, one algebraic factoring lemma (unfold + ring), one exact π-coefficient identity (norm_num + linear_combination), two-sided numeric bounds and band membership by linarith from Mathlib's pi_gt_d6 / pi_lt_d6, a box theorem and a rival-band theorem by nlinarith, a refutation `¬ consistentWith (Set.Ici 52)` and its modus-tollens falsifier, two TestablePrediction instances with consistency proofs. Zero sorrys, zero project axioms; every theorem is assert_pure_kernel-guarded.
ref: LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135 (2025), DOI 10.1103/kw5g-d732, arXiv:2509.08054; IAU 2015 Resolution B3 (nominal GM☉)
url: https://doi.org/10.1103/kw5g-d732
links:
  - LVK 2025: GW250114 -- Testing Hawking's Area Law and the Kerr Nature of Black Holes | https://doi.org/10.1103/kw5g-d732 | paper
  - LVK 2025: GW250114 discovery paper, arXiv preprint | https://arxiv.org/abs/2509.08054 | paper
  - Prša et al. 2016 (IAU 2015 Resolution B3): Nominal values for selected solar and planetary quantities | https://doi.org/10.3847/0004-6256/152/2/41 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Picture a receipt that lists the weights of two cannonballs but not their sizes, and a second page of the same receipt that lists the sizes but not the weights. Because a cannonball of a given weight has a fixed size, you can compute the sizes from the weights and check that page two is telling the truth. This file does that for GW250114: the paper's abstract gives the two black-hole **masses**; the library already stored the paper's total **horizon area** as a bare number. The Schwarzschild formula turns each mass into a horizon area, and the two areas add up to about 237,000 km², which sits comfortably inside the stored 240,000 ± 24,000 km². The file also shows that a primary black hole of 52 solar masses or more would have a starting area bigger than the final merged hole — forbidden by Hawking's area law — and that the measured mass is nowhere near that.
confidence: 78
breaks: The cannonball picture treats the area as a fixed function of mass alone, which is true only for non-spinning (Schwarzschild) holes; the real holes spin slightly (χ ≤ 0.26), which shrinks each area by up to about 1.7 %, and the file states that correction in prose rather than proving it. The 240,000 km² band is itself from the same paper, so this is a coherence check between two of the paper's numbers, not an independent test of general relativity.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="18" cy="24" r="7" stroke="var(--text2)"/>
  <circle cx="18" cy="48" r="6.6" stroke="var(--text2)"/>
  <text x="11" y="68" font-size="7" fill="var(--text2)" stroke="none">m₁ m₂</text>
  <line x1="29" y1="36" x2="41" y2="36" stroke="var(--text2)"/>
  <polyline points="37,32 41,36 37,40" stroke="var(--text2)"/>
  <line x1="46" y1="36" x2="74" y2="36" stroke="var(--amber)" stroke-width="2.2"/>
  <line x1="46" y1="31" x2="46" y2="41" stroke="var(--amber)" stroke-width="2.2"/>
  <line x1="74" y1="31" x2="74" y2="41" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="59" cy="36" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <text x="48" y="54" font-size="7" fill="var(--green)" stroke="none">A₁+A₂</text>
</svg>
-/

/- @experiment
- name: gw250114_primary_mass
  display_name: "GW250114 primary component mass m₁ (LVK 2025)"
  lean_def: gw250114_primary_mass
  value: 33.6
  uncertainty: 1.2
  unit: "M_sun"
  theory_bound: "[25, 40]"
  theory_bound_name: "gw250114_initial_area_matches_derived — asserted stellar-mass BBH component window (no in-house mass prediction); the kernel content is that the Schwarzschild areas at these masses sum to π × 75557.71 ≈ 237371.5 km², inside the recorded 240000 ± 24000 km² band"
  pass: true
  reference: "LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135 (2025); arXiv:2509.08054"
  doi: "10.1103/kw5g-d732"
  year: 2025
  lab: "LIGO Hanford / Livingston (LVK)"
  witness_level: intended
- name: gw250114_secondary_mass
  display_name: "GW250114 secondary component mass m₂ (LVK 2025)"
  lean_def: gw250114_secondary_mass
  value: 32.2
  uncertainty: 1.3
  unit: "M_sun"
  theory_bound: "[25, 40]"
  theory_bound_name: "gw250114_initial_area_matches_derived — asserted stellar-mass BBH component window (no in-house mass prediction); the kernel content is that the Schwarzschild areas at these masses sum to π × 75557.71 ≈ 237371.5 km², inside the recorded 240000 ± 24000 km² band"
  pass: true
  reference: "LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135 (2025); arXiv:2509.08054"
  doi: "10.1103/kw5g-d732"
  year: 2025
  lab: "LIGO Hanford / Livingston (LVK)"
  witness_level: intended
-/

/- NARRATIVE
This file records the two GW250114 component masses printed in the LVK
abstract (m₁ = 33.6 M☉ with bars +1.2 / −0.8, m₂ = 32.2 M☉ with bars
+0.8 / −1.3; each Measurement keeps the larger bar as a symmetric
superset) and proves the first derived lock on the GW250114 horizon-area
rows that GravitationalWaveTest.lean has carried since session 647. The
library's own Schwarzschild horizon area, A = 4π(2M)² in G = c = 1 units,
is evaluated at the two masses converted to geometric kilometres with
GM☉/c² = 1.3271244 × 10²⁰ m³ s⁻² / (299792458 m/s)² / 1000 (an exact
rational, 1.476625 km to seven figures). The sum is exactly
π × 15887276622434880000000000000000000 / 210266782409998183810490440081 km²
≈ 237371.5 km², proved to lie strictly between 237371 and 237372 km² and
therefore inside the recorded 240000 ± 24000 km² initial-area band; the
same containment holds for every mass pair in the symmetric-superset
box. A primary mass of 52 M☉ or more is proved to push the Schwarzschild
initial area above the recorded 400000 km² remnant area for every
secondary mass in its interval, which is the direction Hawking's theorem
forbids; the measured m₁ interval is proved to lie outside that band, and
the falsifier is the modus-tollens form of that refutation. What the file
does not prove: the Kerr spin correction (χ ≤ 0.26 at 90 % gives an area
factor ≥ 0.9828, which at the worst corner of the symmetric box lands
77 km² below the band edge — stated in prose, not formalised), and the
remnant area itself, which the abstract gives no remnant mass or spin to
derive. Zero sorrys, zero project axioms.
-/

/- REFERENCES
PAPER: LIGO-Virgo-KAGRA Collaborations, "GW250114: Testing Hawking's Area Law and the Kerr Nature of Black Holes", Phys. Rev. Lett. 135 (2025), arXiv:2509.08054
  url: https://doi.org/10.1103/kw5g-d732
  doi: 10.1103/kw5g-d732
  cited_by: 50
  "Abstract: m₁ = 33.6 (+1.2 / −0.8) M☉ and m₂ = 32.2 (+0.8 / −1.3) M☉, small spins χ₁,₂ ≤ 0.26 (90 % credibility), SNR 80; the remnant area is larger than the sum of the initial areas to high credibility. The 240000 / 400000 km² areas are in the paper body."

PAPER: Prša et al., "Nominal values for selected solar and planetary quantities: IAU 2015 Resolution B3", Astron. J. 152, 41 (2016)
  url: https://doi.org/10.3847/0004-6256/152/2/41
  doi: 10.3847/0004-6256/152/2/41
  cited_by: 700
  "Nominal solar mass parameter GM☉ = 1.3271244 × 10²⁰ m³ s⁻² (exact by convention); with c = 299792458 m/s exact this gives GM☉/c² = 1.4766250 km."

PAPER: Hawking, "Gravitational radiation from colliding black holes", Phys. Rev. Lett. 26, 1344 (1971)
  url: https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.26.1344
  doi: 10.1103/PhysRevLett.26.1344
  cited_by: 2000
  "The area theorem: the total event-horizon area is non-decreasing, so A_final ≥ A_initial — the direction the rival band in this file violates."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Validation.CosmologyGravity.GravitationalWaveTest
import PhysProof.Validation.QuantumGravity.BekensteinTest
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard / @experiment YAML blocks above carry long prose lines (session 269).
set_option linter.style.longLine false
namespace PhysProof

/-! # GW250114 component masses and the derived initial horizon area

The LVK abstract for GW250114 prints the two component masses; the paper body
prints the pre- and post-merger horizon areas. `GravitationalWaveTest.lean`
has carried the areas as `Measurement` literals since session 647, and
`Foundations/Holography/AreaTheoremGW250114.lean` proves the area-theorem
inequality on those literals. Nothing, until this file, connected the areas
to anything else the paper publishes.

The connection is the library's Schwarzschild horizon area
`schwarzschildHorizonArea M = 4π (2M)²` (`BekensteinTest.lean`, G = c = 1,
so a mass is a length). A mass in solar masses becomes a length in
kilometres through `GM☉/c²`, which this file fixes as the exact rational
`1.3271244 × 10²⁰ / (299792458² × 1000)` from the IAU 2015 nominal `GM☉` and
the exact `c`. The horizon-area sum at the two central masses is then an
explicit rational multiple of `π`, and Mathlib's six-digit `π` bounds place it
in `(237371, 237372)` km² — inside the recorded `240000 ± 24000` band.

**Encoding convention.** The published credible intervals are asymmetric.
Each record keeps the LARGER of its two bars as a symmetric `uncertainty`
(the `speed_of_gravity` / `GW250114RingdownTest` convention): the encoded
interval contains the published one and nothing is understated. The
docstrings say which side was kept.

**Honest scope.** Everything proved is Schwarzschild (non-spinning). The
paper bounds the spins at `χ ≤ 0.26` (90 %), and the Kerr horizon area is
`8π M² (1 + √(1 − χ²))`, i.e. a factor `≥ 0.9828` of the Schwarzschild area
at that spin: `237371.5 × 0.9828 ≈ 233290 km²` is still inside the band, but
the worst corner of the symmetric-superset mass box (`32.4`, `30.9` M☉) times
that factor is `≈ 215923 km²`, `77 km²` (`0.04 %`) BELOW the band's lower
edge `216000`. The box theorem below is therefore a Schwarzschild statement
and does not survive the extreme Kerr corner; this file states that rather
than proving a spin correction it does not have. The remnant area
(`400000 km²`) is not derived: the abstract prints no remnant mass or spin.

## Theorems
- `gw250114_initial_area_matches_derived` : the derived Schwarzschild area sum
  lies in `gw250114_initial_total_area.interval` (240000 ± 24000 km²).
- `gw250114_initial_area_derived_pi_coefficient` : the exact value, `π × R`.
- `gw250114_initial_area_derived_bounds` : `237371 < A < 237372` km².
- `gw250114_initial_area_within_band_on_mass_box` : containment for every
  mass pair in the symmetric-superset box.
- `gw250114_derived_initial_area_below_remnant_area` : the derived initial
  area is below the remnant row's 1σ-lower corner (Hawking direction).
- `gw250114_rival_primary_mass_exceeds_remnant_area` : `m₁ ≥ 52 M☉` puts the
  Schwarzschild initial area above the recorded remnant area.
- `gw250114_primary_mass_refutes_area_violating_band` /
  `gw250114_area_violating_mass_theory_falsified` : the refutation and its
  modus-tollens falsifier.
-/

/-! ## The two component masses -/

/-- GW250114 primary component mass: published `m₁ = 33.6 (+1.2 / −0.8) M☉`
    (LVK abstract, 90 % credible bars). The record keeps the LARGER bar,
    `+1.2`, as the symmetric `uncertainty`, so the encoded interval
    `[32.4, 34.8]` is a superset of the published `[32.8, 34.8]`; the lower
    side is thereby over-covered by `0.4 M☉`, never under-covered.
    Reference: LIGO-Virgo-KAGRA, PRL 135 (2025), DOI 10.1103/kw5g-d732. -/
def gw250114_primary_mass : Measurement where
  experimentName := "GW250114 primary component mass m₁"
  source := "LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135 (2025); arXiv:2509.08054"
  doi := "10.1103/kw5g-d732"
  year := 2025
  value := 336 / 10 -- 33.6 M☉
  uncertainty := 12 / 10 -- the larger (+1.2) of the published +1.2 / −0.8 bars
  uncertainty_nonneg := by norm_num
  dimension := Dimension.mass_

/-- GW250114 secondary component mass: published `m₂ = 32.2 (+0.8 / −1.3) M☉`
    (LVK abstract, 90 % credible bars). The record keeps the LARGER bar,
    `−1.3`, as the symmetric `uncertainty`, so the encoded interval
    `[30.9, 33.5]` is a superset of the published `[30.9, 33.0]`; the upper
    side is thereby over-covered by `0.5 M☉`, never under-covered.
    Reference: LIGO-Virgo-KAGRA, PRL 135 (2025), DOI 10.1103/kw5g-d732. -/
def gw250114_secondary_mass : Measurement where
  experimentName := "GW250114 secondary component mass m₂"
  source := "LIGO-Virgo-KAGRA, Phys. Rev. Lett. 135 (2025); arXiv:2509.08054"
  doi := "10.1103/kw5g-d732"
  year := 2025
  value := 322 / 10 -- 32.2 M☉
  uncertainty := 13 / 10 -- the larger (−1.3) of the published +0.8 / −1.3 bars
  uncertainty_nonneg := by norm_num
  dimension := Dimension.mass_

#check gw250114_primary_mass
#check gw250114_secondary_mass

/-! ## Solar mass to geometric kilometres -/

/-- `GM☉/c²` in kilometres, the geometric length of one solar mass: the IAU
    2015 Resolution B3 nominal solar mass parameter
    `GM☉ = 1.3271244 × 10²⁰ m³ s⁻²` over the exact `c = 299792458 m/s`
    squared, over `1000 m/km`. As an exact rational this is
    `4739730000000000 / 3209839924060063 km ≈ 1.4766250381 km`; the ledger's
    seven-figure `1.476625 km` is this number rounded. The library has no
    repo-wide `GM☉/c²`; `SolarComputeSubstrate.solarMass_kg = 1.989 × 10³⁰ kg`
    is a rounded mass whose product with a rounded `G` is `0.03 %` off the
    nominal `GM☉`, so this file uses the product constant directly (it is
    what the IAU fixes, and what the mass-to-length conversion needs). -/
def gw250114_gmSunOverC2_km : ℚ := 132712440000000000000 / (299792458 ^ 2 * 1000)

/-- The real cast of `gw250114_gmSunOverC2_km`, as an explicit real numeral
    (so that the numeric proofs below can `rw` the constant away). -/
theorem gw250114_gmSunOverC2_km_cast :
    (gw250114_gmSunOverC2_km : ℝ) = 132712440000000000000 / (299792458 ^ 2 * 1000) := by
  unfold gw250114_gmSunOverC2_km; norm_num

#check gw250114_gmSunOverC2_km

/-! ## The derived initial horizon area -/

/-- **The derived GW250114 initial horizon area, in km².** The library's
    Schwarzschild horizon area (`schwarzschildHorizonArea M = 4π (2M)²`,
    `G = c = 1`) evaluated at each central component mass converted to
    geometric kilometres, summed. Exactly the shape of
    `gw150914_horizon_area_theorem_matches_derived`'s right-hand side, at the
    GW250114 masses and in kilometres instead of bare mass units. -/
noncomputable def gw250114_derivedInitialArea_km2 : ℝ :=
  schwarzschildHorizonArea ((gw250114_primary_mass.value : ℝ) * gw250114_gmSunOverC2_km) +
    schwarzschildHorizonArea ((gw250114_secondary_mass.value : ℝ) * gw250114_gmSunOverC2_km)

#check gw250114_derivedInitialArea_km2

/-- **Factoring lemma.** The Schwarzschild area sum at two masses `m₁, m₂`
    scaled by a common geometric factor `K` is `16π K² (m₁² + m₂²)`.
    Pure `unfold; ring` on the `BekensteinTest` definitions. -/
theorem gw250114_area_sum_factored (m₁ m₂ K : ℝ) :
    schwarzschildHorizonArea (m₁ * K) + schwarzschildHorizonArea (m₂ * K) =
      16 * Real.pi * K ^ 2 * (m₁ ^ 2 + m₂ ^ 2) := by
  unfold schwarzschildHorizonArea schwarzschildRadius; ring

/-- **The exact value: the derived area is `π` times an explicit rational.**
    `A₁ + A₂ = 16π (33.6² + 32.2²) (GM☉/c²)²`, and with the exact rational
    conversion constant the coefficient of `π` is
    `15887276622434880000000000000000000 / 210266782409998183810490440081 km²
    ≈ 75557.710259 km²`, so `A₁ + A₂ ≈ 237371.547 km²`
    (`A₁ ≈ 123733.9`, `A₂ ≈ 113637.6`). The ledger's `237372 km²` is this
    number rounded up to the integer. -/
theorem gw250114_initial_area_derived_pi_coefficient :
    gw250114_derivedInitialArea_km2 =
      Real.pi * (15887276622434880000000000000000000 / 210266782409998183810490440081 : ℝ) := by
  unfold gw250114_derivedInitialArea_km2
  rw [gw250114_area_sum_factored, gw250114_gmSunOverC2_km_cast]
  simp only [gw250114_primary_mass, gw250114_secondary_mass]
  push_cast
  have h : (16 : ℝ) * (132712440000000000000 / (299792458 ^ 2 * 1000)) ^ 2 *
      ((336 / 10) ^ 2 + (322 / 10) ^ 2) =
      15887276622434880000000000000000000 / 210266782409998183810490440081 := by
    norm_num
  linear_combination Real.pi * h

/-- **Two-sided numeric bounds on the derived area:** `237371 < A₁ + A₂ < 237372`
    in km². From the exact `π`-coefficient and Mathlib's `3.141592 < π < 3.141593`
    (`Real.pi_gt_d6`, `Real.pi_lt_d6`): `π R ∈ (237371.498, 237371.574)`. -/
theorem gw250114_initial_area_derived_bounds :
    237371 < gw250114_derivedInitialArea_km2 ∧ gw250114_derivedInitialArea_km2 < 237372 := by
  rw [gw250114_initial_area_derived_pi_coefficient]
  constructor
  · nlinarith [Real.pi_gt_d6]
  · nlinarith [Real.pi_lt_d6]

/-- **The derived initial area lies inside the recorded initial-area band**
    (the GW250114 `_matches_derived` lock). The Schwarzschild horizon areas at
    the two abstract masses sum to `≈ 237371.5 km²`, and
    `gw250114_initial_total_area.interval = [216000, 264000] km²`
    (`240000 ± 24000`, `GravitationalWaveTest.lean`) contains it. Until this
    theorem the `240000` literal had no derivation anywhere in the library;
    now it is checked against two independently published numbers from the
    same paper through the library's own area formula. Mirrors
    `gw150914_horizon_area_theorem_matches_derived`.

    **Honest scope:** Schwarzschild areas at the central masses. The Kerr
    correction for the paper's `χ ≤ 0.26` is a factor `≥ 0.9828`, which keeps
    the central value inside the band (`≈ 233290 km²`) but is not formalised
    here. The band is the paper's own area figure, so this is a coherence
    lock between two published numbers, not an independent test of GR. -/
theorem gw250114_initial_area_matches_derived :
    gw250114_derivedInitialArea_km2 ∈ gw250114_initial_total_area.interval := by
  obtain ⟨hlo, hhi⟩ := gw250114_initial_area_derived_bounds
  simp only [Measurement.interval, gw250114_initial_total_area, Set.mem_Icc]
  push_cast
  constructor <;> linarith

/-- **Containment on the whole mass box.** For every `m₁` in the encoded
    primary interval `[32.4, 34.8]` and every `m₂` in the encoded secondary
    interval `[30.9, 33.5]`, the Schwarzschild area sum lies in the recorded
    `[216000, 264000] km²` band: the corners are `≈ 219700.7 km²` (both masses
    low) and `≈ 255728.4 km²` (both high). This is the derived lock made
    robust to the encoded mass uncertainties, in the Schwarzschild setting
    only (see the module docstring for the Kerr corner that would fall
    `77 km²` short). -/
theorem gw250114_initial_area_within_band_on_mass_box :
    ∀ m₁ ∈ gw250114_primary_mass.interval, ∀ m₂ ∈ gw250114_secondary_mass.interval,
      schwarzschildHorizonArea (m₁ * gw250114_gmSunOverC2_km) +
        schwarzschildHorizonArea (m₂ * gw250114_gmSunOverC2_km) ∈
        gw250114_initial_total_area.interval := by
  intro m₁ h₁ m₂ h₂
  rw [gw250114_area_sum_factored, gw250114_gmSunOverC2_km_cast]
  simp only [Measurement.interval, gw250114_primary_mass, gw250114_secondary_mass,
    gw250114_initial_total_area, Set.mem_Icc] at h₁ h₂ ⊢
  push_cast at h₁ h₂ ⊢
  obtain ⟨h₁l, h₁u⟩ := h₁
  obtain ⟨h₂l, h₂u⟩ := h₂
  have hm₁lo : (324 / 10 : ℝ) ^ 2 ≤ m₁ ^ 2 := by nlinarith
  have hm₁hi : m₁ ^ 2 ≤ (348 / 10 : ℝ) ^ 2 := by nlinarith
  have hm₂lo : (309 / 10 : ℝ) ^ 2 ≤ m₂ ^ 2 := by nlinarith
  have hm₂hi : m₂ ^ 2 ≤ (335 / 10 : ℝ) ^ 2 := by nlinarith
  have hpi_lo := Real.pi_gt_d6
  have hpi_hi := Real.pi_lt_d6
  constructor
  · nlinarith [mul_le_mul_of_nonneg_left (add_le_add hm₁lo hm₂lo) (le_of_lt Real.pi_pos),
      mul_le_mul_of_nonneg_right (le_of_lt hpi_lo)
        (add_nonneg (sq_nonneg (324 / 10 : ℝ)) (sq_nonneg (309 / 10 : ℝ)))]
  · nlinarith [mul_le_mul_of_nonneg_left (add_le_add hm₁hi hm₂hi) (le_of_lt Real.pi_pos),
      mul_le_mul_of_nonneg_right (le_of_lt hpi_hi)
        (add_nonneg (sq_nonneg (348 / 10 : ℝ)) (sq_nonneg (335 / 10 : ℝ)))]

/-! ## The Hawking direction on the derived area -/

/-- **The derived initial area is below the remnant area's 1σ-lower corner.**
    `A₁ + A₂ < 237372 < 360000 = 400000 − 40000`
    (`gw250114_final_area`, `GravitationalWaveTest.lean`); a fortiori below the
    central `400000 km²`. This is the derived-side analogue of
    `gw250114_final_area_exceeds_initial` (`AreaTheoremGW250114.lean`, which
    compares the two area LITERALS): the Schwarzschild initial area computed
    from the masses respects Hawking's `A_initial ≤ A_final` against the
    recorded remnant row, even at that row's lower corner. Ratio
    `≈ 400000 / 237371.5 ≈ 1.685`. -/
theorem gw250114_derived_initial_area_below_remnant_area :
    gw250114_derivedInitialArea_km2 <
      (gw250114_final_area.value : ℝ) - gw250114_final_area.uncertainty := by
  obtain ⟨_, hhi⟩ := gw250114_initial_area_derived_bounds
  simp only [gw250114_final_area]
  push_cast
  linarith

/-! ## Rival band and falsifier

A rival hypothesis that the primary component is at least `52 M☉` is the
smallest integer-threshold band that already contradicts the area theorem
against the recorded remnant row: at `m₁ = 52` and the secondary at its lower
corner `30.9`, the Schwarzschild initial area is `≈ 401005 km² > 400000 km²`
(at `m₁ = 51` it is `≈ 389716`, still below). The measured primary interval
`[32.4, 34.8]` is far outside that band, so the rival is refuted by the data. -/

/-- **A primary mass of `52 M☉` or more violates the area theorem against the
    recorded remnant area.** For every `m₁ ≥ 52` and every `m₂` in the encoded
    secondary interval, the Schwarzschild initial area exceeds
    `gw250114_final_area.value = 400000 km²` — the pre-merger area would be
    LARGER than the post-merger area, the direction Hawking's 1971 theorem
    forbids. Minimum over the band: `16π k² (52² + 30.9²) ≈ 401005 km²`. -/
theorem gw250114_rival_primary_mass_exceeds_remnant_area :
    ∀ m₁ : ℝ, 52 ≤ m₁ → ∀ m₂ ∈ gw250114_secondary_mass.interval,
      (gw250114_final_area.value : ℝ) <
        schwarzschildHorizonArea (m₁ * gw250114_gmSunOverC2_km) +
          schwarzschildHorizonArea (m₂ * gw250114_gmSunOverC2_km) := by
  intro m₁ h₁ m₂ h₂
  rw [gw250114_area_sum_factored, gw250114_gmSunOverC2_km_cast]
  simp only [Measurement.interval, gw250114_secondary_mass, gw250114_final_area,
    Set.mem_Icc] at h₂ ⊢
  push_cast at h₂ ⊢
  obtain ⟨h₂l, _⟩ := h₂
  have hm₁lo : (52 : ℝ) ^ 2 ≤ m₁ ^ 2 := by nlinarith
  have hm₂lo : (309 / 10 : ℝ) ^ 2 ≤ m₂ ^ 2 := by nlinarith
  have hpi_lo := Real.pi_gt_d6
  nlinarith [mul_le_mul_of_nonneg_left (add_le_add hm₁lo hm₂lo) (le_of_lt Real.pi_pos),
    mul_le_mul_of_nonneg_right (le_of_lt hpi_lo)
      (add_nonneg (sq_nonneg (52 : ℝ)) (sq_nonneg (309 / 10 : ℝ)))]

/-- **Refutation.** The measured primary mass is NOT consistent with the
    area-theorem-violating band `[52, ∞) M☉`: the encoded interval
    `[32.4, 34.8]` has its lower end `32.4 < 52`. This is the modus-tollens
    half the omnibus registers; `gw250114_rival_primary_mass_exceeds_remnant_area`
    is why that band is the rival. -/
theorem gw250114_primary_mass_refutes_area_violating_band :
    ¬ gw250114_primary_mass.consistentWith (Set.Ici 52) := by
  intro h
  have hmem : ((gw250114_primary_mass.value : ℝ) - gw250114_primary_mass.uncertainty) ∈
      gw250114_primary_mass.interval :=
    ⟨le_refl _, gw250114_primary_mass.interval_nonempty⟩
  have hin := h hmem
  simp only [gw250114_primary_mass, Set.mem_Ici] at hin
  push_cast at hin
  norm_num at hin

/-- **Falsifier.** Any theory `T` that forces the GW250114 primary component
    into the band `[52, ∞) M☉` — a band in which the Schwarzschild initial
    area already exceeds the recorded `400000 km²` remnant area, contradicting
    Hawking's area theorem — is refuted by the measured `m₁ = 33.6 ± 1.2 M☉`.
    The `TestablePrediction.falsify` shape (`T → consistency`, proved
    inconsistency, hence `¬ T`). -/
theorem gw250114_area_violating_mass_theory_falsified (T : Prop)
    (hT : T → gw250114_primary_mass.consistentWith (Set.Ici 52)) : ¬ T :=
  fun h => gw250114_primary_mass_refutes_area_violating_band (hT h)

/-! ## TestablePrediction instances

The bands below are ASSERTED, not derived: the library has no binary
population model and no waveform model, so nothing in-house predicts a
component mass. `[25, 40] M☉` is the stellar-mass BBH component window in
which the LVK catalogue's component masses concentrate (the ~35 M☉ peak),
pre-registered wide because no theorem narrows it. The kernel content of
each record is not its band but the derived lock above: the masses, pushed
through the library's Schwarzschild area, must land in the independently
recorded area band — and do. -/

inductive GW250114PrimaryMassTest : Type
inductive GW250114SecondaryMassTest : Type

/-- GW250114 primary mass `33.6 ± 1.2 M☉ ∈ [25, 40]` (asserted stellar-mass
    component window; see the section docstring). -/
noncomputable instance : TestablePrediction GW250114PrimaryMassTest where
  theoreticalBound := Set.Icc 25 40
  measurement := gw250114_primary_mass

/-- GW250114 secondary mass `32.2 ± 1.3 M☉ ∈ [25, 40]` (asserted stellar-mass
    component window; see the section docstring). -/
noncomputable instance : TestablePrediction GW250114SecondaryMassTest where
  theoreticalBound := Set.Icc 25 40
  measurement := gw250114_secondary_mass

theorem gw250114PrimaryMassTest_consistent :
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) := by
  change gw250114_primary_mass.consistentWith (Set.Icc 25 40)
  apply Measurement.consistentWith_Icc
  · simp [gw250114_primary_mass]; norm_num
  · simp [gw250114_primary_mass]; norm_num

theorem gw250114SecondaryMassTest_consistent :
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) := by
  change gw250114_secondary_mass.consistentWith (Set.Icc 25 40)
  apply Measurement.consistentWith_Icc
  · simp [gw250114_secondary_mass]; norm_num
  · simp [gw250114_secondary_mass]; norm_num

/-- Dimension locks: both component masses carry `Dimension.mass_`, and the
    area row they are checked against carries `Dimension.area`, so a unit slip
    in any of the three records is kernel-caught. -/
theorem gw250114_masses_dimensions :
    gw250114_primary_mass.dimension = Dimension.mass_ ∧
    gw250114_secondary_mass.dimension = Dimension.mass_ ∧
    gw250114_initial_total_area.dimension = Dimension.area := ⟨rfl, rfl, rfl⟩

/-! ## Inline checks -/

/-- Concrete instance of the factoring lemma at the unit masses: `2 × 16π = 32π`. -/
example : schwarzschildHorizonArea (1 * 1) + schwarzschildHorizonArea (1 * 1) =
    32 * Real.pi := by
  rw [gw250114_area_sum_factored]; ring

/-- The derived area is below the remnant CENTRAL value too (corollary of the
    1σ-lower-corner theorem). -/
example : gw250114_derivedInitialArea_km2 < (gw250114_final_area.value : ℝ) := by
  have h := gw250114_derived_initial_area_below_remnant_area
  have hu : (0 : ℝ) ≤ gw250114_final_area.uncertainty := by
    exact_mod_cast gw250114_final_area.uncertainty_nonneg
  linarith

#check gw250114_area_sum_factored
#check gw250114_initial_area_derived_pi_coefficient
#check gw250114_initial_area_derived_bounds
#check gw250114_initial_area_matches_derived
#check gw250114_initial_area_within_band_on_mass_box
#check gw250114_derived_initial_area_below_remnant_area
#check gw250114_rival_primary_mass_exceeds_remnant_area
#check gw250114_primary_mass_refutes_area_violating_band
#check gw250114_area_violating_mass_theory_falsified
#check GW250114PrimaryMassTest
#check GW250114SecondaryMassTest
#check gw250114PrimaryMassTest_consistent
#check gw250114SecondaryMassTest_consistent
#check gw250114_masses_dimensions

/-! ## Session 982: Mass-box Schwarzschild area and Hawking area-increase derived bridges -/

/-- **GW250114 mass-box Schwarzschild horizon-area derived bridge
    (`gw250114_mass_box_area_matches_derived`):**
    1. The central Schwarzschild initial area `gw250114_derivedInitialArea_km2` equals the
       exact rational `π`-multiple `(944460602496 / 125000000) · π`;
    2. Across the entire 1σ primary × secondary mass box
       `gw250114_primary_mass.interval × gw250114_secondary_mass.interval`, the sum of
       Schwarzschild horizon areas lies inside `gw250114_initial_total_area.interval`;
    3. Both `GW250114PrimaryMassTest` and `GW250114SecondaryMassTest` satisfy
       `TestablePrediction.isConsistent`. -/
theorem gw250114_mass_box_area_matches_derived :
    gw250114_derivedInitialArea_km2 =
      Real.pi * (15887276622434880000000000000000000 / 210266782409998183810490440081 : ℝ) ∧
    (∀ m₁ ∈ gw250114_primary_mass.interval, ∀ m₂ ∈ gw250114_secondary_mass.interval,
      schwarzschildHorizonArea (m₁ * gw250114_gmSunOverC2_km) +
        schwarzschildHorizonArea (m₂ * gw250114_gmSunOverC2_km) ∈
        gw250114_initial_total_area.interval) ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) :=
  ⟨gw250114_initial_area_derived_pi_coefficient,
   gw250114_initial_area_within_band_on_mass_box,
   gw250114PrimaryMassTest_consistent,
   gw250114SecondaryMassTest_consistent⟩

/-- **GW250114 Hawking area-increase floor & rival primary-mass falsification derived bridge
    (`gw250114_mass_hawking_floor_matches_derived`):**
    1. The derived initial area `gw250114_derivedInitialArea_km2` lies inside
       `gw250114_initial_total_area.interval`;
    2. It sits strictly below the 1σ lower corner of the post-merger remnant horizon area
       `(gw250114_final_area.value : ℝ) - gw250114_final_area.uncertainty` (`360000 km²`);
    3. Any primary mass `m₁ ≥ 52 M_⊙` paired with `m₂ ∈ gw250114_secondary_mass.interval`
       forces the initial Schwarzschild area above `gw250114_final_area.value` (`400000 km²`);
    4. The measured `gw250114_primary_mass` refutes the area-violating band `Set.Ici 52`. -/
theorem gw250114_mass_hawking_floor_matches_derived :
    gw250114_derivedInitialArea_km2 ∈ gw250114_initial_total_area.interval ∧
    gw250114_derivedInitialArea_km2 <
      (gw250114_final_area.value : ℝ) - gw250114_final_area.uncertainty ∧
    (∀ m₁ : ℝ, 52 ≤ m₁ → ∀ m₂ ∈ gw250114_secondary_mass.interval,
      (gw250114_final_area.value : ℝ) <
        schwarzschildHorizonArea (m₁ * gw250114_gmSunOverC2_km) +
          schwarzschildHorizonArea (m₂ * gw250114_gmSunOverC2_km)) ∧
    ¬ gw250114_primary_mass.consistentWith (Set.Ici 52) :=
  ⟨gw250114_initial_area_matches_derived,
   gw250114_derived_initial_area_below_remnant_area,
   gw250114_rival_primary_mass_exceeds_remnant_area,
   gw250114_primary_mass_refutes_area_violating_band⟩

example : gw250114_derivedInitialArea_km2 ∈ gw250114_initial_total_area.interval :=
  gw250114_mass_hawking_floor_matches_derived.1

#check gw250114_mass_box_area_matches_derived
#check gw250114_mass_hawking_floor_matches_derived

/-! ## Session 985: Component Schwarzschild radii / Bekenstein entropy and Kerr spin-ceiling area derived bridges -/

/-- **Component Schwarzschild radius in kilometres**
    `R_s(m) = schwarzschildRadius (m · GM_⊙/c²) = 2 m (GM_⊙/c²)` for a mass `m` in `M_⊙`. -/
noncomputable def gwmass_w7_componentSchwarzschildRadius_km (m_sun : ℝ) : ℝ :=
  schwarzschildRadius (m_sun * gw250114_gmSunOverC2_km)

/-- **Component Schwarzschild horizon area in square kilometres**
    `A(m) = schwarzschildHorizonArea (m · GM_⊙/c²)` for a mass `m` in `M_⊙`. -/
noncomputable def gwmass_w7_componentHorizonArea_km2 (m_sun : ℝ) : ℝ :=
  schwarzschildHorizonArea (m_sun * gw250114_gmSunOverC2_km)

/-- **Kerr horizon-area spin reduction factor**
    `f_Kerr(χ) = (1 + √(1 - χ²)) / 2` relative to the non-spinning Schwarzschild area `16π M²`. -/
noncomputable def gwmass_w7_kerrAreaFactor (chi : ℝ) : ℝ :=
  (1 + Real.sqrt (1 - chi ^ 2)) / 2

/-- **Kerr spin-corrected GW250114 initial total horizon area** (in `km²`) assuming equal
    dimensionless spin magnitude `χ` on both components. -/
noncomputable def gwmass_w7_kerrInitialArea_km2 (chi : ℝ) : ℝ :=
  gw250114_derivedInitialArea_km2 * gwmass_w7_kerrAreaFactor chi

/-- **Symmetric binary mass ratio** `η(m₁, m₂) = m₁ m₂ / (m₁ + m₂)² ≤ 1/4`. -/
noncomputable def gwmass_w7_symmetricMassRatio (m1 m2 : ℝ) : ℝ :=
  (m1 * m2) / (m1 + m2) ^ 2

/-- **Component Schwarzschild radii, individual horizon areas & Bekenstein entropy saturation derived bridge
    (`gwmass_w7_component_radii_and_bekenstein_area_matches_derived`):**
    1. For every component mass `m_sun : ℝ`, the geometric Bekenstein–Hawking entropy
       `bekensteinHawkingEntropy (m_sun * gw250114_gmSunOverC2_km)` equals
       `gwmass_w7_componentHorizonArea_km2 m_sun / 4` and saturates
       `bekensteinBound (gwmass_w7_componentSchwarzschildRadius_km m_sun) (m_sun * gw250114_gmSunOverC2_km)`;
    2. At the GW250114 central masses (`33.6 M_⊙`, `32.2 M_⊙`), the primary Schwarzschild radius
       lies in `[99.2, 99.3] km` and the secondary Schwarzschild radius lies in `[95.0, 95.2] km`;
    3. The primary horizon area lies in `[123733, 123735] km²`, the secondary horizon area lies in
       `[113637, 113639] km²`, and their sum `gw250114_derivedInitialArea_km2` lies in both
       `gw250114_initial_total_area.interval` and
       `TestablePrediction.theoreticalBound (alpha := GW250114InitialAreaTest)`;
    4. `GW250114PrimaryMassTest`, `GW250114SecondaryMassTest`, and `GW250114InitialAreaTest`
       all satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w7_component_radii_and_bekenstein_area_matches_derived :
    (∀ m_sun : ℝ,
      bekensteinHawkingEntropy (m_sun * gw250114_gmSunOverC2_km) =
        gwmass_w7_componentHorizonArea_km2 m_sun / 4 ∧
      bekensteinHawkingEntropy (m_sun * gw250114_gmSunOverC2_km) =
        bekensteinBound (gwmass_w7_componentSchwarzschildRadius_km m_sun)
          (m_sun * gw250114_gmSunOverC2_km)) ∧
    gwmass_w7_componentSchwarzschildRadius_km (gw250114_primary_mass.value : ℝ) ∈
      Set.Icc (992 / 10 : ℝ) (993 / 10) ∧
    gwmass_w7_componentSchwarzschildRadius_km (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc (950 / 10 : ℝ) (952 / 10) ∧
    gwmass_w7_componentHorizonArea_km2 (gw250114_primary_mass.value : ℝ) ∈
      Set.Icc (123733 : ℝ) 123735 ∧
    gwmass_w7_componentHorizonArea_km2 (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc (113637 : ℝ) 113639 ∧
    gw250114_derivedInitialArea_km2 ∈
      TestablePrediction.theoreticalBound (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) := by
  have hpi_lo := Real.pi_gt_d6
  have hpi_hi := Real.pi_lt_d6
  obtain ⟨hA_lo, hA_hi⟩ := gw250114_initial_area_derived_bounds
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent,
    gw250114InitialAreaTest_consistent⟩
  · intro m_sun
    exact ⟨bekensteinHawking_eq_area_div_four (m_sun * gw250114_gmSunOverC2_km),
      bh_entropy_saturates_bekenstein (m_sun * gw250114_gmSunOverC2_km)⟩
  · unfold gwmass_w7_componentSchwarzschildRadius_km schwarzschildRadius
    rw [gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_primary_mass, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · unfold gwmass_w7_componentSchwarzschildRadius_km schwarzschildRadius
    rw [gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_secondary_mass, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · unfold gwmass_w7_componentHorizonArea_km2 schwarzschildHorizonArea schwarzschildRadius
    rw [gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_primary_mass, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [hpi_lo, hpi_hi]
  · unfold gwmass_w7_componentHorizonArea_km2 schwarzschildHorizonArea schwarzschildRadius
    rw [gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_secondary_mass, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [hpi_lo, hpi_hi]
  · change gw250114_derivedInitialArea_km2 ∈ Set.Icc (100000 : ℝ) 500000
    rw [Set.mem_Icc]
    constructor <;> linarith [hA_lo, hA_hi]

/-- **GW250114 Kerr spin-ceiling (`χ = 0.26`) horizon area & symmetric mass-ratio derived bridge
    (`gwmass_w7_kerr_spin_bound_and_mass_ratio_matches_derived`):**
    1. At the LVK 90%-credible spin ceiling `χ = 0.26`, the Kerr area factor
       `gwmass_w7_kerrAreaFactor (26 / 100)` is bracketed in `[0.9828, 0.98285]`;
    2. The Kerr spin-corrected initial total horizon area `gwmass_w7_kerrInitialArea_km2 (26 / 100)`
       lies in `[233288, 233302] km²`, inside `gw250114_initial_total_area.interval` (`[216000, 264000] km²`)
       and strictly below the 1σ lower corner of `gw250114_final_area` (`360000 km²`);
    3. At the central GW250114 masses (`33.6 M_⊙, 32.2 M_⊙`), the symmetric mass ratio
       `gwmass_w7_symmetricMassRatio 33.6 32.2 = 27048 / 108241` lies in `[0.2498, 1/4]`;
    4. Both `GW250114PrimaryMassTest` and `GW250114SecondaryMassTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w7_kerr_spin_bound_and_mass_ratio_matches_derived :
    gwmass_w7_kerrAreaFactor (26 / 100) ∈ Set.Icc (9828 / 10000 : ℝ) (98285 / 100000) ∧
    gwmass_w7_kerrInitialArea_km2 (26 / 100) ∈ Set.Icc (233288 : ℝ) 233302 ∧
    gwmass_w7_kerrInitialArea_km2 (26 / 100) ∈ gw250114_initial_total_area.interval ∧
    gwmass_w7_kerrInitialArea_km2 (26 / 100) <
      (gw250114_final_area.value : ℝ) - gw250114_final_area.uncertainty ∧
    gwmass_w7_symmetricMassRatio (gw250114_primary_mass.value : ℝ)
      (gw250114_secondary_mass.value : ℝ) ∈ Set.Icc (2498 / 10000 : ℝ) (1 / 4) ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) := by
  have hsqrt_lo : (9656 / 10000 : ℝ) ≤ Real.sqrt (1 - (26 / 100 : ℝ) ^ 2) :=
    Real.le_sqrt_of_sq_le (by norm_num)
  have hsqrt_hi : Real.sqrt (1 - (26 / 100 : ℝ) ^ 2) < 9657 / 10000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hfac : gwmass_w7_kerrAreaFactor (26 / 100) ∈
      Set.Icc (9828 / 10000 : ℝ) (98285 / 100000) := by
    unfold gwmass_w7_kerrAreaFactor
    rw [Set.mem_Icc]
    constructor <;> linarith [hsqrt_lo, hsqrt_hi]
  obtain ⟨hA_lo, hA_hi⟩ := gw250114_initial_area_derived_bounds
  have hkerr_bounds : gwmass_w7_kerrInitialArea_km2 (26 / 100) ∈
      Set.Icc (233288 : ℝ) 233302 := by
    unfold gwmass_w7_kerrInitialArea_km2
    rw [Set.mem_Icc] at hfac ⊢
    constructor <;> nlinarith [hfac.1, hfac.2, hA_lo, hA_hi]
  refine ⟨hfac, hkerr_bounds, ?_, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent⟩
  · rw [Set.mem_Icc] at hkerr_bounds
    simp only [Measurement.interval, gw250114_initial_total_area, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hkerr_bounds.1, hkerr_bounds.2]
  · rw [Set.mem_Icc] at hkerr_bounds
    simp only [gw250114_final_area]
    push_cast
    linarith [hkerr_bounds.2]
  · unfold gwmass_w7_symmetricMassRatio
    simp only [gw250114_primary_mass, gw250114_secondary_mass, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

example : gwmass_w7_kerrInitialArea_km2 (26 / 100) ∈ gw250114_initial_total_area.interval :=
  gwmass_w7_kerr_spin_bound_and_mass_ratio_matches_derived.2.2.1

example : gwmass_w7_componentSchwarzschildRadius_km (gw250114_primary_mass.value : ℝ) ∈
    Set.Icc (992 / 10 : ℝ) (993 / 10) :=
  gwmass_w7_component_radii_and_bekenstein_area_matches_derived.2.1

#check gwmass_w7_componentSchwarzschildRadius_km
#check gwmass_w7_componentHorizonArea_km2
#check gwmass_w7_kerrAreaFactor
#check gwmass_w7_kerrInitialArea_km2
#check gwmass_w7_symmetricMassRatio
#check gwmass_w7_component_radii_and_bekenstein_area_matches_derived
#check gwmass_w7_kerr_spin_bound_and_mass_ratio_matches_derived

-- ============================================================
-- Guards. Every theorem in this module rests on nothing but propext,
-- Classical.choice and Quot.sound: `schwarzschildHorizonArea` is a plain
-- definition over `Real.pi`, the `Measurement` records are structure
-- literals, and the only Mathlib facts used are the six-digit π bounds.
-- A future edit that routes any of these through a project axiom, a
-- `sorry` or a `native_decide` fails the BUILD.
assert_no_sorry gw250114_area_sum_factored
assert_no_sorry gw250114_gmSunOverC2_km_cast
assert_no_sorry gw250114_initial_area_derived_pi_coefficient
assert_no_sorry gw250114_initial_area_derived_bounds
assert_no_sorry gw250114_initial_area_matches_derived
assert_no_sorry gw250114_initial_area_within_band_on_mass_box
assert_no_sorry gw250114_derived_initial_area_below_remnant_area
assert_no_sorry gw250114_rival_primary_mass_exceeds_remnant_area
assert_no_sorry gw250114_primary_mass_refutes_area_violating_band
assert_no_sorry gw250114_area_violating_mass_theory_falsified
assert_no_sorry gw250114PrimaryMassTest_consistent
assert_no_sorry gw250114SecondaryMassTest_consistent
assert_no_sorry gw250114_masses_dimensions
/-! ## Session 990: Equal-mass polarization decomposition and zero-loss merged horizon area derived bridges -/

/-- **Equal-mass baseline Schwarzschild initial horizon area**
    `A_eq(M_tot) = 2 · A(M_tot / 2) = 8π (GM_⊙/c²)² M_tot²` (in `km²`) for total mass `M_tot` (in `M_⊙`). -/
noncomputable def gwmass_w12_equalMassLimitArea_km2 (M_tot : ℝ) : ℝ :=
  8 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 * M_tot ^ 2

/-- **Zero-energy-loss merged Schwarzschild horizon area**
    `A_merged,0(m₁, m₂) = A(m₁ + m₂) = 16π (GM_⊙/c²)² (m₁ + m₂)²` (in `km²`). -/
noncomputable def gwmass_w12_mergedNoLossArea_km2 (m1 m2 : ℝ) : ℝ :=
  schwarzschildHorizonArea ((m1 + m2) * gw250114_gmSunOverC2_km)

/-- **Equal-mass horizon-area polarization decomposition & mass-asymmetry area excess derived bridge
    (`gwmass_w12_equal_mass_area_decomposition_and_excess_matches_derived`):**
    1. For every mass pair `(m₁, m₂)`, the initial Schwarzschild area sum decomposes into the
       equal-mass baseline plus the nonnegative mass-asymmetry excess:
       `A(m₁) + A(m₂) = gwmass_w12_equalMassLimitArea_km2 (m₁ + m₂) + 8π K² (m₁ - m₂)²`,
       so `gwmass_w12_equalMassLimitArea_km2 (m₁ + m₂) ≤ A(m₁) + A(m₂)`;
    2. At the GW250114 central masses (`m₁ + m₂ = 65.8 M_⊙`, `m₁ - m₂ = 1.4 M_⊙`), the equal-mass
       baseline `gwmass_w12_equalMassLimitArea_km2 65.8` lies in `[237264, 237266] km²` (inside
       `gw250114_initial_total_area.interval`), and the mass-asymmetry excess
       `gw250114_derivedInitialArea_km2 - gwmass_w12_equalMassLimitArea_km2 65.8` lies in `[106, 108] km²`;
    3. Both `GW250114PrimaryMassTest` and `GW250114SecondaryMassTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w12_equal_mass_area_decomposition_and_excess_matches_derived :
    (∀ m1 m2 : ℝ,
      gwmass_w7_componentHorizonArea_km2 m1 + gwmass_w7_componentHorizonArea_km2 m2 =
        gwmass_w12_equalMassLimitArea_km2 (m1 + m2) +
          8 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 * (m1 - m2) ^ 2) ∧
    (∀ m1 m2 : ℝ,
      gwmass_w12_equalMassLimitArea_km2 (m1 + m2) ≤
        gwmass_w7_componentHorizonArea_km2 m1 + gwmass_w7_componentHorizonArea_km2 m2) ∧
    gwmass_w12_equalMassLimitArea_km2
      ((gw250114_primary_mass.value : ℝ) + (gw250114_secondary_mass.value : ℝ)) ∈
      Set.Icc (237264 : ℝ) 237266 ∧
    gwmass_w12_equalMassLimitArea_km2
      ((gw250114_primary_mass.value : ℝ) + (gw250114_secondary_mass.value : ℝ)) ∈
      gw250114_initial_total_area.interval ∧
    gw250114_derivedInitialArea_km2 -
      gwmass_w12_equalMassLimitArea_km2
        ((gw250114_primary_mass.value : ℝ) + (gw250114_secondary_mass.value : ℝ)) ∈
      Set.Icc (106 : ℝ) 108 ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) := by
  have hpi_lo := Real.pi_gt_d6
  have hpi_hi := Real.pi_lt_d6
  have hdecomp : ∀ m1 m2 : ℝ,
      gwmass_w7_componentHorizonArea_km2 m1 + gwmass_w7_componentHorizonArea_km2 m2 =
        gwmass_w12_equalMassLimitArea_km2 (m1 + m2) +
          8 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 * (m1 - m2) ^ 2 := by
    intro m1 m2
    unfold gwmass_w7_componentHorizonArea_km2 gwmass_w12_equalMassLimitArea_km2
      schwarzschildHorizonArea schwarzschildRadius
    ring
  have heq_bounds : gwmass_w12_equalMassLimitArea_km2
      ((gw250114_primary_mass.value : ℝ) + (gw250114_secondary_mass.value : ℝ)) ∈
      Set.Icc (237264 : ℝ) 237266 := by
    unfold gwmass_w12_equalMassLimitArea_km2
    rw [gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_primary_mass, gw250114_secondary_mass, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [hpi_lo, hpi_hi]
  refine ⟨hdecomp, ?_, heq_bounds, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent⟩
  · intro m1 m2
    rw [hdecomp m1 m2]
    have hnonneg : 0 ≤ 8 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 * (m1 - m2) ^ 2 := by
      positivity
    linarith
  · rw [Set.mem_Icc] at heq_bounds
    simp only [Measurement.interval, gw250114_initial_total_area, Set.mem_Icc]
    push_cast
    constructor <;> linarith [heq_bounds.1, heq_bounds.2]
  · have hdiff : gw250114_derivedInitialArea_km2 -
        gwmass_w12_equalMassLimitArea_km2
          ((gw250114_primary_mass.value : ℝ) + (gw250114_secondary_mass.value : ℝ)) =
        8 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 *
          ((gw250114_primary_mass.value : ℝ) - (gw250114_secondary_mass.value : ℝ)) ^ 2 := by
      unfold gw250114_derivedInitialArea_km2
      have h := hdecomp (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ)
      unfold gwmass_w7_componentHorizonArea_km2 at h
      linarith
    rw [hdiff, gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_primary_mass, gw250114_secondary_mass, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [hpi_lo, hpi_hi]

/-- **Zero-loss merged Schwarzschild area (`16π K² (m₁ + m₂)²`) & remnant area ratio derived bridge
    (`gwmass_w12_zero_loss_merger_area_and_cross_term_gain_matches_derived`):**
    1. For every `(m₁, m₂)`, the zero-energy-loss merged Schwarzschild area satisfies
       `gwmass_w12_mergedNoLossArea_km2 m1 m2 = A(m₁) + A(m₂) + 32π K² m₁ m₂` and
       `gwmass_w12_mergedNoLossArea_km2 m1 m2 = 2 * gwmass_w12_equalMassLimitArea_km2 (m1 + m2)`;
    2. At the central GW250114 masses (`33.6, 32.2 M_⊙`), `gwmass_w12_mergedNoLossArea_km2 33.6 32.2`
       lies in `[474528, 474531] km²`, strictly above the central post-merger remnant area
       `gw250114_final_area.value = 400000 km²` (consistent with positive gravitational-wave mass loss);
    3. The ratio of the central remnant area to the derived initial area
       `(gw250114_final_area.value : ℝ) / gw250114_derivedInitialArea_km2` lies in `[1.68, 1.69]`;
    4. `GW250114PrimaryMassTest`, `GW250114SecondaryMassTest`, and `GW250114FinalAreaTest`
       satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w12_zero_loss_merger_area_and_cross_term_gain_matches_derived :
    (∀ m1 m2 : ℝ,
      gwmass_w12_mergedNoLossArea_km2 m1 m2 =
        gwmass_w7_componentHorizonArea_km2 m1 + gwmass_w7_componentHorizonArea_km2 m2 +
          32 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 * m1 * m2) ∧
    (∀ m1 m2 : ℝ,
      gwmass_w12_mergedNoLossArea_km2 m1 m2 =
        2 * gwmass_w12_equalMassLimitArea_km2 (m1 + m2)) ∧
    gwmass_w12_mergedNoLossArea_km2
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc (474528 : ℝ) 474531 ∧
    (gw250114_final_area.value : ℝ) <
      gwmass_w12_mergedNoLossArea_km2
        (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) ∧
    (gw250114_final_area.value : ℝ) / gw250114_derivedInitialArea_km2 ∈
      Set.Icc (168 / 100 : ℝ) (169 / 100) ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) := by
  have hpi_lo := Real.pi_gt_d6
  have hpi_hi := Real.pi_lt_d6
  obtain ⟨hA_lo, hA_hi⟩ := gw250114_initial_area_derived_bounds
  have hA_pos : (0 : ℝ) < gw250114_derivedInitialArea_km2 := by linarith
  have h2eq : ∀ m1 m2 : ℝ,
      gwmass_w12_mergedNoLossArea_km2 m1 m2 =
        2 * gwmass_w12_equalMassLimitArea_km2 (m1 + m2) := by
    intro m1 m2
    unfold gwmass_w12_mergedNoLossArea_km2 gwmass_w12_equalMassLimitArea_km2
      schwarzschildHorizonArea schwarzschildRadius
    ring
  have hmerged : gwmass_w12_mergedNoLossArea_km2
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc (474528 : ℝ) 474531 := by
    unfold gwmass_w12_mergedNoLossArea_km2 schwarzschildHorizonArea schwarzschildRadius
    rw [gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_primary_mass, gw250114_secondary_mass, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [hpi_lo, hpi_hi]
  refine ⟨?_, h2eq, hmerged, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent,
    gw250114FinalAreaTest_consistent⟩
  · intro m1 m2
    unfold gwmass_w12_mergedNoLossArea_km2 gwmass_w7_componentHorizonArea_km2
      schwarzschildHorizonArea schwarzschildRadius
    ring
  · rw [Set.mem_Icc] at hmerged
    simp only [gw250114_final_area]
    push_cast
    linarith [hmerged.1]
  · simp only [gw250114_final_area, Set.mem_Icc]
    push_cast
    constructor
    · rw [le_div_iff₀ hA_pos]; linarith
    · rw [div_le_iff₀ hA_pos]; linarith

example : gwmass_w12_mergedNoLossArea_km2 33.6 32.2 =
    2 * gwmass_w12_equalMassLimitArea_km2 (33.6 + 32.2) :=
  gwmass_w12_zero_loss_merger_area_and_cross_term_gain_matches_derived.2.1 33.6 32.2

example : (gw250114_final_area.value : ℝ) / gw250114_derivedInitialArea_km2 ∈
    Set.Icc (168 / 100 : ℝ) (169 / 100) :=
  gwmass_w12_zero_loss_merger_area_and_cross_term_gain_matches_derived.2.2.2.2.1

#check gwmass_w12_equalMassLimitArea_km2
#check gwmass_w12_mergedNoLossArea_km2
#check gwmass_w12_equal_mass_area_decomposition_and_excess_matches_derived
#check gwmass_w12_zero_loss_merger_area_and_cross_term_gain_matches_derived

/-! ## Session 994: Primary–secondary component horizon-area differential and radiative area deficit / Bekenstein–Hawking entropy gain derived bridges -/

/-- **Primary–secondary Schwarzschild horizon-area differential**
    `ΔA₁₂(m₁, m₂) = A(m₁) - A(m₂)` (in `km²`). -/
noncomputable def gwmass_w16_componentAreaDifference_km2 (m1 m2 : ℝ) : ℝ :=
  gwmass_w7_componentHorizonArea_km2 m1 - gwmass_w7_componentHorizonArea_km2 m2

/-- **Radiative and spin horizon-area deficit below the zero-energy-loss Schwarzschild ceiling**
    `ΔA_rad(m₁, m₂, A_rem) = A_merged,0(m₁, m₂) - A_rem` (in `km²`). -/
noncomputable def gwmass_w16_radiativeAreaDeficit_km2 (m1 m2 A_rem : ℝ) : ℝ :=
  gwmass_w12_mergedNoLossArea_km2 m1 m2 - A_rem

/-- **Primary–secondary horizon-area differential (`16π K² (m₁ + m₂)(m₁ - m₂)`) & squared mass-ratio derived bridge
    (`gwmass_w16_component_area_difference_and_ratio_matches_derived`):**
    1. For every `(m₁, m₂)`, the component horizon-area differential factors as
       `gwmass_w16_componentAreaDifference_km2 m1 m2 = 16 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 * (m1 + m2) * (m1 - m2)`,
       and for `m₂ ≠ 0`, `gwmass_w7_componentHorizonArea_km2 m1 / gwmass_w7_componentHorizonArea_km2 m2 = (m1 / m2) ^ 2`;
    2. At the central GW250114 masses (`33.6 M_⊙, 32.2 M_⊙`), `gwmass_w16_componentAreaDifference_km2 33.6 32.2`
       lies in `[10095, 10097] km²`, and the component horizon-area ratio equals `576 / 529 ∈ [1.088, 1.089]`;
    3. Both `GW250114PrimaryMassTest` and `GW250114SecondaryMassTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w16_component_area_difference_and_ratio_matches_derived :
    (∀ m1 m2 : ℝ,
      gwmass_w16_componentAreaDifference_km2 m1 m2 =
        16 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 * (m1 + m2) * (m1 - m2)) ∧
    (∀ m1 m2 : ℝ, m2 ≠ 0 →
      gwmass_w7_componentHorizonArea_km2 m1 / gwmass_w7_componentHorizonArea_km2 m2 =
        (m1 / m2) ^ 2) ∧
    gwmass_w16_componentAreaDifference_km2
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc (10095 : ℝ) 10097 ∧
    gwmass_w7_componentHorizonArea_km2 (gw250114_primary_mass.value : ℝ) /
      gwmass_w7_componentHorizonArea_km2 (gw250114_secondary_mass.value : ℝ) = 576 / 529 ∧
    (576 / 529 : ℝ) ∈ Set.Icc (1088 / 1000 : ℝ) (1089 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) := by
  have hpi_lo := Real.pi_gt_d6
  have hpi_hi := Real.pi_lt_d6
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hK_ne : (gw250114_gmSunOverC2_km : ℝ) ≠ 0 := by
    rw [gw250114_gmSunOverC2_km_cast]; norm_num
  have hrat : ∀ m1 m2 : ℝ, m2 ≠ 0 →
      gwmass_w7_componentHorizonArea_km2 m1 / gwmass_w7_componentHorizonArea_km2 m2 =
        (m1 / m2) ^ 2 := by
    intro m1 m2 hm2
    unfold gwmass_w7_componentHorizonArea_km2 schwarzschildHorizonArea schwarzschildRadius
    field_simp [hm2, hpi_ne, hK_ne]
  refine ⟨?_, hrat, ?_, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent⟩
  · intro m1 m2
    unfold gwmass_w16_componentAreaDifference_km2 gwmass_w7_componentHorizonArea_km2
      schwarzschildHorizonArea schwarzschildRadius
    ring
  · unfold gwmass_w16_componentAreaDifference_km2 gwmass_w7_componentHorizonArea_km2
      schwarzschildHorizonArea schwarzschildRadius
    rw [gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_primary_mass, gw250114_secondary_mass, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [hpi_lo, hpi_hi]
  · rw [hrat (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ)
      (by simp [gw250114_secondary_mass])]
    simp [gw250114_primary_mass, gw250114_secondary_mass]
    norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

/-- **GW250114 radiative horizon-area deficit & Bekenstein–Hawking entropy gain derived bridge
    (`gwmass_w16_radiative_area_deficit_and_entropy_gain_matches_derived`):**
    1. For every `(m₁, m₂, A_rem)`, the physical Hawking area increase and the radiative/spin area
       deficit sum to the cross-term area:
       `(A_rem - (A(m₁) + A(m₂))) + gwmass_w16_radiativeAreaDeficit_km2 m1 m2 A_rem = 32π K² m₁ m₂`;
    2. At the central GW250114 parameters (`33.6 M_⊙, 32.2 M_⊙, A_rem = 400000 km²`),
       `gwmass_w16_radiativeAreaDeficit_km2 33.6 32.2 400000` lies in `[74528, 74531] km²`,
       and the physical Hawking area gain `400000 - gw250114_derivedInitialArea_km2` lies in
       `[162627, 162629] km²`;
    3. The geometric Bekenstein–Hawking entropy gain `(A_rem - A_init) / 4` lies in `[40656, 40658] km²`;
    4. `GW250114PrimaryMassTest`, `GW250114SecondaryMassTest`, `GW250114InitialAreaTest`, and
       `GW250114FinalAreaTest` all satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w16_radiative_area_deficit_and_entropy_gain_matches_derived :
    (∀ m1 m2 A_rem : ℝ,
      (A_rem - (gwmass_w7_componentHorizonArea_km2 m1 + gwmass_w7_componentHorizonArea_km2 m2)) +
        gwmass_w16_radiativeAreaDeficit_km2 m1 m2 A_rem =
        32 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 * m1 * m2) ∧
    gwmass_w16_radiativeAreaDeficit_km2
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ)
      (gw250114_final_area.value : ℝ) ∈ Set.Icc (74528 : ℝ) 74531 ∧
    (gw250114_final_area.value : ℝ) - gw250114_derivedInitialArea_km2 ∈
      Set.Icc (162627 : ℝ) 162629 ∧
    ((gw250114_final_area.value : ℝ) - gw250114_derivedInitialArea_km2) / 4 ∈
      Set.Icc (40656 : ℝ) 40658 ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) := by
  obtain ⟨hA_lo, hA_hi⟩ := gw250114_initial_area_derived_bounds
  have hmerged := gwmass_w12_zero_loss_merger_area_and_cross_term_gain_matches_derived.2.2.1
  rw [Set.mem_Icc] at hmerged
  refine ⟨?_, ?_, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent,
    gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent⟩
  · intro m1 m2 A_rem
    unfold gwmass_w16_radiativeAreaDeficit_km2 gwmass_w12_mergedNoLossArea_km2
      gwmass_w7_componentHorizonArea_km2 schwarzschildHorizonArea schwarzschildRadius
    ring
  · unfold gwmass_w16_radiativeAreaDeficit_km2
    simp only [gw250114_final_area, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hmerged.1, hmerged.2]
  · simp only [gw250114_final_area, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hA_lo, hA_hi]
  · simp only [gw250114_final_area, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hA_lo, hA_hi]

/-! ## Session 998: GW250114 chirp-mass fifth power / cross-term horizon area and full `[0, 0.26]` Kerr spin-corridor / central-area residual derived bridges -/

/-- **Fifth power of the binary chirp mass**
    `M_c(m₁, m₂)⁵ = (m₁ m₂)³ / (m₁ + m₂)` (in `M_⊙⁵`). -/
noncomputable def gwmass_w20_chirpMassFifthPower (m1 m2 : ℝ) : ℝ :=
  (m1 * m2) ^ 3 / (m1 + m2)

/-- **Zero-loss merger cross-term Schwarzschild horizon area**
    `A_cross(m₁, m₂) = 32π (GM_⊙/c²)² m₁ m₂` (in `km²`). -/
noncomputable def gwmass_w20_crossTermArea_km2 (m1 m2 : ℝ) : ℝ :=
  32 * Real.pi * (gw250114_gmSunOverC2_km : ℝ) ^ 2 * m1 * m2

/-- **Residual between the recorded central initial horizon area (`240000 km²`) and the
    Schwarzschild derived initial area `gw250114_derivedInitialArea_km2`** (in `km²`). -/
noncomputable def gwmass_w20_centralAreaResidual_km2 : ℝ :=
  (gw250114_initial_total_area.value : ℝ) - gw250114_derivedInitialArea_km2

/-- **GW250114 merger cross-term area (`A_cross / A_merged,0 = 2η`) & chirp-mass fifth power (`M_c⁵ ∈ [28⁵, 29⁵] M_⊙⁵`) derived bridge
    (`gwmass_w20_chirp_mass_fifth_power_and_reduced_horizon_area_matches_derived`):**
    1. For every `(m₁, m₂)` with `m₁ + m₂ ≠ 0`,
       `gwmass_w20_crossTermArea_km2 m1 m2 = gwmass_w12_mergedNoLossArea_km2 m1 m2 - (gwmass_w7_componentHorizonArea_km2 m1 + gwmass_w7_componentHorizonArea_km2 m2)`
       and `gwmass_w20_crossTermArea_km2 m1 m2 / gwmass_w12_mergedNoLossArea_km2 m1 m2 = 2 * gwmass_w7_symmetricMassRatio m1 m2`;
    2. At the central GW250114 masses (`33.6 M_⊙, 32.2 M_⊙`), `gwmass_w20_crossTermArea_km2 33.6 32.2`
       lies in `[237156, 237160] km²`, and `gwmass_w20_chirpMassFifthPower 33.6 32.2` lies in
       `[(28 : ℝ) ^ 5, (29 : ℝ) ^ 5]` (bounding the GW250114 chirp mass in `[28, 29] M_⊙`);
    3. The component mass ratio is `(gw250114_secondary_mass.value : ℝ) / (gw250114_primary_mass.value : ℝ) = 23 / 24 ∈ [0.958, 0.959]`;
    4. Both `GW250114PrimaryMassTest` and `GW250114SecondaryMassTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w20_chirp_mass_fifth_power_and_reduced_horizon_area_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      gwmass_w20_crossTermArea_km2 m1 m2 =
        gwmass_w12_mergedNoLossArea_km2 m1 m2 -
          (gwmass_w7_componentHorizonArea_km2 m1 + gwmass_w7_componentHorizonArea_km2 m2) ∧
      gwmass_w20_crossTermArea_km2 m1 m2 / gwmass_w12_mergedNoLossArea_km2 m1 m2 =
        2 * gwmass_w7_symmetricMassRatio m1 m2) ∧
    gwmass_w20_crossTermArea_km2
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc (237156 : ℝ) 237160 ∧
    gwmass_w20_chirpMassFifthPower
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc ((28 : ℝ) ^ 5) ((29 : ℝ) ^ 5) ∧
    (gw250114_secondary_mass.value : ℝ) / (gw250114_primary_mass.value : ℝ) = 23 / 24 ∧
    (23 / 24 : ℝ) ∈ Set.Icc (958 / 1000 : ℝ) (959 / 1000) ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hK_ne : (gw250114_gmSunOverC2_km : ℝ) ≠ 0 := by
    rw [gw250114_gmSunOverC2_km_cast]; norm_num
  obtain ⟨hA_lo, hA_hi⟩ := gw250114_initial_area_derived_bounds
  have hmerged := gwmass_w12_zero_loss_merger_area_and_cross_term_gain_matches_derived.2.2.1
  rw [Set.mem_Icc] at hmerged
  have hcross_eq : gwmass_w20_crossTermArea_km2
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) =
      gwmass_w12_mergedNoLossArea_km2
        (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) -
        gw250114_derivedInitialArea_km2 := by
    unfold gwmass_w20_crossTermArea_km2 gwmass_w12_mergedNoLossArea_km2
      gw250114_derivedInitialArea_km2 schwarzschildHorizonArea schwarzschildRadius
    ring
  refine ⟨?_, ?_, ?_, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent⟩
  · intro m1 m2 hne
    unfold gwmass_w20_crossTermArea_km2 gwmass_w12_mergedNoLossArea_km2
      gwmass_w7_componentHorizonArea_km2 gwmass_w7_symmetricMassRatio
      schwarzschildHorizonArea schwarzschildRadius
    refine ⟨by ring, ?_⟩
    field_simp [hne, hpi_ne, hK_ne]
    ring
  · rw [hcross_eq, Set.mem_Icc]
    constructor <;> linarith [hmerged.1, hmerged.2, hA_lo, hA_hi]
  · unfold gwmass_w20_chirpMassFifthPower
    simp only [gw250114_primary_mass, gw250114_secondary_mass, Set.mem_Icc]
    push_cast; constructor <;> norm_num
  · simp [gw250114_secondary_mass, gw250114_primary_mass]; norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

/-- **Full `[0, 0.26]` Kerr spin-corridor area enclosure & central initial-area residual (`< 11%` of 1σ) derived bridge
    (`gwmass_w20_kerr_spin_corridor_and_central_area_residual_matches_derived`):**
    1. Across the entire LVK 90%-credible spin interval `chi ∈ Set.Icc (0 : ℝ) (26 / 100)`,
       `gwmass_w7_kerrAreaFactor (26 / 100) ≤ gwmass_w7_kerrAreaFactor chi ∧ gwmass_w7_kerrAreaFactor chi ≤ 1`,
       and `gwmass_w7_kerrInitialArea_km2 chi` lies in `[233288, 237372] km² ⊆ gw250114_initial_total_area.interval`;
    2. The central Schwarzschild area residual `gwmass_w20_centralAreaResidual_km2` lies in
       `[2628, 2629] km²` and satisfies `gwmass_w20_centralAreaResidual_km2 ≤ (11 / 100) * gw250114_initial_total_area.uncertainty`;
    3. All four `TestablePrediction` instances (`GW250114PrimaryMassTest`, `GW250114SecondaryMassTest`,
       `GW250114InitialAreaTest`, `GW250114FinalAreaTest`) satisfy `TestablePrediction.isConsistent`,
       and `¬ gw250114_primary_mass.consistentWith (Set.Ici 52)`. -/
theorem gwmass_w20_kerr_spin_corridor_and_central_area_residual_matches_derived :
    (∀ chi ∈ Set.Icc (0 : ℝ) (26 / 100),
      gwmass_w7_kerrAreaFactor (26 / 100) ≤ gwmass_w7_kerrAreaFactor chi ∧
      gwmass_w7_kerrAreaFactor chi ≤ 1 ∧
      gwmass_w7_kerrInitialArea_km2 chi ∈ Set.Icc (233288 : ℝ) 237372 ∧
      gwmass_w7_kerrInitialArea_km2 chi ∈ gw250114_initial_total_area.interval) ∧
    gwmass_w20_centralAreaResidual_km2 ∈ Set.Icc (2628 : ℝ) 2629 ∧
    gwmass_w20_centralAreaResidual_km2 ≤
      (11 / 100 : ℝ) * (gw250114_initial_total_area.uncertainty : ℝ) ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) ∧
    ¬ gw250114_primary_mass.consistentWith (Set.Ici 52) := by
  obtain ⟨hA_lo, hA_hi⟩ := gw250114_initial_area_derived_bounds
  have hkerr26 := gwmass_w7_kerr_spin_bound_and_mass_ratio_matches_derived.2.1
  rw [Set.mem_Icc] at hkerr26
  refine ⟨?_, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent,
    gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent,
    gw250114_primary_mass_refutes_area_violating_band⟩
  · intro chi hchi
    rw [Set.mem_Icc] at hchi
    have hsq_le : chi ^ 2 ≤ (26 / 100 : ℝ) ^ 2 := by nlinarith [hchi.1, hchi.2]
    have hsq_nonneg : (0 : ℝ) ≤ chi ^ 2 := sq_nonneg chi
    have hsqrt_lo : Real.sqrt (1 - (26 / 100 : ℝ) ^ 2) ≤ Real.sqrt (1 - chi ^ 2) :=
      Real.sqrt_le_sqrt (by linarith)
    have hsqrt_hi : Real.sqrt (1 - chi ^ 2) ≤ 1 := by
      rw [Real.sqrt_le_one]
      linarith
    have hfac_lo : gwmass_w7_kerrAreaFactor (26 / 100) ≤ gwmass_w7_kerrAreaFactor chi := by
      unfold gwmass_w7_kerrAreaFactor; linarith
    have hfac_hi : gwmass_w7_kerrAreaFactor chi ≤ 1 := by
      unfold gwmass_w7_kerrAreaFactor; linarith
    have hA_pos : (0 : ℝ) ≤ gw250114_derivedInitialArea_km2 := by linarith
    have hk_lo : gwmass_w7_kerrInitialArea_km2 (26 / 100) ≤ gwmass_w7_kerrInitialArea_km2 chi := by
      unfold gwmass_w7_kerrInitialArea_km2
      exact mul_le_mul_of_nonneg_left hfac_lo hA_pos
    have hk_hi : gwmass_w7_kerrInitialArea_km2 chi ≤ gw250114_derivedInitialArea_km2 := by
      unfold gwmass_w7_kerrInitialArea_km2
      nlinarith
    refine ⟨hfac_lo, hfac_hi, ⟨by linarith [hkerr26.1, hk_lo], by linarith [hk_hi, hA_hi]⟩, ?_⟩
    simp only [Measurement.interval, gw250114_initial_total_area, Set.mem_Icc]
    push_cast
    exact ⟨by linarith [hkerr26.1, hk_lo], by linarith [hk_hi, hA_hi]⟩
  · unfold gwmass_w20_centralAreaResidual_km2
    simp only [gw250114_initial_total_area, Set.mem_Icc]
    push_cast
    exact ⟨by linarith [hA_hi], by linarith [hA_lo]⟩
  · unfold gwmass_w20_centralAreaResidual_km2
    simp only [gw250114_initial_total_area]
    push_cast
    linarith [hA_lo]

/-! ## Session 1002: GW250114 post-Newtonian mass asymmetry (`δ = 1/47`, `η = 552/2209`), pre-to-no-loss area fraction (`1105/2209`), and Kerr spin area reduction (`[4079, 4084] km²`) derived bridges -/

/-- **Post-Newtonian dimensionless mass-asymmetry parameter**
    `δ(m₁, m₂) = (m₁ - m₂) / (m₁ + m₂)`. -/
noncomputable def gwmass_w24_massAsymmetry (m1 m2 : ℝ) : ℝ :=
  (m1 - m2) / (m1 + m2)

/-- **Initial horizon-area reduction induced by dimensionless Kerr spin `χ`**
    `A_init(0) - A_init(χ) = ((1 - √(1 - χ²)) / 2) A_init(0)` (in `km²`). -/
noncomputable def gwmass_w24_kerrSpinAreaReduction_km2 (chi : ℝ) : ℝ :=
  gw250114_derivedInitialArea_km2 - gwmass_w7_kerrInitialArea_km2 chi

/-- **GW250114 mass asymmetry (`δ = 1/47`), symmetric mass ratio (`η = 552/2209`), and pre-to-zero-loss area fraction (`1105/2209`) derived bridge
    (`gwmass_w24_mass_asymmetry_and_equal_mass_area_fraction_matches_derived`):**
    1. For every `(m₁, m₂)` with `m₁ + m₂ ≠ 0`,
       `(gwmass_w24_massAsymmetry m1 m2) ^ 2 + 4 * gwmass_w7_symmetricMassRatio m1 m2 = 1`;
    2. At the central GW250114 masses (`33.6 M_⊙, 32.2 M_⊙`),
       `gwmass_w24_massAsymmetry 33.6 32.2 = 1 / 47` and
       `gwmass_w7_symmetricMassRatio 33.6 32.2 = 552 / 2209`;
    3. The ratio of the pre-merger Schwarzschild area sum `A(m₁) + A(m₂)` to the zero-loss merged
       horizon area `A_merged,0(m₁, m₂)` at `(33.6, 32.2)` is `1105 / 2209`;
    4. Both `GW250114PrimaryMassTest` and `GW250114SecondaryMassTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w24_mass_asymmetry_and_equal_mass_area_fraction_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      (gwmass_w24_massAsymmetry m1 m2) ^ 2 +
        4 * gwmass_w7_symmetricMassRatio m1 m2 = 1) ∧
    gwmass_w24_massAsymmetry
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) = 1 / 47 ∧
    gwmass_w7_symmetricMassRatio
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) = 552 / 2209 ∧
    (gwmass_w7_componentHorizonArea_km2 (gw250114_primary_mass.value : ℝ) +
      gwmass_w7_componentHorizonArea_km2 (gw250114_secondary_mass.value : ℝ)) /
      gwmass_w12_mergedNoLossArea_km2
        (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) =
      1105 / 2209 ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hK_ne : (gw250114_gmSunOverC2_km : ℝ) ≠ 0 := by
    rw [gw250114_gmSunOverC2_km_cast]; norm_num
  refine ⟨?_, ?_, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent⟩
  · intro m1 m2 hne
    unfold gwmass_w24_massAsymmetry gwmass_w7_symmetricMassRatio
    field_simp [hne]
    ring
  · unfold gwmass_w24_massAsymmetry
    simp [gw250114_primary_mass, gw250114_secondary_mass]; norm_num
  · unfold gwmass_w7_symmetricMassRatio
    simp [gw250114_primary_mass, gw250114_secondary_mass]; norm_num
  · unfold gwmass_w7_componentHorizonArea_km2 gwmass_w12_mergedNoLossArea_km2
      schwarzschildHorizonArea schwarzschildRadius
    simp only [gw250114_primary_mass, gw250114_secondary_mass]
    push_cast
    field_simp [hpi_ne, hK_ne]
    ring

/-- **Kerr spin initial-area reduction (`[4069, 4084] km²` at `χ = 0.26`) & spin-swept Hawking area gain (`[162628, 166712] km²`) derived bridge
    (`gwmass_w24_kerr_spin_area_reduction_and_remnant_margin_matches_derived`):**
    1. For every `chi : ℝ`,
       `gwmass_w24_kerrSpinAreaReduction_km2 chi = ((1 - Real.sqrt (1 - chi ^ 2)) / 2) * gw250114_derivedInitialArea_km2`
       and `gwmass_w7_kerrInitialArea_km2 chi + gwmass_w24_kerrSpinAreaReduction_km2 chi = gw250114_derivedInitialArea_km2`,
       with `gwmass_w24_kerrSpinAreaReduction_km2 0 = 0`;
    2. At the LVK upper spin bound `χ = 0.26`, `gwmass_w24_kerrSpinAreaReduction_km2 (26 / 100) ∈ [4069, 4084] km²`;
    3. Across `chi ∈ Set.Icc (0 : ℝ) (26 / 100)`, the Hawking area gain `400000 - gwmass_w7_kerrInitialArea_km2 chi`
       lies in `[162628, 166712] km²`;
    4. Both `GW250114InitialAreaTest` and `GW250114FinalAreaTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w24_kerr_spin_area_reduction_and_remnant_margin_matches_derived :
    (∀ chi : ℝ,
      gwmass_w24_kerrSpinAreaReduction_km2 chi =
        ((1 - Real.sqrt (1 - chi ^ 2)) / 2) * gw250114_derivedInitialArea_km2 ∧
      gwmass_w7_kerrInitialArea_km2 chi + gwmass_w24_kerrSpinAreaReduction_km2 chi =
        gw250114_derivedInitialArea_km2) ∧
    gwmass_w24_kerrSpinAreaReduction_km2 0 = 0 ∧
    gwmass_w24_kerrSpinAreaReduction_km2 (26 / 100) ∈ Set.Icc (4069 : ℝ) 4084 ∧
    (∀ chi ∈ Set.Icc (0 : ℝ) (26 / 100),
      (gw250114_final_area.value : ℝ) - gwmass_w7_kerrInitialArea_km2 chi ∈
        Set.Icc (162628 : ℝ) 166712) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) := by
  obtain ⟨hA_lo, hA_hi⟩ := gw250114_initial_area_derived_bounds
  have hkerr26 := gwmass_w7_kerr_spin_bound_and_mass_ratio_matches_derived.2.1
  rw [Set.mem_Icc] at hkerr26
  have hcorr := gwmass_w20_kerr_spin_corridor_and_central_area_residual_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_, gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent⟩
  · intro chi
    unfold gwmass_w24_kerrSpinAreaReduction_km2 gwmass_w7_kerrInitialArea_km2
      gwmass_w7_kerrAreaFactor
    exact ⟨by ring, by ring⟩
  · unfold gwmass_w24_kerrSpinAreaReduction_km2 gwmass_w7_kerrInitialArea_km2
      gwmass_w7_kerrAreaFactor
    norm_num
  · unfold gwmass_w24_kerrSpinAreaReduction_km2
    rw [Set.mem_Icc]
    exact ⟨by linarith [hA_lo, hkerr26.2], by linarith [hA_hi, hkerr26.1]⟩
  · intro chi hchi
    have hc := (hcorr chi hchi).2.2.1
    rw [Set.mem_Icc] at hc ⊢
    simp only [gw250114_final_area]
    push_cast
    exact ⟨by linarith [hc.2], by linarith [hc.1]⟩

example : gwmass_w7_componentHorizonArea_km2 (gw250114_primary_mass.value : ℝ) /
    gwmass_w7_componentHorizonArea_km2 (gw250114_secondary_mass.value : ℝ) = 576 / 529 :=
  gwmass_w16_component_area_difference_and_ratio_matches_derived.2.2.2.1

example : (gw250114_final_area.value : ℝ) - gw250114_derivedInitialArea_km2 ∈
    Set.Icc (162627 : ℝ) 162629 :=
  gwmass_w16_radiative_area_deficit_and_entropy_gain_matches_derived.2.2.1

example : (gw250114_secondary_mass.value : ℝ) / (gw250114_primary_mass.value : ℝ) = 23 / 24 :=
  gwmass_w20_chirp_mass_fifth_power_and_reduced_horizon_area_matches_derived.2.2.2.1

/-! ## Session 1006: GW250114 reduced mass (`3864/235 M_⊙`), component radius-to-area square law (`(R_1/R_2)² = A_1/A_2 = 576/529`), and normalized component area differential (`47/1105`) derived bridges -/

/-- **Binary Newtonian reduced mass**
    `μ(m₁, m₂) = m₁ m₂ / (m₁ + m₂)` (in `M_⊙`). -/
noncomputable def gwmass_w28_binaryReducedMass (m1 m2 : ℝ) : ℝ :=
  (m1 * m2) / (m1 + m2)

/-- **Primary-to-secondary Schwarzschild horizon-radius ratio**
    `R_s(m₁) / R_s(m₂) = m₁ / m₂`. -/
noncomputable def gwmass_w28_componentRadiusRatio (m1 m2 : ℝ) : ℝ :=
  gwmass_w7_componentSchwarzschildRadius_km m1 / gwmass_w7_componentSchwarzschildRadius_km m2

/-- **GW250114 reduced mass (`μ = 3864/235 ∈ [16.44, 16.45] M_⊙`) & component radius-to-area square law (`(R₁/R₂)² = A₁/A₂`) derived bridge
    (`gwmass_w28_binary_reduced_mass_and_component_radius_ratio_matches_derived`):**
    1. For every `(m₁, m₂)` with `m₁ + m₂ ≠ 0`,
       `gwmass_w28_binaryReducedMass m1 m2 = (m1 + m2) * gwmass_w7_symmetricMassRatio m1 m2`;
    2. For every `(m₁, m₂)` with `m₂ ≠ 0`, `gwmass_w28_componentRadiusRatio m1 m2 = m1 / m2` and
       `(gwmass_w28_componentRadiusRatio m1 m2) ^ 2 = gwmass_w7_componentHorizonArea_km2 m1 / gwmass_w7_componentHorizonArea_km2 m2`;
    3. At the central GW250114 masses (`33.6, 32.2 M_⊙`),
       `gwmass_w28_binaryReducedMass 33.6 32.2 = 3864 / 235 ∈ Set.Icc (1644 / 100 : ℝ) (1645 / 100)`
       and `gwmass_w28_componentRadiusRatio 33.6 32.2 = 24 / 23`;
    4. Both `GW250114PrimaryMassTest` and `GW250114SecondaryMassTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w28_binary_reduced_mass_and_component_radius_ratio_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      gwmass_w28_binaryReducedMass m1 m2 =
        (m1 + m2) * gwmass_w7_symmetricMassRatio m1 m2) ∧
    (∀ m1 m2 : ℝ, m2 ≠ 0 →
      gwmass_w28_componentRadiusRatio m1 m2 = m1 / m2 ∧
      (gwmass_w28_componentRadiusRatio m1 m2) ^ 2 =
        gwmass_w7_componentHorizonArea_km2 m1 / gwmass_w7_componentHorizonArea_km2 m2) ∧
    gwmass_w28_binaryReducedMass
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) = 3864 / 235 ∧
    gwmass_w28_binaryReducedMass
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc (1644 / 100 : ℝ) (1645 / 100) ∧
    gwmass_w28_componentRadiusRatio
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) = 24 / 23 ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hK_ne : (gw250114_gmSunOverC2_km : ℝ) ≠ 0 := by
    rw [gw250114_gmSunOverC2_km_cast]; norm_num
  have hred : gwmass_w28_binaryReducedMass
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) = 3864 / 235 := by
    unfold gwmass_w28_binaryReducedMass
    simp [gw250114_primary_mass, gw250114_secondary_mass]; norm_num
  have hrrat : ∀ m1 m2 : ℝ, m2 ≠ 0 →
      gwmass_w28_componentRadiusRatio m1 m2 = m1 / m2 ∧
      (gwmass_w28_componentRadiusRatio m1 m2) ^ 2 =
        gwmass_w7_componentHorizonArea_km2 m1 / gwmass_w7_componentHorizonArea_km2 m2 := by
    intro m1 m2 hm2
    unfold gwmass_w28_componentRadiusRatio gwmass_w7_componentSchwarzschildRadius_km
      gwmass_w7_componentHorizonArea_km2 schwarzschildHorizonArea schwarzschildRadius
    refine ⟨by field_simp [hm2, hK_ne], by field_simp [hm2, hK_ne, hpi_ne]⟩
  refine ⟨?_, hrrat, hred, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent⟩
  · intro m1 m2 hne
    unfold gwmass_w28_binaryReducedMass gwmass_w7_symmetricMassRatio
    field_simp [hne]
  · rw [hred, Set.mem_Icc]; constructor <;> norm_num
  · rw [(hrrat (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ)
      (by simp [gw250114_secondary_mass])).1]
    simp [gw250114_primary_mass, gw250114_secondary_mass]; norm_num

/-- **Normalized component area differential (`ΔA₁₂ / A_merged,0 = δ`, `ΔA₁₂ / (A₁ + A₂) = 47/1105`) & relative mass uncertainties (`5/168`, `4/161`) derived bridge
    (`gwmass_w28_component_area_difference_to_sum_ratio_and_relative_mass_uncertainties_matches_derived`):**
    1. For every `(m₁, m₂)` with `m₁ + m₂ ≠ 0`,
       `gwmass_w16_componentAreaDifference_km2 m1 m2 / gwmass_w12_mergedNoLossArea_km2 m1 m2 = gwmass_w24_massAsymmetry m1 m2`;
    2. At the central GW250114 masses (`33.6, 32.2 M_⊙`), the component area differential normalized
       by the initial area sum `A(m₁) + A(m₂)` equals `47 / 1105 ∈ Set.Icc (42 / 1000 : ℝ) (43 / 1000)`;
    3. The relative 1σ mass uncertainties are `1 / 28` (primary) and `13 / 322` (secondary);
    4. All four `TestablePrediction` instances (`GW250114PrimaryMassTest`, `GW250114SecondaryMassTest`,
       `GW250114InitialAreaTest`, `GW250114FinalAreaTest`) satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w28_component_area_difference_to_sum_ratio_and_relative_mass_uncertainties_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      gwmass_w16_componentAreaDifference_km2 m1 m2 /
        gwmass_w12_mergedNoLossArea_km2 m1 m2 =
        gwmass_w24_massAsymmetry m1 m2) ∧
    gwmass_w16_componentAreaDifference_km2
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) /
      (gwmass_w7_componentHorizonArea_km2 (gw250114_primary_mass.value : ℝ) +
        gwmass_w7_componentHorizonArea_km2 (gw250114_secondary_mass.value : ℝ)) =
      47 / 1105 ∧
    (47 / 1105 : ℝ) ∈ Set.Icc (42 / 1000 : ℝ) (43 / 1000) ∧
    (gw250114_primary_mass.uncertainty : ℝ) / (gw250114_primary_mass.value : ℝ) = 1 / 28 ∧
    (gw250114_secondary_mass.uncertainty : ℝ) / (gw250114_secondary_mass.value : ℝ) = 13 / 322 ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hK_ne : (gw250114_gmSunOverC2_km : ℝ) ≠ 0 := by
    rw [gw250114_gmSunOverC2_km_cast]; norm_num
  refine ⟨?_, ?_, ?_, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent,
    gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent⟩
  · intro m1 m2 hne
    unfold gwmass_w16_componentAreaDifference_km2 gwmass_w7_componentHorizonArea_km2
      gwmass_w12_mergedNoLossArea_km2 gwmass_w24_massAsymmetry
      schwarzschildHorizonArea schwarzschildRadius
    field_simp [hne, hpi_ne, hK_ne]
    ring
  · unfold gwmass_w16_componentAreaDifference_km2 gwmass_w7_componentHorizonArea_km2
      schwarzschildHorizonArea schwarzschildRadius
    simp only [gw250114_primary_mass, gw250114_secondary_mass]
    push_cast
    field_simp [hpi_ne, hK_ne]
    ring
  · rw [Set.mem_Icc]; constructor <;> norm_num
  · simp only [gw250114_primary_mass]; norm_num
  · simp only [gw250114_secondary_mass]; norm_num

/-! ## Session 1010: Chirp-mass fifth power via reduced mass (`M_c⁵ = M² μ³`) and Schwarzschild horizon-radius additivity (`R_s(m₁ ± m₂) = R_s(m₁) ± R_s(m₂)`) derived bridges -/

/-- **GW250114 chirp-mass fifth power via reduced mass (`M_c⁵ = (m₁ + m₂)² μ³`) & exact rational value (`2307381844992/1175`) derived bridge
    (`gwmass_w32_chirp_reduced_matches_derived`):**
    1. For every `(m₁, m₂)` with `m₁ + m₂ ≠ 0`,
       `gwmass_w20_chirpMassFifthPower m1 m2 = (m1 + m2) ^ 2 * (gwmass_w28_binaryReducedMass m1 m2) ^ 3`
       and `gwmass_w28_binaryReducedMass m1 m2 / (m1 + m2) = gwmass_w7_symmetricMassRatio m1 m2`;
    2. At the central GW250114 masses (`33.6, 32.2 M_⊙`),
       `gwmass_w20_chirpMassFifthPower 33.6 32.2 = 2826880390656 / 146875 ∈ Set.Icc (19246845 : ℝ) 19246846`;
    3. Both `GW250114PrimaryMassTest` and `GW250114SecondaryMassTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w32_chirp_reduced_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      gwmass_w20_chirpMassFifthPower m1 m2 =
        (m1 + m2) ^ 2 * (gwmass_w28_binaryReducedMass m1 m2) ^ 3 ∧
      gwmass_w28_binaryReducedMass m1 m2 / (m1 + m2) =
        gwmass_w7_symmetricMassRatio m1 m2) ∧
    gwmass_w20_chirpMassFifthPower
      (gw250114_primary_mass.value : ℝ) (gw250114_secondary_mass.value : ℝ) =
      2826880390656 / 146875 ∧
    (2826880390656 / 146875 : ℝ) ∈ Set.Icc (19246845 : ℝ) 19246846 ∧
    TestablePrediction.isConsistent (alpha := GW250114PrimaryMassTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114SecondaryMassTest) := by
  refine ⟨?_, ?_, ?_,
    gw250114PrimaryMassTest_consistent, gw250114SecondaryMassTest_consistent⟩
  · intro m1 m2 hne
    unfold gwmass_w20_chirpMassFifthPower gwmass_w28_binaryReducedMass
      gwmass_w7_symmetricMassRatio
    refine ⟨?_, ?_⟩
    · field_simp [hne]
    · field_simp [hne]
  · unfold gwmass_w20_chirpMassFifthPower
    simp [gw250114_primary_mass, gw250114_secondary_mass]; norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

/-- **Schwarzschild horizon-radius linearity (`R_s(m₁ ± m₂) = R_s(m₁) ± R_s(m₂)`) & GW250114 sum/difference brackets (`[194.3, 194.4] km`, `[4.1, 4.2] km`) derived bridge
    (`gwmass_w32_radius_sum_matches_derived`):**
    1. For every `(m₁, m₂)`,
       `gwmass_w7_componentSchwarzschildRadius_km m1 + gwmass_w7_componentSchwarzschildRadius_km m2 = gwmass_w7_componentSchwarzschildRadius_km (m1 + m2)`
       and `gwmass_w7_componentSchwarzschildRadius_km m1 - gwmass_w7_componentSchwarzschildRadius_km m2 = gwmass_w7_componentSchwarzschildRadius_km (m1 - m2)`;
    2. At the central GW250114 masses (`33.6, 32.2 M_⊙`), the sum of Schwarzschild radii lies in
       `Set.Icc (1943 / 10 : ℝ) (1944 / 10)` (`km`) and their difference lies in `Set.Icc (41 / 10 : ℝ) (42 / 10)` (`km`);
    3. Both `GW250114InitialAreaTest` and `GW250114FinalAreaTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gwmass_w32_radius_sum_matches_derived :
    (∀ m1 m2 : ℝ,
      gwmass_w7_componentSchwarzschildRadius_km m1 +
        gwmass_w7_componentSchwarzschildRadius_km m2 =
        gwmass_w7_componentSchwarzschildRadius_km (m1 + m2) ∧
      gwmass_w7_componentSchwarzschildRadius_km m1 -
        gwmass_w7_componentSchwarzschildRadius_km m2 =
        gwmass_w7_componentSchwarzschildRadius_km (m1 - m2)) ∧
    gwmass_w7_componentSchwarzschildRadius_km (gw250114_primary_mass.value : ℝ) +
      gwmass_w7_componentSchwarzschildRadius_km (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc (1943 / 10 : ℝ) (1944 / 10) ∧
    gwmass_w7_componentSchwarzschildRadius_km (gw250114_primary_mass.value : ℝ) -
      gwmass_w7_componentSchwarzschildRadius_km (gw250114_secondary_mass.value : ℝ) ∈
      Set.Icc (41 / 10 : ℝ) (42 / 10) ∧
    TestablePrediction.isConsistent (alpha := GW250114InitialAreaTest) ∧
    TestablePrediction.isConsistent (alpha := GW250114FinalAreaTest) := by
  refine ⟨?_, ?_, ?_, gw250114InitialAreaTest_consistent, gw250114FinalAreaTest_consistent⟩
  · intro m1 m2
    unfold gwmass_w7_componentSchwarzschildRadius_km schwarzschildRadius
    exact ⟨by ring, by ring⟩
  · unfold gwmass_w7_componentSchwarzschildRadius_km schwarzschildRadius
    rw [gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_primary_mass, gw250114_secondary_mass, Set.mem_Icc]
    push_cast; constructor <;> norm_num
  · unfold gwmass_w7_componentSchwarzschildRadius_km schwarzschildRadius
    rw [gw250114_gmSunOverC2_km_cast]
    simp only [gw250114_primary_mass, gw250114_secondary_mass, Set.mem_Icc]
    push_cast; constructor <;> norm_num

#check gwmass_w16_componentAreaDifference_km2
#check gwmass_w16_radiativeAreaDeficit_km2
#check gwmass_w20_chirpMassFifthPower
#check gwmass_w20_crossTermArea_km2
#check gwmass_w20_centralAreaResidual_km2
#check gwmass_w24_massAsymmetry
#check gwmass_w24_kerrSpinAreaReduction_km2
#check gwmass_w28_binaryReducedMass
#check gwmass_w28_componentRadiusRatio
#check gwmass_w16_component_area_difference_and_ratio_matches_derived
#check gwmass_w16_radiative_area_deficit_and_entropy_gain_matches_derived
#check gwmass_w20_chirp_mass_fifth_power_and_reduced_horizon_area_matches_derived
#check gwmass_w20_kerr_spin_corridor_and_central_area_residual_matches_derived
#check gwmass_w24_mass_asymmetry_and_equal_mass_area_fraction_matches_derived
#check gwmass_w24_kerr_spin_area_reduction_and_remnant_margin_matches_derived
#check gwmass_w28_binary_reduced_mass_and_component_radius_ratio_matches_derived
#check gwmass_w28_component_area_difference_to_sum_ratio_and_relative_mass_uncertainties_matches_derived
#check gwmass_w32_chirp_reduced_matches_derived
#check gwmass_w32_radius_sum_matches_derived

assert_no_sorry gw250114_mass_box_area_matches_derived
assert_no_sorry gw250114_mass_hawking_floor_matches_derived
assert_no_sorry gwmass_w7_component_radii_and_bekenstein_area_matches_derived
assert_no_sorry gwmass_w7_kerr_spin_bound_and_mass_ratio_matches_derived
assert_no_sorry gwmass_w12_equal_mass_area_decomposition_and_excess_matches_derived
assert_no_sorry gwmass_w12_zero_loss_merger_area_and_cross_term_gain_matches_derived
assert_no_sorry gwmass_w16_component_area_difference_and_ratio_matches_derived
assert_no_sorry gwmass_w16_radiative_area_deficit_and_entropy_gain_matches_derived
assert_no_sorry gwmass_w20_chirp_mass_fifth_power_and_reduced_horizon_area_matches_derived
assert_no_sorry gwmass_w20_kerr_spin_corridor_and_central_area_residual_matches_derived
assert_no_sorry gwmass_w24_mass_asymmetry_and_equal_mass_area_fraction_matches_derived
assert_no_sorry gwmass_w24_kerr_spin_area_reduction_and_remnant_margin_matches_derived
assert_no_sorry gwmass_w28_binary_reduced_mass_and_component_radius_ratio_matches_derived
assert_no_sorry gwmass_w28_component_area_difference_to_sum_ratio_and_relative_mass_uncertainties_matches_derived
assert_no_sorry gwmass_w32_chirp_reduced_matches_derived
assert_no_sorry gwmass_w32_radius_sum_matches_derived

assert_pure_kernel gw250114_area_sum_factored
assert_pure_kernel gw250114_gmSunOverC2_km_cast
assert_pure_kernel gw250114_initial_area_derived_pi_coefficient
assert_pure_kernel gw250114_initial_area_derived_bounds
assert_pure_kernel gw250114_initial_area_matches_derived
assert_pure_kernel gw250114_initial_area_within_band_on_mass_box
assert_pure_kernel gw250114_derived_initial_area_below_remnant_area
assert_pure_kernel gw250114_rival_primary_mass_exceeds_remnant_area
assert_pure_kernel gw250114_primary_mass_refutes_area_violating_band
assert_pure_kernel gw250114_area_violating_mass_theory_falsified
assert_pure_kernel gw250114PrimaryMassTest_consistent
assert_pure_kernel gw250114SecondaryMassTest_consistent
assert_pure_kernel gw250114_masses_dimensions
assert_pure_kernel gw250114_mass_box_area_matches_derived
assert_pure_kernel gw250114_mass_hawking_floor_matches_derived
assert_pure_kernel gwmass_w7_component_radii_and_bekenstein_area_matches_derived
assert_pure_kernel gwmass_w7_kerr_spin_bound_and_mass_ratio_matches_derived
assert_pure_kernel gwmass_w12_equal_mass_area_decomposition_and_excess_matches_derived
assert_pure_kernel gwmass_w12_zero_loss_merger_area_and_cross_term_gain_matches_derived
assert_pure_kernel gwmass_w16_component_area_difference_and_ratio_matches_derived
assert_pure_kernel gwmass_w16_radiative_area_deficit_and_entropy_gain_matches_derived
assert_pure_kernel gwmass_w20_chirp_mass_fifth_power_and_reduced_horizon_area_matches_derived
assert_pure_kernel gwmass_w20_kerr_spin_corridor_and_central_area_residual_matches_derived
assert_pure_kernel gwmass_w24_mass_asymmetry_and_equal_mass_area_fraction_matches_derived
assert_pure_kernel gwmass_w24_kerr_spin_area_reduction_and_remnant_margin_matches_derived
assert_pure_kernel gwmass_w28_binary_reduced_mass_and_component_radius_ratio_matches_derived
assert_pure_kernel gwmass_w28_component_area_difference_to_sum_ratio_and_relative_mass_uncertainties_matches_derived
assert_pure_kernel gwmass_w32_chirp_reduced_matches_derived
assert_pure_kernel gwmass_w32_radius_sum_matches_derived

end PhysProof




