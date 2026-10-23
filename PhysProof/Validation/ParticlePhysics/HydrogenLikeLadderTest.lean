/- @dashboard
id: hydrogen_like_ladder_test
label: Hydrogen-like Ladder — 1S–3S/1S–2S ratio, 1S Lamb shift, muonium and positronium vs the derived Bohr prediction
domain: particle_physics
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, hydrogen_spectrum_test, spectral_test
witness_level: intended
desc: Four hydrogen-like data meet the repo's own Rydberg ladder. (1) The Grinin 2020 hydrogen 1S–3S frequency divided by the repo's Matveev 2013 1S–2S record tests a constants-free identity of rydbergTransition — ν(1S–3S)/ν(1S–2S) = (1 − 1/9)/(1 − 1/4) = 32/27 for every Rydberg constant and every reduced-mass factor — at a fine-structure tolerance 3e-6; the same ratio at 1e-6 is REFUTED, because the measured deviation 1.31e-6 is the Dirac α²/48 term (kernel-bracketed) plus a 2e-7 Lamb remainder. The absolute 1S–3S frequency passes the reduced-mass Bohr band at bohrTolerance and refutes the infinite-mass model. (2) The Berkeland–Hinds–Boshier 1995 1S Lamb shift lies inside the kernel residual of hydrogen_ionization_dirac_sandwich — the (3e-5, 3.5e-5) eV gap between the Dirac rung and the NIST ionization energy, converted through the SI-exact e/h to (7253.97, 8462.96) MHz — the first Lamb-shift node whose band is a theorem of the library. (3) The Meyer 2000 muonium 1S–2S interval lies within 2e-5 of rydbergPrediction_1s_2s scaled by m_μ/(m_μ + m_e) from the repo's own muon_mass_mev and electron_mass_mev; the +9.4e-6 residual is the uncomputed level-dependent Dirac + Lamb part, kernel-bracketed to the same (9e-6, 1e-5) window as hydrogen's. (4) The Fee 1993 positronium 1³S₁–2³S₁ interval versus the naive (3/8)R∞c prediction is REFUTED at the hydrogen tolerance 3e-5 and passes at 1e-4 — the kernel-checked statement that positronium's O(α²) structure (relativistic, recoil, virtual annihilation) exceeds hydrogen's.
relevance: SpectralTest proves the 1S–2S fraction 3/4 and HydrogenSpectrumTest the reduced-mass ladder against NIST; neither reaches a second hydrogen level, a second lepton, or the Lamb shift the sandwich names in prose. This file closes those three gaps with primary data: the 32/27 ratio is a test of the n⁻² law alone (every constant cancels, so nothing is asserted but the tolerance), the Lamb-shift band is derived rather than typed, and the two exotic atoms are the cleanest tests of the reduced-mass factor — muonium with no nuclear structure at all, positronium with μ = m_e/2 exactly. The refutations are the physics: a 1e-6 ratio band and a 3e-5 positronium band both FAIL, so the bands that pass are shown to be physics-sized, not slack. Domain particle_physics gains five benchmarks, four of them primary data.
diffRationale: Five Measurement records (four transcribed data plus their ratio with conservatively propagated uncertainty, locked to the two source records), five TestablePrediction instances with consistency proofs, seven matches_derived locks (the constants-free ratio identity, the rival band edges as exact rationals of 32/27 and of the Bohr predictions, the sandwich residual through e/h, the 1S–3S, muonium and positronium predictions) plus three literal-band locks, five refutations with modus-tollens wrappers, and residual brackets at datum precision — all closed by norm_num and field_simp over ℚ. Zero sorrys; every theorem is pure-kernel guarded.
ref: Grinin et al., Science 370, 1061 (2020); Berkeland, Hinds & Boshier, PRL 75, 2470 (1995); Meyer et al., PRL 84, 1136 (2000); Fee et al., PRL 70, 1397 (1993); Matveev et al., PRL 110, 230801 (2013)
url: https://doi.org/10.1126/science.abc7776
links:
  - Grinin et al. 2020: Two-photon frequency comb spectroscopy of atomic hydrogen | https://doi.org/10.1126/science.abc7776 | paper
  - Berkeland, Hinds & Boshier 1995: Precise Optical Measurement of Lamb Shifts in Atomic Hydrogen | https://doi.org/10.1103/PhysRevLett.75.2470 | paper
  - Meyer et al. 2000: Measurement of the 1s-2s Energy Interval in Muonium | https://doi.org/10.1103/PhysRevLett.84.1136 | paper
  - Fee et al. 1993: Measurement of the positronium 1³S₁–2³S₁ interval by continuous-wave two-photon excitation | https://doi.org/10.1103/PhysRevLett.70.1397 | paper
  - Matveev et al. 2013: Precision Measurement of the Hydrogen 1S-2S Frequency via a 920-km Fiber Link | https://doi.org/10.1103/PhysRevLett.110.230801 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- @experiment
- name: hydrogen_1s_3s_grinin2020
  display_name: "Hydrogen 1S-3S two-photon transition frequency (Grinin 2020)"
  lean_def: hydrogen_1s_3s_grinin2020
  value: 2922743278665790
  uncertainty: 720
  unit: "Hz"
  theory_bound: "[2922624600000000, 2922799800000000]"
  theory_bound_name: "hydrogen1S3SReducedMassTest_consistent — reduced-mass Bohr (8/9)·R∞c·μ/m_e (hydrogen_1s_3s_reducedMass_matches_derived) at bohrTolerance 3e-5, band locked by hydrogen_1s_3s_band_lock; the infinite-mass Bohr model at the same tolerance is refuted by hydrogen_1s_3s_infiniteMass_bohr_falsified"
  pass: true
  reference: "Grinin et al., Science 370, 1061-1066 (2020)"
  doi: "10.1126/science.abc7776"
  year: 2020
  lab: "MPQ Garching"
  witness_level: intended
- name: hydrogen_ladder_ratio_1s3s_1s2s
  display_name: "Hydrogen 1S-3S / 1S-2S frequency ratio (Grinin 2020 / Matveev 2013)"
  lean_def: hydrogen_ladder_ratio_1s3s_1s2s
  value: 1.18518673664683
  uncertainty: 1.0e-12
  unit: "dimensionless (ratio of two frequencies)"
  theory_bound: "[1.1851817, 1.1851887]"
  theory_bound_name: "hydrogenLadderRatioTest_consistent — the constants-free Rydberg ladder ratio 32/27 (ladder_ratio_1s3s_over_1s2s_matches_derived) at fine-structure tolerance 3e-6, literal band locked inside 32/27·(1 ± 3e-6) by ladder_band_lock; the same ratio at 1e-6 is refuted by ladder_ratio_not_consistent_at_1e6"
  pass: true
  reference: "Grinin et al., Science 370, 1061 (2020) divided by Matveev et al., Phys. Rev. Lett. 110, 230801 (2013)"
  doi: "10.1126/science.abc7776"
  year: 2020
  lab: "MPQ Garching (both frequencies)"
  witness_level: intended
- name: hydrogen_lamb_1s_berkeland1995
  display_name: "Hydrogen 1S Lamb shift, optical (Berkeland, Hinds & Boshier 1995)"
  lean_def: hydrogen_lamb_1s_berkeland1995
  value: 8172.827
  uncertainty: 0.051
  unit: "MHz"
  theory_bound: "[7253.96, 8462.97]"
  theory_bound_name: "hydrogenLamb1STest_consistent — the kernel residual E_Dirac − E_NIST of hydrogen_ionization_dirac_sandwich, (3e-5, 3.5e-5) eV, through the SI-exact e/h to MHz (lamb_1s_band_matches_derived, lamb_residual_MHz_in_sandwich_band); outer 0.01 MHz rounding of the derived edges"
  pass: true
  reference: "Berkeland, Hinds & Boshier, Phys. Rev. Lett. 75, 2470 (1995)"
  doi: "10.1103/PhysRevLett.75.2470"
  year: 1995
  lab: "Yale"
  witness_level: intended
- name: muonium_1s_2s_meyer2000
  display_name: "Muonium 1S-2S interval, Doppler-free two-photon (Meyer 2000)"
  lean_def: muonium_1s_2s_meyer2000
  value: 2455528941000000
  uncertainty: 9800000
  unit: "Hz"
  theory_bound: "[2455456800000000, 2455554900000000]"
  theory_bound_name: "muoniumReducedMassTest_consistent — rydbergPrediction_1s_2s × m_μ/(m_μ + m_e) from muon_mass_mev and electron_mass_mev (muoniumPrediction_1s_2s_matches_derived) at tolerance 2e-5, band locked by muonium_band_lock; the infinite-mass Bohr model is refuted by muonium_infiniteMass_bohr_falsified"
  pass: true
  reference: "Meyer et al., Phys. Rev. Lett. 84, 1136 (2000)"
  doi: "10.1103/PhysRevLett.84.1136"
  year: 2000
  lab: "RAL (ISIS) / Heidelberg / Yale collaboration"
  witness_level: intended
- name: positronium_1s_2s_fee1993
  display_name: "Positronium 1³S₁-2³S₁ interval, cw two-photon (Fee 1993)"
  lean_def: positronium_1s_2s_fee1993
  value: 1233607216400000
  uncertainty: 3200000
  unit: "Hz"
  theory_bound: "[1233567366020540.595, 1233814104167559.405]"
  theory_bound_name: "positroniumBohrTest_consistent — the naive (3/8)·R∞c prediction (positroniumPrediction_1s_2s_matches_derived) at a positronium tolerance 1e-4, edges exact (positronium_band_edges_matches_derived); at the hydrogen tolerance 3e-5 the same prediction is REFUTED by positronium_naive_not_consistent_at_3e5"
  pass: true
  reference: "Fee et al., Phys. Rev. Lett. 70, 1397 (1993)"
  doi: "10.1103/PhysRevLett.70.1397"
  year: 1993
  lab: "Bell Labs / University of Michigan"
  witness_level: intended
-/

/- NARRATIVE
This file takes the repo's hydrogen ladder — the Rydberg transition formula of
SpectralTest, the reduced-mass factor and the Dirac sandwich of HydrogenSpectrumTest,
the CODATA/PDG masses of ParticleZooTest — and meets it with four primary data it had
never seen: the hydrogen 1S–3S frequency (Grinin 2020), the hydrogen 1S Lamb shift
(Berkeland, Hinds and Boshier 1995), the muonium 1S–2S interval (Meyer 2000) and the
positronium 1³S₁–2³S₁ interval (Fee 1993). The ratio of the 1S–3S frequency to the
repo's existing 1S–2S record tests an identity in which every physical constant
cancels: for any Rydberg constant and any reduced-mass factor, rydbergTransition gives
ν(1S–3S)/ν(1S–2S) = 32/27 exactly. The measured ratio agrees to 1.31 parts per million
and the file proves both that it lies inside a 3e-6 band around 32/27 and that it lies
OUTSIDE a 1e-6 band — the deviation is the Dirac α²/48 fine-structure term, kernel-
bracketed from the CODATA α, plus a 2e-7 remainder of Lamb-shift size that is named but
not derived. The 1S Lamb shift is tested against a band that is a theorem rather than a
literal: the sandwich theorem brackets the gap between the Dirac rung and the NIST
ionization energy at (3e-5, 3.5e-5) eV, and that gap, converted through the SI-exact
e/h, is (7253.97, 8462.96) MHz; the datum sits inside, 25 MHz above the exact kernel
residual (recoil and higher-order bookkeeping absent from the sandwich). Muonium is
predicted from rydbergPrediction_1s_2s and the repo's own muon-to-electron mass ratio;
the datum lies within 2e-5, its +9.4e-6 residual being the uncomputed level-dependent
QED part, kernel-shown to sit in the same (9e-6, 1e-5) window as hydrogen's. Positronium
is predicted from the same transition formula with R∞c/2 (μ = m_e/2 exactly, so no new
literal); the datum fails the hydrogen tolerance 3e-5 and passes 1e-4, which is the
kernel-checked statement that positronium's O(α²) corrections exceed hydrogen's.
Nothing here derives a QED correction; the bands are the Bohr ladder at stated
tolerances, the residuals are bracketed at datum precision, and the two refutations show
the passing tolerances are physics-sized. Zero sorrys; every theorem is pure-kernel.
-/

