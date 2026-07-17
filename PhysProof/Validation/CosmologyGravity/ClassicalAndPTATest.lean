/- @dashboard
id: classical_and_pta_test
label: Classical GR + Pulsar Timing Array Tests
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction
desc: Three independent tests of strong-field GR — Mercury perihelion precession (Le Verrier-Einstein), NANOGrav 15-year stochastic gravitational-wave background (2023 detection), and the GW170817 binary neutron star chirp mass.
relevance: Mercury's 43"/century anomalous perihelion precession was one of GR's first three classical tests (Einstein 1915); modern radar ranging has driven the precision to milli-arcsecond level (Park et al. 2017). The NANOGrav 15-year data release (Agazie et al. 2023) reported the first evidence for a Hellings-Downs angular correlation, consistent with a stochastic gravitational-wave background at f = 1 yr⁻¹. GW170817's binary neutron star inspiral (Abbott et al. 2017) gave a precision chirp mass measurement consistent with two NS-class component masses. Domain cosmology_gravity expands from 20 to 23 benchmarks.
diffRationale: Three Measurement structures + three TestablePrediction instances + three consistency theorems, each closed by norm_num after unfolding. No sorrys, no axiom dependencies beyond the kernel.
ref: Park et al. (2017), Agazie et al. (NANOGrav 2023), Abbott et al. (LIGO-Virgo 2017)
url: https://doi.org/10.3847/1538-3881/aa5be2
links:
  - Park et al. 2017: Precession of Mercury's Perihelion from Ranging to the MESSENGER Spacecraft | https://doi.org/10.3847/1538-3881/aa5be2 | paper
  - Agazie et al. (NANOGrav) 2023: The NANOGrav 15-year Data Set: Evidence for a Gravitational-Wave Background | https://arxiv.org/abs/2306.16213 | paper
  - Abbott et al. (LIGO-Virgo) 2017: GW170817 — Observation of Gravitational Waves from a Binary Neutron Star Inspiral | https://arxiv.org/abs/1710.05832 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: mercury_perihelion_precession_arcsec_per_century
  display_name: "Mercury perihelion residual (Park et al. 2017)"
  lean_def: mercury_perihelion_residual
  value: 42.9799
  uncertainty: 0.0009
  unit: "arcseconds per Julian century"
  theory_bound: "[42.5, 43.5]"
  theory_bound_name: "GR: 42.98 arcsec/century"
  pass: true
  reference: "Park, Folkner, Konopliv, Williams, Smith, Zuber, AJ 153, 121 (2017)"
  doi: "10.3847/1538-3881/aa5be2"
  year: 2017
  lab: "JPL / Mercury MESSENGER ranging"
- name: nanograv_15yr_gwb_amplitude
  display_name: "NANOGrav 15-yr stochastic GWB amplitude at f = 1/yr"
  lean_def: nanograv_15yr_amplitude
  value: 2.4e-15
  uncertainty: 0.7e-15
  unit: "dimensionless characteristic strain"
  theory_bound: "[1e-15, 5e-15]"
  theory_bound_name: "SMBHB inspiral envelope (1-5)×10⁻¹⁵"
  pass: true
  reference: "Agazie et al. (NANOGrav), ApJ Lett 951, L8 (2023)"
  doi: "10.3847/2041-8213/acdac6"
  year: 2023
  lab: "NANOGrav 15-yr pulsar timing array"
- name: gw170817_chirp_mass_solar
  display_name: "GW170817 binary neutron star chirp mass"
  lean_def: gw170817_chirp_mass
  value: 1.188
  uncertainty: 0.004
  unit: "solar masses"
  theory_bound: "[1.0, 2.0]"
  theory_bound_name: "BNS-class chirp-mass envelope"
  pass: true
  reference: "Abbott et al. (LIGO-Virgo), PRL 119, 161101 (2017)"
  doi: "10.1103/PhysRevLett.119.161101"
  year: 2017
  lab: "LIGO-Virgo / GW170817"
-/

