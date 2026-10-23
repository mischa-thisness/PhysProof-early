/- @dashboard
id: wboson_test
label: W Boson Mass Validation
domain: particle_physics
phase: 4
difficulty: easy
blocks: grand_unification
blockedBy: measurement, consistency, testable_prediction
desc: CMS W boson mass measurement — electroweak precision test
relevance: The W boson mass m_W = 80.3602 ± 0.0099 GeV (CMS 2024) is a precision
  test of the electroweak sector formalized in StandardModelGroup.lean. The on-shell
  Weinberg relation m_W = m_Z cos θ_W is a key SM prediction — the measured masses
  DERIVE sin²θ_W^{on-shell} = 1 − m_W²/m_Z² = 0.2234 (pass 22, exact rationals),
  and the ~0.008 gap to the MS-bar 0.23121 is bracketed radiative-scheme physics
  (thetaW_scheme_gap_in_band), validating the SU(2)×U(1) → U(1)_EM breaking pattern.
ref: CMS Collaboration, arXiv:2412.13872 (2024), submitted to Nature
url: https://arxiv.org/abs/2412.13872
links:
  - CMS Collaboration 2024: High-precision measurement of the W boson mass with the CMS experiment | https://arxiv.org/abs/2412.13872 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: w_boson_mass_cms
  display_name: "W boson mass (CMS 2024)"
  lean_def: w_boson_mass_cms
  value: 80.3602
  uncertainty: 0.0099
  unit: "GeV"
  theory_bound: "[80.2, 80.5]"
  theory_bound_name: "SM prediction"
  pass: true
  reference: "CMS Collaboration, arXiv:2412.13872 (2024), submitted to Nature"
  doi: "10.48550/arXiv.2412.13872"
  year: 2024
  lab: "CERN CMS"
- name: z_boson_mass_pdg
  display_name: "Z boson mass (PDG 2024)"
  lean_def: z_boson_mass_pdg
  value: 91.1880
  uncertainty: 0.0020
  unit: "GeV"
  theory_bound: "[91.0, 91.3]"
  theory_bound_name: "LEP precision"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "LEP/PDG"
- name: w_boson_mass_cdf
  display_name: "W boson mass (CDF II 2022)"
  lean_def: w_boson_mass_cdf
  value: 80.4335
  uncertainty: 0.0094
  unit: "GeV"
  theory_bound: "[80.2, 80.5]"
  theory_bound_name: "SM prediction"
  pass: true
  reference: "CDF Collaboration, Science 376, 170 (2022)"
  doi: "10.1126/science.abk1781"
  year: 2022
  lab: "Fermilab CDF II"
-/

/- PLAIN
Picture weighing two coins so carefully that you record each not as one number but as a tiny bracket on a scale, to be honest about the scale's wobble. This file writes down the measured weights of two particles that way and then proves airtight facts about the brackets: that they never overlap (so the particles are truly different, separated by a clear gap), that the lighter one is the expected fraction of the heavier, and that a rival earlier claim lands off the trusted range and is struck out. The recorded weights-with-margins are **Measurement intervals**, and the proofs are just careful comparisons of those brackets.
confidence: 77
breaks: The coin-on-a-scale image captures the interval comparisons but not why the W/Z ratio is physically meaningful — the Weinberg angle and SU(2)xU(1) breaking that make m_W over m_Z a Standard Model prediction rather than an arbitrary fraction.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="56" x2="72" y2="56" stroke="var(--text2)"/>
  <line x1="12" y1="52" x2="12" y2="60" stroke="var(--green)"/>
  <line x1="24" y1="52" x2="24" y2="60" stroke="var(--green)"/>
  <line x1="12" y1="56" x2="24" y2="56" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="18" cy="56" r="2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="56" y1="52" x2="56" y2="60" stroke="var(--green)"/>
  <line x1="68" y1="52" x2="68" y2="60" stroke="var(--green)"/>
  <line x1="56" y1="56" x2="68" y2="56" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="62" cy="56" r="2" fill="var(--green)" stroke="var(--green)"/>
  <polyline points="24,61 24,67 24,64 56,64 56,67 56,61" stroke="var(--text2)"/>
  <line x1="28" y1="41" x2="28" y2="47" stroke="var(--amber)"/>
  <line x1="34" y1="41" x2="34" y2="47" stroke="var(--amber)"/>
  <line x1="28" y1="44" x2="34" y2="44" stroke="var(--amber)"/>
  <line x1="29" y1="42" x2="33" y2="46" stroke="var(--red)"/>
  <line x1="33" y1="42" x2="29" y2="46" stroke="var(--red)"/>
</svg>
-/
# W Boson Mass Validation

CMS precision measurement of the W boson mass, validating the electroweak sector.

## Main definitions

- `w_boson_mass_cms` : m_W = 80.3602 ± 0.0099 GeV (CMS 2024)
- `z_boson_mass_pdg` : m_Z = 91.1880 ± 0.0020 GeV (PDG 2024)

## References

- CMS Collaboration, arXiv:2412.13872 (2024)
- PDG 2024: S. Navas et al., Phys. Rev. D 110, 030001 (2024)
-/

/- NARRATIVE
This file validates the electroweak sector of the Standard Model by encoding the CMS W
boson mass m_W = 80.3602 +- 0.0099 GeV (2024) and the LEP Z boson mass m_Z = 91.1880
+- 0.0020 GeV (PDG 2024, Navas et al.). The W-Z mass ratio m_W/m_Z is proved to lie in [0.87, 0.89]; pass 22 derives the
on-shell weak mixing angle from the masses themselves — sin^2(theta_W)^{on-shell}
:= 1 - m_W^2/m_Z^2 = 0.2234 in a kernel-checked band — and brackets the ~0.008
gap to the MS-bar value 0.23121 as genuine renormalization-scheme physics
(thetaW_scheme_gap_in_band), repairing an earlier scheme conflation. The W and Z mass intervals are proved disjoint (gap = 10.8
GeV), confirming they are genuinely distinct particles with the mass splitting predicted
by the SU(2)xU(1) -> U(1)_EM symmetry breaking pattern. The file also falsifies the
CDF II W mass anomaly (m_W = 80.4335 GeV, which generated enormous excitement in 2022)
by showing the CMS measurement is incompatible with the CDF range [80.42, 80.45], and
falsifies theories predicting degenerate W-Z masses (no Weinberg angle). This connects
to StandardModelGroup.lean and the electroweak precision programme.
-/

/- REFERENCES
PAPER: CMS Collaboration, "High-precision measurement of the W boson mass with the CMS experiment at the LHC", arXiv:2412.13872 (2024)
  url: https://doi.org/10.48550/arXiv.2412.13872
  doi: 10.48550/arXiv.2412.13872
  cited_by: 35
  "CMS W mass: m_W = 80.3602 +- 0.0099 GeV, resolving CDF anomaly"

PAPER: PDG 2024, S. Navas et al., "Review of Particle Physics", Phys. Rev. D 110, 030001 (2024)
  url: https://pdg.lbl.gov/
  doi: 10.1103/PhysRevD.110.030001
  cited_by: 8000
  "Z boson mass world average: m_Z = 91.1880 +- 0.0020 GeV from LEP"

PAPER: CDF Collaboration, "High-precision measurement of the W boson mass", Science 376, 170 (2022)
  url: https://doi.org/10.1126/science.abk1781
  doi: 10.1126/science.abk1781
  cited_by: 1200
  "CDF II anomalous result m_W = 80.4335 +- 0.0094 GeV -- now resolved by CMS"
-/

import PhysProof.Validation.Falsifiability
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.ParticlePhysics.GUTTest
import PhysProof.Validation.ParticleZooTest
import PhysProof.Validation.EmpiricalDischarge

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-- W boson mass from CMS (2024).
    Reference: CMS Collaboration (2024). -/
def w_boson_mass_cms : Measurement where
  experimentName := "W boson mass (CMS 2024)"
  source := "CMS Collaboration, arXiv:2412.13872 (2024), submitted to Nature"
  doi := "10.48550/arXiv.2412.13872"
  year := 2024
  value := 803602 / 10000 -- 80.3602 GeV
  uncertainty := 99 / 10000 -- ± 0.0099 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Z boson mass (PDG 2024 world average).
    The most precisely measured heavy particle. Matches the canonical
    value in `ParticleZooTest.z_boson_mass` (session 647 sync: a prior
    encoding stored the PDG 2022 value 91.1876 ± 0.0021 under a
    "PDG 2024" label with a Workman/PTEP-2022 citation).
    Reference: S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024). -/
def z_boson_mass_pdg : Measurement where
  experimentName := "Z boson mass (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 911880 / 10000 -- 91.1880 GeV
  uncertainty := 20 / 10000 -- ± 0.0020 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- W boson mass from CDF II (2022) — the anomalous measurement, encoded as a
    Measurement so the CMS-vs-CDF tension is stated at full strength (see
    `cdf_w_mass_as_measurement_disjoint`). Value ASSERTED from the cited paper,
    not derived. Reference: CDF Collaboration, Science 376, 170 (2022). -/
def w_boson_mass_cdf : Measurement where
  experimentName := "W boson mass (CDF II 2022)"
  source := "CDF Collaboration, Science 376, 170 (2022)"
  doi := "10.1126/science.abk1781"
  year := 2022
  value := 804335 / 10000 -- 80.4335 GeV
  uncertainty := 94 / 10000 -- ± 0.0094 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- The W boson mass is well-determined and positive. -/
theorem w_boson_mass_positive :
    (0 : ℝ) < (w_boson_mass_cms.value : ℝ) - w_boson_mass_cms.uncertainty := by
  simp [w_boson_mass_cms]; norm_num

