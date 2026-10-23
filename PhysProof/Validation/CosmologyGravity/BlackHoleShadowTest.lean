/- @dashboard
id: black_hole_shadow_test
label: Black Hole Shadows — EHT M87* & Sgr A* vs Kerr Geometry
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
desc: Three black-hole-shadow benchmarks confronting Kerr general relativity with millimeter-VLBI measurements — Event Horizon Telescope 2019 M87* ring diameter 42 ± 3 μas, EHT 2022 Sgr A* ring diameter 51.8 ± 2.3 μas, and the Kerr theoretical shadow coefficient √27 ≈ 5.196 in units of GM/c² (Bardeen 1973 for Schwarzschild; slightly spin-dependent for Kerr). Plus a Popper falsifier: any measured diameter > 100 μas for M87* would invalidate the Kerr-mass-distance triple.
relevance: The Event Horizon Telescope (EHT) is a global mm-VLBI network that images the apparent event horizon of supermassive black holes at angular resolutions of ~20 μas. General relativity predicts a dark "shadow" surrounded by a bright photon ring whose angular diameter, for a Kerr black hole of mass M at distance D, is approximately θ ≈ √27 · GM / (c² D) ≈ 5.196 GM/(c²D) — nearly spin-independent to within ~5%. The 2019 EHT imaging of M87* (First M87 EHT Results paper series, ApJL 875, L1-L6) reported a ring diameter of 42 ± 3 μas, consistent with a 6.5 × 10⁹ M_sun Kerr black hole at 16.8 Mpc. The 2022 EHT imaging of Sgr A* (First Sgr A* EHT Results paper series, ApJL 930, L12-L17) reported a ring diameter of 51.8 ± 2.3 μas, consistent with a 4.1 × 10⁶ M_sun Kerr black hole at 8 kpc. Both measurements agree with independent mass determinations (stellar dynamics for Sgr A*, gas dynamics for M87*) to within observational uncertainty — a stringent test of strong-field general relativity at the photon sphere. This file publishes the two ring-diameter measurements and the Kerr coefficient as rational literals with appropriate bounds. Domain cosmology_gravity extends from 15 to 18 entries.
diffRationale: Three Measurement structures + three TestablePrediction instances + three consistency theorems + two secondary identity theorems (M87 < Sgr A ring diameter in μas despite ~1600× mass ratio; Kerr coefficient inside canonical [5, 6] band) + one Popper-style falsifier (M87* ring diameter > 100 μas invalidates Kerr). All numeric facts are rational literals (42/1 ± 3/1 for M87; 518/10 ± 23/10 for Sgr A; 5196/1000 ± 5/1000 for Kerr); containment checks close by norm_num. Zero sorrys, zero axioms beyond the kernel. Uses Dimension.dimensionless for the μas measurements (angular diameter is technically dimensionless as a ratio, via Dimension.dimensionless) and for the Kerr coefficient (GM/c² ratio). Domain override via @dashboard YAML specifies cosmology_gravity (filename prefix "BlackHole" doesn't match prefix rules; closest match is ["BlackHole"] which is not in DOMAIN_RULES).
ref: EHT Collaboration ApJL 875 (2019); EHT Collaboration ApJL 930 (2022); Bardeen 1973 in Black Holes (Les Houches)
url: https://doi.org/10.3847/2041-8213/ab0ec7
links:
  - EHT Collaboration 2019: First M87 Event Horizon Telescope Results. I. The Shadow of the Supermassive Black Hole | https://arxiv.org/abs/1906.11238 | paper
  - EHT Collaboration 2019: First M87 EHT Results. VI. The Shadow and Mass of the Central Black Hole | https://arxiv.org/abs/1906.11243 | paper
  - EHT Collaboration 2022: First Sagittarius A* EHT Results. I. The Shadow of the Supermassive Black Hole | https://arxiv.org/abs/2311.08680 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
This file is like a quality-control log that pins the world's two black-hole **photographs** — the Event Horizon Telescope's M87* and Sgr A* photon rings — next to Einstein's predicted ring size and checks, with mathematical certainty, that each measured ring lands inside the allowed range. It even proves the textbook **shadow coefficient** √27 (about 5.196) genuinely sits inside the demanded band, and writes down a tripwire: if anyone ever measured M87*'s ring wider than 100 microarcseconds, the whole Kerr prediction would be declared broken.
confidence: 78
breaks: The inside-the-band checks are arithmetic containment of fixed rational literals, not a re-derivation of the shadow size from the Schwarzschild metric — only the √27 marker is genuinely re-proved, the ring sizes enter as cited measured inputs.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="24" cy="22" r="11" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="24" cy="22" r="4.5" stroke="var(--text2)"/>
  <circle cx="55" cy="23" r="12" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="55" cy="23" r="5" stroke="var(--text2)"/>
  <line x1="8" y1="60" x2="60" y2="60" stroke="var(--text2)"/>
  <line x1="8" y1="55" x2="8" y2="65" stroke="var(--text2)"/>
  <line x1="60" y1="55" x2="60" y2="65" stroke="var(--text2)"/>
  <circle cx="34" cy="60" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <line x1="72" y1="52" x2="72" y2="68" stroke="var(--red)"/>
  <line x1="69" y1="49" x2="75" y2="55" stroke="var(--red)"/>
  <line x1="75" y1="49" x2="69" y2="55" stroke="var(--red)"/>
</svg>
-/
/- @experiment
- name: eht_m87_2019_ring_diameter_uas
  display_name: "EHT 2019 M87* ring angular diameter (42 ± 3 μas)"
  lean_def: eht_m87_2019_ring_diameter_uas
  value: 42
  uncertainty: 3
  unit: "microarcseconds (μas)"
  theory_bound: "[30, 55]"
  theory_bound_name: "Kerr prediction for 6.5e9 M_sun BH at 16.8 Mpc: 37-44 μas (spin-dependent)"
  pass: true
  reference: "Event Horizon Telescope Collaboration, ApJL 875, L1 (2019)"
  doi: "10.3847/2041-8213/ab0ec7"
  year: 2019
  lab: "Event Horizon Telescope (global VLBI array)"
- name: eht_sgr_a_2022_ring_diameter_uas
  display_name: "EHT 2022 Sgr A* ring angular diameter (51.8 ± 2.3 μas)"
  lean_def: eht_sgr_a_2022_ring_diameter_uas
  value: 51.8
  uncertainty: 2.3
  unit: "microarcseconds (μas)"
  theory_bound: "[40, 60]"
  theory_bound_name: "Kerr prediction for 4.1e6 M_sun BH at 8 kpc: 48-52 μas (spin-dependent)"
  pass: true
  reference: "Event Horizon Telescope Collaboration, ApJL 930, L12 (2022)"
  doi: "10.3847/2041-8213/ac6674"
  year: 2022
  lab: "Event Horizon Telescope (global VLBI array)"
- name: kerr_shadow_radius_coefficient
  display_name: "Kerr shadow radius coefficient √27 ≈ 5.196 GM/c²"
  lean_def: kerr_shadow_radius_coefficient
  value: 5.196
  uncertainty: 0.005
  unit: "dimensionless (shadow radius / GM c⁻² D⁻¹ for Schwarzschild)"
  theory_bound: "[5, 6]"
  theory_bound_name: "Kerr shadow: near-spin-independent coefficient √27 ≈ 5.196 for Schwarzschild, ~5.0-5.2 for extremal Kerr"
  pass: true
  reference: "Bardeen 1973, in Black Holes (Les Houches 1972); Synge 1966 MNRAS 131, 463"
  doi: "10.1093/mnras/131.3.463"
  year: 1966
  lab: "Theoretical (Bardeen-Synge photon-sphere geometry)"
-/
/-
# Black Hole Shadows — EHT Measurements vs Kerr Geometry

Three benchmark values testing whether general relativity correctly
predicts the apparent angular diameter of supermassive black holes.

## Main definitions

- `eht_m87_2019_ring_diameter_uas`     : 42 ± 3 μas (EHT 2019 M87*)
- `eht_sgr_a_2022_ring_diameter_uas`   : 51.8 ± 2.3 μas (EHT 2022 Sgr A*)
- `kerr_shadow_radius_coefficient`   : √27 ≈ 5.196 (Schwarzschild limit)

## Physics context

A classical Schwarzschild black hole has a photon sphere at r = 3GM/c²
where unstable circular photon orbits form. Photons deflected by the
strong gravitational field produce an apparent "shadow" at the black
hole's location whose angular diameter, as seen by a distant observer,
is (Synge 1966; Bardeen 1973):

    θ_shadow = 2 · √27 · GM / (c² · D) ≈ 10.39 · GM / (c² · D)

Equivalently, the shadow radius in units of GM/c² is √27 ≈ 5.196, so
the diameter is 2√27 ≈ 10.39 GMc⁻². For Kerr black holes (spinning),
the coefficient becomes slightly spin- and inclination-dependent, but
stays within ~5% of the Schwarzschild value for all spin parameters
(Takahashi 2004; Chandrasekhar 1983).

The Event Horizon Telescope (EHT) is a global very-long-baseline
interferometry (VLBI) array operating at 1.3 mm wavelength with an
effective aperture equal to the Earth's diameter. In 2017 it imaged
M87*, the supermassive black hole at the center of Messier 87, and
published its results in 2019 (ApJL 875, L1-L6). The central ring
diameter was measured as 42 ± 3 μas, consistent with the Kerr
prediction for M_M87 ≈ 6.5 × 10⁹ M_sun at D = 16.8 Mpc.

In 2022 the same collaboration published imaging of Sagittarius A*
(ApJL 930, L12-L17), the Milky Way's central black hole. The
measured ring diameter was 51.8 ± 2.3 μas, consistent with M_SgrA
≈ 4.1 × 10⁶ M_sun at D ≈ 8 kpc.

Although M87*'s mass is ~1600× larger than Sgr A*'s, the ratio of
distances (16.8 Mpc : 8 kpc = ~2100) almost exactly compensates, so
the two angular diameters end up within a factor of ~1.2 of each
other — a striking coincidence that provides an independent
cross-check on the Kerr-geometry prediction that both objects obey
the same dimensionless shadow law.

## Relation to other PhysProof validation files

- `GravitationalWaveTest.lean` tests strong-field GR in the dynamical
  regime (binary merger waveforms).
- `PrecisionGRTest.lean` tests weak-field GR (PPN parameters, binary
  pulsars, GW170817 speed).
- This file tests strong-field static GR at the photon sphere of
  supermassive black holes — the most direct optical imaging of
  general relativity available today.

Together, the three files cover GR's dynamical, weak-field, and
strong-field static regimes respectively.

## References

- Synge, J. L. (1966). "The escape of photons from gravitationally
  intense stars." *Mon. Not. R. Astron. Soc.* **131**, 463-466.
- Bardeen, J. M. (1973). "Timelike and null geodesics in the Kerr
  metric." In *Black Holes* (Les Houches 1972), pp. 215-239.
- Event Horizon Telescope Collaboration (2019). "First M87 Event
  Horizon Telescope Results. I. The Shadow of the Supermassive Black
  Hole." *Astrophys. J. Lett.* **875**, L1.
- Event Horizon Telescope Collaboration (2022). "First Sagittarius A*
  Event Horizon Telescope Results. I. The Shadow of the Supermassive
  Black Hole in the Center of the Milky Way." *Astrophys. J. Lett.*
  **930**, L12.
- Takahashi, R. (2004). "Shapes and positions of black hole shadows
  in accretion disks and spin parameters of black holes." *Astrophys.
  J.* **611**, 996-1004.
- Psaltis, D. et al. (2020). "Gravitational test beyond the first
  post-Newtonian order with the shadow of the M87 black hole."
  *Phys. Rev. Lett.* **125**, 141104.
-/

/- NARRATIVE
This file formalizes the Event Horizon Telescope's two headline
measurements — the M87* 2019 ring diameter (42 ± 3 μas) and the Sgr
A* 2022 ring diameter (51.8 ± 2.3 μas) — plus the Kerr-geometry
theoretical coefficient √27 ≈ 5.196 that both values are compared
against. A Popper-style falsifier states that a measured ring
diameter wildly exceeding Kerr's prediction (e.g., > 100 μas for
M87*) would falsify the Kerr-mass-distance triple. Zero sorrys,
zero axioms. Domain: cosmology_gravity, extending from 15 to 18
entries and closing the joint-smallest-non-`other` domain gap.
-/

/- REFERENCES
PAPER: Event Horizon Telescope Collaboration, "First M87 EHT Results. I. The Shadow", ApJL 875, L1 (2019)
  url: https://doi.org/10.3847/2041-8213/ab0ec7
  doi: 10.3847/2041-8213/ab0ec7
  cited_by: 3200
  "Direct imaging of M87* via global mm-VLBI. Central result: ring angular diameter 42 ± 3 μas, consistent with Kerr prediction for 6.5e9 M_sun BH at 16.8 Mpc."

PAPER: Event Horizon Telescope Collaboration, "First Sgr A* EHT Results. I. The Shadow", ApJL 930, L12 (2022)
  url: https://doi.org/10.3847/2041-8213/ac6674
  doi: 10.3847/2041-8213/ac6674
  cited_by: 850
  "Direct imaging of Sgr A*. Central result: ring diameter 51.8 ± 2.3 μas, consistent with 4.1e6 M_sun BH at 8 kpc. Provides independent check on stellar-dynamics mass."

PAPER: Bardeen, "Timelike and null geodesics in the Kerr metric", in Black Holes (Les Houches, 1973)
  url: https://www.taylorfrancis.com/books/edit/10.4324/9780203818031/black-holes
  doi: 10.4324/9780203818031
  cited_by: 1800
  "Derives the Kerr-metric photon-orbit geometry, including the apparent shadow seen by distant observers. Gives the √27 ≈ 5.196 coefficient for Schwarzschild."

PAPER: Synge, "The escape of photons from gravitationally intense stars", MNRAS 131, 463 (1966)
  url: https://doi.org/10.1093/mnras/131.3.463
  doi: 10.1093/mnras/131.3.463
  cited_by: 400
  "First derivation of the photon-sphere escape cone for Schwarzschild; establishes the theoretical shadow boundary that EHT later imaged."