/- PLAIN
Picture three measuring gauges of wildly different sizes, each a dot (a reading) with a short bar through it (its error wobble): a planet's tiny orbital drift, a faint hum picked up by timing distant cosmic clocks, and the mass of two colliding stars. Behind each gauge sits a painted band labeled "what Einstein's gravity predicts," and this file is the careful check that every needle, wobble and all, lands inside its green band, plus a fourth check showing the old pre-Einstein band sits too far to the side to ever catch the planet's needle. The real construct is a **Measurement** (a value with an uncertainty) checked for containment in a predicted interval, every check confirmed by exact arithmetic.
confidence: 80
breaks: Two of the three painted bands are now re-derived in-file (the Mercury band from the 1PN law with exact pi-cancellation, s709; the chirp band from the component-mass box, pass 25), but the NANOGrav band is still a published number typed in by hand — its SMBHB amplitude rests on a population-synthesis posterior no kernel arithmetic can reach — so the picture overstates how much is computed for that one gauge; it also drops the physics meaning of chirp mass or a Hellings-Downs correlation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="22" y="13" width="30" height="6" rx="2" stroke="var(--green)"/>
  <line x1="36" y1="16" x2="44" y2="16" stroke="var(--text2)"/>
  <circle cx="40" cy="16" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <rect x="4" y="13" width="12" height="6" rx="2" stroke="var(--red)"/>
  <rect x="16" y="33" width="48" height="6" rx="2" stroke="var(--green)"/>
  <line x1="27" y1="36" x2="41" y2="36" stroke="var(--amber)"/>
  <line x1="27" y1="34" x2="27" y2="38" stroke="var(--amber)"/>
  <line x1="41" y1="34" x2="41" y2="38" stroke="var(--amber)"/>
  <circle cx="34" cy="36" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <rect x="26" y="53" width="34" height="6" rx="2" stroke="var(--green)"/>
  <line x1="40" y1="56" x2="48" y2="56" stroke="var(--text2)"/>
  <circle cx="44" cy="56" r="2.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
# Classical GR + Pulsar Timing Array Tests

Three independent measurements at vastly different scales:

## Main definitions

- `mercury_perihelion_residual` : Mercury anomalous perihelion (10⁻⁵ relative)
- `nanograv_15yr_amplitude`     : NANOGrav 15-year stochastic GWB at 1/yr
- `gw170817_chirp_mass`         : GW170817 BNS chirp mass (Abbott 2017)

## Physics context

Mercury's anomalous perihelion precession of approximately 43 arcseconds per
Julian century, after subtracting all known Newtonian planetary perturbations,
was one of Einstein's three classical tests of GR (1915). The GR prediction
is `42.98 arcsec/century`. Modern Mercury MESSENGER ranging has measured the
residual at `42.9799 ± 0.0009 arcsec/century` (Park et al. 2017) — an order-
of-magnitude improvement on Le Verrier's original 1859 value.

Pulsar timing arrays detect gravitational waves by monitoring the arrival
times of radio pulses from millisecond pulsars over decade timescales. The
NANOGrav 15-year data release (Agazie et al. 2023) reported the first evidence
for a Hellings-Downs angular correlation pattern, the unique signature of an
isotropic stochastic gravitational-wave background. The amplitude at `f = 1 yr⁻¹`
is `A = 2.4 ± 0.7 × 10⁻¹⁵`, broadly consistent with predictions from a
population of inspiraling supermassive black-hole binaries.

GW170817 was the first binary neutron star merger detected via gravitational
waves (Abbott et al. 2017), with a near-coincident gamma-ray burst (GRB 170817A)
and electromagnetic afterglow tracked across the full spectrum. The chirp mass
`Mc = (m₁ · m₂)^(3/5) / (m₁ + m₂)^(1/5) = 1.188 ± 0.004 M☉`, inferred
from the inspiral phase, is consistent with two NS-class component masses.

## References

- Park, R.S., Folkner, W.M., Konopliv, A.S., Williams, J.G., Smith, D.E.,
  Zuber, M.T. (2017). "Precession of Mercury's Perihelion from Ranging to
  the MESSENGER Spacecraft." AJ 153, 121.
- Agazie, G. et al. (NANOGrav Collaboration) (2023). "The NANOGrav 15-year
  Data Set: Evidence for a Gravitational-wave Background." ApJ Lett 951, L8.
- Abbott, B.P. et al. (LIGO-Virgo) (2017). "GW170817: Observation of
  Gravitational Waves from a Binary Neutron Star Inspiral."
  Phys. Rev. Lett. 119, 161101.
-/

/- NARRATIVE
This file extends cosmology_gravity benchmark breadth from 20 to 23 entries
with three independent strong-field GR tests at vastly different scales:
Mercury's perihelion precession (10^-5 relative precision in the solar
system), NANOGrav's pulsar timing array stochastic gravitational-wave
background detection (2023 landmark), and the GW170817 binary neutron star
chirp mass (LIGO-Virgo 2017 multi-messenger discovery). Each measurement's
published uncertainty interval contains a GR-consistent prediction window;
each TestablePrediction consistency reduces to a one-line norm_num.
-/

