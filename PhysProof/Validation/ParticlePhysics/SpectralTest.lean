/- @dashboard
id: spectral_test
label: Spectral Test
domain: particle_physics
phase: 10
difficulty: easy
blocks: ym_mass_gap
blockedBy: measurement, consistency, falsifiability
desc: Hydrogen spectral line validation -- Rydberg formula predictions vs CODATA measurements
relevance: The hydrogen atom is the simplest quantum system and the Rydberg formula E_n = -R_inf/n^2 is the oldest successful quantum prediction (Bohr 1913). The 1S-2S transition frequency, measured to 15 significant figures (Matveev et al. 2013; s797 correction — the encoded value is Matveev's, previously mis-cited to Parthey 2011), is among the most precisely measured physical constants. This file encodes the Rydberg frequency and the 1S-2S measurement as formal Measurement definitions, proves the structural prediction E_2/E_1 = 1/4 as pure rational arithmetic, proves that the 1S-2S transition formula gives exactly 3/4 of the Rydberg frequency, and demonstrates consistency between the Rydberg prediction and the experimental measurement. The finite-mass correction (R_H vs R_inf) dominates the ~1.3 THz residual (a ~23 GHz remainder is relativistic/Lamb).
diffRationale: Easy. All proofs are either norm_num, ring, or mechanical interval containment. Zero sorrys expected.
ref: Matveev et al. (2013), CODATA 2018
url: https://en.wikipedia.org/wiki/Rydberg_formula
links:
  - Matveev et al. 2013: Precision Measurement of the Hydrogen 1S-2S Frequency via a 920-km Fiber Link | https://doi.org/10.1103/PhysRevLett.110.230801 | paper
  - Parthey et al. 2011 (earlier MPQ record 2466061413187035(10) Hz — superseded, NOT the encoded datum; cited for it until s797): Improved Measurement of the Hydrogen 1S-2S Transition Frequency | https://doi.org/10.1103/PhysRevLett.107.203001 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: rydbergFrequency
  display_name: "Rydberg frequency R_inf * c (CODATA 2018)"
  lean_def: rydbergFrequency
  value: 3289841960250800
  uncertainty: 6400
  unit: "Hz"
  theory_bound: "[3289841957000000, 3289841963000000]"
  theory_bound_name: "CODATA Rydberg constant"
  pass: true
  reference: "CODATA 2018, Tiesinga et al., Rev. Mod. Phys. 93, 025010 (2021)"
  doi: "10.1103/RevModPhys.93.025010"
  year: 2018
  lab: "CODATA"
- name: hydrogen_1s_2s
  display_name: "Hydrogen 1S-2S transition (Matveev 2013)"
  lean_def: hydrogen_1s_2s
  value: 2466061413187018
  uncertainty: 11
  unit: "Hz"
  theory_bound: "[2465000000000000, 2468000000000000]"
  theory_bound_name: "Rydberg prediction interval"
  pass: true
  reference: "Matveev et al., Phys. Rev. Lett. 110, 230801 (2013)"
  doi: "10.1103/PhysRevLett.110.230801"
  year: 2013
  lab: "MPQ Garching"
-/

/- PLAIN
Imagine a recipe that predicts the exact musical pitch a hydrogen atom hums when its electron jumps between two rungs of an energy ladder, using a single tuning number. This file checks that century-old recipe (the **Rydberg formula**) against the sharpest pitch measurement ever made -- accurate to fifteen digits -- and proves the simple recipe lands within a thousandth of the real note, the tiny remaining gap explained almost entirely by the fact that the proton isn't infinitely heavy, with a ~23 GHz relativistic/QED remainder. It also writes down, as exact fractions, what counts as the recipe being broken, so any rival theory predicting the wrong pitch is automatically ruled out.
confidence: 76
breaks: The 'pitch/hum' image conveys spectral frequency, but the file's results are exact rational-arithmetic and interval-containment proofs, not an empirical fit, and the within-a-thousandth claim is a formal inequality rather than a measured agreement.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="14" x2="40" y2="14" stroke="var(--text2)"/>
  <line x1="8" y1="26" x2="40" y2="26" stroke="var(--text2)"/>
  <line x1="8" y1="62" x2="40" y2="62" stroke="var(--text2)"/>
  <line x1="18" y1="60" x2="18" y2="29" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="14,33 18,28 22,33" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="18" cy="62" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="18" cy="26" r="2.4" stroke="var(--green)"/>
  <polyline points="42,26 47,20 52,32 57,20 62,32 67,20 72,26" stroke="var(--green)" stroke-width="2"/>
  <line x1="74" y1="23" x2="78" y2="23" stroke="var(--amber)"/>
  <line x1="74" y1="29" x2="78" y2="29" stroke="var(--amber)"/>
</svg>
-/
# Experimental Hydrogen Spectral Line Validation

This file connects real published spectral data to PhysProof's Rydberg formula
predictions. The hydrogen 1S-2S transition is the most precisely measured atomic
transition in physics (15 significant figures). We encode both the Rydberg
constant (as a frequency) and the 1S-2S measurement, then prove:

1. **Structural prediction:** E_2/E_1 = 1/4 (pure rational arithmetic from E_n = -R_inf/n^2)
2. **Transition formula:** f_{1S->2S} = R_inf_freq * 3/4 (algebraic consequence of Rydberg)
3. **Measurement consistency:** The Rydberg prediction interval contains the measured value
4. **Falsification chain:** Any theory predicting a ratio other than 1/4 is falsifiable

## Main definitions

- `rydbergFrequency`         : R_inf * c = 3289841960250800 +- 6400 Hz (CODATA 2018)
- `hydrogen_1s_2s`           : nu = 2466061413187018 +- 11 Hz (Matveev 2013; s797 correction)
- `rydbergTransition`        : transition frequency formula R * (1/n1^2 - 1/n2^2)
- `energy_ratio`             : generic energy level ratio (n1/n2)^2

## Main results

- `energy_ratio_1s_2s`       : E_2/E_1 = 1/4 (norm_num)
- `transition_1s_2s_fraction` : f_{1S->2S} = R_inf_freq * 3/4 (ring)
- `hydrogen_1s_2s_consistent_with_rydberg` : measurement is consistent with prediction
- `wrong_ratio_falsified`    : theories predicting wrong energy ratios are falsified

## Physics context

The Rydberg formula E_n = -R_inf/n^2 predicts hydrogen energy levels using a single
constant R_inf (the Rydberg constant). The 1S-2S transition frequency is:

  f_{1S->2S} = R_inf * c * (1/1^2 - 1/2^2) = R_inf * c * 3/4

The simple formula gives R_inf * c * 3/4 = 2467381470188100 Hz, while the measured
value is 2466061413187018 Hz. The ~1.32 THz difference is dominated by the finite
nuclear mass correction (reduced mass, -1.343 THz; R_H = R_inf/(1 + m_e/m_p)
~ R_inf*(1 - m_e/m_p)); the residual +23.0 GHz is relativistic (Dirac fine
structure, +30.1 GHz) plus Lamb shifts (-7.1 GHz, see LambShiftTest.lean) --
QED in origin, not nuclear-mass.
This is NOT a failure of quantum mechanics -- it is a correction that was understood
from the beginning and is precisely calculable.

## Connection to Yang-Mills

Spectral validation establishes the experimental validation pattern for PhysProof:
encode data as Measurement, derive predictions from formal theory, prove consistency.
The same architecture applies to lattice QCD measurements of the glueball mass spectrum,
which will ultimately validate the Yang-Mills mass gap.
-/

/- NARRATIVE
This file validates the Rydberg formula E_n = -R_inf/n^2 against the most precisely
measured atomic transition in physics: the hydrogen 1S-2S frequency at 2466061413187018
+- 11 Hz (Matveev et al. 2013, 15 significant figures; s797 correction). The structural prediction
E_2/E_1 = 1/4 is proved as pure rational arithmetic, and the transition formula
f_{1S->2S} = R_inf*c*3/4 is derived algebraically. The simple Rydberg prediction
overshoots the measurement by ~1.32 THz; this well-understood residual is dominated
by the finite nuclear mass correction (reduced mass, -1.343 THz), with a +23 GHz
Dirac + Lamb-shift remainder -- corrections, not a failure of quantum mechanics. The file proves the measured-to-predicted ratio lies in (0.999, 1), confirming
the Rydberg formula is accurate to better than 0.1% even without corrections. This
establishes the pattern for all experimental validation in PhysProof: encode data as
Measurement, derive predictions from formal theory, prove consistency, and provide
falsification chains.
-/

/- REFERENCES
PAPER: Matveev et al., "Precision Measurement of the Hydrogen 1S-2S Frequency via a 920-km Fiber Link", PRL 110, 230801 (2013)
  url: https://doi.org/10.1103/PhysRevLett.110.230801
  doi: 10.1103/PhysRevLett.110.230801
  "Hydrogen 1S-2S: 2466061413187018 +- 11 Hz, fractional uncertainty 4.5 x 10^{-15} — the encoded datum (CODATA-2022 input A7; attribution corrected s797, this references block repaired s921)"

PAPER: Parthey et al., "Improved Measurement of the Hydrogen 1S-2S Transition Frequency", PRL 107, 203001 (2011)
  url: https://doi.org/10.1103/PhysRevLett.107.203001
  doi: 10.1103/PhysRevLett.107.203001
  cited_by: 580
  "Earlier MPQ record 2466061413187035 +- 10 Hz — superseded; this entry carried Matveev's number until s921 (the two agree at 1.1 sigma)"

PAPER: Tiesinga et al., "CODATA recommended values of the fundamental physical constants: 2018", Rev. Mod. Phys. 93, 025010 (2021)
  url: https://doi.org/10.1103/RevModPhys.93.025010
  doi: 10.1103/RevModPhys.93.025010
  cited_by: 2100
  "Rydberg constant R_inf = 10973731.568157(12) m^{-1}"

PAPER: Bohr, "On the Constitution of Atoms and Molecules", Phil. Mag. 26, 1 (1913)
  url: https://doi.org/10.1080/14786441308634955
  doi: 10.1080/14786441308634955
  cited_by: 3500
  "Original Bohr model: E_n = -R_inf/n^2, the first successful quantum prediction"
-/

import PhysProof.Validation.Falsifiability
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Physics.CondensedMatter.JosephsonRelation

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Measurement definitions -/

/-- Rydberg frequency: R_inf * c = 3289841960250800 +- 6400 Hz.

    The verbatim CODATA-2018 concise-form value for the Rydberg frequency
    `c*R_inf = 3.2898419602508(64) x 10^15 Hz` (Tiesinga et al. 2021,
    Table). The uncertainty 6400 Hz is the concise form's `(64)`; it agrees
    with direct propagation from the CODATA-2018 Rydberg constant
    `R_inf = 10973731.568160(21) m^-1`: `c * 0.000021 = 6296 Hz ~ 6400 Hz`.

    **Docstring corrected session 708 (prose-vs-source audit, 5th catch in
    the hb-420 series).** The previous revision claimed
    `10973731.568157 * 299792458 = 3289841960250800 "to integer Hz"` — false
    with its own inputs (the true product is `3289841960249981.56 Hz`,
    `818.44 Hz` BELOW this literal, because `...157` is the CODATA-**2022**
    R_inf while this literal is the CODATA-**2018** table value; the gap is
    the 2018->2022 R_inf shift). It also stated the uncertainty as 2400 Hz
    via a dimensionally garbled propagation formula (which evaluates to
    ~98 kHz); no CODATA epoch gives 2400 Hz. The exact cross-epoch gap is
    now kernel-checked in `rydberg_mInverse_c_exact_gap` /
    `rydberg_mInverse_c_within_sigma` below.

    This is the Rydberg constant expressed as a frequency, the natural form for
    comparing against spectroscopic measurements. -/
def rydbergFrequency : Measurement where
  experimentName := "Rydberg frequency R_inf * c (CODATA 2018)"
  source := "CODATA 2018, Tiesinga et al., Rev. Mod. Phys. 93, 025010 (2021)"
  doi := "10.1103/RevModPhys.93.025010"
  year := 2018
  value := 3289841960250800   -- Hz (CODATA 2018 concise form 3.2898419602508e15)
  uncertainty := 6400          -- Hz (concise-form (64); was 2400, a source error — fixed s708)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency  -- Hz is a rate (time⁻¹); retagged from dimensionless per the Aware-Sun V4 rate-tag standard (SolarComputeTest)

/-- Hydrogen 1S-2S two-photon transition frequency.

    nu_{1S-2S} = 2466061413187018 +- 11 Hz (Matveev et al., 2013;
    the record cited Parthey et al. 2011 until s797 — that measurement was
    2466061413187035 +- 10 Hz).

    This is the most precisely measured atomic transition frequency in physics,
    determined by two-photon spectroscopy of atomic hydrogen at the Max-Planck
    Institute for Quantum Optics. The measurement achieves a fractional uncertainty
    of 4.5 * 10^-15, making it one of the most precise measurements in all of science.

    The 15-digit value is encoded exactly as a rational number Q in Lean -- no
    floating-point approximation is needed because Q supports arbitrary precision. -/
def hydrogen_1s_2s : Measurement where
  experimentName := "Hydrogen 1S-2S transition (Matveev 2013)"
  source := "Matveev et al., Phys. Rev. Lett. 110, 230801 (2013)"
  doi := "10.1103/PhysRevLett.110.230801"
  year := 2013
  value := 2466061413187018   -- Hz — Matveev et al. 2013's value
  uncertainty := 11            -- Hz
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency  -- Hz (time⁻¹), per the V4 rate-tag standard
  -- RECORD CORRECTED s797 (2026-08-06 audit): this value/uncertainty pair
  -- (…018 ± 11 Hz) is Matveev et al. 2013's, but the record cited Parthey
  -- et al. 2011 — whose measurement was 2466061413187035 ± 10 Hz. Source,
  -- year, and DOI now match the numbers.

/-- **Dimension audit (pass 28).** Both frequency measurements in this file
    carry the honest `Dimension.frequency = ⟨0,0,-1,0,0,0,0⟩` tag (Hz = s⁻¹),
    retagged from `dimensionless` per the Aware-Sun V4 standard for rate
    measurements (`SolarComputeTest.sun_landauer_rate_measurement`).
    Derived vs asserted: the tags are asserted metadata; the lock below is
    kernel-checked. Flip test: nothing else reads `.dimension` on these defs,
    so without this rfl pair a silent regression to `dimensionless` would be
    build-invisible; with it, any such drift breaks the build. (The lock pins
    the tag, not the exponent vector; the vector is pinned in Units.lean via
    `Dimension.frequency_time = -1`.) -/
theorem spectral_measurements_dimension_frequency :
    rydbergFrequency.dimension = Dimension.frequency ∧
    hydrogen_1s_2s.dimension = Dimension.frequency := ⟨rfl, rfl⟩

/-! ## Rydberg formula definitions -/

/-- Transition frequency from level n1 to n2 using the Rydberg formula.

    f = R_inf_freq * (1/n1^2 - 1/n2^2) where R_inf_freq is the Rydberg constant
    expressed as a frequency (R_inf * c).

    For n1 < n2 (excitation), this gives a positive frequency.
    For n1 = 1, n2 = 2: f = R_inf_freq * (1 - 1/4) = R_inf_freq * 3/4. -/
def rydbergTransition (R_inf_freq : ℚ) (n1 n2 : ℕ) (_hn1 : 0 < n1) (_hn2 : 0 < n2) : ℚ :=
  R_inf_freq * ((1 : ℚ) / (n1 : ℚ) ^ 2 - (1 : ℚ) / (n2 : ℚ) ^ 2)

/-! ## Structural predictions -/

/-- Energy level ratio: E_n2 / E_n1 = (n1/n2)^2 from E_n = -R_inf/n^2.

    This is a structural prediction of the Rydberg formula that is independent
    of the value of R_inf. It depends ONLY on the n^{-2} dependence of the
    energy levels, which is the signature of the Coulomb potential.

    The proof is pure algebra: cancel -R_inf (nonzero by hypothesis) and
    simplify the ratio of inverse squares. -/
theorem energy_ratio (n1 n2 : ℕ) (hn1 : (n1 : ℚ) ≠ 0) (hn2 : (n2 : ℚ) ≠ 0)
    (R_inf : ℚ) (hR : R_inf ≠ 0) :
    (-R_inf / (n2 : ℚ) ^ 2) / (-R_inf / (n1 : ℚ) ^ 2) = ((n1 : ℚ) / n2) ^ 2 := by
  field_simp

/-- The hydrogen 2S energy level is exactly 1/4 of the 1S level.

    This follows purely from the Rydberg formula E_n = -R_inf/n^2:
      E_2/E_1 = (-R_inf/4) / (-R_inf/1) = 1/4

    More directly: (1/2)^2 = 1/4. This is a structural prediction --
    pure rational arithmetic with no physics input beyond the n^{-2} law.
    norm_num closes it immediately. -/
theorem energy_ratio_1s_2s : ((1 : ℚ) / 2) ^ 2 = 1 / 4 := by norm_num

/-- The 1S-2S transition frequency is exactly 3/4 of the Rydberg frequency.

    f_{1S->2S} = R_inf_freq * (1/1^2 - 1/2^2) = R_inf_freq * (1 - 1/4) = R_inf_freq * 3/4

    This is the algebraic consequence of the Rydberg formula for the transition
    between the ground state (n=1) and the first excited state (n=2). The factor
    3/4 is universal -- it holds for any atom whose energy levels follow the
    n^{-2} pattern (hydrogen, deuterium, positronium, etc.). -/
theorem transition_1s_2s_fraction (R_inf_freq : ℚ) :
    R_inf_freq * ((1 : ℚ) / 1 ^ 2 - (1 : ℚ) / 2 ^ 2) = R_inf_freq * 3 / 4 := by
  ring

/-- The Rydberg transition function gives exactly 3/4 * R_inf_freq for n1=1, n2=2.

    Instantiation of rydbergTransition showing that the definition computes
    the correct value for the 1S-2S transition. -/
theorem rydbergTransition_1s_2s (R_inf_freq : ℚ) :
    rydbergTransition R_inf_freq 1 2 (by norm_num) (by norm_num) = R_inf_freq * 3 / 4 := by
  simp [rydbergTransition]
  ring

/-! ## Measurement-to-prediction consistency -/

/-- The predicted 1S-2S frequency from the simple Rydberg formula.

    R_inf_freq * 3/4 = 3289841960250800 * 3/4 = 2467381470188100 Hz.

    This value is 1320057001082 Hz (~1.32 THz) higher than the measured value
    of 2466061413187018 Hz. The difference is dominated by the finite nuclear
    mass correction: the Rydberg formula uses R_inf (infinite nuclear mass)
    rather than R_H = R_inf * mu/m_e where mu is the reduced mass. The
    correction factor is mu/m_e = 1/(1 + m_e/m_p) = 0.999455679... -/
def rydbergPrediction_1s_2s : ℚ := rydbergFrequency.value * 3 / 4

/-- The Rydberg prediction computes to the expected value. -/
theorem rydbergPrediction_1s_2s_val :
    rydbergPrediction_1s_2s = 2467381470188100 := by
  simp [rydbergPrediction_1s_2s, rydbergFrequency]
  norm_num

/-- The finite-mass-corrected Rydberg prediction for the 1S-2S transition.

    The measured frequency satisfies:
      f_{1S-2S} = R_H * c * 3/4 = R_inf * c * (1 - m_e/m_p) * 3/4

    Rather than encoding the electron-to-proton mass ratio (which introduces another
    measurement), we directly check that the measured frequency falls within a
    prediction interval centered on the Rydberg prediction, wide enough to
    account for the finite-mass correction, QED corrections, and proton charge
    radius effects.

    The Rydberg prediction is 2467381470188100 Hz. The measured value is
    2466061413187018 Hz. The difference is ~1.32 THz. We use a prediction
    interval of [2465000000000000, 2468000000000000] Hz which comfortably
    contains both the Rydberg prediction and the measured value, accounting
    for the ~0.05% finite-mass correction. -/
theorem hydrogen_1s_2s_consistent_with_rydberg :
    hydrogen_1s_2s.consistentWith (Set.Icc (2465000000000000 : ℝ) 2468000000000000) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [hydrogen_1s_2s]; norm_num)
    (by simp [hydrogen_1s_2s]; norm_num)