/- PLAIN
Think of a xylophone whose bars are cut by one rule — the n-th bar rings at a pitch that falls off as one over n squared. The rule fixes the ratio of any two intervals before you know what the xylophone is made of, so the 1S–3S interval divided by the 1S–2S interval has to be 32/27 whether the instrument is hydrogen, a heavier or lighter version of it, or anything else that obeys the rule. This file takes the two sharpest pitch measurements ever made on hydrogen, divides them, and checks the fraction: it is 32/27 to about one part in a million, and the file also proves it is NOT 32/27 to one part in a million — the tiny miss is the relativistic warp of the bars, which the file sizes from the fine-structure constant. Then it plays the same rule on two exotic xylophones: one whose heavy end is a muon (the pitch lands where the rule says, to twenty parts per million) and one whose two ends weigh the same, positronium (the simple rule misses by seventy parts per million — the file proves the miss and proves it is still inside a looser band, which is the physics). Finally it checks that the Lamb shift, the small extra lift of the lowest bar that the older relativistic rule cannot produce, is exactly the size of the gap the earlier file had measured between the relativistic rung and the real one.
confidence: 78
breaks: The xylophone image treats the corrections as a warp of fixed bars; physically the ratio test is exact only at Bohr level and the α²/48 term is quoted from the Dirac expansion and merely evaluated here, not derived; the Lamb-shift band is a bracket on a residual, not a computation of the shift; and the positronium miss is attributed to known O(α²) structure by citation, not by proof.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="66" x2="12" y2="10" stroke="var(--text2)"/>
  <line x1="12" y1="62" x2="34" y2="62" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="12" y1="31" x2="34" y2="31" stroke="var(--green)" stroke-width="2"/>
  <line x1="12" y1="22" x2="34" y2="22" stroke="var(--green)"/>
  <line x1="16" y1="60" x2="16" y2="33" stroke="var(--text2)"/>
  <line x1="24" y1="60" x2="24" y2="24" stroke="var(--text2)"/>
  <text x="38" y="46" font-size="8" fill="var(--text2)" stroke="none">32/27</text>
  <line x1="56" y1="66" x2="56" y2="10" stroke="var(--text2)"/>
  <line x1="56" y1="62" x2="74" y2="62" stroke="var(--amber)" stroke-width="2.4"/>
  <line x1="56" y1="29" x2="74" y2="29" stroke="var(--amber)" stroke-width="2"/>
  <line x1="56" y1="60" x2="74" y2="60" stroke="var(--green)" stroke-dasharray="2 2"/>
  <circle cx="65" cy="44" r="2.4" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
PAPER: Grinin, Matveev, Yost, Maisenbacher, Wirthl, Pohl, Hänsch & Udem, "Two-photon frequency comb spectroscopy of atomic hydrogen", Science 370, 1061-1066 (2020)
  url: https://doi.org/10.1126/science.abc7776
  doi: 10.1126/science.abc7776
  "Hydrogen 1S-3S two-photon frequency 2 922 743 278 665.79(72) kHz"

PAPER: Berkeland, Hinds & Boshier, "Precise Optical Measurement of Lamb Shifts in Atomic Hydrogen", Phys. Rev. Lett. 75, 2470 (1995)
  url: https://doi.org/10.1103/PhysRevLett.75.2470
  doi: 10.1103/PhysRevLett.75.2470
  "1S Lamb shift 8 172 827(51) kHz from the 1S-2S / 2S-4P frequency comparison"

PAPER: Meyer et al., "Measurement of the 1s-2s Energy Interval in Muonium", Phys. Rev. Lett. 84, 1136 (2000)
  url: https://doi.org/10.1103/PhysRevLett.84.1136
  doi: 10.1103/PhysRevLett.84.1136
  "Muonium 1S-2S interval 2 455 528 941.0(9.8) MHz, Doppler-free two-photon excitation"

PAPER: Fee, Chu, Mills, Chichester, Zuckerman, Shaw & Danzmann, "Measurement of the positronium 1³S₁-2³S₁ interval by continuous-wave two-photon excitation", Phys. Rev. Lett. 70, 1397 (1993)
  url: https://doi.org/10.1103/PhysRevLett.70.1397
  doi: 10.1103/PhysRevLett.70.1397
  "Positronium 1³S₁-2³S₁ interval 1 233 607 216.4(3.2) MHz"

PAPER: Matveev et al., "Precision Measurement of the Hydrogen 1S-2S Frequency via a 920-km Fiber Link", Phys. Rev. Lett. 110, 230801 (2013)
  url: https://doi.org/10.1103/PhysRevLett.110.230801
  doi: 10.1103/PhysRevLett.110.230801
  "Hydrogen 1S-2S frequency 2 466 061 413 187 018(11) Hz — the denominator of the ladder ratio (repo record hydrogen_1s_2s)"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Validation.ParticlePhysics.SpectralTest
import PhysProof.Validation.ParticlePhysics.HydrogenSpectrumTest
import PhysProof.Validation.ParticleZooTest
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard / @experiment YAML blocks above carry long prose lines (session 269).
set_option linter.style.longLine false
namespace PhysProof

/-! # The hydrogen-like ladder — four primary data against the repo's Rydberg chain (session 921)

`SpectralTest` proves `ν(1S–2S) = ¾·R` for every n⁻² ladder and tests it on Matveev 2013;
`HydrogenSpectrumTest` builds the reduced-mass factor `μ/m_e = m_p/(m_p + m_e)` and
sandwiches the NIST ionization energy between the reduced-mass Bohr rung and the Dirac
`α²/4` rung, naming the `3.4×10⁻⁵ eV` residual "the 1S Lamb shift" in prose. This file
lands the data those theorems were pointing at.

1. **The constants-free ratio.** `rydbergTransition R 1 3 / rydbergTransition R 1 2 = 32/27`
   for every `R ≠ 0` (`ladder_ratio_1s3s_over_1s2s_matches_derived`), and the reduced-mass
   factor cancels too (`ladder_ratio_reduced_mass_cancels`). The Grinin 2020 1S–3S frequency
   divided by the repo's `hydrogen_1s_2s` is `1.185 186 737`, against `32/27 = 1.185 185 185`:
   a relative deviation of `1.309×10⁻⁶`. The ratio passes the band `32/27·(1 ± 3×10⁻⁶)`
   and FAILS `32/27·(1 ± 10⁻⁶)` (`ladder_ratio_not_consistent_at_1e6`); the deviation is
   kernel-bracketed to `(1.30, 1.32)×10⁻⁶`, the Dirac S-state expansion's leading ratio
   correction `α²/48` to `(1.10, 1.12)×10⁻⁶`, and their difference — the Lamb-shift part —
   to `(1.8, 2.2)×10⁻⁷` (`ladder_ratio_fine_structure_resolved`). The `α²/48` formula is
   cited (Dirac: `E_n ≈ −(R/n²)(1 + (α²/n²)(n − ¾))` for S states, hence
   `ν₁₃/ν₁₂ = (32/27)(1 + α²/4)/(1 + 11α²/48)`); only its evaluation is kernel-checked.
   The absolute 1S–3S frequency also passes the reduced-mass Bohr band at `bohrTolerance`
   and refutes the infinite-mass model (`hydrogen_1s_3s_infiniteMass_bohr_falsified`).
2. **The 1S Lamb shift inside the sandwich.** Conjuncts 5–6 of
   `hydrogen_ionization_dirac_sandwich` give `3×10⁻⁵ eV < E_Dirac − E_NIST < 3.5×10⁻⁵ eV`;
   through the SI-exact `e/h` that is `(7253.97, 8462.96) MHz`
   (`lamb_1s_band_matches_derived`, `lamb_residual_MHz_in_sandwich_band` — the latter USES
   the sandwich theorem, not just its literals). Berkeland–Hinds–Boshier 1995 measure
   `8172.827 ± 0.051 MHz`: inside. The exact kernel residual is `8147.75 MHz`, `25.08 MHz`
   below the datum (`lamb_1s_residual_brackets`) — recoil, `α⁴` and hyperfine-centroid
   bookkeeping that the sandwich does not carry. The band is therefore a genuine bracket,
   and it must NOT be tightened past `±30 MHz` without adding those terms.
3. **Muonium.** `muoniumPrediction_1s_2s = rydbergPrediction_1s_2s · m_μ/(m_μ + m_e)` from
   the repo's `muon_mass_mev` and `electron_mass_mev` (`m_μ/m_e = 206.768 2827`, matching
   the CODATA-2022 ratio `206.768 2827(46)` as recorded in the session-921 ledger) is
   `2 455 505 829.508 MHz`; Meyer 2000 measure `2 455 528 941.0 ± 9.8 MHz`, `+9.41×10⁻⁶`
   above it, inside the `2×10⁻⁵` band. The residual is the level-dependent Dirac + Lamb part
   the Bohr formula omits; it is kernel-bracketed to `(9, 10)×10⁻⁶` and so is hydrogen's
   (`+9.32×10⁻⁶`, from `reducedMassPrediction_1s_2s`) — the same number for two leptonic
   nuclei (`muonium_residual_bracket`). Infinite-mass Bohr misses by `4.8×10⁻³` and is
   refuted (`muonium_infiniteMass_bohr_falsified`).
4. **Positronium.** `μ = m_e/2` exactly, so the Bohr prediction is
   `rydbergTransition (R∞c/2) 1 2 = (3/8)·R∞c = 1 233 690 735.094 MHz` with no new literal.
   Fee 1993 measure `1 233 607 216.4 ± 3.2 MHz`, `−6.77×10⁻⁵` relative: REFUTED at the
   hydrogen tolerance `3×10⁻⁵` (`positronium_naive_not_consistent_at_3e5`, a `1.5×10⁴σ`
   miss) and consistent at `10⁻⁴` (`positroniumBohrTest_consistent`). The refutation is the
   physics: positronium's `O(α²)` structure — relativistic and recoil terms of the same
   order because the two masses are equal, plus the one-photon virtual annihilation of the
   triplet S states — is about twice hydrogen's and of opposite sign; it is cited, not
   derived, and the residual is bracketed to `(−7, −6)×10⁻⁵`.

## What is derived and what is asserted
Every lock is a rational identity or inequality closed by `norm_num` (or `field_simp` for
the ratio identity). The tolerances `3×10⁻⁶`, `10⁻⁶`, `bohrTolerance = 3×10⁻⁵`, `2×10⁻⁵`,
`10⁻⁴` are asserted; the band edges are exact rationals of the predictions wherever the
prediction is exact (the ratio bands, the positronium bands, the two infinite-mass bands)
and literal bands locked inside (consistency) or outside (refutation) the tolerance band
otherwise. The four data and the Matveev denominator are transcribed from the ledger. No
QED correction is derived here.

## Units
All transition frequencies are in Hz (the 1S–3S datum `2 922 743 278 665.79(72) kHz` is
`2 922 743 278 665 790 ± 720 Hz`; the muonium and positronium data in MHz are converted
exactly); the Lamb shift is in MHz, as in `LambShiftTest`; the ratio is dimensionless.
-/

/-! ## The four data, and the ratio -/

/-- Hydrogen 1S–3S two-photon transition frequency, frequency-comb spectroscopy:
    `2 922 743 278 665.79(72) kHz` (Grinin et al., Science 370, 1061, 2020), encoded in Hz. -/
def hydrogen_1s_3s_grinin2020 : Measurement where
  experimentName := "Hydrogen 1S-3S two-photon transition frequency (Grinin 2020)"
  source := "Grinin et al., Science 370, 1061-1066 (2020)"
  doi := "10.1126/science.abc7776"
  year := 2020
  value := 2922743278665790   -- Hz = 2 922 743 278 665.79 kHz
  uncertainty := 720           -- Hz = ± 0.72 kHz
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency

/-- The measured ladder ratio `ν(1S–3S)/ν(1S–2S)`: the Grinin 2020 numerator over the repo's
    Matveev 2013 denominator `hydrogen_1s_2s` (reused, not duplicated). The value is the
    EXACT quotient of the two recorded values, `2 922 743 278 665 790 / 2 466 061 413 187 018
    = 1.185 186 736 646 83…`; the YAML row carries its 15-significant-figure rounding.

    **Uncertainty, propagated conservatively.** The endpoint quotients
    `(ν₁₃ ± σ₁₃)/(ν₁₂ ∓ σ₁₂)` differ from the central quotient by `2.97×10⁻¹³` on each side
    (`σ₁₃/ν₁₂ + ν₁₃σ₁₂/ν₁₂² ≈ 2.92×10⁻¹³ + 5.3×10⁻¹⁵`); the recorded `10⁻¹²` covers both
    with a factor 3.4 to spare, which `hydrogen_ladder_ratio_uncertainty_conservative`
    kernel-checks. The two measurements are from the same laboratory and share systematics,
    so a quadrature combination would understate the error; the linear endpoint bound is the
    honest choice. -/