/-- The W boson is lighter than the Z boson, as predicted by the SM:
    m_W = m_Z cos θ_W with cos θ_W < 1. -/
theorem w_lighter_than_z :
    (w_boson_mass_cms.value : ℝ) < z_boson_mass_pdg.value := by
  simp [w_boson_mass_cms, z_boson_mass_pdg]; norm_num

/-- The ratio m_W/m_Z lies in the sanity band [0.87, 0.89].

    **Scheme note (corrected pass 22).** An earlier docstring justified this
    band from the MS-bar value `sin²θ_W = 0.23121` — a scheme conflation:
    `√(1 − 0.23121) ≈ 0.8768`, while the measured ratio is `0.88126`. The
    ON-SHELL scheme *defines* `sin²θ_W := 1 − m_W²/m_Z²`, and the measured
    masses give `0.22338` (see `sin_sq_thetaW_onshell_in_band` below); the
    ~0.008 gap to the MS-bar `0.23121` is genuine scheme/radiative physics
    (`thetaW_scheme_gap_in_band`), not an inconsistency. The wide [0.87,
    0.89] band absorbs both schemes, which is why the conflation went
    unnoticed. -/
theorem w_z_ratio_consistent :
    (w_boson_mass_cms.value : ℝ) / z_boson_mass_pdg.value ∈ Set.Icc (87/100 : ℝ) (89/100) := by
  simp [w_boson_mass_cms, z_boson_mass_pdg]
  constructor <;> norm_num

/-! ## TestablePrediction instance -/

inductive WBosonMassTest : Type

/-- W mass test: SM predicts m_W from other parameters.
    The SM prediction is m_W = 80.357 ± 0.006 GeV. Bound: [80.2, 80.5] GeV. -/
noncomputable instance : TestablePrediction WBosonMassTest where
  theoreticalBound := Set.Icc (802/10) (805/10)
  measurement := w_boson_mass_cms

theorem wBosonMassTest_consistent :
    TestablePrediction.isConsistent (alpha := WBosonMassTest) := by
  change w_boson_mass_cms.consistentWith (Set.Icc (802/10) (805/10))
  apply Measurement.consistentWith_Icc
  · simp [w_boson_mass_cms]; norm_num
  · simp [w_boson_mass_cms]; norm_num

/-! ## Interval disjointness: W and Z are distinct particles -/

/-- The W and Z boson mass intervals are disjoint.
    W upper: 80.3701 GeV, Z lower: 91.1860 GeV. Gap ≈ 10.816 GeV.
    This proves they are genuinely distinct particles, not measurement noise. -/
theorem w_z_mass_disjoint :
    w_boson_mass_cms.disjointFrom z_boson_mass_pdg := by
  apply Measurement.disjointFrom_of_upper_lt_lower
  simp [w_boson_mass_cms, z_boson_mass_pdg]; norm_num

/-! ## Falsification chains -/

/-- The CDF II anomaly (m_W = 80.4335 ± 0.0094 GeV) is inconsistent with
    the CMS 2024 measurement. Any theory that predicted the CDF value is
    now under tension. Prove CMS measurement violates [80.42, 80.45]. -/
theorem cdf_anomaly_inconsistent :
    ¬ (w_boson_mass_cms.consistentWith (Set.Icc (8042/100) (8045/100))) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [w_boson_mass_cms] at this; linarith

/-- **The CMS 2024 and CDF II 2022 one-sigma W-mass intervals are disjoint.**
    CMS upper 80.3602 + 0.0099 = 80.3701 GeV < CDF lower 80.4335 − 0.0094 =
    80.4241 GeV; gap 0.0540 GeV (central-value gap 0.0733 GeV). Strengthens
    `cdf_anomaly_inconsistent` (which rejects the hand-typed bracket
    [80.42, 80.45]) to a Measurement-vs-Measurement statement. Both mass literals
    are asserted from their cited papers; the disjointness is derived from them.
    Flip test: a 10× uncertainty transcription slip (0.094) or any combined-sigma
    inflation past 0.0733 GeV overlaps the intervals and norm_num fails.
    (pass 28, s724.) -/
theorem cdf_w_mass_as_measurement_disjoint :
    w_boson_mass_cms.disjointFrom w_boson_mass_cdf := by
  apply Measurement.disjointFrom_of_upper_lt_lower
  simp [w_boson_mass_cms, w_boson_mass_cdf]; norm_num

/-- Any theory predicting degenerate W and Z masses (no Weinberg angle)
    is falsified by the 10+ GeV gap between their measurements. -/
theorem degenerate_wz_falsified (T : Prop)
    (hT : T → w_boson_mass_cms.consistentWith (Set.Icc 90 92)) : ¬ T := by
  apply Measurement.falsifies hT
  intro hc
  have := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [w_boson_mass_cms] at this; linarith

/-! ## Additional TestablePrediction -/

inductive ZBosonMassTest : Type

/-- Z mass test: LEP precision measurement should be in [91.0, 91.3] GeV. -/
noncomputable instance : TestablePrediction ZBosonMassTest where
  theoreticalBound := Set.Icc 91 (913/10)
  measurement := z_boson_mass_pdg

theorem zBosonMassTest_consistent :
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) := by
  change z_boson_mass_pdg.consistentWith (Set.Icc 91 (913/10))
  apply Measurement.consistentWith_Icc
  · simp [z_boson_mass_pdg]; norm_num
  · simp [z_boson_mass_pdg]; norm_num

/-! ## Type checks -/

#check w_boson_mass_cms
#check z_boson_mass_pdg
#check w_boson_mass_positive
#check w_lighter_than_z
#check w_z_ratio_consistent
#check w_z_mass_disjoint
#check cdf_anomaly_inconsistent
#check degenerate_wz_falsified
#check WBosonMassTest
#check wBosonMassTest_consistent
#check ZBosonMassTest
#check zBosonMassTest_consistent

/-! ## Long-chain reasoning: W/Z distinctness + Weinberg angle + CDF tension bundle -/

/-- **Long-chain reasoning theorem** bundling the W/Z mass measurements
    + Weinberg-angle ratio + CDF II anomaly inconsistency into one
    electroweak-precision witness.

    ### The chain

    1. **W/Z mass disjointness** (`w_z_mass_disjoint`): the two
       gauge-boson masses are formally disjoint at 1σ — gap ≥ 10.8 GeV.

    2. **m_W / m_Z = cos θ_W band** (`w_z_ratio_consistent`): ratio
       in `[0.87, 0.89]` — the on-shell Weinberg relation `m_W/m_Z = cos θ_W`
       at `sin²θ_W^{on-shell} = 0.2234` (see `sin_sq_thetaW_onshell_in_band`;
       the MS-bar 0.23121 differs by genuine scheme physics).

    3. **CDF II anomaly inconsistency** (`cdf_anomaly_inconsistent`):
       CMS 2024 measurement excludes the CDF II value `[80.42, 80.45]`
       — the 7σ CDF anomaly is *not* confirmed by CMS.

    Chain depth: 3 named cross-references → bundle. -/
theorem w_z_long_chain_electroweak_precision_with_cdf_tension :
    w_boson_mass_cms.disjointFrom z_boson_mass_pdg ∧
    (w_boson_mass_cms.value : ℝ) / (z_boson_mass_pdg.value : ℝ) ∈
      Set.Icc (87 / 100 : ℝ) (89 / 100) ∧
    ¬ w_boson_mass_cms.consistentWith (Set.Icc (8042/100 : ℝ) (8045/100)) :=
  ⟨w_z_mass_disjoint,
   w_z_ratio_consistent,
   cdf_anomaly_inconsistent⟩

#check w_z_long_chain_electroweak_precision_with_cdf_tension

/-! ## Pass 22: the on-shell weak mixing angle, derived from the masses

The on-shell renormalization scheme *defines* `sin²θ_W := 1 − m_W²/m_Z²`
(Sirlin 1980). Applied to this file's CMS-2024/PDG-2024 mass literals that
definition is exact rational kinematics — the same fixed-point pricing idiom
as CKM row unitarity (pass 18). The MS-bar value `0.23121` (GUTTest's
`weak_mixing_angle_pdg`) is a DIFFERENT scheme; the ~0.008 gap between the
two is genuine radiative-correction physics, bracketed below, not error. -/

/-- **The on-shell weak mixing angle from the measured masses:**
    `sin²θ_W^{on-shell} := 1 − (m_W/m_Z)²` evaluated at the CMS-2024 W mass
    and PDG-2024 Z mass. Numerically `0.2233835…` — a *defined* kinematic
    combination of two Measurement literals, not a fit. -/
noncomputable def sin_sq_thetaW_onshell : ℝ :=
  1 - ((w_boson_mass_cms.value : ℝ) / z_boson_mass_pdg.value) ^ 2

/-- **The on-shell angle lands in the kernel-checked band
    `[0.22337, 0.22339]`** — exact rational arithmetic on the two mass
    literals (margins ≈ 1.4×10⁻⁵ / 6.5×10⁻⁶). Load-bearing on both masses:
    shifting `m_W` by even its own 9.9 MeV uncertainty moves the value by
    ≈ 1.9×10⁻⁴, far outside the band. -/
theorem sin_sq_thetaW_onshell_in_band :
    sin_sq_thetaW_onshell ∈ Set.Icc (22337/100000 : ℝ) (22339/100000) := by
  unfold sin_sq_thetaW_onshell
  simp only [w_boson_mass_cms, z_boson_mass_pdg]
  rw [Set.mem_Icc]
  constructor <;> push_cast <;> norm_num

