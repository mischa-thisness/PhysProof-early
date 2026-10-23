/- @dashboard
id: hydrogen_spectrum_test
label: Hydrogen Spectrum — Computable Bohr Ladder vs NIST Lines
domain: particle_physics
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction, computable_hydrogen
desc: The computable Bohr ladder of PhysProof/Computable/HydrogenSpectrum.lean meets three real NIST data — the Lyman-α and Balmer-α vacuum wavelengths and the ionization energy of hydrogen. The Rydberg literal 136057/10000 eV is pinned to the CODATA-2018 Rydberg frequency through the SI-exact e/h; the three Bohr numbers are locked to the formulas that produce them; the reduced-mass Bohr predictions land inside a fine-structure-sized tolerance (3e-5) of the NIST data while the infinite-mass Bohr model, granted the same tolerance, is refuted at every line; and the ionization energy is sandwiched between the reduced-mass Bohr rung and the Dirac α²/4 rung, the gap being the size of the 1S Lamb shift.
relevance: This is the first benchmark that reaches the computable module — the file whose whole point is that formal physics should compute numbers. Before session 889 its three "Measurements" were the Bohr formula wearing a CODATA DOI, invisible to the benchmark (outside the extractor's Validation glob), with a transition function whose sign was inverted (hydrogenTransition 2 1 evaluated to −10.2 eV against its own Expected comment). Now the numbers are derived where the theory permits (every lock is a kernel-checked rational identity) and tested where it does not (the NIST lines could have failed and did not; the infinite-mass rival could have survived and did not). The correction ladder — Bohr, reduced mass, Dirac, Lamb — is stated as kernel-checked inequalities, each rung landing closer to the datum. Domain particle_physics gains three real benchmarks.
diffRationale: Six Measurement records (three derived Bohr values relabelled honestly with doi empty, three NIST data), three TestablePrediction instances with consistency proofs, four matches_derived locks, three infinite-mass falsifiers plus one modus-tollens chain, one Dirac sandwich — all closed by norm_num over ℚ. No sorrys, kernel axioms only.
ref: NIST Atomic Spectra Database (NIST SRD 78), H I lines and ionization energy; CODATA 2018/2022 via SpectralTest and ParticleZooTest
url: https://doi.org/10.18434/T4W30F
links:
  - NIST Atomic Spectra Database (SRD 78), H I lines and ionization energies | https://doi.org/10.18434/T4W30F | paper
  - CODATA 2022 recommended values (Mohr, Newell, Taylor, Tiesinga) | https://doi.org/10.1103/RevModPhys.97.025002 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Think of a ladder whose rungs are supposed to sit exactly where a real staircase has its steps. The computable module builds the ladder from one number — the Rydberg energy, written as a plain fraction — and this file walks it over to the staircase that NIST actually measured. First it checks the fraction against the official Rydberg value (it is the official value rounded to four decimals, a hair high). Then it checks that the three ladder rungs are really where the formula says (the sign of the transition function had been backwards, so one rung had been hanging below the floor). Then it corrects the ladder for the fact that the proton is not infinitely heavy, and shows the corrected rungs land within a hair's breadth of the measured steps, while the uncorrected ladder misses every step by three hundred times the measurement error. Finally, for the top step — the energy to tear the electron off — it shows the true value lies strictly between the mass-corrected rung and the next, relativistic rung, and that the gap between them is the size of the famous Lamb shift.
confidence: 82
breaks: The ladder image treats the corrections as independent rungs; physically they are successive terms of one expansion in α, and the residual after the Dirac rung is named (Lamb shift) but not derived or measured here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="14" y1="66" x2="14" y2="12" stroke="var(--text2)"/>
  <line x1="34" y1="66" x2="34" y2="12" stroke="var(--text2)"/>
  <line x1="14" y1="62" x2="34" y2="62" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="14" y1="40" x2="34" y2="40" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="14" y1="30" x2="34" y2="30" stroke="var(--green)" stroke-width="2"/>
  <line x1="14" y1="25" x2="34" y2="25" stroke="var(--green)"/>
  <line x1="14" y1="22" x2="34" y2="22" stroke="var(--green)"/>
  <line x1="48" y1="62" x2="70" y2="62" stroke="var(--text2)" stroke-width="2.4"/>
  <line x1="48" y1="40" x2="70" y2="40" stroke="var(--text2)" stroke-width="2.2"/>
  <line x1="48" y1="30" x2="70" y2="30" stroke="var(--text2)" stroke-width="2"/>
  <line x1="48" y1="25" x2="70" y2="25" stroke="var(--text2)"/>
  <line x1="48" y1="22" x2="70" y2="22" stroke="var(--text2)"/>
  <path d="M36 51 L46 51" stroke="var(--green)" stroke-width="2"/>
  <path d="M43 48 L46 51 L43 54" stroke="var(--green)" stroke-width="2"/>
</svg>
-/
/- @experiment
- name: hydrogen_ground_state_energy
  display_name: "Hydrogen ground state energy — Bohr model, derived (not a datum)"
  lean_def: hydrogen_ground_state_energy
  value: -13.6057
  uncertainty: 0.01
  unit: "eV"
  theory_bound: "[-13.62, -13.59]"
  theory_bound_name: "hydrogen_ground_state_consistent (band contains the NIST ionization energy: hydrogen_ground_state_band_contains_nist)"
  pass: true
  reference: "Derived: hydrogenEnergy 1 = -rydbergEnergy_eV, kernel-checked by hydrogen_ground_state_matches_derived; not a measurement"
  doi: ""
  year: 2026
  lab: "PhysProof (Bohr-model derivation from the computable module; not a measurement)"
  witness_level: intended
- name: hydrogen_lyman_alpha
  display_name: "Hydrogen Lyman-alpha energy — Bohr model, derived (not a datum)"
  lean_def: hydrogen_lyman_alpha
  value: 10.204275
  uncertainty: 0.01
  unit: "eV"
  theory_bound: "[10.19, 10.22]"
  theory_bound_name: "hydrogen_lyman_alpha_consistent (band contains the NIST line energy: hydrogen_lyman_alpha_band_contains_nist)"
  pass: true
  reference: "Derived: hydrogenTransition 2 1 = 3/4 · rydbergEnergy_eV, kernel-checked by hydrogen_lyman_alpha_matches_derived; not a measurement"
  doi: ""
  year: 2026
  lab: "PhysProof (Bohr-model derivation from the computable module; not a measurement)"
  witness_level: intended
- name: hydrogen_balmer_alpha
  display_name: "Hydrogen Balmer-alpha energy — Bohr model, derived (not a datum)"
  lean_def: hydrogen_balmer_alpha
  value: 1.8896805556
  uncertainty: 0.01
  unit: "eV"
  theory_bound: "[1.87, 1.90]"
  theory_bound_name: "hydrogen_balmer_alpha_consistent (band contains the NIST line energy: hydrogen_balmer_alpha_band_contains_nist)"
  pass: true
  reference: "Derived: hydrogenTransition 3 2 = 5/36 · rydbergEnergy_eV, kernel-checked by hydrogen_balmer_alpha_matches_derived; not a measurement"
  doi: ""
  year: 2026
  lab: "PhysProof (Bohr-model derivation from the computable module; not a measurement)"
  witness_level: intended
- name: hydrogen_lyman_alpha_nist
  display_name: "Hydrogen Lyman-alpha vacuum wavelength (NIST ASD, n = 2 -> 1 unresolved)"
  lean_def: hydrogen_lyman_alpha_nist
  value: 121.56701
  uncertainty: 0.00021
  unit: "nm (vacuum wavelength)"
  theory_bound: "[121.56474, 121.57203]"
  theory_bound_name: "lymanAlphaReducedMassTest_consistent (Bohr + reduced mass, tolerance 3e-5; infinite-mass Bohr refuted by lymanAlpha_infiniteMass_bohr_falsified)"
  pass: true
  reference: "NIST Atomic Spectra Database (NIST SRD 78), H I lines, observed vacuum wavelength 121.56701(21) nm (Ritz 121.56701(15) nm)"
  doi: "10.18434/T4W30F"
  year: 2026
  lab: "NIST Atomic Spectra Database (critical compilation; accessed 2026-08)"
  witness_level: intended
- name: hydrogen_balmer_alpha_nist
  display_name: "Hydrogen Balmer-alpha vacuum wavelength (NIST ASD, n = 3 -> 2 unresolved)"
  lean_def: hydrogen_balmer_alpha_nist
  value: 656.460
  uncertainty: 0.003
  unit: "nm (vacuum wavelength)"
  theory_bound: "[656.4496, 656.4889]"
  theory_bound_name: "balmerAlphaReducedMassTest_consistent (Bohr + reduced mass, tolerance 3e-5; infinite-mass Bohr refuted by balmerAlpha_infiniteMass_bohr_falsified)"
  pass: true
  reference: "NIST Atomic Spectra Database (NIST SRD 78), H I lines, observed vacuum wavelength 656.460(3) nm (Ritz 656.4632(7) nm; the familiar 656.279 nm is the AIR wavelength)"
  doi: "10.18434/T4W30F"
  year: 2026
  lab: "NIST Atomic Spectra Database (critical compilation; accessed 2026-08)"
  witness_level: intended
- name: hydrogen_ionization_nist
  display_name: "Hydrogen ionization energy (NIST ASD, H I 1s)"
  lean_def: hydrogen_ionization_nist
  value: 13.598434599702
  uncertainty: 1.2e-11
  unit: "eV"
  theory_bound: "[13.597887, 13.598702]"
  theory_bound_name: "hydrogenIonizationReducedMassTest_consistent (Bohr + reduced mass, tolerance 3e-5; datum-precision statement is hydrogen_ionization_dirac_sandwich)"
  pass: true
  reference: "NIST Atomic Spectra Database (NIST SRD 78), Ionization Energies, H I: 13.598 434 599 702(12) eV"
  doi: "10.18434/T4W30F"
  year: 2026
  lab: "NIST Atomic Spectra Database (critical compilation; accessed 2026-08)"
  witness_level: intended
-/
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.ParticlePhysics.SpectralTest
import PhysProof.Validation.ParticleZooTest
import PhysProof.Computable.HydrogenSpectrum
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false
namespace PhysProof

open PhysProof.Computable (rydbergEnergy_eV hydrogenEnergy hydrogenTransition)

/-! # The hydrogen spectrum — the computable Bohr ladder against NIST (session 889)

`PhysProof/Computable/HydrogenSpectrum.lean` computes the Bohr levels
`E_n = -E_R / n²` from the single rational `rydbergEnergy_eV = 136057/10000`.
Until session 889 that module carried three `Measurement` records of its own
numbers under a CODATA DOI, outside the benchmark extractor's glob, and its
`hydrogenTransition` had the sign of its docstring inverted. This file is the
honest home for that empirical layer:

1. **The Rydberg literal is locked** to the CODATA-2018 Rydberg frequency
   (`rydbergFrequency`, `SpectralTest`) through the SI-exact `e/h`
   (`rydbergEnergy_eV_matches_derived`) — the literal is the CODATA value
   rounded *up* at the fourth decimal, `6.877×10⁻⁶ eV` high.
2. **The three Bohr numbers are locked** to the formulas that produce them
   (`hydrogen_*_matches_derived`); their records are relabelled *derived*
   (`doi := ""`) and their consistency bands tightened tenfold to bands that
   provably contain the corresponding NIST datum.
3. **Three real NIST data** — the Lyman-α and Balmer-α vacuum wavelengths and
   the ionization energy — are tested against the *reduced-mass* Bohr
   prediction (`μ/m_e = m_p/(m_p+m_e)` from the CODATA-2022 masses in
   `ParticleZooTest`) at a fine-structure-sized tolerance `3×10⁻⁵`
   (`α²/2 ≈ 2.7×10⁻⁵`). All three pass. The *infinite-mass* Bohr model,
   granted the same tolerance, is refuted at all three (`*_infiniteMass_bohr_falsified`):
   the reduced-mass correction is `5.4×10⁻⁴` relative, eighteen tolerances wide.
4. **The correction ladder for the ionization energy** is kernel-checked
   (`hydrogen_ionization_dirac_sandwich`): the NIST value lies strictly
   between the reduced-mass Bohr rung and the Dirac `α²/4` rung, `1.47×10⁻⁴ eV`
   above the first and `3.37×10⁻⁵ eV` below the second — the latter gap being
   the size of the 1S Lamb shift (`≈ 8.17 GHz ≈ 3.38×10⁻⁵ eV`, named, not encoded).

## What is derived and what is asserted
Every lock is a rational identity or inequality closed by `norm_num`; the
tolerance `3×10⁻⁵` and the six band literals are *asserted* (and each band is
proved to sit inside the tolerance band and to contain its prediction). The
NIST numbers are data. Nothing here derives the Lamb shift.

## Units
Wavelengths are **vacuum** wavelengths in nm (the ASD's `656.279 nm` Hα is the
*air* value — a 0.18 nm trap); the conversion `hc/e = 1239.841984… eV·nm` is
SI-exact (`hcOverE_eVnm`), coherent with `eOverH_HzPerEV` via
`hcOverE_mul_eOverH_eq_c`.
-/

/-! ## The SI-exact conversion `hc/e` -/

/-- The SI-exact `hc/e` in eV·nm: `662607015·299792458 / (1602176634·10⁵)`
    `≈ 1239.8419843 eV·nm`, from the 2019-SI defined values of `h`, `c`, `e` —
    the same literals as `eOverH_HzPerEV` in `SpectralTest`. -/
def hcOverE_eVnm : ℚ := 662607015 * 299792458 / (1602176634 * 10 ^ 5)

theorem hcOverE_eVnm_bracket :
    (1239841984 : ℚ) / 10 ^ 6 < hcOverE_eVnm ∧ hcOverE_eVnm < (1239841985 : ℚ) / 10 ^ 6 := by
  unfold hcOverE_eVnm
  constructor <;> norm_num

/-- `(hc/e)·(e/h) = c` exactly, in nm/s: the two SI-exact conversion constants of
    the empirical layer are coherent. -/
theorem hcOverE_mul_eOverH_eq_c :
    hcOverE_eVnm * eOverH_HzPerEV = 299792458 * 10 ^ 9 := by
  unfold hcOverE_eVnm eOverH_HzPerEV
  norm_num

/-! ## The Rydberg literal, locked to CODATA -/

/-- The CODATA-2018 Rydberg frequency `R∞c` (`rydbergFrequency`, `±6400 Hz`)
    converted to eV through the SI-exact `e/h`: `13.6056931229939… eV`. -/
def rydbergEnergy_codata_eV : ℚ := rydbergFrequency.value / eOverH_HzPerEV

/-- **The computable module's Rydberg literal is the CODATA value rounded up at
    the fourth decimal.** Truncation-tolerance form: the CODATA-derived energy
    lies in `(13.6056931, 13.6056932)` and the literal `13.6057` sits above it by
    `0 < Δ < 10⁻⁵ eV` (actual `Δ = 6.877×10⁻⁶ eV`).

    **Honest scope:** `Δ` is `2.6×10⁵` standard deviations of the `±6400 Hz`
    datum (`σ = 2.65×10⁻¹¹ eV`), so a σ-containment claim would be FALSE; what
    is true, and locked here, is that the literal is a 5-significant-figure
    rounding of the datum. Every downstream Bohr number inherits this
    `5×10⁻⁷` relative bias — negligible against the `3×10⁻⁵` tolerance used
    below, and stated where it matters (`hydrogen_ionization_dirac_sandwich`
    uses `rydbergEnergy_codata_eV`, not the literal). -/
theorem rydbergEnergy_eV_matches_derived :
    (136056931 : ℚ) / 10 ^ 7 < rydbergEnergy_codata_eV ∧
    rydbergEnergy_codata_eV < (136056932 : ℚ) / 10 ^ 7 ∧
    0 < rydbergEnergy_eV - rydbergEnergy_codata_eV ∧
    rydbergEnergy_eV - rydbergEnergy_codata_eV < 1 / 10 ^ 5 := by
  unfold rydbergEnergy_codata_eV eOverH_HzPerEV rydbergEnergy_eV
  simp only [rydbergFrequency]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-! ## The three Bohr numbers — derived records, moved here from the computable module

These are `Measurement` records only so that the consistency API can speak about
them; their `source` says *derived* and their `doi` is empty. The `±0.01 eV` is the
Bohr model's own error budget (reduced mass `≈ 7×10⁻³ eV` on the ground state,
fine structure and Lamb shift below `2×10⁻⁴ eV`), not a measurement uncertainty. -/

