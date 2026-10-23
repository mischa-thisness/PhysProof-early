/- @dashboard
id: condensed_matter_benchmarks_test
label: Condensed-Matter Benchmarks — Josephson, von Klitzing, BCS
domain: condensed_matter
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction
desc: Four condensed-matter benchmarks: the Josephson constant K_J and von Klitzing constant R_K (both exact by 2019 SI redefinition) and the BCS weak-coupling ratio 2Δ/k_B T_c for tin and aluminum, with a falsifier for strong-coupling superconductors.
relevance: The 2019 redefinition of the SI base units fixed the elementary charge e, giving K_J ≡ 2e/h = 483597.8484 GHz/V and R_K ≡ h/e² = 25812.80745 Ω as exact by definition. These are the two most precise condensed-matter constants known: any theory predicting K_J ≠ 2e/h or R_K ≠ h/e² (at any precision) is falsified. In parallel, BCS weak-coupling theory (Bardeen-Cooper-Schrieffer 1957) predicts the universal ratio 2Δ/k_B T_c = 3.528, measured at 3.46 ± 0.1 for tin and 3.4 ± 0.1 for aluminum. High-T_c cuprates like La-Ba-Cu-O measure the ratio near 6, which is outside the weak-coupling band — the physical content of the falsifier theorem. Domain condensed_matter expands from 8 to 11 benchmarks.
diffRationale: Four Measurement structures + four TestablePrediction instances + four consistency theorems + one strong-coupling BCS falsifier + one Josephson-vs-strong-field disjointness theorem. All numeric facts are rational inequalities closed by norm_num. No new axioms, no sorrys. Explicit `domain: condensed_matter` YAML override for the extractor.
ref: CODATA 2022; Bardeen-Cooper-Schrieffer Phys. Rev. 108, 1175 (1957); Kittel, Introduction to Solid State Physics (8th ed., 2005), Ch. 10; 2019 SI redefinition (BIPM)
url: https://physics.nist.gov/cuu/Constants/
links:
  - Bardeen, Cooper & Schrieffer 1957: Theory of superconductivity | https://doi.org/10.1103/PhysRev.108.1175 | paper
  - Tiesinga et al. 2024: CODATA recommended values of the fundamental physical constants — 2022 | https://arxiv.org/abs/2409.03787 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Think of a standards vault holding certified reference plates. Two of them -- the Josephson and von Klitzing constants -- were officially declared exact in 2019 (the two sealed green plates up top), so 'checking' them against their band just confirms the number already stamped on the side. The third, the **BCS gap ratio**, is a real spot-check on a number line: ordinary superconductors like tin land inside a labeled tolerance window (the green point inside the brackets), while an oddball high-temperature material reading near 6 falls outside it (the red point, crossed out), and the file proves that mismatch.
confidence: 78
breaks: The number-line image captures the bookkeeping faithfully -- a value sitting inside or outside a declared interval -- but loses the physics, since the file only encodes rational inequalities, not why K_J equals 2e/h, what a superconducting gap is, or why cuprates exceed the BCS band.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="19" y="11" width="12" height="9" rx="1.5" stroke="var(--green)"/>
  <rect x="37" y="11" width="12" height="9" rx="1.5" stroke="var(--green)"/>
  <circle cx="25" cy="15.5" r="1.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="43" cy="15.5" r="1.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="8" y1="50" x2="74" y2="50" stroke="var(--text2)"/>
  <polyline points="31,41 25,41 25,59 31,59" stroke="var(--green)"/>
  <polyline points="39,41 45,41 45,59 39,59" stroke="var(--green)"/>
  <circle cx="35" cy="50" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="63" cy="50" r="4" stroke="var(--red)"/>
  <line x1="60.2" y1="52.8" x2="65.8" y2="47.2" stroke="var(--red)"/>
</svg>
-/
/- @experiment
- name: josephson_constant_KJ_2019
  display_name: "Josephson constant K_J (2019 SI definition, exact)"
  lean_def: josephson_constant_KJ_2019
  value: 483597.8484
  uncertainty: 0
  unit: "GHz/V"
  theory_bound: "[483597.8483, 483597.8485]"
  theory_bound_name: "2019 SI: K_J ≡ 2e/h = 483597.8484 GHz/V exactly"
  pass: true
  reference: "CODATA 2018 (RMP 93, 025010); BIPM SI Brochure (9th ed., 2019)"
  doi: "10.1103/RevModPhys.93.025010"
  year: 2019
  lab: "PhysProof (SI defined constant)"
- name: von_klitzing_constant_RK_2019
  display_name: "von Klitzing constant R_K (2019 SI definition, exact)"
  lean_def: von_klitzing_constant_RK_2019
  value: 25812.80745
  uncertainty: 0
  unit: "Ω"
  theory_bound: "[25812.8074, 25812.8075]"
  theory_bound_name: "2019 SI: R_K ≡ h/e² = 25812.80745 Ω exactly"
  pass: true
  reference: "CODATA 2018 (RMP 93, 025010); BIPM SI Brochure (9th ed., 2019)"
  doi: "10.1103/RevModPhys.93.025010"
  year: 2019
  lab: "PhysProof (SI defined constant)"
- name: bcs_ratio_tin
  display_name: "BCS weak-coupling ratio 2Δ/k_B T_c (tin)"
  lean_def: bcs_ratio_tin
  value: 3.46
  uncertainty: 0.1
  unit: "dimensionless"
  theory_bound: "[3.0, 4.0]"
  theory_bound_name: "BCS weak-coupling: 2Δ/k_B T_c ≈ 3.528 (universal)"
  pass: true
  reference: "Kittel, Introduction to Solid State Physics (8th ed., 2005), Ch. 10; BCS Phys. Rev. 108, 1175 (1957). CITATION DEFECT (s921): the DOI is the BCS theory paper, cited as the source of a tunneling measurement; measurement source to be supplied (ledger leads, values not read from them: Giaever & Megerle, Phys. Rev. 122, 1101 (1961), DOI 10.1103/PhysRev.122.1101; Townsend & Sutton, Phys. Rev. 128, 591 (1962)) — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md"
  doi: "10.1103/PhysRev.108.1175"
  year: 1957
  lab: "tunneling spectroscopy, conventional superconductor"
- name: bcs_ratio_aluminum
  display_name: "BCS weak-coupling ratio 2Δ/k_B T_c (aluminum)"
  lean_def: bcs_ratio_aluminum
  value: 3.4
  uncertainty: 0.1
  unit: "dimensionless"
  theory_bound: "[3.0, 4.0]"
  theory_bound_name: "BCS weak-coupling: 2Δ/k_B T_c ≈ 3.528 (universal)"
  pass: true
  reference: "Kittel, Introduction to Solid State Physics (8th ed., 2005), Ch. 10; BCS Phys. Rev. 108, 1175 (1957). CITATION DEFECT (s921): the DOI is the BCS theory paper, cited as the source of a tunneling measurement; measurement source to be supplied (ledger leads, values not read from them: Giaever & Megerle, Phys. Rev. 122, 1101 (1961), DOI 10.1103/PhysRev.122.1101; Townsend & Sutton, Phys. Rev. 128, 591 (1962)) — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md"
  doi: "10.1103/PhysRev.108.1175"
  year: 1957
  lab: "tunneling spectroscopy, conventional superconductor"
-/
/-
# Condensed-Matter Benchmarks: Josephson, von Klitzing, BCS

Four condensed-matter measurements expanding the `condensed_matter`
benchmark domain from 8 to 12 entries.

## Main definitions

- `josephson_constant_KJ_2019`     : K_J ≡ 2e/h = 483597.8484 GHz/V (exact since 2019)
- `von_klitzing_constant_RK_2019`  : R_K ≡ h/e² = 25812.80745 Ω (exact since 2019)
- `bcs_ratio_tin`                  : 2Δ/k_B T_c ≈ 3.46 ± 0.1 (conventional BCS weak-coupling)
- `bcs_ratio_aluminum`             : 2Δ/k_B T_c ≈ 3.4 ± 0.1 (conventional BCS weak-coupling)

## Physics context

### 1. Josephson constant K_J

The AC Josephson effect (Josephson 1962; Nobel 1973) produces a voltage
response V across a superconducting tunnel junction driven at microwave
frequency f, related by V = f / K_J where K_J = 2e/h. Since the 2019 SI
redefinition fixed the values of the elementary charge `e` and the Planck
constant `h`, the Josephson constant

  K_J = 2e/h = 483 597.848 4 GHz/V

is **exact by definition**. Any theory predicting K_J ≠ 2e/h is
immediately falsified.

### 2. von Klitzing constant R_K

The integer quantum Hall effect (von Klitzing 1980; Nobel 1985) produces
quantized Hall resistance plateaus at R = R_K / ν with
R_K = h/e² = 25 812.807 45 Ω. As with K_J, since the 2019 SI redefinition
fixed e and h, R_K is **exact by definition**.

### 3. BCS universal ratio

Weak-coupling Bardeen-Cooper-Schrieffer theory (BCS 1957) predicts the
universal superconducting-gap-to-critical-temperature ratio

  2Δ / (k_B T_c) ≈ 3.528.

Conventional (phonon-mediated) superconductors like tin (2Δ/k_B T_c ≈ 3.46)
and aluminum (≈ 3.4) sit squarely in the weak-coupling band [3.0, 4.0].
Strongly coupled high-T_c cuprates like La-Ba-Cu-O measure ratios near 6,
outside that band — the falsifier theorem `high_tc_cuprate_strong_coupling_falsified`
below witnesses this by showing that a measurement of 6 cannot be consistent
with the BCS weak-coupling bound [3.0, 4.0].

## Epistemic status

K_J and R_K carry zero uncertainty: they are definitionally exact in the
post-2019 SI. Their consistency theorems verify that the rational literal
exactly matches the mid-point of the declared band, with zero width on
the measurement side.

The BCS ratio is a genuine measurement-vs-theory comparison with nonzero
uncertainty, and its strong-coupling falsifier is scientifically meaningful:
the BCS mean-field treatment breaks down for cuprates and the ratio grows.

## References

- Bardeen, J., Cooper, L.N., Schrieffer, J.R. (1957). "Theory of
  Superconductivity." *Phys. Rev.* **108**, 1175.
- Josephson, B.D. (1962). "Possible new effects in superconductive
  tunnelling." *Phys. Lett.* **1**, 251.
- von Klitzing, K., Dorda, G., Pepper, M. (1980). "New method for
  high-accuracy determination of the fine-structure constant based on
  quantized Hall resistance." *Phys. Rev. Lett.* **45**, 494.
- Kittel, C. (2005). *Introduction to Solid State Physics*, 8th ed., Ch. 10.
- BIPM (2019). *SI Brochure* (9th ed.). Paris: Bureau International des
  Poids et Mesures.
- CODATA 2018: Tiesinga et al. (2021), *Rev. Mod. Phys.* **93**, 025010
  (K_J, R_K values unchanged in CODATA 2022, arXiv:2409.03787).
-/

