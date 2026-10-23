/- @dashboard
id: classical_and_pta_test
label: Classical GR + Pulsar Timing Array Tests
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction
desc: Three independent tests of GR in different regimes — Mercury perihelion precession (Le Verrier-Einstein; weak-field, first post-Newtonian), NANOGrav 15-year stochastic gravitational-wave background (2023 detection), and the GW170817 binary neutron star chirp mass.
relevance: Mercury's 43"/century anomalous perihelion precession was one of GR's first three classical tests (Einstein 1915); modern ephemeris fits to radiometric ranging of the MESSENGER spacecraft give the total precession to 0.0015"/century, with the GR term computed inside the fitted PPN model rather than measured as a residual (Park et al. 2017). The NANOGrav 15-year data release (Agazie et al. 2023) reported the first evidence for a Hellings-Downs angular correlation, consistent with a stochastic gravitational-wave background at f = 1 yr⁻¹. GW170817's binary neutron star inspiral (Abbott et al. 2017) gave a precision chirp mass measurement consistent with two NS-class component masses. Domain cosmology_gravity expands from 20 to 23 benchmarks.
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
  display_name: "Mercury perihelion GR term, PPN-fitted (Park et al. 2017, Table 3)"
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
Picture three measuring gauges of wildly different sizes, each a dot (a reading) with a short bar through it (its error wobble): a planet's tiny orbital drift, a faint hum picked up by timing distant cosmic clocks, and the mass of two colliding stars. Behind each gauge sits a painted band labeled "what Einstein's gravity predicts," and this file is the careful check that every needle, wobble and all, lands inside its green band, plus a fourth check showing that a band drawn at 0 to 30 sits too far to the side to ever catch the planet's needle. The real construct is a **Measurement** (a value with an uncertainty) whose whole wobble interval is checked to lie inside a predicted interval, every check confirmed by exact arithmetic.
confidence: 70
breaks: The planet's "needle" is not a raw reading: it is Einstein's own correction term as computed inside JPL's orbit model fitted to MESSENGER spacecraft ranging (Park et al. 2017, Table 3), so the planet gauge partly checks the theory against its own fitted model, and Newtonian gravity puts 0 on that term by construction rather than missing a measured band. Two of the three painted bands are now re-derived in-file (the Mercury band from the 1PN law with exact pi-cancellation, s709; the chirp band from the component-mass box, pass 25), but the NANOGrav band is still a published number typed in by hand — its SMBHB amplitude rests on a population-synthesis posterior no kernel arithmetic can reach — so the picture overstates how much is computed for that one gauge; it also drops the physics meaning of chirp mass or a Hellings-Downs correlation.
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

- `mercury_perihelion_residual` : Mercury perihelion GR (gravitoelectric) term of the MESSENGER-fitted ephemeris (Park 2017, Table 3; computed in the fitted model, not a subtraction residual)
- `nanograv_15yr_amplitude`     : NANOGrav 15-year stochastic GWB at 1/yr
- `gw170817_chirp_mass`         : GW170817 BNS chirp mass (Abbott 2017)

## Physics context

Mercury's anomalous perihelion precession of approximately 43 arcseconds per
Julian century, after subtracting all known Newtonian planetary perturbations,
was one of Einstein's three classical tests of GR (1915). The GR prediction
is `42.98 arcsec/century`. Park et al. (2017) fit JPL's PPN ephemeris to
radiometric ranging to the MESSENGER spacecraft. They report the total
precession `575.3100 ± 0.0015″/century` (its uncertainty is the root-sum-square
of the Table 3 components, Section 4), the PPN parameter
`(β − 1) = (−2.7 ± 3.9) × 10⁻⁵` (abstract and Section 5; Table 1 prints
`−2.6 ± 3.9`), with `γ` constrained to the Cassini value (Section 2), and a
breakdown (Table 3) in which the gravitoelectric (GR) term is
`42.9799 ± 0.0009″/century`. That term is computed in the fitted model at the
fitted parameters; it is not a measured residual (Park et al. contrast their
method with Clemence's subtraction, Section 4). Comparing it with the GR
formula therefore checks `(2 − β + 2γ)/3 ≈ 1` (Park's Eq. (1)) together with
evaluation conventions, not the existence of the anomaly.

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
with three independent GR tests at vastly different scales:
Mercury's perihelion precession (the GR term of the MESSENGER-fitted
ephemeris, whose 2 x 10^-5 relative uncertainty comes from the PPN beta and
gamma alone), NANOGrav's pulsar timing array stochastic gravitational-wave
background detection (2023 landmark), and the GW170817 binary neutron star
chirp mass (LIGO-Virgo 2017 multi-messenger discovery). Each measurement's
published uncertainty interval lies inside a GR-consistent prediction window;
each TestablePrediction consistency reduces to a one-line norm_num.
-/

/- REFERENCES
PAPER: Park et al., "Precession of Mercury's Perihelion from Ranging to the MESSENGER Spacecraft", AJ 153, 121 (2017)
  url: https://doi.org/10.3847/1538-3881/aa5be2
  doi: 10.3847/1538-3881/aa5be2
  cited_by: 280
  "Table 3: Gravitoelectric (Schwarzschild-like) 42.9799 ± 0.0009; Total 575.3100 ± 0.0015 [″/century; contributions computed in the MESSENGER-fitted PPN ephemeris]. Abstract: (β − 1) = (−2.7 ± 3.9) × 10⁻⁵ [Table 1 prints −2.6 ± 3.9]."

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
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Mercury perihelion: GR (gravitoelectric) term of the MESSENGER-fitted ephemeris (Park et al. 2017, Table 3) -/

/-- The gravitoelectric (Schwarzschild-like) contribution to the precession
    of Mercury's perihelion along its mean orbit plane,
    `42.9799 ± 0.0009 arcsec/Julian century`. Reference: Park, Folkner,
    Konopliv, Williams, Smith, Zuber, AJ 153, 121 (2017).

    **The source's own description (FETCHED session 917: IOP publisher PDF,
    sha256 `24fb2153…380b`; the copy is kept locally, not committed, because
    it is the publisher's PDF).**
    * Table 3 caption (p. 6): "The Breakdown of Estimated Contributions and
      Uncertainties from the Planets, Asteroids, GE effect, LT effect, and
      Solar Quadrupole Moment to the Precession Rate of Mercury's Perihelion
      Computed in the coordinate Frame Defined in Section 4"; row
      "Gravitoelectric (Schwarzschild-like) 42.9799 ± 0.0009".
    * Section 4 (p. 6): "The precession due to the GE effect was computed by
      comparing the precession from the integration with the speed of light
      essentially infinite, then subtracting the effect due to LT and
      planetary GM contributions in the PPN formulation."
    * Section 4 (p. 6): "The uncertainty in the GE contribution was
      determined by the uncertainty in γ from the Cassini determination
      (Bertotti et al. 2003) and β from MESSENGER ranging."
    * Section 4 (p. 5): "the observed GE precession was estimated in Clemence
      by subtracting the computed planetary effects from the total measured
      precession of perihelion of Mercury, whereas we determine the GE effect
      by isolating it in the numerically integrated ephemeris".

    **What the number therefore is.** A term COMPUTED in JPL's PPN ephemeris
    fitted to MESSENGER ranging, not a residual left after subtracting
    Newtonian perturbations from a measured total. By Park's Eq. (1)
    (Section 2),
    `ϖ̇_GE = (2 − β + 2γ) GM⊙ n / (c² a (1 − e²))`, it is GR's 1PN term
    scaled by `(2 − β + 2γ)/3`. Park's integrated ephemeris uses "Initial
    conditions and parameters from the fit" (Section 3), so it carries the
    fitted `β`; the paper does not print the `β`, `γ` used for this row, and
    Section 2 says "we constrain the value of γ to the Cassini experiment
    value" (`(γ − 1) = (2.1 ± 2.3) × 10⁻⁵`, Bertotti et al. 2003 as quoted by
    Park; Bertotti not fetched). The `± 0.0009` propagates the `β` and `γ`
    uncertainties only. Newtonian gravity
    contributes 0 to this term by construction. Table 3's rows sum to its
    total `575.3100 ± 0.0015` exactly, and that `± 0.0015` is "simply the
    root-sum-square of the uncertainties shown in Table 3" (Section 4), so no
    independent residual can be read off the table.

    **Known misnomer.** The identifier `mercury_perihelion_residual` predates
    the session-917 source check and misdescribes the datum: it is not a
    residual. The name is kept deliberately (session 917): earlier journals,
    generated registries and published pages cite it, and this docstring
    carries the correction. -/
def mercury_perihelion_residual : Measurement where
  experimentName := "Mercury perihelion gravitoelectric (1PN) term, PPN-fitted (Park 2017 Table 3)"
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