/-- The Rydberg prediction (R_inf * c * 3/4) also falls within the same interval.

    This shows that both the experimental measurement and the theoretical prediction
    lie in the same region of frequency space, differing only by the well-understood
    finite-mass correction. -/
theorem rydbergPrediction_in_interval :
    (rydbergPrediction_1s_2s : ℝ) ∈ Set.Icc (2465000000000000 : ℝ) 2468000000000000 := by
  constructor
  · simp [rydbergPrediction_1s_2s, rydbergFrequency]; norm_num
  · simp [rydbergPrediction_1s_2s, rydbergFrequency]; norm_num

/-- The measured-to-predicted ratio for the 1S-2S transition.

    f_measured / f_predicted = 2466061413187018 / 2467381470188100

    This ratio is very close to 1 (differing by ~0.00053), and the deviation
    is dominated by the reduced-mass factor mu/m_e = 1/(1 + m_e/m_p) =
    0.999455679... (the ~23 GHz remainder is relativistic/Lamb, kernel-locked
    in `qed_residual_not_nuclear_mass` below). -/
theorem measured_to_predicted_ratio :
    (hydrogen_1s_2s.value : ℚ) / rydbergPrediction_1s_2s =
    2466061413187018 / 2467381470188100 := by
  simp [hydrogen_1s_2s, rydbergPrediction_1s_2s, rydbergFrequency]
  norm_num