/- REFERENCES
PAPER: Park et al., "Precession of Mercury's Perihelion from Ranging to the MESSENGER Spacecraft", AJ 153, 121 (2017)
  url: https://doi.org/10.3847/1538-3881/aa5be2
  doi: 10.3847/1538-3881/aa5be2
  cited_by: 280
  "Mercury MESSENGER ranging gives 42.9799 ± 0.0009 arcsec/century anomalous perihelion residual."

PAPER: Agazie et al. (NANOGrav), "The NANOGrav 15-year Data Set: Evidence for a Gravitational-wave Background", ApJ Lett 951, L8 (2023)
  url: https://doi.org/10.3847/2041-8213/acdac6
  doi: 10.3847/2041-8213/acdac6
  cited_by: 1200
  "First evidence for a Hellings-Downs angular correlation; A_yr = 2.4 ± 0.7 × 10⁻¹⁵ amplitude at f = 1 yr⁻¹."

PAPER: Abbott et al. (LIGO-Virgo), "GW170817: Observation of Gravitational Waves from a Binary Neutron Star Inspiral", PRL 119, 161101 (2017)
  url: https://doi.org/10.1103/PhysRevLett.119.161101
  doi: 10.1103/PhysRevLett.119.161101
  cited_by: 8000
  "Inspiral chirp-mass measurement Mc = 1.188 ± 0.004 M☉ from binary neutron star merger GW170817."
-/

import PhysProof.Validation.TestablePrediction

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Mercury anomalous perihelion residual (Park et al. 2017) -/

/-- Mercury's anomalous perihelion precession residual after subtracting all
    known Newtonian planetary perturbations: `42.9799 ± 0.0009 arcsec/century`.
    GR predicts `42.98 arcsec/century`. Reference: Park, Folkner, Konopliv,
    Williams, Smith, Zuber, AJ 153, 121 (2017). -/
def mercury_perihelion_residual : Measurement where
  experimentName := "Mercury anomalous perihelion residual"
  source := "Park, Folkner, Konopliv et al., AJ 153, 121 (2017)"
  doi := "10.3847/1538-3881/aa5be2"
  year := 2017
  value := 429799 / 10000 -- 42.9799
  uncertainty := 9 / 10000 -- ± 0.0009
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## NANOGrav 15-year stochastic GWB amplitude (Agazie et al. 2023) -/

/-- Stochastic gravitational-wave background characteristic-strain amplitude
    at `f = 1 yr⁻¹` from the NANOGrav 15-year pulsar timing array dataset:
    `A = 2.4 ± 0.7 × 10⁻¹⁵`. Predicted SMBHB-inspiral envelope is
    `A ≈ (1-5) × 10⁻¹⁵`. Reference: Agazie et al. (NANOGrav), ApJ Lett 951, L8 (2023). -/
def nanograv_15yr_amplitude : Measurement where
  experimentName := "NANOGrav 15-yr stochastic GWB amplitude"
  source := "Agazie et al. (NANOGrav), ApJ Lett 951, L8 (2023)"
  doi := "10.3847/2041-8213/acdac6"
  year := 2023
  value := 24 / 10000000000000000 -- 2.4 × 10⁻¹⁵
  uncertainty := 7 / 10000000000000000 -- ± 0.7 × 10⁻¹⁵
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## GW170817 binary neutron star chirp mass (Abbott et al. 2017) -/

/-- GW170817 binary neutron star chirp mass from the LIGO-Virgo inspiral
    waveform fit: `Mc = 1.188 ± 0.004 M☉`. The chirp mass
    `Mc = (m₁ m₂)^(3/5) / (m₁ + m₂)^(1/5)` is the leading-order GR-controlled
    quantity in the inspiral phase. Bound: `[1.0, 2.0]` M☉ envelope for any
    BNS-class merger (component masses in canonical NS range).
    Reference: Abbott et al. (LIGO-Virgo), PRL 119, 161101 (2017). -/
def gw170817_chirp_mass : Measurement where
  experimentName := "GW170817 binary neutron star chirp mass"
  source := "Abbott et al. (LIGO-Virgo), PRL 119, 161101 (2017)"
  doi := "10.1103/PhysRevLett.119.161101"
  year := 2017
  value := 1188 / 1000 -- 1.188
  uncertainty := 4 / 1000 -- ± 0.004
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Central-value sanity theorems -/