-- hygiene-ok: exact rational output of `hydrogenEnergy 1 = -rydbergEnergy_eV`; the
-- ±0.01 eV is the Bohr model's error budget, not a measurement uncertainty.
/-- Hydrogen ground-state energy in the Bohr model, `-E_R = -13.6057 eV` — DERIVED
    from `hydrogenEnergy 1`, not a datum (`hydrogen_ground_state_matches_derived`).
    Before s889 this record lived in the computable module under a CODATA DOI. -/
def hydrogen_ground_state_energy : Measurement where
  experimentName := "Hydrogen ground state energy — Bohr model, derived (not a datum)"
  source := "derived"
  doi := ""
  year := 2026
  value := - 136057 / 10000    -- -13.6057 eV = -rydbergEnergy_eV
  uncertainty := 1 / 100       -- ± 0.01 eV: the Bohr model's error budget
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

-- hygiene-ok: exact rational output of `hydrogenTransition 2 1 = 3/4 · rydbergEnergy_eV`;
-- the ±0.01 eV is the Bohr model's error budget, not a measurement uncertainty.
/-- Hydrogen Lyman-α energy in the Bohr model, `E_2 - E_1 = ¾ E_R = 10.204275 eV` —
    DERIVED from `hydrogenTransition 2 1`, not a datum
    (`hydrogen_lyman_alpha_matches_derived`). The pre-s889 literal `3·136057/40000`
    was the same number; the sign of `hydrogenTransition` was not. -/
def hydrogen_lyman_alpha : Measurement where
  experimentName := "Hydrogen Lyman-alpha energy — Bohr model, derived (not a datum)"
  source := "derived"
  doi := ""
  year := 2026
  value := 408171 / 40000    -- 10.204275 eV = 3/4 · rydbergEnergy_eV
  uncertainty := 1 / 100     -- ± 0.01 eV: the Bohr model's error budget
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

-- hygiene-ok: exact rational output of `hydrogenTransition 3 2 = 5/36 · rydbergEnergy_eV`;
-- the ±0.01 eV is the Bohr model's error budget, not a measurement uncertainty.
/-- Hydrogen Balmer-α energy in the Bohr model, `E_3 - E_2 = (5/36) E_R = 1.88968… eV` —
    DERIVED from `hydrogenTransition 3 2`, not a datum
    (`hydrogen_balmer_alpha_matches_derived`). -/
def hydrogen_balmer_alpha : Measurement where
  experimentName := "Hydrogen Balmer-alpha energy — Bohr model, derived (not a datum)"
  source := "derived"
  doi := ""
  year := 2026
  value := 136057 / 72000    -- 1.888680555… eV = 5/36 · rydbergEnergy_eV
  uncertainty := 1 / 100     -- ± 0.01 eV: the Bohr model's error budget
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- **Lock:** the ground-state record IS `hydrogenEnergy 1`, and that IS `-E_R`. -/
theorem hydrogen_ground_state_matches_derived :
    hydrogen_ground_state_energy.value = hydrogenEnergy 1 ∧
    hydrogenEnergy 1 = - rydbergEnergy_eV := by
  constructor <;> norm_num [hydrogen_ground_state_energy, hydrogenEnergy, rydbergEnergy_eV]