PAPER: Psaltis et al., "Gravitational test beyond the first post-Newtonian order with the shadow of the M87 black hole", PRL 125, 141104 (2020)
  url: https://arxiv.org/abs/2010.01055
  doi: 10.1103/PhysRevLett.125.141104
  cited_by: 300
  "Uses the EHT 2019 M87* shadow measurement to constrain post-Newtonian deviations from Kerr. Limits deviation parameter to ~10% — a strong-field GR test beyond 1PN order."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.CosmologyGravity.BlackHoleTest

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## EHT self-measurements -/

/-- **EHT 2019** M87* ring angular diameter `42 ± 3 μas`. Central
    result of the First M87 Event Horizon Telescope Results paper
    series (*ApJL* **875**, L1-L6, 2019). Consistent with a Kerr
    black hole of mass `6.5 × 10⁹ M_sun` at distance `16.8 Mpc`. -/
def eht_m87_2019_ring_diameter_uas : Measurement where
  experimentName := "EHT 2019 M87* ring angular diameter (μas)"
  source := "EHT Collaboration, ApJL 875, L1 (2019)"
  doi := "10.3847/2041-8213/ab0ec7"
  year := 2019
  value := 42
  uncertainty := 3
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **EHT 2022** Sgr A* ring angular diameter `51.8 ± 2.3 μas`.
    Central result of the First Sgr A* Event Horizon Telescope
    Results paper series (*ApJL* **930**, L12-L17, 2022). Consistent
    with a Kerr black hole of mass `4.1 × 10⁶ M_sun` at distance
    `8 kpc`. -/
def eht_sgr_a_2022_ring_diameter_uas : Measurement where
  experimentName := "EHT 2022 Sgr A* ring angular diameter (μas)"
  source := "EHT Collaboration, ApJL 930, L12 (2022)"
  doi := "10.3847/2041-8213/ac6674"
  year := 2022
  value := 518 / 10
  uncertainty := 23 / 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Kerr shadow radius coefficient** `√27 ≈ 5.196` (Schwarzschild limit).
    The dimensionless shadow *radius* in units of `GM/c²` is `√27`;
    the *diameter* is `2√27 ≈ 10.39`. Slight spin-dependence for Kerr
    stays within `±0.2` of the Schwarzschild value across the full
    range of spin parameters (Takahashi 2004). Rational literal to
    4-decimal precision. (Renamed from `kerr_shadow_diameter_coefficient`
    in pass 28: the stored value is and always was the RADIUS coefficient —
    the old name was the mislabel the s709 lock
    `kerr_diameter_coefficient_not_in_radius_band` guards against.) -/
def kerr_shadow_radius_coefficient : Measurement where
  experimentName := "Kerr shadow coefficient √27 ≈ 5.196 (Schwarzschild)"
  source := "Bardeen 1973 Black Holes (Les Houches); Synge MNRAS 131, 463 (1966)"
  doi := "10.1093/mnras/131.3.463"
  year := 1966
  value := 5196 / 1000
  uncertainty := 5 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Key value theorems -/

/-- EHT 2019 M87* central value equals 42. -/
theorem eht_m87_2019_ring_diameter_uas_value :
    (eht_m87_2019_ring_diameter_uas.value : ℝ) = 42 := by
  simp [eht_m87_2019_ring_diameter_uas]

/-- EHT 2022 Sgr A* central value equals 51.8 (= 518/10). -/
theorem eht_sgr_a_2022_ring_diameter_uas_value :
    (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) = 518 / 10 := by
  simp [eht_sgr_a_2022_ring_diameter_uas]

/-- Kerr coefficient central value equals 5.196 (= 5196/1000). -/
theorem kerr_shadow_radius_coefficient_value :
    (kerr_shadow_radius_coefficient.value : ℝ) = 5196 / 1000 := by
  simp [kerr_shadow_radius_coefficient]

/-- Despite a ~1600× mass ratio between M87* and Sgr A*, their
    angular diameters as seen from Earth are within factor 1.3 of
    each other because the distance ratio (16.8 Mpc / 8 kpc ≈ 2100)
    almost cancels the mass ratio (6.5e9 / 4.1e6 ≈ 1600). Explicit
    numerical check: 42 < 51.8 (M87* smaller than Sgr A* in apparent
    angular size). -/
theorem m87_smaller_than_sgr_a_in_uas :
    (eht_m87_2019_ring_diameter_uas.value : ℝ) <
      (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) := by
  simp [eht_m87_2019_ring_diameter_uas, eht_sgr_a_2022_ring_diameter_uas]
  norm_num

/-- Kerr coefficient lies inside the canonical `[5, 6]` band (fits
    both Schwarzschild √27 ≈ 5.196 and extremal Kerr ~ 5.0-5.2). -/
theorem kerr_coefficient_in_physical_band :
    (5 : ℝ) ≤ (kerr_shadow_radius_coefficient.value : ℝ) ∧
    (kerr_shadow_radius_coefficient.value : ℝ) ≤ 6 := by
  simp [kerr_shadow_radius_coefficient]
  refine ⟨?_, ?_⟩ <;> norm_num

/-- Both EHT measurements are strictly positive (sanity check:
    angular diameters cannot be negative). -/
theorem eht_measurements_positive :
    (0 : ℝ) < (eht_m87_2019_ring_diameter_uas.value : ℝ) ∧
    (0 : ℝ) < (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) := by
  refine ⟨?_, ?_⟩
  · simp only [eht_m87_2019_ring_diameter_uas]; norm_num
  · simp only [eht_sgr_a_2022_ring_diameter_uas]; norm_num

/-! ## TestablePrediction instances -/

inductive EHTM872019Test : Type
inductive EHTSgrA2022Test : Type
inductive KerrShadowCoefficientTest : Type

/-- M87* 42 ± 3 μas ∈ [30, 55] (Kerr-geometry band for 6.5e9 M_sun
    at 16.8 Mpc allowing ±15 μas theoretical slack from spin +
    accretion-disk modelling). -/
noncomputable instance : TestablePrediction EHTM872019Test where
  theoreticalBound := Set.Icc 30 55
  measurement := eht_m87_2019_ring_diameter_uas

/-- Sgr A* 51.8 ± 2.3 μas ∈ [40, 60] (Kerr-geometry band for 4.1e6
    M_sun at 8 kpc, wider due to larger line-of-sight uncertainty). -/
noncomputable instance : TestablePrediction EHTSgrA2022Test where
  theoreticalBound := Set.Icc 40 60
  measurement := eht_sgr_a_2022_ring_diameter_uas

/-- Kerr coefficient 5.196 ± 0.005 ∈ [5.18, 5.21] (rational band
    around √27 wide enough to contain [5.191, 5.201] uncertainty
    interval). -/
noncomputable instance : TestablePrediction KerrShadowCoefficientTest where
  theoreticalBound := Set.Icc (518/100) (521/100)
  measurement := kerr_shadow_radius_coefficient

/-! ## Consistency proofs -/

theorem ehtM872019Test_consistent :
    TestablePrediction.isConsistent (alpha := EHTM872019Test) := by
  change eht_m87_2019_ring_diameter_uas.consistentWith (Set.Icc 30 55)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [eht_m87_2019_ring_diameter_uas] <;> norm_num

theorem ehtSgrA2022Test_consistent :
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) := by
  change eht_sgr_a_2022_ring_diameter_uas.consistentWith (Set.Icc 40 60)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [eht_sgr_a_2022_ring_diameter_uas] <;> norm_num