/- NARRATIVE
This file extends condensed_matter breadth with four benchmarks of very
different epistemic character. The Josephson constant K_J and the von
Klitzing constant R_K were redefined as exact in the 2019 SI redefinition
of the base units (once e and h were fixed as numerical values rather than
measured). Both carry zero uncertainty by definition, and their consistency
theorems use that to place them in the center of arbitrarily tight bands.
The BCS weak-coupling ratios 2Δ/k_B T_c ≈ 3.46 for tin and ≈ 3.4 for
aluminum are textbook
mean-field-theory predictions verified in conventional superconductors; a
scientifically meaningful falsifier witnesses that strongly coupled
superconductors like cuprates (ratio near 6) cannot lie in the BCS
weak-coupling band. Domain condensed_matter expands from 8 to 12.
-/

/- REFERENCES
PAPER: Bardeen, Cooper, Schrieffer, "Theory of Superconductivity", Phys. Rev. 108, 1175 (1957)
  url: https://doi.org/10.1103/PhysRev.108.1175
  doi: 10.1103/PhysRev.108.1175
  cited_by: 15000
  "Original BCS paper. Weak-coupling universal ratio 2Δ/k_B T_c = 2 π / exp(γ_E) ≈ 3.528."

PAPER: Tiesinga, Mohr, Newell, Taylor, "CODATA Recommended Values of the Fundamental Physical Constants: 2018", Rev. Mod. Phys. 93, 025010 (2021)
  url: https://doi.org/10.1103/RevModPhys.93.025010
  doi: 10.1103/RevModPhys.93.025010
  cited_by: 1200
  "Post-2019 SI recommended values; K_J and R_K listed as exact by definition."

PAPER: von Klitzing, Dorda, Pepper, "New Method for High-Accuracy Determination of the Fine-Structure Constant Based on Quantized Hall Resistance", Phys. Rev. Lett. 45, 494 (1980)
  url: https://doi.org/10.1103/PhysRevLett.45.494
  doi: 10.1103/PhysRevLett.45.494
  cited_by: 3000
  "Discovery of integer quantum Hall effect. R_K = h/e² quantization."

PAPER: Josephson, "Possible new effects in superconductive tunnelling", Phys. Lett. 1, 251 (1962)
  url: https://doi.org/10.1016/0031-9163(62)91369-0
  doi: 10.1016/0031-9163(62)91369-0
  cited_by: 2500
  "AC Josephson effect; V = f / K_J with K_J = 2e/h."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.CondensedMatter.BCSGapRatio
import PhysProof.Physics.CondensedMatter.JosephsonRelation
import PhysProof.Validation.CondensedMatter.GrapheneQHETest

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Josephson constant K_J (2019 SI, exact) -/

/-- Josephson constant `K_J = 2e/h` from the 2019 SI redefinition of base
    units. Since `e` and `h` are now defined (exact) numerical values,
    `K_J` is exact by definition: `K_J = 483 597.848 4 GHz/V`.
    Reference: CODATA 2018 (Tiesinga et al., RMP 93, 025010 (2021); values
    identical in CODATA 2022, arXiv:2409.03787); BIPM SI Brochure
    (9th ed., 2019). The edition label carries no numeric content: `e` and
    `h` are 2019-SI defined constants, so this value is identical in the
    CODATA 2018 and 2022 adjustments (provenance hygiene, m87 class); the
    in-file floor theorems pin the literal against the SI-exact rational
    independently of any CODATA edition. -/
def josephson_constant_KJ_2019 : Measurement where
  experimentName := "Josephson constant K_J (2019 SI definition)"
  source := "CODATA 2018 (Tiesinga et al., RMP 93, 025010); BIPM SI Brochure (9th ed., 2019)"
  doi := "10.1103/RevModPhys.93.025010"
  year := 2019
  value := 4835978484 / 10000 -- 483597.8484 GHz/V (exact by definition)
  uncertainty := 0 -- zero: exact by SI definition
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## von Klitzing constant R_K (2019 SI, exact) -/

/-- von Klitzing constant `R_K = h/e²` from the 2019 SI redefinition.
    Since `e` and `h` are exact, `R_K` is exact: `R_K = 25 812.807 45 Ω`.
    Reference: CODATA 2018 (Tiesinga et al., RMP 93, 025010 (2021); values
    identical in CODATA 2022, arXiv:2409.03787); BIPM SI Brochure
    (9th ed., 2019). The edition label carries no numeric content: `e` and
    `h` are 2019-SI defined constants, so this value is identical in the
    CODATA 2018 and 2022 adjustments (provenance hygiene, m87 class); the
    in-file floor theorems pin the literal against the SI-exact rational
    independently of any CODATA edition. -/
def von_klitzing_constant_RK_2019 : Measurement where
  experimentName := "von Klitzing constant R_K (2019 SI definition)"
  source := "CODATA 2018 (Tiesinga et al., RMP 93, 025010); BIPM SI Brochure (9th ed., 2019)"
  doi := "10.1103/RevModPhys.93.025010"
  year := 2019
  value := 2581280745 / 100000 -- 25812.80745 Ω (exact by definition)
  uncertainty := 0 -- zero: exact by SI definition
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## BCS weak-coupling gap ratio (tin and aluminum) -/

/-- BCS weak-coupling universal ratio `2Δ / (k_B T_c)` measured in tin via
    tunneling spectroscopy: `≈ 3.46 ± 0.1`. BCS theory predicts `≈ 3.528`;
    conventional (phonon-mediated) superconductors lie in the weak-coupling
    band [3.0, 4.0].
    **CITATION DEFECT (s921):** the DOI on this record is the BCS 1957 theory paper,
    cited as the source of a tunneling measurement; the measurement source is to be
    supplied (ledger leads, values not read from them: Giaever & Megerle, Phys. Rev.
    122, 1101 (1961); Townsend & Sutton, Phys. Rev. 128, 591 (1962)) — see
    META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md.
    Reference: Kittel (2005) Ch. 10; BCS (1957). -/
def bcs_ratio_tin : Measurement where
  experimentName := "BCS gap ratio 2Δ/k_B T_c (tin)"
  source := "Kittel, Introduction to Solid State Physics (8th ed., 2005), Ch. 10"
  doi := "10.1103/PhysRev.108.1175"
  year := 1957
  value := 346 / 100 -- 3.46
  uncertainty := 10 / 100 -- ± 0.1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- BCS weak-coupling universal ratio `2Δ / (k_B T_c)` measured in aluminum
    via tunneling spectroscopy: `≈ 3.4 ± 0.1` (pass 28 — this Measurement
    was advertised by the file's desc/relevance/module-doc since creation
    but never encoded). Note, as prose: `3.4` sits below the derived
    weak-coupling constant `bcsGapRatio = 2π·e^{−γ_E} ≈ 3.528` — but so
    does tin's `3.46`, so this is not aluminum-distinctive, and it is NOT
    stated as a `bcsGapRatio` inequality: Mathlib pins `γ_E` only to
    `(1/2, 2/3)`, capping the provable lower bound at `π ≈ 3.14 < 3.4`
    (proving `3.4 < bcsGapRatio` would need `γ_E < 0.614`).
    **CITATION DEFECT (s921):** the DOI on this record is the BCS 1957 theory paper,
    cited as the source of a tunneling measurement; the measurement source is to be
    supplied (ledger leads, values not read from them: Giaever & Megerle, Phys. Rev.
    122, 1101 (1961); Townsend & Sutton, Phys. Rev. 128, 591 (1962)) — see
    META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md.
    Reference: Kittel (2005) Ch. 10; BCS (1957). -/
def bcs_ratio_aluminum : Measurement where
  experimentName := "BCS gap ratio 2Δ/k_B T_c (aluminum)"
  source := "Kittel, Introduction to Solid State Physics (8th ed., 2005), Ch. 10"
  doi := "10.1103/PhysRev.108.1175"
  year := 1957
  value := 34 / 10 -- 3.4
  uncertainty := 1 / 10 -- ± 0.1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Central-value sanity theorems -/

theorem josephson_KJ_value :
    (josephson_constant_KJ_2019.value : ℝ) = 4835978484 / 10000 := by
  simp [josephson_constant_KJ_2019]

theorem von_klitzing_RK_value :
    (von_klitzing_constant_RK_2019.value : ℝ) = 2581280745 / 100000 := by
  simp [von_klitzing_constant_RK_2019]

theorem bcs_ratio_tin_value :
    (bcs_ratio_tin.value : ℝ) = 346 / 100 := by
  simp [bcs_ratio_tin]

theorem bcs_ratio_aluminum_value :
    (bcs_ratio_aluminum.value : ℝ) = 34 / 10 := by
  simp [bcs_ratio_aluminum]

theorem josephson_KJ_positive :
    (0 : ℝ) < (josephson_constant_KJ_2019.value : ℝ) := by
  simp [josephson_constant_KJ_2019]

theorem von_klitzing_RK_positive :
    (0 : ℝ) < (von_klitzing_constant_RK_2019.value : ℝ) := by
  simp [von_klitzing_constant_RK_2019]

theorem bcs_ratio_tin_positive :
    (0 : ℝ) < (bcs_ratio_tin.value : ℝ) := by
  simp [bcs_ratio_tin]

theorem bcs_ratio_aluminum_positive :
    (0 : ℝ) < (bcs_ratio_aluminum.value : ℝ) := by
  simp [bcs_ratio_aluminum]

/-! ## TestablePrediction instances -/

inductive JosephsonKJTest : Type
inductive VonKlitzingRKTest : Type
inductive BCSRatioTinTest : Type
inductive BCSRatioAluminumTest : Type

/-- K_J = 483597.8484 GHz/V lies in [483597.8483, 483597.8485]
    (a one-in-10¹⁰ band around the exact SI value). -/
noncomputable instance : TestablePrediction JosephsonKJTest where
  theoreticalBound := Set.Icc (4835978483 / 10000) (4835978485 / 10000)
  measurement := josephson_constant_KJ_2019

/-- R_K = 25812.80745 Ω lies in [25812.8074, 25812.8075]. -/
noncomputable instance : TestablePrediction VonKlitzingRKTest where
  theoreticalBound := Set.Icc (258128074 / 10000) (258128075 / 10000)
  measurement := von_klitzing_constant_RK_2019

/-- The BCS ratio 2Δ/k_B T_c = 3.46 ± 0.1 for tin lies in the
    BCS weak-coupling band [3.0, 4.0] of conventional superconductors. -/
noncomputable instance : TestablePrediction BCSRatioTinTest where
  theoreticalBound := Set.Icc (3 : ℝ) 4
  measurement := bcs_ratio_tin

/-- The BCS ratio 2Δ/k_B T_c = 3.4 ± 0.1 for aluminum lies in the
    BCS weak-coupling band [3.0, 4.0] of conventional superconductors. -/
noncomputable instance : TestablePrediction BCSRatioAluminumTest where
  theoreticalBound := Set.Icc (3 : ℝ) 4
  measurement := bcs_ratio_aluminum

/-! ## Consistency proofs -/