/-- The measured-to-predicted ratio is strictly between 0.999 and 1.

    This confirms the Rydberg formula is accurate to better than 0.1% even
    WITHOUT the finite-mass correction. With the correction, agreement is
    at the 10^{-15} level (the measurement uncertainty). -/
theorem measured_to_predicted_ratio_bounds :
    (999 : ℚ) / 1000 < hydrogen_1s_2s.value / rydbergPrediction_1s_2s ∧
    hydrogen_1s_2s.value / rydbergPrediction_1s_2s < 1 := by
  simp [hydrogen_1s_2s, rydbergPrediction_1s_2s, rydbergFrequency]
  constructor <;> norm_num

/-! ## Falsification chains -/

/-- Any theory predicting that hydrogen energy levels do NOT follow the n^{-2} law
    is falsified by the Rydberg formula. Specifically, if a theory predicts the
    2S/1S energy ratio is NOT 1/4, the theory contradicts the Rydberg formula. -/
theorem wrong_ratio_falsified (T : Prop)
    (hT : T → ((1 : ℚ) / 2) ^ 2 ≠ 1 / 4) : ¬ T := by
  intro h
  exact absurd energy_ratio_1s_2s (hT h)

/-- Any theory predicting the 1S-2S frequency is outside the Rydberg-consistent
    interval [2465 THz, 2468 THz] is falsified by the Matveev 2013 measurement
    (this docstring said Parthey 2011 until s921; the datum is Matveev's since s797).

    s711 RESTATEMENT (name-claim lint catch, first live run): the previous
    statement took `hT : T → consistentWith …` and concluded
    `T → consistentWith …` with body `hT` — the identity on its own
    hypothesis, proving nothing, while the name promised a falsification.
    The honest falsification shape (matching `wrong_ratio_falsified` and
    `high_frequency_theory_falsified`): a theory entailing INCONSISTENCY
    with the interval is refuted by the proved consistency. -/
theorem rydberg_inconsistent_theory_falsified (T : Prop)
    (hT : T → ¬ hydrogen_1s_2s.consistentWith
      (Set.Icc (2465000000000000 : ℝ) 2468000000000000)) : ¬ T := by
  intro h
  exact absurd hydrogen_1s_2s_consistent_with_rydberg (hT h)

/-- The Matveev 2013 measurement is consistent with the interval [0, 2470 THz]:
    value − uncertainty = 2466061413187007 ≥ 0 and
    value + uncertainty = 2466061413187029 ≤ 2470000000000000
    (headroom ≈ 3.94×10¹² Hz).
    Derived: both endpoint inequalities, exact ℚ arithmetic (norm_num).
    Cited: value 2466061413187018 ± 11 Hz from Matveev et al. 2013 (PRL 110,
    230801; this docstring said Parthey et al. 2011 until s921). -/
theorem hydrogen_1s_2s_consistent_below_2470THz :
    hydrogen_1s_2s.consistentWith (Set.Icc (0 : ℝ) 2470000000000000) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [hydrogen_1s_2s]; norm_num)
    (by simp [hydrogen_1s_2s]; norm_num)

/-- A theory predicting the 1S-2S frequency is above 2470 THz is falsified:
    any T entailing inconsistency with [0, 2470 THz] is refuted by the proved
    consistency `hydrogen_1s_2s_consistent_below_2470THz`.

    s725 RESTATEMENT (pass-28 witness-depth repair): the previous statement
    concluded `¬consistentWith … → ¬T` — vacuously provable from the in-file
    consistency fact alone (refutable antecedent; `hT` dead weight). The old
    body already proved the consistency unconditionally inside an explosion;
    the honest conclusion is the unconditional `¬T`, matching
    `wrong_ratio_falsified` and `rydberg_inconsistent_theory_falsified`.
    Flip test: value literal drifting above 2469999999999989, or uncertainty
    above 3938586812982, breaks the norm_num containment. -/