/-- **The MS-bar / on-shell scheme gap is bracketed: `0.007 < Δ < 0.009`.**
    `weak_mixing_angle_pdg` (GUTTest, MS-bar `0.23121`) minus the on-shell
    kinematic value is `0.00783…` — the genuine radiative-correction
    difference between the two renormalization schemes, now a theorem
    instead of a silent conflation. **Honest scope:** brackets the gap's
    *size* from the encoded literals; *deriving* it (electroweak loop
    corrections) stays open. -/
theorem thetaW_scheme_gap_in_band :
    (weak_mixing_angle_pdg.value : ℝ) - sin_sq_thetaW_onshell ∈
      Set.Icc (7/1000 : ℝ) (9/1000) := by
  unfold sin_sq_thetaW_onshell
  simp only [w_boson_mass_cms, z_boson_mass_pdg, weak_mixing_angle_pdg]
  rw [Set.mem_Icc]
  constructor <;> push_cast <;> norm_num

#check sin_sq_thetaW_onshell
#check sin_sq_thetaW_onshell_in_band
#check thetaW_scheme_gap_in_band

/-! ## Pass 28: cross-file kernel lock — the two Z-mass encodings are one literal -/

/-- **Cross-file kernel lock: `z_boson_mass_pdg` (this file) and
    `ParticleZooTest.z_boson_mass` carry the identical PDG-2024 literal verbatim** —
    value `911880/10000` (91.1880 GeV) and uncertainty `20/10000` (± 0.0020 GeV),
    both citing S. Navas et al., Phys. Rev. D 110, 030001 (2024). The
    `z_boson_mass_pdg` docstring has PROSE-claimed this match since the session-647
    sync; this theorem moves the claim into the kernel. The flip is historically
    validated: pre-s647 one copy stored the PDG-2022 value `91.1876 ± 0.0021`
    (Workman et al., PTEP 2022) under a "PDG 2024" label — under this lock that
    exact drift breaks the build instead of surviving silently. **Scope
    (transcription lock, not a derivation):** both defs *encode* PDG 2024; the
    equality certifies transcription consistency, nothing physical. A deliberate
    PDG refresh must co-update BOTH copies (or retire this lock), never patch
    around it. Same lock class as `qhe_alpha_shares_codata2018_literal`
    (CasimirQHETest). (pass 28, s724.) -/
theorem z_mass_cross_file_kernel_lock :
    z_boson_mass_pdg.value = z_boson_mass.value ∧
    z_boson_mass_pdg.uncertainty = z_boson_mass.uncertainty := by
  constructor <;> rfl

#check w_boson_mass_cdf
#check cdf_w_mass_as_measurement_disjoint
#check z_mass_cross_file_kernel_lock


/-! ## Empirical discharge certificate (session-787 idiom)

**IMPORT REQUIRED.** This file's import block (lines 139-142) does NOT yet
carry `import PhysProof.Validation.EmpiricalDischarge`; add it. No cycle:
`EmpiricalDischarge` imports only `TestablePrediction`, `Falsifiability`
and `Util.AssertPureKernel`.

The theory side is the Standard-Model electroweak-fit prediction
`m_W = 80.357 ± 0.006 GeV`, the number this file already commits to in the
`WBosonMassTest` instance docstring (line 227). It is fixed by `M_Z`, `G_F`,
`α`, `m_t`, `m_H` — inputs entirely independent of any W-mass measurement.
The window is that prediction widened to **3 σ_theory**: `[80.339, 80.375]`.
-/

/-- **Kernel lock: the CDF II literals used in the claim below are exactly
    `w_boson_mass_cdf`'s own 1σ endpoints.** If that Measurement is ever
    re-encoded, this breaks rather than drifting silently. -/
example :
    w_boson_mass_cdf.value - w_boson_mass_cdf.uncertainty = 804241/10000 ∧
    w_boson_mass_cdf.value + w_boson_mass_cdf.uncertainty = 804429/10000 := by
  unfold w_boson_mass_cdf; norm_num

/-- **The W-mass claim, indexed by the measured value.** Two conjuncts, each
    quantified over an entire *external* 1σ interval rather than over its
    central value:

    1. `q` lies more than 30 MeV below **every** value in the CDF II 2022
       interval `[80.4241, 80.4429]` GeV — the 2022 anomaly is excluded, not
       merely unconfirmed;
    2. `q` lies within 50 MeV of **every** value in the SM electroweak-fit
       interval `80.357 ± 0.006` GeV.

    The quantifiers are the content: the conclusion survives replacing either
    external number by any point of its own error bar. -/
def wMassSMFitCompatibleExcludesCDF (q : ℚ) : Prop :=
  (∀ m : ℚ, 804241/10000 ≤ m → m ≤ 804429/10000 → q + 3/100 < m) ∧
  (∀ p : ℚ, 80351/1000 ≤ p → p ≤ 80363/1000 → -(5/100) ≤ q - p ∧ q - p ≤ 5/100)

/-- **The certificate**, over CMS 2024 (arXiv:2412.13872): 80.3602 ± 0.0099 GeV.

    * `derivation` — holds at every rational of `[80.339, 80.375]`, and both
      conjuncts are ∀-statements, so `fun _ h _ => h` cannot typecheck here.
    * `refutable` — the claim is **false at the CDF II central value**
      80.4335 GeV. The best possible refuter: the certificate would not exist
      had CDF been right.
    * `notTheWindow` — 80.39 GeV satisfies the claim and lies outside the
      window (3.0σ above CMS, 4.6σ below CDF): an ordinary alternative
      outcome for a W-mass measurement, not a physical absurdity.
    * `discriminating` — window width 0.036 GeV ≤ 2 × (2σ) = 0.0396 GeV. -/
def cmsWMassDischarge : EmpiricalDischarge wMassSMFitCompatibleExcludesCDF where
  lo := 80339/1000
  hi := 80375/1000
  derivation := by
    intro q hlo hhi
    unfold wMassSMFitCompatibleExcludesCDF
    constructor
    · intro m hm1 _
      linarith
    · intro p hp1 hp2
      constructor
      · linarith
      · linarith
  refutable := ⟨804335/10000, by
    intro h
    unfold wMassSMFitCompatibleExcludesCDF at h
    have hc := h.1 (804335/10000) (by norm_num) (by norm_num)
    norm_num at hc⟩
  notTheWindow := ⟨8039/100, Or.inr (by norm_num), by
    unfold wMassSMFitCompatibleExcludesCDF
    constructor
    · intro m hm1 _
      linarith
    · intro p hp1 hp2
      constructor
      · linarith
      · linarith⟩
  datum := w_boson_mass_cms
  cited := by unfold w_boson_mass_cms; simp
  resolved := by unfold w_boson_mass_cms; norm_num
  evidence := by unfold Measurement.withinBandQ w_boson_mass_cms; norm_num
  slackFactor := 2
  discriminating := by unfold w_boson_mass_cms; norm_num

/-- **The discharge.** Unconditional, hypothesis-free, axiom-free: the CMS 2024
    W mass is SM-electroweak-fit compatible and sits strictly below the whole
    CDF II interval. The DOI carries the empirical warrant; the kernel carries
    the inference. The positive-direction dual of `cdf_anomaly_inconsistent`
    and `cdf_w_mass_as_measurement_disjoint` above. -/
theorem cms_w_mass_sm_compatible_not_cdf :
    wMassSMFitCompatibleExcludesCDF w_boson_mass_cms.value :=
  cmsWMassDischarge.discharge

/-- Read off concretely: the CMS value clears every point of the CDF II
    interval by more than 30 MeV. -/
example : ∀ m : ℚ, 804241/10000 ≤ m → m ≤ 804429/10000 →
    w_boson_mass_cms.value + 3/100 < m :=
  cms_w_mass_sm_compatible_not_cdf.1

#check cmsWMassDischarge
#check cms_w_mass_sm_compatible_not_cdf

/-! ## Derived on-shell Weinberg angle and electroweak discharge locks -/

/-- **Derived Sirlin on-shell weak mixing angle and scheme-gap lock.**
    Connects the kinematic on-shell weak mixing angle
    `sin_sq_thetaW_onshell = 1 − (m_W / m_Z)² ∈ [0.22337, 0.22339]`, its
    radiative scheme gap against the MS-bar `weak_mixing_angle_pdg`
    (`thetaW_scheme_gap_in_band`), the mass ratio `m_W / m_Z ∈ [0.87, 0.89]`,
    the cross-file Z-mass lock (`z_mass_cross_file_kernel_lock`), and the
    `WBosonMassTest` and `ZBosonMassTest` consistency certificates. -/
theorem wboson_onshell_weinberg_angle_matches_derived :
    sin_sq_thetaW_onshell ∈ Set.Icc (22337 / 100000 : ℝ) (22339 / 100000) ∧
    (weak_mixing_angle_pdg.value : ℝ) - sin_sq_thetaW_onshell ∈
      Set.Icc (7 / 1000 : ℝ) (9 / 1000) ∧
    (w_boson_mass_cms.value : ℝ) / z_boson_mass_pdg.value ∈
      Set.Icc (87 / 100 : ℝ) (89 / 100) ∧
    z_boson_mass_pdg.value = z_boson_mass.value ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) :=
  ⟨sin_sq_thetaW_onshell_in_band,
   thetaW_scheme_gap_in_band,
   w_z_ratio_consistent,
   z_mass_cross_file_kernel_lock.1,
   wBosonMassTest_consistent,
   zBosonMassTest_consistent⟩