/-! ## Falsifier: the fitted GR term lies outside any window inside [0, 30] ″/century.

    The theorem below proves, as exact arithmetic, that the interval
    `42.9799 ± 0.0009` is not contained in `[0, 30]`. What that means
    physically (session-917 source check, Park et al. 2017, FETCHED): the
    datum is GR's gravitoelectric term computed in the MESSENGER-fitted
    ephemeris (Table 3), the difference between finite- and infinite-speed-
    of-light integrations (Section 4), so Newtonian gravity contributes 0 to
    it by construction; Newtonian theory's prediction for the TOTAL
    precession (about 532″/century in Table 3's non-relativistic rows) is
    not "< 30″/century". The theorem is therefore the in-model form of
    "Newton fails", not a comparison of Newtonian theory with data. The
    data-side evidence is Park et al.'s fit itself, with
    `(β − 1) = (−2.7 ± 3.9) × 10⁻⁵` (abstract and Section 5). Table 3's rows
    sum to its total exactly, so subtracting its non-relativistic rows from
    the total returns GE + LT `= 42.9779` (or `43.0065` if solar oblateness
    is left in) identically; Park prints no independent residual and no
    uncertainty for either difference.

    **Known misnomer.** `newtonian_mercury_falsified` overstates what is
    proved; the name is kept deliberately (session 917), with this paragraph
    as the correction. -/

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
kernel-checked rational, within 0.0009″ of the gravitoelectric term of Park
et al.'s MESSENGER-fitted ephemeris (Table 3); see
`mercuryGRPrecession_matches_measured` for what that comparison does and does
not test.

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
formalized in this repo. `GM_⊙ = 1.32712440018×10²⁰ m³/s²` is a
heliocentric gravitational constant whose source was not re-checked in
session 917; it is NOT the JPL DE430 value, which is
`132712440041.939400 km³/s²` = `1.327124400419394×10²⁰ m³/s²` (Folkner et
al. 2014, IPN Progress Report 42-196, Table 8 "Mass parameters of major
bodies"; FETCHED session 917, sha256 `76df7694…196f`). The two differ by
`≈ 1.8×10⁻¹⁰` relative, far below the precision used here; the IAU 2015
nominal `1.3271244×10²⁰` (attribution not re-checked) likewise gives the
same `42.9807` to this precision. -/

/-- Sun's heliocentric gravitational constant `GM_⊙` (m³ s⁻²). Source of
    this literal not re-checked; see the section note for the fetched
    DE430 value, which differs by `≈ 1.8×10⁻¹⁰` relative. -/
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

/-- **The GR prediction nails 42.98.** The cited 1PN formula (see the
    section note: the formula is cited, not derived in Lean), evaluated on
    the in-file orbital literals, lies in the tight window `(42.98, 42.981)`,
    reproducing the textbook `42.98"/century`. Flip test: any material drift in `GM`, `a`, `e`, `T`, or the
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

/-- **The 1PN value on the in-file elements lies within 0.0009″ of Park et
    al.'s fitted GR term.** The cited 1PN formula at `β = γ = 1`, evaluated
    on the in-file elements (`42.98069″/century`), is within `0.0009` of the
    gravitoelectric term `42.9799` of Park et al. 2017, Table 3, i.e.
    `|GR_formula − value| < uncertainty`; the margin is `≈ 0.00079″`.

    **Scope (session-917 source check; Park et al. 2017 FETCHED, see the
    docstring of `mercury_perihelion_residual` for the quotations).**
    Park's term is not a measured anomalous residual. It is the same 1/c²
    term, computed in JPL's PPN ephemeris fitted to MESSENGER ranging, and
    its `± 0.0009` propagates only the `β`, `γ` uncertainties ("The
    uncertainty in the GE contribution was determined by the uncertainty in
    γ from the Cassini determination (Bertotti et al. 2003) and β from
    MESSENGER ranging", Section 4). So this comparison checks, at most,
    (i) that the analytic formula on these elements reproduces JPL's
    numerically isolated term to `≈ 2 × 10⁻⁵` relative, and (ii) that
    `(2 − β + 2γ)/3` is close to 1. It is not Einstein's 1915 test
    (measured total minus computed Newtonian perturbations).

    **The 1σ agreement does not discriminate.** Scaling the in-file value by
    Park's Eq. (1) factor `(2 − β + 2γ)/3` at the fitted
    `β − 1 = −2.7 × 10⁻⁵` gives `≈ 42.98107` (nominal `γ = 1`) or
    `≈ 42.98168` (Cassini `γ − 1 = 2.1 × 10⁻⁵`), which is `≈ 1.3σ` or
    `≈ 2.0σ` above the row (session-917 arithmetic on Eq. (1), not printed
    by Park). The agreement holds only because GR's `β = γ = 1` value is set
    against a row computed at the fitted parameters; the offset (extraction
    convention along the mean orbit plane versus this osculating-element
    formula, element set, nominal `γ`) is comparable to or larger than the
    `0.0009` band, and its cause is not identified. The direct GR test this source supports is its
    fitted `(β − 1) = (−2.7 ± 3.9) × 10⁻⁵` (abstract and Section 5; Table 1
    prints `−2.6 ± 3.9`), consistent with GR's `β = 1`, within PPN and with
    `γ` from Cassini.

    **Known misnomer.** "matches_measured" overstates what is compared; the
    name is kept deliberately (session 917), with this paragraph as the
    correction. -/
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

/-- **Long-chain reasoning theorem** bundling Mercury perihelion (the
    gravitoelectric term of Park et al. 2017's MESSENGER-fitted ephemeris,
    inside `[42.5, 43.5]`), NANOGrav GWB (2023 PTA), GW170817 chirp mass
    (2017 LIGO), and the `[0, 30]` exclusion for the Mercury term (see the
    falsifier section for what it does and does not show) into one
    cross-era GR witness. -/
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
  push Not at hle
  have h5 : (m1 + m2) ^ 5 ≤ ((271 : ℝ) / 100) ^ 5 :=
    pow_le_pow_left₀ hsum.le hle 5
  have hcontra : (64 : ℝ) * (1184 / 1000) ^ 5 ≤ (271 / 100) ^ 5 :=
    le_trans hfifth h5
  norm_num at hcontra

#check gw170817_chirp_lower_edge
#check gw170817_total_mass_floor_derived

/-- The 1PN general-relativistic Mercury perihelion advance
    `mercuryGRPrecession_arcsec_per_century` (derived with exact π-cancellation
    from the solar gravitational parameter and Mercury's orbital elements) lies
    inside both the MESSENGER-fitted 1σ interval
    `mercury_perihelion_residual.interval` and the `MercuryPerihelionTest`
    theoretical bound `[42.5, 43.5]`, alongside `MercuryPerihelionTest`
    consistency. -/
theorem mercury_gr_precession_matches_derived :
    (mercuryGRPrecession_arcsec_per_century : ℝ) ∈ mercury_perihelion_residual.interval ∧
    (mercuryGRPrecession_arcsec_per_century : ℝ) ∈ Set.Icc (425 / 10 : ℝ) (435 / 10) ∧
    TestablePrediction.isConsistent (alpha := MercuryPerihelionTest) := by
  refine ⟨?_, mercuryGRPrecession_in_asserted_band, mercuryPerihelionTest_consistent⟩
  rw [Measurement.interval, Set.mem_Icc]
  have h := abs_lt.mp mercuryGRPrecession_matches_measured
  constructor <;> linarith [h.1, h.2]

/-- Any binary neutron star system with positive component masses `m1, m2 > 0`
    whose 5th-power chirp mass `(m1 * m2) ^ 3 / (m1 + m2)` equals `Mc ^ 5` for
    some `Mc` in the LIGO-Virgo 1σ interval `gw170817_chirp_mass.interval`
    (`[1.184, 1.192] M☉`) satisfies the AM-GM total-mass floor
    `2.71 < m1 + m2` and `Mc ∈ [1, 2]`, while canonical NS component masses in
    `[1.17, 2.16] M☉` satisfy `(m1 * m2) ^ 3 / (m1 + m2) ∈ [1, 32]`. -/
theorem gw170817_chirp_and_total_mass_matches_derived :
    (∀ m1 m2 Mc : ℝ, 0 < m1 → 0 < m2 →
      Mc ∈ gw170817_chirp_mass.interval →
      (m1 * m2) ^ 3 / (m1 + m2) = Mc ^ 5 →
      271 / 100 < m1 + m2 ∧ Mc ∈ Set.Icc (1 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) := by
  refine ⟨?_, gw170817ChirpMassTest_consistent⟩
  intro m1 m2 Mc hm1 hm2 hMc hEq
  have hMc_bounds : (1184 / 1000 : ℝ) ≤ Mc ∧ Mc ≤ 1192 / 1000 := by
    rw [Measurement.interval, Set.mem_Icc] at hMc
    simp only [gw170817_chirp_mass] at hMc
    constructor <;> linarith [hMc.1, hMc.2]
  have hpow5 : ((1184 : ℝ) / 1000) ^ 5 ≤ (m1 * m2) ^ 3 / (m1 + m2) := by
    rw [hEq]
    exact pow_le_pow_left₀ (by norm_num) hMc_bounds.1 5
  refine ⟨gw170817_total_mass_floor_derived m1 m2 hm1 hm2 hpow5, ?_⟩
  rw [Set.mem_Icc]
  constructor <;> linarith [hMc_bounds.1, hMc_bounds.2]

/-- Park et al. (2017) Eq. (1) PPN gravitoelectric scaling factor
    `(2 - β + 2γ) / 3`, which equals `1` in general relativity (`β = γ = 1`). -/
noncomputable def pta_w6_ppnFactor (beta gamma : ℝ) : ℝ :=
  (2 - beta + 2 * gamma) / 3

/-- Across the MESSENGER 1σ interval for `β - 1 ∈ [-6.6 × 10⁻⁵, 1.2 × 10⁻⁵]`
    (Park et al. 2017) and Cassini 1σ interval for `γ - 1 ∈ [-0.2 × 10⁻⁵, 4.4 × 10⁻⁵]`
    (Bertotti et al. 2003), the PPN factor `pta_w6_ppnFactor beta gamma` equals `1` at
    `β = γ = 1`, deviates from `1` by at most `5.2 × 10⁻⁵`, and keeps the PPN-scaled
    Mercury perihelion advance inside `MercuryPerihelionTest.theoreticalBound`
    (`[42.5, 43.5]`) and within `4σ` (`0.0036″/century`) of `mercury_perihelion_residual`. -/
theorem pta_w6_mercury_ppn_factor_matches_derived :
    pta_w6_ppnFactor 1 1 = 1 ∧
    (∀ beta gamma : ℝ,
      -66 / 10 ^ 6 ≤ beta - 1 → beta - 1 ≤ 12 / 10 ^ 6 →
      -2 / 10 ^ 6 ≤ gamma - 1 → gamma - 1 ≤ 44 / 10 ^ 6 →
      |pta_w6_ppnFactor beta gamma - 1| ≤ 52 / 10 ^ 6 ∧
      pta_w6_ppnFactor beta gamma * (mercuryGRPrecession_arcsec_per_century : ℝ) ∈
        TestablePrediction.theoreticalBound (alpha := MercuryPerihelionTest) ∧
      |pta_w6_ppnFactor beta gamma * (mercuryGRPrecession_arcsec_per_century : ℝ) -
        (mercury_perihelion_residual.value : ℝ)| <
        4 * (mercury_perihelion_residual.uncertainty : ℝ)) := by
  refine ⟨by unfold pta_w6_ppnFactor; norm_num, ?_⟩
  intro beta gamma hb_lo hb_hi hg_lo hg_hi
  have hppn_lo : -16 / 10 ^ 6 ≤ pta_w6_ppnFactor beta gamma - 1 := by
    unfold pta_w6_ppnFactor
    linarith
  have hppn_hi : pta_w6_ppnFactor beta gamma - 1 ≤ 52 / 10 ^ 6 := by
    unfold pta_w6_ppnFactor
    linarith
  obtain ⟨hgr_lo_q, hgr_hi_q⟩ := mercuryGRPrecession_enclosure
  have hgr_lo : (4298 / 100 : ℝ) < (mercuryGRPrecession_arcsec_per_century : ℝ) := by
    have := (Rat.cast_lt (K := ℝ)).mpr hgr_lo_q
    push_cast at this ⊢
    linarith
  have hgr_hi : (mercuryGRPrecession_arcsec_per_century : ℝ) < 42981 / 1000 := by
    have := (Rat.cast_lt (K := ℝ)).mpr hgr_hi_q
    push_cast at this ⊢
    linarith
  have hval : (mercury_perihelion_residual.value : ℝ) = 429799 / 10000 :=
    mercury_perihelion_residual_value
  have hunc : (mercury_perihelion_residual.uncertainty : ℝ) = 9 / 10000 := by
    simp [mercury_perihelion_residual]
  refine ⟨abs_le.mpr ⟨by linarith, hppn_hi⟩, ?_, ?_⟩
  · change _ ∈ Set.Icc (425 / 10 : ℝ) (435 / 10)
    rw [Set.mem_Icc]
    constructor <;> nlinarith
  · rw [hval, hunc, abs_lt]
    constructor <;> nlinarith

/-- For any equal-mass binary neutron star (`m1 = m2 = m ∈ [1.361, 1.368] M☉`),
    the 5th-power chirp mass `(m * m) ^ 3 / (m + m) = m ^ 5 / 2` lies inside the
    5th-power GW170817 1σ interval `[(1.184)^5, (1.192)^5]` and satisfies the
    AM-GM total-mass floor `2.71 < m + m`, while the NANOGrav 15-yr amplitude
    and its `f^{-2/3}`-scaled half-frequency cube `4 * A ^ 3` lie inside the
    cubed `NANOGravGWBTest` theoretical bound `[(10⁻¹⁵)^3, (5 × 10⁻¹⁵)^3]`. -/
theorem pta_w6_equal_mass_bns_and_gwb_matches_derived :
    (∀ m : ℝ, 1361 / 1000 ≤ m → m ≤ 1368 / 1000 →
      (m * m) ^ 3 / (m + m) = m ^ 5 / 2 ∧
      ((1184 : ℝ) / 1000) ^ 5 ≤ (m * m) ^ 3 / (m + m) ∧
      (m * m) ^ 3 / (m + m) ≤ ((1192 : ℝ) / 1000) ^ 5 ∧
      271 / 100 < m + m) ∧
    (∀ A : ℝ, A ∈ nanograv_15yr_amplitude.interval →
      A ∈ TestablePrediction.theoreticalBound (alpha := NANOGravGWBTest) ∧
      (1 / 1000000000000000 : ℝ) ^ 3 ≤ 4 * A ^ 3 ∧
      4 * A ^ 3 ≤ (5 / 1000000000000000 : ℝ) ^ 3) := by
  refine ⟨?_, ?_⟩
  · intro m hmlo hmhi
    have hm_pos : (0 : ℝ) < m := by linarith
    have heq : (m * m) ^ 3 / (m + m) = m ^ 5 / 2 := by
      have h2m : m + m ≠ 0 := by linarith
      field_simp
      ring
    have hm5_lo : ((1361 : ℝ) / 1000) ^ 5 ≤ m ^ 5 :=
      pow_le_pow_left₀ (by norm_num) hmlo 5
    have hm5_hi : m ^ 5 ≤ ((1368 : ℝ) / 1000) ^ 5 :=
      pow_le_pow_left₀ hm_pos.le hmhi 5
    have hlo : ((1184 : ℝ) / 1000) ^ 5 ≤ (m * m) ^ 3 / (m + m) := by
      rw [heq]; linarith [hm5_lo]
    have hhi : (m * m) ^ 3 / (m + m) ≤ ((1192 : ℝ) / 1000) ^ 5 := by
      rw [heq]; linarith [hm5_hi]
    exact ⟨heq, hlo, hhi, gw170817_total_mass_floor_derived m m hm_pos hm_pos hlo⟩
  · intro A hA
    have hmem : A ∈ TestablePrediction.theoreticalBound (alpha := NANOGravGWBTest) :=
      nanoGravGWBTest_consistent hA
    rw [Measurement.interval, Set.mem_Icc] at hA
    simp only [nanograv_15yr_amplitude] at hA
    have hA_lo : (17 / 10000000000000000 : ℝ) ≤ A := by linarith [hA.1]
    have hA_hi : A ≤ 31 / 10000000000000000 := by linarith [hA.2]
    have hA3_lo : (17 / 10000000000000000 : ℝ) ^ 3 ≤ A ^ 3 :=
      pow_le_pow_left₀ (by norm_num) hA_lo 3
    have hA3_hi : A ^ 3 ≤ (31 / 10000000000000000 : ℝ) ^ 3 :=
      pow_le_pow_left₀ (by linarith) hA_hi 3
    exact ⟨hmem, by linarith [hA3_lo], by linarith [hA3_hi]⟩

/-- Per-orbit 1PN general-relativistic perihelion advance of Mercury in arcseconds
    per orbit (`6 · 648000 · GM_⊙ / (c² a (1 - e²))`, after exact π-cancellation). -/
noncomputable def pta_s987_mercuryGRPerOrbit_arcsec : ℚ :=
  3888000 * sunGravParam_m3_s2 /
    (speedOfLight_m_s ^ 2 * mercurySemiMajorAxis_m * (1 - mercuryEccentricity ^ 2))

/-- Number of Mercury sidereal orbits per Julian century (`36525 / T_days`). -/
noncomputable def pta_s987_mercuryOrbitsPerCentury : ℚ :=
  julianCentury_days / mercuryPeriod_days

/-- Dimensionless symmetric mass ratio `η = m₁ m₂ / (m₁ + m₂)²` of a compact binary. -/
noncomputable def pta_s987_symmetricMassRatio (m1 m2 : ℝ) : ℝ :=
  m1 * m2 / (m1 + m2) ^ 2

/-- Mercury's centennial 1PN precession `mercuryGRPrecession_arcsec_per_century`
    factors exactly as `pta_s987_mercuryGRPerOrbit_arcsec * pta_s987_mercuryOrbitsPerCentury`,
    with per-orbit advance enclosed in `(0.1035, 0.1036)` arcsec/orbit (`≈ 0.10352″/orbit`),
    orbit count enclosed in `(415.2, 415.3)` orbits/century (`≈ 415.2026`), and their
    product landing inside `mercury_perihelion_residual.interval`. -/
theorem pta_s987_mercury_per_orbit_decomposition_matches_derived :
    mercuryGRPrecession_arcsec_per_century =
      pta_s987_mercuryGRPerOrbit_arcsec * pta_s987_mercuryOrbitsPerCentury ∧
    (1035 / 10000 : ℚ) < pta_s987_mercuryGRPerOrbit_arcsec ∧
    pta_s987_mercuryGRPerOrbit_arcsec < 1036 / 10000 ∧
    (4152 / 10 : ℚ) < pta_s987_mercuryOrbitsPerCentury ∧
    pta_s987_mercuryOrbitsPerCentury < 4153 / 10 ∧
    ((pta_s987_mercuryGRPerOrbit_arcsec * pta_s987_mercuryOrbitsPerCentury : ℚ) : ℝ) ∈
      mercury_perihelion_residual.interval := by
  refine ⟨rfl, ?_, ?_, ?_, ?_, mercury_gr_precession_matches_derived.1⟩
  · unfold pta_s987_mercuryGRPerOrbit_arcsec sunGravParam_m3_s2
      mercurySemiMajorAxis_m mercuryEccentricity speedOfLight_m_s
    norm_num
  · unfold pta_s987_mercuryGRPerOrbit_arcsec sunGravParam_m3_s2
      mercurySemiMajorAxis_m mercuryEccentricity speedOfLight_m_s
    norm_num
  · unfold pta_s987_mercuryOrbitsPerCentury julianCentury_days mercuryPeriod_days
    norm_num
  · unfold pta_s987_mercuryOrbitsPerCentury julianCentury_days mercuryPeriod_days
    norm_num

/-- For any positive binary component masses `m1, m2 > 0`, the symmetric mass ratio
    `pta_s987_symmetricMassRatio m1 m2` attains `1 / 4` at equal masses, lies in
    `(0, 1 / 4]`, and relates the 5th-power chirp mass to total mass via the exact
    inspiral identity `(m1 * m2) ^ 3 / (m1 + m2) = η ^ 3 * (m1 + m2) ^ 5`, which
    forces `2.71 < m1 + m2` whenever `(m1 * m2) ^ 3 / (m1 + m2) = Mc ^ 5` with
    `Mc ∈ gw170817_chirp_mass.interval`. -/
theorem pta_s987_symmetric_mass_ratio_chirp_matches_derived :
    (∀ m : ℝ, m ≠ 0 → pta_s987_symmetricMassRatio m m = 1 / 4) ∧
    (∀ m1 m2 : ℝ, 0 < m1 → 0 < m2 →
      0 < pta_s987_symmetricMassRatio m1 m2 ∧
      pta_s987_symmetricMassRatio m1 m2 ≤ 1 / 4 ∧
      (m1 * m2) ^ 3 / (m1 + m2) =
        (pta_s987_symmetricMassRatio m1 m2) ^ 3 * (m1 + m2) ^ 5) ∧
    (∀ m1 m2 Mc : ℝ, 0 < m1 → 0 < m2 →
      Mc ∈ gw170817_chirp_mass.interval →
      (pta_s987_symmetricMassRatio m1 m2) ^ 3 * (m1 + m2) ^ 5 = Mc ^ 5 →
      271 / 100 < m1 + m2) ∧
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) := by
  have hsym_id : ∀ m1 m2 : ℝ, 0 < m1 → 0 < m2 →
      (m1 * m2) ^ 3 / (m1 + m2) =
        (pta_s987_symmetricMassRatio m1 m2) ^ 3 * (m1 + m2) ^ 5 := by
    intro m1 m2 hm1 hm2
    have hsum : m1 + m2 ≠ 0 := by linarith
    unfold pta_s987_symmetricMassRatio
    field_simp
  refine ⟨?_, ?_, ?_, gw170817ChirpMassTest_consistent⟩
  · intro m hm
    unfold pta_s987_symmetricMassRatio
    have h2m : m + m ≠ 0 := by
      intro h0
      apply hm
      linarith
    field_simp
    ring
  · intro m1 m2 hm1 hm2
    have hsq : 0 < (m1 + m2) ^ 2 := by positivity
    refine ⟨by unfold pta_s987_symmetricMassRatio; positivity, ?_, hsym_id m1 m2 hm1 hm2⟩
    unfold pta_s987_symmetricMassRatio
    rw [div_le_iff₀ hsq]
    nlinarith [sq_nonneg (m1 - m2)]
  · intro m1 m2 Mc hm1 hm2 hMc hEq
    have hEq' : (m1 * m2) ^ 3 / (m1 + m2) = Mc ^ 5 := by
      rw [hsym_id m1 m2 hm1 hm2, hEq]
    exact (gw170817_chirp_and_total_mass_matches_derived.1 m1 m2 Mc hm1 hm2 hMc hEq').1

#check mercury_gr_precession_matches_derived
#check gw170817_chirp_and_total_mass_matches_derived
#check pta_w6_ppnFactor
#check pta_s987_mercuryGRPerOrbit_arcsec
#check pta_s987_mercuryOrbitsPerCentury
#check pta_s987_symmetricMassRatio
#check pta_w6_mercury_ppn_factor_matches_derived
#check pta_w6_equal_mass_bns_and_gwb_matches_derived
#check pta_s987_mercury_per_orbit_decomposition_matches_derived
#check pta_s987_symmetric_mass_ratio_chirp_matches_derived

/-- Mercury's orbital semi-latus rectum `p = a (1 - e²)` in meters. -/
noncomputable def pta_s991_mercurySemiLatusRectum_m : ℚ :=
  mercurySemiMajorAxis_m * (1 - mercuryEccentricity ^ 2)

/-- Solar gravitational radius `r_g = G M_⊙ / c²` in meters. -/
noncomputable def pta_s991_solarGravitationalRadius_m : ℚ :=
  sunGravParam_m3_s2 / speedOfLight_m_s ^ 2

/-- Reduced mass `μ = m₁ m₂ / (m₁ + m₂)` of a two-body system. -/
noncomputable def pta_s991_reducedMass (m1 m2 : ℝ) : ℝ :=
  m1 * m2 / (m1 + m2)

/-- **Derived Mercury semi-latus rectum and solar gravitational-radius 1PN ratio lock.**
    Decomposes `pta_s987_mercuryGRPerOrbit_arcsec` into `3888000 · (r_g / p)` where
    `r_g = G M_⊙ / c² ∈ (1476.62, 1476.63)` m and `p = a (1 - e²) ∈ (5.5460 × 10¹⁰, 5.5461 × 10¹⁰)` m,
    and certifies `MercuryPerihelionTest` consistency. -/
theorem pta_s991_mercury_semi_latus_rectum_and_schwarzschild_ratio_matches_derived :
    pta_s987_mercuryGRPerOrbit_arcsec =
      3888000 * (pta_s991_solarGravitationalRadius_m / pta_s991_mercurySemiLatusRectum_m) ∧
    (147662 / 100 : ℚ) < pta_s991_solarGravitationalRadius_m ∧
    pta_s991_solarGravitationalRadius_m < 147663 / 100 ∧
    (55460 * 10 ^ 6 : ℚ) < pta_s991_mercurySemiLatusRectum_m ∧
    pta_s991_mercurySemiLatusRectum_m < 55461 * 10 ^ 6 ∧
    TestablePrediction.isConsistent (alpha := MercuryPerihelionTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, mercuryPerihelionTest_consistent⟩
  · unfold pta_s987_mercuryGRPerOrbit_arcsec pta_s991_solarGravitationalRadius_m
      pta_s991_mercurySemiLatusRectum_m sunGravParam_m3_s2 speedOfLight_m_s
      mercurySemiMajorAxis_m mercuryEccentricity
    norm_num
  · unfold pta_s991_solarGravitationalRadius_m sunGravParam_m3_s2 speedOfLight_m_s
    norm_num
  · unfold pta_s991_solarGravitationalRadius_m sunGravParam_m3_s2 speedOfLight_m_s
    norm_num
  · unfold pta_s991_mercurySemiLatusRectum_m mercurySemiMajorAxis_m mercuryEccentricity
    norm_num
  · unfold pta_s991_mercurySemiLatusRectum_m mercurySemiMajorAxis_m mercuryEccentricity
    norm_num

/-- **Derived reduced-mass chirp factorization `Mc⁵ = μ³ M²` and NANOGrav squared-strain band lock.**
    Proves that for all positive binary component masses `m₁, m₂ > 0`, `μ = η (m₁ + m₂)` and
    `(m₁ m₂)³ / (m₁ + m₂) = μ³ (m₁ + m₂)²`, that an equal-mass binary neutron star with
    `m ∈ [1.361, 1.368] M☉` has reduced mass `μ = m / 2 ∈ [0.6805, 0.684] M☉`, and that across
    `nanograv_15yr_amplitude.interval` the squared GWB strain `A²` lies in
    `[(1.7 × 10⁻¹⁵)², (3.1 × 10⁻¹⁵)²]`, with `GW170817ChirpMassTest` and `NANOGravGWBTest`
    consistent. -/
theorem pta_s991_chirp_mass_reduced_mass_decomposition_and_nanograv_strain_matches_derived :
    (∀ m1 m2 : ℝ, 0 < m1 → 0 < m2 →
      pta_s991_reducedMass m1 m2 = pta_s987_symmetricMassRatio m1 m2 * (m1 + m2) ∧
      (m1 * m2) ^ 3 / (m1 + m2) =
        (pta_s991_reducedMass m1 m2) ^ 3 * (m1 + m2) ^ 2) ∧
    (∀ m : ℝ, 1361 / 1000 ≤ m → m ≤ 1368 / 1000 →
      pta_s991_reducedMass m m = m / 2 ∧
      pta_s991_reducedMass m m ∈ Set.Icc (1361 / 2000 : ℝ) (1368 / 2000)) ∧
    (∀ A ∈ nanograv_15yr_amplitude.interval,
      A ^ 2 ∈ Set.Icc ((17 / 10 ^ 16 : ℝ) ^ 2) ((31 / 10 ^ 16 : ℝ) ^ 2)) ∧
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) ∧
    TestablePrediction.isConsistent (alpha := NANOGravGWBTest) := by
  refine ⟨?_, ?_, ?_, gw170817ChirpMassTest_consistent, nanoGravGWBTest_consistent⟩
  · intro m1 m2 hm1 hm2
    have hsum : m1 + m2 ≠ 0 := by linarith
    unfold pta_s991_reducedMass pta_s987_symmetricMassRatio
    constructor <;> field_simp
  · intro m hmlo hmhi
    have h2m : m + m ≠ 0 := by linarith
    have hred : pta_s991_reducedMass m m = m / 2 := by
      unfold pta_s991_reducedMass
      field_simp [h2m]
      ring
    refine ⟨hred, ?_⟩
    rw [hred, Set.mem_Icc]
    constructor <;> linarith
  · intro A hA
    rw [Measurement.interval, Set.mem_Icc] at hA
    simp only [nanograv_15yr_amplitude] at hA
    have hA_lo : (17 / 10 ^ 16 : ℝ) ≤ A := by linarith [hA.1]
    have hA_hi : A ≤ 31 / 10 ^ 16 := by linarith [hA.2]
    rw [Set.mem_Icc]
    exact ⟨pow_le_pow_left₀ (by norm_num) hA_lo 2,
      pow_le_pow_left₀ (by linarith [hA_lo]) hA_hi 2⟩

/-- Mercury's perihelion distance `r_min = a (1 - e)` in meters. -/
noncomputable def pta_s995_mercuryPerihelion_m : ℚ :=
  mercurySemiMajorAxis_m * (1 - mercuryEccentricity)

/-- Mercury's aphelion distance `r_max = a (1 + e)` in meters. -/
noncomputable def pta_s995_mercuryAphelion_m : ℚ :=
  mercurySemiMajorAxis_m * (1 + mercuryEccentricity)

/-- Dimensionless post-Newtonian mass asymmetry `δ = (m₁ - m₂) / (m₁ + m₂)` of a binary. -/
noncomputable def pta_s995_massAsymmetry (m1 m2 : ℝ) : ℝ :=
  (m1 - m2) / (m1 + m2)

/-- **Derived Mercury apsidal geometry (`r_min`, `r_max`) and semi-latus rectum factorization.**
    Proves that `r_min * r_max = a * p` and `(r_min + r_max) / 2 = a` where
    `r_min = a (1 - e) ∈ [4.6001 × 10¹⁰, 4.6002 × 10¹⁰]` m and
    `r_max = a (1 + e) ∈ [6.9816 × 10¹⁰, 6.9817 × 10¹⁰]` m, and certifies
    `MercuryPerihelionTest` consistency. -/
theorem pta_s995_mercury_apsidal_geometry_and_semi_latus_matches_derived :
    pta_s995_mercuryPerihelion_m * pta_s995_mercuryAphelion_m =
      mercurySemiMajorAxis_m * pta_s991_mercurySemiLatusRectum_m ∧
    (pta_s995_mercuryPerihelion_m + pta_s995_mercuryAphelion_m) / 2 =
      mercurySemiMajorAxis_m ∧
    pta_s995_mercuryPerihelion_m ∈ Set.Icc (46001 * 10 ^ 6 : ℚ) (46002 * 10 ^ 6) ∧
    pta_s995_mercuryAphelion_m ∈ Set.Icc (69816 * 10 ^ 6 : ℚ) (69817 * 10 ^ 6) ∧
    TestablePrediction.isConsistent (alpha := MercuryPerihelionTest) := by
  refine ⟨?_, ?_, ?_, ?_, mercuryPerihelionTest_consistent⟩
  · unfold pta_s995_mercuryPerihelion_m pta_s995_mercuryAphelion_m
      pta_s991_mercurySemiLatusRectum_m
    ring
  · unfold pta_s995_mercuryPerihelion_m pta_s995_mercuryAphelion_m
    ring
  · rw [Set.mem_Icc]
    unfold pta_s995_mercuryPerihelion_m mercurySemiMajorAxis_m mercuryEccentricity
    norm_num
  · rw [Set.mem_Icc]
    unfold pta_s995_mercuryAphelion_m mercurySemiMajorAxis_m mercuryEccentricity
    norm_num

/-- **Derived post-Newtonian mass-asymmetry identity `1 - 4η = δ²` and PTA/BNS relative precision.**
    Proves that for all binary masses with `m₁ + m₂ ≠ 0`, the symmetric mass ratio `η` and
    dimensionless mass difference `δ = (m₁ - m₂) / (m₁ + m₂)` satisfy `1 - 4η = δ²` with `δ = 0`
    at equal masses, brackets the NANOGrav 15-year GWB relative uncertainty `7 / 24 ∈ [0.29, 0.30]`
    and GW170817 chirp-mass relative uncertainty `1 / 297 ∈ [0.0033, 0.0034]`, and confirms
    `GW170817ChirpMassTest` and `NANOGravGWBTest` consistency. -/
theorem pta_s995_pn_mass_asymmetry_identity_and_pta_snr_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      1 - 4 * pta_s987_symmetricMassRatio m1 m2 = (pta_s995_massAsymmetry m1 m2) ^ 2) ∧
    (∀ m : ℝ, pta_s995_massAsymmetry m m = 0) ∧
    nanograv_15yr_amplitude.uncertainty / nanograv_15yr_amplitude.value = 7 / 24 ∧
    (7 / 24 : ℚ) ∈ Set.Icc (29 / 100 : ℚ) (30 / 100) ∧
    gw170817_chirp_mass.uncertainty / gw170817_chirp_mass.value = 1 / 297 ∧
    (1 / 297 : ℚ) ∈ Set.Icc (33 / 10000 : ℚ) (34 / 10000) ∧
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) ∧
    TestablePrediction.isConsistent (alpha := NANOGravGWBTest) := by
  refine ⟨?_, ?_,
          by norm_num [nanograv_15yr_amplitude],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [gw170817_chirp_mass],
          by rw [Set.mem_Icc]; norm_num,
          gw170817ChirpMassTest_consistent,
          nanoGravGWBTest_consistent⟩
  · intro m1 m2 hsum
    unfold pta_s987_symmetricMassRatio pta_s995_massAsymmetry
    field_simp [hsum]
    ring
  · intro m
    unfold pta_s995_massAsymmetry
    ring

/-- **Wave 21 (s999): Mercury linear eccentricity (focal offset) `c_focus = a e` in meters.** -/
def pta_s999_mercuryLinearEccentricity_m : ℚ :=
  mercurySemiMajorAxis_m * mercuryEccentricity

/-- **Wave 21 (s999): Mercury apsidal distance ratio `r_+ / r_-`.** -/
noncomputable def pta_s999_mercuryApsidalRatio : ℚ :=
  pta_s995_mercuryAphelion_m / pta_s995_mercuryPerihelion_m

/-- **Derived Mercury focal offset, semi-minor axis identity, and apsidal ratio `r_+ / r_-`.**
    Proves that half the difference between aphelion and perihelion equals the focal offset
    `a e ∈ [1.190 × 10¹⁰, 1.191 × 10¹⁰]` m, that `a p = a² - (a e)²` (the squared semi-minor
    axis `b²`), and that the apsidal ratio `r_+ / r_- = (1 + e) / (1 - e)` lies in
    `[1.517, 1.518]`, alongside `MercuryPerihelionTest` consistency. -/
theorem pta_s999_mercury_linear_eccentricity_and_apsidal_ratio_matches_derived :
    (pta_s995_mercuryAphelion_m - pta_s995_mercuryPerihelion_m) / 2 =
      pta_s999_mercuryLinearEccentricity_m ∧
    mercurySemiMajorAxis_m * pta_s991_mercurySemiLatusRectum_m =
      mercurySemiMajorAxis_m ^ 2 - pta_s999_mercuryLinearEccentricity_m ^ 2 ∧
    pta_s999_mercuryApsidalRatio =
      (1 + mercuryEccentricity) / (1 - mercuryEccentricity) ∧
    pta_s999_mercuryApsidalRatio ∈ Set.Icc (1517 / 1000 : ℚ) (1518 / 1000) ∧
    pta_s999_mercuryLinearEccentricity_m ∈
      Set.Icc (1190 * 10 ^ 7 : ℚ) (1191 * 10 ^ 7) ∧
    TestablePrediction.isConsistent (alpha := MercuryPerihelionTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, mercuryPerihelionTest_consistent⟩
  · unfold pta_s995_mercuryAphelion_m pta_s995_mercuryPerihelion_m
      pta_s999_mercuryLinearEccentricity_m
    ring
  · unfold pta_s991_mercurySemiLatusRectum_m pta_s999_mercuryLinearEccentricity_m
    ring
  · unfold pta_s999_mercuryApsidalRatio pta_s995_mercuryAphelion_m
      pta_s995_mercuryPerihelion_m mercurySemiMajorAxis_m mercuryEccentricity
    norm_num
  · rw [Set.mem_Icc]
    unfold pta_s999_mercuryApsidalRatio pta_s995_mercuryAphelion_m
      pta_s995_mercuryPerihelion_m mercurySemiMajorAxis_m mercuryEccentricity
    norm_num
  · rw [Set.mem_Icc]
    unfold pta_s999_mercuryLinearEccentricity_m mercurySemiMajorAxis_m mercuryEccentricity
    norm_num

/-- **Derived post-Newtonian component-mass reconstruction from `(M, δ)` and BNS/PTA SNR.**
    Proves that for all binary masses with `m₁ + m₂ ≠ 0`, the individual component masses are
    reconstructed via `(m₁ + m₂)(1 ± δ)/2`, that `4 μ = (m₁ + m₂)(1 - δ²)`, that `δ` is
    antisymmetric under mass exchange, and evaluates the inverse relative uncertainties (SNRs)
    `1.188 / 0.004 = 297` for GW170817 and `2.4 / 0.7 = 24 / 7` for NANOGrav 15-yr. -/
theorem pta_s999_pn_mass_ratio_identities_and_bns_uncertainty_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      (m1 + m2) * (1 + pta_s995_massAsymmetry m1 m2) / 2 = m1 ∧
      (m1 + m2) * (1 - pta_s995_massAsymmetry m1 m2) / 2 = m2) ∧
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      4 * pta_s991_reducedMass m1 m2 =
        (m1 + m2) * (1 - (pta_s995_massAsymmetry m1 m2) ^ 2)) ∧
    (∀ m1 m2 : ℝ, pta_s995_massAsymmetry m2 m1 = -pta_s995_massAsymmetry m1 m2) ∧
    gw170817_chirp_mass.value / gw170817_chirp_mass.uncertainty = 297 ∧
    nanograv_15yr_amplitude.value / nanograv_15yr_amplitude.uncertainty = 24 / 7 ∧
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) ∧
    TestablePrediction.isConsistent (alpha := NANOGravGWBTest) := by
  refine ⟨?_, ?_, ?_,
          by norm_num [gw170817_chirp_mass],
          by norm_num [nanograv_15yr_amplitude],
          gw170817ChirpMassTest_consistent,
          nanoGravGWBTest_consistent⟩
  · intro m1 m2 hsum
    unfold pta_s995_massAsymmetry
    constructor <;> (field_simp [hsum]; ring)
  · intro m1 m2 hsum
    unfold pta_s991_reducedMass pta_s995_massAsymmetry
    field_simp [hsum]
    ring
  · intro m1 m2
    unfold pta_s995_massAsymmetry
    ring

/-- **Wave 25 (s1003): Harmonic mean of Mercury's perihelion and aphelion distances `2 r_- r_+ / (r_- + r_+)`.** -/
noncomputable def pta_s1003_mercuryHarmonicMeanRadius_m : ℚ :=
  2 * pta_s995_mercuryPerihelion_m * pta_s995_mercuryAphelion_m /
    (pta_s995_mercuryPerihelion_m + pta_s995_mercuryAphelion_m)

/-- **Wave 25 (s1003): Sum of squared binary component masses `m₁² + m₂²`.** -/
def pta_s1003_componentMassSumSq (m1 m2 : ℝ) : ℝ :=
  m1 ^ 2 + m2 ^ 2

/-- **Derived Mercury harmonic-mean apsidal identity, apsidal-ratio decomposition, and perihelion SNR.**
    Proves that the harmonic mean of perihelion `a(1 - e)` and aphelion `a(1 + e)` equals the
    semi-latus rectum `p = a(1 - e²)` for all `a ≠ 0`, establishes the exact apsidal-ratio
    inversion `(r_+/r_- - 1)/(r_+/r_- + 1) = e`, bounds Mercury's apsidal excess
    `r_+/r_- - 1 ∈ [0.517, 0.518]`, and evaluates the Park et al. (2017)
    perihelion signal-to-noise ratio `42.9799 / 0.0009 = 429799 / 9 ∈ [47755, 47756]`. -/
theorem pta_s1003_mercury_harmonic_mean_and_apsidal_inversion_matches_derived :
    (∀ a e : ℝ, a ≠ 0 →
      2 * (a * (1 - e)) * (a * (1 + e)) / (a * (1 - e) + a * (1 + e)) =
        a * (1 - e ^ 2)) ∧
    pta_s1003_mercuryHarmonicMeanRadius_m = pta_s991_mercurySemiLatusRectum_m ∧
    (pta_s999_mercuryApsidalRatio - 1) / (pta_s999_mercuryApsidalRatio + 1) =
      mercuryEccentricity ∧
    (pta_s999_mercuryApsidalRatio - 1 =
       2 * mercuryEccentricity / (1 - mercuryEccentricity) ∧
     pta_s999_mercuryApsidalRatio - 1 ∈ Set.Icc (517 / 1000 : ℚ) (518 / 1000)) ∧
    (mercury_perihelion_residual.value / mercury_perihelion_residual.uncertainty = 429799 / 9 ∧
     (429799 / 9 : ℚ) ∈ Set.Icc (47755 : ℚ) 47756) ∧
    TestablePrediction.isConsistent (alpha := MercuryPerihelionTest) := by
  refine ⟨?_,
          by unfold pta_s1003_mercuryHarmonicMeanRadius_m pta_s995_mercuryPerihelion_m
               pta_s995_mercuryAphelion_m pta_s991_mercurySemiLatusRectum_m
               mercurySemiMajorAxis_m mercuryEccentricity; norm_num,
          by unfold pta_s999_mercuryApsidalRatio pta_s995_mercuryAphelion_m
               pta_s995_mercuryPerihelion_m mercurySemiMajorAxis_m mercuryEccentricity; norm_num,
          ⟨by unfold pta_s999_mercuryApsidalRatio pta_s995_mercuryAphelion_m
                pta_s995_mercuryPerihelion_m mercurySemiMajorAxis_m mercuryEccentricity; norm_num,
           by rw [Set.mem_Icc]; unfold pta_s999_mercuryApsidalRatio pta_s995_mercuryAphelion_m
                pta_s995_mercuryPerihelion_m mercurySemiMajorAxis_m mercuryEccentricity; norm_num⟩,
          ⟨by norm_num [mercury_perihelion_residual],
           by rw [Set.mem_Icc]; norm_num⟩,
          mercuryPerihelionTest_consistent⟩
  intro a e ha
  have hden : a * (1 - e) + a * (1 + e) = 2 * a := by ring
  rw [hden]
  field_simp [ha]
  try ring

/-- **Derived binary component-mass squared-sum decomposition and NANOGrav 1σ dynamic range.**
    Proves that `(m₁² + m₂²) / (m₁ + m₂)² = 1 - 2η = (1 + δ²) / 2` for all `m₁ + m₂ ≠ 0`,
    evaluates the equal-mass component squared sum `2m² ∈ [2.803712, 2.841728] M_☉²` across the
    GW170817 chirp-mass interval `[1.184, 1.192]`, and bounds the NANOGrav 15-yr 1σ upper-to-lower
    strain ratio `(2.4 + 0.7) / (2.4 - 0.7) = 31 / 17 ∈ [1.82, 1.83]`. -/
theorem pta_s1003_component_mass_sum_sq_and_nanograv_dynamic_range_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      pta_s1003_componentMassSumSq m1 m2 / (m1 + m2) ^ 2 =
        1 - 2 * pta_s987_symmetricMassRatio m1 m2 ∧
      pta_s1003_componentMassSumSq m1 m2 / (m1 + m2) ^ 2 =
        (1 + (pta_s995_massAsymmetry m1 m2) ^ 2) / 2) ∧
    (∀ m ∈ gw170817_chirp_mass.interval,
      pta_s1003_componentMassSumSq m m ∈
        Set.Icc (2803712 / 1000000 : ℝ) (2841728 / 1000000)) ∧
    ((nanograv_15yr_amplitude.value + nanograv_15yr_amplitude.uncertainty) /
       (nanograv_15yr_amplitude.value - nanograv_15yr_amplitude.uncertainty) = 31 / 17 ∧
     (31 / 17 : ℝ) ∈ Set.Icc (182 / 100 : ℝ) (183 / 100)) ∧
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) ∧
    TestablePrediction.isConsistent (alpha := NANOGravGWBTest) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [nanograv_15yr_amplitude],
           by rw [Set.mem_Icc]; norm_num⟩,
          gw170817ChirpMassTest_consistent,
          nanoGravGWBTest_consistent⟩
  · intro m1 m2 hsum
    unfold pta_s1003_componentMassSumSq pta_s987_symmetricMassRatio pta_s995_massAsymmetry
    constructor <;> (field_simp [hsum]; try ring)
  · intro m hm
    rw [Measurement.interval, Set.mem_Icc] at hm
    simp only [gw170817_chirp_mass] at hm
    norm_num at hm
    rw [Set.mem_Icc]
    unfold pta_s1003_componentMassSumSq
    constructor <;> nlinarith [hm.1, hm.2]