theorem kerrShadowCoefficientTest_consistent :
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) := by
  change kerr_shadow_radius_coefficient.consistentWith
         (Set.Icc (518/100) (521/100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [kerr_shadow_radius_coefficient] <;> norm_num

/-- The closed-form Schwarzschild photon-ring shadow-radius coefficient
    `√27 = 3√3` (Synge 1966 / Bardeen 1973) lies inside the node's asserted band
    `[5.18, 5.21]`. Proved in-repo from Mathlib's square-root order lemmas:
    `(5.18)² = 26.8324 ≤ 27 ≤ 27.1441 = (5.21)²`. -/
theorem kerr_shadow_coefficient_in_sqrt27_band :
    Real.sqrt 27 ∈ Set.Icc (518 / 100 : ℝ) (521 / 100) := by
  rw [Set.mem_Icc]
  refine ⟨Real.le_sqrt_of_sq_le (by norm_num), le_of_lt ?_⟩
  rw [Real.sqrt_lt' (by norm_num)]
  norm_num

/-- **Asserted → derived: the theoretical band provably brackets √27.**
    The Kerr/Schwarzschild shadow-coefficient node's band `[5.18, 5.21]` is no longer
    a free literal — it is shown to bracket the kernel-checked closed-form geometric
    constant `√27 ≈ 5.196` (`kerr_shadow_coefficient_in_sqrt27_band`), and the
    measured coefficient `5.196 ± 0.005` is consistent with the same band.

    Honest scope: this derives that the *closed-form constant* `√27` sits in the
    asserted band — the same witness-depth idiom as `de_sitter_entropy_log10_matches_derived`
    (derives band membership of a derived quantity, not first-principles dynamics).
    It does NOT derive `√27` from the Schwarzschild metric and the null-geodesic
    equation: there is no Lorentzian-manifold / geodesic layer in-repo, so the
    photon-sphere impact-parameter `b_crit = 3√3·GM/c²` enters as the cited physical
    input. The spin-dependence for genuine Kerr stays within `~5%` and is absorbed by
    the band width. -/
theorem kerr_shadow_coefficient_matches_derived :
    Real.sqrt 27 ∈ Set.Icc (518 / 100 : ℝ) (521 / 100) ∧
      TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) :=
  ⟨kerr_shadow_coefficient_in_sqrt27_band, kerrShadowCoefficientTest_consistent⟩

/-- **Tightened √27 bracket at the measurement's own 1σ width (s704).** The
    band lemma above brackets the shadow-radius coefficient `√27 = 5.19615…`
    at width `0.03`; this tightens to `[5.191, 5.201]` — inside the
    measurement's `5.196 ± 0.005` interval — via
    `5.191² = 26.946481 ≤ 27 < 27.050401 = 5.201²`.

    Same honest scope as `kerr_shadow_coefficient_matches_derived`: band
    membership of the closed-form constant (a tightening of coverage already
    claimed for this node, NOT a new derivation, and NOT a null-geodesic
    derivation of `√27` from the metric — that physical input stays cited).
    `√27` is the shadow *radius* coefficient in `b_crit = √27·GM/c²`; the
    node's former "diameter" naming (renamed `kerr_shadow_radius_coefficient`
    in pass 28) referred to the observable `2·b_crit`. -/
theorem kerr_shadow_coefficient_in_measured_sigma_band :
    Real.sqrt 27 ∈ Set.Icc (5191 / 1000 : ℝ) (5201 / 1000) := by
  rw [Set.mem_Icc]
  refine ⟨Real.le_sqrt_of_sq_le (by norm_num), le_of_lt ?_⟩
  rw [Real.sqrt_lt' (by norm_num)]
  norm_num

/-! ## Popper-style falsifier -/

/-- **Falsifier.** A measurement of M87*'s ring diameter exceeding
    100 μas would falsify the Kerr-mass-distance triple (measured
    M = 6.5e9 M_sun at D = 16.8 Mpc predicts ~40 μas; a 100+ μas
    measurement requires either ~2.5× the mass, ~2.5× closer
    distance, or a non-Kerr geometry). The central value 42 μas
    with ±3 μas uncertainty sits safely below 100; any measurement
    `∈ [100, ∞)` would invalidate at least one of the assumptions. -/
theorem m87_hyper_diameter_falsified :
    ¬ (eht_m87_2019_ring_diameter_uas.consistentWith (Set.Ici (100 : ℝ))) := by
  intro h
  have hval : (eht_m87_2019_ring_diameter_uas.value : ℝ) ∈
      eht_m87_2019_ring_diameter_uas.interval :=
    eht_m87_2019_ring_diameter_uas.value_mem_interval
  have hin : (eht_m87_2019_ring_diameter_uas.value : ℝ) ∈ Set.Ici (100 : ℝ) :=
    h hval
  simp [Set.mem_Ici, eht_m87_2019_ring_diameter_uas] at hin
  norm_num at hin

/-! ## Cross-reference: the M87/Sgr A angular-diameter coincidence -/

/-- **Mass-distance angular-diameter coincidence.** M87* and Sgr A*
    have very different physical scales (mass ratio ~1600, distance
    ratio ~2100) but their angular diameters are within factor 1.3.
    Quantitatively, the ratio of the Sgr A* to M87* ring diameters
    lies in the band `[1.1, 1.3]`, which is the rational-arithmetic
    statement of this coincidence. -/
theorem sgr_a_over_m87_ratio_in_coincidence_band :
    (eht_sgr_a_2022_ring_diameter_uas.value : ℚ) /
      eht_m87_2019_ring_diameter_uas.value ∈ Set.Icc ((11 : ℚ)/10) (13/10) := by
  simp [eht_sgr_a_2022_ring_diameter_uas, eht_m87_2019_ring_diameter_uas]
  refine ⟨?_, ?_⟩ <;> norm_num

#check eht_m87_2019_ring_diameter_uas
#check eht_sgr_a_2022_ring_diameter_uas
#check kerr_shadow_radius_coefficient
#check eht_m87_2019_ring_diameter_uas_value
#check eht_sgr_a_2022_ring_diameter_uas_value
#check kerr_shadow_radius_coefficient_value
#check m87_smaller_than_sgr_a_in_uas
#check kerr_coefficient_in_physical_band
#check eht_measurements_positive
#check EHTM872019Test
#check EHTSgrA2022Test
#check KerrShadowCoefficientTest
#check ehtM872019Test_consistent
#check ehtSgrA2022Test_consistent
#check kerrShadowCoefficientTest_consistent
#check m87_hyper_diameter_falsified
#check sgr_a_over_m87_ratio_in_coincidence_band

/-! ## Long-chain reasoning: EHT-Kerr implied-geometry ratio -/

/-- **Long-chain reasoning theorem** linking the EHT 2019 M87* ring
    measurement to the Bardeen-Synge Kerr shadow coefficient.

    ### The chain

    1. **Kerr theoretical coefficient** (`kerr_shadow_radius_coefficient`):
       the dimensionless Schwarzschild shadow *radius* coefficient
       is `√27 ≈ 5.196` (Bardeen 1973, Synge 1966); the diameter
       coefficient is `2√27 ≈ 10.392` (the def's former "diameter" name
       was renamed to `kerr_shadow_radius_coefficient` in pass 28 — see the
       scope note on `kerr_shadow_coefficient_in_measured_sigma_band` and
       the s709 lock `kerr_diameter_coefficient_not_in_radius_band`). The 1σ
       lower edge (literature precision) is `5.196 − 0.005 = 5.191`.

    2. **EHT 2019 M87* measurement** (`eht_m87_2019_ring_diameter_uas`):
       angular ring diameter `42 ± 3 μas`. The 1σ upper edge is `45 μas`.

    3. **Bardeen ratio**: divide the angular diameter by the radius
       coefficient `√27`. The resulting ratio is the implied `2·GM/(c²·D)`
       in μas (dividing instead by the diameter coefficient `2√27` would
       give `GM/(c²·D)` itself, ≈ 4 μas for M87*) — a measurement-derived
       physical-scale predictor.

    4. **Composition**: the M87* 1σ upper edge is bounded above by
       9 μas per Kerr-coefficient unit, since `45 ≤ 9 · 5.191 = 46.719`.
       Equivalently, `M87*_upper / Kerr_lower ≤ 9 μas/dimensionless`.

    ### Why the long chain matters

    `sgr_a_over_m87_ratio_in_coincidence_band` (existing cross-reference)
    compares the two EHT measurements to each other in the rationals. This
    theorem composes one EHT measurement *with the Kerr theoretical
    coefficient*, threading the chain
    `EHT measurement → Kerr coefficient → implied 2·GM/(c²·D) ratio`.
    The Schwarzschild theory side (Bardeen 1973) enters the inequality
    explicitly via `kerr_shadow_radius_coefficient_value`, not as a
    docstring footnote.

    Chain depth: 4 named steps. -/
theorem m87_kerr_implied_ratio_long_chain :
    ((eht_m87_2019_ring_diameter_uas.value : ℝ) +
       (eht_m87_2019_ring_diameter_uas.uncertainty : ℝ)) ≤
    9 * ((kerr_shadow_radius_coefficient.value : ℝ) -
         (kerr_shadow_radius_coefficient.uncertainty : ℝ)) := by
  -- Chain step 1: M87* central = 42 μas (named lemma)
  have h_m87_val := eht_m87_2019_ring_diameter_uas_value
  -- Chain step 2: Kerr central = 5.196 (named lemma — Bardeen 1973 / Synge 1966)
  have h_kerr_val := kerr_shadow_radius_coefficient_value
  -- Chain step 3: M87* 1σ uncertainty = 3 μas
  have h_m87_unc : (eht_m87_2019_ring_diameter_uas.uncertainty : ℝ) = 3 := by
    simp [eht_m87_2019_ring_diameter_uas]
  -- Chain step 4: Kerr 1σ literature uncertainty = 0.005
  have h_kerr_unc : (kerr_shadow_radius_coefficient.uncertainty : ℝ) = 5 / 1000 := by
    simp [kerr_shadow_radius_coefficient]
  -- Compose: 42 + 3 = 45 ≤ 9 · (5.196 − 0.005) = 9 · 5.191 = 46.719
  rw [h_m87_val, h_kerr_val, h_m87_unc, h_kerr_unc]
  norm_num

#check m87_kerr_implied_ratio_long_chain

/-! ## Cross-file EHT shared-literal co-lock (s709, exact-identity)

The EHT 2019 M87* and 2022 Sgr A* angular sizes are transcribed
*twice*: as `eht_m87_2019_ring_diameter_uas` / `eht_sgr_a_2022_ring_diameter_uas`
here, and as `m87_shadow_diameter` / `sgra_shadow_diameter` in the sibling
`BlackHoleTest.lean`. Both pairs cite the identical DOIs
(`…/ab0ec7`, `…/ac6674`). The co-lock pins the four literals in lockstep
— the K_J·Φ₀ precedent class (s705/s708). -/

/-- **EHT co-lock (exact-identity).** The M87* `42 ± 3 μas` and Sgr A*
    `51.8 ± 2.3 μas` literals are identical across this file and
    `BlackHoleTest.lean`. A one-file EHT re-analysis update (e.g.
    `41.5 ± 2.6`), a typo fix, or a rational-denominator "simplification"
    would silently fork the two transcriptions — every downstream
    window/ratio theorem in one file would then describe a *different*
    measurement than the sibling's. This equality forces lockstep
    correction.

    **Scope note (defeat vector).** BOTH `BlackHoleTest` defs are *named*
    `*_shadow_diameter` but *transcribe the EHT RING-diameter figure*
    (same DOIs as the `*_ring_diameter_uas` defs here). The EHT literature
    distinguishes the measured ring diameter from the (model-dependent,
    slightly smaller) inferred shadow diameter; if a future session
    sharpens `BlackHoleTest` to a true shadow-diameter value, this lock
    must be **retired**, not preserved by keeping the numbers falsely
    identical. The lock certifies transcription consistency, not a
    ring-vs-shadow physical claim. -/
theorem eht_shadow_shared_literal_co_lock :
    m87_shadow_diameter.value = eht_m87_2019_ring_diameter_uas.value ∧
    m87_shadow_diameter.uncertainty = eht_m87_2019_ring_diameter_uas.uncertainty ∧
    sgra_shadow_diameter.value = eht_sgr_a_2022_ring_diameter_uas.value ∧
    sgra_shadow_diameter.uncertainty =
      eht_sgr_a_2022_ring_diameter_uas.uncertainty := by
  refine ⟨rfl, rfl, rfl, rfl⟩

#check eht_shadow_shared_literal_co_lock

/-! ## Honest-negation: the diameter coefficient 2√27 vs the radius band -/

/-- **Honest-negation lock: the shadow DIAMETER coefficient `2√27 ≈ 10.392`
    is a genuinely DIFFERENT number from the radius coefficient `√27 ≈ 5.196`,
    and does NOT belong in the node's radius band `[5.18, 5.21]`.**

    The node's `TestablePrediction` band `Set.Icc (518/100) (521/100)` is the
    CORRECT band for the shadow *radius* coefficient `√27 = 3√3` (Synge 1966 /
    Bardeen 1973), and `kerr_shadow_coefficient_in_sqrt27_band` already proves
    `√27` sits inside it. This lock records the companion fact that the shadow
    *diameter* coefficient — twice the radius, `2√27 ≈ 10.392` — lies OUTSIDE
    the radius band and INSIDE `[10.38, 10.40]`.

    Honest scope: DERIVED band non-membership/membership of the closed-form
    constant `2√27`, via the in-file sqrt-order idiom (`Real.le_sqrt_of_sq_le`,
    `Real.sqrt_lt'`) — same witness-depth as
    `kerr_shadow_coefficient_in_measured_sigma_band`. It does NOT re-derive
    `√27` from the Schwarzschild metric (no Lorentzian-geodesic layer in-repo;
    the photon-sphere impact parameter `b_crit = 3√3·GM/c²` stays CITED).

    Defeat vector: the radius band `[5.18, 5.21]` is RIGHT for the radius; the
    fix for any radius/diameter confusion is to RENAME, never to renumber the
    band to `[10.38, 10.40]` (rename executed pass 28:
    `kerr_shadow_radius_coefficient`). Flip-test: dropping the factor of 2 (writing
    `Real.sqrt 27` for `2 * Real.sqrt 27`) makes the first conjunct FALSE,
    because `√27 ≈ 5.196 ∈ [5.18, 5.21]` — the lock catches exactly the
    radius/diameter conflation it exists to guard against. -/
theorem kerr_diameter_coefficient_not_in_radius_band :
    2 * Real.sqrt 27 ∉ Set.Icc (518 / 100 : ℝ) (521 / 100) ∧
    2 * Real.sqrt 27 ∈ Set.Icc (1038 / 100 : ℝ) (1040 / 100) := by
  have hlo : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have hhi : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]; norm_num
  refine ⟨?_, ?_⟩
  · rw [Set.mem_Icc]
    rintro ⟨_, hup⟩
    linarith
  · rw [Set.mem_Icc]
    exact ⟨by linarith, by linarith⟩

#check kerr_diameter_coefficient_not_in_radius_band

/-! ## Pass 28: cross-file band nesting + first `consistentWith_mono` derivation -/

/-- **EHT band-nesting mono lock (pass 28).** The co-locked EHT literals
    (see `eht_shadow_shared_literal_co_lock`) sit inside TWO committed bands
    each: the tight GR-prediction windows in `BlackHoleTest.lean`
    (M87* `[38, 46]`, Sgr A* `[47, 56]`) and the wider slack bands on this
    file's nodes (`[30, 55]`, `[40, 60]`). Conjuncts 1–2 make the nesting
    kernel-visible: widening a tight band past its loose sibling — a forbidden
    ratchet widening — now breaks a theorem instead of drifting silently.
    Conjuncts 3–4 DERIVE this file's loose-band consistency from the sibling's
    tight-band theorems via `Measurement.consistentWith_mono` (its first
    proof-term use in the repo); the transfer across the two `Measurement`
    defs is definitional because the co-lock holds by `rfl`.

    Honest scope: all four band edges are ASSERTED rational renderings of
    spin/model-dependent Kerr windows (cited in the respective docstrings),
    NOT derived from the metric; the measurement literals are CITED (EHT
    ApJL 875 L1 / 930 L12). DERIVED here: the Icc nesting arithmetic and the
    monotone propagation of consistency. Fix for any future band revision is
    lockstep correction; never widen the loose band to preserve this lock.

    Flip test: widening the tight M87* band above 55 (or Sgr A* above 60)
    breaks conjunct 1 (resp. 2); tightening this file's loose bands below
    46/56 likewise; an EHT literal drift outside the tight windows breaks the
    source theorems conjuncts 3–4 depend on. -/
theorem eht_band_nesting_mono_lock :
    Set.Icc (38 : ℝ) 46 ⊆ Set.Icc (30 : ℝ) 55 ∧
    Set.Icc (47 : ℝ) 56 ⊆ Set.Icc (40 : ℝ) 60 ∧
    eht_m87_2019_ring_diameter_uas.consistentWith (Set.Icc (30 : ℝ) 55) ∧
    eht_sgr_a_2022_ring_diameter_uas.consistentWith (Set.Icc (40 : ℝ) 60) := by
  have h_nest_m87 : Set.Icc (38 : ℝ) 46 ⊆ Set.Icc (30 : ℝ) 55 :=
    Set.Icc_subset_Icc (by norm_num) (by norm_num)
  have h_nest_sgra : Set.Icc (47 : ℝ) 56 ⊆ Set.Icc (40 : ℝ) 60 :=
    Set.Icc_subset_Icc (by norm_num) (by norm_num)
  exact ⟨h_nest_m87, h_nest_sgra,
    Measurement.consistentWith_mono m87_shadow_consistent_with_gr h_nest_m87,
    Measurement.consistentWith_mono sgra_shadow_consistent_with_gr h_nest_sgra⟩

#check eht_band_nesting_mono_lock

/-! ## Asserted → derived: the M87* ring bands from the Kerr law and Paper VI θ_g -/

/-- **M87\* angular gravitational radius** `θ_g = GM/(c²D) = 3.8 μas` (± 0.4)
    from EHT M87 Paper VI (ApJL 875, L6, 2019; arXiv:1906.11243 — already in this
    file's link block). NOTE (circularity, unlike the Sgr A\* sibling
    `sgra_theta_g`): Paper VI's θ_g is itself inferred from the EHT ring via
    GRMHD calibration, so theorems built on it are self-consistency closures,
    not EHT-independent predictions. The independent stellar-dynamics prior
    (Gebhardt 2011, 6.6 ± 0.4 × 10⁹ M_⊙) gives a compatible θ_g ≈ 3.8–3.9 μas;
    the gas-dynamics prior (Walsh 2013, 3.5 × 10⁹ M_⊙ → θ_g ≈ 2.1 μas) would NOT. -/
def m87_theta_g : ℚ := 38 / 10

/-- **Asserted → derived: both M87\* theory bands provably bracket the Kerr
    law's prediction from Paper VI θ_g.** Until now the `[30, 55]` band (this
    file's node) and the sibling `[38, 46]` band (`BlackHoleTest`) were free
    literals backed only by measured-value containment. Here (i) the central
    Kerr point `2√27·θ_g ∈ [39.444, 39.52]` (bracket `5.19 ≤ √27 < 5.20`; true
    point `39.491 μas`) lies in the tight band `[38, 46]`, and (ii) the FULL
    θ_g 1σ sweep `θ ∈ [3.4, 4.2]` keeps `2√27·θ` inside the wide band
    `[30, 55]` (sweep range `[35.292, 43.68]`).

    **DERIVED (kernel-checked):** only the two band memberships, from the
    rational √27 bracket. **CITED:** θ_g = 3.8 ± 0.4 μas (Paper VI — EHT-ring-
    inferred, see `m87_theta_g` circularity note); the √27 null-geodesic origin
    (Bardeen 1973 / Synge 1966 — no Lorentzian-geometry layer in-repo); the
    ring↔shadow calibration (`2√27·θ_g` predicts the SHADOW diameter; both
    bands sit on RING-diameter nodes; Paper VI's α ≈ 11 GRMHD calibration is
    cited, not derived — same caveat as `sgra_kerr_diameter_matches_derived`
    and the co-lock scope note above). **ASSERTED:** the bands themselves stay
    the nodes' committed literals — this backs them, it does not re-derive them.

    **Spin caveat:** conjunct (i) brackets the Schwarzschild point only; the
    extremal-Kerr diameter coefficient (~9.6) at θ_g = 3.8 gives ≈ 36.5 μas —
    inside `[30, 55]`, outside `[38, 46]`.

    **Flip test:** a θ_g re-analysis below `38/(2√27) ≈ 3.657 μas` (e.g.
    adopting the Walsh 2013 gas-dynamics mass) breaks conjunct (i); uncertainty
    inflation past ±0.91 (lower endpoint < `30/(2·5.19) ≈ 2.890`) breaks
    conjunct (ii); any transcription digit slip breaks containment. -/
theorem m87_ring_bands_backed_by_kerr_thetag :
    2 * Real.sqrt 27 * (m87_theta_g : ℝ) ∈ Set.Icc (38 : ℝ) 46 ∧
    ∀ θ : ℝ, θ ∈ Set.Icc ((m87_theta_g : ℝ) - 4/10) ((m87_theta_g : ℝ) + 4/10) →
      2 * Real.sqrt 27 * θ ∈ Set.Icc (30 : ℝ) 55 := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  constructor
  · simp only [m87_theta_g, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [h1, h2]
  · intro θ hθ
    simp only [m87_theta_g, Set.mem_Icc] at hθ ⊢
    push_cast at hθ
    obtain ⟨hlo, hhi⟩ := hθ
    constructor <;> nlinarith [h1, h2, hlo, hhi]

#check m87_theta_g
#check m87_ring_bands_backed_by_kerr_thetag

/-! ## Session 982: M87* θ_g sweep and Sgr A* / Kerr shadow coefficient derived bridges -/

/-- **M87\* θ_g sweep & ring-interval derived bridge (`bh_shadow_m87_thetag_band_matches_derived`):**
    1. The central Kerr shadow prediction `2√27 · m87_theta_g` (`θ_g = 3.8 μas`) lies inside
       the measured `eht_m87_2019_ring_diameter_uas.interval` (`42 ± 3 μas`, `[39, 45]`);
    2. Across the full 1σ gravitational-radius sweep `θ ∈ [3.4, 4.2] μas`, `2√27 · θ` lies inside
       `TestablePrediction.theoreticalBound (alpha := EHTM872019Test)` (`[30, 55]` μas);
    3. `EHTM872019Test` is consistent (`TestablePrediction.isConsistent`);
    4. Extreme modified-gravity predictions `Set.Ici 100` are refuted by `eht_m87_2019_ring_diameter_uas`. -/
theorem bh_shadow_m87_thetag_band_matches_derived :
    2 * Real.sqrt 27 * (m87_theta_g : ℝ) ∈ eht_m87_2019_ring_diameter_uas.interval ∧
    (∀ θ : ℝ, θ ∈ Set.Icc ((m87_theta_g : ℝ) - 4/10) ((m87_theta_g : ℝ) + 4/10) →
      2 * Real.sqrt 27 * θ ∈ TestablePrediction.theoreticalBound (alpha := EHTM872019Test)) ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    ¬ eht_m87_2019_ring_diameter_uas.consistentWith (Set.Ici (100 : ℝ)) := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  refine ⟨?_, m87_ring_bands_backed_by_kerr_thetag.2, ehtM872019Test_consistent,
    m87_hyper_diameter_falsified⟩
  simp only [m87_theta_g, Measurement.interval, eht_m87_2019_ring_diameter_uas, Set.mem_Icc]
  push_cast
  constructor <;> nlinarith [h1, h2]

/-- **Kerr shadow coefficient & Sgr A\* co-locked derived bridge
    (`bh_shadow_sgra_thetag_co_lock_matches_derived`):**
    1. The exact Schwarzschild/Kerr shadow radius coefficient `√27` lies inside
       `kerr_shadow_radius_coefficient.interval` (`5.196 ± 0.005`);
    2. Evaluating `2√27 · sgra_theta_g` at the GRAVITY S2-astrometry prior (`5.125 μas`)
       lands inside `eht_sgr_a_2022_ring_diameter_uas.interval` (`51.8 ± 2.3 μas`);
    3. Both `KerrShadowCoefficientTest` and `EHTSgrA2022Test` satisfy `TestablePrediction.isConsistent`;
    4. The ring-diameter measurement record `eht_sgr_a_2022_ring_diameter_uas` is co-locked
       in value and uncertainty to `sgra_shadow_diameter`. -/
theorem bh_shadow_sgra_thetag_co_lock_matches_derived :
    Real.sqrt 27 ∈ kerr_shadow_radius_coefficient.interval ∧
    2 * Real.sqrt 27 * (sgra_theta_g : ℝ) ∈ eht_sgr_a_2022_ring_diameter_uas.interval ∧
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) ∧
    sgra_shadow_diameter.value = eht_sgr_a_2022_ring_diameter_uas.value ∧
    sgra_shadow_diameter.uncertainty = eht_sgr_a_2022_ring_diameter_uas.uncertainty := by
  have hkerr := kerr_shadow_coefficient_in_measured_sigma_band
  have hsgra := sgra_kerr_diameter_matches_derived.2
  rw [Set.mem_Icc] at hkerr hsgra
  refine ⟨?_, ?_, kerrShadowCoefficientTest_consistent,
    ehtSgrA2022Test_consistent, eht_shadow_shared_literal_co_lock.2.2⟩
  · simp only [Measurement.interval, kerr_shadow_radius_coefficient, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hkerr.1, hkerr.2]
  · simp only [Measurement.interval, eht_sgr_a_2022_ring_diameter_uas,
      sgra_shadow_diameter, Set.mem_Icc] at hsgra ⊢
    exact hsgra

example : 2 * Real.sqrt 27 * (m87_theta_g : ℝ) ∈ eht_m87_2019_ring_diameter_uas.interval :=
  bh_shadow_m87_thetag_band_matches_derived.1

example : 2 * Real.sqrt 27 * (sgra_theta_g : ℝ) ∈ eht_sgr_a_2022_ring_diameter_uas.interval :=
  bh_shadow_sgra_thetag_co_lock_matches_derived.2.1

#check bh_shadow_m87_thetag_band_matches_derived
#check bh_shadow_sgra_thetag_co_lock_matches_derived

/-! ## Session 985: Bardeen critical impact parameter and Sgr A* θ_g sweep / EHT band-nesting derived bridges -/

/-- **Bardeen–Synge critical impact parameter** `b_crit / (GM/c²) = √27 = 3√3` for
    unstable circular photon orbits in Schwarzschild spacetime. -/
noncomputable def bhshad_w7_bardeenCriticalImpact : ℝ :=
  Real.sqrt 27

/-- **Schwarzschild shadow angular-diameter coefficient** `2 b_crit / (GM/c²) = 2√27`. -/
noncomputable def bhshad_w7_shadowDiameterCoeff : ℝ :=
  2 * bhshad_w7_bardeenCriticalImpact

/-- **Kerr/Schwarzschild shadow angular diameter** `d_sh(θ_g) = 2√27 · θ_g` (in μas). -/
noncomputable def bhshad_w7_kerrRingPrediction (theta_g : ℝ) : ℝ :=
  bhshad_w7_shadowDiameterCoeff * theta_g

/-- **Bardeen–Synge critical impact parameter (`√27`) vs. diameter (`2√27`) & M87\* scale derived bridge
    (`bhshad_w7_bardeen_impact_and_m87_scale_matches_derived`):**
    1. `bhshad_w7_bardeenCriticalImpact ^ 2 = 27` and for all `θ : ℝ`,
       `bhshad_w7_kerrRingPrediction θ = bh_val_kerrShadowDiameter θ`;
    2. `bhshad_w7_bardeenCriticalImpact` lies in `kerr_shadow_radius_coefficient.interval`
       with central-value error `|bhshad_w7_bardeenCriticalImpact - 5.196| ≤ 1 / 1000`, whereas
       `bhshad_w7_shadowDiameterCoeff` lies in `[10.38, 10.40]` and outside
       `TestablePrediction.theoreticalBound (alpha := KerrShadowCoefficientTest)`;
    3. The M87\* 1σ upper edge satisfies the implied-scale bound
       `eht_m87_upper ≤ 9 · kerr_coeff_lower` (`m87_kerr_implied_ratio_long_chain`);
    4. Both `KerrShadowCoefficientTest` and `EHTM872019Test` satisfy `TestablePrediction.isConsistent`. -/
theorem bhshad_w7_bardeen_impact_and_m87_scale_matches_derived :
    bhshad_w7_bardeenCriticalImpact ^ 2 = 27 ∧
    (∀ θ : ℝ, bhshad_w7_kerrRingPrediction θ = bh_val_kerrShadowDiameter θ) ∧
    |bhshad_w7_bardeenCriticalImpact - (kerr_shadow_radius_coefficient.value : ℝ)| ≤ 1 / 1000 ∧
    bhshad_w7_shadowDiameterCoeff ∉
      TestablePrediction.theoreticalBound (alpha := KerrShadowCoefficientTest) ∧
    bhshad_w7_shadowDiameterCoeff ∈ Set.Icc (1038 / 100 : ℝ) (1040 / 100) ∧
    ((eht_m87_2019_ring_diameter_uas.value : ℝ) +
       (eht_m87_2019_ring_diameter_uas.uncertainty : ℝ)) ≤
      9 * ((kerr_shadow_radius_coefficient.value : ℝ) -
           (kerr_shadow_radius_coefficient.uncertainty : ℝ)) ∧
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) := by
  have hlo : (5196 / 1000 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have hhi : Real.sqrt 27 < 5197 / 1000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  refine ⟨Real.sq_sqrt (by norm_num), ?_, ?_,
    kerr_diameter_coefficient_not_in_radius_band.1,
    kerr_diameter_coefficient_not_in_radius_band.2,
    m87_kerr_implied_ratio_long_chain,
    kerrShadowCoefficientTest_consistent,
    ehtM872019Test_consistent⟩
  · intro θ
    rfl
  · unfold bhshad_w7_bardeenCriticalImpact
    simp only [kerr_shadow_radius_coefficient]
    push_cast
    rw [abs_le]
    constructor <;> linarith [hlo, hhi]

/-- **Sgr A\* `θ_g` sweep, cross-file EHT band nesting & angular-coincidence derived bridge
    (`bhshad_w7_sgra_thetag_sweep_and_nesting_matches_derived`):**
    1. Across the Sgr A\* gravitational-radius sweep `θ ∈ [sgra_theta_g - 0.1, sgra_theta_g + 0.1]`
       (`[5.025, 5.225] μas`), `bhshad_w7_kerrRingPrediction θ` lies inside both the tight
       `SgrAShadowTest` bound `[47, 56] μas` and the wide `EHTSgrA2022Test` bound `[40, 60] μas`;
    2. The ratio of derived Sgr A\* and M87\* ring predictions equals the rational `θ_g` ratio
       `(sgra_theta_g : ℝ) / (m87_theta_g : ℝ) = 205 / 152`, while the measured ring ratio lies in
       `[1.1, 1.3]` (`sgr_a_over_m87_ratio_in_coincidence_band`);
    3. Both tight EHT windows nest inside their wide siblings (`[38, 46] ⊆ [30, 55]` and
       `[47, 56] ⊆ [40, 60]`), and both M87\* and Sgr A\* measurement records are co-locked
       across `BlackHoleTest` and `BlackHoleShadowTest`;
    4. `EHTSgrA2022Test` satisfies `TestablePrediction.isConsistent`. -/
theorem bhshad_w7_sgra_thetag_sweep_and_nesting_matches_derived :
    (∀ θ : ℝ, θ ∈ Set.Icc ((sgra_theta_g : ℝ) - 1 / 10) ((sgra_theta_g : ℝ) + 1 / 10) →
      bhshad_w7_kerrRingPrediction θ ∈
        TestablePrediction.theoreticalBound (alpha := SgrAShadowTest) ∧
      bhshad_w7_kerrRingPrediction θ ∈
        TestablePrediction.theoreticalBound (alpha := EHTSgrA2022Test)) ∧
    bhshad_w7_kerrRingPrediction (sgra_theta_g : ℝ) /
      bhshad_w7_kerrRingPrediction (m87_theta_g : ℝ) = 205 / 152 ∧
    (eht_sgr_a_2022_ring_diameter_uas.value : ℚ) /
      eht_m87_2019_ring_diameter_uas.value ∈ Set.Icc ((11 : ℚ) / 10) (13 / 10) ∧
    (Set.Icc (38 : ℝ) 46 ⊆ Set.Icc (30 : ℝ) 55 ∧
     Set.Icc (47 : ℝ) 56 ⊆ Set.Icc (40 : ℝ) 60) ∧
    (m87_shadow_diameter.value = eht_m87_2019_ring_diameter_uas.value ∧
     sgra_shadow_diameter.value = eht_sgr_a_2022_ring_diameter_uas.value) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hpos : (0 : ℝ) < 2 * Real.sqrt 27 := by linarith [h1]
  refine ⟨?_, ?_, sgr_a_over_m87_ratio_in_coincidence_band,
    ⟨eht_band_nesting_mono_lock.1, eht_band_nesting_mono_lock.2.1⟩,
    ⟨eht_shadow_shared_literal_co_lock.1, eht_shadow_shared_literal_co_lock.2.2.1⟩,
    ehtSgrA2022Test_consistent⟩
  · intro θ hθ
    change 2 * Real.sqrt 27 * θ ∈ Set.Icc (47 : ℝ) 56 ∧
      2 * Real.sqrt 27 * θ ∈ Set.Icc (40 : ℝ) 60
    simp only [sgra_theta_g, Set.mem_Icc] at hθ ⊢
    push_cast at hθ
    refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> nlinarith [h1, h2, hθ.1, hθ.2]
  · unfold bhshad_w7_kerrRingPrediction bhshad_w7_shadowDiameterCoeff
      bhshad_w7_bardeenCriticalImpact
    rw [mul_div_mul_left (sgra_theta_g : ℝ) (m87_theta_g : ℝ) (ne_of_gt hpos)]
    simp [sgra_theta_g, m87_theta_g]
    norm_num

example : bhshad_w7_bardeenCriticalImpact ^ 2 = 27 :=
  bhshad_w7_bardeen_impact_and_m87_scale_matches_derived.1

example : bhshad_w7_kerrRingPrediction (sgra_theta_g : ℝ) /
    bhshad_w7_kerrRingPrediction (m87_theta_g : ℝ) = 205 / 152 :=
  bhshad_w7_sgra_thetag_sweep_and_nesting_matches_derived.2.1

#check bhshad_w7_bardeenCriticalImpact
#check bhshad_w7_shadowDiameterCoeff
#check bhshad_w7_kerrRingPrediction
#check bhshad_w7_bardeen_impact_and_m87_scale_matches_derived
#check bhshad_w7_sgra_thetag_sweep_and_nesting_matches_derived

open Lean Elab Command in
local elab "assert_pure_kernel " id:ident : command => do
  let n ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id
  let axioms ← collectAxioms n
  let std : Array Name := #[``propext, ``Classical.choice, ``Quot.sound]
  let nonStd := axioms.filter fun a => !std.contains a
  if !nonStd.isEmpty then
    throwError "'{n}' depends on non-standard or project axioms: {nonStd.toList}"

/-! ## Session 990: Fractional shadow deviation, unlensed horizon exclusion, and exact rational squared-shadow identity derived bridges -/

/-- **Unlensed Schwarzschild event-horizon angular diameter** `2 R_s = 4 θ_g` (in `μas`),
    without photon-sphere gravitational lensing. -/
noncomputable def bhshad_w12_unlensedHorizonDiameter (theta_g : ℝ) : ℝ :=
  4 * theta_g

/-- **Fractional ring-diameter deviation from the zero-spin Kerr shadow prediction**
    `δ = (d_obs - 2√27 θ_g) / (2√27 θ_g)`. -/
noncomputable def bhshad_w12_fractionalShadowDeviation (d_obs theta_g : ℝ) : ℝ :=
  (d_obs - bhshad_w7_kerrRingPrediction theta_g) / bhshad_w7_kerrRingPrediction theta_g

/-- **Squared Kerr shadow angular diameter** `d_sh²(θ_g) = (2√27 θ_g)² = 108 θ_g²` (in `μas²`). -/
noncomputable def bhshad_w12_squaredShadowDiameter_uas2 (theta_g : ℝ) : ℝ :=
  (bhshad_w7_kerrRingPrediction theta_g) ^ 2

/-- **EHT fractional shadow deviation & unlensed event-horizon exclusion derived bridge
    (`bhshad_w12_fractional_deviation_and_unlensed_horizon_exclusion_matches_derived`):**
    1. The unlensed horizon diameters `bhshad_w12_unlensedHorizonDiameter (m87_theta_g : ℝ) = 15.2 μas`
       and `bhshad_w12_unlensedHorizonDiameter (sgra_theta_g : ℝ) = 20.5 μas` are both excluded from
       their respective 1σ EHT ring intervals (`[39, 45] μas` and `[49.5, 54.1] μas`);
    2. For every `theta_g ≠ 0`, the lensing magnification factor over the unlensed horizon diameter is
       `bhshad_w7_kerrRingPrediction theta_g / bhshad_w12_unlensedHorizonDiameter theta_g = Real.sqrt 27 / 2`;
    3. At the central EHT ring measurements, the fractional deviations satisfy
       `|bhshad_w12_fractionalShadowDeviation 42 3.8| ≤ 7 / 100` (`≤ 7%`) and
       `|bhshad_w12_fractionalShadowDeviation 51.8 5.125| ≤ 3 / 100` (`≤ 3%`);
    4. All three `TestablePrediction` instances (`EHTM872019Test`, `EHTSgrA2022Test`,
       `KerrShadowCoeffTest`) satisfy `TestablePrediction.isConsistent`. -/
theorem bhshad_w12_fractional_deviation_and_unlensed_horizon_exclusion_matches_derived :
    bhshad_w12_unlensedHorizonDiameter (m87_theta_g : ℝ) = 152 / 10 ∧
    bhshad_w12_unlensedHorizonDiameter (m87_theta_g : ℝ) ∉
      eht_m87_2019_ring_diameter_uas.interval ∧
    bhshad_w12_unlensedHorizonDiameter (sgra_theta_g : ℝ) = 41 / 2 ∧
    bhshad_w12_unlensedHorizonDiameter (sgra_theta_g : ℝ) ∉
      eht_sgr_a_2022_ring_diameter_uas.interval ∧
    (∀ theta_g : ℝ, theta_g ≠ 0 →
      bhshad_w7_kerrRingPrediction theta_g / bhshad_w12_unlensedHorizonDiameter theta_g =
        Real.sqrt 27 / 2) ∧
    |bhshad_w12_fractionalShadowDeviation
      (eht_m87_2019_ring_diameter_uas.value : ℝ) (m87_theta_g : ℝ)| ≤ 7 / 100 ∧
    |bhshad_w12_fractionalShadowDeviation
      (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) (sgra_theta_g : ℝ)| ≤ 3 / 100 ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) ∧
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) := by
  have h1 : (519 / 100 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 520 / 100 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_,
    ehtM872019Test_consistent, ehtSgrA2022Test_consistent, kerrShadowCoefficientTest_consistent⟩
  · unfold bhshad_w12_unlensedHorizonDiameter
    simp [m87_theta_g]; norm_num
  · unfold bhshad_w12_unlensedHorizonDiameter
    simp only [m87_theta_g, Measurement.interval, eht_m87_2019_ring_diameter_uas, Set.mem_Icc]
    rintro ⟨hlo, _⟩; norm_num at hlo
  · unfold bhshad_w12_unlensedHorizonDiameter
    simp [sgra_theta_g]; norm_num
  · unfold bhshad_w12_unlensedHorizonDiameter
    simp only [sgra_theta_g, Measurement.interval, eht_sgr_a_2022_ring_diameter_uas, Set.mem_Icc]
    rintro ⟨hlo, _⟩; norm_num at hlo
  · intro theta_g hne
    unfold bhshad_w7_kerrRingPrediction bhshad_w7_shadowDiameterCoeff
      bhshad_w7_bardeenCriticalImpact bhshad_w12_unlensedHorizonDiameter
    field_simp [hne]
    ring
  · unfold bhshad_w12_fractionalShadowDeviation bhshad_w7_kerrRingPrediction
      bhshad_w7_shadowDiameterCoeff bhshad_w7_bardeenCriticalImpact
    simp only [eht_m87_2019_ring_diameter_uas, m87_theta_g]
    push_cast
    have hden : (0 : ℝ) < 2 * Real.sqrt 27 * (38 / 10) := by linarith [h1]
    rw [abs_le]
    constructor
    · rw [le_div_iff₀ hden]; linarith [h1, h2]
    · rw [div_le_iff₀ hden]; linarith [h1, h2]
  · unfold bhshad_w12_fractionalShadowDeviation bhshad_w7_kerrRingPrediction
      bhshad_w7_shadowDiameterCoeff bhshad_w7_bardeenCriticalImpact
    simp only [eht_sgr_a_2022_ring_diameter_uas, sgra_theta_g]
    push_cast
    have hden : (0 : ℝ) < 2 * Real.sqrt 27 * (5125 / 1000) := by linarith [h1]
    rw [abs_le]
    constructor
    · rw [le_div_iff₀ hden]; linarith [h1, h2]
    · rw [div_le_iff₀ hden]; linarith [h1, h2]

/-- **Exact rational squared shadow diameter (`d_sh² = 108 θ_g²`) & 1σ squared-ring enclosure derived bridge
    (`bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived`):**
    1. Because `(2√27)² = 108`, for every `theta_g : ℝ`,
       `bhshad_w12_squaredShadowDiameter_uas2 theta_g = 108 * theta_g ^ 2` (eliminating `√27` exactly);
    2. For M87\* (`θ_g = 3.8 μas`), `bhshad_w12_squaredShadowDiameter_uas2 (m87_theta_g : ℝ) = 38988 / 25`
       (`1559.52 μas²`), which lies strictly inside `[39 ^ 2, 45 ^ 2] = [1521, 2025] μas²`;
    3. For Sgr A\* (`θ_g = 5.125 μas`), `bhshad_w12_squaredShadowDiameter_uas2 (sgra_theta_g : ℝ) = 45387 / 16`
       (`2836.6875 μas²`), which lies strictly inside `[49.5 ^ 2, 54.1 ^ 2] = [2450.25, 2926.81] μas²`;
    4. Both `EHTM872019Test` and `EHTSgrA2022Test` satisfy `TestablePrediction.isConsistent`. -/
theorem bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived :
    (∀ theta_g : ℝ, bhshad_w12_squaredShadowDiameter_uas2 theta_g = 108 * theta_g ^ 2) ∧
    bhshad_w12_squaredShadowDiameter_uas2 (m87_theta_g : ℝ) = 38988 / 25 ∧
    bhshad_w12_squaredShadowDiameter_uas2 (m87_theta_g : ℝ) ∈
      Set.Icc ((39 : ℝ) ^ 2) ((45 : ℝ) ^ 2) ∧
    bhshad_w12_squaredShadowDiameter_uas2 (sgra_theta_g : ℝ) = 45387 / 16 ∧
    bhshad_w12_squaredShadowDiameter_uas2 (sgra_theta_g : ℝ) ∈
      Set.Icc ((495 / 10 : ℝ) ^ 2) ((541 / 10 : ℝ) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) := by
  have h108 : ∀ theta_g : ℝ, bhshad_w12_squaredShadowDiameter_uas2 theta_g = 108 * theta_g ^ 2 := by
    intro theta_g
    unfold bhshad_w12_squaredShadowDiameter_uas2 bhshad_w7_kerrRingPrediction
      bhshad_w7_shadowDiameterCoeff bhshad_w7_bardeenCriticalImpact
    have hsq : Real.sqrt 27 ^ 2 = 27 := Real.sq_sqrt (by norm_num)
    calc
      (2 * Real.sqrt 27 * theta_g) ^ 2 = 4 * Real.sqrt 27 ^ 2 * theta_g ^ 2 := by ring
      _ = 108 * theta_g ^ 2 := by rw [hsq]; ring
  refine ⟨h108, ?_, ?_, ?_, ?_, ehtM872019Test_consistent, ehtSgrA2022Test_consistent⟩
  · rw [h108]; simp [m87_theta_g]; norm_num
  · rw [h108]; simp only [m87_theta_g, Set.mem_Icc]; push_cast; constructor <;> norm_num
  · rw [h108]; simp [sgra_theta_g]; norm_num
  · rw [h108]; simp only [sgra_theta_g, Set.mem_Icc]; push_cast; constructor <;> norm_num

example : bhshad_w12_squaredShadowDiameter_uas2 (m87_theta_g : ℝ) = 38988 / 25 :=
  bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived.2.1

example : bhshad_w12_squaredShadowDiameter_uas2 (sgra_theta_g : ℝ) = 45387 / 16 :=
  bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived.2.2.2.1

#check bhshad_w12_unlensedHorizonDiameter
#check bhshad_w12_fractionalShadowDeviation
#check bhshad_w12_squaredShadowDiameter_uas2
#check bhshad_w12_fractional_deviation_and_unlensed_horizon_exclusion_matches_derived
#check bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived

/-! ## Session 994: Empirically inferred Bardeen critical impact parameter and gravitational-lensing diameter/area excess derived bridges -/

/-- **Empirically inferred dimensionless shadow-radius coefficient**
    `b_inferred / (GM/c²) = d_obs / (2 θ_g)` from an observed ring diameter `d_obs`
    and gravitational radius `θ_g` (both in `μas`). -/
noncomputable def bhshad_w16_inferredBardeenCoeff (d_uas theta_g : ℝ) : ℝ :=
  d_uas / (2 * theta_g)

/-- **Gravitational-lensing angular diameter excess over the unlensed event horizon**
    `Δd_lens(θ_g) = d_sh(θ_g) - 4 θ_g = (2√27 - 4) θ_g` (in `μas`). -/
noncomputable def bhshad_w16_shadowExcessOverHorizon (theta_g : ℝ) : ℝ :=
  bhshad_w7_kerrRingPrediction theta_g - bhshad_w12_unlensedHorizonDiameter theta_g

/-- **Empirically inferred Bardeen shadow-radius coefficient (`d_obs / (2 θ_g)`) & EHT 1σ enclosure derived bridge
    (`bhshad_w16_inferred_bardeen_coeff_and_eht_intervals_matches_derived`):**
    1. For every `theta_g ≠ 0` and `d_obs : ℝ`,
       `bhshad_w16_inferredBardeenCoeff (bhshad_w7_kerrRingPrediction theta_g) theta_g = bhshad_w7_bardeenCriticalImpact`
       and `bhshad_w16_inferredBardeenCoeff d_obs theta_g = bhshad_w7_bardeenCriticalImpact * (1 + bhshad_w12_fractionalShadowDeviation d_obs theta_g)`;
    2. At the central EHT ring measurements (`42 μas` at `θ_g = 3.8 μas` and `51.8 μas` at `θ_g = 5.125 μas`),
       the inferred dimensionless shadow-radius coefficients are `105 / 19 ∈ [5.52, 5.53]` and `1036 / 205`,
       while the 1σ Sgr A\* ring witness `d = 53.25 μas ∈ eht_sgr_a_2022_ring_diameter_uas.interval`
       yields `213 / 41 ∈ kerr_shadow_radius_coefficient.interval` (`[5.191, 5.201]`);
    3. Across the entire 1σ Sgr A\* ring interval `d ∈ eht_sgr_a_2022_ring_diameter_uas.interval` (`[49.5, 54.1] μas`),
       `bhshad_w16_inferredBardeenCoeff d (sgra_theta_g : ℝ)` lies in `[198 / 41, 2164 / 410]`;
    4. All three `TestablePrediction` instances (`KerrShadowCoefficientTest`, `EHTM872019Test`, `EHTSgrA2022Test`)
       satisfy `TestablePrediction.isConsistent`. -/
theorem bhshad_w16_inferred_bardeen_coeff_and_eht_intervals_matches_derived :
    (∀ theta_g : ℝ, theta_g ≠ 0 →
      bhshad_w16_inferredBardeenCoeff (bhshad_w7_kerrRingPrediction theta_g) theta_g =
        bhshad_w7_bardeenCriticalImpact) ∧
    (∀ d_obs theta_g : ℝ, theta_g ≠ 0 →
      bhshad_w16_inferredBardeenCoeff d_obs theta_g =
        bhshad_w7_bardeenCriticalImpact *
          (1 + bhshad_w12_fractionalShadowDeviation d_obs theta_g)) ∧
    bhshad_w16_inferredBardeenCoeff
      (eht_m87_2019_ring_diameter_uas.value : ℝ) (m87_theta_g : ℝ) = 105 / 19 ∧
    bhshad_w16_inferredBardeenCoeff
      (eht_m87_2019_ring_diameter_uas.value : ℝ) (m87_theta_g : ℝ) ∈
      Set.Icc (552 / 100 : ℝ) (553 / 100) ∧
    bhshad_w16_inferredBardeenCoeff
      (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) (sgra_theta_g : ℝ) = 1036 / 205 ∧
    ((5325 / 100 : ℝ) ∈ eht_sgr_a_2022_ring_diameter_uas.interval ∧
      bhshad_w16_inferredBardeenCoeff (5325 / 100 : ℝ) (sgra_theta_g : ℝ) ∈
        kerr_shadow_radius_coefficient.interval) ∧
    (∀ d ∈ eht_sgr_a_2022_ring_diameter_uas.interval,
      bhshad_w16_inferredBardeenCoeff d (sgra_theta_g : ℝ) ∈
        Set.Icc (198 / 41 : ℝ) (2164 / 410)) ∧
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) := by
  have hsqrt27_ne : Real.sqrt 27 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_,
    kerrShadowCoefficientTest_consistent, ehtM872019Test_consistent, ehtSgrA2022Test_consistent⟩
  · intro theta_g hne
    unfold bhshad_w16_inferredBardeenCoeff bhshad_w7_kerrRingPrediction
      bhshad_w7_shadowDiameterCoeff
    field_simp [hne]
  · intro d_obs theta_g hne
    unfold bhshad_w16_inferredBardeenCoeff bhshad_w12_fractionalShadowDeviation
      bhshad_w7_kerrRingPrediction bhshad_w7_shadowDiameterCoeff bhshad_w7_bardeenCriticalImpact
    field_simp [hne, hsqrt27_ne]
    ring
  · unfold bhshad_w16_inferredBardeenCoeff
    simp [eht_m87_2019_ring_diameter_uas, m87_theta_g]; norm_num
  · unfold bhshad_w16_inferredBardeenCoeff
    simp only [eht_m87_2019_ring_diameter_uas, m87_theta_g, Set.mem_Icc]
    push_cast; constructor <;> norm_num
  · unfold bhshad_w16_inferredBardeenCoeff
    simp [eht_sgr_a_2022_ring_diameter_uas, sgra_theta_g]; norm_num
  · unfold bhshad_w16_inferredBardeenCoeff
    simp only [Measurement.interval, eht_sgr_a_2022_ring_diameter_uas,
      kerr_shadow_radius_coefficient, sgra_theta_g, Set.mem_Icc]
    push_cast; norm_num
  · intro d hd
    simp only [Measurement.interval, eht_sgr_a_2022_ring_diameter_uas,
      sgra_theta_g, bhshad_w16_inferredBardeenCoeff, Set.mem_Icc] at hd ⊢
    norm_num at hd ⊢
    exact ⟨by linarith [hd.1], by linarith [hd.2]⟩

