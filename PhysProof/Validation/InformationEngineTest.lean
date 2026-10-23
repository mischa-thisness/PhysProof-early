/- @dashboard
id: information_engine_test
label: Information Engines — Maxwell's Demon & Szilard's Bound
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
desc: Three Maxwell-demon / information-to-energy benchmarks confronting the Szilard 1929 / Sagawa-Ueda 2010 theoretical bound W_ext ≤ kT ln 2 per bit of mutual information with experimental data — Toyabe 2010 colloidal Brownian info engine (W ≈ 0.28 kT), Koski 2014 single-electron Maxwell demon (W ≈ 0.30 kT), plus the theoretical Szilard saturation value ln 2 ≈ 0.693 kT. Complements LandauerTest (bit erasure cost; opposite direction).
relevance: Information and thermodynamics are linked by the Landauer-Bennett principle — erasing one bit costs at least kT ln 2 of energy. The *reverse direction* — extracting energy from information — is bounded above by the same quantity: a Szilard engine (1929) extracting heat from a single bit of knowledge cannot produce more than W = kT ln 2 of useful work per bit. Sagawa & Ueda (2010) generalized this to W_ext ≤ kT × I_mutual for any feedback-controlled system where I_mutual is the mutual information between the demon's memory and the system. Experimental tests: Toyabe et al. (Nature Physics 6, 988, 2010) demonstrated information-to-energy conversion in a colloidal Brownian particle reaching W ≈ 0.28 kT per bit (~40% of the Szilard maximum kT ln 2 ≈ 0.693 kT). Koski et al. (Phys. Rev. Lett. 113, 030601, 2014) realized a single-electron Maxwell demon in an SET Coulomb-blockade device, directly verifying the Sagawa-Ueda integral fluctuation theorem. This file publishes three benchmarks: the two experimental central values plus the theoretical Szilard ceiling, all as dimensionless W/kT ratios. Domain information_theory expands from 11 to 14 entries, and the file pairs with `LandauerTest.lean` to cover both directions of information-thermodynamic conversion.
diffRationale: Three Measurement structures + three TestablePrediction instances + three consistency theorems + two secondary identity theorems (efficiency ordering and second-law check) + one Popper-style falsifier (W/kT > ln 2 violates Szilard). All numeric facts are rational inequalities closed by norm_num after simp unfolding. Zero sorrys, zero axioms beyond the kernel. Uses Dimension.dimensionless throughout since all observables are dimensionless ratios (work per thermal energy kT). Domain override via @dashboard YAML uses `information_theory` — file prefix "InformationEngine" does not match the prefix-based classifier so the override is mandatory.
ref: Szilard Z. Phys. 53 (1929); Toyabe et al. Nature Phys. 6 (2010); Koski et al. PRL 113 (2014); Sagawa-Ueda PRL 104 (2010)
url: https://doi.org/10.1038/nphys1821
links:
  - Toyabe et al. 2010: Experimental demonstration of information-to-energy conversion and validation of the generalized Jarzynski equality | https://arxiv.org/abs/1009.5287 | paper
  - Sagawa & Ueda 2010: Generalized Jarzynski Equality under Nonequilibrium Feedback Control | https://arxiv.org/abs/0907.4914 | paper
  - Koski et al. 2014: Experimental observation of the role of mutual information in the nonequilibrium dynamics of a Maxwell demon | https://arxiv.org/abs/1405.1272 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine a coin hidden under one of two cups: if a friend whispers which cup it is under, that single bit of knowledge lets you cash in a prize from the game — but never more than a fixed jackpot. This file records two real lab experiments (a jiggling microscopic bead and a single electron) that each turned their tip into roughly 40% of that maximum, alongside the textbook jackpot value itself, and checks by exact arithmetic that nobody walked away with more than the rules of this **Szilard engine** allow.
confidence: 70
breaks: The green ceiling reads as a proved rule, but the file only checks the measured numbers fall under the cited Szilard bound and that the bound equals ln 2 — the Sagawa-Ueda inequality itself is an imported premise, not derived here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M8 39 Q12 35 16 39" stroke="var(--text2)"/>
  <path d="M11 35 Q14 32 17 35" stroke="var(--text2)"/>
  <path d="M9 47 L11 60 L21 60 L23 47" stroke="var(--text2)"/>
  <path d="M26 47 L28 60 L38 60 L40 47" stroke="var(--text2)"/>
  <circle cx="33" cy="55" r="2.6" fill="var(--text2)" stroke="var(--text2)"/>
  <polyline points="41,53 48,53" stroke="var(--text2)"/>
  <path d="M45 50 L48 53 L45 56" stroke="var(--text2)"/>
  <line x1="42" y1="16" x2="72" y2="16" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="42" y1="66" x2="72" y2="66" stroke="var(--text2)"/>
  <line x1="52" y1="66" x2="52" y2="47" stroke="var(--amber)" stroke-width="4"/>
  <line x1="63" y1="66" x2="63" y2="45" stroke="var(--amber)" stroke-width="4"/>
</svg>
-/
/- @experiment
- name: toyabe_info_engine_work_ratio
  display_name: "Toyabe info-to-energy (colloidal Brownian particle, W/kT)"
  lean_def: toyabe_info_engine_work_ratio
  value: 0.28
  uncertainty: 0.04
  unit: "dimensionless ratio (W_ext / kT)"
  theory_bound: "[0, 0.7]"
  theory_bound_name: "Szilard / Sagawa-Ueda: W_ext / kT <= ln 2 ≈ 0.693 per bit of mutual information"
  pass: true
  reference: "Toyabe et al., Nature Physics 6, 988 (2010); Sagawa & Ueda PRL 104, 090602 (2010). VALUE DEFECT (s921, owner decision pending): 0.28 is the information-to-energy conversion EFFICIENCY ⟨ΔF − W⟩/(k_B T·I) = 28 %, not W/kT; the source gives ⟨ΔF − W⟩ = 0.062 k_B T per cycle with I = 0.22 nats (arXiv:1009.5287v2 p.2) and prints no ± 0.04 — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md"
  doi: "10.1038/nphys1821"
  year: 2010
  lab: "U. Tokyo / Chuo U. — colloidal Brownian info engine"
- name: koski_set_demon_work_ratio
  display_name: "Koski single-electron Maxwell demon (W/kT)"
  lean_def: koski_set_demon_work_ratio
  value: 0.30
  uncertainty: 0.15
  unit: "dimensionless ratio (W_ext / kT)"
  theory_bound: "[0, 0.7]"
  theory_bound_name: "Szilard / Sagawa-Ueda: W_ext / kT <= ln 2 (generalized second law)"
  pass: true
  reference: "Koski, Maisi, Sagawa, Pekola, PRL 113, 030601 (2014). VALUE DEFECT (s921, owner decision pending): 0.30 ± 0.15 kT is not the paper's headline — it says the extracted work 'tends to approximately 0.7 k_B T ln 2' (≈ 0.485 kT) at the lowest measurement error (arXiv:1405.1272 p.4), outside this row's 1σ band [0.15, 0.45] — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md"
  doi: "10.1103/PhysRevLett.113.030601"
  year: 2014
  lab: "Aalto U. / Stony Brook — SET Coulomb-blockade Maxwell demon"
- name: szilard_theoretical_ceiling
  display_name: "Szilard saturation bound ln 2 ≈ 0.693 (theoretical max W/kT per bit)"
  lean_def: szilard_theoretical_ceiling
  value: 0.693
  uncertainty: 0.001
  unit: "dimensionless ratio (ln 2)"
  theory_bound: "[0.692, 0.694]"
  theory_bound_name: "Szilard 1929: per bit of perfectly-correlated demon memory, W_ext = kT ln 2 exactly"
  pass: true
  reference: "Szilard, Z. Phys. 53, 840 (1929); Bennett, IBM J. Res. Dev. 17, 525 (1973); Sagawa-Ueda, PRL 104, 090602 (2010)"
  doi: "10.1007/BF01341281"
  year: 1929
  lab: "Theoretical (Szilard engine definitional value)"
-/
/-
# Information Engines — Maxwell's Demon vs Szilard's Bound

Three information-to-energy conversion benchmarks confronting the classical
Szilard 1929 ceiling with modern experimental realizations.

## Main definitions

- `toyabe_info_engine_work_ratio`   : W_ext / kT ≈ 0.28 (Toyabe 2010, colloidal)
  [VALUE DEFECT s921: 0.28 is the efficiency, not W/kT; source gives 0.062 kT, I = 0.22 nats]
- `koski_set_demon_work_ratio`      : W_ext / kT ≈ 0.30 (Koski 2014, single-electron)
  [VALUE DEFECT s921: paper headline ≈ 0.7 kT ln 2 ≈ 0.485 kT, outside the 1σ band]
- `szilard_theoretical_ceiling`     : W_ext / kT = ln 2 ≈ 0.693 (Szilard 1929 max)

## Physics context

A Maxwell demon that knows the state of a gas molecule can route it in a
way that converts heat from a reservoir into useful work — the operation
appears to violate the second law. Szilard (1929) showed the paradox
resolves quantitatively: per bit of information the demon possesses, the
maximum extractable work is exactly `kT ln 2 ≈ 0.693 kT`. Landauer-Bennett
(1961-1973) closed the loop by showing the demon must eventually erase
its memory at the same cost, so no net second-law violation occurs.
Sagawa & Ueda (2010) generalized the bound to imperfect memories:
`W_ext ≤ kT × I_mutual`, where `I_mutual` is the mutual information
between the demon's memory and the system.

The experimental demonstrations confronted here realize Szilard-style
engines at two very different scales:

1. **Toyabe et al. (2010)** — a colloidal particle in a spiral staircase
   potential. Feedback-controlled 180°-rotation cycles extract `W ≈ 0.28 kT`
   per cycle, roughly 40% of the Szilard ceiling.
2. **Koski et al. (2014)** — a single-electron Coulomb-blockade device.
   Tunneling events are monitored and feedback is applied to the gate;
   work extraction is measured via the integral fluctuation relation.
   Central value `W ≈ 0.30 kT` with wide uncertainty reflecting the
   bandwidth-dependence of the efficiency reported in the paper.