/-- **Derived CMS W-mass empirical discharge and CDF II exclusion lock.**
    Connects the `EmpiricalDischarge` certificate
    `cms_w_mass_sm_compatible_not_cdf` (`wMassSMFitCompatibleExcludesCDF w_boson_mass_cms.value`),
    the 1σ interval disjointness between CMS 2024 and CDF II 2022
    (`cdf_w_mass_as_measurement_disjoint`), the 1σ W–Z mass disjointness
    (`w_z_mass_disjoint`), and `WBosonMassTest` consistency. -/
theorem wboson_sm_fit_discharge_matches_derived :
    wMassSMFitCompatibleExcludesCDF w_boson_mass_cms.value ∧
    w_boson_mass_cms.disjointFrom w_boson_mass_cdf ∧
    w_boson_mass_cms.disjointFrom z_boson_mass_pdg ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) :=
  ⟨cms_w_mass_sm_compatible_not_cdf,
   cdf_w_mass_as_measurement_disjoint,
   w_z_mass_disjoint,
   wBosonMassTest_consistent⟩

#check wboson_onshell_weinberg_angle_matches_derived
#check wboson_sm_fit_discharge_matches_derived
example : sin_sq_thetaW_onshell ∈ Set.Icc (22337 / 100000 : ℝ) (22339 / 100000) :=
  wboson_onshell_weinberg_angle_matches_derived.1
example : w_boson_mass_cms.disjointFrom w_boson_mass_cdf :=
  wboson_sm_fit_discharge_matches_derived.2.1
assert_pure_kernel wboson_onshell_weinberg_angle_matches_derived
assert_pure_kernel wboson_sm_fit_discharge_matches_derived

/-! ## Wave 5: Electroweak SU(2)_L gauge coupling, Higgs VEV, and custodial ρ-parameter locks -/

/-- Tree-level `SU(2)_L` weak gauge coupling squared `g₂² := 4 m_W² / v²` from the
    electroweak symmetry-breaking relation `m_W = g₂ v / 2`. -/
noncomputable def wboson_w5_su2GaugeCouplingSq (m_W v : ℝ) : ℝ :=
  4 * m_W ^ 2 / v ^ 2

/-- Tree-level Veltman–Sirlin custodial parameter `ρ := m_W² / (m_Z² (1 − sin²θ_W))`.
    Identically `1` in the Sirlin on-shell scheme (`sin²θ_W = 1 − m_W²/m_Z²`), and
    shifted above `1` by radiative loop corrections when evaluated against the
    MS-bar weak mixing angle `sin²θ_W(M_Z) = 0.23121`. -/
noncomputable def wboson_w5_custodialRho (m_W m_Z sin2_thetaW : ℝ) : ℝ :=
  m_W ^ 2 / (m_Z ^ 2 * (1 - sin2_thetaW))

/-- **Derived `SU(2)_L` gauge coupling squared, Fermi-derived Higgs VEV, and on-shell `cos²θ_W` lock.**
    Connects the tree-level weak coupling `g₂² = 4 m_W² / v² ∈ [0.425, 0.427]`
    (giving `g₂ ≈ 0.6528`), the Fermi-constant-derived Higgs VEV band
    `higgsVev_derived ∈ [246, 247]` GeV (`higgsVev_derived_mem_band`), the exact
    on-shell cosine-squared identity `1 − sin_sq_thetaW_onshell = (m_W / m_Z)²`,
    and the W-boson positivity and mass-ordering theorems (`w_boson_mass_positive`,
    `w_lighter_than_z`). -/