theorem high_frequency_theory_falsified (T : Prop)
    (hT : T → ¬ hydrogen_1s_2s.consistentWith (Set.Icc (0 : ℝ) 2470000000000000)) :
    ¬ T := by
  intro h
  exact absurd hydrogen_1s_2s_consistent_below_2470THz (hT h)

/-! ## Type checks -/

#check rydbergFrequency
#check hydrogen_1s_2s
#check rydbergTransition
#check energy_ratio
#check energy_ratio_1s_2s
#check transition_1s_2s_fraction
#check rydbergTransition_1s_2s
#check rydbergPrediction_1s_2s
#check rydbergPrediction_1s_2s_val
#check hydrogen_1s_2s_consistent_with_rydberg
#check rydbergPrediction_in_interval
#check measured_to_predicted_ratio
#check measured_to_predicted_ratio_bounds
#check wrong_ratio_falsified
#check rydberg_inconsistent_theory_falsified
#check hydrogen_1s_2s_consistent_below_2470THz
#check high_frequency_theory_falsified
#check spectral_measurements_dimension_frequency

/-! ## TestablePrediction instances -/

/-- Phantom type identifying the hydrogen 1S-2S transition as a testable prediction. -/
inductive Hydrogen1S2STest : Type

/-- The hydrogen 1S-2S transition as a testable prediction: the Matveev 2013
    measurement (2466061413187018 +- 11 Hz; PRL 110, 230801 — this docstring
    said Parthey 2011 until s921) is compared against the Rydberg
    prediction interval [2465 THz, 2468 THz]. -/
noncomputable instance : TestablePrediction Hydrogen1S2STest where
  theoreticalBound := Set.Icc 2465000000000000 2468000000000000
  measurement := hydrogen_1s_2s

/-- The hydrogen 1S-2S test prediction is consistent with the Rydberg formula. -/
theorem hydrogen1S2STest_consistent :
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) :=
  hydrogen_1s_2s_consistent_with_rydberg

#check Hydrogen1S2STest
#check @TestablePrediction.isConsistent (alpha := Hydrogen1S2STest)
#check hydrogen1S2STest_consistent

/-! ## Pass 22: the Rydberg frequency wired to the derived Rydberg energy

`rydbergFrequency.value = 3 289 841 960 250 800 Hz` was a free literal —
`FundamentalConstantsTest` explicitly flags it as such. The energy-side
derivation `Ry = α²·(m_e c²)/2` already exists there
(`rydbergEnergy_derived_eV`, proved in `(13.6056, 13.6058)` eV); the wire
below converts it to frequency through the SI-*exact* `e/h` and brackets
this file's literal. All arithmetic is exact ℚ. -/

/-- The SI-exact eV→Hz conversion `e/h = 1602176634·10¹⁴/662607015 Hz/eV`
    (`≈ 2.41799×10¹⁴`), from the 2019-SI defined values of `e` and `h` —
    the same shared literals as the Josephson/von-Klitzing exact triangle. -/
def eOverH_HzPerEV : ℚ := 1602176634 * 10 ^ 14 / 662607015

/-- **The Rydberg frequency literal is the derived Rydberg energy in
    frequency units (pass 22).** Conjuncts: (1–2) the literal lies inside
    the derived-energy band `(13.6056, 13.6058)` eV mapped through the exact
    `e/h`; (3) the derived energy is in that band
    (`rydbergEnergy_derived_consistent`, from measured `α` and `m_e c²`);
    (4) the *direct* product `Ry_derived · e/h` reproduces the literal to
    `< 2.5×10¹⁰ Hz` (actual residual ≈ 4.5×10⁶ Hz, i.e. ~1.4×10⁻⁹ relative;
    the proved bound carries ~5600× slack — tightening it is ratchet-legal
    future work).

    **Honest scope:** the derivation pins the literal at ~10⁻⁵ relative
    precision (limited by the `α²`-band width) — 5–6 significant digits of
    a 16-digit CODATA literal; the remaining digits rest on the cited
    CODATA adjustment, not on this chain. -/
theorem rydbergFrequency_matches_derived :
    (136056 : ℚ) / 10000 * eOverH_HzPerEV < rydbergFrequency.value ∧
    rydbergFrequency.value < (136058 : ℚ) / 10000 * eOverH_HzPerEV ∧
    ((136056 : ℚ) / 10000 < rydbergEnergy_derived_eV ∧
      rydbergEnergy_derived_eV < (136058 : ℚ) / 10000) ∧
    |rydbergEnergy_derived_eV * eOverH_HzPerEV - rydbergFrequency.value| <
      25 * 10 ^ 9 := by
  refine ⟨?_, ?_, rydbergEnergy_derived_consistent, ?_⟩
  · unfold eOverH_HzPerEV
    simp only [rydbergFrequency]
    norm_num
  · unfold eOverH_HzPerEV
    simp only [rydbergFrequency]
    norm_num
  · unfold eOverH_HzPerEV rydbergEnergy_derived_eV
    simp only [rydbergFrequency, alpha_inverse_codata2022, electron_mass_mev]
    rw [abs_lt]
    constructor <;> norm_num

#check eOverH_HzPerEV
#check rydbergFrequency_matches_derived

/-! ## Pass 23: the m⁻¹ ↔ Hz shared-literal wire (exact-gap identity)

`FundamentalConstantsTest.rydberg_constant` (CODATA **2022**,
`10973731.568157 m⁻¹`) and this file's `rydbergFrequency` (CODATA **2018**
table value, Hz) are the same physical constant stored in two files, two
units, and two adjustment epochs — previously with NO kernel link between
them (`FundamentalConstantsTest` flags the m⁻¹ node as a free literal).
Per the hb-419 exact-identity program: bands tolerate drift, exactness
testifies. The gap between the two literals is an exact rational —
`818.440094 Hz`, the epoch shift net of table rounding — and is locked below as an exact
equality, so a drift in the 9th digit of EITHER literal breaks the build
even though every band in both files would shrug. -/

/-- **Exact cross-file, cross-epoch gap (pass 23).** The CODATA-2022
    `rydberg_constant` literal (m⁻¹, `FundamentalConstantsTest`) times the
    SI-exact `c` differs from this file's CODATA-2018 `rydbergFrequency`
    literal (Hz) by EXACTLY `409220047/500000 = 818.440094 Hz` — the
    2018→2022 Rydberg-constant shift (`899.38 Hz`) net of the 2018
    concise-form table rounding (`−80.94 Hz`), in frequency units. Pure
    rational arithmetic; `norm_num` closes it. Flip test: any change to
    either 16-digit literal (or to `c`) breaks this identity, while the
    surrounding bands (±3×10⁶ Hz theory band here, ±10⁻⁵ relative in the
    pass-22 wire) tolerate 9th-digit drift. -/
theorem rydberg_mInverse_c_exact_gap :
    rydbergFrequency.value - rydberg_constant.value * 299792458 =
      409220047 / 500000 := by
  simp only [rydbergFrequency, rydberg_constant]
  norm_num

/-- **The two epochs agree within the 2018 uncertainty.** The exact gap
    `818.44 Hz` is well inside the CODATA-2018 concise-form uncertainty
    `6400 Hz` — the 2018→2022 shift is a ~0.13σ move, i.e. the two
    literals are mutually consistent measurements of one constant. -/
theorem rydberg_mInverse_c_within_sigma :
    |rydbergFrequency.value - rydberg_constant.value * 299792458| <
      rydbergFrequency.uncertainty := by
  rw [rydberg_mInverse_c_exact_gap]
  simp only [rydbergFrequency]
  rw [abs_lt]
  constructor <;> norm_num

#check rydberg_mInverse_c_exact_gap
#check rydberg_mInverse_c_within_sigma

/-- **The `e/h` digit-string duplicate is wired to the Josephson constant
    (pass 23).** `eOverH_HzPerEV × 2 = K_J × 10⁹` exactly — this file's
    eV→Hz conversion and `JosephsonRelation.josephsonConstantGHzPerVolt`
    are built from the same SI-2019 `e`, `h` digit strings (the `2e/h`
    relation; `10⁹` is the GHz→Hz unit residue). Extends the closed
    `K_J–Φ₀–R_K` exact triangle (`JosephsonRelation`) to cover this
    file's fourth `e,h` literal site, per that file's admission that the
    cross-file copies were guarded only by band locks — and the s705 flip
    test showed a 9th-digit `h` drift is band-invisible. -/
theorem eOverH_josephson_exact_wire :
    ((eOverH_HzPerEV : ℚ) : ℝ) * 2 = josephsonConstantGHzPerVolt * 10 ^ 9 := by
  unfold eOverH_HzPerEV josephsonConstantGHzPerVolt
  push_cast
  norm_num