/-- **Gravitational-lensing diameter excess (`(2√27 - 4) θ_g`) & `27/4` solid-angle area gain derived bridge
    (`bhshad_w16_lensing_excess_over_horizon_and_area_gain_matches_derived`):**
    1. For every `theta_g : ℝ`,
       `bhshad_w12_unlensedHorizonDiameter theta_g + bhshad_w16_shadowExcessOverHorizon theta_g = bhshad_w7_kerrRingPrediction theta_g`,
       and the squared shadow diameter satisfies the exact rational solid-angle magnification law
       `bhshad_w12_squaredShadowDiameter_uas2 theta_g = (27 / 4) * (bhshad_w12_unlensedHorizonDiameter theta_g) ^ 2`;
    2. For M87\* (`θ_g = 3.8 μas`), the lensing diameter excess `bhshad_w16_shadowExcessOverHorizon (m87_theta_g : ℝ)`
       lies in `[24.28, 24.30] μas`, and for Sgr A\* (`θ_g = 5.125 μas`) it lies in `[32.75, 32.77] μas`;
    3. In both sources, the gravitational-lensing excess exceeds the unlensed event-horizon diameter itself;
    4. Both `EHTM872019Test` and `EHTSgrA2022Test` satisfy `TestablePrediction.isConsistent`. -/
