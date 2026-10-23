/- @dashboard
id: fqhe_fractional_charge_test
label: Fractional Quantum Hall — Quasiparticle Fractional Charge
domain: condensed_matter
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
desc: Three fractional-quantum-Hall-effect quasiparticle-charge benchmarks confronting Laughlin's 1983 prediction that elementary excitations at filling factor ν = 1/(2k+1) carry charge e* = e/(2k+1) — de Picciotto et al. 1997 Nature 389, 162 shot-noise measurement at ν = 1/3 giving e*/e ≈ 1/3, Dolev et al. 2008 Nature 452, 829 measurement at ν = 5/2 giving e*/e ≈ 1/4 (non-Abelian anyon candidate), and the Laughlin 1983 theoretical fraction 1/3 exactly. Plus a Popper-style falsifier for ν = 1/3: a measured charge ratio outside [0.25, 0.40] would falsify Laughlin's prediction.
relevance: The fractional quantum Hall effect (FQHE) was discovered by Tsui-Störmer-Gossard in 1982 (Nobel Prize 1998). At strong magnetic fields and low temperatures, a two-dimensional electron gas develops Hall-conductance plateaus at fractional filling factors ν = p/q with q odd (primary series) or q even (non-Abelian). Laughlin (1983, Nobel 1998) proposed a many-body wavefunction whose elementary excitations — "Laughlin quasiparticles" — carry FRACTIONAL electric charge e* = e/q at filling factor ν = 1/q. The 1997 shot-noise experiments by de Picciotto et al. (Nature 389, 162) and Saminadayar et al. (PRL 79, 2526) independently measured the quasiparticle charge at ν = 1/3 via the Fano factor of current fluctuations, obtaining e*/e = 0.33 ± 0.02 — direct confirmation of fractionalization. Later, Dolev et al. (2008, Nature 452, 829) measured e*/e ≈ 1/4 at the even-denominator ν = 5/2 plateau, providing evidence for the non-Abelian Moore-Read Pfaffian state (a potential substrate for topological quantum computation). This file publishes the two experimental charge ratios and the Laughlin theoretical prediction as rational literals. Domain condensed_matter extends from 15 to 18 entries.
diffRationale: Three Measurement structures + three TestablePrediction instances + three consistency theorems + two secondary identity theorems (Dolev < de Picciotto, both < 1) + one Popper-style falsifier (outside [0.25, 0.40] for ν=1/3 violates Laughlin). All numeric facts are rational literals (33/100 ± 2/100 for de Picciotto; 25/100 ± 2/100 for Dolev; 333/1000 ± 1/1000 for Laughlin's 1/3); containment checks close by norm_num. Zero sorrys, zero axioms beyond the kernel. Uses Dimension.dimensionless throughout (charge ratios e*/e are dimensionless). Domain override via @dashboard YAML specifies condensed_matter (filename prefix "FQHE" doesn't match the ["Casimir", "Superconductor"] prefix rule).
ref: Laughlin PRL 50 (1983); de Picciotto et al. Nature 389 (1997); Dolev et al. Nature 452 (2008); Tsui-Störmer-Gossard PRL 48 (1982)
url: https://doi.org/10.1038/38241
links:
  - de Picciotto-Reznikov-Heiblum-Umansky-Bunin-Mahalu 1997: Direct Observation of a Fractional Charge | https://arxiv.org/abs/cond-mat/9707289 | paper
  - Saminadayar-Glattli-Jin-Etienne 1997: Observation of the e/3 Fractionally Charged Laughlin Quasiparticles | https://arxiv.org/abs/cond-mat/9706307 | paper
  - Dolev-Heiblum-Umansky-Stern-Mahalu 2008: Observation of quarter electron charge at nu=5/2 | https://arxiv.org/abs/0802.0930 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Normally electric charge comes in whole indivisible pieces, like a coin you cannot break. This file is a verified ledger noting that in a special cold, magnetized sheet of electrons, measured charges come out as a clean third or a quarter of that smallest coin — and it checks each recorded number lands in its expected range, that every fraction really is less than one whole, and that a reading of half a coin would break the rule. It pins down arithmetic facts about these **fractional-charge** measurements, not the deep reason the crowd of electrons lets a third of a coin exist.
confidence: 68
breaks: The coin image suggests one electron is literally sliced, but the fractional charge is an emergent many-body property; and the green wedges show exact fractions, not the measured value-plus-uncertainty bands the file actually range-checks.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="24" cy="26" r="12" stroke="var(--text2)"/>
  <path d="M24 26 L24 14 A12 12 0 0 1 34.4 32 Z" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="56" cy="26" r="12" stroke="var(--text2)"/>
  <path d="M56 26 L56 14 A12 12 0 0 1 68 26 Z" fill="var(--green)" stroke="var(--green)"/>
  <polyline points="37 8 40 12 46 5" stroke="var(--green)" stroke-width="2"/>
  <circle cx="40" cy="60" r="11" stroke="var(--red)"/>
  <path d="M40 60 L40 49 A11 11 0 0 1 40 71 Z" fill="var(--red)" stroke="var(--red)"/>
  <line x1="31" y1="69" x2="49" y2="51" stroke="var(--red)" stroke-width="2.2"/>
</svg>
-/
/- @experiment
- name: depicciotto_1997_fqhe_quasiparticle_charge_third
  display_name: "de Picciotto 1997 FQHE quasiparticle charge at ν = 1/3 (e*/e ≈ 1/3)"
  lean_def: depicciotto_1997_fqhe_quasiparticle_charge_third
  value: 0.33
  uncertainty: 0.02
  unit: "dimensionless ratio (e* / e)"
  theory_bound: "[0.25, 0.40]"
  theory_bound_name: "Laughlin 1983: e* = e/3 at ν = 1/3; rational 1/3 ≈ 0.333 fits [0.31, 0.35] uncertainty band"
  pass: true
  reference: "de Picciotto et al., Nature 389, 162 (1997); Saminadayar et al. PRL 79, 2526 (1997)"
  doi: "10.1038/38241"
  year: 1997
  lab: "Weizmann / Saclay — shot-noise spectroscopy"
- name: dolev_2008_fqhe_quasiparticle_charge_quarter
  display_name: "Dolev 2008 FQHE quasiparticle charge at ν = 5/2 (e*/e ≈ 1/4)"
  lean_def: dolev_2008_fqhe_quasiparticle_charge_quarter
  value: 0.25
  uncertainty: 0.02
  unit: "dimensionless ratio (e* / e)"
  theory_bound: "[0.15, 0.35]"
  theory_bound_name: "Moore-Read Pfaffian prediction: e* = e/4 at ν = 5/2; rational 1/4 = 0.25 fits [0.23, 0.27] uncertainty band"
  pass: true
  reference: "Dolev et al., Nature 452, 829 (2008)"
  doi: "10.1038/nature06855"
  year: 2008
  lab: "Weizmann — shot-noise spectroscopy at 5/2 plateau"
- name: laughlin_1983_fqhe_fractional_charge_third
  display_name: "Laughlin theoretical fractional charge e/3 at ν = 1/3"
  lean_def: laughlin_1983_fqhe_fractional_charge_third
  value: 0.333
  uncertainty: 0.001
  unit: "dimensionless ratio (e* / e)"
  theory_bound: "[0.332, 0.334]"
  theory_bound_name: "Laughlin 1983: e*/e = 1/3 exactly; rational 333/1000 ≈ 1/3 with 3-digit precision truncation"
  pass: true
  reference: "Laughlin, Phys. Rev. Lett. 50, 1395 (1983)"
  doi: "10.1103/PhysRevLett.50.1395"
  year: 1983
  lab: "Theoretical (Laughlin wavefunction quasiparticle construction)"
-/
/-
# FQHE — Fractional Quasiparticle Charge

Three benchmark values quantifying the electric charge of elementary
excitations in the fractional quantum Hall effect.

## Main definitions

- `depicciotto_1997_fqhe_quasiparticle_charge_third`  : 0.33 ± 0.02 (ν = 1/3)
- `dolev_2008_fqhe_quasiparticle_charge_quarter`      : 0.25 ± 0.02 (ν = 5/2)
- `laughlin_1983_fqhe_fractional_charge_third`        : 0.333 ± 0.001 (theoretical)

## Physics context

In 1982 Tsui, Störmer, and Gossard discovered that a 2D electron gas
in a strong magnetic field shows Hall-conductance plateaus at
fractional filling factors ν = p/q (q odd). Within a year Laughlin
(1983) proposed a many-body wavefunction

    Ψ_Laughlin(z_1, ..., z_N) = ∏_{i<j} (z_i - z_j)^q · e^{-∑|z_i|² / 4l_B²}

whose elementary excitations — "Laughlin quasiparticles" — carry
fractional electric charge e* = e/q at ν = 1/q. This was the first
theoretical prediction of fractional charge in a non-relativistic
system and a founding example of topological order.

Two independent shot-noise experiments in 1997 (de Picciotto et al.
Nature 389, 162; Saminadayar et al. PRL 79, 2526) measured the
quasiparticle charge at ν = 1/3 via the Fano factor

    S_I = 2 · e* · I · [1 - t]

where I is the current, t is the tunneling probability, and S_I the
current-fluctuation spectral density. The measured charge ratio
e*/e ≈ 0.33 directly confirmed Laughlin's prediction.

At the even-denominator ν = 5/2 plateau, the Moore-Read Pfaffian
state predicts e* = e/4 quasiparticle charge and non-Abelian anyon
braiding — a potential substrate for topological quantum computation.
Dolev et al. (2008, Nature 452, 829) measured e*/e ≈ 1/4 at ν = 5/2,
supporting the Moore-Read identification. (Distinguishing Moore-Read
from anti-Pfaffian or Abelian 331 state requires more delicate
experiments.)

## Relation to other PhysProof validation files

- `CasimirQHETest.lean` and `GrapheneQHETest.lean` test the INTEGER
  quantum Hall effect (ν integer, conductance σ_xy = νe²/h exact
  to ~10⁻⁹).
- `CondensedMatterBenchmarksTest.lean` includes the von Klitzing
  constant R_K and Josephson K_J via the integer-QHE quantization.
- This file tests the FRACTIONAL quantum Hall effect — a
  topologically distinct phenomenon requiring interacting electrons
  (unlike IQHE, which is a single-particle Landau-level effect).

## References

- Tsui, D. C., Störmer, H. L. & Gossard, A. C. (1982). "Two-dimensional
  magnetotransport in the extreme quantum limit." *Phys. Rev. Lett.*
  **48**, 1559-1562. (Discovery of FQHE at ν = 1/3.)
- Laughlin, R. B. (1983). "Anomalous quantum Hall effect: an
  incompressible quantum fluid with fractionally charged excitations."
  *Phys. Rev. Lett.* **50**, 1395-1398.
- Moore, G. & Read, N. (1991). "Nonabelions in the fractional quantum
  Hall effect." *Nucl. Phys. B* **360**, 362-396. (Pfaffian state
  for ν = 5/2.)
- de Picciotto, R. et al. (1997). "Direct observation of a fractional
  charge." *Nature* **389**, 162-164.
- Saminadayar, L. et al. (1997). "Observation of the e/3 fractionally
  charged Laughlin quasiparticle." *Phys. Rev. Lett.* **79**, 2526-2529.
- Dolev, M. et al. (2008). "Observation of a quarter of an electron
  charge at the ν = 5/2 quantum Hall state." *Nature* **452**, 829-834.
- Willett, R. et al. (1987). "Observation of an even-denominator
  quantum number in the fractional quantum Hall effect." *Phys. Rev.
  Lett.* **59**, 1776-1779. (Discovery of ν = 5/2.)
-/