/-- **Wave 29 (s1007): Mercury squared orbital semi-minor axis `b² = a²(1 - e²)` in `m²`.** -/
def pta_s1007_mercurySemiMinorAxisSq_m2 : ℚ :=
  mercurySemiMajorAxis_m ^ 2 * (1 - mercuryEccentricity ^ 2)

/-- **Wave 29 (s1007): Sum of cubed binary component masses `m₁³ + m₂³`.** -/
def pta_s1007_componentMassCubeSum (m1 m2 : ℝ) : ℝ :=
  m1 ^ 3 + m2 ^ 3

/-- **Derived Mercury squared semi-minor axis `b² = r_- r_+ = a p` and reciprocal apsidal sum.**
    Proves that `pta_s1007_mercurySemiMinorAxisSq_m2` equals both the apsidal product
    `r_- r_+` and `a p`, proves the general reciprocal apsidal identity
    `1 / (a(1 - e)) + 1 / (a(1 + e)) = 2 / (a(1 - e²))`, brackets
    `b² ∈ [3.211 × 10²¹, 3.212 × 10²¹] m²`, and bounds the Park et al. (2017) 1σ perihelion
    dynamic range `214904 / 214895 ∈ [1, 10001 / 10000]`. -/
theorem pta_s1007_mercury_semi_minor_axis_sq_and_reciprocal_apsides_matches_derived :
    (∀ a e : ℝ, a ≠ 0 → 1 - e ≠ 0 → 1 + e ≠ 0 →
      1 / (a * (1 - e)) + 1 / (a * (1 + e)) = 2 / (a * (1 - e ^ 2))) ∧
    pta_s1007_mercurySemiMinorAxisSq_m2 =
      pta_s995_mercuryPerihelion_m * pta_s995_mercuryAphelion_m ∧
    pta_s1007_mercurySemiMinorAxisSq_m2 =
      mercurySemiMajorAxis_m * pta_s991_mercurySemiLatusRectum_m ∧
    1 / pta_s995_mercuryPerihelion_m + 1 / pta_s995_mercuryAphelion_m =
      2 / pta_s991_mercurySemiLatusRectum_m ∧
    pta_s1007_mercurySemiMinorAxisSq_m2 ∈
      Set.Icc (3211 * 10 ^ 18 : ℚ) (3212 * 10 ^ 18) ∧
    ((mercury_perihelion_residual.value + mercury_perihelion_residual.uncertainty) /
       (mercury_perihelion_residual.value - mercury_perihelion_residual.uncertainty) =
       214904 / 214895 ∧
     (214904 / 214895 : ℚ) ∈ Set.Icc (1 : ℚ) (10001 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := MercuryPerihelionTest) := by
  refine ⟨?_,
          by unfold pta_s1007_mercurySemiMinorAxisSq_m2 pta_s995_mercuryPerihelion_m
               pta_s995_mercuryAphelion_m; ring,
          by unfold pta_s1007_mercurySemiMinorAxisSq_m2 pta_s991_mercurySemiLatusRectum_m; ring,
          by unfold pta_s995_mercuryPerihelion_m pta_s995_mercuryAphelion_m
               pta_s991_mercurySemiLatusRectum_m mercurySemiMajorAxis_m mercuryEccentricity; norm_num,
          by rw [Set.mem_Icc]; unfold pta_s1007_mercurySemiMinorAxisSq_m2
               mercurySemiMajorAxis_m mercuryEccentricity; norm_num,
          ⟨by norm_num [mercury_perihelion_residual],
           by rw [Set.mem_Icc]; norm_num⟩,
          mercuryPerihelionTest_consistent⟩
  intro a e ha h1me h1pe
  have h1e2 : 1 - e ^ 2 = (1 - e) * (1 + e) := by ring
  rw [h1e2]
  have ha1 : a * (1 - e) ≠ 0 := mul_ne_zero ha h1me
  have ha2 : a * (1 + e) ≠ 0 := mul_ne_zero ha h1pe
  have ha12 : a * ((1 - e) * (1 + e)) ≠ 0 := mul_ne_zero ha (mul_ne_zero h1me h1pe)
  field_simp [ha, h1me, h1pe, ha1, ha2, ha12]
  ring

/-- **Derived cubic binary component-mass identity `(m₁³ + m₂³) / M³ = 1 - 3η = (1 + 3δ²) / 4` and BNS/PTA bounds.**
    Proves that `(m₁³ + m₂³) / (m₁ + m₂)³ = 1 - 3η = (1 + 3δ²) / 4` for all `m₁ + m₂ ≠ 0`,
    evaluates the GW170817 1σ chirp-mass dynamic range `(1.188 + 0.004) / (1.188 - 0.004) = 149 / 148 ∈ [1.006, 1.007]`,
    and bounds the NANOGrav 15-yr GWB squared SNR `(24 / 7)² = 576 / 49 ∈ [11.75, 11.76]`. -/
theorem pta_s1007_component_mass_cube_sum_and_bns_dynamic_range_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      pta_s1007_componentMassCubeSum m1 m2 / (m1 + m2) ^ 3 =
        1 - 3 * pta_s987_symmetricMassRatio m1 m2 ∧
      pta_s1007_componentMassCubeSum m1 m2 / (m1 + m2) ^ 3 =
        (1 + 3 * (pta_s995_massAsymmetry m1 m2) ^ 2) / 4) ∧
    ((gw170817_chirp_mass.value + gw170817_chirp_mass.uncertainty) /
       (gw170817_chirp_mass.value - gw170817_chirp_mass.uncertainty) = 149 / 148 ∧
     (149 / 148 : ℚ) ∈ Set.Icc (1006 / 1000 : ℚ) (1007 / 1000)) ∧
    ((nanograv_15yr_amplitude.value / nanograv_15yr_amplitude.uncertainty) ^ 2 = 576 / 49 ∧
     (576 / 49 : ℚ) ∈ Set.Icc (1175 / 100 : ℚ) (1176 / 100)) ∧
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) ∧
    TestablePrediction.isConsistent (alpha := NANOGravGWBTest) := by
  refine ⟨?_,
          ⟨by norm_num [gw170817_chirp_mass],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [nanograv_15yr_amplitude],
           by rw [Set.mem_Icc]; norm_num⟩,
          gw170817ChirpMassTest_consistent,
          nanoGravGWBTest_consistent⟩
  intro m1 m2 hsum
  unfold pta_s1007_componentMassCubeSum pta_s987_symmetricMassRatio pta_s995_massAsymmetry
  constructor <;> (field_simp [hsum]; ring)