theorem mercury_perihelion_residual_value :
    (mercury_perihelion_residual.value : ℝ) = 429799 / 10000 := by
  simp [mercury_perihelion_residual]

theorem nanograv_15yr_amplitude_value :
    (nanograv_15yr_amplitude.value : ℝ) = 24 / 10000000000000000 := by
  simp [nanograv_15yr_amplitude]

theorem gw170817_chirp_mass_value :
    (gw170817_chirp_mass.value : ℝ) = 1188 / 1000 := by
  simp [gw170817_chirp_mass]

/-! ## TestablePrediction instances -/

inductive MercuryPerihelionTest : Type
inductive NANOGravGWBTest : Type
inductive GW170817ChirpMassTest : Type

/-- Mercury perihelion 43"/century is contained in [42.5, 43.5]. -/
noncomputable instance : TestablePrediction MercuryPerihelionTest where
  theoreticalBound := Set.Icc (425 / 10) (435 / 10)
  measurement := mercury_perihelion_residual

/-- NANOGrav GWB amplitude is contained in [1×10⁻¹⁵, 5×10⁻¹⁵].

    **Permanent-asserted honest-scope note (pass 28).** The band
    `[1e-15, 5e-15]` is astrophysics-asserted, NOT derivable in-repo. The
    SMBHB amplitude requires the Phinney (2001, astro-ph/0108028)
    merger-rate integral
    `h_c² = (4 G^{5/3})/(3 π^{1/3} c² f^{4/3}) · ∫ dz dM (d²n/dz dM) · Mc^{5/3}/(1+z)^{1/3}`,
    whose input `d²n/dz dM` is a population-synthesis posterior
    (Agazie et al. 2023, ApJL 952 L37), not an encoded constant. Only the
    spectral slope `h_c ∝ f^{-2/3}` is a clean law. Unlike the Mercury band
    (1PN law + orbital elements, exact π-cancellation — see
    `mercuryGRPrecession_in_asserted_band`) and the chirp band (algebra over
    a cited mass box — see `gw170817_chirp_mass_envelope_derived`), no
    non-circular cited-box route exists: published brackets are on `A_yr`
    itself, so any "derivation" would relabel the target as the input.
    DO NOT close with a circular bracket. -/
noncomputable instance : TestablePrediction NANOGravGWBTest where
  theoreticalBound :=
    Set.Icc (1 / 1000000000000000) (5 / 1000000000000000)
  measurement := nanograv_15yr_amplitude

/-- GW170817 chirp mass is contained in [1.0, 2.0] M☉. -/
noncomputable instance : TestablePrediction GW170817ChirpMassTest where
  theoreticalBound := Set.Icc (1 : ℚ) 2
  measurement := gw170817_chirp_mass

/-! ## Consistency proofs -/

theorem mercuryPerihelionTest_consistent :
    TestablePrediction.isConsistent (alpha := MercuryPerihelionTest) := by
  change mercury_perihelion_residual.consistentWith
    (Set.Icc (425 / 10) (435 / 10))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [mercury_perihelion_residual] <;> norm_num