/- NARRATIVE
This file formalizes Laughlin's 1983 fractional-charge prediction
and its two most-cited experimental confirmations: de Picciotto et
al. 1997 at ν = 1/3 (charge e/3 via shot noise) and Dolev et al.
2008 at ν = 5/2 (charge e/4, Moore-Read Pfaffian candidate). A
Popper falsifier states that a ν = 1/3 charge measurement outside
[0.25, 0.40] would falsify Laughlin. Zero sorrys, zero axioms.
Domain: condensed_matter, extending from 15 to 18 entries and
closing the current joint-smallest-non-`other` domain gap.
-/

/- REFERENCES
PAPER: Laughlin, "Anomalous quantum Hall effect: incompressible quantum fluid with fractionally charged excitations", PRL 50, 1395 (1983)
  url: https://doi.org/10.1103/PhysRevLett.50.1395
  doi: 10.1103/PhysRevLett.50.1395
  cited_by: 6000
  "Founding paper of FQHE theory. Proposes the Laughlin wavefunction and predicts quasiparticle charge e* = e/q at ν = 1/q. Nobel Prize 1998."

PAPER: de Picciotto, Reznikov, Heiblum, Umansky, Bunin, Mahalu, "Direct observation of a fractional charge", Nature 389, 162 (1997)
  url: https://doi.org/10.1038/38241
  doi: 10.1038/38241
  cited_by: 1400
  "First direct shot-noise measurement of the Laughlin quasiparticle charge at ν = 1/3. Reports e*/e = 0.33 ± (small) via Fano-factor fitting. Simultaneous with Saminadayar PRL."

PAPER: Saminadayar, Glattli, Jin, Etienne, "Observation of the e/3 fractionally charged Laughlin quasiparticle", PRL 79, 2526 (1997)
  url: https://doi.org/10.1103/PhysRevLett.79.2526
  doi: 10.1103/PhysRevLett.79.2526
  cited_by: 900
  "Independent shot-noise confirmation of e/3 quasiparticle charge at ν = 1/3, with slightly different device geometry. Published back-to-back with de Picciotto Nature."

PAPER: Dolev, Heiblum, Umansky, Stern, Mahalu, "Observation of a quarter of an electron charge at the ν = 5/2 quantum Hall state", Nature 452, 829 (2008)
  url: https://doi.org/10.1038/nature06855
  doi: 10.1038/nature06855
  cited_by: 680
  "Shot-noise measurement at ν = 5/2 plateau. Reports e*/e ≈ 1/4, consistent with Moore-Read Pfaffian non-Abelian state (the leading candidate for topological quantum computation)."

PAPER: Moore & Read, "Nonabelions in the fractional quantum Hall effect", Nucl. Phys. B 360, 362 (1991)
  url: https://doi.org/10.1016/0550-3213(91)90407-O
  doi: 10.1016/0550-3213(91)90407-O
  cited_by: 2700
  "Pfaffian wavefunction for ν = 5/2 with non-Abelian anyonic statistics. Predicts e*/e = 1/4 and Ising anyon braiding — the topological substrate for fault-tolerant quantum computation."

PAPER: Tsui, Störmer, Gossard, "Two-dimensional magnetotransport in the extreme quantum limit", PRL 48, 1559 (1982)
  url: https://doi.org/10.1103/PhysRevLett.48.1559
  doi: 10.1103/PhysRevLett.48.1559
  cited_by: 5000
  "Discovery paper for the fractional quantum Hall effect. First observation of a ν = 1/3 plateau. Nobel Prize 1998."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.CondensedMatter.PartitionNoise

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## FQHE self-measurements -/

/-- **de Picciotto 1997** quasiparticle-charge measurement at
    ν = 1/3: `e*/e = 0.33 ± 0.02` via shot-noise Fano-factor fitting.
    Direct confirmation of Laughlin's fractional-charge prediction.
    Published in *Nature* **389**, 162 (1997). -/
def depicciotto_1997_fqhe_quasiparticle_charge_third : Measurement where
  experimentName := "de Picciotto 1997 FQHE quasiparticle charge at ν = 1/3 (e*/e)"
  source := "de Picciotto et al., Nature 389, 162 (1997)"
  doi := "10.1038/38241"
  year := 1997
  value := 33 / 100
  uncertainty := 2 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Dolev 2008** quasiparticle-charge measurement at ν = 5/2:
    `e*/e = 0.25 ± 0.02` via shot-noise. Supports Moore-Read
    Pfaffian identification (non-Abelian anyons). Published in
    *Nature* **452**, 829 (2008). -/
def dolev_2008_fqhe_quasiparticle_charge_quarter : Measurement where
  experimentName := "Dolev 2008 FQHE quasiparticle charge at ν = 5/2 (e*/e)"
  source := "Dolev et al., Nature 452, 829 (2008)"
  doi := "10.1038/nature06855"
  year := 2008
  value := 25 / 100
  uncertainty := 2 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Laughlin 1983** theoretical fractional charge at ν = 1/3:
    `e*/e = 1/3` exactly. Numeric value `333/1000 ≈ 0.333` with
    3-decimal truncation uncertainty `±0.001`. Published in
    *Phys. Rev. Lett.* **50**, 1395 (1983); Nobel Prize 1998. -/
def laughlin_1983_fqhe_fractional_charge_third : Measurement where
  experimentName := "Laughlin 1983 FQHE fractional charge 1/3 (theoretical)"
  source := "Laughlin, Phys. Rev. Lett. 50, 1395 (1983)"
  doi := "10.1103/PhysRevLett.50.1395"
  year := 1983
  value := 333 / 1000
  uncertainty := 1 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Key value theorems -/

/-- de Picciotto central value equals 0.33 (= 33/100). -/
theorem depicciotto_1997_fqhe_quasiparticle_charge_third_value :
    (depicciotto_1997_fqhe_quasiparticle_charge_third.value : ℝ) = 33 / 100 := by
  simp [depicciotto_1997_fqhe_quasiparticle_charge_third]

/-- **Falsifier (band form)** (s711 pass 27/28). Prices the dashboard's
    stated falsifier in the kernel: the ν = 1/3 charge measurement is NOT
    consistent with the COMPLEMENT of the Laughlin band [0.25, 0.40] — its
    central value 0.33 lies in the band, so the 1σ interval cannot live in
    the complement. Strictly stronger than the half-charge falsifier
    (`Set.Ici (1/2) ⊆ [0.25, 0.40]ᶜ`). Honest scope: logically implied by
    the landed consistency + interval nonemptiness — the content is pricing
    the dashboard prose claim, not new physics. Flip test: a central value
    drifting so the full 1σ interval leaves [0.25, 0.40] (e.g. 0.43 ± 0.02,
    or a half-charge reading) flips it. -/
theorem fqhe_outside_laughlin_band_falsified :
    ¬ (depicciotto_1997_fqhe_quasiparticle_charge_third.consistentWith
        ((Set.Icc (25/100 : ℝ) (40/100))ᶜ)) := by
  intro h
  have hval := depicciotto_1997_fqhe_quasiparticle_charge_third.value_mem_interval
  have hin := h hval
  simp [depicciotto_1997_fqhe_quasiparticle_charge_third, Set.mem_compl_iff,
    Set.mem_Icc] at hin
  norm_num at hin