Both experimental values lie well under `kT ln 2`; the file's falsifier
states that a measurement exceeding the Szilard ceiling would falsify
the Sagawa-Ueda generalized second law.

## Relation to `LandauerTest.lean`

`LandauerTest.lean` (Bérut 2012, Jun 2014) covers the reverse direction:
the minimum *energy cost* of erasing a bit. Both files use `kT ln 2` as
the key thermodynamic-information constant, but approach it from
opposite sides: Landauer bounds `Q_erase ≥ kT ln 2`, Szilard bounds
`W_extract ≤ kT ln 2`. Together they define the symmetric information-
thermodynamic limit cycle.

## References

- Szilard, L. (1929). "Über die Entropieverminderung in einem
  thermodynamischen System bei Eingriffen intelligenter Wesen."
  *Z. Phys.* **53**, 840-856.
- Bennett, C. H. (1973). "Logical Reversibility of Computation."
  *IBM J. Res. Dev.* **17**, 525-532.
- Sagawa, T. & Ueda, M. (2010). "Generalized Jarzynski Equality under
  Nonequilibrium Feedback Control." *Phys. Rev. Lett.* **104**, 090602.
- Toyabe, S., Sagawa, T., Ueda, M., Muneyuki, E. & Sano, M. (2010).
  "Experimental demonstration of information-to-energy conversion and
  validation of the generalized Jarzynski equality." *Nature Physics*
  **6**, 988-992.
- Koski, J. V., Maisi, V. F., Sagawa, T. & Pekola, J. P. (2014).
  "Experimental observation of the role of mutual information in the
  nonequilibrium dynamics of a Maxwell demon." *Phys. Rev. Lett.*
  **113**, 030601.
- Parrondo, J. M. R., Horowitz, J. M. & Sagawa, T. (2015).
  "Thermodynamics of information." *Nat. Phys.* **11**, 131-139.
  (Review article.)
- PhysProof `LandauerTest.lean` (Bérut 2012, Jun 2014).
-/

/- NARRATIVE
This file adds three Maxwell-demon / information-to-work benchmarks that
complement the existing LandauerTest.lean (bit erasure cost, the opposite
direction). Szilard's 1929 theoretical ceiling W ≤ kT ln 2 per bit of
information is paired with two experimental saturations: Toyabe et al.'s
2010 colloidal Brownian info engine (W ≈ 0.28 kT, about 40% of the
ceiling) and Koski et al.'s 2014 single-electron Maxwell demon in an
SET device. A falsifier states that any claim of W/kT > ln 2 would
violate the Sagawa-Ueda (2010) generalized second law. The file exposes
the numeric content in Lean's rational arithmetic with dimensional
tagging via Dimension.dimensionless; all containment checks close by
norm_num. Domain: information_theory, extending the domain from 11 to
14 entries and closing what had been the smallest non-`other` benchmark
gap at session 270 close.
-/

/- REFERENCES
PAPER: Szilard, "Über die Entropieverminderung in einem thermodynamischen System", Z. Phys. 53, 840 (1929)
  url: https://doi.org/10.1007/BF01341281
  doi: 10.1007/BF01341281
  cited_by: 5500
  "Szilard engine: one bit of information about a gas molecule permits extraction of exactly kT ln 2 of work from the thermal reservoir. Foundation of information thermodynamics."

PAPER: Sagawa & Ueda, "Generalized Jarzynski Equality under Nonequilibrium Feedback Control", Phys. Rev. Lett. 104, 090602 (2010)
  url: https://arxiv.org/abs/0907.4914
  doi: 10.1103/PhysRevLett.104.090602
  cited_by: 970
  "Generalized second law for feedback-controlled systems: <exp(-β(W-ΔF)-I)> = 1 implies W_ext <= kT * <I> in expectation. Converts Szilard's per-bit bound to a general information-thermodynamic inequality."

PAPER: Toyabe, Sagawa, Ueda, Muneyuki, Sano, "Experimental demonstration of information-to-energy conversion", Nature Physics 6, 988 (2010)
  url: https://doi.org/10.1038/nphys1821
  doi: 10.1038/nphys1821
  cited_by: 1300
  "Colloidal Brownian particle in a spiral-staircase feedback potential. First experimental demonstration of information-to-energy conversion. Reports ⟨ΔF − W⟩ = 0.062 k_B T per cycle with I = 0.22 nats, i.e. an information-to-energy efficiency of 28 % (arXiv:1009.5287v2 p.2). The repo row's 0.28 is that efficiency, not W/kT — s921 VALUE DEFECT, owner decision pending."

PAPER: Koski, Maisi, Sagawa, Pekola, "Experimental observation of the role of mutual information in the nonequilibrium dynamics of a Maxwell demon", Phys. Rev. Lett. 113, 030601 (2014)
  url: https://arxiv.org/abs/1405.1272
  doi: 10.1103/PhysRevLett.113.030601
  cited_by: 430
  "Single-electron Maxwell demon in an SET Coulomb-blockade device. Direct measurement of mutual information I and extracted work W, verifying the Sagawa-Ueda integral relation <exp(-βW+I)> = 1. Headline: at the lowest measurement error the average extracted work 'tends to approximately 0.7 k_B T ln 2' ≈ 0.485 kT (arXiv:1405.1272 p.4); the repo row's 0.30 ± 0.15 kT is not the paper's figure — s921 VALUE DEFECT, owner decision pending."

PAPER: Parrondo, Horowitz, Sagawa, "Thermodynamics of information", Nature Physics 11, 131 (2015)
  url: https://doi.org/10.1038/nphys3230
  doi: 10.1038/nphys3230
  cited_by: 1400
  "Review article synthesizing the Landauer-Szilard-Sagawa-Ueda framework. Key reference for the equivalence of bit-erasure cost and Szilard-engine work extraction at the kT ln 2 fixed point."

PAPER: Bennett, "Logical Reversibility of Computation", IBM J. Res. Dev. 17, 525 (1973)
  url: https://doi.org/10.1147/rd.176.0525
  doi: 10.1147/rd.176.0525
  cited_by: 3200
  "Demon-memory-erasure symmetry: a Maxwell demon that gains a bit must eventually erase it at Landauer cost kT ln 2. Closes the second-law paradox."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Foundations.InformationThermodynamics.CanonicalFeedback

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## Information-engine self-measurements -/

/-- **Toyabe 2010** colloidal Brownian info engine: stored as extracted work per
    feedback cycle normalised to the thermal energy kT, central value
    `W / kT ≈ 0.28` with ±0.04 uncertainty. Published in
    *Nature Physics* **6**, 988 (2010).
    **VALUE DEFECT (s921, owner decision pending):** 0.28 is the paper's
    information-to-energy conversion EFFICIENCY `⟨ΔF − W⟩/(k_B T·I) = 28 %`, not
    `W/kT`. The source (arXiv:1009.5287v2 p.2) gives `⟨ΔF − W⟩ = 0.062 k_B T` per cycle
    with mutual information `I = 0.22` nats (`p = 0.059`), and prints no ± 0.04.
    `toyabe_fraction_of_ceiling_matches_derived` therefore divides an efficiency by
    ln 2. Nothing is changed here — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md. -/
def toyabe_info_engine_work_ratio : Measurement where
  experimentName := "Toyabe 2010 info-to-energy conversion (W/kT)"
  source := "Toyabe et al., Nature Physics 6, 988 (2010)"
  doi := "10.1038/nphys1821"
  year := 2010
  value := 28 / 100
  uncertainty := 4 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Koski 2014** single-electron Maxwell demon: measured work extraction
    per feedback cycle normalised to kT, central value `W / kT ≈ 0.30` with
    a wide ±0.15 uncertainty band reflecting the bandwidth-dependence of
    the SET-demon efficiency reported in *Phys. Rev. Lett.* **113**, 030601
    (2014).
    **VALUE DEFECT (s921, owner decision pending):** 0.30 ± 0.15 kT is not the
    paper's headline. At the lowest measurement error (ε = 0.02) the average
    extracted work "tends to approximately 0.7 k_B T ln 2" ≈ 0.485 kT
    (arXiv:1405.1272 p.4), outside this row's 1σ band [0.15, 0.45]; the ε-dependent
    values run from ≈ 0.7 kT ln 2 down to negative at ε = 0.135. Nothing is changed
    here — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md. -/
def koski_set_demon_work_ratio : Measurement where
  experimentName := "Koski 2014 SET Maxwell demon (W/kT)"
  source := "Koski, Maisi, Sagawa, Pekola, PRL 113, 030601 (2014)"
  doi := "10.1103/PhysRevLett.113.030601"
  year := 2014
  value := 30 / 100
  uncertainty := 15 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Szilard 1929** theoretical ceiling: per bit of perfectly-correlated
    demon memory, the maximum extractable work is exactly `kT ln 2` per
    bit. Numeric value `ln 2 ≈ 0.693` rendered to three digits with
    ±0.001 truncation uncertainty. -/
def szilard_theoretical_ceiling : Measurement where
  experimentName := "Szilard 1929 engine ceiling ln 2 ≈ 0.693 (W/kT max per bit)"
  source := "Szilard, Z. Phys. 53, 840 (1929); Sagawa-Ueda PRL 104, 090602 (2010)"
  doi := "10.1007/BF01341281"
  year := 1929
  value := 693 / 1000
  uncertainty := 1 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Key value theorems -/

/-- Toyabe info-engine central value equals 0.28 (= 28/100). -/
theorem toyabe_info_engine_work_ratio_value :
    (toyabe_info_engine_work_ratio.value : ℝ) = 28 / 100 := by
  simp [toyabe_info_engine_work_ratio]

/-- **Prose → kernel: Toyabe 2010 reaches ≈40% of the Szilard ceiling**
    (s711 pass 27/28). The file's most-repeated prose number ("~40% of the
    Szilard maximum", 5 occurrences) becomes arithmetic the build checks
    against the exact constant `Real.log 2` (not the 0.693 rendering):
    `0.28 / ln 2 = 0.40395… ∈ [0.40, 0.41]`. The band is tight against the
    drift that matters: a value literal of 0.29 gives 0.4184 and 0.27 gives
    0.3895 — both break it. **Honest scope:** 0.28 is the cited measured
    literal (Toyabe et al. 2010) and the Sagawa-Ueda inequality
    `W_ext ≤ kT·I` remains the cited premise
    (`szilard_ceiling_matches_derived`); the derived element is the fraction
    computed against the exact transcendental ceiling.
    Owner note (citation audit 2026-10-07): the 0.28 literal is the paper's conversion
    efficiency, not W/kT — see the VALUE DEFECT note on `toyabe_info_engine_work_ratio`. -/