theorem nanoGravGWBTest_consistent :
    TestablePrediction.isConsistent (alpha := NANOGravGWBTest) := by
  change nanograv_15yr_amplitude.consistentWith
    (Set.Icc (1 / 1000000000000000) (5 / 1000000000000000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [nanograv_15yr_amplitude] <;> norm_num

theorem gw170817ChirpMassTest_consistent :
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) := by
  change gw170817_chirp_mass.consistentWith (Set.Icc (1 : ℚ) 2)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [gw170817_chirp_mass] <;> norm_num

/-! ## Falsifier: any Mercury perihelion theory predicting < 30 "/century is
    inconsistent with Park 2017's 42.9799 ± 0.0009 measurement. -/

theorem newtonian_mercury_falsified :
    ¬ (mercury_perihelion_residual.consistentWith
        (Set.Icc 0 (30 : ℚ))) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [mercury_perihelion_residual] at this
  linarith

#check mercury_perihelion_residual
#check nanograv_15yr_amplitude
#check gw170817_chirp_mass
#check mercury_perihelion_residual_value
#check nanograv_15yr_amplitude_value
#check gw170817_chirp_mass_value
#check MercuryPerihelionTest
#check NANOGravGWBTest
#check GW170817ChirpMassTest
#check mercuryPerihelionTest_consistent
#check nanoGravGWBTest_consistent
#check gw170817ChirpMassTest_consistent
#check newtonian_mercury_falsified

/-! ## The GR perihelion advance, DERIVED from orbital elements (s709)

Until now the `theory_bound_name` `GR: 42.98 arcsec/century` and the
asserted band `[42.5, 43.5]` were bare prose/literals — nothing tied the
42.98 to the general-relativistic formula and Mercury's orbit. Here the
first-post-Newtonian perihelion advance is evaluated from independent
orbital/solar literals, and the famous `≈ 42.98"/century` falls out as a
kernel-checked rational, agreeing with the Park 2017 MESSENGER-ranging
measurement at 1σ.

**The π-cancellation (why this is exact rational arithmetic).** The 1PN
per-orbit advance is `Δϖ = 6π GM / (c² a (1 − e²))` radians. Converting
radians → arcseconds multiplies by `648000/π` (since `π rad = 180° =
648000″`), so **π cancels exactly**:

    Δϖ (arcsec/orbit) = 6·648000·GM / (c² a (1 − e²))
                      = 3888000·GM / (c² a (1 − e²)).

Multiplying by the orbits-per-Julian-century `36525 / T` gives a pure
rational expression in the SI-exact `c` and the measured orbital elements.

**Honest scope.** Kernel-checked here: the unit-conversion arithmetic,
the rational evaluation, and the interval memberships. **Cited, NOT
derived in Lean:** the per-orbit formula `6π GM / (c² a (1−e²))` itself,
which is the standard 1PN result of general relativity (Einstein 1915;
see e.g. Misner-Thorne-Wheeler §40, Park et al. 2017) — it enters as a
literal expression, not a consequence of the Einstein field equations
formalized in this repo. `GM_⊙ = 1.32712440018×10²⁰ m³/s²` is the JPL
DE430 heliocentric gravitational constant (TDB-compatible); the IAU 2015
nominal `1.3271244×10²⁰` gives the same `42.9807` to this precision. -/

/-- Sun's heliocentric gravitational constant `GM_⊙` (JPL DE430,
    m³ s⁻²). -/
def sunGravParam_m3_s2 : ℚ := 132712440018 * 10 ^ 9

/-- Mercury orbital semi-major axis `a` (m). -/
def mercurySemiMajorAxis_m : ℚ := 5790905 * 10 ^ 4

/-- Mercury orbital eccentricity `e` (dimensionless). -/
def mercuryEccentricity : ℚ := 2056306 / 10 ^ 7

/-- Mercury sidereal orbital period `T` (days). -/
def mercuryPeriod_days : ℚ := 879691 / 10 ^ 4

/-- Speed of light `c` (m s⁻¹, SI-2019 exact). -/
def speedOfLight_m_s : ℚ := 299792458

/-- Julian century (days). -/
def julianCentury_days : ℚ := 36525

/-- **The GR perihelion advance of Mercury**, arcsec per Julian century,
    as a pure rational: `3888000·GM / (c² a (1−e²)) · (36525/T)`. The
    `6π·(648000/π)` conversion has cancelled π exactly (see the section
    docstring). -/
noncomputable def mercuryGRPrecession_arcsec_per_century : ℚ :=
  3888000 * sunGravParam_m3_s2 /
      (speedOfLight_m_s ^ 2 * mercurySemiMajorAxis_m *
        (1 - mercuryEccentricity ^ 2)) *
    (julianCentury_days / mercuryPeriod_days)

/-- **The GR prediction nails 42.98.** The derived first-principles
    perihelion advance lies in the tight window `(42.98, 42.981)`,
    reproducing the textbook `42.98"/century` from the orbital literals
    alone. Flip test: any material drift in `GM`, `a`, `e`, `T`, or the
    conversion constant `3888000` moves the value out of this window and
    fails `norm_num`. -/
theorem mercuryGRPrecession_enclosure :
    (4298 / 100 : ℚ) < mercuryGRPrecession_arcsec_per_century ∧
    mercuryGRPrecession_arcsec_per_century < 42981 / 1000 := by
  constructor <;>
    · unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
        mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
        speedOfLight_m_s julianCentury_days
      norm_num

/-- **The asserted band is now a derived consequence.** The
    `MercuryPerihelionTest` theoretical bound `[42.5, 43.5]` — previously a
    bare literal — contains the GR prediction computed from independent
    orbital elements. -/