#check eOverH_josephson_exact_wire

/-! ## Pass 28: the reduced-mass residual bracket -/

/-- The Bohr reduced-mass corrected 1S-2S prediction:
    `rydbergPrediction_1s_2s · R/(R+1)` where `R = m_p/m_e` (CODATA 2022,
    `FundamentalConstantsTest`). The factor `R/(R+1) = μ/m_e` replaces `R_∞`
    by `R_H`. Epoch note: the Rydberg literal is CODATA 2018, the mass ratio
    CODATA 2022; the cross-epoch mismatch is sub-kHz
    (cf. `rydberg_mInverse_c_exact_gap`), negligible at the GHz scale
    bracketed below. -/
def reducedMassPrediction_1s_2s : ℚ :=
  rydbergPrediction_1s_2s * proton_electron_mass_ratio.value /
    (proton_electron_mass_ratio.value + 1)

/-- **Reduced mass closes 98.3% of the 1.32 THz gap — and kernel-provably NOT
    all of it (pass 28).** The residual `measured − reducedMassPrediction` is
    bracketed two-sidedly: `15 GHz < residual < 30 GHz` (exact value
    22.9895 GHz, from exact ℚ arithmetic on the three literals). Upper bound:
    the naive 1 320 057 001 082 Hz residual shrinks 57×, so the
    finite-nuclear-mass correction accounts for 98.3% of the discrepancy —
    DERIVED from the already-encoded `proton_electron_mass_ratio`, not
    asserted. Lower bound: a >15 GHz remainder PERSISTS, which is the Dirac
    fine-structure contribution `(11/64)·α²·cR ≈ +30.1 GHz` minus the
    Lamb-shift contribution `L(2S)−L(1S) ≈ 1.045 − 8.173 ≈ −7.1 GHz`
    (net ≈ +23.0 GHz, matching the kernel residual to ~20 MHz) — CITED
    physics (Lundeen–Pipkin / Eides et al., cf. `LambShiftTest`), not
    kernel-derived here. This corrects the PLAIN block's former 'fully
    explained by the fact that the proton isn't infinitely heavy': reduced
    mass explains 98.3%, relativity + QED the rest. Flip test: omitting the
    correction (residual 1.32 THz), inverting the factor to `(R+1)/R`
    (residual ≈ −2.7 THz), a 10× mass-ratio slip, or >8 GHz drift in either
    16-digit Hz literal all break the bracket; sub-ppm CODATA epoch drift
    does not (that is the pass-23 exact-gap lock's job). -/
theorem reduced_mass_residual_bracket :
    (15 * 10 ^ 9 : ℚ) < hydrogen_1s_2s.value - reducedMassPrediction_1s_2s ∧
    hydrogen_1s_2s.value - reducedMassPrediction_1s_2s < 30 * 10 ^ 9 := by
  simp only [reducedMassPrediction_1s_2s, rydbergPrediction_1s_2s, hydrogen_1s_2s,
    rydbergFrequency, proton_electron_mass_ratio]
  constructor <;> norm_num

#check reducedMassPrediction_1s_2s
#check reduced_mass_residual_bracket

/-- **The ~23 GHz residual is NOT nuclear-mass (pass 28).** The measured 1S-2S
    frequency sits 22.99 GHz ABOVE the reduced-mass-corrected prediction —
    reduced mass alone overshoots the 1.32 THz gap. Derived: the band
    (22–24 GHz) by exact ℚ arithmetic from three asserted literals (both
    16-digit frequencies + m_p/m_e). Cited: the residual's physical
    decomposition (Dirac fine structure +30.11 GHz, via (11/48)α² of the
    ¾·cR prediction = (11/64)α²·cR; Lamb shifts −7.13 GHz, cf. `LambShiftTest`)
    is prose, not kernel.

    Spec deviation (def reconciliation, s725): the verified spec proposed a
    separate in-file CODATA-2018 literal `protonElectronMassRatio =
    183615267343/10^8`; this lock instead reuses `reducedMassPrediction_1s_2s`
    (CODATA-2022 cross-file ratio, landed with `reduced_mass_residual_bracket`
    in this same pass) to avoid a duplicate mass-ratio literal — the residual
    moves by 2.9 Hz (22989500100.4 → 22989500103.3), immaterial to the
    (22, 24) GHz band. Statement band unchanged from spec.

    Flip test: a 4th-significant-digit slip in the mass ratio or a ≳1 GHz
    drift in either frequency literal breaks the band; mass-ratio uncertainty
    propagates to only ~80 Hz, so the residual is not attributable to nuclear
    mass at ~3×10⁸σ. -/
theorem qed_residual_not_nuclear_mass :
    (22 * 10 ^ 9 : ℚ) < hydrogen_1s_2s.value - reducedMassPrediction_1s_2s ∧
    hydrogen_1s_2s.value - reducedMassPrediction_1s_2s < 24 * 10 ^ 9 := by
  simp only [reducedMassPrediction_1s_2s, rydbergPrediction_1s_2s, hydrogen_1s_2s,
    rydbergFrequency, proton_electron_mass_ratio]
  constructor <;> norm_num

#check qed_residual_not_nuclear_mass

/-- **Hydrogen 1S–2S transition matches derived reduced-mass Bohr formula plus 23 GHz QED residual.**
    Conjoins the exact `3/4` Bohr transition formula (`rydbergTransition_1s_2s`),
    the derived reduced-mass residual bracket `(22 GHz, 24 GHz)` isolating the
    Dirac fine-structure + Lamb-shift contribution (`qed_residual_not_nuclear_mass`),
    and the `Hydrogen1S2STest` consistency certificate (`hydrogen1S2STest_consistent`). -/
theorem spectral_val_reduced_mass_1s_2s_matches_derived :
    rydbergTransition rydbergFrequency.value 1 2 (by norm_num) (by norm_num) =
      rydbergPrediction_1s_2s ∧
    ((22 * 10 ^ 9 : ℚ) < hydrogen_1s_2s.value - reducedMassPrediction_1s_2s ∧
     hydrogen_1s_2s.value - reducedMassPrediction_1s_2s < 24 * 10 ^ 9) ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) :=
  ⟨rydbergTransition_1s_2s rydbergFrequency.value,
   qed_residual_not_nuclear_mass,
   hydrogen1S2STest_consistent⟩

#check spectral_val_reduced_mass_1s_2s_matches_derived
assert_pure_kernel spectral_val_reduced_mass_1s_2s_matches_derived

/-- **Rydberg frequency matches derived wave-number-times-c and SI-2019 Josephson conversion.**
    Conjoins the exact cross-epoch wave-number-to-frequency gap identity
    `c R_∞(Hz) - c × R_∞(m⁻¹) = 409220047 / 500000` (`rydberg_mInverse_c_exact_gap`),
    its sub-1σ closure (`rydberg_mInverse_c_within_sigma`), and the exact SI-2019
    Josephson identity `2 × (e/h) = K_J × 10⁹` (`eOverH_josephson_exact_wire`). -/
theorem spectral_val_rydberg_josephson_matches_derived :
    rydbergFrequency.value - rydberg_constant.value * 299792458 =
      409220047 / 500000 ∧
    |rydbergFrequency.value - rydberg_constant.value * 299792458| <
      rydbergFrequency.uncertainty ∧
    ((eOverH_HzPerEV : ℚ) : ℝ) * 2 = josephsonConstantGHzPerVolt * 10 ^ 9 :=
  ⟨rydberg_mInverse_c_exact_gap,
   rydberg_mInverse_c_within_sigma,
   eOverH_josephson_exact_wire⟩

#check spectral_val_rydberg_josephson_matches_derived
assert_pure_kernel spectral_val_rydberg_josephson_matches_derived

example :
    ((eOverH_HzPerEV : ℚ) : ℝ) * 2 = josephsonConstantGHzPerVolt * 10 ^ 9 :=
  spectral_val_rydberg_josephson_matches_derived.2.2

/-- **Bohr Coulomb level ratio `1/4` and `3/4` transition fraction match 1S–2S spectroscopy bounds.**
    Connects the structural Coulomb inverse-square level ratio
    `(-c R_∞ / 2²) / (-c R_∞ / 1²) = 1 / 4` (`energy_ratio`), the `3/4` Bohr transition
    identity (`rydbergTransition_1s_2s`), the sub-per-mille measured-to-predicted ratio
    bracket `(0.999, 1)` (`measured_to_predicted_ratio_bounds`), the prediction band
    membership (`rydbergPrediction_in_interval`), and the `Hydrogen1S2STest` consistency
    certificate. -/