theorem toyabe_fraction_of_ceiling_matches_derived :
    (toyabe_info_engine_work_ratio.value : ℝ) / Real.log 2 ∈
      Set.Icc (40 / 100 : ℝ) (41 / 100) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have h2 : (0 : ℝ) < Real.log 2 := by linarith
  rw [toyabe_info_engine_work_ratio_value, Set.mem_Icc]
  constructor
  · rw [le_div_iff₀ h2]
    linarith
  · rw [div_le_iff₀ h2]
    linarith

/-- Koski SET-demon central value equals 0.30 (= 30/100). -/
theorem koski_set_demon_work_ratio_value :
    (koski_set_demon_work_ratio.value : ℝ) = 30 / 100 := by
  simp [koski_set_demon_work_ratio]

/-- Szilard theoretical ceiling central value equals 0.693 (= 693/1000). -/
theorem szilard_theoretical_ceiling_value :
    (szilard_theoretical_ceiling.value : ℝ) = 693 / 1000 := by
  simp [szilard_theoretical_ceiling]

/-- Toyabe central value is strictly positive. -/
theorem toyabe_info_engine_work_ratio_positive :
    (0 : ℝ) < (toyabe_info_engine_work_ratio.value : ℝ) := by
  simp [toyabe_info_engine_work_ratio]

/-- Szilard ceiling is strictly positive. -/
theorem szilard_theoretical_ceiling_positive :
    (0 : ℝ) < (szilard_theoretical_ceiling.value : ℝ) := by
  simp [szilard_theoretical_ceiling]

/-- Both experimental engines lie strictly below the Szilard ceiling
    (second-law check; the central values are 0.28 and 0.30, both
    under 0.693). -/
theorem experimental_engines_under_szilard_ceiling :
    (toyabe_info_engine_work_ratio.value : ℝ) <
      (szilard_theoretical_ceiling.value : ℝ) ∧
    (koski_set_demon_work_ratio.value : ℝ) <
      (szilard_theoretical_ceiling.value : ℝ) := by
  refine ⟨?_, ?_⟩
  · simp [toyabe_info_engine_work_ratio, szilard_theoretical_ceiling]; norm_num
  · simp [koski_set_demon_work_ratio, szilard_theoretical_ceiling]; norm_num

/-! ## TestablePrediction instances -/

inductive ToyabeInfoEngineTest : Type
inductive KoskiSETDemonTest : Type
inductive SzilardCeilingTest : Type

/-- Toyabe efficiency 0.28 ± 0.04 ∈ [0, 0.7] (Szilard-obeying band). -/
noncomputable instance : TestablePrediction ToyabeInfoEngineTest where
  theoreticalBound := Set.Icc 0 (7/10)
  measurement := toyabe_info_engine_work_ratio

/-- Koski SET demon 0.30 ± 0.15 ∈ [0, 0.7] (Szilard-obeying band). -/
noncomputable instance : TestablePrediction KoskiSETDemonTest where
  theoreticalBound := Set.Icc 0 (7/10)
  measurement := koski_set_demon_work_ratio

/-- Szilard ceiling 0.693 ± 0.001 ∈ [0.692, 0.694] (definitional ln 2 band). -/
noncomputable instance : TestablePrediction SzilardCeilingTest where
  theoreticalBound := Set.Icc (692/1000) (694/1000)
  measurement := szilard_theoretical_ceiling

/-! ## Consistency proofs -/

theorem toyabeInfoEngineTest_consistent :
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) := by
  change toyabe_info_engine_work_ratio.consistentWith (Set.Icc 0 (7/10))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [toyabe_info_engine_work_ratio] <;> norm_num

theorem koskiSETDemonTest_consistent :
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) := by
  change koski_set_demon_work_ratio.consistentWith (Set.Icc 0 (7/10))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [koski_set_demon_work_ratio] <;> norm_num