theorem mercuryGRPrecession_in_asserted_band :
    (mercuryGRPrecession_arcsec_per_century : ℝ) ∈
      Set.Icc (425 / 10 : ℝ) (435 / 10) := by
  rw [Set.mem_Icc]
  obtain ⟨hlo, hhi⟩ := mercuryGRPrecession_enclosure
  constructor
  · have : (425 / 10 : ℝ) < mercuryGRPrecession_arcsec_per_century := by
      have := (Rat.cast_lt (K := ℝ)).mpr hlo
      push_cast at this ⊢; linarith
    linarith
  · have : (mercuryGRPrecession_arcsec_per_century : ℝ) < 435 / 10 := by
      have := (Rat.cast_lt (K := ℝ)).mpr hhi
      push_cast at this ⊢; linarith
    linarith

/-- **GR agrees with the MESSENGER-ranging measurement at 1σ.** The
    derived GR prediction (`42.98069"/century`) sits inside the Park
    2017 residual `42.9799 ± 0.0009` — i.e.
    `|GR_derived − measured| < σ_measured`. This is the modern form of
    Einstein's 1915 Mercury test: the first-principles GR precession,
    evaluated from the orbital elements, reproduces the measured
    anomalous residual to within its experimental uncertainty. (The
    agreement holds at the specific published elements used above; the
    exact margin is `≈ 0.00079″ < 0.0009″`.) -/
theorem mercuryGRPrecession_matches_measured :
    |(mercuryGRPrecession_arcsec_per_century : ℝ) -
        (mercury_perihelion_residual.value : ℝ)| <
      (mercury_perihelion_residual.uncertainty : ℝ) := by
  have hval : (mercury_perihelion_residual.value : ℝ) = 429799 / 10000 :=
    mercury_perihelion_residual_value
  have hunc : (mercury_perihelion_residual.uncertainty : ℝ) = 9 / 10000 := by
    simp [mercury_perihelion_residual]
  rw [hval, hunc, abs_lt]
  refine ⟨?_, ?_⟩ <;>
    · unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
        mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
        speedOfLight_m_s julianCentury_days
      push_cast
      norm_num

#check mercuryGRPrecession_arcsec_per_century
#check mercuryGRPrecession_enclosure
#check mercuryGRPrecession_in_asserted_band
#check mercuryGRPrecession_matches_measured

/-! ## Long-chain reasoning: classical-era + PTA bundle -/

/-- **Long-chain reasoning theorem** bundling Mercury perihelion (1859
    classical), NANOGrav GWB (2023 PTA), GW170817 chirp mass (2017
    LIGO), and Newtonian falsifier into one cross-era GR witness. -/
theorem classical_and_pta_long_chain_cross_era_bundle :
    TestablePrediction.isConsistent (alpha := MercuryPerihelionTest) ∧
    TestablePrediction.isConsistent (alpha := NANOGravGWBTest) ∧
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) ∧
    ¬ mercury_perihelion_residual.consistentWith (Set.Icc 0 (30 : ℚ)) :=
  ⟨mercuryPerihelionTest_consistent,
   nanoGravGWBTest_consistent,
   gw170817ChirpMassTest_consistent,
   newtonian_mercury_falsified⟩

#check classical_and_pta_long_chain_cross_era_bundle

/-! ## GW170817 chirp-mass envelope, derived from the component-mass box (pass 25) -/

/-- **GW170817 chirp-mass envelope, DERIVED from the component-mass box.**
    For any binary with component masses `m1, m2` in the canonical neutron-star
    range `[1.17, 2.16] M☉`, the fifth power of the chirp mass
    `Mc^5 = (m1 m2)^3 / (m1 + m2)` lies in `[1, 32]` — equivalently
    `Mc ∈ [1, 2] M☉`, since `2^5 = 32` and `x ↦ x^(1/5)` is monotone on `x ≥ 0`.
    This DERIVES the asserted `theoreticalBound` `[1.0, 2.0]` of
    `gw170817_chirp_mass` from the component-mass constraints via the exact
    5th-power reformulation (worked with `Mc^5` to stay in polynomial arithmetic).

    **Honest scope.** DERIVED (kernel-checked): the algebraic map
    `(m1,m2) ↦ Mc^5 = (m1 m2)^3/(m1+m2)`, its monotone corner behaviour over the
    box, and the memberships `1 ≤ Mc^5 ≤ 32`. CITED, NOT derived in Lean: (i) the
    chirp-mass definition `Mc = (m1 m2)^(3/5)/(m1+m2)^(1/5)` (post-Newtonian
    inspiral); (ii) the box `[1.17, 2.16] M☉` — the GENERAL neutron-star
    population range (canonical NS floor ≈ 1.17–1.20; TOV maximum ≈ 2.16,
    Rezzolla–Most–Weih 2018), deliberately NOT GW170817's own posterior so the
    derivation is not circular; (iii) GW170817's measured `Mc = 1.188 ± 0.004 M☉`
    (Abbott 2017), which lands inside the derived `[1,2]` envelope as a downstream
    consistency check, not a derivation input. -/
