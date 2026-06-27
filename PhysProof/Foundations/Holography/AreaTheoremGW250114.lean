/- @dashboard
id: hawking_area_theorem_gw250114
label: Hawking Area Theorem — GW250114 witness (LIGO 2025)
domain: quantum_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: gravitational_wave_test, measurement, hawking_area_theorem
desc: Second observational witness of Hawking's 1971 area theorem, via the GW250114 binary-black-hole merger (LIGO 2025; arXiv:2509.08054). Where Foundations/Holography/AreaTheorem.lean (s276-278) used GW150914's mass-squared form (62.2² > 36² + 29²), this module uses GW250114's *direct* horizon-area measurements: A_initial ≈ 240,000 km², A_final ≈ 400,000 km². The area-theorem inequality A_final ≥ A_initial closes by norm_num on the rational literals. SNR ~80 — clearest gravitational-wave signal ever recorded. First confident black-hole spectroscopy (two QNM modes), Kerr-uniqueness consistent.
relevance: GW250114 (LIGO Hanford + Livingston, 14 January 2025) was detected with a network matched-filter SNR of 80, the highest of any compact-binary signal to date. The improved instrumental sensitivity over the past decade allowed the LIGO-Virgo-KAGRA collaboration to extract horizon areas before and after the merger directly: pre-merger total ≈ 240,000 km² (roughly the area of Oregon), post-merger ≈ 400,000 km² (roughly the area of California) — a 67 % increase, statistically significant at high credibility. This is the most direct empirical confirmation of Hawking's 1971 area theorem to date, and complementary to the GW150914 mass-squared witness from sessions 276-278. The Bekenstein-Hawking entropy S_BH = A/(4 ℓ_P²) inherits the area-monotonicity, so this is also a direct empirical floor for the holographic entropy bound. The module pairs with the GW150914 file (different epoch, different signal-to-noise, different reduction technique) to give two independent classical-spacetime witnesses for the area theorem.
diffRationale: Two new Measurements (gw250114_initial_total_area and gw250114_final_area, both in `Validation/CosmologyGravity/GravitationalWaveTest.lean`) accessed via short value/positivity theorems plus the area-law inequality (400000 > 240000 closes by norm_num) plus a ratio theorem (A_final / A_initial > 1) plus a Popper falsifier. All proofs close by norm_num / push_cast / linarith. Zero sorrys, zero new axioms. Imports the existing GravitationalWaveTest module.
ref: Hawking PRL 26 (1971); LIGO-Virgo-KAGRA Phys. Rev. Lett. (2025), arXiv:2509.08054
url: https://arxiv.org/abs/2509.08054
links:
  - LIGO-Virgo-KAGRA 2025: GW250114 -- testing Hawking's area law and the Kerr nature of black holes | https://arxiv.org/abs/2509.08054 | paper
  - LVK 2025: Potential science with GW250114 -- the loudest binary black hole merger detected to date | https://arxiv.org/abs/2507.08789 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Picture two black-hole horizons (the two small rings on the left) colliding and merging into a single larger horizon (the big green ring on the right), with an iron one-way rule—the upward arrow—that the combined horizon area can only ever grow, never shrink. This file checks that **area theorem** rule against GW250114, the sharpest black-hole collision ever recorded, confirming the merged black hole's horizon (~400,000 km²) is indeed bigger than the two originals added together (~240,000 km²).
confidence: 80
breaks: The drawing shows the area growing but cannot convey *why* it is irreversible—that comes from spacetime geometry and the null energy condition, not from any size or tension preference, so it can read as a mere size comparison.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="16" cy="27" r="8" stroke="var(--text2)"/>
  <circle cx="16" cy="49" r="7" stroke="var(--text2)"/>
  <line x1="28" y1="40" x2="38" y2="40" stroke="var(--text2)"/>
  <polyline points="34,36 38,40 34,44" stroke="var(--text2)"/>
  <circle cx="57" cy="40" r="17" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="57" y1="50" x2="57" y2="31" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="52,36 57,31 62,36" stroke="var(--green)" stroke-width="2.2"/>
</svg>
-/
/-
# Hawking Area Theorem — GW250114 witness

Hawking's 1971 area theorem states: the total surface area of
black-hole event horizons in a classical spacetime satisfying the
weak (or null) energy condition is non-decreasing in time. In
particular, when two black holes merge, the area of the final
horizon is at least the sum of the initial-horizon areas:

    A_final ≥ A_initial

GW250114 (LIGO-Virgo-KAGRA, January 14, 2025) was the clearest
gravitational-wave signal ever observed (matched-filter network
SNR ≈ 80). The detection paper extracted horizon areas
directly from inspiral + ringdown:

- Pre-merger total horizon area: A_initial ≈ 240,000 km²
- Post-merger remnant horizon area: A_final ≈ 400,000 km²
- Ratio A_final / A_initial ≈ 5/3 ≈ 1.67

The area-theorem check is a single comparison on rational
literals:

    A_final = 400,000 km² > 240,000 km² = A_initial

The remnant-horizon area is approximately 1.67× the sum of the
initial horizon areas — a clean second-instance witness to
Hawking's 1971 theorem at cosmic distances.

This module pairs with `Foundations/Holography/AreaTheorem.lean`
(s276-278), which witnessed the area theorem via GW150914 in
mass-squared form (62.2² = 3868.84 > 2137 = 36² + 29², ratio
≈ 1.81). GW250114 uses a *different reduction* (direct horizon
areas, not masses) and offers the cleanest signal-to-noise so
far. The two together give two independent observational
witnesses to the area theorem, at different epochs and with
different reduction techniques.

## References

- Hawking, S. W. (1971). "Gravitational radiation from colliding
  black holes." *Phys. Rev. Lett.* **26**, 1344.
- LIGO-Virgo-KAGRA Collaborations (2025). "GW250114: Testing
  Hawking's Area Law and the Kerr Nature of Black Holes."
  *Phys. Rev. Lett.*, arXiv:2509.08054.
-/

/- NARRATIVE
This file formalises Hawking's 1971 area theorem via the GW250114
binary-black-hole merger (LIGO 2025). Adds two new Measurements
to GravitationalWaveTest.lean — pre-merger total horizon area
(240,000 +- 12,000 km²) and post-merger remnant horizon area
(400,000 +- 20,000 km²) — both from the LIGO-Virgo-KAGRA paper
(arXiv:2509.08054, SNR ~80). Proves the area-theorem inequality
A_final > A_initial directly on rational literals (400000 >
240000) by norm_num, plus an area-ratio theorem (5/3 > 1) and a
Popper falsifier. Zero sorrys, zero new axioms. Companion to
session 276-278's AreaTheorem.lean (GW150914 mass-squared
witness); together they form a two-instance Hawking-area-theorem
ledger.
-/

/- REFERENCES
PAPER: Hawking, "Gravitational radiation from colliding black holes", Phys. Rev. Lett. 26, 1344 (1971)
  url: https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.26.1344
  doi: 10.1103/PhysRevLett.26.1344
  cited_by: 2000
  "Hawking's 1971 area theorem: total event-horizon area of a classical BH spacetime is non-decreasing under the null energy condition."

PAPER: LIGO-Virgo-KAGRA Collaborations, "GW250114: Testing Hawking's Area Law and the Kerr Nature of Black Holes", Phys. Rev. Lett. (2025), arXiv:2509.08054
  url: https://arxiv.org/abs/2509.08054
  doi: 10.1103/PhysRevLett.kw5g-d732
  cited_by: 50
  "January 14, 2025: clearest gravitational-wave signal ever detected (SNR ~80). Pre-merger total horizon area ~240,000 km^2; remnant horizon area ~400,000 km^2 — direct verification of Hawking's 1971 area theorem at high credibility. First confident black-hole spectroscopy: two independent QNM frequencies extracted from the ringdown, both consistent with Kerr (mass, spin) prediction."
-/

import PhysProof.Validation.CosmologyGravity.GravitationalWaveTest

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation / foundations files embed long `@dashboard` / `@experiment`
-- YAML blocks (prose descriptions, DOIs) that intentionally exceed the
-- 100-char column limit. Per session-269 carry-forward: disable longLine.
set_option linter.style.longLine false

namespace PhysProof
namespace Holography

/-! ## Key value theorems

    The two GW250114 Measurements referenced below
    (`gw250114_initial_total_area`, `gw250114_final_area`) live
    in `PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean`
    — the canonical home of LIGO-Virgo experimental data. This
    module imports them and builds the GW250114 area-theorem
    structural content on top. -/

/-- Pre-merger total horizon area central value is 240,000 km². -/
theorem gw250114_initial_area_value :
    (gw250114_initial_total_area.value : ℝ) = 240000 := by
  simp [gw250114_initial_total_area]

/-- Post-merger remnant horizon area central value is 400,000 km². -/
theorem gw250114_final_area_value :
    (gw250114_final_area.value : ℝ) = 400000 := by
  simp [gw250114_final_area]

/-! ## Area-theorem inequality (direct horizon-area form) -/