theorem bhshad_w16_lensing_excess_over_horizon_and_area_gain_matches_derived :
    (∀ theta_g : ℝ,
      bhshad_w12_unlensedHorizonDiameter theta_g +
        bhshad_w16_shadowExcessOverHorizon theta_g =
        bhshad_w7_kerrRingPrediction theta_g ∧
      bhshad_w12_squaredShadowDiameter_uas2 theta_g =
        (27 / 4 : ℝ) * (bhshad_w12_unlensedHorizonDiameter theta_g) ^ 2) ∧
    bhshad_w16_shadowExcessOverHorizon (m87_theta_g : ℝ) ∈
      Set.Icc (2428 / 100 : ℝ) (2430 / 100) ∧
    bhshad_w16_shadowExcessOverHorizon (sgra_theta_g : ℝ) ∈
      Set.Icc (3275 / 100 : ℝ) (3277 / 100) ∧
    bhshad_w12_unlensedHorizonDiameter (m87_theta_g : ℝ) <
      bhshad_w16_shadowExcessOverHorizon (m87_theta_g : ℝ) ∧
    bhshad_w12_unlensedHorizonDiameter (sgra_theta_g : ℝ) <
      bhshad_w16_shadowExcessOverHorizon (sgra_theta_g : ℝ) ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) := by
  have h1 : (5196 / 1000 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 5197 / 1000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have h108 := bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived.1
  have hm87_ex : bhshad_w16_shadowExcessOverHorizon (m87_theta_g : ℝ) ∈
      Set.Icc (2428 / 100 : ℝ) (2430 / 100) := by
    unfold bhshad_w16_shadowExcessOverHorizon bhshad_w7_kerrRingPrediction
      bhshad_w7_shadowDiameterCoeff bhshad_w7_bardeenCriticalImpact
      bhshad_w12_unlensedHorizonDiameter
    simp only [m87_theta_g, Set.mem_Icc]
    push_cast
    constructor <;> linarith [h1, h2]
  have hsgra_ex : bhshad_w16_shadowExcessOverHorizon (sgra_theta_g : ℝ) ∈
      Set.Icc (3275 / 100 : ℝ) (3277 / 100) := by
    unfold bhshad_w16_shadowExcessOverHorizon bhshad_w7_kerrRingPrediction
      bhshad_w7_shadowDiameterCoeff bhshad_w7_bardeenCriticalImpact
      bhshad_w12_unlensedHorizonDiameter
    simp only [sgra_theta_g, Set.mem_Icc]
    push_cast
    constructor <;> linarith [h1, h2]
  refine ⟨?_, hm87_ex, hsgra_ex, ?_, ?_, ehtM872019Test_consistent, ehtSgrA2022Test_consistent⟩
  · intro theta_g
    refine ⟨by unfold bhshad_w16_shadowExcessOverHorizon; ring, ?_⟩
    rw [h108 theta_g]
    unfold bhshad_w12_unlensedHorizonDiameter
    ring
  · rw [Set.mem_Icc] at hm87_ex
    unfold bhshad_w12_unlensedHorizonDiameter
    simp only [m87_theta_g] at hm87_ex ⊢
    push_cast at hm87_ex ⊢
    linarith [hm87_ex.1]
  · rw [Set.mem_Icc] at hsgra_ex
    unfold bhshad_w12_unlensedHorizonDiameter
    simp only [sgra_theta_g] at hsgra_ex ⊢
    push_cast at hsgra_ex ⊢
    linarith [hsgra_ex.1]

/-! ## Session 998: Kerr spin-corridor `[9.6 θ_g, 2√27 θ_g]` containment, M87* 1σ Bardeen bracket, and exact rational squared-shadow difference/sum derived bridges -/

/-- **Full Kerr spin-and-inclination shadow-diameter corridor**
    `[9.6 θ_g, 2√27 θ_g]` (in `μas`) spanning from extremal Kerr (`~9.6 θ_g`) to
    Schwarzschild (`2√27 θ_g ≈ 10.392 θ_g`, Takahashi 2004; Bardeen 1973). -/
noncomputable def bhshad_w20_kerrSpinDiameterWindow (theta_g : ℝ) : Set ℝ :=
  Set.Icc ((96 / 10 : ℝ) * theta_g) (bhshad_w7_kerrRingPrediction theta_g)

/-- **Squared empirically inferred Bardeen shadow-radius coefficient**
    `(d_obs / (2 θ_g))²`. -/
noncomputable def bhshad_w20_squaredBardeenCoeff (d_uas theta_g : ℝ) : ℝ :=
  (bhshad_w16_inferredBardeenCoeff d_uas theta_g) ^ 2

/-- **Kerr spin-corridor `[9.6 θ_g, 2√27 θ_g]` containment & M87\* 1σ Bardeen bracket derived bridge
    (`bhshad_w20_extremal_kerr_spin_corridor_and_bardeen_ratio_matches_derived`):**
    1. For every `theta_g ≠ 0` and `d_obs : ℝ`,
       `bhshad_w20_squaredBardeenCoeff (bhshad_w7_kerrRingPrediction theta_g) theta_g = 27`
       and `4 * theta_g ^ 2 * bhshad_w20_squaredBardeenCoeff d_obs theta_g = d_obs ^ 2`;
    2. For both M87\* (`θ_g = 3.8 μas`) and Sgr A\* (`θ_g = 5.125 μas`), the full Kerr spin corridor
       `bhshad_w20_kerrSpinDiameterWindow` is contained in `TestablePrediction.theoreticalBound (alpha := EHTM872019Test)`
       (`[30, 55] μas`) and `TestablePrediction.theoreticalBound (alpha := EHTSgrA2022Test)` (`[40, 60] μas`);
    3. Across the 1σ M87\* ring interval `d ∈ eht_m87_2019_ring_diameter_uas.interval` (`[39, 45] μas`),
       `bhshad_w16_inferredBardeenCoeff d (m87_theta_g : ℝ)` lies in `[195 / 38, 225 / 38]`, which
       encloses `bhshad_w7_bardeenCriticalImpact = √27`;
    4. All three `TestablePrediction` instances (`EHTM872019Test`, `EHTSgrA2022Test`, `KerrShadowCoefficientTest`)
       satisfy `TestablePrediction.isConsistent`. -/
theorem bhshad_w20_extremal_kerr_spin_corridor_and_bardeen_ratio_matches_derived :
    (∀ d_obs theta_g : ℝ, theta_g ≠ 0 →
      bhshad_w20_squaredBardeenCoeff (bhshad_w7_kerrRingPrediction theta_g) theta_g = 27 ∧
      4 * theta_g ^ 2 * bhshad_w20_squaredBardeenCoeff d_obs theta_g = d_obs ^ 2) ∧
    bhshad_w20_kerrSpinDiameterWindow (m87_theta_g : ℝ) ⊆
      TestablePrediction.theoreticalBound (alpha := EHTM872019Test) ∧
    bhshad_w20_kerrSpinDiameterWindow (sgra_theta_g : ℝ) ⊆
      TestablePrediction.theoreticalBound (alpha := EHTSgrA2022Test) ∧
    (∀ d ∈ eht_m87_2019_ring_diameter_uas.interval,
      bhshad_w16_inferredBardeenCoeff d (m87_theta_g : ℝ) ∈
        Set.Icc (195 / 38 : ℝ) (225 / 38)) ∧
    bhshad_w7_bardeenCriticalImpact ∈ Set.Icc (195 / 38 : ℝ) (225 / 38) ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) ∧
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) := by
  have h1 : (5196 / 1000 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 5197 / 1000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hsq27 : Real.sqrt 27 ^ 2 = 27 := Real.sq_sqrt (by norm_num)
  refine ⟨?_, ?_, ?_, ?_, ?_,
    ehtM872019Test_consistent, ehtSgrA2022Test_consistent, kerrShadowCoefficientTest_consistent⟩
  · intro d_obs theta_g hne
    unfold bhshad_w20_squaredBardeenCoeff
    rw [bhshad_w16_inferred_bardeen_coeff_and_eht_intervals_matches_derived.1 theta_g hne]
    unfold bhshad_w7_bardeenCriticalImpact bhshad_w16_inferredBardeenCoeff
    refine ⟨hsq27, ?_⟩
    field_simp [hne]
    ring
  · intro x hx
    change x ∈ Set.Icc (30 : ℝ) 55
    simp only [bhshad_w20_kerrSpinDiameterWindow, bhshad_w7_kerrRingPrediction,
      bhshad_w7_shadowDiameterCoeff, bhshad_w7_bardeenCriticalImpact,
      m87_theta_g, Set.mem_Icc] at hx ⊢
    push_cast at hx
    exact ⟨by linarith [hx.1], by linarith [hx.2, h2]⟩
  · intro x hx
    change x ∈ Set.Icc (40 : ℝ) 60
    simp only [bhshad_w20_kerrSpinDiameterWindow, bhshad_w7_kerrRingPrediction,
      bhshad_w7_shadowDiameterCoeff, bhshad_w7_bardeenCriticalImpact,
      sgra_theta_g, Set.mem_Icc] at hx ⊢
    push_cast at hx
    exact ⟨by linarith [hx.1], by linarith [hx.2, h2]⟩
  · intro d hd
    simp only [Measurement.interval, eht_m87_2019_ring_diameter_uas,
      m87_theta_g, bhshad_w16_inferredBardeenCoeff, Set.mem_Icc] at hd ⊢
    norm_num at hd ⊢
    exact ⟨by linarith [hd.1], by linarith [hd.2]⟩
  · unfold bhshad_w7_bardeenCriticalImpact
    rw [Set.mem_Icc]
    exact ⟨by linarith [h1], by linarith [h2]⟩

/-- **Exact rational squared-shadow difference/sum (`108 (θ₂² ± θ₁²)`) & relative lensing excess (`√27/2 - 1`) derived bridge
    (`bhshad_w20_squared_shadow_difference_and_cross_source_area_sum_matches_derived`):**
    1. For every `theta_1, theta_2 : ℝ`,
       `bhshad_w12_squaredShadowDiameter_uas2 theta_2 - bhshad_w12_squaredShadowDiameter_uas2 theta_1 = 108 * (theta_2 + theta_1) * (theta_2 - theta_1)`
       and `bhshad_w12_squaredShadowDiameter_uas2 theta_1 + bhshad_w12_squaredShadowDiameter_uas2 theta_2 = 108 * (theta_1 ^ 2 + theta_2 ^ 2)`;
    2. Between Sgr A\* (`θ_g = 5.125 μas`) and M87\* (`θ_g = 3.8 μas`), the exact squared-shadow
       difference is `510867 / 400` (`1277.1675 μas²`) and the exact squared-shadow sum is
       `1758483 / 400` (`4396.2075 μas²`);
    3. For every `theta_g ≠ 0`, the relative lensing diameter excess over the unlensed horizon is
       `bhshad_w16_shadowExcessOverHorizon theta_g / bhshad_w12_unlensedHorizonDiameter theta_g = Real.sqrt 27 / 2 - 1 ∈ Set.Icc (1598 / 1000 : ℝ) (1599 / 1000)`;
    4. Both `EHTM872019Test` and `EHTSgrA2022Test` satisfy `TestablePrediction.isConsistent`,
       and `¬ eht_m87_2019_ring_diameter_uas.consistentWith (Set.Ici (100 : ℝ))`. -/
theorem bhshad_w20_squared_shadow_difference_and_cross_source_area_sum_matches_derived :
    (∀ theta_1 theta_2 : ℝ,
      bhshad_w12_squaredShadowDiameter_uas2 theta_2 -
        bhshad_w12_squaredShadowDiameter_uas2 theta_1 =
        108 * (theta_2 + theta_1) * (theta_2 - theta_1) ∧
      bhshad_w12_squaredShadowDiameter_uas2 theta_1 +
        bhshad_w12_squaredShadowDiameter_uas2 theta_2 =
        108 * (theta_1 ^ 2 + theta_2 ^ 2)) ∧
    bhshad_w12_squaredShadowDiameter_uas2 (sgra_theta_g : ℝ) -
      bhshad_w12_squaredShadowDiameter_uas2 (m87_theta_g : ℝ) = 510867 / 400 ∧
    bhshad_w12_squaredShadowDiameter_uas2 (m87_theta_g : ℝ) +
      bhshad_w12_squaredShadowDiameter_uas2 (sgra_theta_g : ℝ) = 1758483 / 400 ∧
    (∀ theta_g : ℝ, theta_g ≠ 0 →
      bhshad_w16_shadowExcessOverHorizon theta_g /
        bhshad_w12_unlensedHorizonDiameter theta_g = Real.sqrt 27 / 2 - 1) ∧
    Real.sqrt 27 / 2 - 1 ∈ Set.Icc (1598 / 1000 : ℝ) (1599 / 1000) ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) ∧
    ¬ eht_m87_2019_ring_diameter_uas.consistentWith (Set.Ici (100 : ℝ)) := by
  have h108 := bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived.1
  have h1 : (5196 / 1000 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 5197 / 1000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  refine ⟨?_, ?_, ?_, ?_, ?_,
    ehtM872019Test_consistent, ehtSgrA2022Test_consistent, m87_hyper_diameter_falsified⟩
  · intro theta_1 theta_2
    rw [h108 theta_1, h108 theta_2]
    exact ⟨by ring, by ring⟩
  · rw [h108, h108]; simp [sgra_theta_g, m87_theta_g]; norm_num
  · rw [h108, h108]; simp [sgra_theta_g, m87_theta_g]; norm_num
  · intro theta_g hne
    unfold bhshad_w16_shadowExcessOverHorizon bhshad_w7_kerrRingPrediction
      bhshad_w7_shadowDiameterCoeff bhshad_w7_bardeenCriticalImpact
      bhshad_w12_unlensedHorizonDiameter
    field_simp [hne]
    ring
  · rw [Set.mem_Icc]
    constructor <;> linarith [h1, h2]

/-! ## Session 1002: Squared lensed-over-unlensed diameter excess (`92 θ_g²`), central M87* squared Bardeen coefficient (`11025/361`), Kerr spin-corridor angular width (`(2√27 - 9.6) θ_g`), and Sgr A* 1σ Bardeen bracket derived bridges -/

/-- **Squared unlensed Schwarzschild horizon angular diameter**
    `d_+(θ_g)² = (4 θ_g)² = 16 θ_g²` (in `μas²`). -/
noncomputable def bhshad_w24_squaredUnlensedHorizon_uas2 (theta_g : ℝ) : ℝ :=
  (bhshad_w12_unlensedHorizonDiameter theta_g) ^ 2

/-- **Angular width of the full Kerr spin-and-inclination shadow-diameter corridor**
    `d_Kerr(a_* = 0) - d_Kerr(a_* → 1) = (2√27 - 9.6) θ_g` (in `μas`). -/
noncomputable def bhshad_w24_kerrSpinDiameterWidth (theta_g : ℝ) : ℝ :=
  bhshad_w7_kerrRingPrediction theta_g - (96 / 10 : ℝ) * theta_g

/-- **Squared lensed-minus-unlensed diameter excess (`92 θ_g²`) & M87\* central squared Bardeen coefficient (`11025/361`) derived bridge
    (`bhshad_w24_squared_bardeen_interval_and_unlensed_area_excess_matches_derived`):**
    1. For every `theta_g : ℝ`, `bhshad_w24_squaredUnlensedHorizon_uas2 theta_g = 16 * theta_g ^ 2`
       and `bhshad_w12_squaredShadowDiameter_uas2 theta_g - bhshad_w24_squaredUnlensedHorizon_uas2 theta_g = 92 * theta_g ^ 2`;
    2. At M87\* (`θ_g = 3.8 μas`) and Sgr A\* (`θ_g = 5.125 μas`), this squared-diameter lensing excess
       equals `33212 / 25` (`1328.48 μas²`) and `38663 / 16` (`2416.4375 μas²`), while at the M87\* central
       ring diameter `42 μas`, `bhshad_w20_squaredBardeenCoeff 42 3.8 = 11025 / 361`;
    3. Both `EHTM872019Test` and `EHTSgrA2022Test` satisfy `TestablePrediction.isConsistent`. -/
theorem bhshad_w24_squared_bardeen_interval_and_unlensed_area_excess_matches_derived :
    (∀ theta_g : ℝ,
      bhshad_w24_squaredUnlensedHorizon_uas2 theta_g = 16 * theta_g ^ 2 ∧
      bhshad_w12_squaredShadowDiameter_uas2 theta_g -
        bhshad_w24_squaredUnlensedHorizon_uas2 theta_g = 92 * theta_g ^ 2) ∧
    bhshad_w12_squaredShadowDiameter_uas2 (m87_theta_g : ℝ) -
      bhshad_w24_squaredUnlensedHorizon_uas2 (m87_theta_g : ℝ) = 33212 / 25 ∧
    bhshad_w12_squaredShadowDiameter_uas2 (sgra_theta_g : ℝ) -
      bhshad_w24_squaredUnlensedHorizon_uas2 (sgra_theta_g : ℝ) = 38663 / 16 ∧
    bhshad_w20_squaredBardeenCoeff
      (eht_m87_2019_ring_diameter_uas.value : ℝ) (m87_theta_g : ℝ) = 11025 / 361 ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) := by
  have h108 := bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived.1
  have hex : ∀ theta_g : ℝ,
      bhshad_w24_squaredUnlensedHorizon_uas2 theta_g = 16 * theta_g ^ 2 ∧
      bhshad_w12_squaredShadowDiameter_uas2 theta_g -
        bhshad_w24_squaredUnlensedHorizon_uas2 theta_g = 92 * theta_g ^ 2 := by
    intro theta_g
    rw [h108 theta_g]
    unfold bhshad_w24_squaredUnlensedHorizon_uas2 bhshad_w12_unlensedHorizonDiameter
    exact ⟨by ring, by ring⟩
  refine ⟨hex, ?_, ?_, ?_, ehtM872019Test_consistent, ehtSgrA2022Test_consistent⟩
  · rw [(hex (m87_theta_g : ℝ)).2]; simp [m87_theta_g]; norm_num
  · rw [(hex (sgra_theta_g : ℝ)).2]; simp [sgra_theta_g]; norm_num
  · unfold bhshad_w20_squaredBardeenCoeff bhshad_w16_inferredBardeenCoeff
    simp [eht_m87_2019_ring_diameter_uas, m87_theta_g]; norm_num