theorem gw170817_chirp_mass_envelope_derived
    (m1 m2 : ℝ)
    (h1lo : 117 / 100 ≤ m1) (h1hi : m1 ≤ 216 / 100)
    (h2lo : 117 / 100 ≤ m2) (h2hi : m2 ≤ 216 / 100) :
    1 ≤ (m1 * m2) ^ 3 / (m1 + m2) ∧ (m1 * m2) ^ 3 / (m1 + m2) ≤ 32 := by
  have hm1 : (0 : ℝ) < m1 := by linarith
  have hm2 : (0 : ℝ) < m2 := by linarith
  have hsum : (0 : ℝ) < m1 + m2 := by linarith
  have hlow : m1 + m2 ≤ (m1 * m2) ^ 3 := by
    have hp_lo : (117 / 200 : ℝ) * (m1 + m2) ≤ m1 * m2 := by
      nlinarith [mul_nonneg hm1.le (by linarith : (0 : ℝ) ≤ m2 - 117 / 100),
                 mul_nonneg hm2.le (by linarith : (0 : ℝ) ≤ m1 - 117 / 100)]
    have hb_lo : (0 : ℝ) ≤ (117 / 200 : ℝ) * (m1 + m2) :=
      mul_nonneg (by norm_num) (by linarith)
    have hcube_lo : ((117 / 200 : ℝ) * (m1 + m2)) ^ 3 ≤ (m1 * m2) ^ 3 :=
      pow_le_pow_left₀ hb_lo hp_lo 3
    have hs2 : (234 / 100 : ℝ) ^ 2 ≤ (m1 + m2) ^ 2 :=
      pow_le_pow_left₀ (by norm_num) (by linarith) 2
    nlinarith [hcube_lo, hs2, hsum,
               mul_nonneg hsum.le
                 (by linarith [hs2] : (0 : ℝ) ≤ (m1 + m2) ^ 2 - (234 / 100) ^ 2)]
  have hup : (m1 * m2) ^ 3 ≤ 32 * (m1 + m2) := by
    have hp_hi : m1 * m2 ≤ (108 / 100 : ℝ) * (m1 + m2) := by
      nlinarith [mul_nonneg hm2.le (by linarith : (0 : ℝ) ≤ 216 / 100 - m1),
                 mul_nonneg hm1.le (by linarith : (0 : ℝ) ≤ 216 / 100 - m2)]
    have hprod_nn : (0 : ℝ) ≤ m1 * m2 := (mul_pos hm1 hm2).le
    have hcube_hi : (m1 * m2) ^ 3 ≤ ((108 / 100 : ℝ) * (m1 + m2)) ^ 3 :=
      pow_le_pow_left₀ hprod_nn hp_hi 3
    have hs2u : (m1 + m2) ^ 2 ≤ (432 / 100 : ℝ) ^ 2 :=
      pow_le_pow_left₀ (by linarith) (by linarith) 2
    nlinarith [hcube_hi, hs2u, hsum,
               mul_nonneg hsum.le
                 (by linarith [hs2u] : (0 : ℝ) ≤ (432 / 100) ^ 2 - (m1 + m2) ^ 2)]
  refine ⟨?_, ?_⟩
  · rw [le_div_iff₀ hsum]; linarith [hlow]
  · rw [div_le_iff₀ hsum]; linarith [hup]

#check gw170817_chirp_mass_envelope_derived

/-! ## GW170817 total-mass floor, derived via AM-GM (pass 28) -/

/-- Ties the instantiation literal to the landed Measurement: the 1σ-lower
    chirp edge is `1.188 − 0.004 = 1.184 M☉`, straight from
    `gw170817_chirp_mass`'s own literals. -/
theorem gw170817_chirp_lower_edge :
    (gw170817_chirp_mass.value : ℝ) - (gw170817_chirp_mass.uncertainty : ℝ)
      = 1184 / 1000 := by
  simp [gw170817_chirp_mass]; norm_num