/-- **Derived Mercury apsidal squared-difference identity and reciprocal apsidal-ratio excess.**
    Proves that `(a(1 + e))² - (a(1 - e))² = 4 a² e`, equates `r_+² - r_-²` to
    `4 a · pta_s999_mercuryLinearEccentricity_m`, and shows that
    `(r_+ / r_-) - (r_- / r_+) = 4 e / (1 - e²) ∈ [0.858, 0.859]`
    alongside `MercuryPerihelionTest` consistency. -/
theorem pta_s1011_apsidal_diff_matches_derived :
    (∀ a e : ℝ, (a * (1 + e)) ^ 2 - (a * (1 - e)) ^ 2 = 4 * a ^ 2 * e) ∧
    pta_s995_mercuryAphelion_m ^ 2 - pta_s995_mercuryPerihelion_m ^ 2 =
      4 * mercurySemiMajorAxis_m * pta_s999_mercuryLinearEccentricity_m ∧
    pta_s999_mercuryApsidalRatio - 1 / pta_s999_mercuryApsidalRatio =
      4 * mercuryEccentricity / (1 - mercuryEccentricity ^ 2) ∧
    pta_s999_mercuryApsidalRatio - 1 / pta_s999_mercuryApsidalRatio ∈
      Set.Icc (858 / 1000 : ℚ) (859 / 1000) ∧
    TestablePrediction.isConsistent (alpha := MercuryPerihelionTest) := by
  refine ⟨fun a e => by ring,
          by unfold pta_s995_mercuryAphelion_m pta_s995_mercuryPerihelion_m
               pta_s999_mercuryLinearEccentricity_m; ring,
          by unfold pta_s999_mercuryApsidalRatio pta_s995_mercuryAphelion_m
               pta_s995_mercuryPerihelion_m mercurySemiMajorAxis_m mercuryEccentricity; norm_num,
          by rw [Set.mem_Icc]; unfold pta_s999_mercuryApsidalRatio pta_s995_mercuryAphelion_m
               pta_s995_mercuryPerihelion_m mercurySemiMajorAxis_m mercuryEccentricity; norm_num,
          mercuryPerihelionTest_consistent⟩