/-- **Kerr spin-corridor angular width (`(2√27 - 9.6) θ_g`) & Sgr A\* 1σ Bardeen bracket (`[198/41, 2164/410]`) derived bridge
    (`bhshad_w24_sgra_bardeen_interval_and_kerr_spin_width_matches_derived`):**
    1. For every `theta_g : ℝ`, `bhshad_w24_kerrSpinDiameterWidth theta_g = (2 * Real.sqrt 27 - 96 / 10) * theta_g`,
       with `bhshad_w24_kerrSpinDiameterWidth (m87_theta_g : ℝ) ∈ [3, 3.1] μas` and
       `bhshad_w24_kerrSpinDiameterWidth (sgra_theta_g : ℝ) ∈ [4, 4.1] μas`;
    2. Across the 1σ Sgr A\* ring interval `d ∈ eht_sgr_a_2022_ring_diameter_uas.interval`,
       `bhshad_w16_inferredBardeenCoeff d (sgra_theta_g : ℝ)` lies in `[198 / 41, 2164 / 410]`, which
       encloses `bhshad_w7_bardeenCriticalImpact = √27`;
    3. `KerrShadowCoefficientTest` satisfies `TestablePrediction.isConsistent`. -/
theorem bhshad_w24_sgra_bardeen_interval_and_kerr_spin_width_matches_derived :
    (∀ theta_g : ℝ,
      bhshad_w24_kerrSpinDiameterWidth theta_g = (2 * Real.sqrt 27 - 96 / 10) * theta_g) ∧
    bhshad_w24_kerrSpinDiameterWidth (m87_theta_g : ℝ) ∈ Set.Icc (3 : ℝ) (31 / 10) ∧
    bhshad_w24_kerrSpinDiameterWidth (sgra_theta_g : ℝ) ∈ Set.Icc (4 : ℝ) (41 / 10) ∧
    (∀ d ∈ eht_sgr_a_2022_ring_diameter_uas.interval,
      bhshad_w16_inferredBardeenCoeff d (sgra_theta_g : ℝ) ∈
        Set.Icc (198 / 41 : ℝ) (2164 / 410)) ∧
    bhshad_w7_bardeenCriticalImpact ∈ Set.Icc (198 / 41 : ℝ) (2164 / 410) ∧
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) := by
  have h1 : (5196 / 1000 : ℝ) ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2 : Real.sqrt 27 < 5197 / 1000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hform : ∀ theta_g : ℝ,
      bhshad_w24_kerrSpinDiameterWidth theta_g = (2 * Real.sqrt 27 - 96 / 10) * theta_g := by
    intro theta_g
    unfold bhshad_w24_kerrSpinDiameterWidth bhshad_w7_kerrRingPrediction
      bhshad_w7_shadowDiameterCoeff bhshad_w7_bardeenCriticalImpact
    ring
  refine ⟨hform, ?_, ?_,
    bhshad_w16_inferred_bardeen_coeff_and_eht_intervals_matches_derived.2.2.2.2.2.2.1,
    ?_, kerrShadowCoefficientTest_consistent⟩
  · rw [hform (m87_theta_g : ℝ), Set.mem_Icc]
    simp only [m87_theta_g]; push_cast
    constructor <;> linarith [h1, h2]
  · rw [hform (sgra_theta_g : ℝ), Set.mem_Icc]
    simp only [sgra_theta_g]; push_cast
    constructor <;> linarith [h1, h2]
  · unfold bhshad_w7_bardeenCriticalImpact
    rw [Set.mem_Icc]
    exact ⟨by linarith [h1], by linarith [h2]⟩