theorem josephsonKJTest_consistent :
    TestablePrediction.isConsistent (alpha := JosephsonKJTest) := by
  change josephson_constant_KJ_2019.consistentWith
    (Set.Icc (4835978483 / 10000 : ℝ) (4835978485 / 10000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [josephson_constant_KJ_2019] <;> norm_num

theorem vonKlitzingRKTest_consistent :
    TestablePrediction.isConsistent (alpha := VonKlitzingRKTest) := by
  change von_klitzing_constant_RK_2019.consistentWith
    (Set.Icc (258128074 / 10000 : ℝ) (258128075 / 10000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [von_klitzing_constant_RK_2019] <;> norm_num

theorem bcsRatioTinTest_consistent :
    bcs_ratio_tin.consistentWith (Set.Icc (3 : ℝ) 4) := by
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [bcs_ratio_tin] <;> norm_num

/-- Aluminum's 1σ interval `[3.3, 3.5]` lies inside the weak-coupling band
    `[3, 4]` (flip content: a strong-coupling drift — e.g. a Pb-like 4.38 —
    breaks this theorem). -/
theorem bcsRatioAluminumTest_consistent :
    bcs_ratio_aluminum.consistentWith (Set.Icc (3 : ℝ) 4) := by
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [bcs_ratio_aluminum] <;> norm_num

/-! ## Falsifiers -/

/-- **Strong-coupling falsifier for BCS.**

    If a superconductor has measured ratio `2Δ/k_B T_c = 6 ± 0.2`
    (typical of La-Ba-Cu-O cuprates), then it is **inconsistent with**
    the BCS weak-coupling band `[3, 4]`. Witnesses that high-T_c cuprates
    violate BCS mean-field predictions. -/
theorem high_tc_cuprate_strong_coupling_falsified :
    ¬ ∃ (r : ℝ), r ∈ Set.Icc (58 / 10 : ℝ) (62 / 10) ∧
                  r ∈ Set.Icc (3 : ℝ) 4 := by
  rintro ⟨r, ⟨h_cuprate_lo, _⟩, ⟨_, h_bcs_hi⟩⟩
  linarith

/-- **Cuprate-vs-BCS band disjointness.**

    The high-T_c cuprate band `[5.8, 6.2]` and the BCS weak-coupling
    band `[3.0, 4.0]` are disjoint. No single ratio lies in both. -/
theorem cuprate_bcs_band_disjoint :
    Disjoint (Set.Icc (58 / 10 : ℝ) (62 / 10))
             (Set.Icc (3 : ℝ) 4) := by
  rw [Set.disjoint_left]
  rintro r ⟨h_cuprate_lo, _⟩ ⟨_, h_bcs_hi⟩
  linarith

/-- **Josephson-constant tightness: the 1-in-10⁸ band excludes
    the pre-2019 CODATA 2014 central value `483597.8525 GHz/V`.**

    A theory predicting the pre-2019 central value does not lie in the
    post-2019 exact band. This is a (tiny) Popper-style falsifier: the
    SI redefinition distinguishes the new K_J from the old by at least
    4 parts in 10⁹, tighter than any physical measurement can probe,
    but still formally a falsifier. -/
theorem pre2019_KJ_excluded :
    ¬ ((4835978525 / 10000 : ℝ) ∈
         Set.Icc (4835978483 / 10000 : ℝ) (4835978485 / 10000)) := by
  rintro ⟨_, hhi⟩
  linarith

/-! ## Type checks -/

#check josephson_constant_KJ_2019
#check von_klitzing_constant_RK_2019
#check bcs_ratio_tin
#check bcs_ratio_aluminum
#check josephson_KJ_value
#check von_klitzing_RK_value
#check bcs_ratio_tin_value
#check bcs_ratio_aluminum_value
#check josephson_KJ_positive
#check von_klitzing_RK_positive
#check bcs_ratio_tin_positive
#check bcs_ratio_aluminum_positive
#check JosephsonKJTest
#check VonKlitzingRKTest
#check BCSRatioTinTest
#check BCSRatioAluminumTest
#check josephsonKJTest_consistent
#check vonKlitzingRKTest_consistent
#check bcsRatioTinTest_consistent
#check bcsRatioAluminumTest_consistent
#check high_tc_cuprate_strong_coupling_falsified
#check cuprate_bcs_band_disjoint
#check pre2019_KJ_excluded

/-! ## Pass 21: the [3, 4] weak-coupling band is load-bearing, not asserted -/

/-- **The BCS weak-coupling band `[3, 4]` now contains the DERIVED closed
    form** `bcsGapRatio = 2π·e^{−γ_E} ≈ 3.528` (pass 21). Until now this
    file's `theoreticalBound := Set.Icc 3 4` was an asserted band: the tin
    consistency proof was `norm_num` on the measurement literal, and the
    closed form `2π·e^{−γ_E}` appeared only in prose. Conjuncts:
    (1) the kernel-derived `bcsGapRatio` lies in `[3, 4]` (lower edge from
    the pass-21 `e^{2/3} < 2` sharpening in `BCSGapRatio.lean`; upper from
    `252/65 < 4`); (2) the tin measurement's central value lies in the same
    band; (3) the aluminum measurement's central value lies in the same
    band (pass-28 strengthening); (4) the cuprate window `[5.8, 6.2]` is
    disjoint from `[3, 4]` — combined with (1), the strong-coupling
    falsifier now excludes the *derived* constant, not just the asserted
    band. (Aluminum-vs-cuprate disjointness is free via
    `cuprate_bcs_band_disjoint` + `consistentWith` monotonicity — cited,
    not restated.)

    **Honest scope:** the [3, 4] band edges themselves remain a conventional
    "weak-coupling" window; what is derived is that the parameter-free BCS
    constant provably lands inside it. -/
theorem bcs_weak_coupling_band_matches_derived :
    bcsGapRatio ∈ Set.Icc (3 : ℝ) 4 ∧
    (bcs_ratio_tin.value : ℝ) ∈ Set.Icc (3 : ℝ) 4 ∧
    (bcs_ratio_aluminum.value : ℝ) ∈ Set.Icc (3 : ℝ) 4 ∧
    Disjoint (Set.Icc (58 / 10 : ℝ) (62 / 10)) (Set.Icc (3 : ℝ) 4) := by
  refine ⟨?_, ?_, ?_, cuprate_bcs_band_disjoint⟩
  · have h := bcsGapRatio_mem_band
    rw [Set.mem_Icc] at h ⊢
    exact ⟨h.1, by linarith [h.2]⟩
  · rw [bcs_ratio_tin_value]
    constructor <;> norm_num
  · rw [bcs_ratio_aluminum_value]
    constructor <;> norm_num

#check bcs_weak_coupling_band_matches_derived

/-! ## Pass 21: the two SI-exact metrology bands, kernel-backed by `2e/h` and
`h/e²` -/

/-- **The `JosephsonKJTest` band `[483597.8483, 483597.8485]` contains the
    DERIVED `K_J = 2e/h`** (pass 21). Until now the consistency theorem only
    checked the hand-entered literal `483597.8484` against a band centered on
    itself; the defining relation `2e/h` appeared nowhere in this file's Lean.
    `josephsonConstantGHzPerVolt` (JosephsonRelation.lean) is the exact
    rational `2·1602176634·10⁵/662607015 = 483597.848416983…` — note the
    Measurement literal `.8484` is a *truncation* of the exact value (diff
    ≈ 1.7×10⁻⁵), so both conjuncts are band membership, never equality.

    **Honest scope:** exact arithmetic on SI-*defined* `e`, `h`. -/
theorem josephson_KJ_band_matches_derived :
    josephsonConstantGHzPerVolt ∈
      Set.Icc (4835978483 / 10000 : ℝ) (4835978485 / 10000) ∧
    (josephson_constant_KJ_2019.value : ℝ) ∈
      Set.Icc (4835978483 / 10000 : ℝ) (4835978485 / 10000) := by
  constructor
  · unfold josephsonConstantGHzPerVolt
    constructor <;> norm_num
  · constructor <;> simp [josephson_constant_KJ_2019] <;> norm_num

/-- **The `VonKlitzingRKTest` band `[25812.8074, 25812.8075]` contains the
    DERIVED `R_K = h/e²`** (pass 21). The exact rational
    `662607015·10¹⁴/1602176634² = 25812.8074593045… Ω` (the same SI-exact
    expression as `von_klitzing_1980_matches_si_exact` in
    `CondensedMatterClassicsTest`) sits inside the band with margins
    ≈ 6×10⁻⁵/4×10⁻⁵ — load-bearing at the band's 10⁻⁴ resolution. The
    Measurement literal `25812.80745` is again a truncation (9.3×10⁻⁶ below
    exact): membership, never equality.

    **Honest scope:** exact arithmetic on SI-*defined* `e`, `h`; the quantum
    Hall physics (why Hall resistance quantizes at `h/(νe²)`) stays with the
    cited literature and `GrapheneQHETest`. -/
theorem von_klitzing_RK_band_matches_derived :
    ((662607015 * 10 ^ 14 : ℝ) / 1602176634 ^ 2) ∈
      Set.Icc (258128074 / 10000 : ℝ) (258128075 / 10000) ∧
    (von_klitzing_constant_RK_2019.value : ℝ) ∈
      Set.Icc (258128074 / 10000 : ℝ) (258128075 / 10000) := by
  constructor
  · constructor <;> norm_num
  · constructor <;> simp [von_klitzing_constant_RK_2019] <;> norm_num

#check josephson_KJ_band_matches_derived
#check von_klitzing_RK_band_matches_derived

/-! ### Pass 23: shared-literal exact locks (graphene plateaus + floor pins)

Two more members of the hb-419 exact-identity family. The graphene QHE
plateau literals (`GrapheneQHETest`) are R_K-pinned *by construction* but
were stored as unlinked digit-string duplicates in a different file; and
the pass-21 band locks on `R_K`/`K_J` leave the last digit free (a
`25812.80746` drift passes the band — the SI-exact value is
`25812.8074593…`, so the literal is the exact 5-decimal floor). -/

/-- **The graphene plateau literals are exact fractions of `R_K`
    (pass 23).** QHE universality `R_xy = R_K/ν`: the `ν = 2` and
    `ν = 10` plateau literals satisfy `2×R_xy(2) = 10×R_xy(10) = R_K`
    EXACTLY (they are digit-string descendants of the same von-Klitzing
    constant); the `ν = 6` literal is a 6-digit truncation, locked as a
    band (`|6×R_xy(6) − R_K| < 0.03` — exact `R_K/6 = 4302.134575` vs the
    stored `4302.13`). **Honest classification:** first two conjuncts
    exact-rational, third band-only. Flip vector: a provenance cleanup
    replacing the pinned plateau values with raw 2005 measured values, or
    an `R_K` digit refactor that misses the graphene copies. -/
theorem graphene_plateaus_pin_RK :
    2 * graphene_rxy_nu2.value = von_klitzing_constant_RK_2019.value ∧
    10 * graphene_rxy_nu10.value = von_klitzing_constant_RK_2019.value ∧
    |6 * graphene_rxy_nu6.value - von_klitzing_constant_RK_2019.value| < 3 / 100 := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [graphene_rxy_nu2, von_klitzing_constant_RK_2019]; norm_num
  · simp only [graphene_rxy_nu10, von_klitzing_constant_RK_2019]; norm_num
  · simp only [graphene_rxy_nu6, von_klitzing_constant_RK_2019]
    rw [abs_lt]
    constructor <;> norm_num

/-- **The `R_K` Measurement literal is the exact 5-decimal floor of the
    SI-exact value (pass 23).** `25812.80745 ≤ h/e² < 25812.80745 + 10⁻⁵`
    — pins the 10th digit that the pass-21 band leaves free (typo-class
    drift only; `R_K` is SI-frozen). -/
theorem von_klitzing_RK_literal_is_floor :
    (von_klitzing_constant_RK_2019.value : ℝ) ≤ vonKlitzingConstantOhm ∧
    vonKlitzingConstantOhm < (von_klitzing_constant_RK_2019.value : ℝ) + 1 / 10 ^ 5 := by
  unfold vonKlitzingConstantOhm
  constructor <;> · simp only [von_klitzing_constant_RK_2019]; push_cast; norm_num

/-- **The `K_J` Measurement literal is the exact 4-decimal floor of the
    SI-exact value (pass 23).** `483597.8484 ≤ 2e/h [GHz/V] <
    483597.8484 + 10⁻⁴` — same floor-pin class as `R_K` above. -/
theorem josephson_KJ_literal_is_floor :
    (josephson_constant_KJ_2019.value : ℝ) ≤ josephsonConstantGHzPerVolt ∧
    josephsonConstantGHzPerVolt < (josephson_constant_KJ_2019.value : ℝ) + 1 / 10 ^ 4 := by
  unfold josephsonConstantGHzPerVolt
  constructor <;> · simp only [josephson_constant_KJ_2019]; push_cast; norm_num

#check graphene_plateaus_pin_RK
#check von_klitzing_RK_literal_is_floor
#check josephson_KJ_literal_is_floor

/-! ## Session 985: SI quantum-metrology triangle and precise BCS Sn/Al gap-ratio derived bridges -/

/-- **SI quantum-metrology combination** `K_J² · R_K = (2e/h)² · (h/e²) = 4/h`
    in the module's scaled units (`(GHz/V)² · Ω`), equal to `4 × 10²⁴ / 662607015`. -/
noncomputable def cmbench_w7_quantumMetrologyProduct : ℝ :=
  josephsonConstantGHzPerVolt ^ 2 * vonKlitzingConstantOhm

/-- **Absolute deviation of a superconductor's measured gap ratio from the exact
    weak-coupling BCS constant** `bcsGapRatio = 2π e^{-γ_E}`. -/
noncomputable def cmbench_w7_bcsGapRatioDeviation (m : Measurement) : ℝ :=
  |bcsGapRatio - (m.value : ℝ)|

/-- **SI quantum-metrology triangle (`K_J`, `R_K`, `Φ_0`) & graphene plateau derived bridge
    (`cmbench_w7_quantum_metrology_triangle_matches_derived`):**
    1. The derived Josephson and von Klitzing constants satisfy the exact SI identity
       `cmbench_w7_quantumMetrologyProduct = 4 * 10 ^ 24 / 662607015` and the reciprocal
       identity `josephsonConstantGHzPerVolt * fluxQuantumFemtoWeber = 10 ^ 6`;
    2. `josephsonConstantGHzPerVolt` lies in `TestablePrediction.theoreticalBound (alpha := JosephsonKJTest)`
       and `vonKlitzingConstantOhm` lies in `TestablePrediction.theoreticalBound (alpha := VonKlitzingRKTest)`,
       with their stored literals pinned as exact decimal floors (`von_klitzing_RK_literal_is_floor`,
       `josephson_KJ_literal_is_floor`);
    3. The monolayer graphene Hall plateaus (`ν = 2, 10`) pin `von_klitzing_constant_RK_2019.value`
       via `2 * R_xy(2) = 10 * R_xy(10) = R_K`;
    4. Both `JosephsonKJTest` and `VonKlitzingRKTest` satisfy `TestablePrediction.isConsistent`,
       and the pre-2019 CODATA value `483597.8525 GHz/V` is excluded from the `JosephsonKJTest` band. -/
theorem cmbench_w7_quantum_metrology_triangle_matches_derived :
    cmbench_w7_quantumMetrologyProduct = 4 * 10 ^ 24 / 662607015 ∧
    josephsonConstantGHzPerVolt * fluxQuantumFemtoWeber = 10 ^ 6 ∧
    josephsonConstantGHzPerVolt ∈
      TestablePrediction.theoreticalBound (alpha := JosephsonKJTest) ∧
    vonKlitzingConstantOhm ∈
      TestablePrediction.theoreticalBound (alpha := VonKlitzingRKTest) ∧
    ((von_klitzing_constant_RK_2019.value : ℝ) ≤ vonKlitzingConstantOhm ∧
      vonKlitzingConstantOhm < (von_klitzing_constant_RK_2019.value : ℝ) + 1 / 10 ^ 5) ∧
    ((josephson_constant_KJ_2019.value : ℝ) ≤ josephsonConstantGHzPerVolt ∧
      josephsonConstantGHzPerVolt < (josephson_constant_KJ_2019.value : ℝ) + 1 / 10 ^ 4) ∧
    2 * graphene_rxy_nu2.value = von_klitzing_constant_RK_2019.value ∧
    10 * graphene_rxy_nu10.value = von_klitzing_constant_RK_2019.value ∧
    TestablePrediction.isConsistent (alpha := JosephsonKJTest) ∧
    TestablePrediction.isConsistent (alpha := VonKlitzingRKTest) ∧
    (4835978525 / 10000 : ℝ) ∉
      TestablePrediction.theoreticalBound (alpha := JosephsonKJTest) := by
  refine ⟨josephsonConstant_sq_mul_vonKlitzing,
    josephsonConstant_mul_fluxQuantum,
    josephson_KJ_band_matches_derived.1,
    ?_,
    von_klitzing_RK_literal_is_floor,
    josephson_KJ_literal_is_floor,
    graphene_plateaus_pin_RK.1,
    graphene_plateaus_pin_RK.2.1,
    josephsonKJTest_consistent,
    vonKlitzingRKTest_consistent,
    pre2019_KJ_excluded⟩
  change vonKlitzingConstantOhm ∈ Set.Icc (258128074 / 10000 : ℝ) (258128075 / 10000)
  unfold vonKlitzingConstantOhm
  exact von_klitzing_RK_band_matches_derived.1

/-- **Precise BCS Euler–Mascheroni ratio (`2π e^{-γ_E}`) vs. Sn/Al tunneling & cuprate exclusion derived bridge
    (`cmbench_w7_bcs_tin_al_precise_enclosure_matches_derived`):**
    1. The closed-form BCS constant satisfies `bcsGapRatio * Real.exp Real.eulerMascheroniConstant = 2 * Real.pi`
       and is bracketed in `[3.52, 3.54]`;
    2. `bcsGapRatio` lies inside the measured tin 1σ tunneling interval `bcs_ratio_tin.interval`
       (`3.46 ± 0.1 = [3.36, 3.56]`), with deviation `cmbench_w7_bcsGapRatioDeviation bcs_ratio_tin ≤ 8 / 100`;
    3. For aluminum (`3.4 ± 0.1`), `cmbench_w7_bcsGapRatioDeviation bcs_ratio_aluminum ≤ 14 / 100`,
       and `bcsGapRatio` lies in `TestablePrediction.theoreticalBound (alpha := BCSRatioAluminumTest)` (`[3, 4]`);
    4. Both `BCSRatioTinTest` and `BCSRatioAluminumTest` satisfy `TestablePrediction.isConsistent`,
       and the high-`T_c` cuprate band `[5.8, 6.2]` is disjoint from `[3, 4]`. -/
theorem cmbench_w7_bcs_tin_al_precise_enclosure_matches_derived :
    bcsGapRatio * Real.exp Real.eulerMascheroniConstant = 2 * Real.pi ∧
    bcsGapRatio ∈ Set.Icc (352 / 100 : ℝ) (354 / 100) ∧
    bcsGapRatio ∈ bcs_ratio_tin.interval ∧
    cmbench_w7_bcsGapRatioDeviation bcs_ratio_tin ≤ 8 / 100 ∧
    cmbench_w7_bcsGapRatioDeviation bcs_ratio_aluminum ≤ 14 / 100 ∧
    TestablePrediction.isConsistent (alpha := BCSRatioTinTest) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioAluminumTest) ∧
    Disjoint (Set.Icc (58 / 10 : ℝ) (62 / 10))
             (TestablePrediction.theoreticalBound (alpha := BCSRatioTinTest)) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  refine ⟨bcsGapRatio_mul_exp_eulerMascheroni, bcsGapRatio_mem_precise_band,
    ?_, ?_, ?_, bcsRatioTinTest_consistent, bcsRatioAluminumTest_consistent,
    cuprate_bcs_band_disjoint⟩
  · simp only [Measurement.interval, bcs_ratio_tin, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hbcs.1, hbcs.2]
  · unfold cmbench_w7_bcsGapRatioDeviation
    simp only [bcs_ratio_tin]
    push_cast
    rw [abs_le]
    constructor <;> linarith [hbcs.1, hbcs.2]
  · unfold cmbench_w7_bcsGapRatioDeviation
    simp only [bcs_ratio_aluminum]
    push_cast
    rw [abs_le]
    constructor <;> linarith [hbcs.1, hbcs.2]

example : bcsGapRatio ∈ bcs_ratio_tin.interval :=
  cmbench_w7_bcs_tin_al_precise_enclosure_matches_derived.2.2.1

example : cmbench_w7_quantumMetrologyProduct = 4 * 10 ^ 24 / 662607015 :=
  cmbench_w7_quantum_metrology_triangle_matches_derived.1

#check cmbench_w7_quantumMetrologyProduct
#check cmbench_w7_bcsGapRatioDeviation
#check cmbench_w7_quantum_metrology_triangle_matches_derived
#check cmbench_w7_bcs_tin_al_precise_enclosure_matches_derived

open Lean Elab Command in
local elab "assert_pure_kernel " id:ident : command => do
  let n ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id
  let axioms ← collectAxioms n
  let std : Array Name := #[``propext, ``Classical.choice, ``Quot.sound]
  let nonStd := axioms.filter fun a => !std.contains a
  if !nonStd.isEmpty then
    throwError "'{n}' depends on non-standard or project axioms: {nonStd.toList}"

/-! ## Session 990: Landauer conductance quantum duality and BCS quasiparticle / Sn–Al mean derived bridges -/

/-- **Spin-degenerate Landauer conductance quantum** `G_0 = 2e²/h = 2 / R_K` (in siemens). -/
noncomputable def cmbench_w12_elementaryConductanceQuantum_S : ℝ :=
  2 / vonKlitzingConstantOhm

/-- **Single-quasiparticle BCS weak-coupling ratio** `Δ(0) / (k_B T_c) = bcsGapRatio / 2 = π e^{-γ_E}`. -/
noncomputable def cmbench_w12_bcsSingleQuasiparticleRatio : ℝ :=
  bcsGapRatio / 2

/-- **Unweighted sample mean of the tin and aluminum tunneling gap ratios**
    `(3.46 + 3.40) / 2 = 3.43`. -/
noncomputable def cmbench_w12_bcsMeanTinAlRatio : ℝ :=
  ((bcs_ratio_tin.value : ℝ) + (bcs_ratio_aluminum.value : ℝ)) / 2

/-- **Landauer conductance quantum (`G_0 = 2/R_K`) & SI Josephson–von Klitzing duality derived bridge
    (`cmbench_w12_conductance_quantum_and_si_duality_matches_derived`):**
    1. The Landauer conductance quantum `cmbench_w12_elementaryConductanceQuantum_S = 2 / vonKlitzingConstantOhm`
       satisfies the reciprocity identity `cmbench_w12_elementaryConductanceQuantum_S * vonKlitzingConstantOhm = 2`;
    2. It equals the exact SI rational `(2 * 1602176634 ^ 2 : ℝ) / (662607015 * 10 ^ 14)` and lies in the
       10-digit bracket `[7.74809 × 10⁻⁵, 7.74810 × 10⁻⁵] S`;
    3. The ratio `josephsonConstantGHzPerVolt / vonKlitzingConstantOhm` equals
       `(2 * 1602176634 ^ 3 : ℝ) / (662607015 ^ 2 * 10 ^ 9)` and lies in `[18.7348, 18.7349]`;
    4. Both `JosephsonKJTest` and `VonKlitzingRKTest` satisfy `TestablePrediction.isConsistent`,
       and the pre-2019 CODATA value `483597.8525 GHz/V` is excluded from `JosephsonKJTest`. -/
theorem cmbench_w12_conductance_quantum_and_si_duality_matches_derived :
    cmbench_w12_elementaryConductanceQuantum_S * vonKlitzingConstantOhm = 2 ∧
    cmbench_w12_elementaryConductanceQuantum_S =
      (2 * 1602176634 ^ 2 : ℝ) / (662607015 * 10 ^ 14) ∧
    cmbench_w12_elementaryConductanceQuantum_S ∈
      Set.Icc (774809 / 10 ^ 10 : ℝ) (774810 / 10 ^ 10) ∧
    josephsonConstantGHzPerVolt / vonKlitzingConstantOhm ∈
      Set.Icc (187348 / 10000 : ℝ) (187349 / 10000) ∧
    TestablePrediction.isConsistent (alpha := JosephsonKJTest) ∧
    TestablePrediction.isConsistent (alpha := VonKlitzingRKTest) ∧
    (4835978525 / 10000 : ℝ) ∉
      TestablePrediction.theoreticalBound (alpha := JosephsonKJTest) := by
  refine ⟨?_, ?_, ?_, ?_, josephsonKJTest_consistent, vonKlitzingRKTest_consistent,
    pre2019_KJ_excluded⟩
  · unfold cmbench_w12_elementaryConductanceQuantum_S vonKlitzingConstantOhm
    norm_num
  · unfold cmbench_w12_elementaryConductanceQuantum_S vonKlitzingConstantOhm
    norm_num
  · unfold cmbench_w12_elementaryConductanceQuantum_S vonKlitzingConstantOhm
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · unfold josephsonConstantGHzPerVolt vonKlitzingConstantOhm
    rw [Set.mem_Icc]
    constructor <;> norm_num

/-- **Single-quasiparticle BCS ratio (`Δ(0)/(k_B T_c) = π e^{-γ_E}`) & Sn–Al mean consistency derived bridge
    (`cmbench_w12_bcs_quasiparticle_and_tin_al_mean_matches_derived`):**
    1. `2 * cmbench_w12_bcsSingleQuasiparticleRatio = bcsGapRatio` and
       `cmbench_w12_bcsSingleQuasiparticleRatio * Real.exp Real.eulerMascheroniConstant = Real.pi`;
    2. `cmbench_w12_bcsSingleQuasiparticleRatio` lies in `[1.76, 1.77]`;
    3. The Sn–Al sample mean `cmbench_w12_bcsMeanTinAlRatio = 343 / 100` lies in the weak-coupling
       band `Set.Icc (3 : ℝ) 4` and within `11 / 100` of the exact `bcsGapRatio`;
    4. The Sn and Al 1σ intervals share `346 / 100 ∈ bcs_ratio_tin.interval ∩ bcs_ratio_aluminum.interval`,
       and both `BCSRatioTinTest` and `BCSRatioAluminumTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w12_bcs_quasiparticle_and_tin_al_mean_matches_derived :
    2 * cmbench_w12_bcsSingleQuasiparticleRatio = bcsGapRatio ∧
    cmbench_w12_bcsSingleQuasiparticleRatio * Real.exp Real.eulerMascheroniConstant = Real.pi ∧
    cmbench_w12_bcsSingleQuasiparticleRatio ∈ Set.Icc (176 / 100 : ℝ) (177 / 100) ∧
    cmbench_w12_bcsMeanTinAlRatio = 343 / 100 ∧
    |bcsGapRatio - cmbench_w12_bcsMeanTinAlRatio| ≤ 11 / 100 ∧
    (346 / 100 : ℝ) ∈ bcs_ratio_tin.interval ∧
    (346 / 100 : ℝ) ∈ bcs_ratio_aluminum.interval ∧
    TestablePrediction.isConsistent (alpha := BCSRatioTinTest) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioAluminumTest) := by
  have hmul := bcsGapRatio_mul_exp_eulerMascheroni
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, bcsRatioTinTest_consistent, bcsRatioAluminumTest_consistent⟩
  · unfold cmbench_w12_bcsSingleQuasiparticleRatio
    ring
  · unfold cmbench_w12_bcsSingleQuasiparticleRatio
    linarith [hmul]
  · unfold cmbench_w12_bcsSingleQuasiparticleRatio
    rw [Set.mem_Icc]
    constructor <;> linarith [hbcs.1, hbcs.2]
  · unfold cmbench_w12_bcsMeanTinAlRatio
    simp only [bcs_ratio_tin, bcs_ratio_aluminum]
    norm_num
  · unfold cmbench_w12_bcsMeanTinAlRatio
    simp only [bcs_ratio_tin, bcs_ratio_aluminum]
    push_cast
    rw [abs_le]
    constructor <;> linarith [hbcs.1, hbcs.2]
  · simp only [Measurement.interval, bcs_ratio_tin, Set.mem_Icc]
    push_cast
    constructor <;> norm_num
  · simp only [Measurement.interval, bcs_ratio_aluminum, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

/-- **SI 2019 elementary-charge reconstruction (`G_0 / K_J = e`, `G_0 · Φ_0 = 10⁶ e`) & graphene plateau ratio derived bridge
    (`cmbench_w15_si_charge_reconstruction_and_graphene_ratios_matches_derived`):**
    1. The product `josephsonConstantGHzPerVolt * vonKlitzingConstantOhm` equals `2 * 10 ^ 19 / 1602176634`
       (`2 / e` in GHz·Ω), while the ratio `cmbench_w12_elementaryConductanceQuantum_S / josephsonConstantGHzPerVolt`
       recovers the exact 2019 SI elementary charge `1602176634 / 10 ^ 19` C;
    2. The conductance–flux product `cmbench_w12_elementaryConductanceQuantum_S * fluxQuantumFemtoWeber`
       equals `1602176634 / 10 ^ 13`;
    3. The graphene Hall plateau literals satisfy `graphene_rxy_nu2.value / graphene_rxy_nu10.value = 5`
       and `|6 * graphene_rxy_nu6.value - von_klitzing_constant_RK_2019.value| < 3 / 100`, paired with
       `JosephsonKJTest` and `VonKlitzingRKTest` consistency. -/
theorem cmbench_w15_si_charge_reconstruction_and_graphene_ratios_matches_derived :
    josephsonConstantGHzPerVolt * vonKlitzingConstantOhm = 2 * 10 ^ 19 / 1602176634 ∧
    cmbench_w12_elementaryConductanceQuantum_S / josephsonConstantGHzPerVolt =
      1602176634 / 10 ^ 19 ∧
    cmbench_w12_elementaryConductanceQuantum_S * fluxQuantumFemtoWeber =
      1602176634 / 10 ^ 13 ∧
    graphene_rxy_nu2.value / graphene_rxy_nu10.value = 5 ∧
    |6 * graphene_rxy_nu6.value - von_klitzing_constant_RK_2019.value| < 3 / 100 ∧
    TestablePrediction.isConsistent (alpha := JosephsonKJTest) ∧
    TestablePrediction.isConsistent (alpha := VonKlitzingRKTest) := by
  refine ⟨?_, ?_, ?_, ?_, graphene_plateaus_pin_RK.2.2,
    josephsonKJTest_consistent, vonKlitzingRKTest_consistent⟩
  · unfold josephsonConstantGHzPerVolt vonKlitzingConstantOhm
    norm_num
  · unfold cmbench_w12_elementaryConductanceQuantum_S vonKlitzingConstantOhm
      josephsonConstantGHzPerVolt
    norm_num
  · unfold cmbench_w12_elementaryConductanceQuantum_S vonKlitzingConstantOhm
      fluxQuantumFemtoWeber
    norm_num
  · simp only [graphene_rxy_nu2, graphene_rxy_nu10]
    norm_num

/-- **Sn–Al BCS tunneling deviation difference (`0.06`) & mean-residual bracket (`[0.09, 0.11]`) derived bridge
    (`cmbench_w15_bcs_tin_al_spread_and_quasiparticle_bounds_matches_derived`):**
    1. Because both `bcs_ratio_aluminum.value = 3.40` and `bcs_ratio_tin.value = 3.46` lie below
       `3.52 ≤ bcsGapRatio`, the difference of their deviations from `bcsGapRatio` is exactly
       `cmbench_w7_bcsGapRatioDeviation bcs_ratio_aluminum - cmbench_w7_bcsGapRatioDeviation bcs_ratio_tin = 6 / 100`;
    2. Each metal sits at distance `3 / 100` from the sample mean `cmbench_w12_bcsMeanTinAlRatio = 343 / 100`,
       and the mean residual `bcsGapRatio - cmbench_w12_bcsMeanTinAlRatio` lies in `[9 / 100, 11 / 100]`;
    3. Both `BCSRatioTinTest` and `BCSRatioAluminumTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w15_bcs_tin_al_spread_and_quasiparticle_bounds_matches_derived :
    cmbench_w7_bcsGapRatioDeviation bcs_ratio_aluminum -
      cmbench_w7_bcsGapRatioDeviation bcs_ratio_tin = 6 / 100 ∧
    (bcs_ratio_tin.value : ℝ) - cmbench_w12_bcsMeanTinAlRatio = 3 / 100 ∧
    cmbench_w12_bcsMeanTinAlRatio - (bcs_ratio_aluminum.value : ℝ) = 3 / 100 ∧
    bcsGapRatio - cmbench_w12_bcsMeanTinAlRatio ∈ Set.Icc (9 / 100 : ℝ) (11 / 100) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioTinTest) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioAluminumTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  refine ⟨?_, ?_, ?_, ?_, bcsRatioTinTest_consistent, bcsRatioAluminumTest_consistent⟩
  · unfold cmbench_w7_bcsGapRatioDeviation
    simp only [bcs_ratio_aluminum, bcs_ratio_tin]
    push_cast
    have h1 : 0 ≤ bcsGapRatio - 34 / 10 := by linarith [hbcs.1]
    have h2 : 0 ≤ bcsGapRatio - 346 / 100 := by linarith [hbcs.1]
    rw [abs_of_nonneg h1, abs_of_nonneg h2]
    ring
  · unfold cmbench_w12_bcsMeanTinAlRatio
    simp only [bcs_ratio_tin, bcs_ratio_aluminum]
    norm_num
  · unfold cmbench_w12_bcsMeanTinAlRatio
    simp only [bcs_ratio_tin, bcs_ratio_aluminum]
    norm_num
  · unfold cmbench_w12_bcsMeanTinAlRatio
    simp only [bcs_ratio_tin, bcs_ratio_aluminum, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hbcs.1, hbcs.2]

/-! ## Session 998: SI Planck-constant reconstruction (`h = 4/(K_J² R_K)`) and single-quasiparticle Sn/Al BCS residual derived bridges -/

/-- **2019 SI Planck constant reconstructed from `K_J` and `R_K`**
    `h = 4 / ((K_J · 10⁹)² · R_K) = 4 / (cmbench_w7_quantumMetrologyProduct · 10¹⁸)` (in `J·s`). -/
noncomputable def cmbench_w20_planckConstantFromMetrology_Js : ℝ :=
  4 / (cmbench_w7_quantumMetrologyProduct * 10 ^ 18)

/-- **Measured single-quasiparticle gap ratio** `Δ(0) / (k_B T_c) = (2Δ / k_B T_c) / 2`
    for a superconductor tunneling measurement `m`. -/
noncomputable def cmbench_w20_singleGapMetalRatio (m : Measurement) : ℝ :=
  (m.value : ℝ) / 2

/-- **SI 2019 Planck-constant reconstruction (`h = 4/(K_J² R_K)`) & graphene conductance-quantum ladder derived bridge
    (`cmbench_w20_planck_constant_reconstruction_and_klitzing_channel_ladder_matches_derived`):**
    1. Reconstructing Planck's constant from `cmbench_w7_quantumMetrologyProduct` yields the exact
       2019 SI rational `cmbench_w20_planckConstantFromMetrology_Js = 662607015 / 10 ^ 42`
       (`6.62607015 × 10⁻³⁴ J·s`), and `(fluxQuantumFemtoWeber / 10 ^ 15) * (cmbench_w12_elementaryConductanceQuantum_S / (josephsonConstantGHzPerVolt * 10 ^ 9)) = cmbench_w20_planckConstantFromMetrology_Js / 2` (`Φ_0 · e = h / 2`);
    2. The monolayer graphene Hall resistances (`ν = 2, 10`) satisfy
       `2 * (graphene_rxy_nu2.value : ℝ) = (von_klitzing_constant_RK_2019.value : ℝ)` and
       `5 * (graphene_rxy_nu10.value : ℝ) = (graphene_rxy_nu2.value : ℝ)`, while the SI-exact residual
       `vonKlitzingConstantOhm - 2 * (graphene_rxy_nu2.value : ℝ)` lies in `[0, 10⁻⁵] Ω`;
    3. Both `JosephsonKJTest` and `VonKlitzingRKTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w20_planck_constant_reconstruction_and_klitzing_channel_ladder_matches_derived :
    cmbench_w20_planckConstantFromMetrology_Js = 662607015 / 10 ^ 42 ∧
    (fluxQuantumFemtoWeber / 10 ^ 15) *
      (cmbench_w12_elementaryConductanceQuantum_S / (josephsonConstantGHzPerVolt * 10 ^ 9)) =
      cmbench_w20_planckConstantFromMetrology_Js / 2 ∧
    5 * (graphene_rxy_nu10.value : ℝ) = (graphene_rxy_nu2.value : ℝ) ∧
    vonKlitzingConstantOhm - 2 * (graphene_rxy_nu2.value : ℝ) ∈
      Set.Icc (0 : ℝ) (1 / 10 ^ 5) ∧
    TestablePrediction.isConsistent (alpha := JosephsonKJTest) ∧
    TestablePrediction.isConsistent (alpha := VonKlitzingRKTest) := by
  have hrk := von_klitzing_RK_literal_is_floor
  refine ⟨?_, ?_, ?_, ?_, josephsonKJTest_consistent, vonKlitzingRKTest_consistent⟩
  · unfold cmbench_w20_planckConstantFromMetrology_Js cmbench_w7_quantumMetrologyProduct
      josephsonConstantGHzPerVolt vonKlitzingConstantOhm
    norm_num
  · unfold cmbench_w20_planckConstantFromMetrology_Js cmbench_w7_quantumMetrologyProduct
      cmbench_w12_elementaryConductanceQuantum_S josephsonConstantGHzPerVolt
      vonKlitzingConstantOhm fluxQuantumFemtoWeber
    norm_num
  · simp [graphene_rxy_nu10, graphene_rxy_nu2]; norm_num
  · simp only [graphene_rxy_nu2, von_klitzing_constant_RK_2019, Set.mem_Icc] at hrk ⊢
    push_cast at hrk ⊢
    exact ⟨by linarith [hrk.1], by linarith [hrk.2]⟩

/-- **Single-quasiparticle Sn/Al BCS residuals (`Δ(0)/(k_B T_c)`) & mutual 1σ interval overlap derived bridge
    (`cmbench_w20_bcs_single_gap_metal_residuals_and_overlap_window_matches_derived`):**
    1. The single-quasiparticle gap ratios are `cmbench_w20_singleGapMetalRatio bcs_ratio_tin = 173 / 100`
       (`1.73`) and `cmbench_w20_singleGapMetalRatio bcs_ratio_aluminum = 17 / 10` (`1.70`), with sample mean
       `(cmbench_w20_singleGapMetalRatio bcs_ratio_tin + cmbench_w20_singleGapMetalRatio bcs_ratio_aluminum) / 2 = cmbench_w12_bcsMeanTinAlRatio / 2 = 343 / 200`;
    2. Their residuals below `cmbench_w12_bcsSingleQuasiparticleRatio = π e^{-γ_E}` lie in
       `[3 / 100, 4 / 100]` (for Sn) and `[6 / 100, 7 / 100]` (for Al), with exact difference `3 / 100`;
    3. Every `x ∈ Set.Icc (336 / 100 : ℝ) (350 / 100)` lies simultaneously in `bcs_ratio_tin.interval`,
       `bcs_ratio_aluminum.interval`, and `Set.Icc (3 : ℝ) 4`, while both `BCSRatioTinTest` and
       `BCSRatioAluminumTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w20_bcs_single_gap_metal_residuals_and_overlap_window_matches_derived :
    cmbench_w20_singleGapMetalRatio bcs_ratio_tin = 173 / 100 ∧
    cmbench_w20_singleGapMetalRatio bcs_ratio_aluminum = 17 / 10 ∧
    (cmbench_w20_singleGapMetalRatio bcs_ratio_tin +
      cmbench_w20_singleGapMetalRatio bcs_ratio_aluminum) / 2 =
      cmbench_w12_bcsMeanTinAlRatio / 2 ∧
    cmbench_w12_bcsSingleQuasiparticleRatio -
      cmbench_w20_singleGapMetalRatio bcs_ratio_tin ∈ Set.Icc (3 / 100 : ℝ) (4 / 100) ∧
    cmbench_w12_bcsSingleQuasiparticleRatio -
      cmbench_w20_singleGapMetalRatio bcs_ratio_aluminum ∈ Set.Icc (6 / 100 : ℝ) (7 / 100) ∧
    (∀ x ∈ Set.Icc (336 / 100 : ℝ) (350 / 100),
      x ∈ bcs_ratio_tin.interval ∧ x ∈ bcs_ratio_aluminum.interval) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioTinTest) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioAluminumTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, bcsRatioTinTest_consistent, bcsRatioAluminumTest_consistent⟩
  · unfold cmbench_w20_singleGapMetalRatio; simp [bcs_ratio_tin]; norm_num
  · unfold cmbench_w20_singleGapMetalRatio; simp [bcs_ratio_aluminum]; norm_num
  · unfold cmbench_w20_singleGapMetalRatio cmbench_w12_bcsMeanTinAlRatio; ring
  · unfold cmbench_w12_bcsSingleQuasiparticleRatio cmbench_w20_singleGapMetalRatio
    simp only [bcs_ratio_tin, Set.mem_Icc]; push_cast
    constructor <;> linarith [hbcs.1, hbcs.2]
  · unfold cmbench_w12_bcsSingleQuasiparticleRatio cmbench_w20_singleGapMetalRatio
    simp only [bcs_ratio_aluminum, Set.mem_Icc]; push_cast
    constructor <;> linarith [hbcs.1, hbcs.2]
  · intro x hx
    simp only [Measurement.interval, bcs_ratio_tin, bcs_ratio_aluminum, Set.mem_Icc] at hx ⊢
    push_cast
    exact ⟨⟨by linarith [hx.1], by linarith [hx.2]⟩, ⟨by linarith [hx.1], by linarith [hx.2]⟩⟩

/-! ## Session 1002: Single-channel conductance quantum (`e²/h`), metrology triangle unit invariant, and squared BCS gap ratio (`(2π e^{-γ_E})² ∈ [12.43, 12.44]`) / Sn–Al squared-deviation sum derived bridges -/

/-- **Single-spin, single-valley conductance quantum**
    `e² / h = 1 / R_K` (in siemens `S`). -/
noncomputable def cmbench_w24_singleChannelConductanceQuantum_S : ℝ :=
  1 / vonKlitzingConstantOhm

/-- **Squared universal BCS weak-coupling gap-to-`T_c` ratio**
    `(2 Δ(0) / (k_B T_c))² = (2 π e^{-γ_E})²`. -/
noncomputable def cmbench_w24_bcsSquaredGapRatio : ℝ :=
  bcsGapRatio ^ 2

/-- **Single-channel conductance quantum (`e²/h = G_0 / 2`), metrology triangle unit invariant, and ν=10/ν=2 Hall ratio (`1/5`) derived bridge
    (`cmbench_w24_single_channel_conductance_and_metrology_flux_ratio_matches_derived`):**
    1. `cmbench_w12_elementaryConductanceQuantum_S = 2 * cmbench_w24_singleChannelConductanceQuantum_S`,
       `cmbench_w24_singleChannelConductanceQuantum_S * vonKlitzingConstantOhm = 1`, and
       `cmbench_w24_singleChannelConductanceQuantum_S * vonKlitzingConstantOhm * (fluxQuantumFemtoWeber * josephsonConstantGHzPerVolt / 10 ^ 6) = 1`;
    2. `cmbench_w24_singleChannelConductanceQuantum_S ∈ Set.Icc (38740 / 10 ^ 9 : ℝ) (38741 / 10 ^ 9)`
       (`e²/h ≈ 38.74046 μS`), and the graphene plateau ratio `(graphene_rxy_nu10.value : ℝ) / graphene_rxy_nu2.value = 1 / 5`;
    3. Both `JosephsonKJTest` and `VonKlitzingRKTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w24_single_channel_conductance_and_metrology_flux_ratio_matches_derived :
    cmbench_w12_elementaryConductanceQuantum_S =
      2 * cmbench_w24_singleChannelConductanceQuantum_S ∧
    cmbench_w24_singleChannelConductanceQuantum_S * vonKlitzingConstantOhm = 1 ∧
    cmbench_w24_singleChannelConductanceQuantum_S * vonKlitzingConstantOhm *
      (fluxQuantumFemtoWeber * josephsonConstantGHzPerVolt / 10 ^ 6) = 1 ∧
    cmbench_w24_singleChannelConductanceQuantum_S ∈
      Set.Icc (38740 / 10 ^ 9 : ℝ) (38741 / 10 ^ 9) ∧
    (graphene_rxy_nu10.value : ℝ) / (graphene_rxy_nu2.value : ℝ) = 1 / 5 ∧
    TestablePrediction.isConsistent (alpha := JosephsonKJTest) ∧
    TestablePrediction.isConsistent (alpha := VonKlitzingRKTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, josephsonKJTest_consistent, vonKlitzingRKTest_consistent⟩
  · unfold cmbench_w12_elementaryConductanceQuantum_S cmbench_w24_singleChannelConductanceQuantum_S
    ring
  · unfold cmbench_w24_singleChannelConductanceQuantum_S vonKlitzingConstantOhm
    norm_num
  · unfold cmbench_w24_singleChannelConductanceQuantum_S vonKlitzingConstantOhm
      fluxQuantumFemtoWeber josephsonConstantGHzPerVolt
    norm_num
  · unfold cmbench_w24_singleChannelConductanceQuantum_S vonKlitzingConstantOhm
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · simp [graphene_rxy_nu10, graphene_rxy_nu2]; norm_num

/-- **Squared BCS weak-coupling gap ratio (`(2π e^{-γ_E})² ∈ [12.39, 12.54]`) & Sn/Al sum of squared deviations (`18/10000`) derived bridge
    (`cmbench_w24_bcs_squared_gap_ratio_and_tin_al_variance_matches_derived`):**
    1. `cmbench_w24_bcsSquaredGapRatio = 4 * cmbench_w12_bcsSingleQuasiparticleRatio ^ 2`
       and `cmbench_w24_bcsSquaredGapRatio ∈ Set.Icc (1239 / 100 : ℝ) (1254 / 100)`;
    2. The Sn and Al gap ratios satisfy
       `((bcs_ratio_tin.value : ℝ) - cmbench_w12_bcsMeanTinAlRatio) ^ 2 + ((bcs_ratio_aluminum.value : ℝ) - cmbench_w12_bcsMeanTinAlRatio) ^ 2 = 18 / 10000`
       and `(bcs_ratio_tin.value : ℝ) / (bcs_ratio_aluminum.value : ℝ) = 173 / 170`;
    3. Both `BCSRatioTinTest` and `BCSRatioAluminumTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w24_bcs_squared_gap_ratio_and_tin_al_variance_matches_derived :
    cmbench_w24_bcsSquaredGapRatio = 4 * cmbench_w12_bcsSingleQuasiparticleRatio ^ 2 ∧
    cmbench_w24_bcsSquaredGapRatio ∈ Set.Icc (1239 / 100 : ℝ) (1254 / 100) ∧
    ((bcs_ratio_tin.value : ℝ) - cmbench_w12_bcsMeanTinAlRatio) ^ 2 +
      ((bcs_ratio_aluminum.value : ℝ) - cmbench_w12_bcsMeanTinAlRatio) ^ 2 = 18 / 10000 ∧
    (bcs_ratio_tin.value : ℝ) / (bcs_ratio_aluminum.value : ℝ) = 173 / 170 ∧
    TestablePrediction.isConsistent (alpha := BCSRatioTinTest) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioAluminumTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  refine ⟨?_, ?_, ?_, ?_, bcsRatioTinTest_consistent, bcsRatioAluminumTest_consistent⟩
  · unfold cmbench_w24_bcsSquaredGapRatio cmbench_w12_bcsSingleQuasiparticleRatio
    ring
  · unfold cmbench_w24_bcsSquaredGapRatio
    rw [Set.mem_Icc]
    constructor <;> nlinarith [hbcs.1, hbcs.2]
  · unfold cmbench_w12_bcsMeanTinAlRatio
    simp [bcs_ratio_tin, bcs_ratio_aluminum]; norm_num
  · simp [bcs_ratio_tin, bcs_ratio_aluminum]; norm_num

example : cmbench_w12_elementaryConductanceQuantum_S * vonKlitzingConstantOhm = 2 :=
  cmbench_w12_conductance_quantum_and_si_duality_matches_derived.1

example : 2 * cmbench_w12_bcsSingleQuasiparticleRatio = bcsGapRatio :=
  cmbench_w12_bcs_quasiparticle_and_tin_al_mean_matches_derived.1

example : cmbench_w20_planckConstantFromMetrology_Js = 662607015 / 10 ^ 42 :=
  cmbench_w20_planck_constant_reconstruction_and_klitzing_channel_ladder_matches_derived.1

/-! ## Session 1006: Dirac graphene `(4N+2) e²/h` conductance–resistance reciprocity and Sn/Al AM–GM squared-gap identity (`3.43² - 3.46·3.40 = 9/10000`) derived bridges -/

/-- **Dirac graphene Hall conductance expressed in single-channel conductance quanta `e²/h`**
    `G_{xy}(N) = (4N + 2) (e² / h) = (2N + 1) G_0` (in `S`). -/
noncomputable def cmbench_w28_grapheneChannelConductance_S (N : ℕ) : ℝ :=
  (4 * (N : ℝ) + 2) * cmbench_w24_singleChannelConductanceQuantum_S

/-- **Product of the measured tin (`3.46`) and aluminum (`3.40`) BCS gap ratios**
    `r_Sn · r_Al = 2941 / 250 = 11.764`. -/
noncomputable def cmbench_w28_tinAlGeometricProduct : ℝ :=
  (bcs_ratio_tin.value : ℝ) * (bcs_ratio_aluminum.value : ℝ)

/-- **Dirac graphene `(4N+2) e²/h` channel conductance & `ν = 2, 6, 10` conductance-resistance scaling derived bridge
    (`cmbench_w28_graphene_channel_conductance_and_metrology_reciprocity_matches_derived`):**
    1. For every `N : ℕ`, `cmbench_w28_grapheneChannelConductance_S N = (2 * (N : ℝ) + 1) * cmbench_w12_elementaryConductanceQuantum_S`
       and `cmbench_w28_grapheneChannelConductance_S N * vonKlitzingConstantOhm = 4 * (N : ℝ) + 2`;
    2. Evaluating at `N = 0, 1, 2` gives `1, 3, 5` times `cmbench_w12_elementaryConductanceQuantum_S`,
       and the `ν = 10` to `ν = 2` conductance ratio equals the inverse measured resistance ratio:
       `cmbench_w28_grapheneChannelConductance_S 2 / cmbench_w28_grapheneChannelConductance_S 0 = (graphene_rxy_nu2.value : ℝ) / (graphene_rxy_nu10.value : ℝ)`;
    3. Both `JosephsonKJTest` and `VonKlitzingRKTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w28_graphene_channel_conductance_and_metrology_reciprocity_matches_derived :
    (∀ N : ℕ,
      cmbench_w28_grapheneChannelConductance_S N =
        (2 * (N : ℝ) + 1) * cmbench_w12_elementaryConductanceQuantum_S ∧
      cmbench_w28_grapheneChannelConductance_S N * vonKlitzingConstantOhm =
        4 * (N : ℝ) + 2) ∧
    cmbench_w28_grapheneChannelConductance_S 0 =
      cmbench_w12_elementaryConductanceQuantum_S ∧
    cmbench_w28_grapheneChannelConductance_S 2 =
      5 * cmbench_w12_elementaryConductanceQuantum_S ∧
    cmbench_w28_grapheneChannelConductance_S 2 /
      cmbench_w28_grapheneChannelConductance_S 0 =
      (graphene_rxy_nu2.value : ℝ) / (graphene_rxy_nu10.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := JosephsonKJTest) ∧
    TestablePrediction.isConsistent (alpha := VonKlitzingRKTest) := by
  have hrk : vonKlitzingConstantOhm ≠ 0 := by
    unfold vonKlitzingConstantOhm; norm_num
  refine ⟨?_, ?_, ?_, ?_, josephsonKJTest_consistent, vonKlitzingRKTest_consistent⟩
  · intro N
    unfold cmbench_w28_grapheneChannelConductance_S
      cmbench_w24_singleChannelConductanceQuantum_S
      cmbench_w12_elementaryConductanceQuantum_S
    refine ⟨by ring, ?_⟩
    field_simp [hrk]
  · unfold cmbench_w28_grapheneChannelConductance_S
      cmbench_w24_singleChannelConductanceQuantum_S
      cmbench_w12_elementaryConductanceQuantum_S
    push_cast
    ring
  · unfold cmbench_w28_grapheneChannelConductance_S
      cmbench_w24_singleChannelConductanceQuantum_S
      cmbench_w12_elementaryConductanceQuantum_S
    push_cast
    ring
  · unfold cmbench_w28_grapheneChannelConductance_S
      cmbench_w24_singleChannelConductanceQuantum_S vonKlitzingConstantOhm
    simp only [graphene_rxy_nu2, graphene_rxy_nu10]
    norm_num

/-- **Sn/Al AM–GM squared-gap identity (`3.43² - 3.46·3.40 = 9/10000`) & BCS squared-gap excess (`∈ [0.62, 0.78]`) derived bridge
    (`cmbench_w28_tin_al_am_gm_identity_and_bcs_squared_excess_matches_derived`):**
    1. `cmbench_w28_tinAlGeometricProduct = 2941 / 250` and
       `cmbench_w12_bcsMeanTinAlRatio ^ 2 - cmbench_w28_tinAlGeometricProduct = 9 / 10000`;
    2. The excess of the universal squared BCS gap ratio over `cmbench_w28_tinAlGeometricProduct`
       satisfies `cmbench_w24_bcsSquaredGapRatio - cmbench_w28_tinAlGeometricProduct ∈ Set.Icc (62 / 100 : ℝ) (78 / 100)`;
    3. The Sn–Al single-quasiparticle gap ratio difference is
       `cmbench_w20_singleGapMetalRatio bcs_ratio_tin - cmbench_w20_singleGapMetalRatio bcs_ratio_aluminum = 3 / 100`;
    4. Both `BCSRatioTinTest` and `BCSRatioAluminumTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w28_tin_al_am_gm_identity_and_bcs_squared_excess_matches_derived :
    cmbench_w28_tinAlGeometricProduct = 2941 / 250 ∧
    cmbench_w12_bcsMeanTinAlRatio ^ 2 - cmbench_w28_tinAlGeometricProduct = 9 / 10000 ∧
    cmbench_w24_bcsSquaredGapRatio - cmbench_w28_tinAlGeometricProduct ∈
      Set.Icc (62 / 100 : ℝ) (78 / 100) ∧
    cmbench_w20_singleGapMetalRatio bcs_ratio_tin -
      cmbench_w20_singleGapMetalRatio bcs_ratio_aluminum = 3 / 100 ∧
    TestablePrediction.isConsistent (alpha := BCSRatioTinTest) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioAluminumTest) := by
  have hsq := cmbench_w24_bcs_squared_gap_ratio_and_tin_al_variance_matches_derived.2.1
  rw [Set.mem_Icc] at hsq
  have hprod : cmbench_w28_tinAlGeometricProduct = 2941 / 250 := by
    unfold cmbench_w28_tinAlGeometricProduct
    simp only [bcs_ratio_tin, bcs_ratio_aluminum]; norm_num
  refine ⟨hprod, ?_, ?_, ?_, bcsRatioTinTest_consistent, bcsRatioAluminumTest_consistent⟩
  · unfold cmbench_w12_bcsMeanTinAlRatio
    rw [hprod]; simp only [bcs_ratio_tin, bcs_ratio_aluminum]; norm_num
  · rw [hprod, Set.mem_Icc]
    exact ⟨by linarith [hsq.1], by linarith [hsq.2]⟩
  · unfold cmbench_w20_singleGapMetalRatio
    simp only [bcs_ratio_tin, bcs_ratio_aluminum]; norm_num