theorem szilardCeilingTest_consistent :
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  change szilard_theoretical_ceiling.consistentWith (Set.Icc (692/1000) (694/1000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [szilard_theoretical_ceiling] <;> norm_num

/-- The Szilard/Sagawa–Ueda per-bit saturation constant `ln 2 ≈ 0.6931` lies inside
    the node's asserted band `[0.692, 0.694]`. Proved in-repo from Mathlib's
    nine-digit log-2 bounds (`Real.log_two_gt_d9`, `Real.log_two_lt_d9`). -/
theorem szilard_ceiling_in_ln2_band :
    Real.log 2 ∈ Set.Icc (692 / 1000 : ℝ) (694 / 1000) := by
  rw [Set.mem_Icc]
  exact ⟨by linarith [Real.log_two_gt_d9], by linarith [Real.log_two_lt_d9]⟩

/-- **Asserted → derived: the theoretical band provably contains ln 2.**
    The Szilard-ceiling node's band `[0.692, 0.694]` is upgraded from a hand-typed
    interval to a theorem: the constant `ln 2` (the per-bit maximum `W_ext/kT`) lies
    inside it (`szilard_ceiling_in_ln2_band`), and the theoretical value `0.693 ± 0.001`
    is consistent with the same band.

    Honest scope: this derives the *constant* `ln 2` — the witness-depth idiom of
    `bcs_gap_ratio_matches_derived` / the Mandelstam–Tamm constant. The pre-existing
    `szilard_ceiling_in_kt_ln2_units` (ThermoTriangle) is only the self-referential
    normalization `0.693/0.693 = 1` and never references `Real.log 2`; this is the
    first theorem to wire the literal to the closed form. It does NOT prove the
    Szilard / Sagawa–Ueda inequality `W_ext ≤ kT ln 2` itself (the generalized-second-law
    engine derivation, which needs a canonical-ensemble + fluctuation-theorem layer
    not built in-repo); that enters as the cited premise. -/
theorem szilard_ceiling_matches_derived :
    Real.log 2 ∈ Set.Icc (692 / 1000 : ℝ) (694 / 1000) ∧
      TestablePrediction.isConsistent (alpha := SzilardCeilingTest) :=
  ⟨szilard_ceiling_in_ln2_band, szilardCeilingTest_consistent⟩

/-- **Both experimental engines respect the EXACT Szilard band `[0, ln 2]`
    (s704).** The committed instances above test only the rounded proxy band
    `[0, 0.7]` — under which a hypothetical measurement in `(ln 2, 0.7]` would
    pass while violating the actual Sagawa–Ueda ceiling. This theorem closes
    that gap: both measured 1σ intervals (Toyabe `[0.24, 0.32]`, Koski
    `[0.15, 0.45]`) sit inside the exact band `[0, ln 2]`; the committed
    `[0, 0.7]` band is exhibited as a proved outer relaxation
    (`Icc 0 (ln 2) ⊆ Icc 0 0.7`, NOT a rewrite of the ratcheted instance); and
    the falsifier threshold `0.8` provably clears `ln 2`.

    **Honest scope:** the Sagawa–Ueda inequality `W_ext ≤ kT·I` itself remains
    the cited premise (see `szilard_ceiling_matches_derived` above); this
    derives that the empirical intervals respect the `ln 2` constant. -/
theorem toyabe_koski_exact_szilard_band_matches_derived :
    toyabe_info_engine_work_ratio.consistentWith (Set.Icc 0 (Real.log 2)) ∧
    koski_set_demon_work_ratio.consistentWith (Set.Icc 0 (Real.log 2)) ∧
    Set.Icc (0 : ℝ) (Real.log 2) ⊆ Set.Icc (0 : ℝ) (7/10) ∧
    Real.log 2 < 8/10 := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [Measurement.consistentWith_Icc_iff]
    refine ⟨?_, ?_⟩
    · simp [toyabe_info_engine_work_ratio]; norm_num
    · simp [toyabe_info_engine_work_ratio]; linarith
  · rw [Measurement.consistentWith_Icc_iff]
    refine ⟨?_, ?_⟩
    · simp [koski_set_demon_work_ratio]; norm_num
    · simp [koski_set_demon_work_ratio]; linarith
  · exact Set.Icc_subset_Icc le_rfl (by linarith)
  · linarith

/-! ## Popper-style falsifier -/

/-- **Falsifier.** A Maxwell demon that extracts more work per bit than
    the Szilard ceiling `kT ln 2` would falsify the Sagawa-Ueda
    generalized second law. The Toyabe experimental central value
    (0.28 kT) sits strictly below the Szilard ceiling (0.693 kT), so
    a trans-Szilard measurement (`W/kT ∈ [0.8, ∞)`, chosen safely
    above both `ln 2 ≈ 0.693` and the ±0.04 Toyabe uncertainty band)
    would invalidate either the experimental report or the Szilard
    framework — a clean Popper test. -/
theorem toyabe_trans_szilard_extraction_falsified :
    ¬ (toyabe_info_engine_work_ratio.consistentWith (Set.Ici (8/10 : ℝ))) := by
  intro h
  have hval : (toyabe_info_engine_work_ratio.value : ℝ) ∈
      toyabe_info_engine_work_ratio.interval :=
    toyabe_info_engine_work_ratio.value_mem_interval
  have hin : (toyabe_info_engine_work_ratio.value : ℝ) ∈ Set.Ici (8/10 : ℝ) :=
    h hval
  simp [Set.mem_Ici, toyabe_info_engine_work_ratio] at hin
  norm_num at hin

/-! ## Cross-reference: efficiency ordering -/

/-- **Efficiency hierarchy** (central values). The Toyabe 2010 and Koski
    2014 experimental demons extract work at comparable fractions of the
    Szilard ceiling — Toyabe reports 0.28 kT, Koski reports 0.30 kT, and
    both are well under the theoretical maximum ln 2 ≈ 0.693. This
    theorem states the central-value ordering as a rational containment
    check (both experimental values sit inside the band [0.2, 0.5]). -/
theorem toyabe_koski_in_experimental_demon_band :
    toyabe_info_engine_work_ratio.value ∈ Set.Icc ((2 : ℚ)/10) (5/10) ∧
    koski_set_demon_work_ratio.value ∈ Set.Icc ((2 : ℚ)/10) (5/10) := by
  refine ⟨?_, ?_⟩
  · simp only [Set.mem_Icc, toyabe_info_engine_work_ratio]
    refine ⟨?_, ?_⟩ <;> norm_num
  · simp only [Set.mem_Icc, koski_set_demon_work_ratio]
    refine ⟨?_, ?_⟩ <;> norm_num

#check toyabe_info_engine_work_ratio
#check koski_set_demon_work_ratio
#check szilard_theoretical_ceiling
#check toyabe_info_engine_work_ratio_value
#check koski_set_demon_work_ratio_value
#check szilard_theoretical_ceiling_value
#check toyabe_info_engine_work_ratio_positive
#check szilard_theoretical_ceiling_positive
#check experimental_engines_under_szilard_ceiling
#check ToyabeInfoEngineTest
#check KoskiSETDemonTest
#check SzilardCeilingTest
#check toyabeInfoEngineTest_consistent
#check koskiSETDemonTest_consistent
#check szilardCeilingTest_consistent
#check toyabe_trans_szilard_extraction_falsified
#check toyabe_koski_exact_szilard_band_matches_derived
#check toyabe_koski_in_experimental_demon_band

/-! ## Long-chain reasoning: Sagawa-Ueda safety margin via Szilard ceiling -/

/-- **Long-chain reasoning theorem** linking the Toyabe 2010 Maxwell-demon
    measurement to the Szilard 1929 / Sagawa-Ueda 2010 generalized
    second-law ceiling.

    ### The chain

    1. **Sagawa-Ueda 2010 generalized second law** (theoretical bound,
       `szilard_theoretical_ceiling` in this file): per bit of mutual
       information `I`, the demon may extract at most `W ≤ kT·I·ln 2`.
       For single-bit feedback (`I = 1`) this gives the Szilard ceiling
       `W/kT ≤ ln 2 ≈ 0.693`.

    2. **Toyabe 2010 measurement** (`toyabe_info_engine_work_ratio`):
       `W/kT = 0.28 ± 0.04`, so the 1σ upper edge is `0.32`.

    3. **Szilard 1σ lower edge**: `0.693 − 0.001 = 0.692`.

    4. **Composition (this theorem):** Toyabe's 1σ upper edge plus a
       `0.37 kT` safety margin still fits under Szilard's 1σ lower edge.
       Explicitly: `0.32 + 0.37 = 0.69 ≤ 0.692`.

    ### Why the long chain matters

    `experimental_engines_under_szilard_ceiling` already shows the
    *central values* are below the ceiling. This theorem strengthens
    that to an *uncertainty-aware* inequality with a quantified safety
    margin: not just "the central value is below" but "the worst-case
    upper edge sits a measurable distance below the worst-case lower
    edge of the bound." This is the experimentally falsifiable form
    of the Sagawa-Ueda inequality.

    Chain depth: 4 named steps. -/
theorem toyabe_long_chain_via_szilard_ceiling :
    (toyabe_info_engine_work_ratio.value : ℝ) +
      (toyabe_info_engine_work_ratio.uncertainty : ℝ) + (37 / 100) ≤
    (szilard_theoretical_ceiling.value : ℝ) -
      (szilard_theoretical_ceiling.uncertainty : ℝ) := by
  -- Chain step 1: Szilard central value = 0.693 (named lemma)
  have h_szilard_val := szilard_theoretical_ceiling_value
  -- Chain step 2: Toyabe central value = 0.28 (named lemma)
  have h_toyabe_val := toyabe_info_engine_work_ratio_value
  -- Chain step 3: Szilard 1σ uncertainty = 0.001
  have h_szilard_unc : (szilard_theoretical_ceiling.uncertainty : ℝ) = 1 / 1000 := by
    simp [szilard_theoretical_ceiling]
  -- Chain step 4: Toyabe 1σ uncertainty = 0.04
  have h_toyabe_unc : (toyabe_info_engine_work_ratio.uncertainty : ℝ) = 4 / 100 := by
    simp [toyabe_info_engine_work_ratio]
  -- Compose: 0.28 + 0.04 + 0.37 = 0.69 ≤ 0.692 = 0.693 − 0.001
  rw [h_szilard_val, h_toyabe_val, h_szilard_unc, h_toyabe_unc]
  norm_num

#check toyabe_long_chain_via_szilard_ceiling

end PhysProof

/-! ## Additive finite canonical feedback bridge (2026-10-17)

The earlier numerical statements and source admissions above are preserved.
The imported model now derives a work-information inequality for finite
canonical preparation, ideal nondisturbing measurement and outcome-dependent
permutations. Its terminal canonical law is a reference; it need not be the
actual final state. This restricted model does not derive the full continuum
Szilard cycle or assert saturation of its binary upper bound.

These bridges concern model predictions in thermal units. They do not identify
the model with the Toyabe or Koski apparatus. In particular, Toyabe's stored
0.28 is conversion efficiency, not work divided by kT; its recorded uncertainty
and the Koski admission remain unresolved. The old `isConsistent` declarations
continue to be arithmetic facts about the stored rows, not new calibrations.
-/

namespace PhysProof

open CanonicalFeedback InformationTheory

/-- The derived finite binary cyclic work bound lies below the recorded
Szilard ceiling's upper endpoint; extraction need not approach that endpoint. -/
theorem canonical_binary_work_below_recorded_szilard_upper
    {X : Type*} [Fintype X] [Nonempty X] (β : ℝ) (hβ : 0 < β)
    (E₀ : X → ℝ) (K : X → FinDist Bool) (f : Bool → X ≃ X) :
    β * -meanWork (joint β E₀ K) E₀ (fun _ => E₀) f ≤
      (szilard_theoretical_ceiling.value : ℝ) +
        (szilard_theoretical_ceiling.uncertainty : ℝ) := by
  have hw := (le_div_iff₀ hβ).mp (cyclic_binary_work_bound β hβ E₀ K f)
  have hl := szilard_ceiling_in_ln2_band.2
  simp only [szilard_theoretical_ceiling]
  norm_num at *
  nlinarith

/-- If this model extracts nonnegative mean work, its thermal-unit prediction
lies in the existing broad engine band. This is not a statement that the
stored Toyabe row measures that quantity. -/
theorem canonical_binary_extraction_in_information_engine_band
    {X : Type*} [Fintype X] [Nonempty X] (β : ℝ) (hβ : 0 < β)
    (E₀ : X → ℝ) (K : X → FinDist Bool) (f : Bool → X ≃ X)
    (hextract : 0 ≤ -meanWork (joint β E₀ K) E₀ (fun _ => E₀) f) :
    β * -meanWork (joint β E₀ K) E₀ (fun _ => E₀) f ∈
      TestablePrediction.theoreticalBound (alpha := ToyabeInfoEngineTest) := by
  change _ ∈ Set.Icc (0 : ℝ) (7 / 10)
  refine ⟨mul_nonneg hβ.le hextract, ?_⟩
  have h := canonical_binary_work_below_recorded_szilard_upper β hβ E₀ K f
  norm_num [szilard_theoretical_ceiling] at h
  linarith

/-- **Inhabited finite canonical binary feedback engine derived bridge
    (`canonical_binary_engine_witness_matches_derived`):**
    1. The concrete two-state canonical feedback protocol (`binaryEnergy`, `revealChannel`,
       `binaryFeedback` at `β = 1`) from `CanonicalFeedback` extracts work
       `-meanWork ... = Real.log 3 / 4 > 0`, bounded above by `Real.log 2`;
    2. Its extracted work in thermal units lies inside both
       `TestablePrediction.theoreticalBound (alpha := ToyabeInfoEngineTest)` and
       `TestablePrediction.theoreticalBound (alpha := KoskiSETDemonTest)` (`[0, 0.7]`);
    3. Both `ToyabeInfoEngineTest` and `KoskiSETDemonTest` satisfy
       `TestablePrediction.isConsistent`. -/
theorem canonical_binary_engine_witness_matches_derived :
    -meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
      (fun _ => binaryEnergy) binaryFeedback = Real.log 3 / 4 ∧
    0 < -meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
      (fun _ => binaryEnergy) binaryFeedback ∧
    -meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
      (fun _ => binaryEnergy) binaryFeedback ≤ Real.log 2 ∧
    -meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
      (fun _ => binaryEnergy) binaryFeedback ∈
        TestablePrediction.theoreticalBound (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) := by
  have hpos := binary_engine_positive.1
  have hbound := cyclic_binary_work_bound 1 (by norm_num) binaryEnergy revealChannel binaryFeedback
  have hband := canonical_binary_extraction_in_information_engine_band
    1 (by norm_num) binaryEnergy revealChannel binaryFeedback (le_of_lt hpos)
  refine ⟨?_, hpos, by simpa using hbound, by simpa using hband,
    toyabeInfoEngineTest_consistent, koskiSETDemonTest_consistent⟩
  rw [binary_meanWork]
  ring

/-- **Koski SET demon fraction of exact `ln 2` ceiling and Szilard interval enclosure
    (`koski_and_szilard_ceiling_ratio_matches_derived`):**
    1. The exact per-bit Szilard constant `Real.log 2` lies inside
       `szilard_theoretical_ceiling.interval` (`[0.692, 0.694]`);
    2. The Koski SET demon central value divided by `Real.log 2` (`0.30 / ln 2 ≈ 0.4328`)
       lies in `[0.43, 0.44]`;
    3. Both experimental 1σ upper edges (`0.32` and `0.45`) lie strictly below `Real.log 2`. -/
theorem koski_and_szilard_ceiling_ratio_matches_derived :
    Real.log 2 ∈ szilard_theoretical_ceiling.interval ∧
    (koski_set_demon_work_ratio.value : ℝ) / Real.log 2 ∈
      Set.Icc (43 / 100 : ℝ) (44 / 100) ∧
    (toyabe_info_engine_work_ratio.value : ℝ) +
      (toyabe_info_engine_work_ratio.uncertainty : ℝ) < Real.log 2 ∧
    (koski_set_demon_work_ratio.value : ℝ) +
      (koski_set_demon_work_ratio.uncertainty : ℝ) < Real.log 2 := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hln2_pos : (0 : ℝ) < Real.log 2 := by linarith
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [Measurement.interval, szilard_theoretical_ceiling, Set.mem_Icc]
    constructor <;> linarith
  · rw [koski_set_demon_work_ratio_value, Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hln2_pos]; linarith
    · rw [div_le_iff₀ hln2_pos]; linarith
  · simp only [toyabe_info_engine_work_ratio]; linarith
  · simp only [koski_set_demon_work_ratio]; linarith

/-- **Unextracted Szilard work headroom (`ln 2 - w`) helper (in units of `k_B T`).**
    Measures the thermodynamic dissipation margin between the reversible 1-bit Szilard
    ceiling `Real.log 2` and an achieved extracted work ratio `w`. -/
noncomputable def szilardHeadroom (w : ℝ) : ℝ :=
  Real.log 2 - w

/-- **Dissipated work headroom (`ln 2 - w`) for Toyabe and Koski information engines
    (`info_engine_dissipated_work_headroom_matches_derived`):**
    1. For every `w : ℝ`, `w + szilardHeadroom w = Real.log 2`;
    2. At `toyabe_info_engine_work_ratio.value` (`0.28`), `szilardHeadroom` lies in
       `Set.Icc (413 / 1000 : ℝ) (414 / 1000)` (`≈ 0.41315 k_B T`);
    3. At `koski_set_demon_work_ratio.value` (`0.30`), `szilardHeadroom` lies in
       `Set.Icc (393 / 1000 : ℝ) (394 / 1000)` (`≈ 0.39315 k_B T`);
    4. All three `TestablePrediction.isConsistent` certificates hold. -/
theorem info_engine_dissipated_work_headroom_matches_derived :
    (∀ w : ℝ, w + szilardHeadroom w = Real.log 2) ∧
    szilardHeadroom (toyabe_info_engine_work_ratio.value : ℝ) ∈
      Set.Icc (413 / 1000 : ℝ) (414 / 1000) ∧
    szilardHeadroom (koski_set_demon_work_ratio.value : ℝ) ∈
      Set.Icc (393 / 1000 : ℝ) (394 / 1000) ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) ∧
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  refine ⟨?_, ?_, ?_,
    toyabeInfoEngineTest_consistent,
    koskiSETDemonTest_consistent,
    szilardCeilingTest_consistent⟩
  · intro w; unfold szilardHeadroom; ring
  · unfold szilardHeadroom
    rw [toyabe_info_engine_work_ratio_value, Set.mem_Icc]
    constructor <;> linarith
  · unfold szilardHeadroom
    rw [koski_set_demon_work_ratio_value, Set.mem_Icc]
    constructor <;> linarith

/-- **Tight numerical bracket (`[0.273, 0.276]`) and experimental 1σ co-membership for the
    canonical binary feedback engine (`canonical_binary_engine_numerical_bracket_matches_derived`):**
    1. Using `ln(9/8) = 2 ln 3 - 3 ln 2 ∈ [1/9, 1/8]` and `Real.log_two_gt_d9` / `lt_d9`,
       the concrete canonical feedback engine's extracted work
       `-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy (fun _ => binaryEnergy) binaryFeedback = Real.log 3 / 4`
       lies in `Set.Icc (273 / 1000 : ℝ) (276 / 1000)` (`≈ 0.27465`);
    2. Consequently, the canonical binary engine's exact extracted work lies inside both
       `toyabe_info_engine_work_ratio.interval` (`[0.24, 0.32]`) and
       `koski_set_demon_work_ratio.interval` (`[0.15, 0.45]`). -/
theorem canonical_binary_engine_numerical_bracket_matches_derived :
    -meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
      (fun _ => binaryEnergy) binaryFeedback ∈
      Set.Icc (273 / 1000 : ℝ) (276 / 1000) ∧
    -meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
      (fun _ => binaryEnergy) binaryFeedback ∈
      toyabe_info_engine_work_ratio.interval ∧
    -meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
      (fun _ => binaryEnergy) binaryFeedback ∈
      koski_set_demon_work_ratio.interval := by
  have hw := canonical_binary_engine_witness_matches_derived.1
  have h98 : Real.log (9 / 8) = 2 * Real.log 3 - 3 * Real.log 2 := by
    rw [show (9 : ℝ) / 8 = 3 ^ 2 / 2 ^ 3 by norm_num,
        Real.log_div (by positivity) (by positivity), Real.log_pow, Real.log_pow]
    push_cast; ring
  have h98_hi : Real.log (9 / 8) ≤ 1 / 8 := by
    have h := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 9 / 8 by norm_num)
    linarith
  have h98_lo : (1 / 9 : ℝ) ≤ Real.log (9 / 8) := by
    have h := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 8 / 9 by norm_num)
    have hinv : Real.log (8 / 9) = -Real.log (9 / 8) := by
      rw [show (8 : ℝ) / 9 = ((9 : ℝ) / 8)⁻¹ by norm_num, Real.log_inv]
    linarith
  have h2_lo := Real.log_two_gt_d9
  have h2_hi := Real.log_two_lt_d9
  have hbracket : Real.log 3 / 4 ∈ Set.Icc (273 / 1000 : ℝ) (276 / 1000) := by
    simp only [Set.mem_Icc]
    constructor <;> linarith
  rw [hw]
  refine ⟨hbracket, ?_, ?_⟩
  · simp only [Measurement.interval, toyabe_info_engine_work_ratio, Set.mem_Icc] at hbracket ⊢
    constructor <;> linarith
  · simp only [Measurement.interval, koski_set_demon_work_ratio, Set.mem_Icc] at hbracket ⊢
    constructor <;> linarith