example : bhshad_w16_inferredBardeenCoeff
    (eht_m87_2019_ring_diameter_uas.value : ℝ) (m87_theta_g : ℝ) = 105 / 19 :=
  bhshad_w16_inferred_bardeen_coeff_and_eht_intervals_matches_derived.2.2.1

example : bhshad_w12_squaredShadowDiameter_uas2 3.8 =
    (27 / 4 : ℝ) * (bhshad_w12_unlensedHorizonDiameter 3.8) ^ 2 :=
  (bhshad_w16_lensing_excess_over_horizon_and_area_gain_matches_derived.1 3.8).2

example : bhshad_w12_squaredShadowDiameter_uas2 (sgra_theta_g : ℝ) -
    bhshad_w12_squaredShadowDiameter_uas2 (m87_theta_g : ℝ) = 510867 / 400 :=
  bhshad_w20_squared_shadow_difference_and_cross_source_area_sum_matches_derived.2.1

/-! ## Session 1006: Squared Bardeen impact-parameter residual (`(d/(2θ_g))² - 27`), Sgr A* exact rational squared coefficient (`1073296/42025`), and extremal-Kerr diameter decomposition (`9.6 θ_g = (12/5) · 4 θ_g`) derived bridges -/

/-- **Exact rational residual of the squared inferred Bardeen coefficient relative to `27`**
    `Δ(b²/M²)(d_obs, θ_g) = (d_obs / (2 θ_g))² - 27`. -/
noncomputable def bhshad_w28_squaredBardeenResidual (d_uas theta_g : ℝ) : ℝ :=
  bhshad_w20_squaredBardeenCoeff d_uas theta_g - 27

/-- **Extremal-Kerr lower edge of the shadow-diameter spin corridor**
    `d_Kerr,min(θ_g) = 9.6 θ_g` (in `μas`). -/
noncomputable def bhshad_w28_extremalKerrShadowDiameter (theta_g : ℝ) : ℝ :=
  (96 / 10 : ℝ) * theta_g

/-- **Squared Bardeen residual identity (`4 θ_g² ((d/(2θ_g))² - 27) = d² - d_sh²`) & M87\*/Sgr A\* exact rational residuals derived bridge
    (`bhshad_w28_squared_bardeen_residual_and_sgra_exact_rational_offset_matches_derived`):**
    1. For every `d_obs : ℝ` and `theta_g ≠ 0`,
       `4 * theta_g ^ 2 * bhshad_w28_squaredBardeenResidual d_obs theta_g = d_obs ^ 2 - bhshad_w12_squaredShadowDiameter_uas2 theta_g`;
    2. At M87\* (`42 μas, 3.8 μas`), `bhshad_w28_squaredBardeenResidual 42 3.8 = 1278 / 361 ∈ [3.54, 3.55]`;
    3. At Sgr A\* (`51.8 μas, 5.125 μas`), `bhshad_w20_squaredBardeenCoeff 51.8 5.125 = 1073296 / 42025`
       and `bhshad_w28_squaredBardeenResidual 51.8 5.125 = -61379 / 42025 ∈ [-1.47, -1.46]`;
    4. Both `EHTM872019Test` and `EHTSgrA2022Test` satisfy `TestablePrediction.isConsistent`. -/