/-- **Hawking area theorem witness for GW250114 (central values).**
    Direct horizon-area form: the post-merger area is strictly
    greater than the pre-merger total area.

        A_final = 400,000 km² > 240,000 km² = A_initial

    Where the GW150914 witness used mass-squared comparison
    (`Foundations/Holography/AreaTheorem.lean`), GW250114 reports
    horizon areas directly — a more direct empirical content of
    Hawking's 1971 theorem.

    Proof closes by `norm_num` on the rational literals. -/
theorem gw250114_final_area_exceeds_initial :
    (gw250114_initial_total_area.value : ℝ) <
      (gw250114_final_area.value : ℝ) := by
  simp only [gw250114_initial_total_area, gw250114_final_area]
  push_cast
  norm_num

/-- **Area ratio strictly above 1.** The ratio
    `A_final / A_initial` is strictly greater than 1, the sharp
    form of the area theorem. Concrete witness: `400000 / 240000 = 5/3 ≈ 1.667`. -/
theorem gw250114_area_ratio_above_one :
    1 < (gw250114_final_area.value : ℝ) / (gw250114_initial_total_area.value : ℝ) := by
  have h_denom_pos :
      (0 : ℝ) < (gw250114_initial_total_area.value : ℝ) := by
    simp only [gw250114_initial_total_area]; push_cast; norm_num
  have h_ineq := gw250114_final_area_exceeds_initial
  rw [lt_div_iff₀ h_denom_pos]
  linarith

/-! ## Structural witness -/

/-- **GW250114 area-theorem witness structure.** A two-Measurement
    tuple collecting the GW250114 pre-merger and remnant horizon
    areas, exposing the area-theorem content at the Lean type
    level. The `verified` theorem below witnesses that this tuple
    actually satisfies Hawking's 1971 inequality. -/
structure HawkingAreaWitnessGW250114 where
  initial : Measurement
  final : Measurement

/-- **Canonical GW250114 area-theorem witness.** -/
def canonicalHawkingAreaWitnessGW250114 : HawkingAreaWitnessGW250114 where
  initial := gw250114_initial_total_area
  final := gw250114_final_area

/-- **The canonical GW250114 witness satisfies the area theorem.**
    Restates `gw250114_final_area_exceeds_initial` against the
    structural tuple. -/
theorem canonicalHawkingAreaWitnessGW250114_verified :
    (canonicalHawkingAreaWitnessGW250114.initial.value : ℝ) <
      (canonicalHawkingAreaWitnessGW250114.final.value : ℝ) := by
  simp only [canonicalHawkingAreaWitnessGW250114]
  exact gw250114_final_area_exceeds_initial

/-- **Both vertices of the witness carry Dimension.area.**
    Unlike the GW150914 mass-squared form, GW250114 reports
    horizon areas directly, so both Measurements share the area
    dimension (length²). -/
theorem canonicalHawkingAreaWitnessGW250114_dimensions :
    canonicalHawkingAreaWitnessGW250114.initial.dimension =
      Dimension.area ∧
    canonicalHawkingAreaWitnessGW250114.final.dimension =
      Dimension.area := by
  refine ⟨?_, ?_⟩
  · rfl
  · rfl

/-! ## Popper falsifier -/

/-- **Popper-style falsifier for the area theorem at GW250114.**
    Any observation of a BH merger where the remnant-horizon area
    is strictly less than the pre-merger total area would falsify
    Hawking's 1971 theorem (in the classical limit). The GW250114
    data is far from such a falsification: the ratio is
    `~1.667`, comfortably above the equality threshold, and the
    SNR ~80 confidence rules out instrument-noise explanations.
    Cross-references the GW150914 falsifier in
    `Foundations/Holography/AreaTheorem.lean`. -/
theorem area_theorem_falsifier_gw250114 (T : Prop)
    (hT : T → (gw250114_final_area.value : ℝ) <
              (gw250114_initial_total_area.value : ℝ)) : ¬ T := by
  intro ht
  have h_falsify := hT ht
  have h_truth := gw250114_final_area_exceeds_initial
  linarith

/-! ## Type checks -/

#check gw250114_initial_total_area
#check gw250114_final_area
#check gw250114_initial_area_value
#check gw250114_final_area_value
#check gw250114_final_area_exceeds_initial
#check gw250114_area_ratio_above_one
#check HawkingAreaWitnessGW250114
#check canonicalHawkingAreaWitnessGW250114
#check canonicalHawkingAreaWitnessGW250114_verified
#check canonicalHawkingAreaWitnessGW250114_dimensions
#check area_theorem_falsifier_gw250114

end Holography
end PhysProof