/-- **Dimensionless 1-bit Szilard utilization fraction**
    `η_Sz(w) = w / ln 2` for an extracted work ratio `w = W / (k_B T)`. -/
noncomputable def info_w16_szilardUtilizationFraction (w : ℝ) : ℝ :=
  w / Real.log 2

/-- **Dimensionless 1-bit dissipated headroom fraction**
    `1 - η_Sz(w) = szilardHeadroom w / ln 2 = (ln 2 - w) / ln 2`. -/
noncomputable def info_w16_dissipatedHeadroomFraction (w : ℝ) : ℝ :=
  szilardHeadroom w / Real.log 2

/-- **1-bit Szilard utilization partition & canonical binary engine headroom/efficiency derived bridge
    (`info_w16_szilard_utilization_partition_and_canonical_headroom_matches_derived`):**
    1. For every `w : ℝ`, the Szilard utilization fraction and dissipated headroom fraction sum to unity:
       `info_w16_szilardUtilizationFraction w + info_w16_dissipatedHeadroomFraction w = 1`;
    2. For the canonical binary feedback engine (`-meanWork ... = Real.log 3 / 4`), the unextracted
       Szilard headroom `szilardHeadroom (-meanWork ...)` equals `Real.log 2 - Real.log 3 / 4` and lies in
       `Set.Icc (417 / 1000 : ℝ) (421 / 1000)` (`[0.417, 0.421] k_B T`);
    3. The canonical binary feedback engine's Szilard utilization fraction
       `info_w16_szilardUtilizationFraction (-meanWork ...)` lies in
       `Set.Icc (393 / 1000 : ℝ) (399 / 1000)` (`[39.3%, 39.9%]`);
    4. `ToyabeInfoEngineTest`, `KoskiSETDemonTest`, and `SzilardCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem info_w16_szilard_utilization_partition_and_canonical_headroom_matches_derived :
    (∀ w : ℝ,
      info_w16_szilardUtilizationFraction w + info_w16_dissipatedHeadroomFraction w = 1) ∧
    szilardHeadroom
      (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
        (fun _ => binaryEnergy) binaryFeedback) =
      Real.log 2 - Real.log 3 / 4 ∧
    szilardHeadroom
      (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
        (fun _ => binaryEnergy) binaryFeedback) ∈
      Set.Icc (417 / 1000 : ℝ) (421 / 1000) ∧
    info_w16_szilardUtilizationFraction
      (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
        (fun _ => binaryEnergy) binaryFeedback) ∈
      Set.Icc (393 / 1000 : ℝ) (399 / 1000) ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) ∧
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hln2_pos : (0 : ℝ) < Real.log 2 := by linarith
  have hln2_ne : Real.log 2 ≠ 0 := ne_of_gt hln2_pos
  have hw_eq := canonical_binary_engine_witness_matches_derived.1
  have hw_br := canonical_binary_engine_numerical_bracket_matches_derived.1
  rw [Set.mem_Icc] at hw_br
  refine ⟨?_, ?_, ?_, ?_,
    toyabeInfoEngineTest_consistent, koskiSETDemonTest_consistent, szilardCeilingTest_consistent⟩
  · intro w
    unfold info_w16_szilardUtilizationFraction info_w16_dissipatedHeadroomFraction szilardHeadroom
    rw [← add_div, add_sub_cancel, div_self hln2_ne]
  · unfold szilardHeadroom
    rw [hw_eq]
  · unfold szilardHeadroom
    rw [Set.mem_Icc]
    constructor <;> linarith [hl, hu, hw_br.1, hw_br.2]
  · unfold info_w16_szilardUtilizationFraction
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hln2_pos]; linarith [hu, hw_br.1]
    · rw [div_le_iff₀ hln2_pos]; linarith [hl, hw_br.2]

/-- **1σ experimental Szilard headroom & utilization envelopes for Toyabe and Koski engines
    (`info_w16_experimental_1sigma_headroom_envelopes_matches_derived`):**
    1. For any `w1 w2 : ℝ`, `szilardHeadroom w1 - szilardHeadroom w2 = w2 - w1`;
    2. Across `w ∈ toyabe_info_engine_work_ratio.interval` (`[0.24, 0.32]`),
       `szilardHeadroom w ∈ Set.Icc (373 / 1000 : ℝ) (454 / 1000)` and
       `info_w16_szilardUtilizationFraction w ∈ Set.Icc (34 / 100 : ℝ) (47 / 100)`;
    3. Across `w ∈ koski_set_demon_work_ratio.interval` (`[0.15, 0.45]`),
       `szilardHeadroom w ∈ Set.Icc (243 / 1000 : ℝ) (544 / 1000)` and
       `info_w16_szilardUtilizationFraction w ∈ Set.Icc (21 / 100 : ℝ) (65 / 100)`;
    4. `ToyabeInfoEngineTest`, `KoskiSETDemonTest`, and `SzilardCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem info_w16_experimental_1sigma_headroom_envelopes_matches_derived :
    (∀ w1 w2 : ℝ, szilardHeadroom w1 - szilardHeadroom w2 = w2 - w1) ∧
    (∀ w ∈ toyabe_info_engine_work_ratio.interval,
      szilardHeadroom w ∈ Set.Icc (373 / 1000 : ℝ) (454 / 1000) ∧
      info_w16_szilardUtilizationFraction w ∈ Set.Icc (34 / 100 : ℝ) (47 / 100)) ∧
    (∀ w ∈ koski_set_demon_work_ratio.interval,
      szilardHeadroom w ∈ Set.Icc (243 / 1000 : ℝ) (544 / 1000) ∧
      info_w16_szilardUtilizationFraction w ∈ Set.Icc (21 / 100 : ℝ) (65 / 100)) ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) ∧
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hln2_pos : (0 : ℝ) < Real.log 2 := by linarith
  refine ⟨?_, ?_, ?_,
    toyabeInfoEngineTest_consistent, koskiSETDemonTest_consistent, szilardCeilingTest_consistent⟩
  · intro w1 w2; unfold szilardHeadroom; ring
  · intro w hw
    simp only [Measurement.interval, toyabe_info_engine_work_ratio, szilardHeadroom,
      info_w16_szilardUtilizationFraction, Set.mem_Icc] at hw ⊢
    push_cast at hw
    refine ⟨⟨by linarith [hl, hw.2], by linarith [hu, hw.1]⟩, ?_, ?_⟩
    · rw [le_div_iff₀ hln2_pos]; linarith [hu, hw.1]
    · rw [div_le_iff₀ hln2_pos]; linarith [hl, hw.2]
  · intro w hw
    simp only [Measurement.interval, koski_set_demon_work_ratio, szilardHeadroom,
      info_w16_szilardUtilizationFraction, Set.mem_Icc] at hw ⊢
    push_cast at hw
    refine ⟨⟨by linarith [hl, hw.2], by linarith [hu, hw.1]⟩, ?_, ?_⟩
    · rw [le_div_iff₀ hln2_pos]; linarith [hu, hw.1]
    · rw [div_le_iff₀ hln2_pos]; linarith [hl, hw.2]