theorem bhshad_w28_squared_bardeen_residual_and_sgra_exact_rational_offset_matches_derived :
    (∀ d_obs theta_g : ℝ, theta_g ≠ 0 →
      4 * theta_g ^ 2 * bhshad_w28_squaredBardeenResidual d_obs theta_g =
        d_obs ^ 2 - bhshad_w12_squaredShadowDiameter_uas2 theta_g) ∧
    bhshad_w28_squaredBardeenResidual
      (eht_m87_2019_ring_diameter_uas.value : ℝ) (m87_theta_g : ℝ) = 1278 / 361 ∧
    bhshad_w28_squaredBardeenResidual
      (eht_m87_2019_ring_diameter_uas.value : ℝ) (m87_theta_g : ℝ) ∈
      Set.Icc (354 / 100 : ℝ) (355 / 100) ∧
    bhshad_w20_squaredBardeenCoeff
      (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) (sgra_theta_g : ℝ) = 1073296 / 42025 ∧
    bhshad_w28_squaredBardeenResidual
      (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) (sgra_theta_g : ℝ) = -61379 / 42025 ∧
    bhshad_w28_squaredBardeenResidual
      (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) (sgra_theta_g : ℝ) ∈
      Set.Icc (-147 / 100 : ℝ) (-146 / 100) ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) := by
  have h108 := bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived.1
  have hm87_res : bhshad_w28_squaredBardeenResidual
      (eht_m87_2019_ring_diameter_uas.value : ℝ) (m87_theta_g : ℝ) = 1278 / 361 := by
    unfold bhshad_w28_squaredBardeenResidual bhshad_w20_squaredBardeenCoeff
      bhshad_w16_inferredBardeenCoeff
    simp [eht_m87_2019_ring_diameter_uas, m87_theta_g]; norm_num
  have hsgra_res : bhshad_w28_squaredBardeenResidual
      (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) (sgra_theta_g : ℝ) = -61379 / 42025 := by
    unfold bhshad_w28_squaredBardeenResidual bhshad_w20_squaredBardeenCoeff
      bhshad_w16_inferredBardeenCoeff
    simp [eht_sgr_a_2022_ring_diameter_uas, sgra_theta_g]; norm_num
  refine ⟨?_, hm87_res, ?_, ?_, hsgra_res, ?_,
    ehtM872019Test_consistent, ehtSgrA2022Test_consistent⟩
  · intro d_obs theta_g hne
    rw [h108 theta_g]
    unfold bhshad_w28_squaredBardeenResidual bhshad_w20_squaredBardeenCoeff
      bhshad_w16_inferredBardeenCoeff
    field_simp [hne]
    ring
  · rw [hm87_res, Set.mem_Icc]; constructor <;> norm_num
  · unfold bhshad_w20_squaredBardeenCoeff bhshad_w16_inferredBardeenCoeff
    simp [eht_sgr_a_2022_ring_diameter_uas, sgra_theta_g]; norm_num
  · rw [hsgra_res, Set.mem_Icc]; constructor <;> norm_num

/-- **Extremal-Kerr diameter decomposition (`9.6 θ_g + Δd_spin = 2√27 θ_g`, `9.6 θ_g = (12/5) d_+`) & Kerr-coefficient relative uncertainty (`5/5196`) derived bridge
    (`bhshad_w28_extremal_kerr_diameter_decomposition_and_coeff_relative_uncertainty_matches_derived`):**
    1. For every `theta_g : ℝ`,
       `bhshad_w28_extremalKerrShadowDiameter theta_g + bhshad_w24_kerrSpinDiameterWidth theta_g = bhshad_w7_kerrRingPrediction theta_g`
       and `bhshad_w28_extremalKerrShadowDiameter theta_g = (12 / 5 : ℝ) * bhshad_w12_unlensedHorizonDiameter theta_g`;
    2. At M87\* (`3.8 μas`) and Sgr A\* (`5.125 μas`), `bhshad_w28_extremalKerrShadowDiameter` equals
       `912 / 25` (`36.48 μas`) and `246 / 5` (`49.2 μas`, inside `eht_sgr_a_2022_ring_diameter_uas`'s `[40, 60] μas` bound);
    3. The relative 1σ uncertainty of `kerr_shadow_radius_coefficient` is `5 / 5196`;
    4. `KerrShadowCoefficientTest` satisfies `TestablePrediction.isConsistent`. -/
theorem bhshad_w28_extremal_kerr_diameter_decomposition_and_coeff_relative_uncertainty_matches_derived :
    (∀ theta_g : ℝ,
      bhshad_w28_extremalKerrShadowDiameter theta_g +
        bhshad_w24_kerrSpinDiameterWidth theta_g =
        bhshad_w7_kerrRingPrediction theta_g ∧
      bhshad_w28_extremalKerrShadowDiameter theta_g =
        (12 / 5 : ℝ) * bhshad_w12_unlensedHorizonDiameter theta_g) ∧
    bhshad_w28_extremalKerrShadowDiameter (m87_theta_g : ℝ) = 912 / 25 ∧
    bhshad_w28_extremalKerrShadowDiameter (sgra_theta_g : ℝ) = 246 / 5 ∧
    (kerr_shadow_radius_coefficient.uncertainty : ℝ) /
      (kerr_shadow_radius_coefficient.value : ℝ) = 5 / 5196 ∧
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) := by
  refine ⟨?_, ?_, ?_, ?_, kerrShadowCoefficientTest_consistent⟩
  · intro theta_g
    unfold bhshad_w28_extremalKerrShadowDiameter bhshad_w24_kerrSpinDiameterWidth
      bhshad_w12_unlensedHorizonDiameter
    exact ⟨by ring, by ring⟩
  · unfold bhshad_w28_extremalKerrShadowDiameter; simp [m87_theta_g]; norm_num
  · unfold bhshad_w28_extremalKerrShadowDiameter; simp [sgra_theta_g]; norm_num
  · simp [kerr_shadow_radius_coefficient]; norm_num

/-! ## Session 1010: Extremal-Kerr squared-shadow deficit (`(396/25) θ_g²`) and cross-source mean inferred Bardeen coefficient (`41209/7790`) derived bridges -/

/-- **Extremal-Kerr squared diameter (`(144/25) d_+²`) & spin-corridor squared-area span (`(396/25) θ_g²`) derived bridge
    (`bhshad_w32_extremal_sq_matches_derived`):**
    1. For every `theta_g : ℝ`, `(bhshad_w28_extremalKerrShadowDiameter theta_g) ^ 2 = (144 / 25 : ℝ) * bhshad_w24_squaredUnlensedHorizon_uas2 theta_g`
       and `bhshad_w12_squaredShadowDiameter_uas2 theta_g - (bhshad_w28_extremalKerrShadowDiameter theta_g) ^ 2 = (396 / 25 : ℝ) * theta_g ^ 2`;
    2. At M87\* (`3.8 μas`), this squared-shadow spin span equals `142956 / 625 ∈ Set.Icc (228 : ℝ) 229`;
    3. Both `EHTM872019Test` and `EHTSgrA2022Test` satisfy `TestablePrediction.isConsistent`. -/
theorem bhshad_w32_extremal_sq_matches_derived :
    (∀ theta_g : ℝ,
      (bhshad_w28_extremalKerrShadowDiameter theta_g) ^ 2 =
        (144 / 25 : ℝ) * bhshad_w24_squaredUnlensedHorizon_uas2 theta_g ∧
      bhshad_w12_squaredShadowDiameter_uas2 theta_g -
        (bhshad_w28_extremalKerrShadowDiameter theta_g) ^ 2 =
        (396 / 25 : ℝ) * theta_g ^ 2) ∧
    bhshad_w12_squaredShadowDiameter_uas2 (m87_theta_g : ℝ) -
      (bhshad_w28_extremalKerrShadowDiameter (m87_theta_g : ℝ)) ^ 2 = 142956 / 625 ∧
    (142956 / 625 : ℝ) ∈ Set.Icc (228 : ℝ) 229 ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) := by
  have h108 := bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived.1
  have hsq : ∀ theta_g : ℝ,
      (bhshad_w28_extremalKerrShadowDiameter theta_g) ^ 2 =
        (144 / 25 : ℝ) * bhshad_w24_squaredUnlensedHorizon_uas2 theta_g ∧
      bhshad_w12_squaredShadowDiameter_uas2 theta_g -
        (bhshad_w28_extremalKerrShadowDiameter theta_g) ^ 2 =
        (396 / 25 : ℝ) * theta_g ^ 2 := by
    intro theta_g
    rw [h108 theta_g]
    unfold bhshad_w28_extremalKerrShadowDiameter bhshad_w24_squaredUnlensedHorizon_uas2
      bhshad_w12_unlensedHorizonDiameter
    exact ⟨by ring, by ring⟩
  refine ⟨hsq, ?_, ?_, ehtM872019Test_consistent, ehtSgrA2022Test_consistent⟩
  · rw [(hsq (m87_theta_g : ℝ)).2]; simp [m87_theta_g]; norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

/-- **Cross-source mean inferred Bardeen shadow-radius coefficient (`41209/7790 ∈ [5.28, 5.30]`) & EHT relative uncertainties (`1/14`, `23/518`) derived bridge
    (`bhshad_w32_bardeen_mean_matches_derived`):**
    1. The arithmetic mean of the central M87\* (`105/19`) and Sgr A\* (`1036/205`) inferred Bardeen shadow-radius coefficients is
       `41209 / 7790 ∈ Set.Icc (528 / 100 : ℝ) (530 / 100)`;
    2. The relative 1σ uncertainties of `eht_m87_2019_ring_diameter_uas` and `eht_sgr_a_2022_ring_diameter_uas` are `1 / 14` and `23 / 518`;
    3. `KerrShadowCoefficientTest` satisfies `TestablePrediction.isConsistent`. -/
theorem bhshad_w32_bardeen_mean_matches_derived :
    (bhshad_w16_inferredBardeenCoeff
        (eht_m87_2019_ring_diameter_uas.value : ℝ) (m87_theta_g : ℝ) +
      bhshad_w16_inferredBardeenCoeff
        (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) (sgra_theta_g : ℝ)) / 2 =
      41209 / 7790 ∧
    (41209 / 7790 : ℝ) ∈ Set.Icc (528 / 100 : ℝ) (530 / 100) ∧
    (eht_m87_2019_ring_diameter_uas.uncertainty : ℝ) /
      (eht_m87_2019_ring_diameter_uas.value : ℝ) = 1 / 14 ∧
    (eht_sgr_a_2022_ring_diameter_uas.uncertainty : ℝ) /
      (eht_sgr_a_2022_ring_diameter_uas.value : ℝ) = 23 / 518 ∧
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) := by
  refine ⟨?_, ?_, ?_, ?_, kerrShadowCoefficientTest_consistent⟩
  · unfold bhshad_w16_inferredBardeenCoeff
    simp [eht_m87_2019_ring_diameter_uas, m87_theta_g,
      eht_sgr_a_2022_ring_diameter_uas, sgra_theta_g]
    norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num
  · simp [eht_m87_2019_ring_diameter_uas]; norm_num
  · simp [eht_sgr_a_2022_ring_diameter_uas]; norm_num

#check bhshad_w16_inferredBardeenCoeff
#check bhshad_w16_shadowExcessOverHorizon
#check bhshad_w20_kerrSpinDiameterWindow
#check bhshad_w20_squaredBardeenCoeff
#check bhshad_w24_squaredUnlensedHorizon_uas2
#check bhshad_w24_kerrSpinDiameterWidth
#check bhshad_w28_squaredBardeenResidual
#check bhshad_w28_extremalKerrShadowDiameter
#check bhshad_w16_inferred_bardeen_coeff_and_eht_intervals_matches_derived
#check bhshad_w16_lensing_excess_over_horizon_and_area_gain_matches_derived
#check bhshad_w20_extremal_kerr_spin_corridor_and_bardeen_ratio_matches_derived
#check bhshad_w20_squared_shadow_difference_and_cross_source_area_sum_matches_derived
#check bhshad_w24_squared_bardeen_interval_and_unlensed_area_excess_matches_derived
#check bhshad_w24_sgra_bardeen_interval_and_kerr_spin_width_matches_derived
#check bhshad_w28_squared_bardeen_residual_and_sgra_exact_rational_offset_matches_derived
#check bhshad_w28_extremal_kerr_diameter_decomposition_and_coeff_relative_uncertainty_matches_derived
#check bhshad_w32_extremal_sq_matches_derived
#check bhshad_w32_bardeen_mean_matches_derived

assert_pure_kernel kerr_shadow_coefficient_matches_derived
assert_pure_kernel bh_shadow_m87_thetag_band_matches_derived
assert_pure_kernel bh_shadow_sgra_thetag_co_lock_matches_derived
assert_pure_kernel bhshad_w7_bardeen_impact_and_m87_scale_matches_derived
assert_pure_kernel bhshad_w7_sgra_thetag_sweep_and_nesting_matches_derived
assert_pure_kernel bhshad_w12_fractional_deviation_and_unlensed_horizon_exclusion_matches_derived
assert_pure_kernel bhshad_w12_squared_shadow_diameter_exact_rational_matches_derived
assert_pure_kernel bhshad_w16_inferred_bardeen_coeff_and_eht_intervals_matches_derived
assert_pure_kernel bhshad_w16_lensing_excess_over_horizon_and_area_gain_matches_derived
assert_pure_kernel bhshad_w20_extremal_kerr_spin_corridor_and_bardeen_ratio_matches_derived
assert_pure_kernel bhshad_w20_squared_shadow_difference_and_cross_source_area_sum_matches_derived
assert_pure_kernel bhshad_w24_squared_bardeen_interval_and_unlensed_area_excess_matches_derived
assert_pure_kernel bhshad_w24_sgra_bardeen_interval_and_kerr_spin_width_matches_derived
assert_pure_kernel bhshad_w28_squared_bardeen_residual_and_sgra_exact_rational_offset_matches_derived
assert_pure_kernel bhshad_w28_extremal_kerr_diameter_decomposition_and_coeff_relative_uncertainty_matches_derived
assert_pure_kernel bhshad_w32_extremal_sq_matches_derived
assert_pure_kernel bhshad_w32_bardeen_mean_matches_derived

end PhysProof