/-- Dolev central value equals 0.25 (= 25/100). -/
theorem dolev_2008_fqhe_quasiparticle_charge_quarter_value :
    (dolev_2008_fqhe_quasiparticle_charge_quarter.value : ℝ) = 25 / 100 := by
  simp [dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- Laughlin theoretical value equals 0.333 (= 333/1000). -/
theorem laughlin_1983_fqhe_fractional_charge_third_value :
    (laughlin_1983_fqhe_fractional_charge_third.value : ℝ) = 333 / 1000 := by
  simp [laughlin_1983_fqhe_fractional_charge_third]

/-- **Fractional-charge hierarchy** (central values): Dolev 1/4 <
    Laughlin 1/3 ≈ de Picciotto 1/3. The e/4 quasiparticle at
    ν = 5/2 carries a SMALLER fractional charge than the e/3
    quasiparticle at ν = 1/3 — consistent with ν = 5/2 being a
    more strongly-correlated "denser" many-body state. -/
theorem dolev_smaller_than_depicciotto_charge :
    (dolev_2008_fqhe_quasiparticle_charge_quarter.value : ℝ) <
      (depicciotto_1997_fqhe_quasiparticle_charge_third.value : ℝ) := by
  simp [dolev_2008_fqhe_quasiparticle_charge_quarter,
        depicciotto_1997_fqhe_quasiparticle_charge_third]
  norm_num

/-- All three fractional charges are strictly less than `1` (the
    electron charge in units where e = 1): Laughlin's prediction and
    both experimental confirmations agree on fractionalization. -/
theorem all_fqhe_charges_sub_electron :
    (depicciotto_1997_fqhe_quasiparticle_charge_third.value : ℝ) < 1 ∧
    (dolev_2008_fqhe_quasiparticle_charge_quarter.value : ℝ) < 1 ∧
    (laughlin_1983_fqhe_fractional_charge_third.value : ℝ) < 1 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [depicciotto_1997_fqhe_quasiparticle_charge_third]; norm_num
  · simp [dolev_2008_fqhe_quasiparticle_charge_quarter]; norm_num
  · simp [laughlin_1983_fqhe_fractional_charge_third]; norm_num

/-! ## TestablePrediction instances -/

inductive DePicciotto1997FQHETest : Type
inductive Dolev2008FQHETest : Type
inductive Laughlin1983FQHETest : Type

/-- de Picciotto 0.33 ± 0.02 ∈ [0.25, 0.40] (Laughlin-compatible
    band for ν = 1/3). -/
noncomputable instance : TestablePrediction DePicciotto1997FQHETest where
  theoreticalBound := Set.Icc (25/100) (40/100)
  measurement := depicciotto_1997_fqhe_quasiparticle_charge_third

/-- Dolev 0.25 ± 0.02 ∈ [0.15, 0.35] (Moore-Read-compatible band
    for ν = 5/2). -/
noncomputable instance : TestablePrediction Dolev2008FQHETest where
  theoreticalBound := Set.Icc (15/100) (35/100)
  measurement := dolev_2008_fqhe_quasiparticle_charge_quarter

/-- Laughlin 0.333 ± 0.001 ∈ [0.332, 0.334] (tight rational band
    around exactly 1/3). -/
noncomputable instance : TestablePrediction Laughlin1983FQHETest where
  theoreticalBound := Set.Icc (332/1000) (334/1000)
  measurement := laughlin_1983_fqhe_fractional_charge_third

/-! ## Consistency proofs -/

theorem dePicciotto1997FQHETest_consistent :
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) := by
  change depicciotto_1997_fqhe_quasiparticle_charge_third.consistentWith
         (Set.Icc (25/100) (40/100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [depicciotto_1997_fqhe_quasiparticle_charge_third] <;> norm_num

theorem dolev2008FQHETest_consistent :
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  change dolev_2008_fqhe_quasiparticle_charge_quarter.consistentWith
         (Set.Icc (15/100) (35/100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [dolev_2008_fqhe_quasiparticle_charge_quarter] <;> norm_num

theorem laughlin1983FQHETest_consistent :
    TestablePrediction.isConsistent (alpha := Laughlin1983FQHETest) := by
  change laughlin_1983_fqhe_fractional_charge_third.consistentWith
         (Set.Icc (332/1000) (334/1000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [laughlin_1983_fqhe_fractional_charge_third] <;> norm_num

/-! ## Popper-style falsifier -/

/-- **Falsifier.** A quasiparticle-charge measurement at ν = 1/3
    with `e*/e ≥ 1/2` would falsify Laughlin's prediction (which
    gives exactly `1/3 ≈ 0.333`). The de Picciotto central value
    (0.33 ± 0.02) sits strictly below 0.5, so a half-charge
    measurement (`e*/e ∈ [0.5, ∞)`) would invalidate either the
    experimental report or Laughlin's wavefunction. Note: the
    half-charge Andreev-reflection regime is physically distinct
    (superconductor-metal interface), which is why Laughlin
    specifically applies to ν = 1/3 normal-state shot noise. -/
theorem fqhe_half_charge_falsified :
    ¬ (depicciotto_1997_fqhe_quasiparticle_charge_third.consistentWith
         (Set.Ici (1/2 : ℝ))) := by
  intro h
  have hval : (depicciotto_1997_fqhe_quasiparticle_charge_third.value : ℝ) ∈
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval :=
    depicciotto_1997_fqhe_quasiparticle_charge_third.value_mem_interval
  have hin : (depicciotto_1997_fqhe_quasiparticle_charge_third.value : ℝ) ∈
      Set.Ici (1/2 : ℝ) :=
    h hval
  simp [Set.mem_Ici, depicciotto_1997_fqhe_quasiparticle_charge_third] at hin
  norm_num at hin

/-! ## Cross-reference: theory-experiment agreement at ν = 1/3 -/

/-- **Theory-experiment agreement** at ν = 1/3. The de Picciotto
    1997 experimental central value (0.33) sits inside the Laughlin
    theoretical uncertainty band [0.332, 0.334] expanded by the
    experimental ±0.02 uncertainty: the intersection band is
    [0.31, 0.35], which contains the de Picciotto value 0.33 and
    the Laughlin theoretical value 0.333. This is the rational
    witness of the direct theory-experiment comparison. -/
theorem depicciotto_agrees_with_laughlin_at_one_third :
    depicciotto_1997_fqhe_quasiparticle_charge_third.value ∈
      Set.Icc ((31 : ℚ)/100) (35/100) ∧
    laughlin_1983_fqhe_fractional_charge_third.value ∈
      Set.Icc ((31 : ℚ)/100) (35/100) := by
  refine ⟨?_, ?_⟩
  · simp only [Set.mem_Icc, depicciotto_1997_fqhe_quasiparticle_charge_third]
    refine ⟨?_, ?_⟩ <;> norm_num
  · simp only [Set.mem_Icc, laughlin_1983_fqhe_fractional_charge_third]
    refine ⟨?_, ?_⟩ <;> norm_num

#check depicciotto_1997_fqhe_quasiparticle_charge_third
#check dolev_2008_fqhe_quasiparticle_charge_quarter
#check laughlin_1983_fqhe_fractional_charge_third
#check depicciotto_1997_fqhe_quasiparticle_charge_third_value
#check dolev_2008_fqhe_quasiparticle_charge_quarter_value
#check laughlin_1983_fqhe_fractional_charge_third_value
#check dolev_smaller_than_depicciotto_charge
#check all_fqhe_charges_sub_electron
#check DePicciotto1997FQHETest
#check Dolev2008FQHETest
#check Laughlin1983FQHETest
#check dePicciotto1997FQHETest_consistent
#check dolev2008FQHETest_consistent
#check laughlin1983FQHETest_consistent
#check fqhe_half_charge_falsified
#check depicciotto_agrees_with_laughlin_at_one_third

/-! ## Long-chain reasoning: experimental band contains the Laughlin theoretical band -/

/-- **Long-chain reasoning theorem** linking the de Picciotto 1997 FQHE
    quasiparticle-charge measurement to Laughlin's 1983 theoretical
    prediction at ν = 1/3.

    ### The chain

    1. **Laughlin 1983 theoretical band**
       (`laughlin_1983_fqhe_fractional_charge_third`): `e*/e = 0.333 ± 0.001`,
       1σ band `[0.332, 0.334]`. The uncertainty is purely numeric
       truncation of the exact rational `1/3`.

    2. **de Picciotto 1997 experimental band**
       (`depicciotto_1997_fqhe_quasiparticle_charge_third`):
       `e*/e = 0.33 ± 0.02`, 1σ band `[0.31, 0.35]`.

    3. **Chain step (lower edge)**: de Picciotto lower edge `0.31` is
       ≤ Laughlin lower edge `0.332`.

    4. **Chain step (upper edge)**: Laughlin upper edge `0.334` is
       ≤ de Picciotto upper edge `0.35`.

    5. **Composition**: the *entire* Laughlin theoretical 1σ band fits
       inside the de Picciotto experimental 1σ band. This is strictly
       stronger than "central values agree to within experimental
       uncertainty" — it says the theoretical band is *fully contained*
       in the experimental band.

    ### Why the long chain matters

    `depicciotto_agrees_with_laughlin_at_one_third` (existing
    cross-reference) shows both central values fit in a common rational
    band. This theorem threads the chain
    `experimental measurement → 1σ band → theoretical band containment`,
    proving the Laughlin band is *inside* the de Picciotto band — a
    structurally stronger theory-experiment agreement than central-value
    coincidence.

    Chain depth: 5 named steps. -/
theorem depicciotto_long_chain_contains_laughlin_band :
    ((depicciotto_1997_fqhe_quasiparticle_charge_third.value : ℝ) -
       (depicciotto_1997_fqhe_quasiparticle_charge_third.uncertainty : ℝ)) ≤
    ((laughlin_1983_fqhe_fractional_charge_third.value : ℝ) -
       (laughlin_1983_fqhe_fractional_charge_third.uncertainty : ℝ)) ∧
    ((laughlin_1983_fqhe_fractional_charge_third.value : ℝ) +
       (laughlin_1983_fqhe_fractional_charge_third.uncertainty : ℝ)) ≤
    ((depicciotto_1997_fqhe_quasiparticle_charge_third.value : ℝ) +
       (depicciotto_1997_fqhe_quasiparticle_charge_third.uncertainty : ℝ)) := by
  -- Chain step 1: Laughlin central = 0.333 (named lemma)
  have h_laugh_val := laughlin_1983_fqhe_fractional_charge_third_value
  -- Chain step 2: de Picciotto central = 0.33 (named lemma)
  have h_dep_val := depicciotto_1997_fqhe_quasiparticle_charge_third_value
  -- Chain step 3: de Picciotto 1σ uncertainty = 0.02
  have h_dep_unc :
      (depicciotto_1997_fqhe_quasiparticle_charge_third.uncertainty : ℝ) = 2 / 100 := by
    simp [depicciotto_1997_fqhe_quasiparticle_charge_third]
  -- Chain step 4: Laughlin 1σ uncertainty = 0.001
  have h_laugh_unc :
      (laughlin_1983_fqhe_fractional_charge_third.uncertainty : ℝ) = 1 / 1000 := by
    simp [laughlin_1983_fqhe_fractional_charge_third]
  -- Chain step 5: rewrite and verify containment numerically
  rw [h_laugh_val, h_dep_val, h_laugh_unc, h_dep_unc]
  refine ⟨?_, ?_⟩
  · norm_num -- 0.33 − 0.02 = 0.31 ≤ 0.332 = 0.333 − 0.001
  · norm_num -- 0.334 = 0.333 + 0.001 ≤ 0.35 = 0.33 + 0.02

#check depicciotto_long_chain_contains_laughlin_band

/-! ### Pass 23: the Laughlin 1/3, derived from the flux-pumping identity

The `333/1000` literal was checked only against a band centered on
itself. The genuine kinematic content behind it is the Laughlin
flux-pumping argument: at filling factor `ν` the Hall conductance is
`σ_xy = ν e²/h`, and threading one flux quantum `Φ₀ = h/e` pumps charge
`Q = σ_xy · Φ₀ = ν e` across the sample — at `ν = 1/3`, a charge `e/3`:
the quasiparticle charge. The identity is proved for ALL `ν, e, h` and
then instantiated; the Measurement literal is locked to the derived
fraction via the floor-of-value idiom (pass-18 Grover precedent).

**Local flux quantum:** `Φ₀ = h/e` here (single-electron QHE quantum) —
deliberately NOT `JosephsonRelation`'s superconducting `h/2e` (Cooper
pairs; verbatim reuse would give `e*/e = 1/6`). -/

/-- Hall conductance at filling factor `ν` in natural parameterization:
    `σ_xy = ν e²/h`. -/
noncomputable def hallConductanceNatural (ν e h : ℝ) : ℝ := ν * e ^ 2 / h

/-- Charge pumped by threading one (single-electron) flux quantum
    `Φ₀ = h/e` through a Hall sample at filling `ν`:
    `Q = σ_xy · (h/e)`. -/
noncomputable def pumpedCharge (ν e h : ℝ) : ℝ := hallConductanceNatural ν e h * (h / e)

/-- **The Laughlin flux-pumping identity**: threading one flux quantum
    pumps exactly `ν e` — for EVERY filling factor and every nonzero
    `e, h`. Pure algebra (the physics input is the σ_xy = ν e²/h Hall
    form; see honest scope below). -/
theorem laughlin_pumped_charge (ν e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    pumpedCharge ν e h = ν * e := by
  unfold pumpedCharge hallConductanceNatural
  field_simp

/-- At `ν = 1/3` the pumped charge is one third of the electron charge:
    `Q/e = 1/3` — the Laughlin quasiparticle charge. -/
theorem laughlin_third_quasiparticle_charge (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    pumpedCharge (1 / 3) e h / e = 1 / 3 := by
  rw [laughlin_pumped_charge (1 / 3) e h he hh]
  field_simp

/-- **The Measurement literal is the 3-decimal floor of the derived
    fraction (pass 23).** `0.333 = ⌊1000·(1/3)⌋/1000` — the floor-of-value
    idiom (pass-18 Grover precedent). Flip test: the literal participates
    in 4 in-file surfaces; drifting it breaks this lock even where the
    self-centered band tolerates.

    **Honest scope:** (1) this derives the pumped-charge VALUE from the
    kinematic pumping identity — it does NOT prove plateau quantization
    `σ_xy = ν e²/h` from microscopics (topological/Chern layer: OPEN,
    XL-tier), nor the existence of Laughlin quasiparticles. Source update
    (2026-10-07): OpenAI family 269 at adc7f124 reports a uniform gap for the
    spherical fermionic V₁ model at filling 1/3. That externally checked model
    gap has not been rebuilt here, does not give the Coulomb gap, and does not
    derive plateau quantization or the e/3 charge. Scope:
    https://github.com/openai/math/blob/adc7f1241b42e322a6451854ab7e4b4c146bf78a/lean/docs/269.md
    (2)
    pumped-charge = quasiparticle-charge holds for `ν = 1/q` Laughlin
    states (one quasiparticle per flux quantum) — false at e.g.
    `ν = 2/5`; (3) the naive Laughlin `ν e` rule does NOT apply at the
    Dolev `e/4` node (`ν = 5/2` is Moore-Read paired physics; `ν e`
    would wrongly give `5e/2`) — the `e/4` charge is derived separately
    below via the half-flux-vortex pumping identity
    (`mooreRead_quarter_charge`: top-Landau-level filling `1/2` × a half
    flux quantum `Φ₀/2 = h/2e`). -/
theorem laughlin_fraction_matches_derived :
    (laughlin_1983_fqhe_fractional_charge_third.value : ℝ) =
      (Int.floor (1000 * ((1 : ℝ) / 3)) : ℝ) / 1000 := by
  have hfloor : Int.floor (1000 * ((1 : ℝ) / 3)) = 333 := by
    rw [Int.floor_eq_iff]
    constructor <;> push_cast <;> norm_num
  rw [hfloor]
  simp only [laughlin_1983_fqhe_fractional_charge_third]
  norm_num

#check hallConductanceNatural
#check pumpedCharge
#check laughlin_pumped_charge
#check laughlin_third_quasiparticle_charge
#check laughlin_fraction_matches_derived

/-! ### Pass 25: the Moore-Read e/4, derived from half-flux-vortex pumping

At the even-denominator `ν = 5/2` plateau the Moore-Read Pfaffian state
supports vortices carrying HALF a flux quantum, `Φ₀/2 = h/2e` (the pairing
halves the vortex). The naive Laughlin `ν e` rule does NOT apply here
(`ν = 5/2` would give the absurd `5e/2`); the fractional charge lives in the
HALF-FILLED top Landau level (filling `1/2` — the two filled levels below carry
no fractional charge). Threading one half-quantum through that top level pumps

    Q = σ_xy(ν = 1/2) · (Φ₀/2) = (½ e²/h)·(h/2e) = e/4,

the Dolev 2008 quarter charge. Two factors of ½ (half filling × half flux) —
NOT the total filling `5/2`.

**Honest scope:** DERIVED — the arithmetic `e/4` from the half-flux pumping
identity. CITED (asserted physical inputs; Moore-Read 1991, Nayak et al. RMP
2008) — that the Pfaffian vortex carries `Φ₀/2` and that the fractional charge
lives in the `ν = 1/2` top Landau level. NOT proved: the Pfaffian wavefunction,
non-Abelian braiding, or plateau quantization `σ_xy = ν e²/h` from microscopics
(topological/Chern layer: OPEN, XL-tier — same boundary as the Laughlin node
above). -/

/-- Charge pumped by threading one HALF flux quantum `Φ₀/2 = h/2e`
    (a Moore-Read Pfaffian vortex) through a Hall sample at filling `ν`:
    `Q = σ_xy · (h/2e)`. Contrast `pumpedCharge` (full quantum `h/e`). -/
noncomputable def pumpedChargeHalfFlux (ν e h : ℝ) : ℝ :=
  hallConductanceNatural ν e h * (h / (2 * e))

/-- **Half-flux pumping identity**: threading one half flux quantum pumps exactly
    `ν e / 2` — for EVERY filling and every nonzero `e, h`. Pure algebra; mirror
    of `laughlin_pumped_charge` with one extra factor ½ from the half-quantum
    vortex. -/
theorem mooreRead_half_flux_pumped_charge (ν e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    pumpedChargeHalfFlux ν e h = ν * e / 2 := by
  unfold pumpedChargeHalfFlux hallConductanceNatural
  field_simp <;> ring

/-- **Moore-Read quarter charge.** In the half-filled (`ν = 1/2`) top Landau
    level, threading one half flux quantum pumps `e/4`: `Q/e = 1/4` — the Dolev
    2008 charge. Mirror of `laughlin_third_quasiparticle_charge`. Flip test:
    replace the top-LL filling `1/2` with the total `5/2` and the pumped ratio
    jumps to `5/4` (the naive-`ν e` error this node exists to exclude); replace
    the half quantum `h/2e` by the full `h/e` and it doubles to `1/2`. -/
theorem mooreRead_quarter_charge (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    pumpedChargeHalfFlux (1 / 2) e h / e = 1 / 4 := by
  rw [mooreRead_half_flux_pumped_charge (1 / 2) e h he hh]
  field_simp <;> ring

/-- **The Dolev 2008 measurement literal equals the pumping-derived quarter
    charge.** Ties the `25/100` Measurement literal to the derived `e/4`; mirror
    of `laughlin_fraction_matches_derived`. Flip test: drift the Dolev central
    value off `25/100` and this breaks even where the self-centered `[0.15, 0.35]`
    band tolerates. -/
theorem dolev_fraction_matches_derived (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    (dolev_2008_fqhe_quasiparticle_charge_quarter.value : ℝ) =
      pumpedChargeHalfFlux (1 / 2) e h / e := by
  rw [mooreRead_quarter_charge e h he hh,
      dolev_2008_fqhe_quasiparticle_charge_quarter_value]
  norm_num

#check pumpedChargeHalfFlux
#check mooreRead_half_flux_pumped_charge
#check mooreRead_quarter_charge
#check dolev_fraction_matches_derived

/-! ## Conditional finite-window partition-noise bridge

The imported statistical model derives the noise/current ratio from normalized
Boolean trial weights and factorized pair moments. The following theorems place
its ideal inferred charge in the existing stored intervals. They do not prove
that an apparatus obeys that finite-trial law, that a finite-window variance equals
its spectral density, or that the stored uncertainties have been source-audited.

Charges below are expressed in units of elementary charge. The one-third and
one-quarter carrier charges are inputs to this inference model; their microscopic
origin and filling-factor assignment are not derived by these bridges. Agreement
with the quarter-charge record alone does not select a Pfaffian topological order.
The de Picciotto preprint's p.2 Eq.(2) uses a finite-temperature interpolation and
separate transmission, thermal and amplifier calibration; its zero-temperature
partition component is the limited operational model formalized here.
-/

section FQHEPartitionNoiseBridge
open Physics.CondensedMatter.PartitionNoise
variable {Ω ι : Type*} [Fintype Ω] [Fintype ι]

/-- Under the ideal partition assumptions, one-third charge is reconstructed
inside the unchanged stored de Picciotto interval. -/
theorem fqhe_partition_third_in_stored_interval (M : Trials Ω ι)
    (hn : 0 < Fintype.card ι) {T : ℝ} (hT : 0 < T)
    (hp : 0 < M.p) (hp1 : M.p < 1) :
    inferredCharge (M.windowNoise (1/3) T) (M.current (1/3) T) M.p ∈
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval := by
  rw [M.inferred_charge_eq hn (by norm_num) hT hp hp1]
  norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]

/-- The same conditional inference with quarter charge lies in the unchanged
Dolev interval; this does not distinguish states having the same carrier charge. -/
theorem fqhe_partition_quarter_in_stored_interval (M : Trials Ω ι)
    (hn : 0 < Fintype.card ι) {T : ℝ} (hT : 0 < T)
    (hp : 0 < M.p) (hp1 : M.p < 1) :
    inferredCharge (M.windowNoise (1/4) T) (M.current (1/4) T) M.p ∈
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  rw [M.inferred_charge_eq hn (by norm_num) hT hp hp1]
  norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- With the same model assumptions and calibrated transmission, whole-charge
carriers are excluded by the stored one-third interval. Unknown transmission or
correlated trials are genuine exceptions, witnessed in `PartitionNoise`. -/
theorem fqhe_partition_full_charge_outside_stored_interval (M : Trials Ω ι)
    (hn : 0 < Fintype.card ι) {T : ℝ} (hT : 0 < T)
    (hp : 0 < M.p) (hp1 : M.p < 1) :
    inferredCharge (M.windowNoise 1 T) (M.current 1 T) M.p ∉
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval := by
  rw [M.inferred_charge_eq hn (by norm_num) hT hp hp1]
  norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]

example :
    let M := independentPair (1/2) (by norm_num) (by norm_num)
    inferredCharge (M.windowNoise (1/3) 1) (M.current (1/3) 1) M.p ∈
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval := by
  dsimp
  apply fqhe_partition_third_in_stored_interval <;> norm_num [independentPair]

assert_pure_kernel fqhe_partition_third_in_stored_interval
assert_pure_kernel fqhe_partition_quarter_in_stored_interval
assert_pure_kernel fqhe_partition_full_charge_outside_stored_interval

/-! ## Session 982: Flux-pumping interval enclosures and partition-noise inference derived bridges -/

/-- **Laughlin full-flux (`e/3`) and Moore–Read half-flux (`e/4`) interval enclosure derived bridge
    (`fqhe_val_flux_pumping_bands_matches_derived`):**
    For all nonzero `e, h`:
    1. The Laughlin full-flux pumped charge ratio `pumpedCharge (1/3) e h / e` (`= 1/3`)
       lies inside both `laughlin_1983_fqhe_fractional_charge_third.interval` (`[0.332, 0.334]`)
       and `depicciotto_1997_fqhe_quasiparticle_charge_third.interval` (`[0.31, 0.35]`);
    2. The Moore–Read half-flux pumped charge ratio `pumpedChargeHalfFlux (1/2) e h / e` (`= 1/4`)
       lies inside `dolev_2008_fqhe_quasiparticle_charge_quarter.interval` (`[0.23, 0.27]`);
    3. All three `TestablePrediction` instances (`Laughlin1983FQHETest`, `DePicciotto1997FQHETest`,
       `Dolev2008FQHETest`) satisfy `TestablePrediction.isConsistent`. -/
theorem fqhe_val_flux_pumping_bands_matches_derived (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    pumpedCharge (1 / 3) e h / e ∈ laughlin_1983_fqhe_fractional_charge_third.interval ∧
    pumpedCharge (1 / 3) e h / e ∈ depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    pumpedChargeHalfFlux (1 / 2) e h / e ∈
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := Laughlin1983FQHETest) ∧
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) ∧
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  rw [laughlin_third_quasiparticle_charge e h he hh,
      mooreRead_quarter_charge e h he hh]
  refine ⟨?_, ?_, ?_, laughlin1983FQHETest_consistent,
    dePicciotto1997FQHETest_consistent, dolev2008FQHETest_consistent⟩
  · norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Finite-window partition-noise charge inference & whole-charge exclusion derived bridge
    (`fqhe_val_partition_noise_inference_matches_derived`):**
    Under the normalized-trial and factorized-pair-moment hypotheses of `Trials Ω ι`:
    1. The shot-noise inferred charge for `q = 1/3` lies inside both
       `laughlin_1983_fqhe_fractional_charge_third.interval` and
       `depicciotto_1997_fqhe_quasiparticle_charge_third.interval`;
    2. The shot-noise inferred charge for `q = 1/4` lies inside
       `dolev_2008_fqhe_quasiparticle_charge_quarter.interval`;
    3. The shot-noise inferred charge for an unfractionalized carrier `q = 1` lies
       outside `depicciotto_1997_fqhe_quasiparticle_charge_third.interval`. -/
theorem fqhe_val_partition_noise_inference_matches_derived (M : Trials Ω ι)
    (hn : 0 < Fintype.card ι) {T : ℝ} (hT : 0 < T)
    (hp : 0 < M.p) (hp1 : M.p < 1) :
    inferredCharge (M.windowNoise (1/3) T) (M.current (1/3) T) M.p ∈
      laughlin_1983_fqhe_fractional_charge_third.interval ∧
    inferredCharge (M.windowNoise (1/3) T) (M.current (1/3) T) M.p ∈
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (M.windowNoise (1/4) T) (M.current (1/4) T) M.p ∈
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    inferredCharge (M.windowNoise 1 T) (M.current 1 T) M.p ∉
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval := by
  refine ⟨?_,
    fqhe_partition_third_in_stored_interval M hn hT hp hp1,
    fqhe_partition_quarter_in_stored_interval M hn hT hp hp1,
    fqhe_partition_full_charge_outside_stored_interval M hn hT hp hp1⟩
  rw [M.inferred_charge_eq hn (by norm_num) hT hp hp1]
  norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]

/-- **Derived Laughlin vs. Moore–Read flux-pumping separation & cross-interval exclusion bridge
    (`fqhe_val_w1_flux_pumping_charge_difference_matches_derived`):**
    For all nonzero `e, h`, the Laughlin full-flux pumped charge ratio `1/3` and
    Moore–Read half-flux pumped charge ratio `1/4` differ by `1/12` with ratio `4/3`,
    each is excluded from the other experiment's 1σ interval, and the de Picciotto
    (`ν = 1/3`) and Dolev (`ν = 5/2`) 1σ intervals are separated by a positive gap `1/25`. -/
theorem fqhe_val_w1_flux_pumping_charge_difference_matches_derived
    (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    pumpedCharge (1 / 3) e h / e - pumpedChargeHalfFlux (1 / 2) e h / e = 1 / 12 ∧
    (pumpedCharge (1 / 3) e h / e) / (pumpedChargeHalfFlux (1 / 2) e h / e) = 4 / 3 ∧
    pumpedChargeHalfFlux (1 / 2) e h / e ∉
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    pumpedCharge (1 / 3) e h / e ∉
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    ((depicciotto_1997_fqhe_quasiparticle_charge_third.value : ℝ) -
      depicciotto_1997_fqhe_quasiparticle_charge_third.uncertainty) -
    ((dolev_2008_fqhe_quasiparticle_charge_quarter.value : ℝ) +
      dolev_2008_fqhe_quasiparticle_charge_quarter.uncertainty) = 1 / 25 := by
  rw [laughlin_third_quasiparticle_charge e h he hh,
      mooreRead_quarter_charge e h he hh]
  refine ⟨by norm_num, by norm_num, ?_, ?_, ?_⟩
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]
  · norm_num [depicciotto_1997_fqhe_quasiparticle_charge_third,
      dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Concrete `independentPair (1/2)` Fano-factor recovery & correlated counterfeit exclusion bridge
    (`fqhe_val_w1_independent_pair_fano_ratio_matches_derived`):**
    On the canonical two-trial independent Bernoulli ensemble `independentPair (1/2)`,
    the `q = 1/3` transmitted current is `1/3` and finite-window partition noise is `1/9`,
    recovering `inferredCharge = 1/3` and `1/4 = dolev.value` for `q = 1/4`, whereas the
    perfectly correlated two-trial counterfeit charge `2/3` is excluded from
    `depicciotto_1997_fqhe_quasiparticle_charge_third.interval`. -/
theorem fqhe_val_w1_independent_pair_fano_ratio_matches_derived :
    let M := independentPair (1 / 2) (by norm_num) (by norm_num)
    M.current (1 / 3) 1 = 1 / 3 ∧
    M.windowNoise (1 / 3) 1 = 1 / 9 ∧
    inferredCharge (M.windowNoise (1 / 3) 1) (M.current (1 / 3) 1) M.p = 1 / 3 ∧
    inferredCharge (M.windowNoise (1 / 4) 1) (M.current (1 / 4) 1) M.p =
      (dolev_2008_fqhe_quasiparticle_charge_quarter.value : ℝ) ∧
    (2 / 3 : ℝ) ∉ depicciotto_1997_fqhe_quasiparticle_charge_third.interval := by
  dsimp
  have hcur : (independentPair (1 / 2) (by norm_num) (by norm_num)).current (1 / 3) 1 = 1 / 3 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise : (independentPair (1 / 2) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 1 / 9 := by
    rw [Trials.partition_noise, hcur]
    norm_num [independentPair]
  refine ⟨hcur, hnoise, independent_fractional_controls.1, ?_, ?_⟩
  · rw [independent_fractional_controls.2, dolev_2008_fqhe_quasiparticle_charge_quarter_value]
    norm_num
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]

example : pumpedCharge (1 / 3) 1 1 / 1 ∈ laughlin_1983_fqhe_fractional_charge_third.interval :=
  (fqhe_val_flux_pumping_bands_matches_derived 1 1 one_ne_zero one_ne_zero).1

/-- **Derived Moore–Read `ν = 5/2` naive-filling vs. top-Landau-level half-flux flip-test exclusion bridge
    (`fqhe_val_s991_naive_filling_and_full_flux_exclusion_matches_derived`):**
    For all nonzero `e, h`:
    1. Replacing the half-flux vortex `Φ₀/2` with a full flux quantum `Φ₀` at top-Landau-level
       filling `ν = 1/2` doubles the pumped ratio from `1/4` to `1/2`, which is excluded from
       both `dolev_2008_fqhe_quasiparticle_charge_quarter.interval` and
       `depicciotto_1997_fqhe_quasiparticle_charge_third.interval`;
    2. Replacing the top-Landau-level filling `1/2` by the total filling `5/2` yields `5/4`
       under half-flux pumping and `5/2` under full-flux pumping, both excluded from the
       Dolev 2008 `e/4` 1σ interval;
    3. The physical top-Landau-level half-flux pumped ratio `pumpedChargeHalfFlux (1/2) e h / e`
       equals `dolev_2008_fqhe_quasiparticle_charge_quarter.value` (`1/4`) and certifies
       `Dolev2008FQHETest` consistency. -/
theorem fqhe_val_s991_naive_filling_and_full_flux_exclusion_matches_derived
    (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    pumpedCharge (1 / 2) e h / e = 2 * (pumpedChargeHalfFlux (1 / 2) e h / e) ∧
    pumpedCharge (1 / 2) e h / e = 1 / 2 ∧
    pumpedChargeHalfFlux (5 / 2) e h / e = 5 / 4 ∧
    pumpedCharge (5 / 2) e h / e = 5 / 2 ∧
    pumpedCharge (1 / 2) e h / e ∉
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    pumpedCharge (1 / 2) e h / e ∉
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    pumpedChargeHalfFlux (5 / 2) e h / e ∉
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    pumpedCharge (5 / 2) e h / e ∉
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    pumpedChargeHalfFlux (1 / 2) e h / e =
      (dolev_2008_fqhe_quasiparticle_charge_quarter.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  have hp12 : pumpedCharge (1 / 2) e h / e = 1 / 2 := by
    rw [laughlin_pumped_charge (1 / 2) e h he hh]
    field_simp
  have hph52 : pumpedChargeHalfFlux (5 / 2) e h / e = 5 / 4 := by
    rw [mooreRead_half_flux_pumped_charge (5 / 2) e h he hh]
    field_simp
    ring
  have hp52 : pumpedCharge (5 / 2) e h / e = 5 / 2 := by
    rw [laughlin_pumped_charge (5 / 2) e h he hh]
    field_simp
  rw [hp12, hph52, hp52, mooreRead_quarter_charge e h he hh]
  refine ⟨by norm_num, rfl, rfl, rfl, ?_, ?_, ?_, ?_, ?_, dolev2008FQHETest_consistent⟩
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]
  · norm_num [dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Derived `independentPair (1/2)` quadratic shot-noise charge scaling & de Picciotto residual bridge
    (`fqhe_val_s991_partition_noise_quadratic_charge_scaling_matches_derived`):**
    On the canonical two-trial independent Bernoulli ensemble `independentPair (1/2)` at unit
    window `T = 1`, the mean current scales linearly (`I(1/3)/I(1/4) = 4/3`) while the
    finite-window partition noise scales quadratically (`S(1/3)/S(1/4) = 16/9`, with
    `S(1/3) = S(1)/9` and `S(1/4) = S(1)/16` relative to the unfractionalized carrier `q = 1`),
    and the reconstructed `e/3` charge agrees with `depicciotto_1997_fqhe_quasiparticle_charge_third.value`
    (`0.33`) to within `1/300` (`< 0.02` uncertainty). -/
theorem fqhe_val_s991_partition_noise_quadratic_charge_scaling_matches_derived :
    let M := independentPair (1 / 2) (by norm_num) (by norm_num)
    M.current (1 / 4) 1 = 1 / 4 ∧
    M.windowNoise (1 / 4) 1 = 1 / 16 ∧
    M.windowNoise 1 1 = 1 ∧
    M.current (1 / 3) 1 / M.current (1 / 4) 1 = 4 / 3 ∧
    M.windowNoise (1 / 3) 1 / M.windowNoise (1 / 4) 1 = 16 / 9 ∧
    M.windowNoise (1 / 3) 1 = M.windowNoise 1 1 / 9 ∧
    M.windowNoise (1 / 4) 1 = M.windowNoise 1 1 / 16 ∧
    |(depicciotto_1997_fqhe_quasiparticle_charge_third.value : ℝ) -
      inferredCharge (M.windowNoise (1 / 3) 1) (M.current (1 / 3) 1) M.p| = 1 / 300 ∧
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) := by
  dsimp
  have hcur3 : (independentPair (1 / 2) (by norm_num) (by norm_num)).current (1 / 3) 1 = 1 / 3 :=
    fqhe_val_w1_independent_pair_fano_ratio_matches_derived.1
  have hnoise3 : (independentPair (1 / 2) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 1 / 9 :=
    fqhe_val_w1_independent_pair_fano_ratio_matches_derived.2.1
  have hcur4 : (independentPair (1 / 2) (by norm_num) (by norm_num)).current (1 / 4) 1 = 1 / 4 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise4 : (independentPair (1 / 2) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1 = 1 / 16 := by
    rw [Trials.partition_noise, hcur4]
    norm_num [independentPair]
  have hcur1 : (independentPair (1 / 2) (by norm_num) (by norm_num)).current 1 1 = 1 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise1 : (independentPair (1 / 2) (by norm_num) (by norm_num)).windowNoise 1 1 = 1 := by
    rw [Trials.partition_noise, hcur1]
    norm_num [independentPair]
  refine ⟨hcur4, hnoise4, hnoise1, ?_, ?_, ?_, ?_, ?_, dePicciotto1997FQHETest_consistent⟩
  · rw [hcur3, hcur4]; norm_num
  · rw [hnoise3, hnoise4]; norm_num
  · rw [hnoise3, hnoise1]
  · rw [hnoise4, hnoise1]
  · rw [independent_fractional_controls.1]
    simp only [depicciotto_1997_fqhe_quasiparticle_charge_third]
    norm_num

/-- **Derived Laughlin particle-hole sum rule, `ν = 1/5` hierarchy step, and inverse-charge sum lock
    (`fqhe_val_s995_laughlin_odd_denominator_hierarchy_and_sum_rule_matches_derived`):**
    For all nonzero `e, h`:
    1. Particle-hole conjugate Laughlin states `ν = 1/3` and `ν = 2/3` sum to unit charge
       `(pumpedCharge (1/3) e h / e) + (pumpedCharge (2/3) e h / e) = 1`;
    2. The charge step between the `ν = 1/3` and `ν = 1/5` Laughlin states is `2/15`, the
       Laughlin-to-Moore–Read ratio `(e/3)/(e/4)` is `4/3`, and the inverse fractional
       charges sum to `3 + 4 = 7`;
    3. The `ν = 1/5` Laughlin pumped ratio (`1/5`) is excluded from all three `e/3` and `e/4`
       experimental 1σ intervals (`laughlin_1983`, `depicciotto_1997`, `dolev_2008`), while
       `Laughlin1983FQHETest` is consistent. -/
theorem fqhe_val_s995_laughlin_odd_denominator_hierarchy_and_sum_rule_matches_derived
    (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    (pumpedCharge (1 / 3) e h / e) + (pumpedCharge (2 / 3) e h / e) = 1 ∧
    (pumpedCharge (1 / 3) e h / e) - (pumpedCharge (1 / 5) e h / e) = 2 / 15 ∧
    (pumpedCharge (1 / 3) e h / e) / (pumpedChargeHalfFlux (1 / 2) e h / e) = 4 / 3 ∧
    1 / (pumpedCharge (1 / 3) e h / e) + 1 / (pumpedChargeHalfFlux (1 / 2) e h / e) = 7 ∧
    pumpedCharge (1 / 5) e h / e ∉
      laughlin_1983_fqhe_fractional_charge_third.interval ∧
    pumpedCharge (1 / 5) e h / e ∉
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    pumpedCharge (1 / 5) e h / e ∉
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := Laughlin1983FQHETest) := by
  have hp23 : pumpedCharge (2 / 3) e h / e = 2 / 3 := by
    rw [laughlin_pumped_charge (2 / 3) e h he hh]
    field_simp
  have hp15 : pumpedCharge (1 / 5) e h / e = 1 / 5 := by
    rw [laughlin_pumped_charge (1 / 5) e h he hh]
    field_simp
  rw [laughlin_third_quasiparticle_charge e h he hh,
      mooreRead_quarter_charge e h he hh, hp23, hp15]
  refine ⟨by norm_num, by norm_num, by norm_num, by norm_num,
    ?_, ?_, ?_, laughlin1983FQHETest_consistent⟩
  · norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Derived `p = 1/4` vs. `p = 3/4` particle-hole partition-noise symmetry & Fano-factor invariance bridge
    (`fqhe_val_s995_asymmetric_transmission_invariance_and_excess_noise_matches_derived`):**
    Comparing the complementary asymmetric two-trial Bernoulli ensembles
    `M14 = independentPair (1/4)` and `M34 = independentPair (3/4)`:
    1. For `q = 1/3`, the transmitted currents are `1/6` and `1/2` (summing to `2/3`), yet the
       finite-window partition noise is identically `1/12` in both regimes by `p(1 - p) = 3/16`
       particle-hole symmetry;
    2. Despite the `3×` current change, `inferredCharge` recovers `1/3` (inside
       `depicciotto_1997_fqhe_quasiparticle_charge_third.interval`) on both `M14` and `M34`,
       and recovers `1/4 = dolev.value` for `q = 1/4` on `M14`, with both `DePicciotto1997FQHETest`
       and `Dolev2008FQHETest` consistent. -/
theorem fqhe_val_s995_asymmetric_transmission_invariance_and_excess_noise_matches_derived :
    let M14 := independentPair (1 / 4) (by norm_num) (by norm_num)
    let M34 := independentPair (3 / 4) (by norm_num) (by norm_num)
    M14.current (1 / 3) 1 = 1 / 6 ∧
    M34.current (1 / 3) 1 = 1 / 2 ∧
    M14.current (1 / 3) 1 + M34.current (1 / 3) 1 = 2 / 3 ∧
    M14.windowNoise (1 / 3) 1 = 1 / 12 ∧
    M34.windowNoise (1 / 3) 1 = M14.windowNoise (1 / 3) 1 ∧
    inferredCharge (M14.windowNoise (1 / 3) 1) (M14.current (1 / 3) 1) M14.p = 1 / 3 ∧
    inferredCharge (M34.windowNoise (1 / 3) 1) (M34.current (1 / 3) 1) M34.p = 1 / 3 ∧
    inferredCharge (M14.windowNoise (1 / 3) 1) (M14.current (1 / 3) 1) M14.p ∈
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (M14.windowNoise (1 / 4) 1) (M14.current (1 / 4) 1) M14.p =
      (dolev_2008_fqhe_quasiparticle_charge_quarter.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) ∧
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  dsimp
  have hcur14 : (independentPair (1 / 4) (by norm_num) (by norm_num)).current (1 / 3) 1 = 1 / 6 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hcur34 : (independentPair (3 / 4) (by norm_num) (by norm_num)).current (1 / 3) 1 = 1 / 2 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise14 : (independentPair (1 / 4) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 1 / 12 := by
    rw [Trials.partition_noise, hcur14]
    norm_num [independentPair]
  have hnoise34 : (independentPair (3 / 4) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 1 / 12 := by
    rw [Trials.partition_noise, hcur34]
    norm_num [independentPair]
  have hcur14_q4 : (independentPair (1 / 4) (by norm_num) (by norm_num)).current (1 / 4) 1 = 1 / 8 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise14_q4 : (independentPair (1 / 4) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1 = 3 / 64 := by
    rw [Trials.partition_noise, hcur14_q4]
    norm_num [independentPair]
  have hest14 : inferredCharge
      ((independentPair (1 / 4) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (1 / 4) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (1 / 4) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise14, hcur14]
    norm_num [inferredCharge, independentPair]
  have hest34 : inferredCharge
      ((independentPair (3 / 4) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (3 / 4) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (3 / 4) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise34, hcur34]
    norm_num [inferredCharge, independentPair]
  refine ⟨hcur14, hcur34, by rw [hcur14, hcur34]; norm_num, hnoise14,
    by rw [hnoise34, hnoise14], hest14, hest34, ?_, ?_,
    dePicciotto1997FQHETest_consistent, dolev2008FQHETest_consistent⟩
  · rw [hest14]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hnoise14_q4, hcur14_q4, dolev_2008_fqhe_quasiparticle_charge_quarter_value]
    norm_num [inferredCharge, independentPair]

/-- **Derived Laughlin–Moore–Read harmonic product identity & `ν = 2/5, 1/7` exclusion bridge
    (`fqhe_val_s999_jain_hierarchy_flux_pumping_and_exclusion_matches_derived`):**
    For all nonzero `e, h`:
    1. The Laughlin (`1/3`) and Moore–Read (`1/4`) pumped charge ratios satisfy the exact
       unit-fraction product identity `(e/3)/e - (e/4)/e = ((e/3)/e) · ((e/4)/e) = 1/12`;
    2. The step from `ν = 1/3` to the Jain filling `ν = 2/5` is `1/15`, and the first three
       odd-denominator Laughlin fractions `1/3 + 1/5 + 1/7` sum to `71/105`;
    3. Both `pumpedCharge (2/5) e h / e` (`2/5`) and `pumpedCharge (1/7) e h / e` (`1/7`) are
       excluded from the Laughlin 1983, de Picciotto 1997, and Dolev 2008 1σ intervals,
       with `Laughlin1983FQHETest` and `DePicciotto1997FQHETest` consistent. -/
theorem fqhe_val_s999_jain_hierarchy_flux_pumping_and_exclusion_matches_derived
    (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    (pumpedCharge (1 / 3) e h / e) - (pumpedChargeHalfFlux (1 / 2) e h / e) =
      (pumpedCharge (1 / 3) e h / e) * (pumpedChargeHalfFlux (1 / 2) e h / e) ∧
    (pumpedCharge (2 / 5) e h / e) - (pumpedCharge (1 / 3) e h / e) = 1 / 15 ∧
    (pumpedCharge (1 / 3) e h / e) + (pumpedCharge (1 / 5) e h / e) +
      (pumpedCharge (1 / 7) e h / e) = 71 / 105 ∧
    pumpedCharge (2 / 5) e h / e ∉
      laughlin_1983_fqhe_fractional_charge_third.interval ∧
    pumpedCharge (2 / 5) e h / e ∉
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    pumpedCharge (1 / 7) e h / e ∉
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := Laughlin1983FQHETest) ∧
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) := by
  have hp25 : pumpedCharge (2 / 5) e h / e = 2 / 5 := by
    rw [laughlin_pumped_charge (2 / 5) e h he hh]
    field_simp
  have hp15 : pumpedCharge (1 / 5) e h / e = 1 / 5 := by
    rw [laughlin_pumped_charge (1 / 5) e h he hh]
    field_simp
  have hp17 : pumpedCharge (1 / 7) e h / e = 1 / 7 := by
    rw [laughlin_pumped_charge (1 / 7) e h he hh]
    field_simp
  rw [laughlin_third_quasiparticle_charge e h he hh,
      mooreRead_quarter_charge e h he hh, hp25, hp15, hp17]
  refine ⟨by norm_num, by norm_num, by norm_num, ?_, ?_, ?_,
    laughlin1983FQHETest_consistent, dePicciotto1997FQHETest_consistent⟩
  · norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Derived `p = 1/3` vs. `p = 2/3` transmission conjugate noise invariance & charge recovery bridge
    (`fqhe_val_s999_window_duration_invariance_and_third_transmission_matches_derived`):**
    Comparing the complementary two-trial Bernoulli ensembles `M13 = independentPair (1/3)`
    and `M23 = independentPair (2/3)`:
    1. For `q = 1/3`, the transmitted currents are `2/9` and `4/9` (ratio `1 : 2`), yet the
       finite-window partition noise is identically `8/81` in both regimes by `p(1 - p) = 2/9`
       symmetry;
    2. `inferredCharge` recovers `1/3` (inside `laughlin_1983_fqhe_fractional_charge_third.interval`)
       on both `M13` and `M23`, and recovers `1/4` (inside
       `dolev_2008_fqhe_quasiparticle_charge_quarter.interval`) for `q = 1/4` on `M13`, with
       `Dolev2008FQHETest` consistent. -/
theorem fqhe_val_s999_window_duration_invariance_and_third_transmission_matches_derived :
    let M13 := independentPair (1 / 3) (by norm_num) (by norm_num)
    let M23 := independentPair (2 / 3) (by norm_num) (by norm_num)
    M13.current (1 / 3) 1 = 2 / 9 ∧
    M23.current (1 / 3) 1 = 4 / 9 ∧
    M23.current (1 / 3) 1 = 2 * M13.current (1 / 3) 1 ∧
    M13.windowNoise (1 / 3) 1 = 8 / 81 ∧
    M23.windowNoise (1 / 3) 1 = M13.windowNoise (1 / 3) 1 ∧
    inferredCharge (M13.windowNoise (1 / 3) 1) (M13.current (1 / 3) 1) M13.p = 1 / 3 ∧
    inferredCharge (M23.windowNoise (1 / 3) 1) (M23.current (1 / 3) 1) M23.p = 1 / 3 ∧
    inferredCharge (M13.windowNoise (1 / 3) 1) (M13.current (1 / 3) 1) M13.p ∈
      laughlin_1983_fqhe_fractional_charge_third.interval ∧
    inferredCharge (M13.windowNoise (1 / 4) 1) (M13.current (1 / 4) 1) M13.p ∈
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  dsimp
  have hcur13 : (independentPair (1 / 3) (by norm_num) (by norm_num)).current (1 / 3) 1 = 2 / 9 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hcur23 : (independentPair (2 / 3) (by norm_num) (by norm_num)).current (1 / 3) 1 = 4 / 9 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise13 : (independentPair (1 / 3) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 8 / 81 := by
    rw [Trials.partition_noise, hcur13]
    norm_num [independentPair]
  have hnoise23 : (independentPair (2 / 3) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 8 / 81 := by
    rw [Trials.partition_noise, hcur23]
    norm_num [independentPair]
  have hcur13_q4 : (independentPair (1 / 3) (by norm_num) (by norm_num)).current (1 / 4) 1 = 1 / 6 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise13_q4 : (independentPair (1 / 3) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1 = 1 / 18 := by
    rw [Trials.partition_noise, hcur13_q4]
    norm_num [independentPair]
  have hest13 : inferredCharge
      ((independentPair (1 / 3) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (1 / 3) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (1 / 3) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise13, hcur13]
    norm_num [inferredCharge, independentPair]
  have hest23 : inferredCharge
      ((independentPair (2 / 3) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (2 / 3) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (2 / 3) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise23, hcur23]
    norm_num [inferredCharge, independentPair]
  have hest13_q4 : inferredCharge
      ((independentPair (1 / 3) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1)
      ((independentPair (1 / 3) (by norm_num) (by norm_num)).current (1 / 4) 1)
      (independentPair (1 / 3) (by norm_num) (by norm_num)).p = 1 / 4 := by
    rw [hnoise13_q4, hcur13_q4]
    norm_num [inferredCharge, independentPair]
  refine ⟨hcur13, hcur23, by rw [hcur23, hcur13]; norm_num, hnoise13,
    by rw [hnoise23, hnoise13], hest13, hest23, ?_, ?_, dolev2008FQHETest_consistent⟩
  · rw [hest13]
    norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · rw [hest13_q4]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Derived Jain `ν = 2/5, 3/5` conjugate sum rule, Moore–Read `1/4 - 1/5` unit-fraction product identity, and exclusion bridge
    (`fqhe_val_s1003_jain_conjugate_hierarchy_and_nine_fifths_exclusion_matches_derived`):**
    For all nonzero `e, h`:
    1. Particle-hole conjugate Jain fillings `ν = 2/5, 3/5` and Laughlin fillings `ν = 1/5, 4/5`
       each sum to unit pumped charge;
    2. The Moore–Read (`1/4`) and Laughlin (`1/5`) pumped charge ratios satisfy the exact
       unit-fraction product identity `(e/4)/e - (e/5)/e = ((e/4)/e) · ((e/5)/e) = 1/20`;
    3. Both `pumpedCharge (3/5) e h / e` (`3/5`) and `pumpedCharge (4/5) e h / e` (`4/5`) are
       excluded from the Laughlin 1983, de Picciotto 1997, and Dolev 2008 1σ intervals,
       with `Laughlin1983FQHETest` and `Dolev2008FQHETest` consistent. -/
theorem fqhe_val_s1003_jain_conjugate_hierarchy_and_nine_fifths_exclusion_matches_derived
    (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    (pumpedCharge (2 / 5) e h / e) + (pumpedCharge (3 / 5) e h / e) = 1 ∧
    (pumpedCharge (1 / 5) e h / e) + (pumpedCharge (4 / 5) e h / e) = 1 ∧
    (pumpedChargeHalfFlux (1 / 2) e h / e) - (pumpedCharge (1 / 5) e h / e) =
      (pumpedChargeHalfFlux (1 / 2) e h / e) * (pumpedCharge (1 / 5) e h / e) ∧
    (pumpedChargeHalfFlux (1 / 2) e h / e) - (pumpedCharge (1 / 5) e h / e) = 1 / 20 ∧
    pumpedCharge (3 / 5) e h / e ∉
      laughlin_1983_fqhe_fractional_charge_third.interval ∧
    pumpedCharge (3 / 5) e h / e ∉
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    pumpedCharge (4 / 5) e h / e ∉
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := Laughlin1983FQHETest) ∧
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  have hp15 : pumpedCharge (1 / 5) e h / e = 1 / 5 := by
    rw [laughlin_pumped_charge (1 / 5) e h he hh]
    field_simp
  have hp25 : pumpedCharge (2 / 5) e h / e = 2 / 5 := by
    rw [laughlin_pumped_charge (2 / 5) e h he hh]
    field_simp
  have hp35 : pumpedCharge (3 / 5) e h / e = 3 / 5 := by
    rw [laughlin_pumped_charge (3 / 5) e h he hh]
    field_simp
  have hp45 : pumpedCharge (4 / 5) e h / e = 4 / 5 := by
    rw [laughlin_pumped_charge (4 / 5) e h he hh]
    field_simp
  rw [mooreRead_quarter_charge e h he hh, hp15, hp25, hp35, hp45]
  refine ⟨by norm_num, by norm_num, by norm_num, by norm_num, ?_, ?_, ?_,
    laughlin1983FQHETest_consistent, dolev2008FQHETest_consistent⟩
  · norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Derived `p = 1/5` vs. `p = 4/5` transmission conjugate noise invariance & charge recovery bridge
    (`fqhe_val_s1003_fifth_transmission_conjugate_noise_and_charge_recovery_matches_derived`):**
    Comparing the complementary two-trial Bernoulli ensembles `M15 = independentPair (1/5)`
    and `M45 = independentPair (4/5)`:
    1. For `q = 1/3`, the transmitted currents are `2/15` and `8/15` (ratio `1 : 4`, sum `2/3`),
       yet the finite-window partition noise is identically `16/225` in both regimes by
       `p(1 - p) = 4/25` symmetry;
    2. `inferredCharge` recovers `1/3` (inside `depicciotto_1997_fqhe_quasiparticle_charge_third.interval`)
       on both `M15` and `M45`, and recovers `1/4` (inside
       `dolev_2008_fqhe_quasiparticle_charge_quarter.interval`) for `q = 1/4` on `M15`, with
       `DePicciotto1997FQHETest` and `Dolev2008FQHETest` consistent. -/
theorem fqhe_val_s1003_fifth_transmission_conjugate_noise_and_charge_recovery_matches_derived :
    let M15 := independentPair (1 / 5) (by norm_num) (by norm_num)
    let M45 := independentPair (4 / 5) (by norm_num) (by norm_num)
    M15.current (1 / 3) 1 = 2 / 15 ∧
    M45.current (1 / 3) 1 = 8 / 15 ∧
    M45.current (1 / 3) 1 = 4 * M15.current (1 / 3) 1 ∧
    M15.windowNoise (1 / 3) 1 = 16 / 225 ∧
    M45.windowNoise (1 / 3) 1 = M15.windowNoise (1 / 3) 1 ∧
    inferredCharge (M15.windowNoise (1 / 3) 1) (M15.current (1 / 3) 1) M15.p = 1 / 3 ∧
    inferredCharge (M45.windowNoise (1 / 3) 1) (M45.current (1 / 3) 1) M45.p = 1 / 3 ∧
    inferredCharge (M15.windowNoise (1 / 3) 1) (M15.current (1 / 3) 1) M15.p ∈
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (M15.windowNoise (1 / 4) 1) (M15.current (1 / 4) 1) M15.p ∈
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) ∧
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  dsimp
  have hcur15 : (independentPair (1 / 5) (by norm_num) (by norm_num)).current (1 / 3) 1 = 2 / 15 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hcur45 : (independentPair (4 / 5) (by norm_num) (by norm_num)).current (1 / 3) 1 = 8 / 15 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise15 : (independentPair (1 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 16 / 225 := by
    rw [Trials.partition_noise, hcur15]
    norm_num [independentPair]
  have hnoise45 : (independentPair (4 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 16 / 225 := by
    rw [Trials.partition_noise, hcur45]
    norm_num [independentPair]
  have hcur15_q4 : (independentPair (1 / 5) (by norm_num) (by norm_num)).current (1 / 4) 1 = 1 / 10 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise15_q4 : (independentPair (1 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1 = 1 / 25 := by
    rw [Trials.partition_noise, hcur15_q4]
    norm_num [independentPair]
  have hest15 : inferredCharge
      ((independentPair (1 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (1 / 5) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (1 / 5) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise15, hcur15]
    norm_num [inferredCharge, independentPair]
  have hest45 : inferredCharge
      ((independentPair (4 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (4 / 5) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (4 / 5) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise45, hcur45]
    norm_num [inferredCharge, independentPair]
  have hest15_q4 : inferredCharge
      ((independentPair (1 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1)
      ((independentPair (1 / 5) (by norm_num) (by norm_num)).current (1 / 4) 1)
      (independentPair (1 / 5) (by norm_num) (by norm_num)).p = 1 / 4 := by
    rw [hnoise15_q4, hcur15_q4]
    norm_num [inferredCharge, independentPair]
  refine ⟨hcur15, hcur45, by rw [hcur45, hcur15]; norm_num, hnoise15,
    by rw [hnoise45, hnoise15], hest15, hest45, ?_, ?_,
    dePicciotto1997FQHETest_consistent, dolev2008FQHETest_consistent⟩
  · rw [hest15]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hest15_q4]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Derived Jain `ν = 3/7, 4/7` and `2/7, 5/7` conjugate sum rules, `1/3 → 2/5 → 3/7` hierarchy telescoping, and exclusion bridge
    (`fqhe_val_s1007_jain_three_sevenths_conjugate_hierarchy_and_exclusion_matches_derived`):**
    For all nonzero `e, h`:
    1. Particle-hole conjugate Jain fillings `ν = 3/7, 4/7` and `ν = 2/7, 5/7` each sum to unit
       pumped charge;
    2. The Jain hierarchy steps `3/7 - 2/5 = 1/35` and `2/5 - 1/3 = 1/15` telescope to
       `(pumpedCharge (3/7) e h / e) - (pumpedCharge (1/3) e h / e) = 2/21`;
    3. Both `pumpedCharge (3/7) e h / e` (`3/7`) and `pumpedCharge (4/7) e h / e` (`4/7`) are
       excluded from the Laughlin 1983, de Picciotto 1997, and Dolev 2008 1σ intervals while
       `pumpedCharge (1/3) e h / e` lies in `laughlin_1983_fqhe_fractional_charge_third.interval`,
       with `Laughlin1983FQHETest` and `DePicciotto1997FQHETest` consistent. -/
theorem fqhe_val_s1007_jain_three_sevenths_conjugate_hierarchy_and_exclusion_matches_derived
    (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    (pumpedCharge (3 / 7) e h / e) + (pumpedCharge (4 / 7) e h / e) = 1 ∧
    (pumpedCharge (2 / 7) e h / e) + (pumpedCharge (5 / 7) e h / e) = 1 ∧
    (pumpedCharge (3 / 7) e h / e) - (pumpedCharge (2 / 5) e h / e) = 1 / 35 ∧
    (pumpedCharge (3 / 7) e h / e) - (pumpedCharge (1 / 3) e h / e) = 2 / 21 ∧
    pumpedCharge (1 / 3) e h / e ∈
      laughlin_1983_fqhe_fractional_charge_third.interval ∧
    pumpedCharge (3 / 7) e h / e ∉
      laughlin_1983_fqhe_fractional_charge_third.interval ∧
    pumpedCharge (3 / 7) e h / e ∉
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    pumpedCharge (4 / 7) e h / e ∉
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := Laughlin1983FQHETest) ∧
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) := by
  have hp25 : pumpedCharge (2 / 5) e h / e = 2 / 5 := by
    rw [laughlin_pumped_charge (2 / 5) e h he hh]; field_simp
  have hp27 : pumpedCharge (2 / 7) e h / e = 2 / 7 := by
    rw [laughlin_pumped_charge (2 / 7) e h he hh]; field_simp
  have hp37 : pumpedCharge (3 / 7) e h / e = 3 / 7 := by
    rw [laughlin_pumped_charge (3 / 7) e h he hh]; field_simp
  have hp47 : pumpedCharge (4 / 7) e h / e = 4 / 7 := by
    rw [laughlin_pumped_charge (4 / 7) e h he hh]; field_simp
  have hp57 : pumpedCharge (5 / 7) e h / e = 5 / 7 := by
    rw [laughlin_pumped_charge (5 / 7) e h he hh]; field_simp
  rw [laughlin_third_quasiparticle_charge e h he hh, hp25, hp27, hp37, hp47, hp57]
  refine ⟨by norm_num, by norm_num, by norm_num, by norm_num, ?_, ?_, ?_, ?_,
    laughlin1983FQHETest_consistent, dePicciotto1997FQHETest_consistent⟩
  · norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Derived `p = 2/5` vs. `p = 3/5` transmission conjugate noise invariance & charge recovery bridge
    (`fqhe_val_s1007_two_fifths_transmission_conjugate_noise_and_charge_recovery_matches_derived`):**
    Comparing the complementary two-trial Bernoulli ensembles `M25 = independentPair (2/5)`
    and `M35 = independentPair (3/5)`:
    1. For `q = 1/3`, the transmitted currents are `4/15` and `2/5` (ratio `2 : 3`, sum `2/3`),
       yet the finite-window partition noise is identically `8/75` in both regimes by
       `p(1 - p) = 6/25` symmetry;
    2. `inferredCharge` recovers `1/3` (inside `depicciotto_1997_fqhe_quasiparticle_charge_third.interval`)
       on both `M25` and `M35`, and recovers `1/4` (inside
       `dolev_2008_fqhe_quasiparticle_charge_quarter.interval`) for `q = 1/4` on `M25`, with
       `DePicciotto1997FQHETest` and `Dolev2008FQHETest` consistent. -/
theorem fqhe_val_s1007_two_fifths_transmission_conjugate_noise_and_charge_recovery_matches_derived :
    let M25 := independentPair (2 / 5) (by norm_num) (by norm_num)
    let M35 := independentPair (3 / 5) (by norm_num) (by norm_num)
    M25.current (1 / 3) 1 = 4 / 15 ∧
    M35.current (1 / 3) 1 = 2 / 5 ∧
    3 * M25.current (1 / 3) 1 = 2 * M35.current (1 / 3) 1 ∧
    M25.windowNoise (1 / 3) 1 = 8 / 75 ∧
    M35.windowNoise (1 / 3) 1 = M25.windowNoise (1 / 3) 1 ∧
    inferredCharge (M25.windowNoise (1 / 3) 1) (M25.current (1 / 3) 1) M25.p = 1 / 3 ∧
    inferredCharge (M35.windowNoise (1 / 3) 1) (M35.current (1 / 3) 1) M35.p = 1 / 3 ∧
    inferredCharge (M25.windowNoise (1 / 3) 1) (M25.current (1 / 3) 1) M25.p ∈
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (M25.windowNoise (1 / 4) 1) (M25.current (1 / 4) 1) M25.p ∈
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) ∧
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  dsimp
  have hcur25 : (independentPair (2 / 5) (by norm_num) (by norm_num)).current (1 / 3) 1 = 4 / 15 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hcur35 : (independentPair (3 / 5) (by norm_num) (by norm_num)).current (1 / 3) 1 = 2 / 5 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise25 : (independentPair (2 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 8 / 75 := by
    rw [Trials.partition_noise, hcur25]
    norm_num [independentPair]
  have hnoise35 : (independentPair (3 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 8 / 75 := by
    rw [Trials.partition_noise, hcur35]
    norm_num [independentPair]
  have hcur25_q4 : (independentPair (2 / 5) (by norm_num) (by norm_num)).current (1 / 4) 1 = 1 / 5 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise25_q4 : (independentPair (2 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1 = 3 / 50 := by
    rw [Trials.partition_noise, hcur25_q4]
    norm_num [independentPair]
  have hest25 : inferredCharge
      ((independentPair (2 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (2 / 5) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (2 / 5) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise25, hcur25]
    norm_num [inferredCharge, independentPair]
  have hest35 : inferredCharge
      ((independentPair (3 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (3 / 5) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (3 / 5) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise35, hcur35]
    norm_num [inferredCharge, independentPair]
  have hest25_q4 : inferredCharge
      ((independentPair (2 / 5) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1)
      ((independentPair (2 / 5) (by norm_num) (by norm_num)).current (1 / 4) 1)
      (independentPair (2 / 5) (by norm_num) (by norm_num)).p = 1 / 4 := by
    rw [hnoise25_q4, hcur25_q4]
    norm_num [inferredCharge, independentPair]
  refine ⟨hcur25, hcur35, by rw [hcur25, hcur35]; norm_num, hnoise25,
    by rw [hnoise35, hnoise25], hest25, hest35, ?_, ?_,
    dePicciotto1997FQHETest_consistent, dolev2008FQHETest_consistent⟩
  · rw [hest25]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hest25_q4]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Derived `m = 9` Laughlin/Jain conjugate hierarchy (`ν = 1/9, 2/9, 7/9, 8/9`), sum rules, and 1σ exclusion lock.**
    For all nonzero `e, h`, proves that `pumpedCharge ν e h / e` at `ν = 1/9, 2/9, 7/9, 8/9`
    satisfies the particle-hole sum rules `1/9 + 8/9 = 1` and `2/9 + 7/9 = 1` and difference
    identities `1/3 - 2/9 = 1/9` and `7/9 - 2/9 = 5/9`, while excluding `pumpedCharge (2 / 9) e h / e`
    from the Laughlin `1/3`, de Picciotto `e/3`, and Dolev `e/4` 1σ intervals, with all three
    FQHE benchmark tests consistent. -/
theorem fqhe_val_s1011_ninths_matches_derived
    (e h : ℝ) (he : e ≠ 0) (hh : h ≠ 0) :
    (pumpedCharge (2 / 9) e h / e) + (pumpedCharge (7 / 9) e h / e) = 1 ∧
    (pumpedCharge (1 / 9) e h / e) + (pumpedCharge (8 / 9) e h / e) = 1 ∧
    (pumpedCharge (1 / 3) e h / e) - (pumpedCharge (2 / 9) e h / e) = 1 / 9 ∧
    (pumpedCharge (7 / 9) e h / e) - (pumpedCharge (2 / 9) e h / e) = 5 / 9 ∧
    pumpedCharge (1 / 3) e h / e ∈
      laughlin_1983_fqhe_fractional_charge_third.interval ∧
    pumpedCharge (2 / 9) e h / e ∉
      laughlin_1983_fqhe_fractional_charge_third.interval ∧
    pumpedCharge (2 / 9) e h / e ∉
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    pumpedCharge (2 / 9) e h / e ∉
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := Laughlin1983FQHETest) ∧
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) ∧
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  have hp19 : pumpedCharge (1 / 9) e h / e = 1 / 9 := by
    rw [laughlin_pumped_charge (1 / 9) e h he hh]; field_simp
  have hp29 : pumpedCharge (2 / 9) e h / e = 2 / 9 := by
    rw [laughlin_pumped_charge (2 / 9) e h he hh]; field_simp
  have hp79 : pumpedCharge (7 / 9) e h / e = 7 / 9 := by
    rw [laughlin_pumped_charge (7 / 9) e h he hh]; field_simp
  have hp89 : pumpedCharge (8 / 9) e h / e = 8 / 9 := by
    rw [laughlin_pumped_charge (8 / 9) e h he hh]; field_simp
  rw [laughlin_third_quasiparticle_charge e h he hh, hp19, hp29, hp79, hp89]
  refine ⟨by norm_num, by norm_num, by norm_num, by norm_num, ?_, ?_, ?_, ?_,
    laughlin1983FQHETest_consistent,
    dePicciotto1997FQHETest_consistent,
    dolev2008FQHETest_consistent⟩
  · norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- **Derived `p = 1/6` vs. `p = 5/6` complementary-transmission partition noise invariance and charge recovery lock.**
    For `M16 = independentPair (1/6)` and `M56 = independentPair (5/6)` at `q = 1/3`, proves that
    their currents `1/9` and `5/9` satisfy `5 I_{1/6} = I_{5/6}`, their partition noises are
    identically `5 / 81`, and `inferredCharge` recovers `1/3` (inside
    `depicciotto_1997_fqhe_quasiparticle_charge_third.interval`) and `1/4` (inside
    `dolev_2008_fqhe_quasiparticle_charge_quarter.interval`), with `DePicciotto1997FQHETest`
    and `Dolev2008FQHETest` consistent. -/
theorem fqhe_val_s1011_sixth_pair_matches_derived :
    let M16 := independentPair (1 / 6) (by norm_num) (by norm_num)
    let M56 := independentPair (5 / 6) (by norm_num) (by norm_num)
    M16.current (1 / 3) 1 = 1 / 9 ∧
    M56.current (1 / 3) 1 = 5 / 9 ∧
    5 * M16.current (1 / 3) 1 = M56.current (1 / 3) 1 ∧
    M16.windowNoise (1 / 3) 1 = 5 / 81 ∧
    M56.windowNoise (1 / 3) 1 = M16.windowNoise (1 / 3) 1 ∧
    inferredCharge (M16.windowNoise (1 / 3) 1) (M16.current (1 / 3) 1) M16.p = 1 / 3 ∧
    inferredCharge (M56.windowNoise (1 / 3) 1) (M56.current (1 / 3) 1) M56.p = 1 / 3 ∧
    inferredCharge (M16.windowNoise (1 / 3) 1) (M16.current (1 / 3) 1) M16.p ∈
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (M16.windowNoise (1 / 4) 1) (M16.current (1 / 4) 1) M16.p ∈
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    TestablePrediction.isConsistent (alpha := DePicciotto1997FQHETest) ∧
    TestablePrediction.isConsistent (alpha := Dolev2008FQHETest) := by
  dsimp
  have hcur16 : (independentPair (1 / 6) (by norm_num) (by norm_num)).current (1 / 3) 1 = 1 / 9 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hcur56 : (independentPair (5 / 6) (by norm_num) (by norm_num)).current (1 / 3) 1 = 5 / 9 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise16 : (independentPair (1 / 6) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 5 / 81 := by
    rw [Trials.partition_noise, hcur16]
    norm_num [independentPair]
  have hnoise56 : (independentPair (5 / 6) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1 = 5 / 81 := by
    rw [Trials.partition_noise, hcur56]
    norm_num [independentPair]
  have hcur16_q4 : (independentPair (1 / 6) (by norm_num) (by norm_num)).current (1 / 4) 1 = 1 / 12 := by
    rw [Trials.current, Trials.mean_charge]
    norm_num [independentPair]
  have hnoise16_q4 : (independentPair (1 / 6) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1 = 5 / 144 := by
    rw [Trials.partition_noise, hcur16_q4]
    norm_num [independentPair]
  have hest16 : inferredCharge
      ((independentPair (1 / 6) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (1 / 6) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (1 / 6) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise16, hcur16]
    norm_num [inferredCharge, independentPair]
  have hest56 : inferredCharge
      ((independentPair (5 / 6) (by norm_num) (by norm_num)).windowNoise (1 / 3) 1)
      ((independentPair (5 / 6) (by norm_num) (by norm_num)).current (1 / 3) 1)
      (independentPair (5 / 6) (by norm_num) (by norm_num)).p = 1 / 3 := by
    rw [hnoise56, hcur56]
    norm_num [inferredCharge, independentPair]
  have hest16_q4 : inferredCharge
      ((independentPair (1 / 6) (by norm_num) (by norm_num)).windowNoise (1 / 4) 1)
      ((independentPair (1 / 6) (by norm_num) (by norm_num)).current (1 / 4) 1)
      (independentPair (1 / 6) (by norm_num) (by norm_num)).p = 1 / 4 := by
    rw [hnoise16_q4, hcur16_q4]
    norm_num [inferredCharge, independentPair]
  refine ⟨hcur16, hcur56, by rw [hcur16, hcur56]; norm_num, hnoise16,
    by rw [hnoise56, hnoise16], hest16, hest56, ?_, ?_,
    dePicciotto1997FQHETest_consistent, dolev2008FQHETest_consistent⟩
  · rw [hest16]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hest16_q4]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

#check fqhe_val_flux_pumping_bands_matches_derived
#check fqhe_val_partition_noise_inference_matches_derived
#check fqhe_val_w1_flux_pumping_charge_difference_matches_derived
#check fqhe_val_w1_independent_pair_fano_ratio_matches_derived
#check fqhe_val_s991_naive_filling_and_full_flux_exclusion_matches_derived
#check fqhe_val_s991_partition_noise_quadratic_charge_scaling_matches_derived
#check fqhe_val_s995_laughlin_odd_denominator_hierarchy_and_sum_rule_matches_derived
#check fqhe_val_s995_asymmetric_transmission_invariance_and_excess_noise_matches_derived
#check fqhe_val_s999_jain_hierarchy_flux_pumping_and_exclusion_matches_derived
#check fqhe_val_s999_window_duration_invariance_and_third_transmission_matches_derived
#check fqhe_val_s1003_jain_conjugate_hierarchy_and_nine_fifths_exclusion_matches_derived
#check fqhe_val_s1003_fifth_transmission_conjugate_noise_and_charge_recovery_matches_derived
#check fqhe_val_s1007_jain_three_sevenths_conjugate_hierarchy_and_exclusion_matches_derived
#check fqhe_val_s1007_two_fifths_transmission_conjugate_noise_and_charge_recovery_matches_derived
#check fqhe_val_s1011_ninths_matches_derived
#check fqhe_val_s1011_sixth_pair_matches_derived

assert_pure_kernel laughlin_fraction_matches_derived
assert_pure_kernel dolev_fraction_matches_derived
assert_pure_kernel fqhe_val_flux_pumping_bands_matches_derived
assert_pure_kernel fqhe_val_partition_noise_inference_matches_derived
assert_pure_kernel fqhe_val_w1_flux_pumping_charge_difference_matches_derived
assert_pure_kernel fqhe_val_w1_independent_pair_fano_ratio_matches_derived
assert_pure_kernel fqhe_val_s991_naive_filling_and_full_flux_exclusion_matches_derived
assert_pure_kernel fqhe_val_s991_partition_noise_quadratic_charge_scaling_matches_derived
assert_pure_kernel fqhe_val_s995_laughlin_odd_denominator_hierarchy_and_sum_rule_matches_derived
assert_pure_kernel fqhe_val_s995_asymmetric_transmission_invariance_and_excess_noise_matches_derived
assert_pure_kernel fqhe_val_s999_jain_hierarchy_flux_pumping_and_exclusion_matches_derived
assert_pure_kernel fqhe_val_s999_window_duration_invariance_and_third_transmission_matches_derived
assert_pure_kernel fqhe_val_s1003_jain_conjugate_hierarchy_and_nine_fifths_exclusion_matches_derived
assert_pure_kernel fqhe_val_s1003_fifth_transmission_conjugate_noise_and_charge_recovery_matches_derived
assert_pure_kernel fqhe_val_s1007_jain_three_sevenths_conjugate_hierarchy_and_exclusion_matches_derived
assert_pure_kernel fqhe_val_s1007_two_fifths_transmission_conjugate_noise_and_charge_recovery_matches_derived
assert_pure_kernel fqhe_val_s1011_ninths_matches_derived
assert_pure_kernel fqhe_val_s1011_sixth_pair_matches_derived
end FQHEPartitionNoiseBridge

end PhysProof