theorem wboson_w5_su2_gauge_coupling_and_vev_matches_derived :
    wboson_w5_su2GaugeCouplingSq w_boson_mass_cms.value higgs_vev.value ∈
      Set.Icc (425 / 1000 : ℝ) (427 / 1000) ∧
    higgsVev_derived ∈ Set.Icc (246 : ℝ) 247 ∧
    1 - sin_sq_thetaW_onshell =
      ((w_boson_mass_cms.value : ℝ) / z_boson_mass_pdg.value) ^ 2 ∧
    (0 : ℝ) < (w_boson_mass_cms.value : ℝ) - w_boson_mass_cms.uncertainty ∧
    (w_boson_mass_cms.value : ℝ) < z_boson_mass_pdg.value := by
  refine ⟨?_, higgsVev_derived_mem_band, ?_, w_boson_mass_positive, w_lighter_than_z⟩
  · unfold wboson_w5_su2GaugeCouplingSq
    simp only [w_boson_mass_cms, higgs_vev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold sin_sq_thetaW_onshell
    ring

/-- **Derived Veltman–Sirlin custodial `ρ`-parameter and running Weinberg-angle lock.**
    Proves that `wboson_w5_custodialRho` is identically `1` in the Sirlin on-shell
    scheme (`sin_sq_thetaW_onshell`), lies in `[1.010, 1.011]` when evaluated at
    the PDG MS-bar angle `weak_mixing_angle_pdg` (`0.23121`), and connects this
    to the GUT-running Weinberg-angle prediction `weinbergAngle_running 59.0 29.57 ∈ [0.231, 0.2315]`
    (`weinbergAngle_running_MZ_band`) and the consistency certificates of
    `WeakMixingAngleTest`, `WBosonMassTest`, and `ZBosonMassTest`. -/
theorem wboson_w5_custodial_rho_and_running_weinberg_matches_derived :
    wboson_w5_custodialRho w_boson_mass_cms.value z_boson_mass_pdg.value
      sin_sq_thetaW_onshell = 1 ∧
    wboson_w5_custodialRho w_boson_mass_cms.value z_boson_mass_pdg.value
      weak_mixing_angle_pdg.value ∈ Set.Icc (1010 / 1000 : ℝ) (1011 / 1000) ∧
    weinbergAngle_running 59.0 29.57 ∈
      Set.Icc (231 / 1000 : ℝ) (2315 / 10000) ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) := by
  refine ⟨?_, ?_, weinbergAngle_running_MZ_band, weakMixingAngleTest_consistent,
    wBosonMassTest_consistent, zBosonMassTest_consistent⟩
  · unfold wboson_w5_custodialRho sin_sq_thetaW_onshell
    simp only [w_boson_mass_cms, z_boson_mass_pdg]
    push_cast
    norm_num
  · unfold wboson_w5_custodialRho
    simp only [w_boson_mass_cms, z_boson_mass_pdg, weak_mixing_angle_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

#check wboson_w5_su2_gauge_coupling_and_vev_matches_derived
#check wboson_w5_custodial_rho_and_running_weinberg_matches_derived
example : wboson_w5_custodialRho w_boson_mass_cms.value z_boson_mass_pdg.value
    sin_sq_thetaW_onshell = 1 :=
  wboson_w5_custodial_rho_and_running_weinberg_matches_derived.1
assert_pure_kernel wboson_w5_su2_gauge_coupling_and_vev_matches_derived
assert_pure_kernel wboson_w5_custodial_rho_and_running_weinberg_matches_derived

/-- Tree-level `U(1)_Y` hypercharge gauge coupling squared
    `g'² := 4 (m_Z² − m_W²) / v²` from `m_Z² = (g₂² + g'²) v² / 4` and
    `m_W² = g₂² v² / 4`. -/
noncomputable def wboson_s988_u1HyperchargeCouplingSq (m_W m_Z v : ℝ) : ℝ :=
  4 * (m_Z ^ 2 - m_W ^ 2) / v ^ 2

/-- On-shell weak mixing tangent squared `tan²θ_W^{on-shell} := sin²θ_W / (1 − sin²θ_W)`. -/
noncomputable def wboson_s988_tanSqThetaW_onshell : ℝ :=
  sin_sq_thetaW_onshell / (1 - sin_sq_thetaW_onshell)

/-- Kinematic Sirlin on-shell weak mixing angle `sin²θ_W(m_W, m_Z) := 1 − (m_W / m_Z)²`
    as a function of arbitrary W and Z masses. -/
noncomputable def wboson_s988_sinSqThetaW (m_W m_Z : ℝ) : ℝ :=
  1 - (m_W / m_Z) ^ 2

/-- **Derived `U(1)_Y` hypercharge coupling squared and on-shell `tan²θ_W` lock.**
    Proves the tree-level neutral-current coupling sum identity
    `g₂² + g'² = 4 m_Z² / v²`, the exact on-shell tangent-squared formula
    `tan²θ_W^{on-shell} = (m_Z² − m_W²) / m_W² ∈ [0.2876, 0.2877]`, the
    `U(1)_Y` coupling enclosure `g'²(m_W, m_Z, v) ∈ [0.1225, 0.1227]` at the
    CMS/PDG/Higgs-VEV benchmarks, and connects them to `WBosonMassTest` and
    `ZBosonMassTest` consistency. -/
theorem wboson_s988_u1_hypercharge_and_tan_theta_matches_derived :
    (∀ m_W m_Z v : ℝ,
      wboson_w5_su2GaugeCouplingSq m_W v +
        wboson_s988_u1HyperchargeCouplingSq m_W m_Z v = 4 * m_Z ^ 2 / v ^ 2) ∧
    wboson_s988_tanSqThetaW_onshell =
      ((z_boson_mass_pdg.value : ℝ) ^ 2 - (w_boson_mass_cms.value : ℝ) ^ 2) /
        (w_boson_mass_cms.value : ℝ) ^ 2 ∧
    wboson_s988_tanSqThetaW_onshell ∈ Set.Icc (2876 / 10000 : ℝ) (2877 / 10000) ∧
    wboson_s988_u1HyperchargeCouplingSq w_boson_mass_cms.value
      z_boson_mass_pdg.value higgs_vev.value ∈
      Set.Icc (1225 / 10000 : ℝ) (1227 / 10000) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, wBosonMassTest_consistent, zBosonMassTest_consistent⟩
  · intro m_W m_Z v
    unfold wboson_w5_su2GaugeCouplingSq wboson_s988_u1HyperchargeCouplingSq
    ring
  · unfold wboson_s988_tanSqThetaW_onshell sin_sq_thetaW_onshell
    simp only [w_boson_mass_cms, z_boson_mass_pdg]
    push_cast
    norm_num
  · unfold wboson_s988_tanSqThetaW_onshell sin_sq_thetaW_onshell
    simp only [w_boson_mass_cms, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_s988_u1HyperchargeCouplingSq
    simp only [w_boson_mass_cms, z_boson_mass_pdg, higgs_vev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived Z–W mass-squared splitting and CDF II on-shell angle shift lock.**
    Connects the exact mass-squared splitting identity
    `m_Z² − m_W² = m_Z² · sin_sq_thetaW_onshell ∈ [1857, 1858]` GeV² at the
    CMS 2024 / PDG 2024 values to the downward shift of the on-shell weak
    mixing angle evaluated at the anomalous CDF II 2022 W mass
    (`wboson_s988_sinSqThetaW w_boson_mass_cdf.value z_boson_mass_pdg.value ∈ [0.2219, 0.2220]`,
    strictly below the CMS on-shell band `[0.22337, 0.22339]`), alongside
    `cdf_w_mass_as_measurement_disjoint` and `WBosonMassTest` consistency. -/
theorem wboson_s988_mass_squared_splitting_and_cdf_shift_matches_derived :
    (z_boson_mass_pdg.value : ℝ) ^ 2 - (w_boson_mass_cms.value : ℝ) ^ 2 =
      (z_boson_mass_pdg.value : ℝ) ^ 2 * sin_sq_thetaW_onshell ∧
    (z_boson_mass_pdg.value : ℝ) ^ 2 - (w_boson_mass_cms.value : ℝ) ^ 2 ∈
      Set.Icc (1857 : ℝ) 1858 ∧
    wboson_s988_sinSqThetaW w_boson_mass_cms.value z_boson_mass_pdg.value =
      sin_sq_thetaW_onshell ∧
    wboson_s988_sinSqThetaW w_boson_mass_cdf.value z_boson_mass_pdg.value ∈
      Set.Icc (2219 / 10000 : ℝ) (2220 / 10000) ∧
    wboson_s988_sinSqThetaW w_boson_mass_cdf.value z_boson_mass_pdg.value <
      22337 / 100000 ∧
    w_boson_mass_cms.disjointFrom w_boson_mass_cdf ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) := by
  refine ⟨?_, ?_, rfl, ?_, ?_, cdf_w_mass_as_measurement_disjoint, wBosonMassTest_consistent⟩
  · unfold sin_sq_thetaW_onshell
    simp only [w_boson_mass_cms, z_boson_mass_pdg]
    push_cast
    norm_num
  · simp only [w_boson_mass_cms, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_s988_sinSqThetaW
    simp only [w_boson_mass_cdf, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_s988_sinSqThetaW
    simp only [w_boson_mass_cdf, z_boson_mass_pdg]
    push_cast
    norm_num

#check wboson_s988_u1HyperchargeCouplingSq
#check wboson_s988_tanSqThetaW_onshell
#check wboson_s988_sinSqThetaW
#check wboson_s988_u1_hypercharge_and_tan_theta_matches_derived
#check wboson_s988_mass_squared_splitting_and_cdf_shift_matches_derived
assert_pure_kernel wboson_s988_u1_hypercharge_and_tan_theta_matches_derived
assert_pure_kernel wboson_s988_mass_squared_splitting_and_cdf_shift_matches_derived

/-! ## Wave 14 (s992): Electroweak charge harmonic relation & linear W–Z mass gap -/

/-- Tree-level squared electromagnetic coupling `e² = 4 m_W² (m_Z² − m_W²) / (v² m_Z²)`
    in the Sirlin on-shell scheme (`e² = g₂² sin²θ_W = g₂² g'² / (g₂² + g'²)`). -/
noncomputable def wboson_s992_electricChargeSq (mW mZ v : ℝ) : ℝ :=
  4 * mW ^ 2 * (mZ ^ 2 - mW ^ 2) / (v ^ 2 * mZ ^ 2)

/-- **Derived tree-level electric charge harmonic coupling relation `e² = g₂² g'² / (g₂² + g'²)` lock.**
    Proves the polynomial identity `e²(m_W, m_Z, v) · m_Z² = g₂²(m_W, v) · (m_Z² − m_W²)`
    and shows that at the CMS 2024 / PDG 2024 on-shell parameters `w_boson_mass_cms`,
    `z_boson_mass_pdg`, and `higgs_vev`, the squared electric charge
    `wboson_s992_electricChargeSq` equals both `g₂² · sin_sq_thetaW_onshell` and the
    harmonic combination `g₂² g'² / (g₂² + g'²)` and lies in `[0.09517, 0.09519]`,
    alongside `WBosonMassTest` and `ZBosonMassTest` consistency. -/
theorem wboson_s992_electric_charge_harmonic_relation_matches_derived :
    (∀ mW mZ v : ℝ, mZ ≠ 0 → v ≠ 0 →
      wboson_s992_electricChargeSq mW mZ v * mZ ^ 2 =
        wboson_w5_su2GaugeCouplingSq mW v * (mZ ^ 2 - mW ^ 2)) ∧
    wboson_w5_su2GaugeCouplingSq w_boson_mass_cms.value higgs_vev.value *
      sin_sq_thetaW_onshell =
      wboson_s992_electricChargeSq
        w_boson_mass_cms.value z_boson_mass_pdg.value higgs_vev.value ∧
    (wboson_w5_su2GaugeCouplingSq w_boson_mass_cms.value higgs_vev.value *
      wboson_s988_u1HyperchargeCouplingSq
        w_boson_mass_cms.value z_boson_mass_pdg.value higgs_vev.value) /
      (wboson_w5_su2GaugeCouplingSq w_boson_mass_cms.value higgs_vev.value +
      wboson_s988_u1HyperchargeCouplingSq
        w_boson_mass_cms.value z_boson_mass_pdg.value higgs_vev.value) =
      wboson_s992_electricChargeSq
        w_boson_mass_cms.value z_boson_mass_pdg.value higgs_vev.value ∧
    wboson_s992_electricChargeSq
        w_boson_mass_cms.value z_boson_mass_pdg.value higgs_vev.value ∈
      Set.Icc (9517 / 100000 : ℝ) (9519 / 100000) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, wBosonMassTest_consistent, zBosonMassTest_consistent⟩
  · intro mW mZ v hmZ hv
    unfold wboson_s992_electricChargeSq wboson_w5_su2GaugeCouplingSq
    field_simp
  · unfold wboson_w5_su2GaugeCouplingSq sin_sq_thetaW_onshell wboson_s992_electricChargeSq
    simp only [w_boson_mass_cms, z_boson_mass_pdg, higgs_vev]
    push_cast
    norm_num
  · unfold wboson_w5_su2GaugeCouplingSq wboson_s988_u1HyperchargeCouplingSq wboson_s992_electricChargeSq
    simp only [w_boson_mass_cms, z_boson_mass_pdg, higgs_vev]
    push_cast
    norm_num
  · unfold wboson_s992_electricChargeSq
    simp only [w_boson_mass_cms, z_boson_mass_pdg, higgs_vev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived Z–W linear mass gap factorization, `cos²θ_W` enclosure, and CDF II 7σ offset lock.**
    Proves the difference-of-squares factorization `m_Z² − m_W² = (m_Z − m_W)(m_Z + m_W)`,
    evaluates the exact linear Z–W mass gap `m_Z − m_W = 54139 / 5000` (`10.8278` GeV)
    and sum `m_Z + m_W = 857741 / 5000` (`171.5482` GeV), encloses the on-shell
    squared mass ratio `cos²θ_W = m_W² / m_Z² = 1 − sin_sq_thetaW_onshell` in
    `[0.77661, 0.77663]`, verifies that the CDF II 2022 vs CMS 2024 linear mass shift
    `80.4335 − 80.3602 = 0.0733` GeV exceeds `7 × w_boson_mass_cms.uncertainty`,
    and bundles `WBosonMassTest` and `ZBosonMassTest` consistency. -/
theorem wboson_s992_linear_mass_gap_and_pdg2024_pull_matches_derived :
    (∀ mZ mW : ℝ, mZ ^ 2 - mW ^ 2 = (mZ - mW) * (mZ + mW)) ∧
    (z_boson_mass_pdg.value : ℝ) - (w_boson_mass_cms.value : ℝ) = 54139 / 5000 ∧
    (z_boson_mass_pdg.value : ℝ) + (w_boson_mass_cms.value : ℝ) = 857741 / 5000 ∧
    ((w_boson_mass_cms.value : ℝ) / (z_boson_mass_pdg.value : ℝ)) ^ 2 =
      1 - sin_sq_thetaW_onshell ∧
    1 - sin_sq_thetaW_onshell ∈ Set.Icc (77661 / 100000 : ℝ) (77663 / 100000) ∧
    (w_boson_mass_cdf.value : ℝ) - (w_boson_mass_cms.value : ℝ) = 733 / 10000 ∧
    7 * (w_boson_mass_cms.uncertainty : ℝ) <
      (w_boson_mass_cdf.value : ℝ) - (w_boson_mass_cms.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) := by
  refine ⟨fun mZ mW => by ring, ?_, ?_, ?_, ?_, ?_, ?_,
    wBosonMassTest_consistent, zBosonMassTest_consistent⟩
  · simp only [z_boson_mass_pdg, w_boson_mass_cms]; push_cast; norm_num
  · simp only [z_boson_mass_pdg, w_boson_mass_cms]; push_cast; norm_num
  · unfold sin_sq_thetaW_onshell; ring
  · unfold sin_sq_thetaW_onshell
    simp only [w_boson_mass_cms, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · simp only [w_boson_mass_cdf, w_boson_mass_cms]; push_cast; norm_num
  · simp only [w_boson_mass_cdf, w_boson_mass_cms]; push_cast; norm_num

/-- On-shell weak double-angle cosine `cos(2θ_W) = cos²θ_W − sin²θ_W = (2 m_W² − m_Z²) / m_Z²`
    governing vector-vs-axial electroweak neutral-current couplings. -/
noncomputable def wboson_w19_cosTwoThetaW (m_W m_Z : ℝ) : ℝ :=
  (2 * m_W ^ 2 - m_Z ^ 2) / m_Z ^ 2

/-- **Derived Veltman custodial `Δρ = ρ - 1` radiative scheme-gap formula and CDF II
    oblique `ρ`-parameter shift.**
    Proves the exact algebraic identity `ρ(m_W, m_Z, s_W²) - 1 = (s_W² - sin²θ_W^{on-shell}(m_W, m_Z)) / (1 - s_W²)`,
    brackets the CMS 2024 MS-bar custodial shift `ρ_CMS - 1` in `[0.0101, 0.0102]`, brackets the
    anomalous CDF II 2022 value `ρ_CDF` in `[1.0120, 1.0121]` with upward shift
    `ρ_CDF - ρ_CMS ∈ [0.0018, 0.0019]`, and conjoins `WBosonMassTest`, `ZBosonMassTest`,
    and `WeakMixingAngleTest` consistency. -/
theorem wboson_w19_veltman_delta_rho_from_scheme_gap_and_cdf_rho_shift_matches_derived :
    (∀ m_W m_Z s2 : ℝ, m_Z ≠ 0 → 1 - s2 ≠ 0 →
      wboson_w5_custodialRho m_W m_Z s2 - 1 =
        (s2 - wboson_s988_sinSqThetaW m_W m_Z) / (1 - s2)) ∧
    wboson_w5_custodialRho w_boson_mass_cms.value z_boson_mass_pdg.value
      weak_mixing_angle_pdg.value - 1 ∈ Set.Icc (101 / 10000 : ℝ) (102 / 10000) ∧
    wboson_w5_custodialRho w_boson_mass_cdf.value z_boson_mass_pdg.value
      weak_mixing_angle_pdg.value ∈ Set.Icc (10120 / 10000 : ℝ) (10121 / 10000) ∧
    wboson_w5_custodialRho w_boson_mass_cdf.value z_boson_mass_pdg.value
      weak_mixing_angle_pdg.value -
      wboson_w5_custodialRho w_boson_mass_cms.value z_boson_mass_pdg.value
        weak_mixing_angle_pdg.value ∈ Set.Icc (18 / 10000 : ℝ) (19 / 10000) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨?_, ?_, ?_, ?_,
    wBosonMassTest_consistent, zBosonMassTest_consistent, weakMixingAngleTest_consistent⟩
  · intro m_W m_Z s2 hmZ hs2
    unfold wboson_w5_custodialRho wboson_s988_sinSqThetaW
    field_simp
    ring
  · unfold wboson_w5_custodialRho
    simp only [w_boson_mass_cms, z_boson_mass_pdg, weak_mixing_angle_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_w5_custodialRho
    simp only [w_boson_mass_cdf, z_boson_mass_pdg, weak_mixing_angle_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_w5_custodialRho
    simp only [w_boson_mass_cdf, w_boson_mass_cms, z_boson_mass_pdg,
      weak_mixing_angle_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived `g'² / g₂² = tan²θ_W` gauge-coupling ratio, on-shell `cos(2θ_W) ∈ [0.5532, 0.5533]`,
    and CMS-vs-CDF combined-variance pull (`Δm_W² > 28 (σ_CMS² + σ_CDF²)`).**
    Proves that the hypercharge-to-weak coupling ratio `g'² / g₂²` equals `(m_Z² - m_W²) / m_W² = tan²θ_W`,
    proves `cos(2θ_W) = 1 - 2 sin²θ_W ∈ [0.5532, 0.5533]` at the CMS/PDG masses, evaluates the
    combined variance `σ_CMS² + σ_CDF² = 18637 / 10⁸` GeV² and proves `(m_CDF - m_CMS)² > 28 (σ_CMS² + σ_CDF²)`
    (`> 5.29 σ` combined two-experiment pull), alongside `WBosonMassTest` and `ZBosonMassTest` consistency. -/
theorem wboson_w19_neutral_charged_coupling_ratio_and_double_angle_cosine_matches_derived :
    (∀ m_W m_Z v : ℝ, m_W ≠ 0 → v ≠ 0 →
      wboson_s988_u1HyperchargeCouplingSq m_W m_Z v / wboson_w5_su2GaugeCouplingSq m_W v =
        (m_Z ^ 2 - m_W ^ 2) / m_W ^ 2) ∧
    (∀ m_W m_Z : ℝ, m_Z ≠ 0 →
      wboson_w19_cosTwoThetaW m_W m_Z = 1 - 2 * wboson_s988_sinSqThetaW m_W m_Z) ∧
    wboson_w19_cosTwoThetaW w_boson_mass_cms.value z_boson_mass_pdg.value ∈
      Set.Icc (5532 / 10000 : ℝ) (5533 / 10000) ∧
    (w_boson_mass_cms.uncertainty : ℝ) ^ 2 + (w_boson_mass_cdf.uncertainty : ℝ) ^ 2 =
      18637 / 100000000 ∧
    28 * ((w_boson_mass_cms.uncertainty : ℝ) ^ 2 + (w_boson_mass_cdf.uncertainty : ℝ) ^ 2) <
      ((w_boson_mass_cdf.value : ℝ) - w_boson_mass_cms.value) ^ 2 ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, wBosonMassTest_consistent, zBosonMassTest_consistent⟩
  · intro m_W m_Z v hmW hv
    unfold wboson_s988_u1HyperchargeCouplingSq wboson_w5_su2GaugeCouplingSq
    field_simp
  · intro m_W m_Z hmZ
    unfold wboson_w19_cosTwoThetaW wboson_s988_sinSqThetaW
    field_simp
    ring
  · unfold wboson_w19_cosTwoThetaW
    simp only [w_boson_mass_cms, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · simp only [w_boson_mass_cms, w_boson_mass_cdf]; push_cast; norm_num
  · simp only [w_boson_mass_cms, w_boson_mass_cdf]; push_cast; norm_num

/-- Standard Model Z-boson vector coupling `g_V^ℓ(s_W²) = -1/2 + 2 s_W²` to charged leptons. -/
noncomputable def wboson_w23_chargedLeptonVectorCoupling (s2 : ℝ) : ℝ :=
  -1 / 2 + 2 * s2

/-- Tree-level combined neutral-current gauge coupling squared `g_Z² = g₂² + g'² = 4 m_Z² / v²`. -/
noncomputable def wboson_w23_neutralCurrentCouplingSq (m_Z v : ℝ) : ℝ :=
  4 * m_Z ^ 2 / v ^ 2

/-- **Derived Z-pole charged-lepton vector coupling `g_V^ℓ = -1/2 + 2 sin²θ_W` and
    on-shell vs MS-bar radiative scheme shift.**
    Proves the exact identities `g_V^ℓ(sin²θ_W(m_W, m_Z)) = 1/2 - cos(2θ_W(m_W, m_Z))` and
    `g_V^ℓ(s₂)² + (-1/2)² = 1/2 - 2 s₂ + 4 s₂²`, evaluates the MS-bar vector coupling
    `g_V^ℓ(0.23121) = -1879 / 50000 ∈ [-0.038, -0.037]`, encloses the on-shell vector coupling
    `g_V^ℓ(sin_sq_thetaW_onshell)` in `[-0.0533, -0.0532]` with scheme shift in `[0.0156, 0.0157]`,
    and conjoins `WBosonMassTest`, `ZBosonMassTest`, and `WeakMixingAngleTest` consistency. -/
theorem wboson_w23_lepton_vector_coupling_and_scheme_sensitivity_matches_derived :
    (∀ m_W m_Z : ℝ, m_Z ≠ 0 →
      wboson_w23_chargedLeptonVectorCoupling (wboson_s988_sinSqThetaW m_W m_Z) =
        1 / 2 - wboson_w19_cosTwoThetaW m_W m_Z) ∧
    (∀ s2 : ℝ,
      wboson_w23_chargedLeptonVectorCoupling s2 ^ 2 + (-1 / 2 : ℝ) ^ 2 =
        1 / 2 - 2 * s2 + 4 * s2 ^ 2) ∧
    wboson_w23_chargedLeptonVectorCoupling weak_mixing_angle_pdg.value = -1879 / 50000 ∧
    wboson_w23_chargedLeptonVectorCoupling weak_mixing_angle_pdg.value ∈
      Set.Icc (-38 / 1000 : ℝ) (-37 / 1000) ∧
    wboson_w23_chargedLeptonVectorCoupling sin_sq_thetaW_onshell ∈
      Set.Icc (-533 / 10000 : ℝ) (-532 / 10000) ∧
    wboson_w23_chargedLeptonVectorCoupling weak_mixing_angle_pdg.value -
      wboson_w23_chargedLeptonVectorCoupling sin_sq_thetaW_onshell ∈
      Set.Icc (156 / 10000 : ℝ) (157 / 10000) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨?_, fun s2 => by unfold wboson_w23_chargedLeptonVectorCoupling; ring,
    ?_, ?_, ?_, ?_,
    wBosonMassTest_consistent, zBosonMassTest_consistent, weakMixingAngleTest_consistent⟩
  · intro m_W m_Z hmZ
    unfold wboson_w23_chargedLeptonVectorCoupling wboson_s988_sinSqThetaW wboson_w19_cosTwoThetaW
    field_simp
    ring
  · unfold wboson_w23_chargedLeptonVectorCoupling
    simp only [weak_mixing_angle_pdg]; push_cast; norm_num
  · unfold wboson_w23_chargedLeptonVectorCoupling
    simp only [weak_mixing_angle_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_w23_chargedLeptonVectorCoupling sin_sq_thetaW_onshell
    simp only [w_boson_mass_cms, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_w23_chargedLeptonVectorCoupling sin_sq_thetaW_onshell
    simp only [weak_mixing_angle_pdg, w_boson_mass_cms, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived reciprocal coupling additivity `1/e² = 1/g₂² + 1/g'²`, neutral-current
    product `g_Z² e² = g₂² g'²`, and `g_Z² ∈ [0.548, 0.549]` enclosure.**
    Proves the exact electroweak coupling identities `1/g₂² + 1/g'² = 1/e²` and
    `g_Z² · e² = g₂² · g'²`, encloses the combined neutral-current coupling squared
    `g_Z² = 4 m_Z² / v²` in `[0.548, 0.549]` and the reciprocal electric charge squared
    `1 / e²` in `[10.50, 10.51]` at the CMS/PDG/Higgs-VEV values, and conjoins
    `WBosonMassTest` and `ZBosonMassTest` consistency. -/
theorem wboson_w23_inverse_charge_additivity_and_gz_coupling_matches_derived :
    (∀ m_W m_Z v : ℝ, m_W ≠ 0 → m_Z ^ 2 - m_W ^ 2 ≠ 0 → v ≠ 0 →
      1 / wboson_w5_su2GaugeCouplingSq m_W v +
        1 / wboson_s988_u1HyperchargeCouplingSq m_W m_Z v =
        1 / wboson_s992_electricChargeSq m_W m_Z v) ∧
    (∀ m_W m_Z v : ℝ, m_Z ≠ 0 → v ≠ 0 →
      wboson_w23_neutralCurrentCouplingSq m_Z v *
        wboson_s992_electricChargeSq m_W m_Z v =
        wboson_w5_su2GaugeCouplingSq m_W v *
          wboson_s988_u1HyperchargeCouplingSq m_W m_Z v) ∧
    wboson_w23_neutralCurrentCouplingSq z_boson_mass_pdg.value higgs_vev.value ∈
      Set.Icc (548 / 1000 : ℝ) (549 / 1000) ∧
    1 / wboson_s992_electricChargeSq
        w_boson_mass_cms.value z_boson_mass_pdg.value higgs_vev.value ∈
      Set.Icc (1050 / 100 : ℝ) (1051 / 100) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, wBosonMassTest_consistent, zBosonMassTest_consistent⟩
  · intro m_W m_Z v hmW hdiff hv
    unfold wboson_w5_su2GaugeCouplingSq wboson_s988_u1HyperchargeCouplingSq
      wboson_s992_electricChargeSq
    field_simp
    ring
  · intro m_W m_Z v hmZ hv
    unfold wboson_w23_neutralCurrentCouplingSq wboson_s992_electricChargeSq
      wboson_w5_su2GaugeCouplingSq wboson_s988_u1HyperchargeCouplingSq
    field_simp
  · unfold wboson_w23_neutralCurrentCouplingSq
    simp only [z_boson_mass_pdg, higgs_vev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_s992_electricChargeSq
    simp only [w_boson_mass_cms, z_boson_mass_pdg, higgs_vev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- Z-pole charged-lepton left-right parity-violation asymmetry parameter
    `A_ℓ(s_W²) = -2 g_V^ℓ g_A^ℓ / ((g_V^ℓ)² + (g_A^ℓ)²) = (1 - 4 s_W²) / (1 - 4 s_W² + 8 s_W⁴)`. -/
noncomputable def wboson_w27_leptonLeftRightAsymmetry (s2 : ℝ) : ℝ :=
  (1 - 4 * s2) / (1 - 4 * s2 + 8 * s2 ^ 2)

/-- Inverse-variance weighted mean `(m₁ / σ₁² + m₂ / σ₂²) / (1 / σ₁² + 1 / σ₂²)` of two
    W-boson mass measurements `(m₁ ± σ₁)` and `(m₂ ± σ₂)`. -/
noncomputable def wboson_w27_inverseVarianceWeightedMass (m1 s1 m2 s2 : ℝ) : ℝ :=
  (m1 / s1 ^ 2 + m2 / s2 ^ 2) / (1 / s1 ^ 2 + 1 / s2 ^ 2)

/-- **Derived Z-pole charged-lepton left-right asymmetry `A_ℓ(s_W²) ∈ [0.149, 0.150]` and
    on-shell vs MS-bar radiative scheme shift.**
    Proves the exact coupling identity `A_ℓ(s₂) ((g_V^ℓ)² + (-1/2)²) = -2 g_V^ℓ (-1/2)` and
    vanishing `A_ℓ(1/4) = 0`, encloses the MS-bar asymmetry `A_ℓ(0.23121)` in `[0.149, 0.150]`
    and the on-shell asymmetry `A_ℓ(sin_sq_thetaW_onshell)` in `[0.210, 0.211]` with scheme shift
    in `[0.060, 0.062]`, and conjoins `WBosonMassTest`, `ZBosonMassTest`, and
    `WeakMixingAngleTest` consistency. -/
theorem wboson_w27_lepton_left_right_asymmetry_and_scheme_shift_matches_derived :
    (∀ s2 : ℝ,
      2 * wboson_w23_chargedLeptonVectorCoupling s2 * (-1 / 2) = (1 - 4 * s2) / 2 ∧
      wboson_w23_chargedLeptonVectorCoupling s2 ^ 2 + (-1 / 2 : ℝ) ^ 2 =
        (1 - 4 * s2 + 8 * s2 ^ 2) / 2) ∧
    wboson_w27_leptonLeftRightAsymmetry (1 / 4) = 0 ∧
    wboson_w27_leptonLeftRightAsymmetry weak_mixing_angle_pdg.value ∈
      Set.Icc (149 / 1000 : ℝ) (150 / 1000) ∧
    wboson_w27_leptonLeftRightAsymmetry sin_sq_thetaW_onshell ∈
      Set.Icc (210 / 1000 : ℝ) (211 / 1000) ∧
    wboson_w27_leptonLeftRightAsymmetry sin_sq_thetaW_onshell -
      wboson_w27_leptonLeftRightAsymmetry weak_mixing_angle_pdg.value ∈
      Set.Icc (60 / 1000 : ℝ) (62 / 1000) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨fun s2 => by unfold wboson_w23_chargedLeptonVectorCoupling; constructor <;> ring,
    by unfold wboson_w27_leptonLeftRightAsymmetry; norm_num,
    ?_, ?_, ?_,
    wBosonMassTest_consistent, zBosonMassTest_consistent, weakMixingAngleTest_consistent⟩
  · unfold wboson_w27_leptonLeftRightAsymmetry
    simp only [weak_mixing_angle_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_w27_leptonLeftRightAsymmetry sin_sq_thetaW_onshell
    simp only [w_boson_mass_cms, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_w27_leptonLeftRightAsymmetry sin_sq_thetaW_onshell
    simp only [weak_mixing_angle_pdg, w_boson_mass_cms, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived inverse-variance weighted CMS-2024 + CDF-II W-boson combination
    (`80.3987 ∈ [80.398, 80.399]` GeV) and two-experiment `χ² ∈ [28.8, 28.9]` tension.**
    Proves the exact identities reducing `wboson_w27_inverseVarianceWeightedMass` to
    `(m₁ σ₂² + m₂ σ₁²) / (σ₁² + σ₂²)` and its shift above the unweighted midpoint `(m₁ + m₂)/2`
    to `(m₂ - m₁)(σ₁² - σ₂²) / (2 (σ₁² + σ₂²))`, encloses the inverse-variance combination of
    CMS 2024 and CDF II 2022 in `[80.398, 80.399]` GeV and their two-experiment `χ²` statistic
    `Δm_W² / (σ_CMS² + σ_CDF²) = 537289 / 18637` in `[28.8, 28.9]`, and conjoins
    `WBosonMassTest` and `ZBosonMassTest` consistency. -/
theorem wboson_w27_inverse_variance_cms_cdf_combination_and_chi_square_matches_derived :
    (∀ m1 s1 m2 s2 : ℝ, s1 ≠ 0 → s2 ≠ 0 → s1 ^ 2 + s2 ^ 2 ≠ 0 →
      wboson_w27_inverseVarianceWeightedMass m1 s1 m2 s2 =
        (m1 * s2 ^ 2 + m2 * s1 ^ 2) / (s1 ^ 2 + s2 ^ 2)) ∧
    (∀ m1 s1 m2 s2 : ℝ, s1 ≠ 0 → s2 ≠ 0 → s1 ^ 2 + s2 ^ 2 ≠ 0 →
      wboson_w27_inverseVarianceWeightedMass m1 s1 m2 s2 - (m1 + m2) / 2 =
        (m2 - m1) * (s1 ^ 2 - s2 ^ 2) / (2 * (s1 ^ 2 + s2 ^ 2))) ∧
    wboson_w27_inverseVarianceWeightedMass
      w_boson_mass_cms.value w_boson_mass_cms.uncertainty
      w_boson_mass_cdf.value w_boson_mass_cdf.uncertainty ∈
      Set.Icc (80398 / 1000 : ℝ) (80399 / 1000) ∧
    ((w_boson_mass_cdf.value : ℝ) - w_boson_mass_cms.value) ^ 2 /
      ((w_boson_mass_cms.uncertainty : ℝ) ^ 2 + w_boson_mass_cdf.uncertainty ^ 2) =
      537289 / 18637 ∧
    ((w_boson_mass_cdf.value : ℝ) - w_boson_mass_cms.value) ^ 2 /
      ((w_boson_mass_cms.uncertainty : ℝ) ^ 2 + w_boson_mass_cdf.uncertainty ^ 2) ∈
      Set.Icc (288 / 10 : ℝ) (289 / 10) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, wBosonMassTest_consistent, zBosonMassTest_consistent⟩
  · intro m1 s1 m2 s2 hs1 hs2 hsum
    unfold wboson_w27_inverseVarianceWeightedMass
    field_simp
    ring
  · intro m1 s1 m2 s2 hs1 hs2 hsum
    unfold wboson_w27_inverseVarianceWeightedMass
    field_simp
    ring
  · unfold wboson_w27_inverseVarianceWeightedMass
    simp only [w_boson_mass_cms, w_boson_mass_cdf, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · simp only [w_boson_mass_cdf, w_boson_mass_cms]; push_cast; norm_num
  · simp only [w_boson_mass_cdf, w_boson_mass_cms, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived Z-pole forward-backward lepton asymmetry `A_FB^{0,ℓ} = (3/4) A_ℓ²` and
    chiral depolarization complement `1 - A_ℓ²`.**
    Proves the exact chiral depolarization identity
    `1 - wboson_w27_leptonLeftRightAsymmetry s₂ ^ 2 = (4 s₂ (1 - 2 s₂) / (1 - 4 s₂ + 8 s₂²)) ^ 2`,
    evaluates `wboson_w27_leptonLeftRightAsymmetry 0 = 1`, encloses the MS-bar Z-pole
    forward-backward lepton asymmetry `(3/4) A_ℓ(0.23121)²` in `[0.0167, 0.0168]` and the
    on-shell value `(3/4) A_ℓ(sin_sq_thetaW_onshell)²` in `[0.0332, 0.0333]`, and conjoins
    `WBosonMassTest`, `ZBosonMassTest`, and `WeakMixingAngleTest` consistency. -/
theorem wboson_w31_z_pole_lepton_afb_matches_derived :
    (∀ s2 : ℝ, 1 - 4 * s2 + 8 * s2 ^ 2 ≠ 0 →
      1 - wboson_w27_leptonLeftRightAsymmetry s2 ^ 2 =
        (4 * s2 * (1 - 2 * s2) / (1 - 4 * s2 + 8 * s2 ^ 2)) ^ 2) ∧
    wboson_w27_leptonLeftRightAsymmetry 0 = 1 ∧
    (3 / 4 : ℝ) * wboson_w27_leptonLeftRightAsymmetry weak_mixing_angle_pdg.value ^ 2 ∈
      Set.Icc (167 / 10000 : ℝ) (168 / 10000) ∧
    (3 / 4 : ℝ) * wboson_w27_leptonLeftRightAsymmetry sin_sq_thetaW_onshell ^ 2 ∈
      Set.Icc (332 / 10000 : ℝ) (333 / 10000) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨?_,
    by unfold wboson_w27_leptonLeftRightAsymmetry; norm_num,
    ?_, ?_,
    wBosonMassTest_consistent, zBosonMassTest_consistent, weakMixingAngleTest_consistent⟩
  · intro s2 hden
    unfold wboson_w27_leptonLeftRightAsymmetry
    rw [div_pow, div_pow, one_sub_div (pow_ne_zero 2 hden)]
    congr 1
    ring
  · unfold wboson_w27_leptonLeftRightAsymmetry
    simp only [weak_mixing_angle_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_w27_leptonLeftRightAsymmetry sin_sq_thetaW_onshell
    simp only [w_boson_mass_cms, z_boson_mass_pdg, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived `SU(2)_L` vs `U(1)_Y` gauge-coupling asymmetry `(g₂² - g'²) / g_Z² = cos(2θ_W)`
    and CMS-vs-CDF `g₂²` shift.**
    Proves the exact electroweak coupling sum `g₂² + g'² = g_Z²` and normalized difference
    `(g₂² - g'²) / g_Z² = cos(2θ_W)`, encloses `g₂² - g'²` at the CMS 2024 / PDG 2024 masses in
    `[0.303, 0.304]` and the CDF-minus-CMS `SU(2)_L` coupling shift `g₂²(CDF) - g₂²(CMS)` in
    `[7.7 × 10⁻⁴, 7.8 × 10⁻⁴]`, and conjoins `WBosonMassTest` and `ZBosonMassTest` consistency. -/
theorem wboson_w31_ew_coupling_split_matches_derived :
    (∀ m_W m_Z v : ℝ,
      wboson_w5_su2GaugeCouplingSq m_W v + wboson_s988_u1HyperchargeCouplingSq m_W m_Z v =
        wboson_w23_neutralCurrentCouplingSq m_Z v) ∧
    (∀ m_W m_Z v : ℝ, m_Z ≠ 0 → v ≠ 0 →
      (wboson_w5_su2GaugeCouplingSq m_W v - wboson_s988_u1HyperchargeCouplingSq m_W m_Z v) /
        wboson_w23_neutralCurrentCouplingSq m_Z v =
        wboson_w19_cosTwoThetaW m_W m_Z) ∧
    wboson_w5_su2GaugeCouplingSq w_boson_mass_cms.value higgs_vev.value -
      wboson_s988_u1HyperchargeCouplingSq
        w_boson_mass_cms.value z_boson_mass_pdg.value higgs_vev.value ∈
      Set.Icc (303 / 1000 : ℝ) (304 / 1000) ∧
    wboson_w5_su2GaugeCouplingSq w_boson_mass_cdf.value higgs_vev.value -
      wboson_w5_su2GaugeCouplingSq w_boson_mass_cms.value higgs_vev.value ∈
      Set.Icc (77 / 100000 : ℝ) (78 / 100000) ∧
    TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
    TestablePrediction.isConsistent (alpha := ZBosonMassTest) := by
  refine ⟨fun m_W m_Z v => by
            unfold wboson_w5_su2GaugeCouplingSq wboson_s988_u1HyperchargeCouplingSq
              wboson_w23_neutralCurrentCouplingSq
            ring,
          ?_, ?_, ?_, wBosonMassTest_consistent, zBosonMassTest_consistent⟩
  · intro m_W m_Z v hmZ hv
    unfold wboson_w5_su2GaugeCouplingSq wboson_s988_u1HyperchargeCouplingSq
      wboson_w23_neutralCurrentCouplingSq wboson_w19_cosTwoThetaW
    field_simp
    ring
  · unfold wboson_w5_su2GaugeCouplingSq wboson_s988_u1HyperchargeCouplingSq
    simp only [w_boson_mass_cms, z_boson_mass_pdg, higgs_vev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold wboson_w5_su2GaugeCouplingSq
    simp only [w_boson_mass_cdf, w_boson_mass_cms, higgs_vev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

#check wboson_s992_electricChargeSq
#check wboson_s992_electric_charge_harmonic_relation_matches_derived
#check wboson_s992_linear_mass_gap_and_pdg2024_pull_matches_derived
#check wboson_w19_cosTwoThetaW
#check wboson_w19_veltman_delta_rho_from_scheme_gap_and_cdf_rho_shift_matches_derived
#check wboson_w19_neutral_charged_coupling_ratio_and_double_angle_cosine_matches_derived
#check wboson_w23_chargedLeptonVectorCoupling
#check wboson_w23_neutralCurrentCouplingSq
#check wboson_w23_lepton_vector_coupling_and_scheme_sensitivity_matches_derived
#check wboson_w23_inverse_charge_additivity_and_gz_coupling_matches_derived
#check wboson_w27_leptonLeftRightAsymmetry
#check wboson_w27_inverseVarianceWeightedMass
#check wboson_w27_lepton_left_right_asymmetry_and_scheme_shift_matches_derived
#check wboson_w27_inverse_variance_cms_cdf_combination_and_chi_square_matches_derived
#check wboson_w31_z_pole_lepton_afb_matches_derived
#check wboson_w31_ew_coupling_split_matches_derived
assert_pure_kernel wboson_s992_electric_charge_harmonic_relation_matches_derived
assert_pure_kernel wboson_s992_linear_mass_gap_and_pdg2024_pull_matches_derived
assert_pure_kernel wboson_w19_veltman_delta_rho_from_scheme_gap_and_cdf_rho_shift_matches_derived
assert_pure_kernel wboson_w19_neutral_charged_coupling_ratio_and_double_angle_cosine_matches_derived
assert_pure_kernel wboson_w23_lepton_vector_coupling_and_scheme_sensitivity_matches_derived
assert_pure_kernel wboson_w23_inverse_charge_additivity_and_gz_coupling_matches_derived
assert_pure_kernel wboson_w27_lepton_left_right_asymmetry_and_scheme_shift_matches_derived
assert_pure_kernel wboson_w27_inverse_variance_cms_cdf_combination_and_chi_square_matches_derived
assert_pure_kernel wboson_w31_z_pole_lepton_afb_matches_derived
assert_pure_kernel wboson_w31_ew_coupling_split_matches_derived

end PhysProof