/-- **Lock:** the Lyman-α record IS `hydrogenTransition 2 1`, and that IS `¾ E_R`.
    This is the theorem that was FALSE before the s889 sign fix in the computable
    module (`hydrogenTransition 2 1` evaluated to `-408171/40000`); flip-tested. -/
theorem hydrogen_lyman_alpha_matches_derived :
    hydrogen_lyman_alpha.value = hydrogenTransition 2 1 ∧
    hydrogenTransition 2 1 = 3 / 4 * rydbergEnergy_eV := by
  constructor <;> norm_num [hydrogen_lyman_alpha, hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Lock:** the Balmer-α record IS `hydrogenTransition 3 2`, and that IS `(5/36) E_R`. -/
theorem hydrogen_balmer_alpha_matches_derived :
    hydrogen_balmer_alpha.value = hydrogenTransition 3 2 ∧
    hydrogenTransition 3 2 = 5 / 36 * rydbergEnergy_eV := by
  constructor <;> norm_num [hydrogen_balmer_alpha, hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-! ## The three real NIST data -/

/-- Lyman-α: the unresolved `n = 2 → 1` (1s–2p) line of H I, observed **vacuum**
    wavelength `121.56701 ± 0.00021 nm` (NIST ASD, H I lines; Ritz value
    `121.56701 ± 0.00015 nm`). The fine-structure components (2p½, 2p3/2) are
    listed separately by the ASD and are not resolved in this datum; the
    `2s–1s` two-photon/M1 line at `121.5673123 nm` is a different transition. -/
def hydrogen_lyman_alpha_nist : Measurement where
  experimentName := "Hydrogen Lyman-alpha (H I n = 2 -> 1, fine structure unresolved) vacuum wavelength"
  source := "NIST Atomic Spectra Database (NIST SRD 78), H I lines, observed vacuum wavelength; accessed 2026-08"
  doi := "10.18434/T4W30F"
  year := 2026
  value := 12156701 / 100000   -- 121.56701 nm (vacuum)
  uncertainty := 21 / 100000   -- ± 0.00021 nm (ASD observed-wavelength uncertainty)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.length_

/-- Balmer-α (Hα): the unresolved `n = 3 → 2` line of H I, observed **vacuum**
    wavelength `656.460 ± 0.003 nm` (NIST ASD; Ritz `656.4632 ± 0.0007 nm`).
    **Trap:** the textbook `656.279 nm` is the AIR wavelength — 0.18 nm lower,
    sixty times this datum's uncertainty. -/
def hydrogen_balmer_alpha_nist : Measurement where
  experimentName := "Hydrogen Balmer-alpha (H I n = 3 -> 2, fine structure unresolved) vacuum wavelength"
  source := "NIST Atomic Spectra Database (NIST SRD 78), H I lines, observed vacuum wavelength; accessed 2026-08"
  doi := "10.18434/T4W30F"
  year := 2026
  value := 656460 / 1000   -- 656.460 nm (vacuum)
  uncertainty := 3 / 1000  -- ± 0.003 nm
  uncertainty_nonneg := by norm_num
  dimension := Dimension.length_

/-- Ionization energy of atomic hydrogen from the `1s ²S₁/₂` ground state:
    `13.598 434 599 702(12) eV` (NIST ASD, Ionization Energies table). -/
def hydrogen_ionization_nist : Measurement where
  experimentName := "Hydrogen ionization energy (H I 1s ground state)"
  source := "NIST Atomic Spectra Database (NIST SRD 78), Ionization Energies, H I; accessed 2026-08"
  doi := "10.18434/T4W30F"
  year := 2026
  value := 13598434599702 / 10 ^ 12   -- 13.598434599702 eV
  uncertainty := 12 / 10 ^ 12          -- ± 1.2e-11 eV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-! ## The derived records' consistency bands — tightened tenfold, and each
provably contains the NIST datum it stands in for

The old bands (`[-14,-13]`, `[10,11]`, `[1.8,2.0]`) could not fail. The new ones
are the Bohr interval's minimal enclosing 2-decimal band; `*_band_contains_nist`
shows the real datum (converted through the SI-exact `hc/e` where it is a
wavelength) lies in the same band, so "consistent" means the Bohr number and the
measured number are within the Bohr model's own error budget of each other. -/

theorem hydrogen_ground_state_consistent :
    hydrogen_ground_state_energy.consistentWith (Set.Icc (-1362 / 100) (-1359 / 100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [hydrogen_ground_state_energy]; norm_num)
    (by simp [hydrogen_ground_state_energy]; norm_num)

theorem hydrogen_lyman_alpha_consistent :
    hydrogen_lyman_alpha.consistentWith (Set.Icc (1019 / 100) (1022 / 100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [hydrogen_lyman_alpha]; norm_num)
    (by simp [hydrogen_lyman_alpha]; norm_num)

theorem hydrogen_balmer_alpha_consistent :
    hydrogen_balmer_alpha.consistentWith (Set.Icc (187 / 100) (190 / 100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [hydrogen_balmer_alpha]; norm_num)
    (by simp [hydrogen_balmer_alpha]; norm_num)

/-- The NIST ionization energy (negated: a binding energy) lies in the ground-state band. -/
theorem hydrogen_ground_state_band_contains_nist :
    - hydrogen_ionization_nist.value ∈ Set.Icc (-1362 / 100 : ℚ) (-1359 / 100) := by
  simp only [hydrogen_ionization_nist, Set.mem_Icc]
  constructor <;> norm_num

/-- The NIST Lyman-α line, converted through the SI-exact `hc/e`
    (`10.19884 eV`), lies in the Lyman-α band. -/
theorem hydrogen_lyman_alpha_band_contains_nist :
    hcOverE_eVnm / hydrogen_lyman_alpha_nist.value ∈ Set.Icc (1019 / 100 : ℚ) (1022 / 100) := by
  simp only [hydrogen_lyman_alpha_nist, hcOverE_eVnm, Set.mem_Icc]
  constructor <;> norm_num

/-- The NIST Balmer-α line, converted through the SI-exact `hc/e`
    (`1.88868 eV`), lies in the Balmer-α band. -/
theorem hydrogen_balmer_alpha_band_contains_nist :
    hcOverE_eVnm / hydrogen_balmer_alpha_nist.value ∈ Set.Icc (187 / 100 : ℚ) (190 / 100) := by
  simp only [hydrogen_balmer_alpha_nist, hcOverE_eVnm, Set.mem_Icc]
  constructor <;> norm_num

/-! ## Reduced mass: the Bohr model that can meet the data

`E_n = -(μ/m_e) E_R / n²` with `μ/m_e = m_p/(m_p + m_e)`, from the CODATA-2022
masses landed in `ParticleZooTest` (`electron_mass_mev`, `proton_mass_mev`). -/

/-- `μ/m_e = m_p/(m_p + m_e) = 0.99945567942…` from the landed CODATA-2022 masses. -/
def reducedMassFactor : ℚ :=
  proton_mass_mev.value / (proton_mass_mev.value + electron_mass_mev.value)

theorem reducedMassFactor_bracket :
    (99945 : ℚ) / 100000 < reducedMassFactor ∧ reducedMassFactor < (99946 : ℚ) / 100000 := by
  unfold reducedMassFactor
  simp only [proton_mass_mev, electron_mass_mev]
  constructor <;> norm_num

/-- The tolerance granted to the Bohr model when it meets a NIST datum: `3×10⁻⁵`
    relative, just above the fine-structure scale `α²/2 ≈ 2.66×10⁻⁵` of the
    corrections the Bohr formula omits (Dirac fine structure, Lamb shift). It is
    eighteen times SMALLER than the reduced-mass correction `m_e/m_p = 5.4×10⁻⁴`,
    which is why the infinite-mass model fails below and the reduced-mass model
    passes. -/
def bohrTolerance : ℚ := 3 / 10 ^ 5

/-- Infinite-mass Bohr Lyman-α wavelength `hc/(e·¾E_R) = 121.50221 nm`. -/
def lymanAlpha_bohr_nm : ℚ := hcOverE_eVnm / hydrogenTransition 2 1
/-- Reduced-mass Bohr Lyman-α wavelength `121.56838 nm`. -/
def lymanAlpha_reducedMass_nm : ℚ := hcOverE_eVnm / (hydrogenTransition 2 1 * reducedMassFactor)
/-- Infinite-mass Bohr Balmer-α wavelength `656.11194 nm`. -/
def balmerAlpha_bohr_nm : ℚ := hcOverE_eVnm / hydrogenTransition 3 2
/-- Reduced-mass Bohr Balmer-α wavelength `656.46927 nm`. -/
def balmerAlpha_reducedMass_nm : ℚ := hcOverE_eVnm / (hydrogenTransition 3 2 * reducedMassFactor)
/-- Reduced-mass Bohr ionization energy `E_R · μ/m_e = 13.598294 eV` (literal `E_R`). -/
def ionization_reducedMass_eV : ℚ := rydbergEnergy_eV * reducedMassFactor

/-- **Band lock (Lyman-α, reduced mass).** The literal band `[121.56474, 121.57203]`
    sits inside the tolerance band `λ_red·(1 ± 3×10⁻⁵)` and contains `λ_red`. -/
theorem lymanAlpha_reducedMass_band_lock :
    lymanAlpha_reducedMass_nm * (1 - bohrTolerance) < 12156474 / 100000 ∧
    (12157203 : ℚ) / 100000 < lymanAlpha_reducedMass_nm * (1 + bohrTolerance) ∧
    (12156474 : ℚ) / 100000 < lymanAlpha_reducedMass_nm ∧
    lymanAlpha_reducedMass_nm < 12157203 / 100000 := by
  unfold lymanAlpha_reducedMass_nm hcOverE_eVnm reducedMassFactor bohrTolerance
  simp only [proton_mass_mev, electron_mass_mev]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Band lock (Lyman-α, infinite mass).** The literal band `[121.49857, 121.50585]`
    sits inside `λ_∞·(1 ± 3×10⁻⁵)` and contains `λ_∞` — the same tolerance the
    reduced-mass model is granted. -/
theorem lymanAlpha_bohr_band_lock :
    lymanAlpha_bohr_nm * (1 - bohrTolerance) < 12149857 / 100000 ∧
    (12150585 : ℚ) / 100000 < lymanAlpha_bohr_nm * (1 + bohrTolerance) ∧
    (12149857 : ℚ) / 100000 < lymanAlpha_bohr_nm ∧
    lymanAlpha_bohr_nm < 12150585 / 100000 := by
  unfold lymanAlpha_bohr_nm hcOverE_eVnm bohrTolerance
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Band lock (Balmer-α, reduced mass).** `[656.4496, 656.4889]` inside
    `λ_red·(1 ± 3×10⁻⁵)`, containing `λ_red`. -/
theorem balmerAlpha_reducedMass_band_lock :
    balmerAlpha_reducedMass_nm * (1 - bohrTolerance) < 6564496 / 10000 ∧
    (6564889 : ℚ) / 10000 < balmerAlpha_reducedMass_nm * (1 + bohrTolerance) ∧
    (6564496 : ℚ) / 10000 < balmerAlpha_reducedMass_nm ∧
    balmerAlpha_reducedMass_nm < 6564889 / 10000 := by
  unfold balmerAlpha_reducedMass_nm hcOverE_eVnm reducedMassFactor bohrTolerance
  simp only [proton_mass_mev, electron_mass_mev]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Band lock (Balmer-α, infinite mass).** `[656.0923, 656.1316]` inside
    `λ_∞·(1 ± 3×10⁻⁵)`, containing `λ_∞`. -/
theorem balmerAlpha_bohr_band_lock :
    balmerAlpha_bohr_nm * (1 - bohrTolerance) < 6560923 / 10000 ∧
    (6561316 : ℚ) / 10000 < balmerAlpha_bohr_nm * (1 + bohrTolerance) ∧
    (6560923 : ℚ) / 10000 < balmerAlpha_bohr_nm ∧
    balmerAlpha_bohr_nm < 6561316 / 10000 := by
  unfold balmerAlpha_bohr_nm hcOverE_eVnm bohrTolerance
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Band lock (ionization, reduced mass).** `[13.597887, 13.598702]` inside
    `E_red·(1 ± 3×10⁻⁵)`, containing `E_red`. -/
theorem ionization_reducedMass_band_lock :
    ionization_reducedMass_eV * (1 - bohrTolerance) < 13597887 / 10 ^ 6 ∧
    (13598702 : ℚ) / 10 ^ 6 < ionization_reducedMass_eV * (1 + bohrTolerance) ∧
    (13597887 : ℚ) / 10 ^ 6 < ionization_reducedMass_eV ∧
    ionization_reducedMass_eV < 13598702 / 10 ^ 6 := by
  unfold ionization_reducedMass_eV reducedMassFactor bohrTolerance rydbergEnergy_eV
  simp only [proton_mass_mev, electron_mass_mev]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- **Band lock (ionization, infinite mass).** `[13.605292, 13.606108]` inside
    `E_R·(1 ± 3×10⁻⁵)`, containing `E_R`. -/
theorem ionization_bohr_band_lock :
    rydbergEnergy_eV * (1 - bohrTolerance) < 13605292 / 10 ^ 6 ∧
    (13606108 : ℚ) / 10 ^ 6 < rydbergEnergy_eV * (1 + bohrTolerance) ∧
    (13605292 : ℚ) / 10 ^ 6 < rydbergEnergy_eV ∧
    rydbergEnergy_eV < 13606108 / 10 ^ 6 := by
  unfold bohrTolerance rydbergEnergy_eV
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-! ## TestablePrediction instances — the reduced-mass Bohr model meets NIST -/

inductive LymanAlphaReducedMassTest : Type
inductive BalmerAlphaReducedMassTest : Type
inductive HydrogenIonizationReducedMassTest : Type

/-- Reduced-mass Bohr Lyman-α at tolerance `3×10⁻⁵`: `[121.56474, 121.57203] nm`. -/
noncomputable instance : TestablePrediction LymanAlphaReducedMassTest where
  theoreticalBound := Set.Icc (12156474 / 100000) (12157203 / 100000)
  measurement := hydrogen_lyman_alpha_nist

/-- Reduced-mass Bohr Balmer-α at tolerance `3×10⁻⁵`: `[656.4496, 656.4889] nm`. -/
noncomputable instance : TestablePrediction BalmerAlphaReducedMassTest where
  theoreticalBound := Set.Icc (6564496 / 10000) (6564889 / 10000)
  measurement := hydrogen_balmer_alpha_nist

/-- Reduced-mass Bohr ionization energy at tolerance `3×10⁻⁵`: `[13.597887, 13.598702] eV`. -/
-- slack-by-design: band width is the model's tolerance, datum precision is 1.2e-11 eV
-- (see `hydrogenIonizationReducedMassTest_consistent` and the Dirac sandwich below).
noncomputable instance : TestablePrediction HydrogenIonizationReducedMassTest where
  theoreticalBound := Set.Icc (13597887 / 10 ^ 6) (13598702 / 10 ^ 6)
  measurement := hydrogen_ionization_nist

/-- **Could have failed, did not:** the NIST Lyman-α interval lies inside the
    reduced-mass band; the datum's edge clears the band's edge by `≈ 9.8σ`
    (`0.0021 nm` of slack on a `±0.00021 nm` datum — one decade). -/
theorem lymanAlphaReducedMassTest_consistent :
    TestablePrediction.isConsistent (alpha := LymanAlphaReducedMassTest) := by
  change hydrogen_lyman_alpha_nist.consistentWith (Set.Icc (12156474 / 100000) (12157203 / 100000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [hydrogen_lyman_alpha_nist] <;> norm_num

/-- **Could have failed, did not:** the NIST Balmer-α interval lies inside the
    reduced-mass band with `≈ 2.5σ` to spare (`0.0074 nm` on a `±0.003 nm` datum):
    the reduced-mass Bohr value is `3.1σ` from the datum, i.e. `1.4×10⁻⁵` relative —
    the fine-structure residual the tolerance exists to admit. -/
theorem balmerAlphaReducedMassTest_consistent :
    TestablePrediction.isConsistent (alpha := BalmerAlphaReducedMassTest) := by
  change hydrogen_balmer_alpha_nist.consistentWith (Set.Icc (6564496 / 10000) (6564889 / 10000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [hydrogen_balmer_alpha_nist] <;> norm_num

-- The datum is precise to 1.2e-11 eV while the band is the Bohr model's
-- fine-structure-sized tolerance (3e-5 relative, ±4e-4 eV), so the approach margin
-- is ~7 decades by construction — this theorem tests the MODEL at the model's
-- precision. The datum-precision statement is `hydrogen_ionization_dirac_sandwich`,
-- which brackets the residual to 3.4e-5 eV. slack-by-design.
theorem hydrogenIonizationReducedMassTest_consistent :
    TestablePrediction.isConsistent (alpha := HydrogenIonizationReducedMassTest) := by
  change hydrogen_ionization_nist.consistentWith (Set.Icc (13597887 / 10 ^ 6) (13598702 / 10 ^ 6))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [hydrogen_ionization_nist] <;> norm_num

/-! ## Falsifiers — the infinite-mass Bohr model, granted the same tolerance, fails at every line -/

/-- **Falsifier (Lyman-α).** The infinite-mass Bohr band `[121.49857, 121.50585] nm`
    (`λ_∞ = 121.50221 nm`, tolerance `3×10⁻⁵`) is inconsistent with the NIST datum
    `121.56701 ± 0.00021 nm` — the miss is `0.065 nm ≈ 309σ`, the reduced-mass
    correction `m_e/m_p`. -/
theorem lymanAlpha_infiniteMass_bohr_falsified :
    ¬ hydrogen_lyman_alpha_nist.consistentWith (Set.Icc (12149857 / 100000) (12150585 / 100000)) := by
  intro hc
  have h := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp only [hydrogen_lyman_alpha_nist] at h
  norm_num at h

/-- **Falsifier (Balmer-α).** The infinite-mass band `[656.0923, 656.1316] nm`
    (`λ_∞ = 656.11194 nm`) misses the NIST datum `656.460 ± 0.003 nm` by
    `0.35 nm ≈ 116σ`. -/
theorem balmerAlpha_infiniteMass_bohr_falsified :
    ¬ hydrogen_balmer_alpha_nist.consistentWith (Set.Icc (6560923 / 10000) (6561316 / 10000)) := by
  intro hc
  have h := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp only [hydrogen_balmer_alpha_nist] at h
  norm_num at h

/-- **Falsifier (ionization).** The infinite-mass band `[13.605292, 13.606108] eV`
    (`E_R = 13.6057 eV`) misses the NIST ionization energy `13.598434599702 eV` by
    `7.3×10⁻³ eV` — eighteen tolerances. -/
theorem ionization_infiniteMass_bohr_falsified :
    ¬ hydrogen_ionization_nist.consistentWith (Set.Icc (13605292 / 10 ^ 6) (13606108 / 10 ^ 6)) := by
  intro hc
  have h := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp only [hydrogen_ionization_nist] at h
  norm_num at h

/-- **Modus tollens.** Any theory `T` that entails the infinite-mass Bohr Lyman-α
    band is refuted by the NIST line — the `Measurement.falsifies` chain of
    `Falsifiability.lean`, instantiated on a real datum. The antecedent is a
    hypothesis, not a concrete refutable proposition (the s725 rule). -/
theorem infiniteMass_bohr_theory_refuted_by_lymanAlpha (T : Prop)
    (hT : T → hydrogen_lyman_alpha_nist.consistentWith
      (Set.Icc (12149857 / 100000) (12150585 / 100000))) : ¬ T :=
  Measurement.falsifies hT lymanAlpha_infiniteMass_bohr_falsified

/-! ## The correction ladder for the ionization energy — kernel-checked

Bohr (infinite mass) `13.6057` → reduced mass `13.598287` → Dirac `α²/4`
`13.598468` → NIST `13.598435`. The Dirac 1s energy is
`m c² (√(1-α²) - 1) = -E_R (1 + α²/4 + O(α⁴))`; with the reduced mass and the
CODATA-2022 `α` (`alpha_inverse_codata2022`, `FundamentalConstantsTest`) the
`α²/4` rung overshoots the datum by `3.37×10⁻⁵ eV ≈ 8.15 GHz` — the size of the
1S Lamb shift (`≈ 8.17 GHz`), which raises the 1s level. The recoil and `α⁴`
terms are below `10⁻⁷ eV`. This uses `rydbergEnergy_codata_eV`, not the `5×10⁻⁷`-
biased literal. -/

/-- Reduced-mass Bohr ionization energy from the CODATA Rydberg frequency:
    `13.5982872643 eV`. -/
def ionization_reducedMass_codata_eV : ℚ := rydbergEnergy_codata_eV * reducedMassFactor

/-- Adding the Dirac `α²/4` fine-structure term: `13.5984682961 eV`. -/
def ionization_dirac_codata_eV : ℚ :=
  ionization_reducedMass_codata_eV * (1 + 1 / (4 * alpha_inverse_codata2022.value ^ 2))

/-- **The NIST ionization energy is sandwiched between the reduced-mass Bohr rung
    and the Dirac rung:** `E_red < E_NIST < E_Dirac`, with
    `10⁻⁴ < E_NIST - E_red < 2×10⁻⁴ eV` (actual `1.47×10⁻⁴`) and
    `3×10⁻⁵ < E_Dirac - E_NIST < 3.5×10⁻⁵ eV` (actual `3.37×10⁻⁵`, the Lamb-shift
    scale). Nothing here derives the Lamb shift; the residual is bracketed and named. -/
theorem hydrogen_ionization_dirac_sandwich :
    ionization_reducedMass_codata_eV < hydrogen_ionization_nist.value ∧
    hydrogen_ionization_nist.value < ionization_dirac_codata_eV ∧
    (1 : ℚ) / 10 ^ 4 < hydrogen_ionization_nist.value - ionization_reducedMass_codata_eV ∧
    hydrogen_ionization_nist.value - ionization_reducedMass_codata_eV < 2 / 10 ^ 4 ∧
    (3 : ℚ) / 10 ^ 5 < ionization_dirac_codata_eV - hydrogen_ionization_nist.value ∧
    ionization_dirac_codata_eV - hydrogen_ionization_nist.value < 35 / 10 ^ 6 := by
  unfold ionization_dirac_codata_eV ionization_reducedMass_codata_eV rydbergEnergy_codata_eV
    reducedMassFactor eOverH_HzPerEV
  simp only [hydrogen_ionization_nist, rydbergFrequency, alpha_inverse_codata2022,
    proton_mass_mev, electron_mass_mev]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> norm_num

/-- **Ritz combination principle and scale-invariant Balmer-α / Lyman-α wavelength ratio lock.**
    Proves that on the computable Bohr ladder `hydrogenTransition 3 1 = hydrogenTransition 3 2 + hydrogenTransition 2 1 = 8/9 · E_R`,
    that both the reduced-mass and infinite-mass Balmer-α to Lyman-α wavelength ratios equal
    `27 / 5 = 5.4` (with `hc/e`, `E_R`, and `μ/m_e` canceling exactly), and that the NIST
    vacuum wavelength ratio `hydrogen_balmer_alpha_nist.value / hydrogen_lyman_alpha_nist.value`
    agrees with `27 / 5` to within `2 × 10⁻⁵`, conjoined with `LymanAlphaReducedMassTest` and
    `BalmerAlphaReducedMassTest` consistency. -/
theorem hspec_w9_reduced_mass_wavelength_ratio_and_ritz_matches_derived :
    hydrogenTransition 3 1 = hydrogenTransition 3 2 + hydrogenTransition 2 1 ∧
    hydrogenTransition 3 1 = 8 / 9 * rydbergEnergy_eV ∧
    balmerAlpha_reducedMass_nm / lymanAlpha_reducedMass_nm = 27 / 5 ∧
    balmerAlpha_bohr_nm / lymanAlpha_bohr_nm = 27 / 5 ∧
    0 < (27 / 5 : ℚ) - hydrogen_balmer_alpha_nist.value / hydrogen_lyman_alpha_nist.value ∧
    (27 / 5 : ℚ) - hydrogen_balmer_alpha_nist.value / hydrogen_lyman_alpha_nist.value <
      2 / 10 ^ 5 ∧
    TestablePrediction.isConsistent (alpha := LymanAlphaReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := BalmerAlphaReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    lymanAlphaReducedMassTest_consistent, balmerAlphaReducedMassTest_consistent⟩
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold balmerAlpha_reducedMass_nm lymanAlpha_reducedMass_nm hcOverE_eVnm reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold balmerAlpha_bohr_nm lymanAlpha_bohr_nm hcOverE_eVnm
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · simp only [hydrogen_balmer_alpha_nist, hydrogen_lyman_alpha_nist]
    norm_num
  · simp only [hydrogen_balmer_alpha_nist, hydrogen_lyman_alpha_nist]
    norm_num

/-- **Four-rung ionization energy ladder and reduced-mass wavelength scaling lock.**
    Proves the exact reduced-mass scaling relations
    `lymanAlpha_bohr_nm = lymanAlpha_reducedMass_nm * reducedMassFactor` and
    `balmerAlpha_bohr_nm = balmerAlpha_reducedMass_nm * reducedMassFactor`, establishes
    the strict ordering of the ionization energy ladder
    `ionization_reducedMass_codata_eV < hydrogen_ionization_nist.value < ionization_dirac_codata_eV < rydbergEnergy_codata_eV < rydbergEnergy_eV`,
    and conjoins `hydrogenIonizationReducedMassTest_consistent` and
    `ionization_infiniteMass_bohr_falsified`. -/
theorem hspec_w9_ionization_dirac_ladder_and_reduced_mass_matches_derived :
    lymanAlpha_bohr_nm = lymanAlpha_reducedMass_nm * reducedMassFactor ∧
    balmerAlpha_bohr_nm = balmerAlpha_reducedMass_nm * reducedMassFactor ∧
    ionization_reducedMass_codata_eV < hydrogen_ionization_nist.value ∧
    hydrogen_ionization_nist.value < ionization_dirac_codata_eV ∧
    ionization_dirac_codata_eV < rydbergEnergy_codata_eV ∧
    rydbergEnergy_codata_eV < rydbergEnergy_eV ∧
    TestablePrediction.isConsistent (alpha := HydrogenIonizationReducedMassTest) ∧
    ¬ hydrogen_ionization_nist.consistentWith (Set.Icc (13605292 / 10 ^ 6) (13606108 / 10 ^ 6)) := by
  refine ⟨?_, ?_, hydrogen_ionization_dirac_sandwich.1,
    hydrogen_ionization_dirac_sandwich.2.1, ?_, ?_,
    hydrogenIonizationReducedMassTest_consistent,
    ionization_infiniteMass_bohr_falsified⟩
  · unfold lymanAlpha_bohr_nm lymanAlpha_reducedMass_nm hcOverE_eVnm reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold balmerAlpha_bohr_nm balmerAlpha_reducedMass_nm hcOverE_eVnm reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold ionization_dirac_codata_eV ionization_reducedMass_codata_eV rydbergEnergy_codata_eV
      reducedMassFactor eOverH_HzPerEV
    simp only [rydbergFrequency, alpha_inverse_codata2022, proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold rydbergEnergy_codata_eV eOverH_HzPerEV rydbergEnergy_eV
    simp only [rydbergFrequency]
    norm_num

/-- **Reduced-mass wavelength shifts and their `27 / 5` Balmer-to-Lyman ratio.**
    Proves the reduced-mass complement identity
    `1 - reducedMassFactor = electron_mass_mev.value / (proton_mass_mev.value + electron_mass_mev.value)`,
    brackets the Lyman-α reduced-mass shift `lymanAlpha_reducedMass_nm - lymanAlpha_bohr_nm` in
    `(66 / 1000, 67 / 1000)` nm and the Balmer-α shift `balmerAlpha_reducedMass_nm - balmerAlpha_bohr_nm`
    in `(357 / 1000, 358 / 1000)` nm, proves their exact ratio is `27 / 5`, and conjoins
    `LymanAlphaReducedMassTest` and `BalmerAlphaReducedMassTest` consistency. -/
theorem hspec_w14_reduced_mass_wavelength_shifts_matches_derived :
    1 - reducedMassFactor =
      electron_mass_mev.value / (proton_mass_mev.value + electron_mass_mev.value) ∧
    (66 / 1000 : ℚ) < lymanAlpha_reducedMass_nm - lymanAlpha_bohr_nm ∧
    lymanAlpha_reducedMass_nm - lymanAlpha_bohr_nm < 67 / 1000 ∧
    (357 / 1000 : ℚ) < balmerAlpha_reducedMass_nm - balmerAlpha_bohr_nm ∧
    balmerAlpha_reducedMass_nm - balmerAlpha_bohr_nm < 358 / 1000 ∧
    (balmerAlpha_reducedMass_nm - balmerAlpha_bohr_nm) /
      (lymanAlpha_reducedMass_nm - lymanAlpha_bohr_nm) = 27 / 5 ∧
    TestablePrediction.isConsistent (alpha := LymanAlphaReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := BalmerAlphaReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    lymanAlphaReducedMassTest_consistent, balmerAlphaReducedMassTest_consistent⟩
  · unfold reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold lymanAlpha_reducedMass_nm lymanAlpha_bohr_nm hcOverE_eVnm reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold lymanAlpha_reducedMass_nm lymanAlpha_bohr_nm hcOverE_eVnm reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold balmerAlpha_reducedMass_nm balmerAlpha_bohr_nm hcOverE_eVnm reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold balmerAlpha_reducedMass_nm balmerAlpha_bohr_nm hcOverE_eVnm reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold balmerAlpha_reducedMass_nm balmerAlpha_bohr_nm lymanAlpha_reducedMass_nm
      lymanAlpha_bohr_nm hcOverE_eVnm reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Bohr level ratios and the Dirac `α² / 4` ionization fine-structure shift.**
    Proves the exact level ratios `hydrogenEnergy 1 / hydrogenEnergy 2 = 4`,
    `hydrogenEnergy 1 / hydrogenEnergy 3 = 9`, and
    `hydrogenTransition 2 1 / hydrogenTransition 3 2 = 27 / 5`, proves the relative
    Dirac fine-structure identity
    `(ionization_dirac_codata_eV - ionization_reducedMass_codata_eV) / ionization_reducedMass_codata_eV = 1 / (4 * alpha_inverse_codata2022.value ^ 2)`,
    brackets `ionization_dirac_codata_eV - ionization_reducedMass_codata_eV` in
    `(18 / 10 ^ 5, 19 / 10 ^ 5)` eV, and conjoins `HydrogenIonizationReducedMassTest` consistency. -/
theorem hspec_w14_bohr_level_ratios_and_dirac_shift_matches_derived :
    hydrogenEnergy 1 / hydrogenEnergy 2 = 4 ∧
    hydrogenEnergy 1 / hydrogenEnergy 3 = 9 ∧
    hydrogenTransition 2 1 / hydrogenTransition 3 2 = 27 / 5 ∧
    (ionization_dirac_codata_eV - ionization_reducedMass_codata_eV) /
      ionization_reducedMass_codata_eV =
      1 / (4 * alpha_inverse_codata2022.value ^ 2) ∧
    (18 : ℚ) / 10 ^ 5 < ionization_dirac_codata_eV - ionization_reducedMass_codata_eV ∧
    ionization_dirac_codata_eV - ionization_reducedMass_codata_eV < 19 / 10 ^ 5 ∧
    TestablePrediction.isConsistent (alpha := HydrogenIonizationReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, hydrogenIonizationReducedMassTest_consistent⟩
  · norm_num [hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold ionization_dirac_codata_eV ionization_reducedMass_codata_eV rydbergEnergy_codata_eV
      reducedMassFactor eOverH_HzPerEV
    simp only [rydbergFrequency, alpha_inverse_codata2022, proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold ionization_dirac_codata_eV ionization_reducedMass_codata_eV rydbergEnergy_codata_eV
      reducedMassFactor eOverH_HzPerEV
    simp only [rydbergFrequency, alpha_inverse_codata2022, proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold ionization_dirac_codata_eV ionization_reducedMass_codata_eV rydbergEnergy_codata_eV
      reducedMassFactor eOverH_HzPerEV
    simp only [rydbergFrequency, alpha_inverse_codata2022, proton_mass_mev, electron_mass_mev]
    norm_num

/-- **Three-step Ritz `1 → 2 → 3 → 4` cascade identity, Lyman-γ / Lyman-α `5/4` ratio,
    Lyman-β / Lyman-α `32/27` ratio, and Lyman-γ energy bracket.**
    Proves `hydrogenEnergy 1 / hydrogenEnergy 4 = 16`, the three-transition Ritz sum
    `hydrogenTransition 2 1 + hydrogenTransition 3 2 + hydrogenTransition 4 3 = hydrogenTransition 4 1`,
    the exact transition ratios `hydrogenTransition 4 1 / hydrogenTransition 2 1 = 5 / 4` and
    `hydrogenTransition 3 1 / hydrogenTransition 2 1 = 32 / 27`, brackets `hydrogenTransition 4 1`
    in `(127 / 10, 128 / 10)` eV, and conjoins `LymanAlphaReducedMassTest` consistency. -/
theorem hspec_w18_paschen_cascade_and_lyman_gamma_ratios_matches_derived :
    hydrogenEnergy 1 / hydrogenEnergy 4 = 16 ∧
    hydrogenTransition 2 1 + hydrogenTransition 3 2 + hydrogenTransition 4 3 =
      hydrogenTransition 4 1 ∧
    hydrogenTransition 4 1 / hydrogenTransition 2 1 = 5 / 4 ∧
    hydrogenTransition 3 1 / hydrogenTransition 2 1 = 32 / 27 ∧
    (127 / 10 : ℚ) < hydrogenTransition 4 1 ∧
    hydrogenTransition 4 1 < 128 / 10 ∧
    TestablePrediction.isConsistent (alpha := LymanAlphaReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, lymanAlphaReducedMassTest_consistent⟩
  · norm_num [hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Derived nuclear-recoil ionization shift `R_∞ (1 - μ/m_e) ∈ (7.4, 7.5)` meV and
    `(6, 7)` μeV literal-versus-CODATA reduced-mass ionization rounding offset.**
    Proves the algebraic recoil identity
    `rydbergEnergy_eV - ionization_reducedMass_eV = rydbergEnergy_eV * (1 - reducedMassFactor)`,
    brackets the nuclear-recoil ionization shift `rydbergEnergy_eV - ionization_reducedMass_eV`
    in `(74 / 10000, 75 / 10000)` eV, brackets `ionization_reducedMass_eV - ionization_reducedMass_codata_eV`
    in `(6 / 10 ^ 6, 7 / 10 ^ 6)` eV, and conjoins `HydrogenIonizationReducedMassTest` consistency. -/
theorem hspec_w18_ionization_recoil_shift_and_codata_agreement_matches_derived :
    rydbergEnergy_eV - ionization_reducedMass_eV =
      rydbergEnergy_eV * (1 - reducedMassFactor) ∧
    (74 / 10000 : ℚ) < rydbergEnergy_eV - ionization_reducedMass_eV ∧
    rydbergEnergy_eV - ionization_reducedMass_eV < 75 / 10000 ∧
    (6 / 10 ^ 6 : ℚ) < ionization_reducedMass_eV - ionization_reducedMass_codata_eV ∧
    ionization_reducedMass_eV - ionization_reducedMass_codata_eV < 7 / 10 ^ 6 ∧
    TestablePrediction.isConsistent (alpha := HydrogenIonizationReducedMassTest) := by
  refine ⟨by unfold ionization_reducedMass_eV; ring, ?_, ?_, ?_, ?_,
    hydrogenIonizationReducedMassTest_consistent⟩
  · unfold ionization_reducedMass_eV rydbergEnergy_eV reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold ionization_reducedMass_eV rydbergEnergy_eV reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold ionization_reducedMass_codata_eV ionization_reducedMass_eV
      rydbergEnergy_codata_eV rydbergEnergy_eV reducedMassFactor eOverH_HzPerEV
    simp only [rydbergFrequency, proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold ionization_reducedMass_codata_eV ionization_reducedMass_eV
      rydbergEnergy_codata_eV rydbergEnergy_eV reducedMassFactor eOverH_HzPerEV
    simp only [rydbergFrequency, proton_mass_mev, electron_mass_mev]
    norm_num

/-- **Derived `2 → 3 → 4` Balmer–Paschen Ritz cascade, exact `27/20` and `20/7`
    transition ratios, and Balmer-β / Paschen-α energy brackets.**
    Proves `hydrogenTransition 3 2 + hydrogenTransition 4 3 = hydrogenTransition 4 2`,
    `hydrogenTransition 4 2 / hydrogenTransition 3 2 = 27 / 20`,
    `hydrogenTransition 3 2 / hydrogenTransition 4 3 = 20 / 7`,
    brackets `hydrogenTransition 4 2` in `(255 / 100, 256 / 100)` eV and
    `hydrogenTransition 4 3` in `(66 / 100, 67 / 100)` eV, and conjoins
    `BalmerAlphaReducedMassTest` consistency. -/
theorem hspec_w22_balmer_beta_and_paschen_alpha_cascade_ratios_matches_derived :
    hydrogenTransition 3 2 + hydrogenTransition 4 3 = hydrogenTransition 4 2 ∧
    hydrogenTransition 4 2 / hydrogenTransition 3 2 = 27 / 20 ∧
    hydrogenTransition 3 2 / hydrogenTransition 4 3 = 20 / 7 ∧
    (255 / 100 : ℚ) < hydrogenTransition 4 2 ∧
    hydrogenTransition 4 2 < 256 / 100 ∧
    (66 / 100 : ℚ) < hydrogenTransition 4 3 ∧
    hydrogenTransition 4 3 < 67 / 100 ∧
    TestablePrediction.isConsistent (alpha := BalmerAlphaReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, balmerAlphaReducedMassTest_consistent⟩
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Exact `27/5` ratio of Balmer-α to Lyman-α reduced-mass recoil wavelength shifts
    and sub-picometer / sub-10-picometer residuals against NIST vacuum wavelengths.**
    Proves `(balmerAlpha_reducedMass_nm - balmerAlpha_bohr_nm) / (lymanAlpha_reducedMass_nm - lymanAlpha_bohr_nm) = 27 / 5`,
    brackets `lymanAlpha_reducedMass_nm - hydrogen_lyman_alpha_nist.value` in
    `(13 / 10000, 14 / 10000)` nm and `balmerAlpha_reducedMass_nm - hydrogen_balmer_alpha_nist.value`
    in `(9 / 1000, 10 / 1000)` nm, and conjoins `LymanAlphaReducedMassTest` and
    `BalmerAlphaReducedMassTest` consistency. -/
theorem hspec_w22_nist_lyman_balmer_residuals_and_recoil_ratio_matches_derived :
    (balmerAlpha_reducedMass_nm - balmerAlpha_bohr_nm) /
      (lymanAlpha_reducedMass_nm - lymanAlpha_bohr_nm) = 27 / 5 ∧
    (13 / 10000 : ℚ) < lymanAlpha_reducedMass_nm - hydrogen_lyman_alpha_nist.value ∧
    lymanAlpha_reducedMass_nm - hydrogen_lyman_alpha_nist.value < 14 / 10000 ∧
    (9 / 1000 : ℚ) < balmerAlpha_reducedMass_nm - hydrogen_balmer_alpha_nist.value ∧
    balmerAlpha_reducedMass_nm - hydrogen_balmer_alpha_nist.value < 10 / 1000 ∧
    TestablePrediction.isConsistent (alpha := LymanAlphaReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := BalmerAlphaReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    lymanAlphaReducedMassTest_consistent,
    balmerAlphaReducedMassTest_consistent⟩
  · unfold balmerAlpha_reducedMass_nm balmerAlpha_bohr_nm
      lymanAlpha_reducedMass_nm lymanAlpha_bohr_nm hcOverE_eVnm reducedMassFactor
    simp only [proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold lymanAlpha_reducedMass_nm hcOverE_eVnm reducedMassFactor
    simp only [hydrogen_lyman_alpha_nist, proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold lymanAlpha_reducedMass_nm hcOverE_eVnm reducedMassFactor
    simp only [hydrogen_lyman_alpha_nist, proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold balmerAlpha_reducedMass_nm hcOverE_eVnm reducedMassFactor
    simp only [hydrogen_balmer_alpha_nist, proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · unfold balmerAlpha_reducedMass_nm hcOverE_eVnm reducedMassFactor
    simp only [hydrogen_balmer_alpha_nist, proton_mass_mev, electron_mass_mev]
    norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Four-step Ritz `1 → 2 → 3 → 4 → 5` Brackett cascade identity, Lyman-δ / Lyman-α `32/25`
    ratio, Balmer-γ / Balmer-α `189/125` ratio, and Lyman-δ / Balmer-γ energy brackets.**
    Proves `hydrogenEnergy 1 / hydrogenEnergy 5 = 25`, the four-transition Ritz sum
    `hydrogenTransition 2 1 + hydrogenTransition 3 2 + hydrogenTransition 4 3 + hydrogenTransition 5 4 = hydrogenTransition 5 1`,
    the exact transition ratios `hydrogenTransition 5 1 / hydrogenTransition 2 1 = 32 / 25` and
    `hydrogenTransition 5 2 / hydrogenTransition 3 2 = 189 / 125`, brackets `hydrogenTransition 5 1`
    in `(1306 / 100, 1307 / 100)` eV and `hydrogenTransition 5 2` in `(285 / 100, 286 / 100)` eV,
    and conjoins `LymanAlphaReducedMassTest` and `BalmerAlphaReducedMassTest` consistency. -/
theorem hspec_w26_brackett_cascade_and_balmer_gamma_ratios_matches_derived :
    hydrogenEnergy 1 / hydrogenEnergy 5 = 25 ∧
    hydrogenTransition 2 1 + hydrogenTransition 3 2 +
      hydrogenTransition 4 3 + hydrogenTransition 5 4 =
      hydrogenTransition 5 1 ∧
    hydrogenTransition 5 1 / hydrogenTransition 2 1 = 32 / 25 ∧
    hydrogenTransition 5 2 / hydrogenTransition 3 2 = 189 / 125 ∧
    (1306 / 100 : ℚ) < hydrogenTransition 5 1 ∧
    hydrogenTransition 5 1 < 1307 / 100 ∧
    (285 / 100 : ℚ) < hydrogenTransition 5 2 ∧
    hydrogenTransition 5 2 < 286 / 100 ∧
    TestablePrediction.isConsistent (alpha := LymanAlphaReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := BalmerAlphaReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
    lymanAlphaReducedMassTest_consistent,
    balmerAlphaReducedMassTest_consistent⟩
  · norm_num [hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Derived NIST ionization sandwich decomposition and CODATA Rydberg-to-Dirac /
    Rydberg-to-NIST ionization gaps.**
    Proves the additive sandwich split
    `ionization_dirac_codata_eV - ionization_reducedMass_codata_eV = (ionization_dirac_codata_eV - hydrogen_ionization_nist.value) + (hydrogen_ionization_nist.value - ionization_reducedMass_codata_eV)`
    and `rydbergEnergy_codata_eV - ionization_dirac_codata_eV = (rydbergEnergy_codata_eV - ionization_reducedMass_codata_eV) - (ionization_dirac_codata_eV - ionization_reducedMass_codata_eV)`,
    brackets `rydbergEnergy_codata_eV - ionization_dirac_codata_eV` in `(72 / 10000, 73 / 10000)` eV
    and `rydbergEnergy_codata_eV - hydrogen_ionization_nist.value` in `(725 / 100000, 726 / 100000)` eV,
    and conjoins `HydrogenIonizationReducedMassTest` consistency. -/
theorem hspec_w26_ionization_sandwich_split_and_dirac_recoil_cancel_matches_derived :
    ionization_dirac_codata_eV - ionization_reducedMass_codata_eV =
      (ionization_dirac_codata_eV - hydrogen_ionization_nist.value) +
        (hydrogen_ionization_nist.value - ionization_reducedMass_codata_eV) ∧
    rydbergEnergy_codata_eV - ionization_dirac_codata_eV =
      (rydbergEnergy_codata_eV - ionization_reducedMass_codata_eV) -
        (ionization_dirac_codata_eV - ionization_reducedMass_codata_eV) ∧
    (72 / 10000 : ℚ) < rydbergEnergy_codata_eV - ionization_dirac_codata_eV ∧
    rydbergEnergy_codata_eV - ionization_dirac_codata_eV < 73 / 10000 ∧
    (725 / 100000 : ℚ) < rydbergEnergy_codata_eV - hydrogen_ionization_nist.value ∧
    rydbergEnergy_codata_eV - hydrogen_ionization_nist.value < 726 / 100000 ∧
    TestablePrediction.isConsistent (alpha := HydrogenIonizationReducedMassTest) := by
  refine ⟨by ring, by ring, ?_, ?_, ?_, ?_, hydrogenIonizationReducedMassTest_consistent⟩
  · unfold ionization_dirac_codata_eV ionization_reducedMass_codata_eV rydbergEnergy_codata_eV
      reducedMassFactor eOverH_HzPerEV
    simp only [rydbergFrequency, alpha_inverse_codata2022, proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold ionization_dirac_codata_eV ionization_reducedMass_codata_eV rydbergEnergy_codata_eV
      reducedMassFactor eOverH_HzPerEV
    simp only [rydbergFrequency, alpha_inverse_codata2022, proton_mass_mev, electron_mass_mev]
    norm_num
  · unfold rydbergEnergy_codata_eV eOverH_HzPerEV
    simp only [rydbergFrequency, hydrogen_ionization_nist]
    norm_num
  · unfold rydbergEnergy_codata_eV eOverH_HzPerEV
    simp only [rydbergFrequency, hydrogen_ionization_nist]
    norm_num

/-- **Five-step Ritz `1 → 2 → 3 → 4 → 5 → 6` Pfund cascade identity, Lyman-ε / Balmer-δ /
    Paschen-γ exact ratios, and `6 → 1` / `6 → 2` energy brackets.**
    Proves `hydrogenEnergy 1 / hydrogenEnergy 6 = 36`, the five-transition Ritz sum
    `hydrogenTransition 2 1 + hydrogenTransition 3 2 + hydrogenTransition 4 3 + hydrogenTransition 5 4 + hydrogenTransition 6 5 = hydrogenTransition 6 1`,
    the exact transition ratios `hydrogenTransition 6 1 / hydrogenTransition 2 1 = 35 / 27`,
    `hydrogenTransition 6 2 / hydrogenTransition 3 2 = 8 / 5`, and
    `hydrogenTransition 6 3 / hydrogenTransition 4 3 = 12 / 7`, brackets `hydrogenTransition 6 1`
    in `(1322 / 100, 1323 / 100)` eV and `hydrogenTransition 6 2` in `(302 / 100, 303 / 100)` eV,
    and conjoins `LymanAlphaReducedMassTest` and `BalmerAlphaReducedMassTest` consistency. -/
theorem hspec_w30_pfund_cascade_and_balmer_delta_ratios_matches_derived :
    hydrogenEnergy 1 / hydrogenEnergy 6 = 36 ∧
    hydrogenTransition 2 1 + hydrogenTransition 3 2 + hydrogenTransition 4 3 +
      hydrogenTransition 5 4 + hydrogenTransition 6 5 =
      hydrogenTransition 6 1 ∧
    hydrogenTransition 6 1 / hydrogenTransition 2 1 = 35 / 27 ∧
    hydrogenTransition 6 2 / hydrogenTransition 3 2 = 8 / 5 ∧
    hydrogenTransition 6 3 / hydrogenTransition 4 3 = 12 / 7 ∧
    (1322 / 100 : ℚ) < hydrogenTransition 6 1 ∧
    hydrogenTransition 6 1 < 1323 / 100 ∧
    (302 / 100 : ℚ) < hydrogenTransition 6 2 ∧
    hydrogenTransition 6 2 < 303 / 100 ∧
    TestablePrediction.isConsistent (alpha := LymanAlphaReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := BalmerAlphaReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
    lymanAlphaReducedMassTest_consistent,
    balmerAlphaReducedMassTest_consistent⟩
  · norm_num [hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Derived `3 → 4 → 5` Paschen–Brackett cascade, exact `256/175` and `81/175`
    transition ratios, Brackett-α energy bracket, and NIST ionization sandwich gaps.**
    Proves `hydrogenTransition 4 3 + hydrogenTransition 5 4 = hydrogenTransition 5 3`,
    `hydrogenTransition 5 3 / hydrogenTransition 4 3 = 256 / 175`,
    `hydrogenTransition 5 4 / hydrogenTransition 4 3 = 81 / 175`, brackets
    `hydrogenTransition 5 4` in `(30 / 100, 31 / 100)` eV, conjoins the NIST-to-reduced-mass
    and Dirac-to-NIST ionization gaps from `hydrogen_ionization_dirac_sandwich`, and
    conjoins `HydrogenIonizationReducedMassTest` consistency. -/
theorem hspec_w30_balmer_paschen_brackett_ratios_and_nist_ionization_gaps_matches_derived :
    hydrogenTransition 4 3 + hydrogenTransition 5 4 = hydrogenTransition 5 3 ∧
    hydrogenTransition 5 3 / hydrogenTransition 4 3 = 256 / 175 ∧
    hydrogenTransition 5 4 / hydrogenTransition 4 3 = 81 / 175 ∧
    (30 / 100 : ℚ) < hydrogenTransition 5 4 ∧
    hydrogenTransition 5 4 < 31 / 100 ∧
    (3 : ℚ) / 10 ^ 5 < ionization_dirac_codata_eV - hydrogen_ionization_nist.value ∧
    ionization_dirac_codata_eV - hydrogen_ionization_nist.value < 35 / 10 ^ 6 ∧
    TestablePrediction.isConsistent (alpha := HydrogenIonizationReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    hydrogen_ionization_dirac_sandwich.2.2.2.2.1,
    hydrogen_ionization_dirac_sandwich.2.2.2.2.2,
    hydrogenIonizationReducedMassTest_consistent⟩
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Six-step Ritz `1 → 2 → 3 → 4 → 5 → 6 → 7` Humphreys cascade identity, exact `64/49`
    and `81/49` transition ratios, and `7 → 1` / `7 → 2` energy brackets.**
    Proves `hydrogenEnergy 1 / hydrogenEnergy 7 = 49`, the six-transition Ritz sum
    to `hydrogenTransition 7 1`, the exact transition ratios
    `hydrogenTransition 7 1 / hydrogenTransition 2 1 = 64 / 49` and
    `hydrogenTransition 7 2 / hydrogenTransition 3 2 = 81 / 49`, brackets
    `hydrogenTransition 7 1` in `(1332 / 100, 1333 / 100)` eV and `hydrogenTransition 7 2`
    in `(312 / 100, 313 / 100)` eV, and conjoins `LymanAlphaReducedMassTest` and
    `BalmerAlphaReducedMassTest` consistency. -/
theorem hspec_w34_humphreys_matches_derived :
    hydrogenEnergy 1 / hydrogenEnergy 7 = 49 ∧
    hydrogenTransition 2 1 + hydrogenTransition 3 2 + hydrogenTransition 4 3 +
      hydrogenTransition 5 4 + hydrogenTransition 6 5 + hydrogenTransition 7 6 =
      hydrogenTransition 7 1 ∧
    hydrogenTransition 7 1 / hydrogenTransition 2 1 = 64 / 49 ∧
    hydrogenTransition 7 2 / hydrogenTransition 3 2 = 81 / 49 ∧
    (1332 / 100 : ℚ) < hydrogenTransition 7 1 ∧
    hydrogenTransition 7 1 < 1333 / 100 ∧
    (312 / 100 : ℚ) < hydrogenTransition 7 2 ∧
    hydrogenTransition 7 2 < 313 / 100 ∧
    TestablePrediction.isConsistent (alpha := LymanAlphaReducedMassTest) ∧
    TestablePrediction.isConsistent (alpha := BalmerAlphaReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
    lymanAlphaReducedMassTest_consistent,
    balmerAlphaReducedMassTest_consistent⟩
  · norm_num [hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-- **Derived `4 → 5 → 6` Brackett–Pfund cascade, exact `125/81` and `44/81` transition
    ratios, and Pfund-α (`6 → 5`) / Brackett-β (`6 → 4`) energy brackets.**
    Proves `hydrogenTransition 5 4 + hydrogenTransition 6 5 = hydrogenTransition 6 4`,
    `hydrogenTransition 6 4 / hydrogenTransition 5 4 = 125 / 81`,
    `hydrogenTransition 6 5 / hydrogenTransition 5 4 = 44 / 81`, brackets
    `hydrogenTransition 6 5` in `(166 / 1000, 167 / 1000)` eV and `hydrogenTransition 6 4`
    in `(472 / 1000, 473 / 1000)` eV, and conjoins `HydrogenIonizationReducedMassTest` consistency. -/
theorem hspec_w34_pfund_alpha_matches_derived :
    hydrogenTransition 5 4 + hydrogenTransition 6 5 = hydrogenTransition 6 4 ∧
    hydrogenTransition 6 4 / hydrogenTransition 5 4 = 125 / 81 ∧
    hydrogenTransition 6 5 / hydrogenTransition 5 4 = 44 / 81 ∧
    (166 / 1000 : ℚ) < hydrogenTransition 6 5 ∧
    hydrogenTransition 6 5 < 167 / 1000 ∧
    (472 / 1000 : ℚ) < hydrogenTransition 6 4 ∧
    hydrogenTransition 6 4 < 473 / 1000 ∧
    TestablePrediction.isConsistent (alpha := HydrogenIonizationReducedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, hydrogenIonizationReducedMassTest_consistent⟩
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]
  · norm_num [hydrogenTransition, hydrogenEnergy, rydbergEnergy_eV]

/-! ## Type checks and guards -/

#check hcOverE_eVnm
#check hcOverE_mul_eOverH_eq_c
#check rydbergEnergy_eV_matches_derived
#check hydrogen_ground_state_matches_derived
#check hydrogen_lyman_alpha_matches_derived
#check hydrogen_balmer_alpha_matches_derived
#check hydrogen_lyman_alpha_nist
#check hydrogen_balmer_alpha_nist
#check hydrogen_ionization_nist
#check lymanAlphaReducedMassTest_consistent
#check balmerAlphaReducedMassTest_consistent
#check hydrogenIonizationReducedMassTest_consistent
#check lymanAlpha_infiniteMass_bohr_falsified
#check balmerAlpha_infiniteMass_bohr_falsified
#check ionization_infiniteMass_bohr_falsified
#check infiniteMass_bohr_theory_refuted_by_lymanAlpha
#check hydrogen_ionization_dirac_sandwich
#check hspec_w9_reduced_mass_wavelength_ratio_and_ritz_matches_derived
#check hspec_w9_ionization_dirac_ladder_and_reduced_mass_matches_derived
#check hspec_w14_reduced_mass_wavelength_shifts_matches_derived
#check hspec_w14_bohr_level_ratios_and_dirac_shift_matches_derived
#check hspec_w18_paschen_cascade_and_lyman_gamma_ratios_matches_derived
#check hspec_w18_ionization_recoil_shift_and_codata_agreement_matches_derived
#check hspec_w22_balmer_beta_and_paschen_alpha_cascade_ratios_matches_derived
#check hspec_w22_nist_lyman_balmer_residuals_and_recoil_ratio_matches_derived
#check hspec_w26_brackett_cascade_and_balmer_gamma_ratios_matches_derived
#check hspec_w26_ionization_sandwich_split_and_dirac_recoil_cancel_matches_derived
#check hspec_w30_pfund_cascade_and_balmer_delta_ratios_matches_derived
#check hspec_w30_balmer_paschen_brackett_ratios_and_nist_ionization_gaps_matches_derived
#check hspec_w34_humphreys_matches_derived
#check hspec_w34_pfund_alpha_matches_derived

assert_no_sorry rydbergEnergy_eV_matches_derived
assert_no_sorry hydrogen_lyman_alpha_matches_derived
assert_no_sorry lymanAlphaReducedMassTest_consistent
assert_no_sorry balmerAlphaReducedMassTest_consistent
assert_no_sorry hydrogenIonizationReducedMassTest_consistent
assert_no_sorry lymanAlpha_infiniteMass_bohr_falsified
assert_no_sorry hydrogen_ionization_dirac_sandwich
assert_pure_kernel rydbergEnergy_eV_matches_derived
assert_pure_kernel hydrogen_ground_state_matches_derived
assert_pure_kernel hydrogen_lyman_alpha_matches_derived
assert_pure_kernel hydrogen_balmer_alpha_matches_derived
assert_pure_kernel lymanAlpha_reducedMass_band_lock
assert_pure_kernel lymanAlphaReducedMassTest_consistent
assert_pure_kernel balmerAlphaReducedMassTest_consistent
assert_pure_kernel hydrogenIonizationReducedMassTest_consistent
assert_pure_kernel lymanAlpha_infiniteMass_bohr_falsified
assert_pure_kernel balmerAlpha_infiniteMass_bohr_falsified
assert_pure_kernel ionization_infiniteMass_bohr_falsified
assert_pure_kernel hydrogen_ionization_dirac_sandwich
assert_pure_kernel hspec_w9_reduced_mass_wavelength_ratio_and_ritz_matches_derived
assert_pure_kernel hspec_w9_ionization_dirac_ladder_and_reduced_mass_matches_derived
assert_pure_kernel hspec_w14_reduced_mass_wavelength_shifts_matches_derived
assert_pure_kernel hspec_w14_bohr_level_ratios_and_dirac_shift_matches_derived
assert_pure_kernel hspec_w18_paschen_cascade_and_lyman_gamma_ratios_matches_derived
assert_pure_kernel hspec_w18_ionization_recoil_shift_and_codata_agreement_matches_derived
assert_pure_kernel hspec_w22_balmer_beta_and_paschen_alpha_cascade_ratios_matches_derived
assert_pure_kernel hspec_w22_nist_lyman_balmer_residuals_and_recoil_ratio_matches_derived
assert_pure_kernel hspec_w26_brackett_cascade_and_balmer_gamma_ratios_matches_derived
assert_pure_kernel hspec_w26_ionization_sandwich_split_and_dirac_recoil_cancel_matches_derived
assert_pure_kernel hspec_w30_pfund_cascade_and_balmer_delta_ratios_matches_derived
assert_pure_kernel hspec_w30_balmer_paschen_brackett_ratios_and_nist_ionization_gaps_matches_derived
assert_pure_kernel hspec_w34_humphreys_matches_derived
assert_pure_kernel hspec_w34_pfund_alpha_matches_derived

end PhysProof