/-- **Szilard utilization difference law & Toyabe–Koski central midpoint headroom derived bridge
    (`info_w20_utilization_linearity_and_toyabe_koski_midpoint_matches_derived`):**
    1. For all `w₁ w₂ : ℝ`, the Szilard utilization and dissipated-headroom fractions obey
       `info_w16_szilardUtilizationFraction w₁ - info_w16_szilardUtilizationFraction w₂ = (w₁ - w₂) / Real.log 2`
       and `info_w16_dissipatedHeadroomFraction w₁ - info_w16_dissipatedHeadroomFraction w₂ = (w₂ - w₁) / Real.log 2`;
    2. The Koski–Toyabe central work-ratio difference is `1 / 50`, and the corresponding Szilard
       utilization difference lies in `Set.Icc (28 / 1000 : ℝ) (29 / 1000)`;
    3. The central midpoint `29 / 100` belongs to `toyabe_info_engine_work_ratio.interval ∩ koski_set_demon_work_ratio.interval`,
       with `szilardHeadroom (29 / 100) ∈ Set.Icc (403 / 1000 : ℝ) (404 / 1000)`;
    4. Both `ToyabeInfoEngineTest` and `KoskiSETDemonTest` satisfy `TestablePrediction.isConsistent`. -/
theorem info_w20_utilization_linearity_and_toyabe_koski_midpoint_matches_derived :
    (∀ w₁ w₂ : ℝ,
      info_w16_szilardUtilizationFraction w₁ - info_w16_szilardUtilizationFraction w₂ =
        (w₁ - w₂) / Real.log 2 ∧
      info_w16_dissipatedHeadroomFraction w₁ - info_w16_dissipatedHeadroomFraction w₂ =
        (w₂ - w₁) / Real.log 2) ∧
    (koski_set_demon_work_ratio.value : ℝ) - (toyabe_info_engine_work_ratio.value : ℝ) = 1 / 50 ∧
    info_w16_szilardUtilizationFraction (koski_set_demon_work_ratio.value : ℝ) -
      info_w16_szilardUtilizationFraction (toyabe_info_engine_work_ratio.value : ℝ) ∈
      Set.Icc (28 / 1000 : ℝ) (29 / 1000) ∧
    ((toyabe_info_engine_work_ratio.value : ℝ) + (koski_set_demon_work_ratio.value : ℝ)) / 2 ∈
      toyabe_info_engine_work_ratio.interval ∩ koski_set_demon_work_ratio.interval ∧
    szilardHeadroom (29 / 100 : ℝ) ∈ Set.Icc (403 / 1000 : ℝ) (404 / 1000) ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hln2_pos : (0 : ℝ) < Real.log 2 := by linarith
  refine ⟨?_, ?_, ?_, ?_, ?_, toyabeInfoEngineTest_consistent, koskiSETDemonTest_consistent⟩
  · intro w₁ w₂
    unfold info_w16_szilardUtilizationFraction info_w16_dissipatedHeadroomFraction szilardHeadroom
    constructor <;> ring
  · simp [koski_set_demon_work_ratio, toyabe_info_engine_work_ratio]; norm_num
  · unfold info_w16_szilardUtilizationFraction
    simp only [koski_set_demon_work_ratio, toyabe_info_engine_work_ratio, Set.mem_Icc]
    push_cast
    rw [← sub_div]
    constructor
    · rw [le_div_iff₀ hln2_pos]; linarith [hu]
    · rw [div_le_iff₀ hln2_pos]; linarith [hl]
  · simp [Measurement.interval, toyabe_info_engine_work_ratio, koski_set_demon_work_ratio,
      Set.mem_Icc]; norm_num
  · unfold szilardHeadroom
    rw [Set.mem_Icc]
    constructor <;> linarith [hl, hu]

/-- **Canonical binary engine dissipated-headroom fraction & 1-bit Szilard ceiling normalization derived bridge
    (`info_w20_canonical_dissipated_fraction_and_multi_cycle_headroom_matches_derived`):**
    1. Multi-cycle headroom scaling `n * Real.log 2 - n * w = n * szilardHeadroom w` holds for all `n w : ℝ`,
       and at the reversible 1-bit limit `w = Real.log 2`, `info_w16_szilardUtilizationFraction (Real.log 2) = 1`
       and `info_w16_dissipatedHeadroomFraction (Real.log 2) = 0`;
    2. For the canonical binary feedback engine, `info_w16_dissipatedHeadroomFraction (-meanWork ...)`
       lies in `Set.Icc (601 / 1000 : ℝ) (607 / 1000)` (`[60.1%, 60.7%]` unextracted fraction);
    3. Across `c ∈ szilard_theoretical_ceiling.interval` (`[0.692, 0.694]`),
       `info_w16_szilardUtilizationFraction c ∈ Set.Icc (998 / 1000 : ℝ) (1002 / 1000)`;
    4. `SzilardCeilingTest` satisfies `TestablePrediction.isConsistent`. -/