theorem spec_w7_bohr_ratio_and_1s_2s_fraction_matches_derived :
    (-rydbergFrequency.value / (2 : ℚ) ^ 2) / (-rydbergFrequency.value / (1 : ℚ) ^ 2) = 1 / 4 ∧
    rydbergTransition rydbergFrequency.value 1 2 (by norm_num) (by norm_num) =
      rydbergPrediction_1s_2s ∧
    ((999 : ℚ) / 1000 < hydrogen_1s_2s.value / rydbergPrediction_1s_2s ∧
     hydrogen_1s_2s.value / rydbergPrediction_1s_2s < 1) ∧
    (rydbergPrediction_1s_2s : ℝ) ∈ Set.Icc (2465000000000000 : ℝ) 2468000000000000 ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨?_, rydbergTransition_1s_2s rydbergFrequency.value,
          measured_to_predicted_ratio_bounds, rydbergPrediction_in_interval,
          hydrogen1S2STest_consistent⟩
  exact (energy_ratio 1 2 (by norm_num) (by norm_num)
    rydbergFrequency.value (by norm_num [rydbergFrequency])).trans (by norm_num)

#check spec_w7_bohr_ratio_and_1s_2s_fraction_matches_derived
assert_pure_kernel spec_w7_bohr_ratio_and_1s_2s_fraction_matches_derived

/-- **Reduced-mass Bohr shift identity and derived Rydberg frequency band match 1S–2S residual.**
    Connects the exact algebraic reduced-mass shift identity
    `rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s = rydbergPrediction_1s_2s / (m_p/m_e + 1)`,
    the derived Rydberg energy-to-frequency bracket (`rydbergFrequency_matches_derived`),
    the `(15 GHz, 30 GHz)` reduced-mass residual bracket (`reduced_mass_residual_bracket`),
    and the `2470 THz` consistency bound (`hydrogen_1s_2s_consistent_below_2470THz`). -/
theorem spec_w7_reduced_mass_and_rydberg_energy_matches_derived :
    rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s =
      rydbergPrediction_1s_2s / (proton_electron_mass_ratio.value + 1) ∧
    ((136056 : ℚ) / 10000 * eOverH_HzPerEV < rydbergFrequency.value ∧
     rydbergFrequency.value < (136058 : ℚ) / 10000 * eOverH_HzPerEV) ∧
    ((15 * 10 ^ 9 : ℚ) < hydrogen_1s_2s.value - reducedMassPrediction_1s_2s ∧
     hydrogen_1s_2s.value - reducedMassPrediction_1s_2s < 30 * 10 ^ 9) ∧
    hydrogen_1s_2s.consistentWith (Set.Icc (0 : ℝ) 2470000000000000) := by
  refine ⟨?_, ⟨rydbergFrequency_matches_derived.1, rydbergFrequency_matches_derived.2.1⟩,
          reduced_mass_residual_bracket, hydrogen_1s_2s_consistent_below_2470THz⟩
  unfold reducedMassPrediction_1s_2s
  have h : proton_electron_mass_ratio.value + 1 ≠ 0 := by
    norm_num [proton_electron_mass_ratio]
  field_simp
  ring

#check spec_w7_reduced_mass_and_rydberg_energy_matches_derived
assert_pure_kernel spec_w7_reduced_mass_and_rydberg_energy_matches_derived

example :
    rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s =
      rydbergPrediction_1s_2s / (proton_electron_mass_ratio.value + 1) :=
  spec_w7_reduced_mass_and_rydberg_energy_matches_derived.1

/-- **Ritz-Rydberg `1S–2S` + `2S–3S = 1S–3S` transition additivity and `5 / 27` Balmer-alpha ratio match Bohr spectroscopy.**
    Proves that for any Rydberg scale `R`, the derived Bohr transition frequencies satisfy
    `rydbergTransition R 1 2 + rydbergTransition R 2 3 = rydbergTransition R 1 3` (`3/4 + 5/36 = 8/9`)
    and `rydbergTransition R 2 3 = (5 / 27) * rydbergTransition R 1 2`, conjoined with
    `TestablePrediction.isConsistent (alpha := Hydrogen1S2STest)`. -/