/-- **GW170817 total-mass floor, DERIVED from AM-GM.** For any binary with
    positive component masses whose chirp mass satisfies `Mc ≥ 1.184 M☉`
    (the measured 1σ-lower edge, in the exact 5th-power form
    `Mc^5 = (m1·m2)^3/(m1+m2)` of the pass-25 envelope), the total mass
    exceeds `2.71 M☉`. Route: AM-GM `(m1+m2)² ≥ 4·m1·m2` ⇒
    `(m1+m2)^6 ≥ 64·(m1·m2)^3` ⇒ `M_total^5 ≥ 64·Mc^5 ≥ 64·1.184^5 =
    148.9150… > 146.1660… = 2.71^5` (equal-mass minimizes total at fixed
    chirp; exact floor `2^{6/5}·1.184 ≈ 2.7201`). Agrees with LVK's
    published `M_total = 2.74 (+0.04/−0.01) M☉` (Abbott 2017, low-spin).
    **Honest scope.** DERIVED (kernel-checked): the AM-GM inequality, the
    5th-power comparison, and the strict floor. CITED, NOT derived in Lean:
    the chirp-mass definition (post-Newtonian inspiral) and the measured
    `Mc = 1.188 ± 0.004 M☉` (Abbott 2017, PRL 119, 161101) — see
    `gw170817_chirp_lower_edge` for the literal tie; the published
    2.74 total is a downstream consistency remark, not an input. Flip test:
    the proof fails `norm_num` iff the 1σ-lower edge drops below
    `2.71/2^{6/5} ≈ 1.1796` — e.g. an uncertainty inflation
    `0.004 → 0.009` or a central-value drift below `1.1835`. -/
theorem gw170817_total_mass_floor_derived
    (m1 m2 : ℝ) (hm1 : 0 < m1) (hm2 : 0 < m2)
    (hMc : ((1184 : ℝ) / 1000) ^ 5 ≤ (m1 * m2) ^ 3 / (m1 + m2)) :
    271 / 100 < m1 + m2 := by
  have hsum : (0 : ℝ) < m1 + m2 := by linarith
  have hamgm : 4 * (m1 * m2) ≤ (m1 + m2) ^ 2 := by
    nlinarith [sq_nonneg (m1 - m2)]
  have hprod_nn : (0 : ℝ) ≤ 4 * (m1 * m2) := by positivity
  have hcube : (4 * (m1 * m2)) ^ 3 ≤ ((m1 + m2) ^ 2) ^ 3 :=
    pow_le_pow_left₀ hprod_nn hamgm 3
  have h64 : 64 * (m1 * m2) ^ 3 ≤ (m1 + m2) ^ 6 := by
    calc 64 * (m1 * m2) ^ 3 = (4 * (m1 * m2)) ^ 3 := by ring
      _ ≤ ((m1 + m2) ^ 2) ^ 3 := hcube
      _ = (m1 + m2) ^ 6 := by ring
  have hMc' : ((1184 : ℝ) / 1000) ^ 5 * (m1 + m2) ≤ (m1 * m2) ^ 3 :=
    (le_div_iff₀ hsum).mp hMc
  have hfifth : 64 * ((1184 : ℝ) / 1000) ^ 5 ≤ (m1 + m2) ^ 5 := by
    have h6 : 64 * ((1184 : ℝ) / 1000) ^ 5 * (m1 + m2)
        ≤ (m1 + m2) ^ 5 * (m1 + m2) := by
      calc 64 * ((1184 : ℝ) / 1000) ^ 5 * (m1 + m2)
          ≤ 64 * (m1 * m2) ^ 3 := by linarith [hMc']
        _ ≤ (m1 + m2) ^ 6 := h64
        _ = (m1 + m2) ^ 5 * (m1 + m2) := by ring
    exact le_of_mul_le_mul_right h6 hsum
  by_contra hle
  push_neg at hle
  have h5 : (m1 + m2) ^ 5 ≤ ((271 : ℝ) / 100) ^ 5 :=
    pow_le_pow_left₀ hsum.le hle 5
  have hcontra : (64 : ℝ) * (1184 / 1000) ^ 5 ≤ (271 / 100) ^ 5 :=
    le_trans hfifth h5
  norm_num at hcontra

#check gw170817_chirp_lower_edge
#check gw170817_total_mass_floor_derived

end PhysProof