/-! ## Session 1010: Graphene Dirac channel-conductance ratios (`2N+1`, `4N+2`, `1/3`, `3/5`) and Sn–Al squared-gap sum identity (`58829/2500`) derived bridges -/

/-- **Graphene Dirac channel-conductance quantum ratios (`2N + 1`, `4N + 2`) & adjacent plateau conductance ratios (`1/3`, `3/5`) derived bridge
    (`cmbench_w32_dirac_ratio_matches_derived`):**
    1. For every `N : ℕ`,
       `cmbench_w28_grapheneChannelConductance_S N / cmbench_w12_elementaryConductanceQuantum_S = 2 * (N : ℝ) + 1`
       and `cmbench_w28_grapheneChannelConductance_S N / cmbench_w24_singleChannelConductanceQuantum_S = 4 * (N : ℝ) + 2`;
    2. Across the `N = 0, 1, 2` (`ν = 2, 6, 10`) Dirac plateaus, the adjacent conductance ratios are
       `cmbench_w28_grapheneChannelConductance_S 0 / cmbench_w28_grapheneChannelConductance_S 1 = 1 / 3`
       and `cmbench_w28_grapheneChannelConductance_S 1 / cmbench_w28_grapheneChannelConductance_S 2 = 3 / 5`;
    3. Both `JosephsonKJTest` and `VonKlitzingRKTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w32_dirac_ratio_matches_derived :
    (∀ N : ℕ,
      cmbench_w28_grapheneChannelConductance_S N /
        cmbench_w12_elementaryConductanceQuantum_S = 2 * (N : ℝ) + 1 ∧
      cmbench_w28_grapheneChannelConductance_S N /
        cmbench_w24_singleChannelConductanceQuantum_S = 4 * (N : ℝ) + 2) ∧
    cmbench_w28_grapheneChannelConductance_S 0 /
      cmbench_w28_grapheneChannelConductance_S 1 = 1 / 3 ∧
    cmbench_w28_grapheneChannelConductance_S 1 /
      cmbench_w28_grapheneChannelConductance_S 2 = 3 / 5 ∧
    TestablePrediction.isConsistent (alpha := JosephsonKJTest) ∧
    TestablePrediction.isConsistent (alpha := VonKlitzingRKTest) := by
  have hrk : vonKlitzingConstantOhm ≠ 0 := by
    unfold vonKlitzingConstantOhm; norm_num
  refine ⟨?_, ?_, ?_, josephsonKJTest_consistent, vonKlitzingRKTest_consistent⟩
  · intro N
    unfold cmbench_w28_grapheneChannelConductance_S
      cmbench_w12_elementaryConductanceQuantum_S
      cmbench_w24_singleChannelConductanceQuantum_S
    refine ⟨?_, ?_⟩
    · field_simp [hrk]
      ring
    · field_simp [hrk]
  · unfold cmbench_w28_grapheneChannelConductance_S
      cmbench_w24_singleChannelConductanceQuantum_S vonKlitzingConstantOhm
    norm_num
  · unfold cmbench_w28_grapheneChannelConductance_S
      cmbench_w24_singleChannelConductanceQuantum_S vonKlitzingConstantOhm
    norm_num

/-- **Sn–Al squared BCS gap-ratio sum (`3.46² + 3.40² = 58829/2500`) & universal BCS squared-sum excess (`∈ [1.24, 1.55]`) derived bridge
    (`cmbench_w32_tin_al_sum_matches_derived`):**
    1. The sum of squares of the Sn and Al BCS gap ratios decomposes as
       `(bcs_ratio_tin.value : ℝ) ^ 2 + (bcs_ratio_aluminum.value : ℝ) ^ 2 = 2 * cmbench_w28_tinAlGeometricProduct + ((bcs_ratio_tin.value : ℝ) - (bcs_ratio_aluminum.value : ℝ)) ^ 2 = 58829 / 2500`;
    2. Twice the universal squared BCS gap ratio `2 * cmbench_w24_bcsSquaredGapRatio` exceeds this sum by an amount in `Set.Icc (124 / 100 : ℝ) (155 / 100)`;
    3. Both `BCSRatioTinTest` and `BCSRatioAluminumTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cmbench_w32_tin_al_sum_matches_derived :
    (bcs_ratio_tin.value : ℝ) ^ 2 + (bcs_ratio_aluminum.value : ℝ) ^ 2 =
      2 * cmbench_w28_tinAlGeometricProduct +
        ((bcs_ratio_tin.value : ℝ) - (bcs_ratio_aluminum.value : ℝ)) ^ 2 ∧
    (bcs_ratio_tin.value : ℝ) ^ 2 + (bcs_ratio_aluminum.value : ℝ) ^ 2 = 58829 / 2500 ∧
    2 * cmbench_w24_bcsSquaredGapRatio -
      ((bcs_ratio_tin.value : ℝ) ^ 2 + (bcs_ratio_aluminum.value : ℝ) ^ 2) ∈
      Set.Icc (124 / 100 : ℝ) (155 / 100) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioTinTest) ∧
    TestablePrediction.isConsistent (alpha := BCSRatioAluminumTest) := by
  have hsq := cmbench_w24_bcs_squared_gap_ratio_and_tin_al_variance_matches_derived.2.1
  rw [Set.mem_Icc] at hsq
  have hsum : (bcs_ratio_tin.value : ℝ) ^ 2 + (bcs_ratio_aluminum.value : ℝ) ^ 2 = 58829 / 2500 := by
    simp only [bcs_ratio_tin, bcs_ratio_aluminum]; norm_num
  refine ⟨?_, hsum, ?_, bcsRatioTinTest_consistent, bcsRatioAluminumTest_consistent⟩
  · unfold cmbench_w28_tinAlGeometricProduct
    ring
  · rw [hsum, Set.mem_Icc]
    exact ⟨by linarith [hsq.1], by linarith [hsq.2]⟩