/-- **Derived quartic binary component-mass identity `(m₁⁴ + m₂⁴) / M⁴ = 1 - 4η + 2η² = (1 + 6δ² + δ⁴) / 8` and BNS/PTA SNR bounds.**
    Proves that `(m₁⁴ + m₂⁴) / (m₁ + m₂)⁴ = 1 - 4η + 2η² = (1 + 6δ² + δ⁴) / 8` and
    `(m₁² + m₂²)² - 2(m₁ m₂)² = m₁⁴ + m₂⁴` for `m₁ + m₂ ≠ 0`, evaluates the GW170817
    squared chirp-mass SNR `(1.188 / 0.004)² = 88209`, and brackets the NANOGrav 15-yr
    squared fractional uncertainty `(7 / 24)² = 49 / 576 ∈ [0.085, 0.086]`. -/
theorem pta_s1011_mass_quartic_matches_derived :
    (∀ m1 m2 : ℝ, m1 + m2 ≠ 0 →
      (m1 ^ 4 + m2 ^ 4) / (m1 + m2) ^ 4 =
        1 - 4 * pta_s987_symmetricMassRatio m1 m2 +
          2 * (pta_s987_symmetricMassRatio m1 m2) ^ 2 ∧
      (m1 ^ 4 + m2 ^ 4) / (m1 + m2) ^ 4 =
        (1 + 6 * (pta_s995_massAsymmetry m1 m2) ^ 2 +
          (pta_s995_massAsymmetry m1 m2) ^ 4) / 8 ∧
      (pta_s1003_componentMassSumSq m1 m2) ^ 2 - 2 * (m1 * m2) ^ 2 =
        m1 ^ 4 + m2 ^ 4) ∧
    (gw170817_chirp_mass.value / gw170817_chirp_mass.uncertainty) ^ 2 = 88209 ∧
    ((nanograv_15yr_amplitude.uncertainty / nanograv_15yr_amplitude.value) ^ 2 = 49 / 576 ∧
     (49 / 576 : ℚ) ∈ Set.Icc (85 / 1000 : ℚ) (86 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := GW170817ChirpMassTest) ∧
    TestablePrediction.isConsistent (alpha := NANOGravGWBTest) := by
  refine ⟨?_,
          by norm_num [gw170817_chirp_mass],
          ⟨by norm_num [nanograv_15yr_amplitude],
           by rw [Set.mem_Icc]; norm_num⟩,
          gw170817ChirpMassTest_consistent,
          nanoGravGWBTest_consistent⟩
  intro m1 m2 hsum
  unfold pta_s987_symmetricMassRatio pta_s995_massAsymmetry pta_s1003_componentMassSumSq
  refine ⟨by field_simp [hsum]; ring,
          by field_simp [hsum]; ring,
          by ring⟩

#check pta_s991_mercurySemiLatusRectum_m
#check pta_s991_solarGravitationalRadius_m
#check pta_s991_reducedMass
#check pta_s991_mercury_semi_latus_rectum_and_schwarzschild_ratio_matches_derived
#check pta_s991_chirp_mass_reduced_mass_decomposition_and_nanograv_strain_matches_derived
#check pta_s995_mercuryPerihelion_m
#check pta_s995_mercuryAphelion_m
#check pta_s995_massAsymmetry
#check pta_s995_mercury_apsidal_geometry_and_semi_latus_matches_derived
#check pta_s995_pn_mass_asymmetry_identity_and_pta_snr_matches_derived
#check pta_s999_mercuryLinearEccentricity_m
#check pta_s999_mercuryApsidalRatio
#check pta_s999_mercury_linear_eccentricity_and_apsidal_ratio_matches_derived
#check pta_s999_pn_mass_ratio_identities_and_bns_uncertainty_matches_derived
#check pta_s1003_mercuryHarmonicMeanRadius_m
#check pta_s1003_componentMassSumSq
#check pta_s1003_mercury_harmonic_mean_and_apsidal_inversion_matches_derived
#check pta_s1003_component_mass_sum_sq_and_nanograv_dynamic_range_matches_derived
#check pta_s1007_mercurySemiMinorAxisSq_m2
#check pta_s1007_componentMassCubeSum
#check pta_s1007_mercury_semi_minor_axis_sq_and_reciprocal_apsides_matches_derived
#check pta_s1007_component_mass_cube_sum_and_bns_dynamic_range_matches_derived
#check pta_s1011_apsidal_diff_matches_derived
#check pta_s1011_mass_quartic_matches_derived

assert_pure_kernel mercury_gr_precession_matches_derived
assert_pure_kernel gw170817_chirp_and_total_mass_matches_derived
assert_pure_kernel pta_w6_mercury_ppn_factor_matches_derived
assert_pure_kernel pta_w6_equal_mass_bns_and_gwb_matches_derived
assert_pure_kernel pta_s987_mercury_per_orbit_decomposition_matches_derived
assert_pure_kernel pta_s987_symmetric_mass_ratio_chirp_matches_derived
assert_pure_kernel pta_s991_mercury_semi_latus_rectum_and_schwarzschild_ratio_matches_derived
assert_pure_kernel pta_s991_chirp_mass_reduced_mass_decomposition_and_nanograv_strain_matches_derived
assert_pure_kernel pta_s995_mercury_apsidal_geometry_and_semi_latus_matches_derived
assert_pure_kernel pta_s995_pn_mass_asymmetry_identity_and_pta_snr_matches_derived
assert_pure_kernel pta_s999_mercury_linear_eccentricity_and_apsidal_ratio_matches_derived
assert_pure_kernel pta_s999_pn_mass_ratio_identities_and_bns_uncertainty_matches_derived
assert_pure_kernel pta_s1003_mercury_harmonic_mean_and_apsidal_inversion_matches_derived
assert_pure_kernel pta_s1003_component_mass_sum_sq_and_nanograv_dynamic_range_matches_derived
assert_pure_kernel pta_s1007_mercury_semi_minor_axis_sq_and_reciprocal_apsides_matches_derived
assert_pure_kernel pta_s1007_component_mass_cube_sum_and_bns_dynamic_range_matches_derived
assert_pure_kernel pta_s1011_apsidal_diff_matches_derived
assert_pure_kernel pta_s1011_mass_quartic_matches_derived

end PhysProof