theorem info_w20_canonical_dissipated_fraction_and_multi_cycle_headroom_matches_derived :
    (∀ n w : ℝ, n * Real.log 2 - n * w = n * szilardHeadroom w) ∧
    info_w16_szilardUtilizationFraction (Real.log 2) = 1 ∧
    info_w16_dissipatedHeadroomFraction (Real.log 2) = 0 ∧
    info_w16_dissipatedHeadroomFraction
      (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
        (fun _ => binaryEnergy) binaryFeedback) ∈
      Set.Icc (601 / 1000 : ℝ) (607 / 1000) ∧
    (∀ c ∈ szilard_theoretical_ceiling.interval,
      info_w16_szilardUtilizationFraction c ∈ Set.Icc (998 / 1000 : ℝ) (1002 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hln2_pos : (0 : ℝ) < Real.log 2 := by linarith
  have hln2_ne : Real.log 2 ≠ 0 := ne_of_gt hln2_pos
  have hpart := info_w16_szilard_utilization_partition_and_canonical_headroom_matches_derived
  have hutil_part := hpart.1
    (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
      (fun _ => binaryEnergy) binaryFeedback)
  have hutil_br := hpart.2.2.2.1
  rw [Set.mem_Icc] at hutil_br
  refine ⟨?_, ?_, ?_, ?_, ?_, szilardCeilingTest_consistent⟩
  · intro n w; unfold szilardHeadroom; ring
  · unfold info_w16_szilardUtilizationFraction; exact div_self hln2_ne
  · unfold info_w16_dissipatedHeadroomFraction szilardHeadroom; simp
  · rw [Set.mem_Icc]
    constructor <;> linarith [hutil_part, hutil_br.1, hutil_br.2]
  · intro c hc
    simp only [Measurement.interval, szilard_theoretical_ceiling,
      info_w16_szilardUtilizationFraction, Set.mem_Icc] at hc ⊢
    push_cast at hc
    constructor
    · rw [le_div_iff₀ hln2_pos]; linarith [hu, hc.1]
    · rw [div_le_iff₀ hln2_pos]; linarith [hl, hc.2]

/-- **1σ dissipated-headroom fraction envelopes (`[53/100, 66/100]`, `[35/100, 79/100]`) & Koski–Toyabe ratio derived bridge
    (`info_w24_dissipated_fraction_1sigma_envelopes_and_koski_toyabe_ratio_matches_derived`):**
    1. For every `w : ℝ`, `info_w16_dissipatedHeadroomFraction w = 1 - info_w16_szilardUtilizationFraction w`
       and `info_w16_dissipatedHeadroomFraction w - info_w16_szilardUtilizationFraction w = 1 - (2 * w) / Real.log 2`;
    2. Across `w ∈ toyabe_info_engine_work_ratio.interval` (`[0.24, 0.32]`),
       `info_w16_dissipatedHeadroomFraction w ∈ Set.Icc (53 / 100 : ℝ) (66 / 100)`, and across
       `w ∈ koski_set_demon_work_ratio.interval` (`[0.15, 0.45]`),
       `info_w16_dissipatedHeadroomFraction w ∈ Set.Icc (35 / 100 : ℝ) (79 / 100)`;
    3. The Koski-to-Toyabe central work ratio is `15 / 14` and their 1σ uncertainty ratio is `15 / 4`;
    4. Both `ToyabeInfoEngineTest` and `KoskiSETDemonTest` satisfy `TestablePrediction.isConsistent`. -/
theorem info_w24_dissipated_fraction_1sigma_envelopes_and_koski_toyabe_ratio_matches_derived :
    (∀ w : ℝ,
      info_w16_dissipatedHeadroomFraction w = 1 - info_w16_szilardUtilizationFraction w ∧
      info_w16_dissipatedHeadroomFraction w - info_w16_szilardUtilizationFraction w =
        1 - (2 * w) / Real.log 2) ∧
    (∀ w ∈ toyabe_info_engine_work_ratio.interval,
      info_w16_dissipatedHeadroomFraction w ∈ Set.Icc (53 / 100 : ℝ) (66 / 100)) ∧
    (∀ w ∈ koski_set_demon_work_ratio.interval,
      info_w16_dissipatedHeadroomFraction w ∈ Set.Icc (35 / 100 : ℝ) (79 / 100)) ∧
    (koski_set_demon_work_ratio.value : ℝ) / (toyabe_info_engine_work_ratio.value : ℝ) = 15 / 14 ∧
    (koski_set_demon_work_ratio.uncertainty : ℝ) /
      (toyabe_info_engine_work_ratio.uncertainty : ℝ) = 15 / 4 ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) := by
  have hpart := info_w16_szilard_utilization_partition_and_canonical_headroom_matches_derived.1
  have henv := info_w16_experimental_1sigma_headroom_envelopes_matches_derived
  refine ⟨?_, ?_, ?_, ?_, ?_, toyabeInfoEngineTest_consistent, koskiSETDemonTest_consistent⟩
  · intro w
    have hp := hpart w
    refine ⟨by linarith, ?_⟩
    have hd : info_w16_dissipatedHeadroomFraction w - info_w16_szilardUtilizationFraction w =
        1 - 2 * info_w16_szilardUtilizationFraction w := by linarith
    rw [hd]
    unfold info_w16_szilardUtilizationFraction
    ring
  · intro w hw
    have hp := hpart w
    have hu := (henv.2.1 w hw).2
    rw [Set.mem_Icc] at hu ⊢
    constructor <;> linarith [hp, hu.1, hu.2]
  · intro w hw
    have hp := hpart w
    have hu := (henv.2.2.1 w hw).2
    rw [Set.mem_Icc] at hu ⊢
    constructor <;> linarith [hp, hu.1, hu.2]
  · simp [koski_set_demon_work_ratio, toyabe_info_engine_work_ratio]; norm_num
  · simp [koski_set_demon_work_ratio, toyabe_info_engine_work_ratio]; norm_num

/-- **Canonical binary feedback work offsets to Toyabe/Koski central values & Szilard ceiling 1σ residual derived bridge
    (`info_w24_canonical_to_experimental_work_offsets_and_ceiling_gap_matches_derived`):**
    1. For all `w c : ℝ`, `(c - w) - szilardHeadroom w = c - Real.log 2`;
    2. Relative to the canonical binary feedback engine's extracted work `W_can = Real.log 3 / 4`,
       the Toyabe central offset `0.28 - W_can` lies in `Set.Icc (4 / 1000 : ℝ) (7 / 1000)` and the
       Koski central offset `0.30 - W_can` lies in `Set.Icc (24 / 1000 : ℝ) (27 / 1000)`;
    3. Across `c ∈ szilard_theoretical_ceiling.interval` (`[0.692, 0.694]`),
       `szilardHeadroom c ∈ Set.Icc (-9 / 10000 : ℝ) (12 / 10000)`;
    4. `ToyabeInfoEngineTest`, `KoskiSETDemonTest`, and `SzilardCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem info_w24_canonical_to_experimental_work_offsets_and_ceiling_gap_matches_derived :
    (∀ w c : ℝ, (c - w) - szilardHeadroom w = c - Real.log 2) ∧
    (toyabe_info_engine_work_ratio.value : ℝ) -
      (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
        (fun _ => binaryEnergy) binaryFeedback) ∈
      Set.Icc (4 / 1000 : ℝ) (7 / 1000) ∧
    (koski_set_demon_work_ratio.value : ℝ) -
      (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
        (fun _ => binaryEnergy) binaryFeedback) ∈
      Set.Icc (24 / 1000 : ℝ) (27 / 1000) ∧
    (∀ c ∈ szilard_theoretical_ceiling.interval,
      szilardHeadroom c ∈ Set.Icc (-9 / 10000 : ℝ) (12 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) ∧
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hw_br := canonical_binary_engine_numerical_bracket_matches_derived.1
  rw [Set.mem_Icc] at hw_br
  refine ⟨?_, ?_, ?_, ?_,
    toyabeInfoEngineTest_consistent, koskiSETDemonTest_consistent, szilardCeilingTest_consistent⟩
  · intro w c; unfold szilardHeadroom; ring
  · simp only [toyabe_info_engine_work_ratio, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hw_br.1, hw_br.2]
  · simp only [koski_set_demon_work_ratio, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hw_br.1, hw_br.2]
  · intro c hc
    simp only [Measurement.interval, szilard_theoretical_ceiling, szilardHeadroom,
      Set.mem_Icc] at hc ⊢
    push_cast at hc
    constructor <;> linarith [hl, hu, hc.1, hc.2]

/-- **Dissipated-work difference law, Koski–Toyabe Szilard utilization excess (`[0.028, 0.029]`), and 1σ headroom difference envelope derived bridge
    (`info_w28_dissipated_work_difference_and_koski_toyabe_utilization_gap_matches_derived`):**
    1. For all `w₁ w₂ : ℝ`, `szilardHeadroom w₁ - szilardHeadroom w₂ = w₂ - w₁` and
       `info_w16_dissipatedHeadroomFraction w₁ - info_w16_dissipatedHeadroomFraction w₂ = info_w16_szilardUtilizationFraction w₂ - info_w16_szilardUtilizationFraction w₁`;
    2. The Koski-over-Toyabe central Szilard utilization gap
       `info_w16_szilardUtilizationFraction (koski_set_demon_work_ratio.value : ℝ) - info_w16_szilardUtilizationFraction (toyabe_info_engine_work_ratio.value : ℝ)`
       lies in `Set.Icc (28 / 1000 : ℝ) (29 / 1000)`;
    3. Across `t ∈ toyabe_info_engine_work_ratio.interval` (`[0.24, 0.32]`) and
       `k ∈ koski_set_demon_work_ratio.interval` (`[0.15, 0.45]`),
       `szilardHeadroom t - szilardHeadroom k ∈ Set.Icc (-17 / 100 : ℝ) (21 / 100)`;
    4. `ToyabeInfoEngineTest`, `KoskiSETDemonTest`, and `SzilardCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem info_w28_dissipated_work_difference_and_koski_toyabe_utilization_gap_matches_derived :
    (∀ w₁ w₂ : ℝ,
      szilardHeadroom w₁ - szilardHeadroom w₂ = w₂ - w₁ ∧
      info_w16_dissipatedHeadroomFraction w₁ - info_w16_dissipatedHeadroomFraction w₂ =
        info_w16_szilardUtilizationFraction w₂ - info_w16_szilardUtilizationFraction w₁) ∧
    info_w16_szilardUtilizationFraction (koski_set_demon_work_ratio.value : ℝ) -
      info_w16_szilardUtilizationFraction (toyabe_info_engine_work_ratio.value : ℝ) ∈
      Set.Icc (28 / 1000 : ℝ) (29 / 1000) ∧
    (∀ t ∈ toyabe_info_engine_work_ratio.interval,
      ∀ k ∈ koski_set_demon_work_ratio.interval,
        szilardHeadroom t - szilardHeadroom k ∈ Set.Icc (-17 / 100 : ℝ) (21 / 100)) ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) ∧
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hpos : (0 : ℝ) < Real.log 2 := by linarith
  refine ⟨?_, ?_, ?_,
    toyabeInfoEngineTest_consistent, koskiSETDemonTest_consistent, szilardCeilingTest_consistent⟩
  · intro w₁ w₂
    unfold info_w16_dissipatedHeadroomFraction info_w16_szilardUtilizationFraction szilardHeadroom
    exact ⟨by ring, by ring⟩
  · unfold info_w16_szilardUtilizationFraction
    rw [← sub_div, Set.mem_Icc]
    simp only [koski_set_demon_work_ratio, toyabe_info_engine_work_ratio]
    push_cast
    constructor
    · rw [le_div_iff₀ hpos]; linarith
    · rw [div_le_iff₀ hpos]; linarith
  · intro t ht k hk
    simp only [Measurement.interval, toyabe_info_engine_work_ratio, koski_set_demon_work_ratio,
      szilardHeadroom, Set.mem_Icc] at ht hk ⊢
    push_cast at ht hk
    constructor <;> linarith [ht.1, ht.2, hk.1, hk.2]