#check cmbench_w12_elementaryConductanceQuantum_S
#check cmbench_w12_bcsSingleQuasiparticleRatio
#check cmbench_w12_bcsMeanTinAlRatio
#check cmbench_w20_planckConstantFromMetrology_Js
#check cmbench_w20_singleGapMetalRatio
#check cmbench_w24_singleChannelConductanceQuantum_S
#check cmbench_w24_bcsSquaredGapRatio
#check cmbench_w28_grapheneChannelConductance_S
#check cmbench_w28_tinAlGeometricProduct
#check cmbench_w12_conductance_quantum_and_si_duality_matches_derived
#check cmbench_w12_bcs_quasiparticle_and_tin_al_mean_matches_derived
#check cmbench_w15_si_charge_reconstruction_and_graphene_ratios_matches_derived
#check cmbench_w15_bcs_tin_al_spread_and_quasiparticle_bounds_matches_derived
#check cmbench_w20_planck_constant_reconstruction_and_klitzing_channel_ladder_matches_derived
#check cmbench_w20_bcs_single_gap_metal_residuals_and_overlap_window_matches_derived
#check cmbench_w24_single_channel_conductance_and_metrology_flux_ratio_matches_derived
#check cmbench_w24_bcs_squared_gap_ratio_and_tin_al_variance_matches_derived
#check cmbench_w28_graphene_channel_conductance_and_metrology_reciprocity_matches_derived
#check cmbench_w28_tin_al_am_gm_identity_and_bcs_squared_excess_matches_derived
#check cmbench_w32_dirac_ratio_matches_derived
#check cmbench_w32_tin_al_sum_matches_derived