-- hygiene-ok: exact quotient of two transcribed data (both DOIs in `source`); the uncertainty
-- is a conservative linear propagation locked by `hydrogen_ladder_ratio_uncertainty_conservative`.
-- dimensionless-by-design: a ratio of two frequencies — Hz cancels exactly, so the record is a
-- genuine pure number (the prose names "frequency" only to say what was divided).
def hydrogen_ladder_ratio_1s3s_1s2s : Measurement where
  experimentName := "Hydrogen 1S-3S / 1S-2S frequency ratio (Grinin 2020 / Matveev 2013)"
  source := "Grinin et al., Science 370, 1061 (2020) divided by Matveev et al., Phys. Rev. Lett. 110, 230801 (2013)"
  doi := "10.1126/science.abc7776"
  year := 2020
  value := 2922743278665790 / 2466061413187018   -- exact quotient of the two Hz records
  uncertainty := 1 / 10 ^ 12                     -- conservative; exact propagation gives 2.97e-13
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Hydrogen 1S Lamb shift from optical spectroscopy (1S–2S against 2S–4P):
    `8 172 827(51) kHz` (Berkeland, Hinds & Boshier, PRL 75, 2470, 1995), encoded in MHz.
    Sibling determination: Weitz et al., PRA 52, 2664 (1995), `8172.874(60) MHz`, `0.6σ` away. -/
def hydrogen_lamb_1s_berkeland1995 : Measurement where
  experimentName := "Hydrogen 1S Lamb shift, optical (Berkeland, Hinds & Boshier 1995)"
  source := "Berkeland, Hinds & Boshier, Phys. Rev. Lett. 75, 2470 (1995)"
  doi := "10.1103/PhysRevLett.75.2470"
  year := 1995
  value := 8172827 / 1000    -- 8172.827 MHz
  uncertainty := 51 / 1000   -- ± 0.051 MHz
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency

/-- Muonium (μ⁺e⁻) 1S–2S interval by Doppler-free two-photon excitation:
    `2 455 528 941.0(9.8) MHz` (Meyer et al., PRL 84, 1136, 2000), encoded in Hz. -/
def muonium_1s_2s_meyer2000 : Measurement where
  experimentName := "Muonium 1S-2S interval, Doppler-free two-photon (Meyer 2000)"
  source := "Meyer et al., Phys. Rev. Lett. 84, 1136 (2000)"
  doi := "10.1103/PhysRevLett.84.1136"
  year := 2000
  value := 2455528941000000   -- Hz = 2 455 528 941.0 MHz
  uncertainty := 9800000       -- Hz = ± 9.8 MHz
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency

/-- Positronium (e⁺e⁻) `1³S₁–2³S₁` interval by continuous-wave two-photon excitation:
    `1 233 607 216.4(3.2) MHz` (Fee et al., PRL 70, 1397, 1993), encoded in Hz. -/
def positronium_1s_2s_fee1993 : Measurement where
  experimentName := "Positronium 1³S₁-2³S₁ interval, cw two-photon (Fee 1993)"
  source := "Fee et al., Phys. Rev. Lett. 70, 1397 (1993)"
  doi := "10.1103/PhysRevLett.70.1397"
  year := 1993
  value := 1233607216400000   -- Hz = 1 233 607 216.4 MHz
  uncertainty := 3200000       -- Hz = ± 3.2 MHz
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency

/-- Dimension locks: the four frequencies are frequencies and the ratio is dimensionless,
    so a unit slip in any record is kernel-caught. -/
theorem hydrogen_like_ladder_dimensions :
    hydrogen_1s_3s_grinin2020.dimension = Dimension.frequency ∧
    hydrogen_lamb_1s_berkeland1995.dimension = Dimension.frequency ∧
    muonium_1s_2s_meyer2000.dimension = Dimension.frequency ∧
    positronium_1s_2s_fee1993.dimension = Dimension.frequency ∧
    hydrogen_ladder_ratio_1s3s_1s2s.dimension = Dimension.dimensionless :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## (1) The constants-free ladder ratio -/

/-- **Lock:** the ratio record IS the quotient of the two source records. -/
-- dimensionless-by-design: relates the dimensionless ratio record to the two frequency records
-- it is the quotient of; Hz/Hz cancels, so the comparison is homogeneous.
theorem hydrogen_ladder_ratio_is_quotient :
    hydrogen_ladder_ratio_1s3s_1s2s.value =
      hydrogen_1s_3s_grinin2020.value / hydrogen_1s_2s.value := by
  simp only [hydrogen_ladder_ratio_1s3s_1s2s, hydrogen_1s_3s_grinin2020, hydrogen_1s_2s]

/-- **The recorded `10⁻¹²` is a conservative propagation.** The largest and smallest
    quotients of the two measurement intervals, `(ν₁₃ + σ₁₃)/(ν₁₂ − σ₁₂)` and
    `(ν₁₃ − σ₁₃)/(ν₁₂ + σ₁₂)`, lie inside the ratio record's own interval. -/
-- dimensionless-by-design: endpoint quotients of two frequency records against the
-- dimensionless ratio record; Hz/Hz cancels, so the comparison is homogeneous.
theorem hydrogen_ladder_ratio_uncertainty_conservative :
    (hydrogen_1s_3s_grinin2020.value + hydrogen_1s_3s_grinin2020.uncertainty) /
        (hydrogen_1s_2s.value - hydrogen_1s_2s.uncertainty)
      ≤ hydrogen_ladder_ratio_1s3s_1s2s.value + hydrogen_ladder_ratio_1s3s_1s2s.uncertainty ∧
    hydrogen_ladder_ratio_1s3s_1s2s.value - hydrogen_ladder_ratio_1s3s_1s2s.uncertainty
      ≤ (hydrogen_1s_3s_grinin2020.value - hydrogen_1s_3s_grinin2020.uncertainty) /
        (hydrogen_1s_2s.value + hydrogen_1s_2s.uncertainty) := by
  simp only [hydrogen_ladder_ratio_1s3s_1s2s, hydrogen_1s_3s_grinin2020, hydrogen_1s_2s]
  constructor <;> norm_num

/-- **The ladder ratio is an identity of `rydbergTransition` with every constant cancelled:**
    `ν(1S–3S)/ν(1S–2S) = (1 − 1/9)/(1 − 1/4) = 32/27` for every `R ≠ 0`. This is the
    `energy_ratio` / `transition_1s_2s_fraction` content of `SpectralTest` taken one rung
    higher; no Rydberg constant, no reduced mass, no physical input beyond the `n⁻²` law. -/
theorem ladder_ratio_1s3s_over_1s2s_matches_derived (R : ℚ) (hR : R ≠ 0) :
    rydbergTransition R 1 3 (by norm_num) (by norm_num) /
      rydbergTransition R 1 2 (by norm_num) (by norm_num) = 32 / 27 := by
  simp only [rydbergTransition]
  push_cast
  field_simp
  ring

/-- The bare arithmetic behind the identity: `(1 − 1/9)/(1 − 1/4) = 32/27`. -/
theorem ladder_ratio_arithmetic : ((1 : ℚ) - 1 / 9) / (1 - 1 / 4) = 32 / 27 := by norm_num

/-- **The reduced-mass factor cancels in the ratio.** Replacing `R` by `R·μ` for any
    `μ ≠ 0` (the reduced-mass factor, or any other overall rescaling of the ladder) leaves
    the ratio unchanged — which is why the ratio test asserts nothing but the tolerance. -/
theorem ladder_ratio_reduced_mass_cancels (R μ : ℚ) (hR : R ≠ 0) (hμ : μ ≠ 0) :
    rydbergTransition (R * μ) 1 3 (by norm_num) (by norm_num) /
      rydbergTransition (R * μ) 1 2 (by norm_num) (by norm_num) =
    rydbergTransition R 1 3 (by norm_num) (by norm_num) /
      rydbergTransition R 1 2 (by norm_num) (by norm_num) := by
  rw [ladder_ratio_1s3s_over_1s2s_matches_derived (R * μ) (mul_ne_zero hR hμ),
    ladder_ratio_1s3s_over_1s2s_matches_derived R hR]

/-- **Band lock (ratio, 3×10⁻⁶).** The literal band `[1.1851817, 1.1851887]` sits inside
    `32/27·(1 ± 3×10⁻⁶) = [1.185 181 630, 1.185 188 741]` and contains `32/27`. (The edges are
    literal decimals rather than the exact rationals `999997/843750`, `1000003/843750` so that
    the YAML row and the Lean band agree digit for digit; the inner rounding costs `1.2×10⁻⁷`
    of band on each side and makes the test strictly stronger.) -/
theorem ladder_band_lock :
    32 / 27 * (1 - 3 / 10 ^ 6) < (11851817 : ℚ) / 10000000 ∧
    (11851887 : ℚ) / 10000000 < 32 / 27 * (1 + 3 / 10 ^ 6) ∧
    (11851817 : ℚ) / 10000000 < 32 / 27 ∧
    (32 : ℚ) / 27 < 11851887 / 10000000 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- **Band-edge lock (10⁻⁶).** The exact rational edges of the rival (refuted) band are
    `32/27·(1 ∓ 10⁻⁶)`. -/
theorem ladder_rival_band_edges_matches_derived :
    (37037 : ℚ) / 31250 = 32 / 27 * (1 - 1 / 10 ^ 6) ∧
    (1000001 : ℚ) / 843750 = 32 / 27 * (1 + 1 / 10 ^ 6) := by
  constructor <;> norm_num

/-- Phantom type: the hydrogen 1S–3S / 1S–2S ratio against the constants-free `32/27`. -/
inductive HydrogenLadderRatioTest : Type

/-- The ladder ratio at fine-structure tolerance: `[1.1851817, 1.1851887]`, the literal band
    locked inside `32/27·(1 ± 3×10⁻⁶)` by `ladder_band_lock`. The tolerance is the size of the
    level-dependent `O(α²)` terms the `n⁻²` law omits (`α²/48 ≈ 1.1×10⁻⁶` leading). -/
-- slack-by-design: the band half-width 3.5e-6 is the MODEL's tolerance; the ratio datum is
-- precise to 1e-12, so the approach margin is ~6 decades by construction. The datum-
-- precision statements are `ladder_ratio_not_consistent_at_1e6` (the ratio is NOT 32/27 at
-- 1e-6) and `ladder_ratio_fine_structure_resolved` (the deviation bracketed to 2e-8).
noncomputable instance : TestablePrediction HydrogenLadderRatioTest where
  theoreticalBound := Set.Icc (11851817 / 10000000 : ℝ) (11851887 / 10000000)
  measurement := hydrogen_ladder_ratio_1s3s_1s2s

/-- **Could have failed, did not:** the measured ratio interval lies inside the band; the
    datum sits `1.31×10⁻⁶` above `32/27`, with `1.96×10⁻⁶` of band to spare above it. -/
theorem hydrogenLadderRatioTest_consistent :
    TestablePrediction.isConsistent (alpha := HydrogenLadderRatioTest) := by
  change hydrogen_ladder_ratio_1s3s_1s2s.consistentWith
    (Set.Icc (11851817 / 10000000 : ℝ) (11851887 / 10000000))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [hydrogen_ladder_ratio_1s3s_1s2s]

/-- **Refutation (10⁻⁶).** The pure `n⁻²` ratio `32/27`, granted a tolerance of one part per
    million, is inconsistent with the measured ratio: the datum's lower edge
    (`1.185 186 736 6`) exceeds the band's upper edge `32/27·(1 + 10⁻⁶) = 1.185 186 370 4`
    by `3.7×10⁻⁷`, about `4×10⁵σ`. The ratio of the two sharpest hydrogen frequencies
    resolves the Dirac fine structure. -/
theorem ladder_ratio_not_consistent_at_1e6 :
    ¬ hydrogen_ladder_ratio_1s3s_1s2s.consistentWith
      (Set.Icc (37037 / 31250 : ℝ) (1000001 / 843750)) := by
  intro hc
  have h := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp only [hydrogen_ladder_ratio_1s3s_1s2s] at h
  norm_num at h

/-- **Modus tollens.** Any theory `T` that entails the `32/27` ratio at one-part-per-million
    tolerance — a hydrogen with no level-dependent fine structure — is refuted by the
    Grinin/Matveev ratio. -/