theorem spec_s990_balmer_series_additivity_and_1s_3s_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 1 2 (by norm_num) (by norm_num) +
        rydbergTransition R 2 3 (by norm_num) (by norm_num) =
      rydbergTransition R 1 3 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 2 3 (by norm_num) (by norm_num) =
      (5 / 27 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    rydbergTransition rydbergFrequency.value 1 3 (by norm_num) (by norm_num) =
      (32 / 27 : ℚ) * rydbergPrediction_1s_2s ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨?_, ?_, ?_, hydrogen1S2STest_consistent⟩
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · unfold rydbergTransition rydbergPrediction_1s_2s
    norm_num
    ring

#check spec_s990_balmer_series_additivity_and_1s_3s_matches_derived
assert_pure_kernel spec_s990_balmer_series_additivity_and_1s_3s_matches_derived

/-- **57-fold compression of the `1S–2S` residual by reduced-mass recoil correction matches QED hierarchy.**
    Proves that the naive infinite-nuclear-mass overshoot
    `rydbergPrediction_1s_2s - hydrogen_1s_2s.value = 1320057001082 Hz` (`≈ 1.320 THz`)
    exceeds the post-recoil residual `hydrogen_1s_2s.value - reducedMassPrediction_1s_2s`
    (`≈ 23.09 GHz`) by a factor strictly between `57` and `58`, conjoined with
    `qed_residual_not_nuclear_mass` and `TestablePrediction.isConsistent (alpha := Hydrogen1S2STest)`. -/
theorem spec_s990_naive_vs_reduced_mass_residual_ratio_matches_derived :
    rydbergPrediction_1s_2s - hydrogen_1s_2s.value = 1320057001082 ∧
    57 * (hydrogen_1s_2s.value - reducedMassPrediction_1s_2s) <
      rydbergPrediction_1s_2s - hydrogen_1s_2s.value ∧
    rydbergPrediction_1s_2s - hydrogen_1s_2s.value <
      58 * (hydrogen_1s_2s.value - reducedMassPrediction_1s_2s) ∧
    (22 * 10 ^ 9 < hydrogen_1s_2s.value - reducedMassPrediction_1s_2s ∧
     hydrogen_1s_2s.value - reducedMassPrediction_1s_2s < 24 * 10 ^ 9) ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨?_, ?_, ?_, qed_residual_not_nuclear_mass, hydrogen1S2STest_consistent⟩
  · unfold rydbergPrediction_1s_2s
    norm_num [rydbergFrequency, hydrogen_1s_2s]
  · unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
    norm_num [rydbergFrequency, hydrogen_1s_2s, proton_electron_mass_ratio]
  · unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
    norm_num [rydbergFrequency, hydrogen_1s_2s, proton_electron_mass_ratio]

#check spec_s990_naive_vs_reduced_mass_residual_ratio_matches_derived
assert_pure_kernel spec_s990_naive_vs_reduced_mass_residual_ratio_matches_derived

/-- **Three-step Ritz-Rydberg cascade (`1→2→3→4`) and `1S–4S` / `2S–4S` ratios (`5/4` and `1/4`) match Bohr spectroscopy.**
    Proves that for any Rydberg scale `R`, the Lyman-alpha (`1→2`), Balmer-alpha (`2→3`),
    and Paschen-alpha (`3→4`) transitions sum to the `1→4` transition (`3/4 + 5/36 + 7/144 = 15/16`),
    and that `rydbergTransition R 1 4 = (5 / 4) * rydbergTransition R 1 2` while
    `rydbergTransition R 2 4 = (1 / 4) * rydbergTransition R 1 2`, conjoined with
    `TestablePrediction.isConsistent (alpha := Hydrogen1S2STest)`. -/
theorem spec_s994_lyman_balmer_paschen_cascade_and_ratios_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 1 2 (by norm_num) (by norm_num) +
        rydbergTransition R 2 3 (by norm_num) (by norm_num) +
        rydbergTransition R 3 4 (by norm_num) (by norm_num) =
      rydbergTransition R 1 4 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 1 4 (by norm_num) (by norm_num) =
        (5 / 4 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 2 4 (by norm_num) (by norm_num) =
        (1 / 4 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨?_, ?_, ?_, hydrogen1S2STest_consistent⟩
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring

#check spec_s994_lyman_balmer_paschen_cascade_and_ratios_matches_derived
assert_pure_kernel spec_s994_lyman_balmer_paschen_cascade_and_ratios_matches_derived

/-- **Nuclear-recoil shift decomposition (`≈ 1.343 THz`) and `2.0 × 10⁹`-sigma QED resolution match 1S–2S data.**
    Proves the exact decomposition `(rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s) -
    (hydrogen_1s_2s.value - reducedMassPrediction_1s_2s) = rydbergPrediction_1s_2s - hydrogen_1s_2s.value`,
    brackets the pure nuclear-recoil shift `rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s`
    in `(1343 GHz, 1344 GHz)`, and brackets the post-recoil QED residual in
    `(2.0 × 10⁹ * σ, 2.1 × 10⁹ * σ)` (`σ = 11 Hz`) alongside `hydrogen1S2STest_consistent`. -/
theorem spec_s994_recoil_shift_decomposition_and_sub_10hz_precision_matches_derived :
    (rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s) -
      (hydrogen_1s_2s.value - reducedMassPrediction_1s_2s) =
      rydbergPrediction_1s_2s - hydrogen_1s_2s.value ∧
    (1343 * 10 ^ 9 : ℚ) < rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s ∧
    rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s < 1344 * 10 ^ 9 ∧
    20 * 10 ^ 8 * hydrogen_1s_2s.uncertainty <
      hydrogen_1s_2s.value - reducedMassPrediction_1s_2s ∧
    hydrogen_1s_2s.value - reducedMassPrediction_1s_2s <
      21 * 10 ^ 8 * hydrogen_1s_2s.uncertainty ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨by ring, ?_, ?_, ?_, ?_, hydrogen1S2STest_consistent⟩
  · unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
    norm_num [rydbergFrequency, proton_electron_mass_ratio]
  · unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
    norm_num [rydbergFrequency, proton_electron_mass_ratio]
  · unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
    norm_num [rydbergFrequency, hydrogen_1s_2s, proton_electron_mass_ratio]
  · unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
    norm_num [rydbergFrequency, hydrogen_1s_2s, proton_electron_mass_ratio]

#check spec_s994_recoil_shift_decomposition_and_sub_10hz_precision_matches_derived
assert_pure_kernel spec_s994_recoil_shift_decomposition_and_sub_10hz_precision_matches_derived

/-- **Four-step Ritz-Rydberg cascade (`1→2→3→4→5`) and `1S–5S` / `4S–5S` transition ratios (`32 / 25` and `3 / 100`) match Bohr spectroscopy.**
    Proves that for any Rydberg scale `R`, the Lyman-alpha (`1→2`), Balmer-alpha (`2→3`),
    Paschen-alpha (`3→4`), and Brackett-alpha (`4→5`) transitions sum to the Lyman-delta
    (`1→5`) transition (`3/4 + 5/36 + 7/144 + 9/400 = 24/25`), and that
    `rydbergTransition R 1 5 = (32 / 25) * rydbergTransition R 1 2` while
    `rydbergTransition R 4 5 = (3 / 100) * rydbergTransition R 1 2`, conjoined with
    `TestablePrediction.isConsistent (alpha := Hydrogen1S2STest)`. -/
theorem spec_s998_brackett_series_cascade_and_1s_5s_ratios_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 1 2 (by norm_num) (by norm_num) +
        rydbergTransition R 2 3 (by norm_num) (by norm_num) +
        rydbergTransition R 3 4 (by norm_num) (by norm_num) +
        rydbergTransition R 4 5 (by norm_num) (by norm_num) =
      rydbergTransition R 1 5 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 1 5 (by norm_num) (by norm_num) =
        (32 / 25 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 4 5 (by norm_num) (by norm_num) =
        (3 / 100 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨?_, ?_, ?_, hydrogen1S2STest_consistent⟩
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring

#check spec_s998_brackett_series_cascade_and_1s_5s_ratios_matches_derived
assert_pure_kernel spec_s998_brackett_series_cascade_and_1s_5s_ratios_matches_derived

/-- **Exact reduced-mass shift identity (`Δν_recoil = ν_Bohr / (1 + m_p / m_e)`) and `Hydrogen1S2STest` 1σ window margins match 1S–2S data.**
    Proves that `rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s = rydbergPrediction_1s_2s / (1 + proton_electron_mass_ratio.value)`
    and `(1 + proton_electron_mass_ratio.value) * reducedMassPrediction_1s_2s = proton_electron_mass_ratio.value * rydbergPrediction_1s_2s`,
    and pins the exact lower (`61413187007 Hz`) and upper (`1438586812971 Hz`) 1σ interior margins
    of `hydrogen_1s_2s` inside `[2.466 × 10¹⁵, 2.4675 × 10¹⁵] Hz` alongside `hydrogen1S2STest_consistent`. -/
theorem spec_s998_recoil_to_naive_ratio_identity_and_band_margin_asymmetry_matches_derived :
    rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s =
      rydbergPrediction_1s_2s / (1 + proton_electron_mass_ratio.value) ∧
    (1 + proton_electron_mass_ratio.value) * reducedMassPrediction_1s_2s =
      proton_electron_mass_ratio.value * rydbergPrediction_1s_2s ∧
    (hydrogen_1s_2s.value - hydrogen_1s_2s.uncertainty) - 2466000000000000 = 61413187007 ∧
    2467500000000000 - (hydrogen_1s_2s.value + hydrogen_1s_2s.uncertainty) = 1438586812971 ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨?_, ?_,
          by norm_num [hydrogen_1s_2s],
          by norm_num [hydrogen_1s_2s],
          hydrogen1S2STest_consistent⟩
  · unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
    norm_num [rydbergFrequency, proton_electron_mass_ratio]
  · unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
    norm_num [rydbergFrequency, proton_electron_mass_ratio]

#check spec_s998_recoil_to_naive_ratio_identity_and_band_margin_asymmetry_matches_derived
assert_pure_kernel spec_s998_recoil_to_naive_ratio_identity_and_band_margin_asymmetry_matches_derived

/-- **Five-step Ritz-Rydberg cascade (`1→2→3→4→5→6`) and `1S–6S` / Pfund-alpha `5S–6S` transition ratios (`35 / 27` and `11 / 675`) match Bohr spectroscopy.**
    Proves that for any Rydberg scale `R`, the Lyman-alpha (`1→2`), Balmer-alpha (`2→3`),
    Paschen-alpha (`3→4`), Brackett-alpha (`4→5`), and Pfund-alpha (`5→6`) transitions sum to the
    `1→6` transition (`3/4 + 5/36 + 7/144 + 9/400 + 11/900 = 35/36`), and that
    `rydbergTransition R 1 6 = (35 / 27) * rydbergTransition R 1 2` while
    `rydbergTransition R 5 6 = (11 / 675) * rydbergTransition R 1 2`, conjoined with
    `TestablePrediction.isConsistent (alpha := Hydrogen1S2STest)`. -/
theorem spec_s1002_pfund_series_cascade_and_1s_6s_ratios_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 1 2 (by norm_num) (by norm_num) +
        rydbergTransition R 2 3 (by norm_num) (by norm_num) +
        rydbergTransition R 3 4 (by norm_num) (by norm_num) +
        rydbergTransition R 4 5 (by norm_num) (by norm_num) +
        rydbergTransition R 5 6 (by norm_num) (by norm_num) =
      rydbergTransition R 1 6 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 1 6 (by norm_num) (by norm_num) =
        (35 / 27 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 5 6 (by norm_num) (by norm_num) =
        (11 / 675 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨?_, ?_, ?_, hydrogen1S2STest_consistent⟩
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring

#check spec_s1002_pfund_series_cascade_and_1s_6s_ratios_matches_derived
assert_pure_kernel spec_s1002_pfund_series_cascade_and_1s_6s_ratios_matches_derived

/-- **`2S`-ionization complement (`R∞c - ν_Bohr(1S–2S) = R∞c / 4 = ν_Bohr(1S–2S) / 3`) and reduced-mass factor / relative recoil brackets match 1S–2S data.**
    Proves that `rydbergFrequency.value - rydbergPrediction_1s_2s = rydbergPrediction_1s_2s / 3 = 822460490062700`,
    brackets the reduced-mass factor `reducedMassPrediction_1s_2s / rydbergPrediction_1s_2s` in
    `(999455 / 10⁶, 999456 / 10⁶)`, and brackets the relative recoil shift
    `(rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s) / rydbergPrediction_1s_2s` in
    `(544 / 10⁶, 545 / 10⁶)` alongside `hydrogen1S2STest_consistent`. -/
theorem spec_s1002_rydberg_ionization_vs_1s_2s_ratio_and_recoil_fraction_bounds_matches_derived :
    rydbergFrequency.value - rydbergPrediction_1s_2s = rydbergPrediction_1s_2s / 3 ∧
    rydbergFrequency.value - rydbergPrediction_1s_2s = 822460490062700 ∧
    (999455 / 10 ^ 6 : ℚ) < reducedMassPrediction_1s_2s / rydbergPrediction_1s_2s ∧
    reducedMassPrediction_1s_2s / rydbergPrediction_1s_2s < 999456 / 10 ^ 6 ∧
    (544 / 10 ^ 6 : ℚ) <
      (rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s) / rydbergPrediction_1s_2s ∧
    (rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s) / rydbergPrediction_1s_2s <
      545 / 10 ^ 6 ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨by unfold rydbergPrediction_1s_2s; ring,
          by unfold rydbergPrediction_1s_2s; norm_num [rydbergFrequency],
          by unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s;
             norm_num [rydbergFrequency, proton_electron_mass_ratio],
          by unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s;
             norm_num [rydbergFrequency, proton_electron_mass_ratio],
          by unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s;
             norm_num [rydbergFrequency, proton_electron_mass_ratio],
          by unfold reducedMassPrediction_1s_2s rydbergPrediction_1s_2s;
             norm_num [rydbergFrequency, proton_electron_mass_ratio],
          hydrogen1S2STest_consistent⟩

#check spec_s1002_rydberg_ionization_vs_1s_2s_ratio_and_recoil_fraction_bounds_matches_derived
assert_pure_kernel spec_s1002_rydberg_ionization_vs_1s_2s_ratio_and_recoil_fraction_bounds_matches_derived

/-- **Six-step Ritz-Rydberg cascade (`1→2→3→4→5→6→7`) and `1S–7S` / Humphreys-alpha `6S–7S` transition ratios (`64 / 49` and `13 / 1323`) match Bohr spectroscopy.**
    Proves that for any Rydberg scale `R`, the Lyman-alpha (`1→2`), Balmer-alpha (`2→3`),
    Paschen-alpha (`3→4`), Brackett-alpha (`4→5`), Pfund-alpha (`5→6`), and Humphreys-alpha (`6→7`)
    transitions sum to the `1→7` transition (`48 / 49`), and that
    `rydbergTransition R 1 7 = (64 / 49) * rydbergTransition R 1 2` while
    `rydbergTransition R 6 7 = (13 / 1323) * rydbergTransition R 1 2`, conjoined with
    `TestablePrediction.isConsistent (alpha := Hydrogen1S2STest)`. -/
theorem spec_s1006_humphreys_series_cascade_and_1s_7s_ratios_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 1 2 (by norm_num) (by norm_num) +
        rydbergTransition R 2 3 (by norm_num) (by norm_num) +
        rydbergTransition R 3 4 (by norm_num) (by norm_num) +
        rydbergTransition R 4 5 (by norm_num) (by norm_num) +
        rydbergTransition R 5 6 (by norm_num) (by norm_num) +
        rydbergTransition R 6 7 (by norm_num) (by norm_num) =
      rydbergTransition R 1 7 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 1 7 (by norm_num) (by norm_num) =
        (64 / 49 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 6 7 (by norm_num) (by norm_num) =
        (13 / 1323 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨?_, ?_, ?_, hydrogen1S2STest_consistent⟩
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring

#check spec_s1006_humphreys_series_cascade_and_1s_7s_ratios_matches_derived
assert_pure_kernel spec_s1006_humphreys_series_cascade_and_1s_7s_ratios_matches_derived

/-- **Bohr `1S–2S` overshoot (`1320057001082 Hz`), ionization-to-`1S–2S` ratio (`4 / 3`), and total two-sided 1σ window slack (`1499999999978 Hz`) match 1S–2S spectroscopy.**
    Pins the exact overshoot of the infinite-mass Bohr prediction over `hydrogen_1s_2s.value`
    (`rydbergPrediction_1s_2s - hydrogen_1s_2s.value = 1320057001082 Hz`), proves
    `rydbergFrequency.value / rydbergPrediction_1s_2s = 4 / 3`, and evaluates the total two-sided
    1σ interior slack of `hydrogen_1s_2s` inside `[2.466 × 10¹⁵, 2.4675 × 10¹⁵] Hz` at
    `1499999999978 Hz` alongside `hydrogen1S2STest_consistent`. -/
theorem spec_s1006_hydrogen_1s2s_window_slack_sum_and_bohr_excess_matches_derived :
    rydbergPrediction_1s_2s - hydrogen_1s_2s.value = 1320057001082 ∧
    rydbergFrequency.value / rydbergPrediction_1s_2s = 4 / 3 ∧
    ((hydrogen_1s_2s.value - hydrogen_1s_2s.uncertainty) - 2466000000000000) +
      (2467500000000000 - (hydrogen_1s_2s.value + hydrogen_1s_2s.uncertainty)) =
      1499999999978 ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨by unfold rydbergPrediction_1s_2s; norm_num [rydbergFrequency, hydrogen_1s_2s],
          by unfold rydbergPrediction_1s_2s; norm_num [rydbergFrequency],
          by norm_num [hydrogen_1s_2s],
          hydrogen1S2STest_consistent⟩

#check spec_s1006_hydrogen_1s2s_window_slack_sum_and_bohr_excess_matches_derived
assert_pure_kernel spec_s1006_hydrogen_1s2s_window_slack_sum_and_bohr_excess_matches_derived

/-- **Seven-step Ritz-Rydberg cascade (`1→2→3→4→5→6→7→8`) and `1S–8S` / `7S–8S` transition ratios (`21 / 16` and `5 / 784`) match Bohr spectroscopy.**
    Proves that for any Rydberg scale `R`, the consecutive Bohr transitions from `n = 1` through
    `n = 8` sum to `rydbergTransition R 1 8` (`63 / 64`), and that
    `rydbergTransition R 1 8 = (21 / 16) * rydbergTransition R 1 2` while
    `rydbergTransition R 7 8 = (5 / 784) * rydbergTransition R 1 2`, conjoined with
    `TestablePrediction.isConsistent (alpha := Hydrogen1S2STest)`. -/
theorem spec_s1010_cascade_1s_8s_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 1 2 (by norm_num) (by norm_num) +
        rydbergTransition R 2 3 (by norm_num) (by norm_num) +
        rydbergTransition R 3 4 (by norm_num) (by norm_num) +
        rydbergTransition R 4 5 (by norm_num) (by norm_num) +
        rydbergTransition R 5 6 (by norm_num) (by norm_num) +
        rydbergTransition R 6 7 (by norm_num) (by norm_num) +
        rydbergTransition R 7 8 (by norm_num) (by norm_num) =
      rydbergTransition R 1 8 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 1 8 (by norm_num) (by norm_num) =
        (21 / 16 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 7 8 (by norm_num) (by norm_num) =
        (5 / 784 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨?_, ?_, ?_, hydrogen1S2STest_consistent⟩
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring

#check spec_s1010_cascade_1s_8s_matches_derived
assert_pure_kernel spec_s1010_cascade_1s_8s_matches_derived

/-- **`Hydrogen1S2STest` `[2465, 2468]` THz 1σ interior margins (`1061413187007 Hz` and `1938586812971 Hz`), total slack (`2999999999978 Hz`), and `4 ×` `2S`-ionization identity match 1S–2S spectroscopy.**
    Pins the lower (`1061413187007 Hz`) and upper (`1938586812971 Hz`) 1σ interior slacks of
    `hydrogen_1s_2s` inside `[2465 THz, 2468 THz]` and their sum (`2999999999978 Hz`), and proves
    `rydbergFrequency.value = 4 * (rydbergFrequency.value - rydbergPrediction_1s_2s)` alongside
    `hydrogen1S2STest_consistent`. -/
theorem spec_s1010_window_margins_matches_derived :
    (hydrogen_1s_2s.value - hydrogen_1s_2s.uncertainty) - 2465000000000000 = 1061413187007 ∧
    2468000000000000 - (hydrogen_1s_2s.value + hydrogen_1s_2s.uncertainty) = 1938586812971 ∧
    ((hydrogen_1s_2s.value - hydrogen_1s_2s.uncertainty) - 2465000000000000) +
      (2468000000000000 - (hydrogen_1s_2s.value + hydrogen_1s_2s.uncertainty)) =
      2999999999978 ∧
    rydbergFrequency.value = 4 * (rydbergFrequency.value - rydbergPrediction_1s_2s) ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S2STest) := by
  refine ⟨by norm_num [hydrogen_1s_2s],
          by norm_num [hydrogen_1s_2s],
          by norm_num [hydrogen_1s_2s],
          by unfold rydbergPrediction_1s_2s; ring,
          hydrogen1S2STest_consistent⟩

#check spec_s1010_window_margins_matches_derived
assert_pure_kernel spec_s1010_window_margins_matches_derived

end PhysProof