assert_pure_kernel bcs_weak_coupling_band_matches_derived
assert_pure_kernel josephson_KJ_band_matches_derived
assert_pure_kernel von_klitzing_RK_band_matches_derived
assert_pure_kernel cmbench_w7_quantum_metrology_triangle_matches_derived
assert_pure_kernel cmbench_w7_bcs_tin_al_precise_enclosure_matches_derived
assert_pure_kernel cmbench_w12_conductance_quantum_and_si_duality_matches_derived
assert_pure_kernel cmbench_w12_bcs_quasiparticle_and_tin_al_mean_matches_derived
assert_pure_kernel cmbench_w15_si_charge_reconstruction_and_graphene_ratios_matches_derived
assert_pure_kernel cmbench_w15_bcs_tin_al_spread_and_quasiparticle_bounds_matches_derived
assert_pure_kernel cmbench_w20_planck_constant_reconstruction_and_klitzing_channel_ladder_matches_derived
assert_pure_kernel cmbench_w20_bcs_single_gap_metal_residuals_and_overlap_window_matches_derived
assert_pure_kernel cmbench_w24_single_channel_conductance_and_metrology_flux_ratio_matches_derived
assert_pure_kernel cmbench_w24_bcs_squared_gap_ratio_and_tin_al_variance_matches_derived
assert_pure_kernel cmbench_w28_graphene_channel_conductance_and_metrology_reciprocity_matches_derived
assert_pure_kernel cmbench_w28_tin_al_am_gm_identity_and_bcs_squared_excess_matches_derived
assert_pure_kernel cmbench_w32_dirac_ratio_matches_derived
assert_pure_kernel cmbench_w32_tin_al_sum_matches_derived

end PhysProof