theorem pure_n2_ladder_at_1e6_refuted (T : Prop)
    (hT : T → hydrogen_ladder_ratio_1s3s_1s2s.consistentWith
      (Set.Icc (37037 / 31250 : ℝ) (1000001 / 843750))) : ¬ T :=
  Measurement.falsifies hT ladder_ratio_not_consistent_at_1e6

/-- **The deviation is the Dirac `α²/48` term plus a Lamb-shift remainder — bracketed at
    datum precision.** Conjuncts 1–2: the measured relative deviation `ν₁₃/(ν₁₂·32/27) − 1`
    lies in `(1.30, 1.32)×10⁻⁶` (exact `1.3090×10⁻⁶`). Conjuncts 3–4: `α²/48` from the
    CODATA-2022 `α⁻¹` lies in `(1.10, 1.12)×10⁻⁶` (exact `1.1094×10⁻⁶`). Conjuncts 5–6: the
    difference lies in `(1.8, 2.2)×10⁻⁷` (exact `1.996×10⁻⁷`).

    **Derived vs cited.** The evaluation of `α²/48` is kernel-checked; that `α²/48` is the
    leading ratio correction is the Dirac S-state expansion
    `E_n ≈ −(R/n²)(1 + (α²/n²)(n − ¾))`, giving `ν₁₃ = (8/9)R(1 + α²/4)` and
    `ν₁₂ = R(¾ + 11α²/64)`, hence `ν₁₃/ν₁₂ = (32/27)(1 + α²/4)/(1 + 11α²/48) ≈ (32/27)(1 + α²/48)`
    — cited physics, not derived here. The `2×10⁻⁷` remainder is the Lamb-shift difference
    `(L₃ − L₁)/ν₁₃ − (L₂ − L₁)/ν₁₂ ≈ −2.690×10⁻⁶ + 2.890×10⁻⁶` (`L₁ ≈ 8172.8`, `L₂ ≈ 1045.0`,
    `L₃ ≈ 311.4 MHz`; cf. `LambShiftTest`), named, not encoded. -/
theorem ladder_ratio_fine_structure_resolved :
    (130 : ℚ) / 10 ^ 8 < hydrogen_ladder_ratio_1s3s_1s2s.value / (32 / 27) - 1 ∧
    hydrogen_ladder_ratio_1s3s_1s2s.value / (32 / 27) - 1 < 132 / 10 ^ 8 ∧
    (110 : ℚ) / 10 ^ 8 < 1 / (48 * alpha_inverse_codata2022.value ^ 2) ∧
    1 / (48 * alpha_inverse_codata2022.value ^ 2) < 112 / 10 ^ 8 ∧
    (18 : ℚ) / 10 ^ 8 < hydrogen_ladder_ratio_1s3s_1s2s.value / (32 / 27) - 1 -
      1 / (48 * alpha_inverse_codata2022.value ^ 2) ∧
    hydrogen_ladder_ratio_1s3s_1s2s.value / (32 / 27) - 1 -
      1 / (48 * alpha_inverse_codata2022.value ^ 2) < 22 / 10 ^ 8 := by
  simp only [hydrogen_ladder_ratio_1s3s_1s2s, alpha_inverse_codata2022]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> norm_num

/-! ## (1′) The absolute 1S–3S frequency against the reduced-mass Bohr ladder -/

/-- Reduced-mass Bohr 1S–3S prediction `rydbergTransition (R∞c·μ/m_e) 1 3 = (8/9)·R∞c·μ/m_e`
    in Hz, with `reducedMassFactor` from `HydrogenSpectrumTest`: `2 922 712 205 851 162 Hz`. -/
def hydrogen_1s_3s_reducedMass_Hz : ℚ :=
  rydbergTransition (rydbergFrequency.value * reducedMassFactor) 1 3 (by norm_num) (by norm_num)

/-- Infinite-mass Bohr 1S–3S prediction `(8/9)·R∞c = 2 924 303 964 667 377.8 Hz`. -/
def hydrogen_1s_3s_bohr_Hz : ℚ :=
  rydbergTransition rydbergFrequency.value 1 3 (by norm_num) (by norm_num)

/-- **Lock:** the reduced-mass 1S–3S prediction IS `(8/9)·R∞c·μ/m_e`, and it evaluates to
    `2 922 712 205 851.162 kHz` (bracketed to 1 kHz). -/