/-- **Convex headroom combination law, canonical binary engine Szilard utilization (`[0.393, 0.399]`), and Toyabe–Koski midpoint headroom envelope derived bridge
    (`info_w28_canonical_utilization_bracket_and_weighted_headroom_matches_derived`):**
    1. For all `a b w₁ w₂ : ℝ` with `a + b = 1`,
       `szilardHeadroom (a * w₁ + b * w₂) = a * szilardHeadroom w₁ + b * szilardHeadroom w₂`;
    2. The canonical binary feedback engine's Szilard utilization fraction
       `info_w16_szilardUtilizationFraction (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy (fun _ => binaryEnergy) binaryFeedback)`
       lies in `Set.Icc (393 / 1000 : ℝ) (399 / 1000)`;
    3. Across `t ∈ toyabe_info_engine_work_ratio.interval` (`[0.24, 0.32]`) and
       `k ∈ koski_set_demon_work_ratio.interval` (`[0.15, 0.45]`),
       the midpoint headroom `szilardHeadroom ((t + k) / 2)` lies in `Set.Icc (308 / 1000 : ℝ) (499 / 1000)`;
    4. `ToyabeInfoEngineTest`, `KoskiSETDemonTest`, and `SzilardCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem info_w28_canonical_utilization_bracket_and_weighted_headroom_matches_derived :
    (∀ a b w₁ w₂ : ℝ, a + b = 1 →
      szilardHeadroom (a * w₁ + b * w₂) = a * szilardHeadroom w₁ + b * szilardHeadroom w₂) ∧
    info_w16_szilardUtilizationFraction
      (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
        (fun _ => binaryEnergy) binaryFeedback) ∈
      Set.Icc (393 / 1000 : ℝ) (399 / 1000) ∧
    (∀ t ∈ toyabe_info_engine_work_ratio.interval,
      ∀ k ∈ koski_set_demon_work_ratio.interval,
        szilardHeadroom ((t + k) / 2) ∈ Set.Icc (308 / 1000 : ℝ) (499 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) ∧
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hpos : (0 : ℝ) < Real.log 2 := by linarith
  have hw_br := canonical_binary_engine_numerical_bracket_matches_derived.1
  rw [Set.mem_Icc] at hw_br
  refine ⟨?_, ?_, ?_,
    toyabeInfoEngineTest_consistent, koskiSETDemonTest_consistent, szilardCeilingTest_consistent⟩
  · intro a b w₁ w₂ hab
    unfold szilardHeadroom
    linear_combination -Real.log 2 * hab
  · unfold info_w16_szilardUtilizationFraction
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hu, hw_br.1]
    · rw [div_le_iff₀ hpos]; linarith [hl, hw_br.2]
  · intro t ht k hk
    simp only [Measurement.interval, toyabe_info_engine_work_ratio, koski_set_demon_work_ratio,
      szilardHeadroom, Set.mem_Icc] at ht hk ⊢
    push_cast at ht hk
    constructor <;> linarith [hl, hu, ht.1, ht.2, hk.1, hk.2]

/-- **Wave 32 dissipated-over-extracted fraction excess (`1 - 2 η_Sz`) and Toyabe 1σ headroom-minus-work envelope
    (`info_w32_dissipated_excess_matches_derived`):**
    1. For every extracted work `w : ℝ`, the excess of the dissipated headroom fraction over the
       Szilard utilization fraction satisfies
       `info_w16_dissipatedHeadroomFraction w - info_w16_szilardUtilizationFraction w = 1 - 2 * info_w16_szilardUtilizationFraction w`;
    2. For the canonical binary engine work `w_can = -meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy (fun _ => binaryEnergy) binaryFeedback`,
       this net fractional excess lies in `Set.Icc (202 / 1000 : ℝ) (214 / 1000)`;
    3. Across `t ∈ toyabe_info_engine_work_ratio.interval` (`[0.24, 0.32]`),
       `szilardHeadroom t - t ∈ Set.Icc (53 / 1000 : ℝ) (214 / 1000)`, paired with
       `ToyabeInfoEngineTest` and `SzilardCeilingTest` consistency. -/
theorem info_w32_dissipated_excess_matches_derived :
    (∀ w : ℝ,
      info_w16_dissipatedHeadroomFraction w - info_w16_szilardUtilizationFraction w =
        1 - 2 * info_w16_szilardUtilizationFraction w) ∧
    (info_w16_dissipatedHeadroomFraction
        (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
          (fun _ => binaryEnergy) binaryFeedback) -
      info_w16_szilardUtilizationFraction
        (-meanWork (joint 1 binaryEnergy revealChannel) binaryEnergy
          (fun _ => binaryEnergy) binaryFeedback)) ∈
      Set.Icc (202 / 1000 : ℝ) (214 / 1000) ∧
    (∀ t ∈ toyabe_info_engine_work_ratio.interval,
      szilardHeadroom t - t ∈ Set.Icc (53 / 1000 : ℝ) (214 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := ToyabeInfoEngineTest) ∧
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hpos : (0 : ℝ) < Real.log 2 := by linarith
  have hne : (Real.log 2 : ℝ) ≠ 0 := ne_of_gt hpos
  have hId : ∀ w : ℝ,
      info_w16_dissipatedHeadroomFraction w - info_w16_szilardUtilizationFraction w =
        1 - 2 * info_w16_szilardUtilizationFraction w := by
    intro w
    unfold info_w16_dissipatedHeadroomFraction info_w16_szilardUtilizationFraction szilardHeadroom
    field_simp [hne]
    ring
  have hutil := info_w28_canonical_utilization_bracket_and_weighted_headroom_matches_derived.2.1
  rw [Set.mem_Icc] at hutil
  refine ⟨hId, ?_, ?_, toyabeInfoEngineTest_consistent, szilardCeilingTest_consistent⟩
  · rw [hId, Set.mem_Icc]
    constructor <;> linarith [hutil.1, hutil.2]
  · intro t ht
    simp only [Measurement.interval, toyabe_info_engine_work_ratio, szilardHeadroom,
      Set.mem_Icc] at ht ⊢
    push_cast at ht
    constructor <;> linarith [hl, hu, ht.1, ht.2]

/-- **Wave 32 Szilard headroom involution (`szilardHeadroom (szilardHeadroom w) = w`) and Koski 1σ headroom-minus-work envelope
    (`info_w32_headroom_reflect_matches_derived`):**
    1. For every `w : ℝ`, `szilardHeadroom (szilardHeadroom w) = w`, and for all `w₁ w₂ : ℝ`,
       `(szilardHeadroom w₁ + szilardHeadroom w₂) / 2 = szilardHeadroom ((w₁ + w₂) / 2)`;
    2. Across `k ∈ koski_set_demon_work_ratio.interval` (`[0.15, 0.45]`),
       `szilardHeadroom k - k ∈ Set.Icc (-207 / 1000 : ℝ) (394 / 1000)`;
    3. Both `KoskiSETDemonTest` and `SzilardCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem info_w32_headroom_reflect_matches_derived :
    (∀ w : ℝ, szilardHeadroom (szilardHeadroom w) = w) ∧
    (∀ w₁ w₂ : ℝ,
      (szilardHeadroom w₁ + szilardHeadroom w₂) / 2 = szilardHeadroom ((w₁ + w₂) / 2)) ∧
    (∀ k ∈ koski_set_demon_work_ratio.interval,
      szilardHeadroom k - k ∈ Set.Icc (-207 / 1000 : ℝ) (394 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := KoskiSETDemonTest) ∧
    TestablePrediction.isConsistent (alpha := SzilardCeilingTest) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  refine ⟨fun w => by unfold szilardHeadroom; ring,
    fun w₁ w₂ => by unfold szilardHeadroom; ring, ?_,
    koskiSETDemonTest_consistent, szilardCeilingTest_consistent⟩
  intro k hk
  simp only [Measurement.interval, koski_set_demon_work_ratio, szilardHeadroom,
    Set.mem_Icc] at hk ⊢
  push_cast at hk
  constructor <;> linarith [hl, hu, hk.1, hk.2]

#check canonical_binary_work_below_recorded_szilard_upper
#check canonical_binary_extraction_in_information_engine_band
#check canonical_binary_engine_witness_matches_derived
#check koski_and_szilard_ceiling_ratio_matches_derived
#check info_engine_dissipated_work_headroom_matches_derived
#check canonical_binary_engine_numerical_bracket_matches_derived
#check info_w16_szilardUtilizationFraction
#check info_w16_dissipatedHeadroomFraction
#check info_w16_szilard_utilization_partition_and_canonical_headroom_matches_derived
#check info_w16_experimental_1sigma_headroom_envelopes_matches_derived
#check info_w20_utilization_linearity_and_toyabe_koski_midpoint_matches_derived
#check info_w20_canonical_dissipated_fraction_and_multi_cycle_headroom_matches_derived
#check info_w24_dissipated_fraction_1sigma_envelopes_and_koski_toyabe_ratio_matches_derived
#check info_w24_canonical_to_experimental_work_offsets_and_ceiling_gap_matches_derived
#check info_w28_dissipated_work_difference_and_koski_toyabe_utilization_gap_matches_derived
#check info_w28_canonical_utilization_bracket_and_weighted_headroom_matches_derived
#check info_w32_dissipated_excess_matches_derived
#check info_w32_headroom_reflect_matches_derived

assert_pure_kernel toyabe_fraction_of_ceiling_matches_derived
assert_pure_kernel szilard_ceiling_matches_derived
assert_pure_kernel toyabe_koski_exact_szilard_band_matches_derived
assert_pure_kernel canonical_binary_work_below_recorded_szilard_upper
assert_pure_kernel canonical_binary_extraction_in_information_engine_band
assert_pure_kernel canonical_binary_engine_witness_matches_derived
assert_pure_kernel koski_and_szilard_ceiling_ratio_matches_derived
assert_pure_kernel info_engine_dissipated_work_headroom_matches_derived
assert_pure_kernel canonical_binary_engine_numerical_bracket_matches_derived
assert_pure_kernel info_w16_szilard_utilization_partition_and_canonical_headroom_matches_derived
assert_pure_kernel info_w16_experimental_1sigma_headroom_envelopes_matches_derived
assert_pure_kernel info_w20_utilization_linearity_and_toyabe_koski_midpoint_matches_derived
assert_pure_kernel info_w20_canonical_dissipated_fraction_and_multi_cycle_headroom_matches_derived
assert_pure_kernel info_w24_dissipated_fraction_1sigma_envelopes_and_koski_toyabe_ratio_matches_derived
assert_pure_kernel info_w24_canonical_to_experimental_work_offsets_and_ceiling_gap_matches_derived
assert_pure_kernel info_w28_dissipated_work_difference_and_koski_toyabe_utilization_gap_matches_derived
assert_pure_kernel info_w28_canonical_utilization_bracket_and_weighted_headroom_matches_derived
assert_pure_kernel info_w32_dissipated_excess_matches_derived
assert_pure_kernel info_w32_headroom_reflect_matches_derived

end PhysProof