theorem hydrogen_1s_3s_reducedMass_matches_derived :
    hydrogen_1s_3s_reducedMass_Hz = 8 / 9 * rydbergFrequency.value * reducedMassFactor ∧
    (2922712205851 : ℚ) * 10 ^ 3 < hydrogen_1s_3s_reducedMass_Hz ∧
    hydrogen_1s_3s_reducedMass_Hz < 2922712205852 * 10 ^ 3 := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [hydrogen_1s_3s_reducedMass_Hz, rydbergTransition]
    push_cast
    ring
  · unfold hydrogen_1s_3s_reducedMass_Hz rydbergTransition reducedMassFactor
    simp only [rydbergFrequency, proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold hydrogen_1s_3s_reducedMass_Hz rydbergTransition reducedMassFactor
    simp only [rydbergFrequency, proton_mass_mev, electron_mass_mev]
    norm_num

/-- **Band lock (1S–3S, reduced mass).** The literal band `[2 922 624.6, 2 922 799.8] GHz`
    sits inside `ν_red·(1 ± bohrTolerance)` and contains `ν_red`. -/
theorem hydrogen_1s_3s_band_lock :
    hydrogen_1s_3s_reducedMass_Hz * (1 - bohrTolerance) < 2922624600000000 ∧
    (2922799800000000 : ℚ) < hydrogen_1s_3s_reducedMass_Hz * (1 + bohrTolerance) ∧
    (2922624600000000 : ℚ) < hydrogen_1s_3s_reducedMass_Hz ∧
    hydrogen_1s_3s_reducedMass_Hz < 2922799800000000 := by
  unfold hydrogen_1s_3s_reducedMass_Hz rydbergTransition reducedMassFactor bohrTolerance
  simp only [rydbergFrequency, proton_mass_mev, electron_mass_mev]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- **Band-edge lock (1S–3S, infinite mass).** The exact rational edges of the rival band
    are `(8/9)·R∞c·(1 ∓ bohrTolerance)`. -/
theorem hydrogen_1s_3s_bohr_band_matches_derived :
    (3289743264991992476 : ℚ) / 1125 = hydrogen_1s_3s_bohr_Hz * (1 - bohrTolerance) ∧
    (3289940655509607524 : ℚ) / 1125 = hydrogen_1s_3s_bohr_Hz * (1 + bohrTolerance) := by
  unfold hydrogen_1s_3s_bohr_Hz rydbergTransition bohrTolerance
  simp only [rydbergFrequency]
  constructor <;> norm_num

/-- Phantom type: the absolute hydrogen 1S–3S frequency against the reduced-mass Bohr ladder. -/
inductive Hydrogen1S3SReducedMassTest : Type

/-- Reduced-mass Bohr 1S–3S at `bohrTolerance = 3×10⁻⁵`: `[2 922 624.6, 2 922 799.8] GHz`. -/
-- slack-by-design: band width is the Bohr model's tolerance (3e-5 relative, ±88 GHz); the
-- datum is precise to 720 Hz, so the approach margin is ~8 decades by construction. The
-- datum-precision statement is the ratio test above, which resolves the α² level structure.
noncomputable instance : TestablePrediction Hydrogen1S3SReducedMassTest where
  theoreticalBound := Set.Icc (2922624600000000 : ℝ) 2922799800000000
  measurement := hydrogen_1s_3s_grinin2020

/-- **Could have failed, did not:** the Grinin interval lies inside the reduced-mass band; the
    datum is `+1.06×10⁻⁵` above `ν_red` — the level-dependent Dirac + Lamb part, inside the
    `3×10⁻⁵` tolerance — mirroring the 1S–2S residual of `qed_residual_not_nuclear_mass`. -/
theorem hydrogen1S3SReducedMassTest_consistent :
    TestablePrediction.isConsistent (alpha := Hydrogen1S3SReducedMassTest) := by
  change hydrogen_1s_3s_grinin2020.consistentWith
    (Set.Icc (2922624600000000 : ℝ) 2922799800000000)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [hydrogen_1s_3s_grinin2020]

/-- **Refutation (1S–3S, infinite mass).** The infinite-mass Bohr band
    `(8/9)·R∞c·(1 ± 3×10⁻⁵)` misses the Grinin datum by `−5.34×10⁻⁴` relative — the
    reduced-mass correction `m_e/m_p`, eighteen tolerances, `2×10⁹σ`. -/
theorem hydrogen_1s_3s_infiniteMass_bohr_falsified :
    ¬ hydrogen_1s_3s_grinin2020.consistentWith
      (Set.Icc (3289743264991992476 / 1125 : ℝ) (3289940655509607524 / 1125)) := by
  intro hc
  have h := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp only [hydrogen_1s_3s_grinin2020] at h
  norm_num at h

/-- **Modus tollens.** Any theory `T` entailing the infinite-mass Bohr 1S–3S band is refuted
    by the Grinin 2020 line. -/
theorem infiniteMass_bohr_theory_refuted_by_1s_3s (T : Prop)
    (hT : T → hydrogen_1s_3s_grinin2020.consistentWith
      (Set.Icc (3289743264991992476 / 1125 : ℝ) (3289940655509607524 / 1125))) : ¬ T :=
  Measurement.falsifies hT hydrogen_1s_3s_infiniteMass_bohr_falsified

/-! ## (2) The 1S Lamb shift inside the Dirac sandwich -/

/-- Lower edge of the sandwich residual in MHz: `3×10⁻⁵ eV · (e/h) / 10⁶ = 7253.967… MHz`
    (conjunct 5 of `hydrogen_ionization_dirac_sandwich`, through the SI-exact `eOverH_HzPerEV`). -/
def lamb1S_sandwich_lo_MHz : ℚ := 3 / 10 ^ 5 * eOverH_HzPerEV / 10 ^ 6

/-- Upper edge of the sandwich residual in MHz: `3.5×10⁻⁵ eV · (e/h) / 10⁶ = 8462.962… MHz`
    (conjunct 6 of the sandwich). -/
def lamb1S_sandwich_hi_MHz : ℚ := 35 / 10 ^ 6 * eOverH_HzPerEV / 10 ^ 6

/-- **The Lamb-shift band is derived (locked to 0.01 MHz).** The derived edges satisfy
    `7253.96 < lo < 7253.97` and `8462.96 < hi < 8462.97`, so the literal band
    `[7253.96, 8462.97] MHz` used below is the outer two-decimal rounding of the kernel
    residual band `(lo, hi)` — it contains the derived open interval and nothing more than
    `0.01 MHz` on either side. -/
theorem lamb_1s_band_matches_derived :
    (725396 : ℚ) / 100 < lamb1S_sandwich_lo_MHz ∧ lamb1S_sandwich_lo_MHz < 725397 / 100 ∧
    (846296 : ℚ) / 100 < lamb1S_sandwich_hi_MHz ∧ lamb1S_sandwich_hi_MHz < 846297 / 100 := by
  unfold lamb1S_sandwich_lo_MHz lamb1S_sandwich_hi_MHz eOverH_HzPerEV
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- **The sandwich residual, in MHz, lies in `(lo, hi)` — derived FROM the sandwich theorem.**
    This is `hydrogen_ionization_dirac_sandwich` conjuncts 5–6 multiplied through by the
    positive constant `(e/h)/10⁶`; it uses the theorem, not merely its literals. -/
theorem lamb_residual_MHz_in_sandwich_band :
    lamb1S_sandwich_lo_MHz <
      (ionization_dirac_codata_eV - hydrogen_ionization_nist.value) * eOverH_HzPerEV / 10 ^ 6 ∧
    (ionization_dirac_codata_eV - hydrogen_ionization_nist.value) * eOverH_HzPerEV / 10 ^ 6 <
      lamb1S_sandwich_hi_MHz := by
  obtain ⟨-, -, -, -, h5, h6⟩ := hydrogen_ionization_dirac_sandwich
  have hE : (0 : ℚ) < eOverH_HzPerEV := by unfold eOverH_HzPerEV; norm_num
  constructor
  · unfold lamb1S_sandwich_lo_MHz
    have := mul_lt_mul_of_pos_right h5 hE
    linarith
  · unfold lamb1S_sandwich_hi_MHz
    have := mul_lt_mul_of_pos_right h6 hE
    linarith

/-- **The exact kernel residual and the datum, at datum precision.** Conjuncts 1–2: the
    sandwich residual `(E_Dirac − E_NIST)·(e/h)` lies in `(8147, 8148) MHz` (exact
    `8147.750 MHz`). Conjuncts 3–4: the Berkeland datum exceeds it by `(25, 25.1) MHz`
    (exact `25.08 MHz`) — recoil, `α⁴` and hyperfine-centroid bookkeeping that the
    sandwich does not carry. The band above is therefore a bracket of the right size, not a
    computation of the shift, and must not be tightened past `±30 MHz` without those terms. -/
theorem lamb_1s_residual_brackets :
    (8147 : ℚ) <
      (ionization_dirac_codata_eV - hydrogen_ionization_nist.value) * eOverH_HzPerEV / 10 ^ 6 ∧
    (ionization_dirac_codata_eV - hydrogen_ionization_nist.value) * eOverH_HzPerEV / 10 ^ 6 <
      8148 ∧
    (25 : ℚ) < hydrogen_lamb_1s_berkeland1995.value -
      (ionization_dirac_codata_eV - hydrogen_ionization_nist.value) * eOverH_HzPerEV / 10 ^ 6 ∧
    hydrogen_lamb_1s_berkeland1995.value -
      (ionization_dirac_codata_eV - hydrogen_ionization_nist.value) * eOverH_HzPerEV / 10 ^ 6 <
      251 / 10 := by
  unfold ionization_dirac_codata_eV ionization_reducedMass_codata_eV rydbergEnergy_codata_eV
    reducedMassFactor eOverH_HzPerEV
  simp only [hydrogen_ionization_nist, hydrogen_lamb_1s_berkeland1995, rydbergFrequency,
    alpha_inverse_codata2022, proton_mass_mev, electron_mass_mev]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- Phantom type: the hydrogen 1S Lamb shift against the Dirac-sandwich residual. -/
inductive HydrogenLamb1STest : Type

/-- The 1S Lamb shift inside the sandwich residual: `[7253.96, 8462.97] MHz`, the outer
    `0.01 MHz` rounding of `(3×10⁻⁵, 3.5×10⁻⁵) eV · e/h` (`lamb_1s_band_matches_derived`). -/
-- slack-by-design: the band is the sandwich's bracket of the residual (±600 MHz); the datum
-- is precise to 51 kHz, ~4 decades of margin by construction. The datum-precision statement
-- is `lamb_1s_residual_brackets` (datum − exact residual in (25, 25.1) MHz).
noncomputable instance : TestablePrediction HydrogenLamb1STest where
  theoreticalBound := Set.Icc (725396 / 100 : ℝ) (846297 / 100)
  measurement := hydrogen_lamb_1s_berkeland1995

/-- **Could have failed, did not:** the Berkeland–Hinds–Boshier interval lies inside the
    sandwich band — `919 MHz` above its lower edge, `290 MHz` below its upper edge. -/
theorem hydrogenLamb1STest_consistent :
    TestablePrediction.isConsistent (alpha := HydrogenLamb1STest) := by
  change hydrogen_lamb_1s_berkeland1995.consistentWith (Set.Icc (725396 / 100 : ℝ) (846297 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [hydrogen_lamb_1s_berkeland1995]

/-- **Refutation (Dirac, no radiative shift).** Dirac theory places the 1S level exactly, so
    a theory with no 1S Lamb shift at the MHz level (`L₁S ∈ [0, 1] MHz`) is inconsistent with
    the `8172.827 ± 0.051 MHz` datum — the 1S analogue of `lamb_shift_falsifies_dirac`. -/
theorem lamb_1s_falsifies_dirac :
    ¬ hydrogen_lamb_1s_berkeland1995.consistentWith (Set.Icc (0 : ℝ) 1) := by
  intro hc
  have h := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp only [hydrogen_lamb_1s_berkeland1995] at h
  norm_num at h

/-- **Modus tollens.** Any theory `T` predicting no 1S Lamb shift (shift in `[0, 1] MHz`) is
    refuted by the Berkeland–Hinds–Boshier measurement. -/
theorem dirac_1s_degeneracy_refuted (T : Prop)
    (hT : T → hydrogen_lamb_1s_berkeland1995.consistentWith (Set.Icc (0 : ℝ) 1)) : ¬ T :=
  Measurement.falsifies hT lamb_1s_falsifies_dirac

/-! ## (3) Muonium: the reduced-mass ladder with a leptonic nucleus -/

/-- `μ_Mu/m_e = m_μ/(m_μ + m_e)` from the repo's `muon_mass_mev` (PDG 2024) and
    `electron_mass_mev` (CODATA 2022): `0.995 186 945 8…`. -/
def muoniumReducedMassFactor : ℚ :=
  muon_mass_mev.value / (muon_mass_mev.value + electron_mass_mev.value)

/-- The reduced-mass Bohr muonium 1S–2S prediction
    `rydbergPrediction_1s_2s · m_μ/(m_μ + m_e) = 2 455 505 829.508 MHz` in Hz —
    three literals already in the repo, no new input. -/
def muoniumPrediction_1s_2s : ℚ := rydbergPrediction_1s_2s * muoniumReducedMassFactor

/-- The repo's own muon-to-electron mass ratio lies in `(206.768 282, 206.768 283)`
    (exact `206.768 282 708`); the CODATA-2022 value is `206.768 2827(46)`. -/
theorem muonium_mass_ratio_bracket :
    (206768282 : ℚ) / 10 ^ 6 < muon_mass_mev.value / electron_mass_mev.value ∧
    muon_mass_mev.value / electron_mass_mev.value < 206768283 / 10 ^ 6 := by
  simp only [muon_mass_mev, electron_mass_mev]
  constructor <;> norm_num

/-- **Lock:** the muonium prediction IS `¾·R∞c·m_μ/(m_μ + m_e)` and evaluates to
    `2 455 505 829.507 9 MHz` (bracketed to 1 kHz; the ledger's `2 455 505 829.5 MHz`). -/
theorem muoniumPrediction_1s_2s_matches_derived :
    muoniumPrediction_1s_2s = 3 / 4 * rydbergFrequency.value * muoniumReducedMassFactor ∧
    (2455505829507 : ℚ) * 10 ^ 3 < muoniumPrediction_1s_2s ∧
    muoniumPrediction_1s_2s < 2455505829508 * 10 ^ 3 := by
  refine ⟨?_, ?_, ?_⟩
  · unfold muoniumPrediction_1s_2s rydbergPrediction_1s_2s
    ring
  · unfold muoniumPrediction_1s_2s rydbergPrediction_1s_2s muoniumReducedMassFactor
    simp only [rydbergFrequency, muon_mass_mev, electron_mass_mev]
    norm_num
  · unfold muoniumPrediction_1s_2s rydbergPrediction_1s_2s muoniumReducedMassFactor
    simp only [rydbergFrequency, muon_mass_mev, electron_mass_mev]
    norm_num

/-- **Band lock (muonium, reduced mass).** The literal band `[2 455 456.8, 2 455 554.9] GHz`
    sits inside `ν_Mu·(1 ± 2×10⁻⁵)` and contains `ν_Mu`. -/
theorem muonium_band_lock :
    muoniumPrediction_1s_2s * (1 - 2 / 10 ^ 5) < 2455456800000000 ∧
    (2455554900000000 : ℚ) < muoniumPrediction_1s_2s * (1 + 2 / 10 ^ 5) ∧
    (2455456800000000 : ℚ) < muoniumPrediction_1s_2s ∧
    muoniumPrediction_1s_2s < 2455554900000000 := by
  unfold muoniumPrediction_1s_2s rydbergPrediction_1s_2s muoniumReducedMassFactor
  simp only [rydbergFrequency, muon_mass_mev, electron_mass_mev]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- **Band-edge lock (muonium, infinite mass).** The exact rational edges of the rival band
    are `rydbergPrediction_1s_2s·(1 ∓ 2×10⁻⁵)` — the muonium prediction with the muon
    treated as infinitely heavy. -/
theorem muonium_bohr_band_matches_derived :
    (1233666061279348119 : ℚ) / 500 = rydbergPrediction_1s_2s * (1 - 2 / 10 ^ 5) ∧
    (1233715408908751881 : ℚ) / 500 = rydbergPrediction_1s_2s * (1 + 2 / 10 ^ 5) := by
  unfold rydbergPrediction_1s_2s
  simp only [rydbergFrequency]
  constructor <;> norm_num

/-- Phantom type: the muonium 1S–2S interval against the reduced-mass Bohr prediction. -/
inductive MuoniumReducedMassTest : Type

/-- Reduced-mass Bohr muonium 1S–2S at tolerance `2×10⁻⁵`: `[2 455 456.8, 2 455 554.9] GHz`
    (tighter than `HydrogenSpectrumTest`'s `bohrTolerance = 3×10⁻⁵`; the datum passes both). -/
-- slack-by-design: band width is the model's tolerance (2e-5, ±49 GHz); the datum is precise
-- to 9.8 MHz, ~3.7 decades by construction. The datum-precision statement is
-- `muonium_residual_bracket` (the residual in (9, 10)e-6, the same window as hydrogen's).
noncomputable instance : TestablePrediction MuoniumReducedMassTest where
  theoreticalBound := Set.Icc (2455456800000000 : ℝ) 2455554900000000
  measurement := muonium_1s_2s_meyer2000

/-- **Could have failed, did not:** the Meyer 2000 interval lies inside the reduced-mass band;
    the datum sits `+9.41×10⁻⁶` above the prediction, less than half the tolerance. -/
theorem muoniumReducedMassTest_consistent :
    TestablePrediction.isConsistent (alpha := MuoniumReducedMassTest) := by
  change muonium_1s_2s_meyer2000.consistentWith
    (Set.Icc (2455456800000000 : ℝ) 2455554900000000)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [muonium_1s_2s_meyer2000]

/-- **The 10⁻⁵-level miss is the uncomputed QED part, and it is the same for muonium and
    hydrogen.** Conjuncts 1–2: the muonium relative residual `ν_Mu/ν_pred − 1` lies in
    `(9, 10)×10⁻⁶` (exact `9.412×10⁻⁶`). Conjuncts 3–4: the hydrogen 1S–2S relative residual
    against `reducedMassPrediction_1s_2s` lies in the same window (exact `9.322×10⁻⁶`; the
    `23 GHz` of `qed_residual_not_nuclear_mass`, made relative). The residual is the
    level-dependent Dirac fine structure `(11/48)α²` minus the `1S`/`2S` Lamb-shift difference,
    which the Bohr formula omits and this file does not derive; that it is lepton-mass-
    independent to `10⁻⁷` is what the two brackets show. -/
theorem muonium_residual_bracket :
    (9 : ℚ) / 10 ^ 6 < muonium_1s_2s_meyer2000.value / muoniumPrediction_1s_2s - 1 ∧
    muonium_1s_2s_meyer2000.value / muoniumPrediction_1s_2s - 1 < 10 / 10 ^ 6 ∧
    (9 : ℚ) / 10 ^ 6 < hydrogen_1s_2s.value / reducedMassPrediction_1s_2s - 1 ∧
    hydrogen_1s_2s.value / reducedMassPrediction_1s_2s - 1 < 10 / 10 ^ 6 := by
  unfold muoniumPrediction_1s_2s muoniumReducedMassFactor reducedMassPrediction_1s_2s
    rydbergPrediction_1s_2s
  simp only [muonium_1s_2s_meyer2000, hydrogen_1s_2s, rydbergFrequency, muon_mass_mev,
    electron_mass_mev, proton_electron_mass_ratio]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- **Refutation (muonium, infinite mass).** The infinite-mass Bohr band
    `rydbergPrediction_1s_2s·(1 ± 2×10⁻⁵)` misses the Meyer datum by `−4.80×10⁻³` relative —
    the reduced-mass correction `m_e/m_μ`, 240 tolerances, `1.2×10⁶σ`. -/
theorem muonium_infiniteMass_bohr_falsified :
    ¬ muonium_1s_2s_meyer2000.consistentWith
      (Set.Icc (1233666061279348119 / 500 : ℝ) (1233715408908751881 / 500)) := by
  intro hc
  have h := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp only [muonium_1s_2s_meyer2000] at h
  norm_num at h

/-- **Modus tollens.** Any theory `T` entailing the infinite-mass Bohr muonium band is refuted
    by the Meyer 2000 interval. -/
theorem infiniteMass_bohr_theory_refuted_by_muonium (T : Prop)
    (hT : T → muonium_1s_2s_meyer2000.consistentWith
      (Set.Icc (1233666061279348119 / 500 : ℝ) (1233715408908751881 / 500))) : ¬ T :=
  Measurement.falsifies hT muonium_infiniteMass_bohr_falsified

/-! ## (4) Positronium: the Bohr ladder with μ = m_e/2 exactly -/

/-- The naive Bohr positronium `1S–2S` prediction: `rydbergTransition (R∞c/2) 1 2`. The
    reduced mass of `e⁺e⁻` is exactly `m_e/2`, so `R_Ps = R∞/2` and no new literal enters:
    `(3/8)·R∞c = 1 233 690 735 094 050 Hz = 1 233 690 735.094 MHz`. -/
def positroniumPrediction_1s_2s : ℚ :=
  rydbergTransition (rydbergFrequency.value / 2) 1 2 (by norm_num) (by norm_num)

/-- **Lock:** the positronium prediction IS `(3/8)·R∞c`, IS half the hydrogen
    `rydbergPrediction_1s_2s`, and evaluates to exactly `1 233 690 735 094 050 Hz`. -/
theorem positroniumPrediction_1s_2s_matches_derived :
    positroniumPrediction_1s_2s = 3 / 8 * rydbergFrequency.value ∧
    positroniumPrediction_1s_2s = rydbergPrediction_1s_2s / 2 ∧
    positroniumPrediction_1s_2s = 1233690735094050 := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [positroniumPrediction_1s_2s, rydbergTransition]
    push_cast
    ring
  · simp only [positroniumPrediction_1s_2s, rydbergTransition, rydbergPrediction_1s_2s]
    push_cast
    ring
  · simp only [positroniumPrediction_1s_2s, rydbergTransition, rydbergFrequency]
    norm_num

/-- **Band-edge locks (positronium).** Conjuncts 1–2: the exact rational edges of the
    consistency band are `ν_Ps·(1 ∓ 10⁻⁴)`. Conjuncts 3–4: the exact rational edges of the
    rival band are `ν_Ps·(1 ∓ bohrTolerance)`, the hydrogen tolerance `3×10⁻⁵`. -/
theorem positronium_band_edges_matches_derived :
    (1233567366020540595 : ℚ) / 1000 = positroniumPrediction_1s_2s * (1 - 1 / 10 ^ 4) ∧
    (1233814104167559405 : ℚ) / 1000 = positroniumPrediction_1s_2s * (1 + 1 / 10 ^ 4) ∧
    (12336537243719971785 : ℚ) / 10000 = positroniumPrediction_1s_2s * (1 - bohrTolerance) ∧
    (12337277458161028215 : ℚ) / 10000 = positroniumPrediction_1s_2s * (1 + bohrTolerance) := by
  simp only [positroniumPrediction_1s_2s, rydbergTransition, rydbergFrequency, bohrTolerance]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- Phantom type: the positronium `1³S₁–2³S₁` interval against the naive Bohr `(3/8)·R∞c`. -/
inductive PositroniumBohrTest : Type

/-- Naive Bohr positronium at a positronium tolerance `10⁻⁴`: `ν_Ps·(1 ± 10⁻⁴)`, exact rational
    edges (`positronium_band_edges_matches_derived`). The tolerance is three times hydrogen's
    because positronium's `O(α²)` corrections are — and `positronium_naive_not_consistent_at_3e5`
    proves that the hydrogen tolerance would NOT do. -/
-- slack-by-design: band width is the model's tolerance (1e-4, ±123 GHz); the datum is precise
-- to 3.2 MHz, ~4.6 decades by construction. The datum-precision statements are
-- `positronium_naive_not_consistent_at_3e5` and `positronium_residual_bracket`.
noncomputable instance : TestablePrediction PositroniumBohrTest where
  theoreticalBound := Set.Icc (1233567366020540595 / 1000 : ℝ) (1233814104167559405 / 1000)
  measurement := positronium_1s_2s_fee1993

/-- **Could have failed, did not:** the Fee 1993 interval lies inside `ν_Ps·(1 ± 10⁻⁴)`; the
    datum sits `−6.77×10⁻⁵` below the Bohr prediction, with `3.2×10⁻⁵` of band to spare. -/
theorem positroniumBohrTest_consistent :
    TestablePrediction.isConsistent (alpha := PositroniumBohrTest) := by
  change positronium_1s_2s_fee1993.consistentWith
    (Set.Icc (1233567366020540595 / 1000 : ℝ) (1233814104167559405 / 1000))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [positronium_1s_2s_fee1993]

/-- **Refutation (positronium at the hydrogen tolerance).** The naive Bohr prediction
    `(3/8)·R∞c`, granted the SAME `3×10⁻⁵` tolerance that lets the reduced-mass Bohr model
    pass every hydrogen line in `HydrogenSpectrumTest`, is inconsistent with the Fee 1993
    datum: the band's lower edge `1 233 653 724.4 MHz` exceeds the datum's upper edge
    `1 233 607 219.6 MHz` by `46.5 GHz`, `1.45×10⁴σ`. This pair — fail at `3×10⁻⁵`, pass at
    `10⁻⁴` — is the physics: positronium's non-Bohr structure at `O(α²)` (relativistic and
    recoil terms of equal order because `m₁ = m₂`, plus the one-photon virtual annihilation
    of the triplet S states) is about twice hydrogen's and of opposite sign. Cited, not
    derived; the Bohr formula knows none of it. -/
theorem positronium_naive_not_consistent_at_3e5 :
    ¬ positronium_1s_2s_fee1993.consistentWith
      (Set.Icc (12336537243719971785 / 10000 : ℝ) (12337277458161028215 / 10000)) := by
  intro hc
  have h := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp only [positronium_1s_2s_fee1993] at h
  norm_num at h

/-- **Modus tollens.** Any theory `T` entailing the naive Bohr positronium band at the hydrogen
    tolerance — positronium with hydrogen-sized corrections — is refuted by the Fee 1993
    interval. -/
theorem bohr_positronium_at_hydrogen_tolerance_refuted (T : Prop)
    (hT : T → positronium_1s_2s_fee1993.consistentWith
      (Set.Icc (12336537243719971785 / 10000 : ℝ) (12337277458161028215 / 10000))) : ¬ T :=
  Measurement.falsifies hT positronium_naive_not_consistent_at_3e5

/-- **The positronium residual at datum precision:** `ν_Ps,meas/ν_Ps,Bohr − 1` lies in
    `(−7, −6)×10⁻⁵` (exact `−6.770×10⁻⁵`), seven times hydrogen's `+9.3×10⁻⁶` and of the
    opposite sign. -/
theorem positronium_residual_bracket :
    -(7 : ℚ) / 10 ^ 5 < positronium_1s_2s_fee1993.value / positroniumPrediction_1s_2s - 1 ∧
    positronium_1s_2s_fee1993.value / positroniumPrediction_1s_2s - 1 < -(6 : ℚ) / 10 ^ 5 := by
  simp only [positroniumPrediction_1s_2s, rydbergTransition, rydbergFrequency,
    positronium_1s_2s_fee1993]
  constructor <;> norm_num

/-- **Positronium-to-hydrogen Bohr `1S–2S` / `1S–3S` ratio (`27 / 64`), muonium reduced-mass complement identity (`1 - μ_Mu/m_e = m_e/(m_μ + m_e)`), and `(11.875, 11.876) THz` muonium recoil shift match exotic-atom ladder.**
    Proves that `positroniumPrediction_1s_2s / hydrogen_1s_3s_bohr_Hz = 27 / 64` (`(3/8) / (8/9)`),
    that `1 - muoniumReducedMassFactor = electron_mass_mev.value / (muon_mass_mev.value + electron_mass_mev.value)`,
    and brackets the muonium nuclear-recoil shift `rydbergPrediction_1s_2s - muoniumPrediction_1s_2s`
    in `(11875 × 10⁹, 11876 × 10⁹) Hz` (`≈ 11.8756 THz`) alongside `MuoniumReducedMassTest`
    and `PositroniumBohrTest` consistency. -/
theorem ladder_s998_positronium_to_hydrogen_bohr_ratios_and_muonium_recoil_matches_derived :
    positroniumPrediction_1s_2s / hydrogen_1s_3s_bohr_Hz = 27 / 64 ∧
    1 - muoniumReducedMassFactor =
      electron_mass_mev.value / (muon_mass_mev.value + electron_mass_mev.value) ∧
    rydbergPrediction_1s_2s - muoniumPrediction_1s_2s =
      rydbergPrediction_1s_2s * (1 - muoniumReducedMassFactor) ∧
    (11875 * 10 ^ 9 : ℚ) < rydbergPrediction_1s_2s - muoniumPrediction_1s_2s ∧
    rydbergPrediction_1s_2s - muoniumPrediction_1s_2s < 11876 * 10 ^ 9 ∧
    TestablePrediction.isConsistent (alpha := MuoniumReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := PositroniumBohrTest) := by
  refine ⟨?_, ?_,
          by unfold muoniumPrediction_1s_2s; ring,
          ?_, ?_,
          muoniumReducedMassTest_consistent,
          positroniumBohrTest_consistent⟩
  · unfold positroniumPrediction_1s_2s hydrogen_1s_3s_bohr_Hz rydbergTransition
    norm_num [rydbergFrequency]
  · unfold muoniumReducedMassFactor
    norm_num [muon_mass_mev, electron_mass_mev]
  · unfold muoniumPrediction_1s_2s rydbergPrediction_1s_2s muoniumReducedMassFactor
    norm_num [rydbergFrequency, muon_mass_mev, electron_mass_mev]
  · unfold muoniumPrediction_1s_2s rydbergPrediction_1s_2s muoniumReducedMassFactor
    norm_num [rydbergFrequency, muon_mass_mev, electron_mass_mev]

/-- **Derived `1S` Lamb-shift sandwich span (`5 × 10⁻⁶ eV · e/h`), edge ratio (`7 / 6`), and Berkeland 1995 interior margins (`918.816 MHz` and `290.092 MHz`) match hydrogen-like ladder.**
    Proves that `lamb1S_sandwich_hi_MHz - lamb1S_sandwich_lo_MHz = (5 / 10 ^ 6) * eOverH_HzPerEV / 10 ^ 6`
    and `lamb1S_sandwich_hi_MHz / lamb1S_sandwich_lo_MHz = 7 / 6`, pins the exact lower (`918816 / 1000 MHz`)
    and upper (`290092 / 1000 MHz`) 1σ interior margins of `hydrogen_lamb_1s_berkeland1995` inside
    `[7253.96, 8462.97] MHz`, and conjoins `HydrogenLadderRatioTest`, `Hydrogen1S3SReducedMassTest`,
    and `HydrogenLamb1STest` consistency. -/
theorem ladder_s998_lamb_sandwich_width_and_four_species_consistency_matches_derived :
    lamb1S_sandwich_hi_MHz - lamb1S_sandwich_lo_MHz =
      (5 / 10 ^ 6) * eOverH_HzPerEV / 10 ^ 6 ∧
    lamb1S_sandwich_hi_MHz / lamb1S_sandwich_lo_MHz = 7 / 6 ∧
    (hydrogen_lamb_1s_berkeland1995.value - hydrogen_lamb_1s_berkeland1995.uncertainty) -
      725396 / 100 = 918816 / 1000 ∧
    846297 / 100 -
      (hydrogen_lamb_1s_berkeland1995.value + hydrogen_lamb_1s_berkeland1995.uncertainty) =
      290092 / 1000 ∧
    TestablePrediction.isConsistent (alpha := HydrogenLadderRatioTest) ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S3SReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := HydrogenLamb1STest) := by
  refine ⟨by unfold lamb1S_sandwich_hi_MHz lamb1S_sandwich_lo_MHz; ring,
          by unfold lamb1S_sandwich_hi_MHz lamb1S_sandwich_lo_MHz eOverH_HzPerEV; norm_num,
          by norm_num [hydrogen_lamb_1s_berkeland1995],
          by norm_num [hydrogen_lamb_1s_berkeland1995],
          hydrogenLadderRatioTest_consistent,
          hydrogen1S3SReducedMassTest_consistent,
          hydrogenLamb1STest_consistent⟩

/-- **`1S–3S` to `1S–2S` nuclear-recoil shift ratio (`32 / 27`), `(1591, 1592) GHz` `1S–3S` recoil bracket, and `3 × ν_Ps = (9/8) R∞c` positronium–hydrogen Bohr sum match exotic-atom ladder.**
    Proves that `hydrogen_1s_3s_bohr_Hz - hydrogen_1s_3s_reducedMass_Hz = (32 / 27) * (rydbergPrediction_1s_2s - rydbergPrediction_1s_2s * reducedMassFactor)`
    and brackets it in `(1591 GHz, 1592 GHz)`, and proves `positroniumPrediction_1s_2s + rydbergPrediction_1s_2s = 3 * positroniumPrediction_1s_2s = (9 / 8) * rydbergFrequency.value`
    alongside `Hydrogen1S3SReducedMassTest` and `PositroniumBohrTest` consistency. -/
theorem ladder_s1002_1s3s_to_1s2s_recoil_ratio_and_positronium_bohr_sum_matches_derived :
    hydrogen_1s_3s_bohr_Hz - hydrogen_1s_3s_reducedMass_Hz =
      (32 / 27 : ℚ) * (rydbergPrediction_1s_2s - rydbergPrediction_1s_2s * reducedMassFactor) ∧
    (1591 * 10 ^ 9 : ℚ) < hydrogen_1s_3s_bohr_Hz - hydrogen_1s_3s_reducedMass_Hz ∧
    hydrogen_1s_3s_bohr_Hz - hydrogen_1s_3s_reducedMass_Hz < 1592 * 10 ^ 9 ∧
    positroniumPrediction_1s_2s + rydbergPrediction_1s_2s = 3 * positroniumPrediction_1s_2s ∧
    positroniumPrediction_1s_2s + rydbergPrediction_1s_2s =
      (9 / 8 : ℚ) * rydbergFrequency.value ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S3SReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := PositroniumBohrTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
          hydrogen1S3SReducedMassTest_consistent,
          positroniumBohrTest_consistent⟩
  · unfold hydrogen_1s_3s_bohr_Hz hydrogen_1s_3s_reducedMass_Hz rydbergPrediction_1s_2s
      rydbergTransition
    norm_num
    ring
  · unfold hydrogen_1s_3s_bohr_Hz hydrogen_1s_3s_reducedMass_Hz reducedMassFactor rydbergTransition
    norm_num [rydbergFrequency, proton_mass_mev, electron_mass_mev]
  · unfold hydrogen_1s_3s_bohr_Hz hydrogen_1s_3s_reducedMass_Hz reducedMassFactor rydbergTransition
    norm_num [rydbergFrequency, proton_mass_mev, electron_mass_mev]
  · unfold positroniumPrediction_1s_2s rydbergPrediction_1s_2s rydbergTransition
    norm_num
    ring
  · unfold positroniumPrediction_1s_2s rydbergPrediction_1s_2s rydbergTransition
    norm_num
    ring

/-- **Muonium reduced-mass factor bracket (`(995186, 995187) × 10⁻⁶`), `(8×, 9×)` muonium-to-hydrogen recoil dominance, and `13 / 12` `1S` Lamb-sandwich midpoint ratio match hydrogen-like ladder.**
    Brackets `muoniumPrediction_1s_2s / rydbergPrediction_1s_2s` in `(995186 / 10⁶, 995187 / 10⁶)`,
    proves that the muonium recoil shift lies between `8×` and `9×` the hydrogen `1S–2S` recoil shift,
    and proves `(lamb1S_sandwich_lo_MHz + lamb1S_sandwich_hi_MHz) / 2 = (13 / 12) * lamb1S_sandwich_lo_MHz`
    alongside `MuoniumReducedMassTest`, `HydrogenLamb1STest`, and `HydrogenLadderRatioTest` consistency. -/
theorem ladder_s1002_muonium_vs_hydrogen_recoil_ratio_and_lamb_sandwich_midpoint_matches_derived :
    (995186 / 10 ^ 6 : ℚ) < muoniumPrediction_1s_2s / rydbergPrediction_1s_2s ∧
    muoniumPrediction_1s_2s / rydbergPrediction_1s_2s < 995187 / 10 ^ 6 ∧
    8 * (rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s) <
      rydbergPrediction_1s_2s - muoniumPrediction_1s_2s ∧
    rydbergPrediction_1s_2s - muoniumPrediction_1s_2s <
      9 * (rydbergPrediction_1s_2s - reducedMassPrediction_1s_2s) ∧
    (lamb1S_sandwich_lo_MHz + lamb1S_sandwich_hi_MHz) / 2 =
      (13 / 12 : ℚ) * lamb1S_sandwich_lo_MHz ∧
    TestablePrediction.isConsistent (alpha := MuoniumReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := HydrogenLamb1STest) ∧
    TestablePrediction.isConsistent (alpha := HydrogenLadderRatioTest) := by
  refine ⟨?_, ?_, ?_, ?_,
          by unfold lamb1S_sandwich_lo_MHz lamb1S_sandwich_hi_MHz; ring,
          muoniumReducedMassTest_consistent,
          hydrogenLamb1STest_consistent,
          hydrogenLadderRatioTest_consistent⟩
  · unfold muoniumPrediction_1s_2s rydbergPrediction_1s_2s muoniumReducedMassFactor
    norm_num [rydbergFrequency, muon_mass_mev, electron_mass_mev]
  · unfold muoniumPrediction_1s_2s rydbergPrediction_1s_2s muoniumReducedMassFactor
    norm_num [rydbergFrequency, muon_mass_mev, electron_mass_mev]
  · unfold muoniumPrediction_1s_2s reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
      muoniumReducedMassFactor
    norm_num [rydbergFrequency, muon_mass_mev, electron_mass_mev, proton_electron_mass_ratio]
  · unfold muoniumPrediction_1s_2s reducedMassPrediction_1s_2s rydbergPrediction_1s_2s
      muoniumReducedMassFactor
    norm_num [rydbergFrequency, muon_mass_mev, electron_mass_mev, proton_electron_mass_ratio]

/-- **Balmer-alpha Bohr step (`ν_Bohr(1S–3S) - ν_Bohr(1S–2S) = (5/36) R∞c = (10/27) ν_Ps`) and `1S–3S / Ps` Bohr ratio (`64 / 27`) match exotic-atom ladder.**
    Proves that `hydrogen_1s_3s_bohr_Hz - rydbergPrediction_1s_2s = (5 / 36) * rydbergFrequency.value = (10 / 27) * positroniumPrediction_1s_2s`
    and `hydrogen_1s_3s_bohr_Hz / positroniumPrediction_1s_2s = 64 / 27`, and pins the exact
    `hydrogen_1s_3s_bohr_Hz - rydbergPrediction_1s_2s = 456922494479277 + 7 / 9` value alongside
    `Hydrogen1S3SReducedMassTest` and `PositroniumBohrTest` consistency. -/
theorem ladder_s1006_1s3s_bohr_excess_and_positronium_1s3s_scaling_matches_derived :
    hydrogen_1s_3s_bohr_Hz - rydbergPrediction_1s_2s =
      (5 / 36 : ℚ) * rydbergFrequency.value ∧
    hydrogen_1s_3s_bohr_Hz - rydbergPrediction_1s_2s =
      (10 / 27 : ℚ) * positroniumPrediction_1s_2s ∧
    hydrogen_1s_3s_bohr_Hz / positroniumPrediction_1s_2s = 64 / 27 ∧
    hydrogen_1s_3s_bohr_Hz - rydbergPrediction_1s_2s = 4112302450313500 / 9 ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S3SReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := PositroniumBohrTest) := by
  refine ⟨?_, ?_, ?_, ?_,
          hydrogen1S3SReducedMassTest_consistent,
          positroniumBohrTest_consistent⟩
  · unfold hydrogen_1s_3s_bohr_Hz rydbergPrediction_1s_2s rydbergTransition
    norm_num
    ring
  · unfold hydrogen_1s_3s_bohr_Hz rydbergPrediction_1s_2s positroniumPrediction_1s_2s
      rydbergTransition
    norm_num
    ring
  · unfold hydrogen_1s_3s_bohr_Hz positroniumPrediction_1s_2s rydbergTransition
    norm_num [rydbergFrequency]
  · unfold hydrogen_1s_3s_bohr_Hz rydbergPrediction_1s_2s rydbergTransition
    norm_num [rydbergFrequency]

/-- **`1S` Lamb-sandwich relative half-width (`1 / 13`), Berkeland 1995 total two-sided interior margin (`1208.908 MHz`), and measured muonium–positronium `1S–2S` frequency gap (`1221921724600000 Hz`) match hydrogen-like ladder.**
    Proves that `(lamb1S_sandwich_hi_MHz - lamb1S_sandwich_lo_MHz) / (lamb1S_sandwich_hi_MHz + lamb1S_sandwich_lo_MHz) = 1 / 13`,
    evaluates the total two-sided 1σ interior margin of `hydrogen_lamb_1s_berkeland1995` inside
    `[7253.96, 8462.97] MHz` at `1208908 / 1000 MHz`, and pins
    `muonium_1s_2s_meyer2000.value - positronium_1s_2s_fee1993.value = 1221921724600000`
    alongside `MuoniumReducedMassTest`, `HydrogenLamb1STest`, and `HydrogenLadderRatioTest` consistency. -/
theorem ladder_s1006_lamb_sandwich_corner_ratio_and_muonium_positronium_gap_matches_derived :
    (lamb1S_sandwich_hi_MHz - lamb1S_sandwich_lo_MHz) /
      (lamb1S_sandwich_hi_MHz + lamb1S_sandwich_lo_MHz) = 1 / 13 ∧
    ((hydrogen_lamb_1s_berkeland1995.value - hydrogen_lamb_1s_berkeland1995.uncertainty) -
      725396 / 100) +
      (846297 / 100 -
        (hydrogen_lamb_1s_berkeland1995.value + hydrogen_lamb_1s_berkeland1995.uncertainty)) =
      1208908 / 1000 ∧
    muonium_1s_2s_meyer2000.value - positronium_1s_2s_fee1993.value = 1221921724600000 ∧
    TestablePrediction.isConsistent (alpha := MuoniumReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := HydrogenLamb1STest) ∧
    TestablePrediction.isConsistent (alpha := HydrogenLadderRatioTest) := by
  refine ⟨by unfold lamb1S_sandwich_hi_MHz lamb1S_sandwich_lo_MHz eOverH_HzPerEV; norm_num,
          by norm_num [hydrogen_lamb_1s_berkeland1995],
          by norm_num [muonium_1s_2s_meyer2000, positronium_1s_2s_fee1993],
          muoniumReducedMassTest_consistent,
          hydrogenLamb1STest_consistent,
          hydrogenLadderRatioTest_consistent⟩

/-- **Hydrogen `1S–3S` plus positronium `1S–2S` Bohr sum (`(91/72) R∞c`), difference (`(37/72) R∞c`), and difference-to-sum ratio (`37 / 91`) match exotic-atom ladder.**
    Proves that `hydrogen_1s_3s_bohr_Hz + positroniumPrediction_1s_2s = (91 / 72) * rydbergFrequency.value`,
    `hydrogen_1s_3s_bohr_Hz - positroniumPrediction_1s_2s = (37 / 72) * rydbergFrequency.value`, and
    `(hydrogen_1s_3s_bohr_Hz - positroniumPrediction_1s_2s) / (hydrogen_1s_3s_bohr_Hz + positroniumPrediction_1s_2s) = 37 / 91`
    alongside `Hydrogen1S3SReducedMassTest` and `PositroniumBohrTest` consistency. -/
theorem ladder_s1010_bohr_ps_sum_matches_derived :
    hydrogen_1s_3s_bohr_Hz + positroniumPrediction_1s_2s =
      (91 / 72 : ℚ) * rydbergFrequency.value ∧
    hydrogen_1s_3s_bohr_Hz - positroniumPrediction_1s_2s =
      (37 / 72 : ℚ) * rydbergFrequency.value ∧
    (hydrogen_1s_3s_bohr_Hz - positroniumPrediction_1s_2s) /
      (hydrogen_1s_3s_bohr_Hz + positroniumPrediction_1s_2s) = 37 / 91 ∧
    TestablePrediction.isConsistent (alpha := Hydrogen1S3SReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := PositroniumBohrTest) := by
  refine ⟨?_, ?_, ?_,
          hydrogen1S3SReducedMassTest_consistent,
          positroniumBohrTest_consistent⟩
  · unfold hydrogen_1s_3s_bohr_Hz positroniumPrediction_1s_2s rydbergTransition
    norm_num
    ring
  · unfold hydrogen_1s_3s_bohr_Hz positroniumPrediction_1s_2s rydbergTransition
    norm_num
    ring
  · unfold hydrogen_1s_3s_bohr_Hz positroniumPrediction_1s_2s rydbergTransition
    norm_num [rydbergFrequency]

/-- **`1S` Lamb-sandwich sum-to-span ratio (`13`), Berkeland 1995 margin asymmetry (`157181 / 250 MHz`), and measured muonium–positronium `1S–2S` sum (`3689136157400000 Hz`) and uncertainty ratio (`49 / 16`) match hydrogen-like ladder.**
    Proves that `(lamb1S_sandwich_hi_MHz + lamb1S_sandwich_lo_MHz) / (lamb1S_sandwich_hi_MHz - lamb1S_sandwich_lo_MHz) = 13`,
    evaluates the lower-minus-upper 1σ interior margin difference of `hydrogen_lamb_1s_berkeland1995`
    inside `[7253.96, 8462.97] MHz` at `157181 / 250 MHz`, and pins
    `muonium_1s_2s_meyer2000.value + positronium_1s_2s_fee1993.value = 3689136157400000` and
    `muonium_1s_2s_meyer2000.uncertainty / positronium_1s_2s_fee1993.uncertainty = 49 / 16`
    alongside `MuoniumReducedMassTest`, `HydrogenLamb1STest`, and `HydrogenLadderRatioTest` consistency. -/
theorem ladder_s1010_lamb_margins_matches_derived :
    (lamb1S_sandwich_hi_MHz + lamb1S_sandwich_lo_MHz) /
      (lamb1S_sandwich_hi_MHz - lamb1S_sandwich_lo_MHz) = 13 ∧
    ((hydrogen_lamb_1s_berkeland1995.value - hydrogen_lamb_1s_berkeland1995.uncertainty) -
      725396 / 100) -
      (846297 / 100 -
        (hydrogen_lamb_1s_berkeland1995.value + hydrogen_lamb_1s_berkeland1995.uncertainty)) =
      157181 / 250 ∧
    muonium_1s_2s_meyer2000.value + positronium_1s_2s_fee1993.value = 3689136157400000 ∧
    muonium_1s_2s_meyer2000.uncertainty / positronium_1s_2s_fee1993.uncertainty = 49 / 16 ∧
    TestablePrediction.isConsistent (alpha := MuoniumReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := HydrogenLamb1STest) ∧
    TestablePrediction.isConsistent (alpha := HydrogenLadderRatioTest) := by
  refine ⟨by unfold lamb1S_sandwich_hi_MHz lamb1S_sandwich_lo_MHz eOverH_HzPerEV; norm_num,
          by norm_num [hydrogen_lamb_1s_berkeland1995],
          by norm_num [muonium_1s_2s_meyer2000, positronium_1s_2s_fee1993],
          by norm_num [muonium_1s_2s_meyer2000, positronium_1s_2s_fee1993],
          muoniumReducedMassTest_consistent,
          hydrogenLamb1STest_consistent,
          hydrogenLadderRatioTest_consistent⟩

/-! ## Type checks and guards -/

#check hydrogen_1s_3s_grinin2020
#check hydrogen_ladder_ratio_1s3s_1s2s
#check hydrogen_lamb_1s_berkeland1995
#check muonium_1s_2s_meyer2000
#check positronium_1s_2s_fee1993
#check hydrogen_like_ladder_dimensions
#check hydrogen_ladder_ratio_is_quotient
#check hydrogen_ladder_ratio_uncertainty_conservative
#check ladder_ratio_1s3s_over_1s2s_matches_derived
#check ladder_ratio_reduced_mass_cancels
#check ladder_band_lock
#check hydrogenLadderRatioTest_consistent
#check ladder_ratio_not_consistent_at_1e6
#check ladder_ratio_fine_structure_resolved
#check hydrogen_1s_3s_reducedMass_matches_derived
#check hydrogen1S3SReducedMassTest_consistent
#check hydrogen_1s_3s_infiniteMass_bohr_falsified
#check lamb_1s_band_matches_derived
#check lamb_residual_MHz_in_sandwich_band
#check lamb_1s_residual_brackets
#check hydrogenLamb1STest_consistent
#check lamb_1s_falsifies_dirac
#check muoniumPrediction_1s_2s_matches_derived
#check muoniumReducedMassTest_consistent
#check muonium_residual_bracket
#check muonium_infiniteMass_bohr_falsified
#check positroniumPrediction_1s_2s_matches_derived
#check positroniumBohrTest_consistent
#check positronium_naive_not_consistent_at_3e5
#check positronium_residual_bracket
#check ladder_s998_positronium_to_hydrogen_bohr_ratios_and_muonium_recoil_matches_derived
#check ladder_s998_lamb_sandwich_width_and_four_species_consistency_matches_derived
#check ladder_s1002_1s3s_to_1s2s_recoil_ratio_and_positronium_bohr_sum_matches_derived
#check ladder_s1002_muonium_vs_hydrogen_recoil_ratio_and_lamb_sandwich_midpoint_matches_derived
#check ladder_s1006_1s3s_bohr_excess_and_positronium_1s3s_scaling_matches_derived
#check ladder_s1006_lamb_sandwich_corner_ratio_and_muonium_positronium_gap_matches_derived
#check ladder_s1010_bohr_ps_sum_matches_derived
#check ladder_s1010_lamb_margins_matches_derived

/-- Concrete instantiation of the constants-free identity on the CODATA Rydberg frequency
    (Core Principle 6). -/
example :
    rydbergTransition rydbergFrequency.value 1 3 (by norm_num) (by norm_num) /
      rydbergTransition rydbergFrequency.value 1 2 (by norm_num) (by norm_num) = 32 / 27 :=
   ladder_ratio_1s3s_over_1s2s_matches_derived _ (by simp [rydbergFrequency])

assert_no_sorry hydrogen_like_ladder_dimensions
assert_no_sorry hydrogen_ladder_ratio_is_quotient
assert_no_sorry hydrogen_ladder_ratio_uncertainty_conservative
assert_no_sorry ladder_ratio_1s3s_over_1s2s_matches_derived
assert_no_sorry ladder_ratio_arithmetic
assert_no_sorry ladder_ratio_reduced_mass_cancels
assert_no_sorry ladder_band_lock
assert_no_sorry ladder_rival_band_edges_matches_derived
assert_no_sorry hydrogenLadderRatioTest_consistent
assert_no_sorry ladder_ratio_not_consistent_at_1e6
assert_no_sorry pure_n2_ladder_at_1e6_refuted
assert_no_sorry ladder_ratio_fine_structure_resolved
assert_no_sorry hydrogen_1s_3s_reducedMass_matches_derived
assert_no_sorry hydrogen_1s_3s_band_lock
assert_no_sorry hydrogen_1s_3s_bohr_band_matches_derived
assert_no_sorry hydrogen1S3SReducedMassTest_consistent
assert_no_sorry hydrogen_1s_3s_infiniteMass_bohr_falsified
assert_no_sorry infiniteMass_bohr_theory_refuted_by_1s_3s
assert_no_sorry lamb_1s_band_matches_derived
assert_no_sorry lamb_residual_MHz_in_sandwich_band
assert_no_sorry lamb_1s_residual_brackets
assert_no_sorry hydrogenLamb1STest_consistent
assert_no_sorry lamb_1s_falsifies_dirac
assert_no_sorry dirac_1s_degeneracy_refuted
assert_no_sorry muonium_mass_ratio_bracket
assert_no_sorry muoniumPrediction_1s_2s_matches_derived
assert_no_sorry muonium_band_lock
assert_no_sorry muonium_bohr_band_matches_derived
assert_no_sorry muoniumReducedMassTest_consistent
assert_no_sorry muonium_residual_bracket
assert_no_sorry muonium_infiniteMass_bohr_falsified
assert_no_sorry infiniteMass_bohr_theory_refuted_by_muonium
assert_no_sorry positroniumPrediction_1s_2s_matches_derived
assert_no_sorry positronium_band_edges_matches_derived
assert_no_sorry positroniumBohrTest_consistent
assert_no_sorry positronium_naive_not_consistent_at_3e5
assert_no_sorry bohr_positronium_at_hydrogen_tolerance_refuted
assert_no_sorry positronium_residual_bracket
assert_no_sorry ladder_s998_positronium_to_hydrogen_bohr_ratios_and_muonium_recoil_matches_derived
assert_no_sorry ladder_s998_lamb_sandwich_width_and_four_species_consistency_matches_derived
assert_no_sorry ladder_s1002_1s3s_to_1s2s_recoil_ratio_and_positronium_bohr_sum_matches_derived
assert_no_sorry ladder_s1002_muonium_vs_hydrogen_recoil_ratio_and_lamb_sandwich_midpoint_matches_derived
assert_no_sorry ladder_s1006_1s3s_bohr_excess_and_positronium_1s3s_scaling_matches_derived
assert_no_sorry ladder_s1006_lamb_sandwich_corner_ratio_and_muonium_positronium_gap_matches_derived
assert_no_sorry ladder_s1010_bohr_ps_sum_matches_derived
assert_no_sorry ladder_s1010_lamb_margins_matches_derived

assert_pure_kernel hydrogen_like_ladder_dimensions
assert_pure_kernel hydrogen_ladder_ratio_is_quotient
assert_pure_kernel hydrogen_ladder_ratio_uncertainty_conservative
assert_pure_kernel ladder_ratio_1s3s_over_1s2s_matches_derived
assert_pure_kernel ladder_ratio_arithmetic
assert_pure_kernel ladder_ratio_reduced_mass_cancels
assert_pure_kernel ladder_band_lock
assert_pure_kernel ladder_rival_band_edges_matches_derived
assert_pure_kernel hydrogenLadderRatioTest_consistent
assert_pure_kernel ladder_ratio_not_consistent_at_1e6
assert_pure_kernel pure_n2_ladder_at_1e6_refuted
assert_pure_kernel ladder_ratio_fine_structure_resolved
assert_pure_kernel hydrogen_1s_3s_reducedMass_matches_derived
assert_pure_kernel hydrogen_1s_3s_band_lock
assert_pure_kernel hydrogen_1s_3s_bohr_band_matches_derived
assert_pure_kernel hydrogen1S3SReducedMassTest_consistent
assert_pure_kernel hydrogen_1s_3s_infiniteMass_bohr_falsified
assert_pure_kernel infiniteMass_bohr_theory_refuted_by_1s_3s
assert_pure_kernel lamb_1s_band_matches_derived
assert_pure_kernel lamb_residual_MHz_in_sandwich_band
assert_pure_kernel lamb_1s_residual_brackets
assert_pure_kernel hydrogenLamb1STest_consistent
assert_pure_kernel lamb_1s_falsifies_dirac
assert_pure_kernel dirac_1s_degeneracy_refuted
assert_pure_kernel muonium_mass_ratio_bracket
assert_pure_kernel muoniumPrediction_1s_2s_matches_derived
assert_pure_kernel muonium_band_lock
assert_pure_kernel muonium_bohr_band_matches_derived
assert_pure_kernel muoniumReducedMassTest_consistent
assert_pure_kernel muonium_residual_bracket
assert_pure_kernel muonium_infiniteMass_bohr_falsified
assert_pure_kernel infiniteMass_bohr_theory_refuted_by_muonium
assert_pure_kernel positroniumPrediction_1s_2s_matches_derived
assert_pure_kernel positronium_band_edges_matches_derived
assert_pure_kernel positroniumBohrTest_consistent
assert_pure_kernel positronium_naive_not_consistent_at_3e5
assert_pure_kernel bohr_positronium_at_hydrogen_tolerance_refuted
assert_pure_kernel positronium_residual_bracket
assert_pure_kernel ladder_s998_positronium_to_hydrogen_bohr_ratios_and_muonium_recoil_matches_derived
assert_pure_kernel ladder_s998_lamb_sandwich_width_and_four_species_consistency_matches_derived
assert_pure_kernel ladder_s1002_1s3s_to_1s2s_recoil_ratio_and_positronium_bohr_sum_matches_derived
assert_pure_kernel ladder_s1002_muonium_vs_hydrogen_recoil_ratio_and_lamb_sandwich_midpoint_matches_derived
assert_pure_kernel ladder_s1006_1s3s_bohr_excess_and_positronium_1s3s_scaling_matches_derived
assert_pure_kernel ladder_s1006_lamb_sandwich_corner_ratio_and_muonium_positronium_gap_matches_derived
assert_pure_kernel ladder_s1010_bohr_ps_sum_matches_derived
assert_pure_kernel ladder_s1010_lamb_margins_matches_derived

end PhysProof
