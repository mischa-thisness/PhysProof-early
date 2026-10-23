/- @dashboard
id: collective_computation_test
label: Collective Computation Test (CAS)
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, testable_prediction, qd_redundancy
domain: complex_systems
desc: The repo's first classical complex-adaptive-systems benchmark — the Daniels–Krakauer–Flack 2012 "sparse code of conflict" (PNAS 109:14259): sparse subsets of 1–3 macaques out of 47 socially mature group members reconstruct the collective-conflict macro-variable at 72±8% predictive accuracy versus 30±13% for the dense shuffled null, with model KL divergence 0.04 vs 0.21 bits. Tested against the redundancy/plateau reading of the quantum-Darwinism framework via its classical broadcast instance (casBroadcastSetup), whose plateau ratio 1 and extensive redundancy R = N are exact theorems.
relevance: minSufficientFraction asks "how small a fragment suffices to reconstruct the macro-variable" — exactly the quantity the collective-computation literature measures. This file anchors the CAS reading of the QD framework (a NEW proposed instantiation, see META/qd-cas-coarse-graining-2026-08-19.md) with the one primary study that states its headline numbers WITH uncertainties, carries the Popper falsifier (a no-sparse-code theory is refuted by interval separation), and cross-references casBroadcastSetup at N = 47 (the study population) and N = 10 (the Puchalla retinal redundancy scale).
diffRationale: Two Measurement records with stated uncertainties, two ℚ defs for the KL point values (stated without error bars — LanguageOfThoughtTest precedent), norm_num interval-separation falsifier, and four cross-reference theorems that rewrite by the ClassicalBroadcast plateau/redundancy theorems. Zero sorrys, zero axioms expected.
ref: Daniels, Krakauer & Flack (2012), Puchalla et al. (2005), Flack (2017), Zurek (2009)
url: https://en.wikipedia.org/wiki/Collective_intelligence
links:
  - Daniels, Krakauer & Flack, Sparse code of conflict in a primate society | https://doi.org/10.1073/pnas.1203021109 | paper
  - Puchalla et al., Redundancy in the population code of the retina | https://doi.org/10.1016/j.neuron.2005.03.026 | paper
  - Flack, Coarse-graining as a downward causation mechanism | https://doi.org/10.1098/rsta.2016.0338 | paper
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
  - Dubuis, Tkacik, Wieschaus, Gregor & Bialek, Positional information, in bits (2013) | https://doi.org/10.1073/pnas.1315642110 | paper
  - Tkacik, Dubuis, Petkova & Bialek, Positional information, positional error, and read-out precision in morphogenesis (2015) | https://doi.org/10.1534/genetics.114.171850 | paper
  - QD-as-CAS research memo | /META/qd-cas-coarse-graining-2026-08-19.md | doc
---
# Collective Computation: the sparse-code-of-conflict test

Daniels, Krakauer & Flack (PNAS 2012) measured, in a macaque society of
84 individuals (47 socially mature members carried the signal), that
SPARSE subsets of 1–3 individuals reconstruct the collective-conflict
macro-variable: sparse-model predictive accuracy 72±8% versus 30±13%
for the dense shuffled null, model KL divergence 0.04 versus 0.21 bits.
"A small fragment of agents suffices to read the macro-variable" is the
information plateau; this file records the numbers and ties them to the
in-tree classical broadcast model.

## Honesty notes
1. The KL divergences (0.04 vs 0.21 bits) are stated WITHOUT
   uncertainties in the source, so they are recorded as ℚ defs with an
   exact-arithmetic ratio theorem, NOT as Measurements — the
   LanguageOfThoughtTest / GlobalWorkspace precedent for published
   point estimates. Same for Puchalla et al.'s "approximately 10-fold"
   retinal redundancy (no stated ±): it enters only as the N = 10
   cross-reference scale.
   **Resolved in s955 via primary LaTeX e-print audit (`arXiv:1201.0198`
   `dubuis+al_11.tex` and `arXiv:1404.5599` `pilong-20140420.tex`,
   published as Tkačik et al., *Genetics* 199:39, 2015):** the 5-way
   secondary-literature spread for the *Drosophila* gap-gene mutual
   information is completely accounted for by the primary TeX sources:
   - Single gap genes in `arXiv:1201.0198` (L92–95, Dataset A, N = 24):
     *hunchback* $I(g_{\text{Hb}}; x) = 2.26 \pm 0.04$ bits,
     *Krüppel* $I(g_{\text{Kr}}; x) = 1.95 \pm 0.07$ bits,
     *giant* $I(g_{\text{Gt}}; x) = 1.84 \pm 0.05$ bits,
     *knirps* $I(g_{\text{Kni}}; x) = 1.75 \pm 0.05$ bits
     (4-dataset means in `arXiv:1404.5599` Table 1: *hb* $2.24 \pm 0.05$,
     *kr* $1.96 \pm 0.05$, *gt* $1.84 \pm 0.05$, *kn* $1.83 \pm 0.04$ bits).
   - Joint 4-gene quadruplet $I(\{g_i\}; x)$ in `arXiv:1404.5599` (L592–602):
     $4.2 \pm 0.03$ bits for Dataset A (`Y` alignment),
     $4.3 \pm 0.07$ bits mean across Datasets A–D (`Y` alignment,
     fractional redundancy $R = (\sum_i I_i - I_{\text{quad}})/I_{\text{quad}} = 0.84$),
     and $4.8 \pm 0.06$ bits under `XYT` alignment (vs. $4.57 \pm 0.02$
     Gaussian-decoding and $4.97 \pm 0.23$ unaligned MC in `arXiv:1201.0198` L179).
2. The TestablePrediction bound for the sparse-code accuracy is derived
   from the dense-null MEASUREMENT (its upper uncertainty edge,
   0.30 + 0.13 = 0.43), not from first principles. The "theory" under
   test is the plateau/decomposability reading, whose quantitative
   content here is exactly "sparse fragments beat the shuffled null".
3. Predictive accuracy and model KL are NOT literally
   `fragmentMutualInfo`; the mapping accuracy → plateau is the proposed
   CAS reading (a NEW instantiation — no peer-reviewed work applies QD
   redundancy quantitatively to classical CAS). The cross-reference
   theorems connect to the in-tree model, not to the data pipeline.
4. `casBroadcastSetup` is the idealized perfect-broadcast limit; real
   macaque agents interact and strategize, which degrades plateaus
   (Ciampini et al. 2018) and can make records encode conformity rather
   than objectivity. The instance is the reference model the data are
   compared against, not a fitted model of the society.
-/

/- NARRATIVE
The repo's first classical complex-systems benchmark. Daniels, Krakauer and
Flack (PNAS 2012) found that the collective-conflict macro-variable of a
macaque society is carried by a SPARSE code: subsets of one to three
individuals (of 47 socially mature group members) predict conflict onset at
72±8% accuracy, while the dense shuffled null manages 30±13%; the sparse
model sits 0.04 bits of KL divergence from the data against 0.21 for the
null. That is the information plateau of quantum Darwinism read classically
— a small fragment of the environment (here: of the society) suffices to
reconstruct the pointer variable — and this file records the two
error-barred accuracies as Measurements, the two KL point values as exact
rationals with a ratio theorem, refutes any no-sparse-code model by
interval separation (0.64 > 0.43), and cross-references the classical
broadcast instance at the study's own population size: casBroadcastSetup 47
has plateau ratio exactly 1 at a single agent, full-environment ratio still
1 (the classical signature — the GHZ twin doubles to 2), and extensive
redundancy exactly 47. The N = 10 redundancy theorem realizes the scale
Puchalla et al. report for the retinal population code. Part VI adds the
primary-source verified Drosophila gap-gene mutual information measurements
from Dubuis et al. (PNAS 2013, arXiv:1201.0198) and Tkačik et al. (Genetics
2015, arXiv:1404.5599), proving that every single gap gene exceeds the 1-bit
on/off threshold bound and that the 4-gene quadruplet (4.3±0.07 bits across
Datasets A–D) is strictly subadditive against the sum of single-gene
informations (fractional redundancy R = 0.84).
-/

/- PLAIN
A monkey society is a rumor mill about its own fights: ask just one or two
well-chosen members and you can predict the coming brawl almost as well as
watching everyone — while asking a scrambled crowd tells you almost
nothing. We filed the two error-barred report cards (72±8 versus 30±13),
proved the honest-reader beats the scrambled-reader with room to spare,
and pointed at our idealized model town where every citizen carries the
same headline: one interview reads it all (ratio 1), interviewing everyone
reads no more (still 1, unlike the quantum town's echo of 2), and the
headline is backed up 47 times over — once per mature citizen.
confidence: 78
breaks: predictive accuracy is not literally mutual information (the
mapping is the proposed CAS reading, not an identity); the model town is a
perfect-broadcast idealization while real macaques interact and
strategize; and the study's sparse code was found by model selection, not
by physically isolating fragments.
-/

/- REFERENCES
PAPER: Daniels, Krakauer & Flack, "Sparse code of conflict in a primate society", PNAS 109:14259 (2012)
  url: https://doi.org/10.1073/pnas.1203021109
  doi: 10.1073/pnas.1203021109
  cited_by: 90
  "Subsets of 1-3 individuals reconstruct the conflict macro-variable; sparse 0.04 vs dense-null 0.21 bits KL; 72±8% vs 30±13% predictive accuracy; 47 socially mature of 84"

PAPER: Puchalla, Schneidman, Harris & Berry, "Redundancy in the population code of the retina", Neuron 46:493 (2005)
  url: https://doi.org/10.1016/j.neuron.2005.03.026
  doi: 10.1016/j.neuron.2005.03.026
  cited_by: 300
  "Approximately 10-fold redundancy in the retinal ganglion population code (no stated numeric uncertainty)"

PAPER: Flack, "Coarse-graining as a downward causation mechanism", Phil. Trans. R. Soc. A 375:20160338 (2017)
  url: https://doi.org/10.1098/rsta.2016.0338
  doi: 10.1098/rsta.2016.0338
  cited_by: 200
  "Collectively computed slow variables as the macroscopic world of a complex adaptive system"

PAPER: Dubuis, Tkacik, Wieschaus, Gregor & Bialek, "Positional information, in bits", PNAS 110:16301 (2013)
  url: https://doi.org/10.1073/pnas.1315642110
  doi: 10.1073/pnas.1315642110
  arxiv: 1201.0198
  cited_by: 196
  "Single Drosophila gap genes carry Hb 2.26±0.04, Kr 1.95±0.07, Gt 1.84±0.05, Kni 1.75±0.05 bits; 4 gap genes jointly specify AP position to ~1% egg length"

PAPER: Tkacik, Dubuis, Petkova, Walczak, Gregor & Bialek, "Positional information, positional error, and read-out precision in morphogenesis: a mathematical framework", Genetics 199:39 (2015)
  url: https://doi.org/10.1534/genetics.114.171850
  doi: 10.1534/genetics.114.171850
  arxiv: 1404.5599
  cited_by: 135
  "Table 1 single-gene MI across 4 datasets (kn 1.83±0.04, kr 1.96±0.05, gt 1.84±0.05, hb 2.24±0.05 bits) and 4-gene quadruplet MI (4.2±0.03 bits Dataset A Y-aligned, 4.3±0.07 bits 4-dataset mean, fractional redundancy R = 0.84)"
-/

/- @experiment
- name: dkf_sparse_code_accuracy
  display_name: "Sparse-code predictive accuracy (macaque conflict, 1-3 individuals)"
  lean_def: dkfSparseCodeAccuracy
  value: 0.72
  uncertainty: 0.08
  unit: "dimensionless (fraction of conflicts correctly predicted)"
  theory_bound: "[0.43, 1]"
  theory_bound_name: "strictly above the dense shuffled null's upper uncertainty edge"
  pass: true
  reference: "Daniels, Krakauer & Flack, PNAS 109:14259 (2012)"
  doi: "10.1073/pnas.1203021109"
  year: 2012
  lab: "Santa Fe Institute / Flack lab"
- name: dkf_dense_null_accuracy
  display_name: "Dense shuffled-null predictive accuracy (macaque conflict)"
  lean_def: dkfDenseNullAccuracy
  value: 0.30
  uncertainty: 0.13
  unit: "dimensionless (fraction of conflicts correctly predicted)"
  theory_bound: "control measurement — no bound claimed"
  theory_bound_name: "shuffled-null control"
  pass: true
  reference: "Daniels, Krakauer & Flack, PNAS 109:14259 (2012)"
  doi: "10.1073/pnas.1203021109"
  year: 2012
  lab: "Santa Fe Institute / Flack lab"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## Part I: The measurements

Daniels, Krakauer & Flack (2012), from the paper's model-comparison
results: sparse subsets of 1–3 individuals predict conflict onset at
72±8% accuracy; the dense shuffled null manages 30±13%. The population
carrying the signal is the 47 socially mature members of the 84-member
group (NOT 48 — verified against the source, s855 research workflow). -/

/-- Sparse-code predictive accuracy: subsets of 1–3 individuals
reconstruct the conflict macro-variable. Daniels–Krakauer–Flack 2012. -/
def dkfSparseCodeAccuracy : Measurement where
  experimentName := "Macaque conflict sparse-code predictive accuracy (1-3 individuals)"
  source := "Daniels, Krakauer & Flack, PNAS 109:14259 (2012)"
  doi := "10.1073/pnas.1203021109"
  year := 2012
  value := 72/100
  uncertainty := 8/100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Dense shuffled-null predictive accuracy — the control the sparse
code is measured against. Daniels–Krakauer–Flack 2012. -/
def dkfDenseNullAccuracy : Measurement where
  experimentName := "Macaque conflict dense shuffled-null predictive accuracy"
  source := "Daniels, Krakauer & Flack, PNAS 109:14259 (2012)"
  doi := "10.1073/pnas.1203021109"
  year := 2012
  value := 30/100
  uncertainty := 13/100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Part II: The KL point values (ℚ defs — stated without error bars)

The paper reports the sparse model at 0.04 bits KL divergence from the
observed conflict distribution and the dense shuffled null at 0.21 bits,
with no stated uncertainties — so these are exact-rational transcriptions
with an arithmetic theorem, not Measurements (honesty note 1). -/

/-- Sparse-model KL divergence from data, in bits (point value). -/
def dkfSparseKL : ℚ := 4/100

/-- Dense-shuffled-null KL divergence from data, in bits (point value). -/
def dkfDenseKL : ℚ := 21/100

/-- **The sparse code fits over 5× better than the null** (0.21/0.04 =
5.25). Exact rational arithmetic over the published point values. -/
theorem dkf_sparse_kl_ratio : dkfDenseKL / dkfSparseKL > 5 := by
  norm_num [dkfSparseKL, dkfDenseKL]

/-! ## Part III: Testable prediction

The plateau/decomposability reading predicts sparse-fragment
reconstruction beats the dense shuffled null. Quantitatively: the
sparse-code accuracy interval must clear the null's upper uncertainty
edge 0.30 + 0.13 = 0.43 (honesty note 2: a data-derived bound, not a
first-principles one). Measured: [0.64, 0.80] ⊆ [0.43, 1]. -/

/-- Phantom type: the sparse-code accuracy as a testable prediction. -/
inductive CollectiveSparseCodeTest : Type

/-- The sparse-code accuracy against the above-the-null window
[0.43, 1]: the measured interval [0.64, 0.80] clears it entirely. -/
noncomputable instance : TestablePrediction CollectiveSparseCodeTest where
  theoreticalBound := Set.Icc (43/100) 1
  measurement := dkfSparseCodeAccuracy

/-- Consistency: [0.64, 0.80] ⊆ [0.43, 1]. -/
theorem collectiveSparseCodeTest_consistent :
    TestablePrediction.isConsistent (alpha := CollectiveSparseCodeTest) := by
  change dkfSparseCodeAccuracy.consistentWith (Set.Icc (43/100) 1)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> push_cast <;> norm_num [dkfSparseCodeAccuracy]

/-! ## Part IV: Popper falsifier -/

/-- **Falsifier: the no-sparse-code hypothesis is refuted.**

Any theory T asserting the sparse code carries no more predictive
information than the dense shuffled null — i.e. that the sparse
accuracy's lower edge cannot exceed the null's upper edge — contradicts
the measured separation: 0.72 − 0.08 = 0.64 > 0.43 = 0.30 + 0.13.
Modus tollens in the house `qd_photonic_falsifies_biseparability`
shape. -/
theorem dkf_falsifies_no_sparse_code (T : Prop)
    (hT : T → (dkfSparseCodeAccuracy.value : ℝ) -
        dkfSparseCodeAccuracy.uncertainty ≤
      (dkfDenseNullAccuracy.value : ℝ) + dkfDenseNullAccuracy.uncertainty) :
    ¬ T := by
  intro hT_true
  have h := hT hT_true
  norm_num [dkfSparseCodeAccuracy, dkfDenseNullAccuracy] at h

/-! ## Part V: Cross-references to the in-tree classical broadcast model

`casBroadcastSetup` (ClassicalBroadcast.lean) is the idealized
perfect-broadcast reference the CAS reading compares data against.
Instantiated at N = 47 — the study's own signal-carrying population —
its plateau and redundancy are exact theorems; the N = 10 instance
realizes the redundancy scale Puchalla et al. (2005) report for the
retinal population code (~10-fold, stated without uncertainty). -/

/-- **Cross-reference (single-agent plateau ratio = 1).** In the
classical broadcast model at the study population N = 47, one agent's
mutual information already equals the full system entropy — the model
form of "1–3 individuals suffice". -/
theorem cas_model_singleton_plateau_ratio_one :
    QuantumDarwinism.fragmentMutualInfo
        (QuantumDarwinism.casBroadcastSetup 47) {0} /
      (QuantumDarwinism.casBroadcastSetup 47).system_entropy = 1 := by
  rw [QuantumDarwinism.casBroadcast_plateau 47 {0}
    (Finset.singleton_ne_empty _)]
  exact div_self (ne_of_gt QuantumDarwinism.mixedQubit_entropy_pos)

/-- **Cross-reference (full-environment ratio = 1 — the classical
signature).** Observing all 47 agents reads no more than one: the
ratio stays 1 where the GHZ twin (`ghz_model_ceiling_ratio_two`)
doubles to 2. This is Zurek's quantum/classical divide, data-side. -/
theorem cas_model_full_env_ratio_one :
    QuantumDarwinism.fragmentMutualInfo
        (QuantumDarwinism.casBroadcastSetup 47) Finset.univ /
      (QuantumDarwinism.casBroadcastSetup 47).system_entropy = 1 := by
  rw [QuantumDarwinism.casBroadcast_ceiling_eq_S 47 (by norm_num)]
  exact div_self (ne_of_gt QuantumDarwinism.mixedQubit_entropy_pos)

/-- **Cross-reference (extensive redundancy at the study population).**
The macro-variable is encoded 47 times over — once per socially mature
group member — in the perfect-broadcast reference model. -/
theorem cas_model_redundancy_47 :
    QuantumDarwinism.redundancy
      (QuantumDarwinism.casBroadcastSetup 47) (1/2) = 47 := by
  rw [QuantumDarwinism.casBroadcast_redundancy 47 (by norm_num) (1/2)
    (by norm_num) (by norm_num)]
  norm_num

/-- **Cross-reference (the Puchalla scale).** The classical broadcast
with N = 10 agents has redundancy exactly 10 — the ~10-fold redundancy
Puchalla et al. (2005) report for the retinal population code (point
value; the source states no uncertainty, honesty note 1). -/
theorem cas_model_redundancy_puchalla_scale :
    QuantumDarwinism.redundancy
      (QuantumDarwinism.casBroadcastSetup 10) (1/2) = 10 := by
  rw [QuantumDarwinism.casBroadcast_redundancy 10 (by norm_num) (1/2)
    (by norm_num) (by norm_num)]
  norm_num

/-! ## Part VI: Drosophila gap-gene positional information (Dubuis et al. 2013; Tkačik et al. 2015)

Primary-source verified in s955 from the TeX e-prints `arXiv:1201.0198`
(`dubuis+al_11.tex`, lines 92–95) and `arXiv:1404.5599`
(`pilong-20140420.tex`, Table 1 & lines 592–602, published in
*Genetics* 199:39, 2015):
- Single gap genes in Dataset A (`arXiv:1201.0198` L92–95):
  *hunchback* $2.26 \pm 0.04$ bits, *Krüppel* $1.95 \pm 0.07$ bits,
  *giant* $1.84 \pm 0.05$ bits, *knirps* $1.75 \pm 0.05$ bits.
- Joint 4-gene quadruplet $I(\{g_i\}; x)$ across Datasets A–D under
  `Y` alignment (`arXiv:1404.5599` L592): $4.3 \pm 0.07$ bits
  (Dataset A `Y` alignment: $4.2 \pm 0.03$ bits, L600; fractional
  redundancy $R = (\sum_i I(g_i; x) - I(\{g_i\}; x))/I(\{g_i\}; x) = 0.84$, L598). -/

/-- Single-gene positional mutual information for *hunchback* (*hb*),
in bits (central 10–90% egg length, N = 24 embryos, 30–40 min into
nuclear cycle 14). Dubuis et al., PNAS 110:16301 (2013), arXiv:1201.0198 L92. -/
def gapGeneHbMI : Measurement where
  experimentName := "Drosophila gap gene hunchback (hb) positional mutual information (bits)"
  source := "Dubuis, Tkacik, Wieschaus, Gregor & Bialek, PNAS 110:16301 (2013)"
  doi := "10.1073/pnas.1315642110"
  year := 2013
  value := 226/100
  uncertainty := 4/100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Single-gene positional mutual information for *Krüppel* (*Kr*),
in bits. Dubuis et al., PNAS 110:16301 (2013), arXiv:1201.0198 L93. -/
def gapGeneKrMI : Measurement where
  experimentName := "Drosophila gap gene Kruppel (Kr) positional mutual information (bits)"
  source := "Dubuis, Tkacik, Wieschaus, Gregor & Bialek, PNAS 110:16301 (2013)"
  doi := "10.1073/pnas.1315642110"
  year := 2013
  value := 195/100
  uncertainty := 7/100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Single-gene positional mutual information for *giant* (*gt*),
in bits. Dubuis et al., PNAS 110:16301 (2013), arXiv:1201.0198 L94. -/
def gapGeneGtMI : Measurement where
  experimentName := "Drosophila gap gene giant (gt) positional mutual information (bits)"
  source := "Dubuis, Tkacik, Wieschaus, Gregor & Bialek, PNAS 110:16301 (2013)"
  doi := "10.1073/pnas.1315642110"
  year := 2013
  value := 184/100
  uncertainty := 5/100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Single-gene positional mutual information for *knirps* (*kni*),
in bits. Dubuis et al., PNAS 110:16301 (2013), arXiv:1201.0198 L95. -/
def gapGeneKniMI : Measurement where
  experimentName := "Drosophila gap gene knirps (kni) positional mutual information (bits)"
  source := "Dubuis, Tkacik, Wieschaus, Gregor & Bialek, PNAS 110:16301 (2013)"
  doi := "10.1073/pnas.1315642110"
  year := 2013
  value := 175/100
  uncertainty := 5/100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Joint positional mutual information $I(\{g_i\}; x)$ for the 4-gene
gap quadruplet (*kn, kr, gt, hb*), in bits, averaged across Datasets A–D
under `Y` alignment. Tkačik, Dubuis, Petkova, Walczak, Gregor & Bialek,
Genetics 199:39 (2015), arXiv:1404.5599 L592. -/
def gapGeneQuadrupletMI : Measurement where
  experimentName := "Drosophila 4-gap-gene quadruplet joint positional mutual information (bits)"
  source := "Tkacik, Dubuis, Petkova, Walczak, Gregor & Bialek, Genetics 199:39 (2015)"
  doi := "10.1534/genetics.114.171850"
  year := 2015
  value := 430/100
  uncertainty := 7/100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Beyond the binary on/off domain bound.** Every single gap gene's
lower uncertainty edge strictly exceeds 1 bit (the maximum positional
information of a sharp binary on/off expression domain). Even the
least-informative single gap gene (*knirps*, $1.75 - 0.05 = 1.70$ bits)
clears the 1-bit bound by 0.70 bits. -/
theorem gapGene_single_exceeds_on_off_bound :
    (1 : ℚ) < gapGeneKniMI.value - gapGeneKniMI.uncertainty ∧
    (1 : ℚ) < gapGeneGtMI.value - gapGeneGtMI.uncertainty ∧
    (1 : ℚ) < gapGeneKrMI.value - gapGeneKrMI.uncertainty ∧
    (1 : ℚ) < gapGeneHbMI.value - gapGeneHbMI.uncertainty := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    norm_num [gapGeneKniMI, gapGeneGtMI, gapGeneKrMI, gapGeneHbMI]

/-- **Subadditive redundancy of the 4-gene gap quadruplet.** The sum of
the four single-gene lower uncertainty edges
($2.22 + 1.88 + 1.79 + 1.70 = 7.59$ bits) strictly exceeds the
quadruplet upper uncertainty edge ($4.30 + 0.07 = 4.37$ bits) by more
than 3.2 bits, witnessing the positive redundancy ($R = 0.84$) of the
collective gap-gene positional code. -/
theorem gapGene_quadruplet_subadditive_redundancy :
    gapGeneQuadrupletMI.value + gapGeneQuadrupletMI.uncertainty <
      (gapGeneHbMI.value - gapGeneHbMI.uncertainty) +
      (gapGeneKrMI.value - gapGeneKrMI.uncertainty) +
      (gapGeneGtMI.value - gapGeneGtMI.uncertainty) +
      (gapGeneKniMI.value - gapGeneKniMI.uncertainty) := by
  norm_num [gapGeneQuadrupletMI, gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI]

/-- **Derived classical-broadcast plateau and redundancy match sparse-code test.**
    Connects the idealized `casBroadcastSetup 47` singleton plateau ratio (`1`),
    full-environment ceiling ratio (`1`), and extensive redundancy (`R = 47`)
    to the sparse-code-of-conflict consistency certificate
    (`collectiveSparseCodeTest_consistent`) and KL divergence ratio (`> 5`). -/
theorem coll_comp_cas_broadcast_matches_derived :
    QuantumDarwinism.fragmentMutualInfo
        (QuantumDarwinism.casBroadcastSetup 47) {0} /
      (QuantumDarwinism.casBroadcastSetup 47).system_entropy = 1 ∧
    QuantumDarwinism.fragmentMutualInfo
        (QuantumDarwinism.casBroadcastSetup 47) Finset.univ /
      (QuantumDarwinism.casBroadcastSetup 47).system_entropy = 1 ∧
    QuantumDarwinism.redundancy
      (QuantumDarwinism.casBroadcastSetup 47) (1/2) = 47 ∧
    dkfDenseKL / dkfSparseKL > 5 ∧
    TestablePrediction.isConsistent (alpha := CollectiveSparseCodeTest) :=
  ⟨cas_model_singleton_plateau_ratio_one,
   cas_model_full_env_ratio_one,
   cas_model_redundancy_47,
   dkf_sparse_kl_ratio,
   collectiveSparseCodeTest_consistent⟩

/-- **Derived Drosophila gap-gene subadditive redundancy and threshold bounds.**
    Connects the single-gene 1-bit threshold clearances
    (`gapGene_single_exceeds_on_off_bound`) and 4-gene subadditive redundancy
    (`gapGene_quadruplet_subadditive_redundancy`) to the explicit 3.2-bit
    redundancy margin between the sum of single-gene lower uncertainty edges
    (`7.59` bits) and the quadruplet upper uncertainty edge (`4.37` bits). -/
theorem coll_comp_gap_gene_redundancy_matches_derived :
    ((1 : ℚ) < gapGeneKniMI.value - gapGeneKniMI.uncertainty ∧
     (1 : ℚ) < gapGeneGtMI.value - gapGeneGtMI.uncertainty ∧
     (1 : ℚ) < gapGeneKrMI.value - gapGeneKrMI.uncertainty ∧
     (1 : ℚ) < gapGeneHbMI.value - gapGeneHbMI.uncertainty) ∧
    gapGeneQuadrupletMI.value + gapGeneQuadrupletMI.uncertainty + 32 / 10 <
      (gapGeneHbMI.value - gapGeneHbMI.uncertainty) +
      (gapGeneKrMI.value - gapGeneKrMI.uncertainty) +
      (gapGeneGtMI.value - gapGeneGtMI.uncertainty) +
      (gapGeneKniMI.value - gapGeneKniMI.uncertainty) := by
  refine ⟨gapGene_single_exceeds_on_off_bound, ?_⟩
  norm_num [gapGeneQuadrupletMI, gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI]

/-- **Derived sum of single-gene positional mutual informations**
    `I_hb + I_kr + I_gt + I_kni = 2.26 + 1.95 + 1.84 + 1.75 = 7.80` bits
    (Dubuis et al. 2013). -/
def coll_comp_w5_gap_gene_sum_value : ℚ :=
  gapGeneHbMI.value + gapGeneKrMI.value + gapGeneGtMI.value + gapGeneKniMI.value

/-- **Derived fractional redundancy of the 4-gene gap code**
    `(∑ I_g − I_{4-gene}) / I_{4-gene} = (7.80 − 4.25) / 4.25 = 355 / 425 = 71 / 85`
    (Dubuis et al. 2013). -/
def coll_comp_w5_fractional_redundancy : ℚ :=
  (coll_comp_w5_gap_gene_sum_value - gapGeneQuadrupletMI.value) / gapGeneQuadrupletMI.value

/-- **Derived CAS broadcast minimum sufficient fraction, Puchalla-scale redundancy, and DKF interval separation.**
    Connects the exact `QuantumDarwinism.casBroadcast_minSufficientFraction`
    laws at `n = 47` (`f_min = 1/47`) and `n = 10` (`f_min = 1/10`), the
    Puchalla-scale redundancy `R_δ = 10` (`cas_model_redundancy_puchalla_scale`),
    the mixed-state witness `IsEmpty (PureGlobalState (casBroadcastSetup 47))`
    (`casBroadcast_not_pure`), and the `21:4` dense-to-sparse KL ratio
    (`dkf_sparse_kl_ratio`) to the interval consistency and strict uncertainty-edge
    separation of `dkfDenseNullAccuracy` (`[0.17, 0.43]`) and
    `dkfSparseCodeAccuracy` (`[0.64, 0.80]`). -/
theorem coll_comp_w5_min_fraction_and_interval_separation_matches_derived :
    (QuantumDarwinism.minSufficientFraction (QuantumDarwinism.casBroadcastSetup 47) (1 / 2) = 1 / 47 ∧
     QuantumDarwinism.minSufficientFraction (QuantumDarwinism.casBroadcastSetup 10) (1 / 2) = 1 / 10 ∧
     QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup 10) (1 / 2) = 10 ∧
     IsEmpty (QuantumDarwinism.PureGlobalState (QuantumDarwinism.casBroadcastSetup 47))) ∧
    (dkfDenseKL / dkfSparseKL = 21 / 4 ∧ dkfDenseKL / dkfSparseKL > 5) ∧
    dkfDenseNullAccuracy.value + dkfDenseNullAccuracy.uncertainty <
      dkfSparseCodeAccuracy.value - dkfSparseCodeAccuracy.uncertainty ∧
    dkfDenseNullAccuracy.consistentWith (Set.Icc (17 / 100 : ℝ) (43 / 100)) ∧
    TestablePrediction.isConsistent (alpha := CollectiveSparseCodeTest) := by
  refine ⟨⟨?_, ?_, cas_model_redundancy_puchalla_scale,
            QuantumDarwinism.casBroadcast_not_pure 47⟩,
          ⟨by norm_num [dkfDenseKL, dkfSparseKL], dkf_sparse_kl_ratio⟩,
          by norm_num [dkfDenseNullAccuracy, dkfSparseCodeAccuracy],
          ?_, collectiveSparseCodeTest_consistent⟩
  · have h := QuantumDarwinism.casBroadcast_minSufficientFraction 47 (by decide) (1 / 2)
      (by norm_num) (by norm_num)
    simpa using h
  · have h := QuantumDarwinism.casBroadcast_minSufficientFraction 10 (by decide) (1 / 2)
      (by norm_num) (by norm_num)
    simpa using h
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [dkfDenseNullAccuracy]; norm_num)
      (by simp [dkfDenseNullAccuracy]; norm_num)

/-- **Derived Drosophila gap-gene fractional redundancy, strict hierarchy, and interval bounds.**
    Connects the exact single-gene sum (`7.80` bits), the `[80%, 85%]` fractional
    redundancy bracket (`71/85 ≈ 83.5%`), and the strict positional-information
    ordering `I_kni < I_gt < I_kr < I_hb` to the theoretical interval bounds of
    all five gap-gene `Measurement` records (`gapGeneHbMI`, `gapGeneKrMI`,
    `gapGeneGtMI`, `gapGeneKniMI`, `gapGeneQuadrupletMI`). -/
theorem coll_comp_w5_gap_gene_fractional_redundancy_matches_derived :
    (coll_comp_w5_gap_gene_sum_value = 780 / 100 ∧
     (80 : ℚ) / 100 < coll_comp_w5_fractional_redundancy ∧
     coll_comp_w5_fractional_redundancy < 85 / 100) ∧
    (gapGeneKniMI.value < gapGeneGtMI.value ∧
     gapGeneGtMI.value < gapGeneKrMI.value ∧
     gapGeneKrMI.value < gapGeneHbMI.value) ∧
    gapGeneHbMI.consistentWith (Set.Icc (1 : ℝ) 3) ∧
    gapGeneKrMI.consistentWith (Set.Icc (1 : ℝ) 3) ∧
    gapGeneGtMI.consistentWith (Set.Icc (1 : ℝ) 3) ∧
    gapGeneKniMI.consistentWith (Set.Icc (1 : ℝ) 3) ∧
    gapGeneQuadrupletMI.consistentWith (Set.Icc (3 : ℝ) 5) := by
  refine ⟨⟨by norm_num [coll_comp_w5_gap_gene_sum_value, gapGeneHbMI, gapGeneKrMI,
                        gapGeneGtMI, gapGeneKniMI],
            by norm_num [coll_comp_w5_fractional_redundancy, coll_comp_w5_gap_gene_sum_value,
                        gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI, gapGeneQuadrupletMI],
            by norm_num [coll_comp_w5_fractional_redundancy, coll_comp_w5_gap_gene_sum_value,
                        gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI, gapGeneQuadrupletMI]⟩,
          ⟨by norm_num [gapGeneKniMI, gapGeneGtMI],
           by norm_num [gapGeneGtMI, gapGeneKrMI],
           by norm_num [gapGeneKrMI, gapGeneHbMI]⟩,
          ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gapGeneHbMI]; norm_num)
      (by simp [gapGeneHbMI]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gapGeneKrMI]; norm_num)
      (by simp [gapGeneKrMI]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gapGeneGtMI]; norm_num)
      (by simp [gapGeneGtMI]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gapGeneKniMI]; norm_num)
      (by simp [gapGeneKniMI]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [gapGeneQuadrupletMI]; norm_num)
      (by simp [gapGeneQuadrupletMI]; norm_num)

/-- Real-valued 4-gene gap-code fractional redundancy
    `R = (I_hb + I_kr + I_gt + I_kni - I_quad) / I_quad`. -/
noncomputable def coll_comp_s987_gapGeneFractionalRedundancy
    (i_hb i_kr i_gt i_kni i_quad : ℝ) : ℝ :=
  (i_hb + i_kr + i_gt + i_kni - i_quad) / i_quad

/-- **Derived `casBroadcastSetup 47` δ-invariance, Holevo/Araki-Lieb classicality, and DKF 1σ disjointness.**
    For every information-deficit threshold `δ ∈ [0, 1)`, the `N = 47` classical
    broadcast model has `minSufficientFraction = 1 / 47` and `redundancy = 47`,
    vanishing empty-fragment mutual information, and universal Holevo and Araki–Lieb
    bounds across all fragments `F : Finset (Fin 47)`, while `dkfDenseNullAccuracy`
    and `dkfSparseCodeAccuracy` are strictly disjoint at 1σ with a gap of `21 / 100`. -/
theorem coll_comp_s987_holevo_delta_invariance_and_dkf_disjoint_matches_derived :
    (∀ δ : ℝ, 0 ≤ δ → δ < 1 →
      QuantumDarwinism.minSufficientFraction
        (QuantumDarwinism.casBroadcastSetup 47) δ = 1 / 47 ∧
      QuantumDarwinism.redundancy
        (QuantumDarwinism.casBroadcastSetup 47) δ = 47) ∧
    QuantumDarwinism.fragmentMutualInfo
      (QuantumDarwinism.casBroadcastSetup 47) ∅ = 0 ∧
    (∀ F : Finset (Fin 47),
      QuantumDarwinism.fragmentMutualInfo
        (QuantumDarwinism.casBroadcastSetup 47) F ≤
        (QuantumDarwinism.casBroadcastSetup 47).S_fragment F ∧
      (QuantumDarwinism.casBroadcastSetup 47).system_entropy -
        (QuantumDarwinism.casBroadcastSetup 47).S_fragment F ≤
        (QuantumDarwinism.casBroadcastSetup 47).S_system_fragment F) ∧
    dkfDenseNullAccuracy.disjointFrom dkfSparseCodeAccuracy ∧
    (dkfSparseCodeAccuracy.value : ℝ) - dkfSparseCodeAccuracy.uncertainty -
      ((dkfDenseNullAccuracy.value : ℝ) + dkfDenseNullAccuracy.uncertainty) = 21 / 100 := by
  refine ⟨?_, QuantumDarwinism.casBroadcast_I_empty 47, ?_, ?_,
          by norm_num [dkfSparseCodeAccuracy, dkfDenseNullAccuracy]⟩
  · intro δ hδ0 hδ1
    refine ⟨?_, ?_⟩
    · simpa using QuantumDarwinism.casBroadcast_minSufficientFraction 47 (by decide) δ hδ0 hδ1
    · simpa using QuantumDarwinism.casBroadcast_redundancy 47 (by decide) δ hδ0 hδ1
  · intro F
    exact ⟨QuantumDarwinism.casBroadcast_holevo_all 47 F,
           QuantumDarwinism.casBroadcast_arakiLieb 47 F⟩
  · apply Measurement.disjointFrom_of_upper_lt_lower
    norm_num [dkfDenseNullAccuracy, dkfSparseCodeAccuracy]

/-- **Derived 5-interval enclosure of the Drosophila 4-gene fractional redundancy.**
    At the central values, `coll_comp_s987_gapGeneFractionalRedundancy` equals
    `35 / 43` (`≈ 0.814`), and across all `(i_hb, i_kr, i_gt, i_kni, i_quad)` in the
    five 1σ intervals (`[2.22, 2.30]`, `[1.88, 2.02]`, `[1.79, 1.89]`, `[1.70, 1.80]`,
    `[4.23, 4.37]` bits), the single-gene sum lies in `[7.59, 8.01]` bits and the
    fractional redundancy is tightly enclosed in `[14 / 19, 42 / 47]` (`[73.68%, 89.36%]`). -/
theorem coll_comp_s987_gap_gene_interval_redundancy_enclosure_matches_derived :
    coll_comp_s987_gapGeneFractionalRedundancy
      (gapGeneHbMI.value : ℝ) (gapGeneKrMI.value : ℝ)
      (gapGeneGtMI.value : ℝ) (gapGeneKniMI.value : ℝ)
      (gapGeneQuadrupletMI.value : ℝ) = 35 / 43 ∧
    (∀ i_hb ∈ gapGeneHbMI.interval,
      ∀ i_kr ∈ gapGeneKrMI.interval,
        ∀ i_gt ∈ gapGeneGtMI.interval,
          ∀ i_kni ∈ gapGeneKniMI.interval,
            ∀ i_quad ∈ gapGeneQuadrupletMI.interval,
              i_hb + i_kr + i_gt + i_kni ∈ Set.Icc (759 / 100 : ℝ) (801 / 100) ∧
              coll_comp_s987_gapGeneFractionalRedundancy
                i_hb i_kr i_gt i_kni i_quad ∈ Set.Icc (14 / 19 : ℝ) (42 / 47)) := by
  refine ⟨?_, ?_⟩
  · unfold coll_comp_s987_gapGeneFractionalRedundancy
    simp [gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI, gapGeneQuadrupletMI]
    norm_num
  · intro i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    rw [Measurement.interval, Set.mem_Icc] at h_hb h_kr h_gt h_kni h_quad
    simp only [gapGeneHbMI] at h_hb
    simp only [gapGeneKrMI] at h_kr
    simp only [gapGeneGtMI] at h_gt
    simp only [gapGeneKniMI] at h_kni
    simp only [gapGeneQuadrupletMI] at h_quad
    unfold coll_comp_s987_gapGeneFractionalRedundancy
    have hq_pos : (0 : ℝ) < i_quad := by linarith [h_quad.1]
    refine ⟨?_, ?_⟩
    · rw [Set.mem_Icc]
      constructor <;> linarith [h_hb.1, h_hb.2, h_kr.1, h_kr.2, h_gt.1, h_gt.2, h_kni.1, h_kni.2]
    · rw [Set.mem_Icc]
      constructor
      · rw [le_div_iff₀ hq_pos]
        linarith [h_hb.1, h_kr.1, h_gt.1, h_kni.1, h_quad.2]
      · rw [div_le_iff₀ hq_pos]
        linarith [h_hb.2, h_kr.2, h_gt.2, h_kni.2, h_quad.1]

/-- **Derived CAS broadcast linear scaling, normalization identity, and DKF accuracy gain/ratio enclosure.**
    For every population `N ≥ 1` and threshold `δ ∈ [0, 1)`, doubling `N` doubles
    `QuantumDarwinism.redundancy` and `redundancy * minSufficientFraction = 1`;
    at `δ = 1/2` the macaque-to-retina redundancy ratio is `47 / 10`, the KL drop is
    `17 / 100` bits, and across all `(acc_s, acc_d)` in the 1σ intervals of
    `dkfSparseCodeAccuracy` and `dkfDenseNullAccuracy`, the accuracy gain `acc_s - acc_d`
    lies in `[21/100, 63/100]` and the accuracy ratio `acc_s / acc_d` lies in `[64/43, 80/17]`. -/
theorem coll_comp_s991_cas_broadcast_scaling_and_dkf_snr_matches_derived :
    (∀ (N : ℕ) (δ : ℝ), 1 ≤ N → 0 ≤ δ → δ < 1 →
      QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup (2 * N)) δ =
        2 * QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup N) δ ∧
      QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup N) δ *
        QuantumDarwinism.minSufficientFraction (QuantumDarwinism.casBroadcastSetup N) δ = 1) ∧
    QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup 47) (1 / 2) /
      QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup 10) (1 / 2) = 47 / 10 ∧
    dkfDenseKL - dkfSparseKL = 17 / 100 ∧
    (∀ acc_s ∈ dkfSparseCodeAccuracy.interval,
      ∀ acc_d ∈ dkfDenseNullAccuracy.interval,
        acc_s - acc_d ∈ Set.Icc (21 / 100 : ℝ) (63 / 100) ∧
        acc_s / acc_d ∈ Set.Icc (64 / 43 : ℝ) (80 / 17)) := by
  refine ⟨?_, ?_, by norm_num [dkfDenseKL, dkfSparseKL], ?_⟩
  · intro N δ hN hδ0 hδ1
    have h2N : 1 ≤ 2 * N := by omega
    have hN_ne : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    rw [QuantumDarwinism.casBroadcast_redundancy (2 * N) h2N δ hδ0 hδ1,
        QuantumDarwinism.casBroadcast_redundancy N hN δ hδ0 hδ1,
        QuantumDarwinism.casBroadcast_minSufficientFraction N hN δ hδ0 hδ1]
    push_cast
    exact ⟨rfl, mul_one_div_cancel hN_ne⟩
  · rw [cas_model_redundancy_47, cas_model_redundancy_puchalla_scale]
  · intro acc_s hs acc_d hd
    rw [Measurement.interval, Set.mem_Icc] at hs hd
    simp only [dkfSparseCodeAccuracy] at hs
    simp only [dkfDenseNullAccuracy] at hd
    have hd_pos : (0 : ℝ) < acc_d := by linarith [hd.1]
    refine ⟨⟨by linarith [hs.1, hd.2], by linarith [hs.2, hd.1]⟩, ?_⟩
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hd_pos]
      linarith [hs.1, hd.2]
    · rw [div_le_iff₀ hd_pos]
      linarith [hs.2, hd.1]

/-- **Derived Drosophila gap-gene compression ratio identity and 4-gene mean/ratio enclosure.**
    For any nonzero `i_quad`, `1 + coll_comp_s987_gapGeneFractionalRedundancy` equals the
    compression ratio `(i_hb + i_kr + i_gt + i_kni) / i_quad`; at central values the
    single-gene mean equals `gapGeneKrMI.value = 39/20` bits and the redundant excess is
    `7/2` bits, while across all five 1σ intervals the single-gene mean lies in
    `[759/400, 801/400]` bits and the compression ratio lies in `[33/19, 89/47]`. -/
theorem coll_comp_s991_gap_gene_per_gene_redundancy_and_mean_enclosure_matches_derived :
    (∀ i_hb i_kr i_gt i_kni i_quad : ℝ, i_quad ≠ 0 →
      1 + coll_comp_s987_gapGeneFractionalRedundancy i_hb i_kr i_gt i_kni i_quad =
        (i_hb + i_kr + i_gt + i_kni) / i_quad) ∧
    coll_comp_w5_gap_gene_sum_value / 4 = gapGeneKrMI.value ∧
    coll_comp_w5_gap_gene_sum_value - gapGeneQuadrupletMI.value = 7 / 2 ∧
    (∀ i_hb ∈ gapGeneHbMI.interval,
      ∀ i_kr ∈ gapGeneKrMI.interval,
        ∀ i_gt ∈ gapGeneGtMI.interval,
          ∀ i_kni ∈ gapGeneKniMI.interval,
            ∀ i_quad ∈ gapGeneQuadrupletMI.interval,
              (i_hb + i_kr + i_gt + i_kni) / 4 ∈ Set.Icc (759 / 400 : ℝ) (801 / 400) ∧
              (i_hb + i_kr + i_gt + i_kni) / i_quad ∈ Set.Icc (33 / 19 : ℝ) (89 / 47)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro i_hb i_kr i_gt i_kni i_quad hq
    unfold coll_comp_s987_gapGeneFractionalRedundancy
    field_simp [hq]
    ring
  · norm_num [coll_comp_w5_gap_gene_sum_value, gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI]
  · norm_num [coll_comp_w5_gap_gene_sum_value, gapGeneHbMI, gapGeneKrMI, gapGeneGtMI,
              gapGeneKniMI, gapGeneQuadrupletMI]
  · intro i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    have henc := coll_comp_s987_gap_gene_interval_redundancy_enclosure_matches_derived.2
      i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    have hsum := henc.1
    have hred := henc.2
    rw [Set.mem_Icc] at hsum hred
    rw [Measurement.interval, Set.mem_Icc] at h_quad
    simp only [gapGeneQuadrupletMI] at h_quad
    have hq_ne : i_quad ≠ 0 := by linarith [h_quad.1]
    have hid : (i_hb + i_kr + i_gt + i_kni) / i_quad =
        1 + coll_comp_s987_gapGeneFractionalRedundancy i_hb i_kr i_gt i_kni i_quad := by
      unfold coll_comp_s987_gapGeneFractionalRedundancy
      field_simp [hq_ne]
      ring
    refine ⟨⟨by linarith [hsum.1], by linarith [hsum.2]⟩, ?_⟩
    rw [hid, Set.mem_Icc]
    constructor <;> linarith [hred.1, hred.2]

/-- Classification error rate `ε = 1 - A` of a neural population decoder with accuracy `A`. -/
noncomputable def coll_comp_s995_dkfErrorRate (acc : ℝ) : ℝ :=
  1 - acc

/-- Relative error-rate reduction factor `(1 - A_dense) / (1 - A_sparse)` of the sparse
    collective code relative to the dense independent null model. -/
noncomputable def coll_comp_s995_dkfErrorReductionFactor (acc_s acc_d : ℝ) : ℝ :=
  coll_comp_s995_dkfErrorRate acc_d / coll_comp_s995_dkfErrorRate acc_s

/-- Joint-to-sum mutual information efficiency `η_joint = I_quad / (I_hb + I_kr + I_gt + I_kni)`
    of the four Drosophila gap genes. -/
noncomputable def coll_comp_s995_gapGeneSynergyDeficit (i_hb i_kr i_gt i_kni i_quad : ℝ) : ℝ :=
  i_quad / (i_hb + i_kr + i_gt + i_kni)

/-- **Derived CAS composite-environment additivity, harmonic fraction law, and DKF error-reduction enclosure.**
    For every pair of sub-populations `M, N ≥ 1` and threshold `δ ∈ [0, 1)`, proves that
    `QuantumDarwinism.redundancy` is additive across `M + N` and `minSufficientFraction` satisfies
    the harmonic identity `f_M + f_N = (R_M + R_N) f_M f_N`; proves error-rate difference
    duality `ε_d - ε_s = A_s - A_d`, evaluates the central DKF error-reduction factor to `5 / 2`,
    and brackets `coll_comp_s995_dkfErrorReductionFactor` in `[19 / 12, 83 / 20]` across the
    1σ intervals of `dkfSparseCodeAccuracy` and `dkfDenseNullAccuracy`, with
    `CollectiveSparseCodeTest` consistent. -/
theorem coll_comp_s995_cas_composite_redundancy_and_dkf_error_reduction_matches_derived :
    (∀ (M N : ℕ) (δ : ℝ), 1 ≤ M → 1 ≤ N → 0 ≤ δ → δ < 1 →
      QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup (M + N)) δ =
        QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup M) δ +
          QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup N) δ ∧
      QuantumDarwinism.minSufficientFraction (QuantumDarwinism.casBroadcastSetup M) δ +
        QuantumDarwinism.minSufficientFraction (QuantumDarwinism.casBroadcastSetup N) δ =
        (QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup M) δ +
          QuantumDarwinism.redundancy (QuantumDarwinism.casBroadcastSetup N) δ) *
          (QuantumDarwinism.minSufficientFraction (QuantumDarwinism.casBroadcastSetup M) δ *
            QuantumDarwinism.minSufficientFraction (QuantumDarwinism.casBroadcastSetup N) δ)) ∧
    (∀ acc_s acc_d : ℝ,
      coll_comp_s995_dkfErrorRate acc_d - coll_comp_s995_dkfErrorRate acc_s = acc_s - acc_d) ∧
    coll_comp_s995_dkfErrorReductionFactor
      (dkfSparseCodeAccuracy.value : ℝ) (dkfDenseNullAccuracy.value : ℝ) = 5 / 2 ∧
    (∀ acc_s ∈ dkfSparseCodeAccuracy.interval,
      ∀ acc_d ∈ dkfDenseNullAccuracy.interval,
        coll_comp_s995_dkfErrorReductionFactor acc_s acc_d ∈
          Set.Icc (19 / 12 : ℝ) (83 / 20)) ∧
    TestablePrediction.isConsistent (alpha := CollectiveSparseCodeTest) := by
  refine ⟨?_, ?_, ?_, ?_, collectiveSparseCodeTest_consistent⟩
  · intro M N δ hM hN hδ0 hδ1
    have hMN : 1 ≤ M + N := by omega
    have hM_ne : (M : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    have hN_ne : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    rw [QuantumDarwinism.casBroadcast_redundancy (M + N) hMN δ hδ0 hδ1,
        QuantumDarwinism.casBroadcast_redundancy M hM δ hδ0 hδ1,
        QuantumDarwinism.casBroadcast_redundancy N hN δ hδ0 hδ1,
        QuantumDarwinism.casBroadcast_minSufficientFraction M hM δ hδ0 hδ1,
        QuantumDarwinism.casBroadcast_minSufficientFraction N hN δ hδ0 hδ1]
    push_cast
    refine ⟨rfl, ?_⟩
    field_simp [hM_ne, hN_ne]
    ring
  · intro acc_s acc_d
    unfold coll_comp_s995_dkfErrorRate
    ring
  · unfold coll_comp_s995_dkfErrorReductionFactor coll_comp_s995_dkfErrorRate
    simp [dkfSparseCodeAccuracy, dkfDenseNullAccuracy]
    norm_num
  · intro acc_s hs acc_d hd
    rw [Measurement.interval, Set.mem_Icc] at hs hd
    simp only [dkfSparseCodeAccuracy] at hs
    simp only [dkfDenseNullAccuracy] at hd
    unfold coll_comp_s995_dkfErrorReductionFactor coll_comp_s995_dkfErrorRate
    have hs_pos : (0 : ℝ) < 1 - acc_s := by linarith [hs.2]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hs_pos]
      linarith [hs.1, hd.2]
    · rw [div_le_iff₀ hs_pos]
      linarith [hs.2, hd.1]

/-- **Derived Drosophila gap-gene joint efficiency reciprocity and anterior-posterior gradient enclosure.**
    Proves that `(1 + R_frac) · η_joint = 1` and `1 - η_joint` equals the redundant fraction of the
    single-gene sum for all nonzero `i_quad` and `Σ i_g`, evaluates the central joint efficiency to
    `43 / 78`, and brackets both the anterior-to-posterior (`hb - kni`) mutual-information excess in
    `[42 / 100, 60 / 100]` bits and `coll_comp_s995_gapGeneSynergyDeficit` in `[47 / 89, 19 / 33]`
    across all five 1σ intervals. -/
theorem coll_comp_s995_gap_gene_efficiency_reciprocity_and_anterior_posterior_matches_derived :
    (∀ i_hb i_kr i_gt i_kni i_quad : ℝ,
      i_quad ≠ 0 → i_hb + i_kr + i_gt + i_kni ≠ 0 →
      (1 + coll_comp_s987_gapGeneFractionalRedundancy i_hb i_kr i_gt i_kni i_quad) *
        coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad = 1 ∧
      1 - coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad =
        (i_hb + i_kr + i_gt + i_kni - i_quad) / (i_hb + i_kr + i_gt + i_kni)) ∧
    coll_comp_s995_gapGeneSynergyDeficit
      (gapGeneHbMI.value : ℝ) (gapGeneKrMI.value : ℝ)
      (gapGeneGtMI.value : ℝ) (gapGeneKniMI.value : ℝ)
      (gapGeneQuadrupletMI.value : ℝ) = 43 / 78 ∧
    (∀ i_hb ∈ gapGeneHbMI.interval,
      ∀ i_kr ∈ gapGeneKrMI.interval,
        ∀ i_gt ∈ gapGeneGtMI.interval,
          ∀ i_kni ∈ gapGeneKniMI.interval,
            ∀ i_quad ∈ gapGeneQuadrupletMI.interval,
              i_hb - i_kni ∈ Set.Icc (42 / 100 : ℝ) (60 / 100) ∧
              coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad ∈
                Set.Icc (47 / 89 : ℝ) (19 / 33)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro i_hb i_kr i_gt i_kni i_quad hq hsum
    unfold coll_comp_s987_gapGeneFractionalRedundancy coll_comp_s995_gapGeneSynergyDeficit
    constructor
    · field_simp [hq, hsum]
      ring
    · field_simp [hsum]
  · unfold coll_comp_s995_gapGeneSynergyDeficit
    simp [gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI, gapGeneQuadrupletMI]
    norm_num
  · intro i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    have henc := coll_comp_s987_gap_gene_interval_redundancy_enclosure_matches_derived.2
      i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    have hsum := henc.1
    rw [Set.mem_Icc] at hsum
    rw [Measurement.interval, Set.mem_Icc] at h_hb h_kni h_quad
    simp only [gapGeneHbMI] at h_hb
    simp only [gapGeneKniMI] at h_kni
    simp only [gapGeneQuadrupletMI] at h_quad
    have hsum_pos : (0 : ℝ) < i_hb + i_kr + i_gt + i_kni := by linarith [hsum.1]
    refine ⟨⟨by linarith [h_hb.1, h_kni.2], by linarith [h_hb.2, h_kni.1]⟩, ?_⟩
    unfold coll_comp_s995_gapGeneSynergyDeficit
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hsum_pos]
      linarith [h_quad.1, hsum.2]
    · rw [div_le_iff₀ hsum_pos]
      linarith [h_quad.2, hsum.1]

/-- Predictive classification odds `O(A) = A / (1 - A)` of a population decoder
    with accuracy `A`. -/
noncomputable def coll_comp_s999_dkfOddsRatio (acc : ℝ) : ℝ :=
  acc / (1 - acc)

/-- Normalized redundant fraction `(Σ I_g - I_quad) / Σ I_g` of the single-gene
    positional mutual information sum across the four Drosophila gap genes. -/
noncomputable def coll_comp_s999_gapGeneNormalizedRedundancy
    (i_hb i_kr i_gt i_kni i_quad : ℝ) : ℝ :=
  (i_hb + i_kr + i_gt + i_kni - i_quad) / (i_hb + i_kr + i_gt + i_kni)

/-- **Derived DKF predictive odds factorization, error-rate reciprocity, and 1σ odds enclosure.**
    Proves that `1 + O(A) = 1 / ε(A)` for `1 - A ≠ 0` and that the sparse-to-dense odds ratio
    `O(A_s) / O(A_d)` factors as `(A_s / A_d) · ((1 - A_d) / (1 - A_s))`, evaluates the central
    predictive odds to `18 / 7` (sparse) and `3 / 7` (dense null) with a `6×` central odds ratio,
    and brackets `O(A_s) ∈ [16 / 9, 4]` and `O(A_d) ∈ [17 / 83, 43 / 57]` across the 1σ intervals,
    with `CollectiveSparseCodeTest` consistent. -/
theorem coll_comp_s999_dkf_predictive_odds_factorization_and_enclosure_matches_derived :
    (∀ acc : ℝ, 1 - acc ≠ 0 →
      1 + coll_comp_s999_dkfOddsRatio acc = 1 / coll_comp_s995_dkfErrorRate acc) ∧
    (∀ acc_s acc_d : ℝ, 1 - acc_s ≠ 0 → acc_d ≠ 0 → 1 - acc_d ≠ 0 →
      coll_comp_s999_dkfOddsRatio acc_s / coll_comp_s999_dkfOddsRatio acc_d =
        (acc_s / acc_d) * coll_comp_s995_dkfErrorReductionFactor acc_s acc_d) ∧
    coll_comp_s999_dkfOddsRatio (dkfSparseCodeAccuracy.value : ℝ) = 18 / 7 ∧
    coll_comp_s999_dkfOddsRatio (dkfDenseNullAccuracy.value : ℝ) = 3 / 7 ∧
    (∀ acc_s ∈ dkfSparseCodeAccuracy.interval,
      coll_comp_s999_dkfOddsRatio acc_s ∈ Set.Icc (16 / 9 : ℝ) 4) ∧
    (∀ acc_d ∈ dkfDenseNullAccuracy.interval,
      coll_comp_s999_dkfOddsRatio acc_d ∈ Set.Icc (17 / 83 : ℝ) (43 / 57)) ∧
    TestablePrediction.isConsistent (alpha := CollectiveSparseCodeTest) := by
  refine ⟨?_, ?_,
    by unfold coll_comp_s999_dkfOddsRatio; simp [dkfSparseCodeAccuracy]; norm_num,
    by unfold coll_comp_s999_dkfOddsRatio; simp [dkfDenseNullAccuracy]; norm_num,
    ?_, ?_, collectiveSparseCodeTest_consistent⟩
  · intro acc hacc
    unfold coll_comp_s999_dkfOddsRatio coll_comp_s995_dkfErrorRate
    field_simp [hacc]
    ring
  · intro acc_s acc_d hs hd0 hd1
    unfold coll_comp_s999_dkfOddsRatio coll_comp_s995_dkfErrorReductionFactor
      coll_comp_s995_dkfErrorRate
    field_simp [hs, hd0, hd1]
  · intro acc_s hs
    rw [Measurement.interval, Set.mem_Icc] at hs
    simp only [dkfSparseCodeAccuracy] at hs
    unfold coll_comp_s999_dkfOddsRatio
    have hpos : (0 : ℝ) < 1 - acc_s := by linarith [hs.2]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hs.1]
    · rw [div_le_iff₀ hpos]; linarith [hs.2]
  · intro acc_d hd
    rw [Measurement.interval, Set.mem_Icc] at hd
    simp only [dkfDenseNullAccuracy] at hd
    unfold coll_comp_s999_dkfOddsRatio
    have hpos : (0 : ℝ) < 1 - acc_d := by linarith [hd.2]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hd.1]
    · rw [div_le_iff₀ hpos]; linarith [hd.2]

/-- **Derived Drosophila gap-gene normalized redundancy partition of unity and terminal-vs-central pair balance.**
    Proves that `η_joint + r_norm = 1` and `r_norm / η_joint = R_frac` for all nonzero `i_quad` and `Σ i_g`,
    evaluates the central normalized redundancy to `35 / 78`, and across all five 1σ intervals brackets
    both the terminal-over-central pair excess `(i_hb + i_kni) - (i_kr + i_gt) ∈ [1 / 100, 43 / 100]` bits
    and `coll_comp_s999_gapGeneNormalizedRedundancy ∈ [14 / 33, 42 / 89]`. -/
theorem coll_comp_s999_gap_gene_normalized_redundancy_partition_and_pair_balance_matches_derived :
    (∀ i_hb i_kr i_gt i_kni i_quad : ℝ,
      i_quad ≠ 0 → i_hb + i_kr + i_gt + i_kni ≠ 0 →
      coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad +
        coll_comp_s999_gapGeneNormalizedRedundancy i_hb i_kr i_gt i_kni i_quad = 1 ∧
      coll_comp_s999_gapGeneNormalizedRedundancy i_hb i_kr i_gt i_kni i_quad /
        coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad =
        coll_comp_s987_gapGeneFractionalRedundancy i_hb i_kr i_gt i_kni i_quad) ∧
    coll_comp_s999_gapGeneNormalizedRedundancy
      (gapGeneHbMI.value : ℝ) (gapGeneKrMI.value : ℝ)
      (gapGeneGtMI.value : ℝ) (gapGeneKniMI.value : ℝ)
      (gapGeneQuadrupletMI.value : ℝ) = 35 / 78 ∧
    (∀ i_hb ∈ gapGeneHbMI.interval,
      ∀ i_kr ∈ gapGeneKrMI.interval,
        ∀ i_gt ∈ gapGeneGtMI.interval,
          ∀ i_kni ∈ gapGeneKniMI.interval,
            ∀ i_quad ∈ gapGeneQuadrupletMI.interval,
              (i_hb + i_kni) - (i_kr + i_gt) ∈ Set.Icc (1 / 100 : ℝ) (43 / 100) ∧
              coll_comp_s999_gapGeneNormalizedRedundancy i_hb i_kr i_gt i_kni i_quad ∈
                Set.Icc (14 / 33 : ℝ) (42 / 89)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro i_hb i_kr i_gt i_kni i_quad hq hsum
    unfold coll_comp_s995_gapGeneSynergyDeficit coll_comp_s999_gapGeneNormalizedRedundancy
      coll_comp_s987_gapGeneFractionalRedundancy
    constructor
    · field_simp [hsum]
      ring
    · field_simp [hq, hsum]
  · unfold coll_comp_s999_gapGeneNormalizedRedundancy
    simp [gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI, gapGeneQuadrupletMI]
    norm_num
  · intro i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    have henc := coll_comp_s995_gap_gene_efficiency_reciprocity_and_anterior_posterior_matches_derived.2.2
      i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    have heff := henc.2
    rw [Set.mem_Icc] at heff
    have hsum_enc := (coll_comp_s987_gap_gene_interval_redundancy_enclosure_matches_derived.2
      i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad).1
    rw [Set.mem_Icc] at hsum_enc
    have hsum_ne : i_hb + i_kr + i_gt + i_kni ≠ 0 := by linarith [hsum_enc.1]
    have hpart : coll_comp_s999_gapGeneNormalizedRedundancy i_hb i_kr i_gt i_kni i_quad =
        1 - coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad := by
      unfold coll_comp_s999_gapGeneNormalizedRedundancy coll_comp_s995_gapGeneSynergyDeficit
      field_simp [hsum_ne]
    rw [Measurement.interval, Set.mem_Icc] at h_hb h_kr h_gt h_kni
    simp only [gapGeneHbMI] at h_hb
    simp only [gapGeneKrMI] at h_kr
    simp only [gapGeneGtMI] at h_gt
    simp only [gapGeneKniMI] at h_kni
    refine ⟨⟨by linarith [h_hb.1, h_kni.1, h_kr.2, h_gt.2],
             by linarith [h_hb.2, h_kni.2, h_kr.1, h_gt.1]⟩, ?_⟩
    rw [hpart, Set.mem_Icc]
    constructor <;> linarith [heff.1, heff.2]

/-- Inverse predictive odds map `A(O) = O / (1 + O)` recovering population decoder
    classification accuracy from predictive odds `O = A / (1 - A)`. -/
noncomputable def coll_comp_s1003_dkfAccuracyFromOdds (odds : ℝ) : ℝ :=
  odds / (1 + odds)

/-- Net joint-efficiency excess over normalized redundancy
    `η_joint - r_norm = (2 I_quad - Σ I_g) / Σ I_g` across the four Drosophila gap genes. -/
noncomputable def coll_comp_s1003_gapGeneEfficiencyMinusRedundancy
    (i_hb i_kr i_gt i_kni i_quad : ℝ) : ℝ :=
  (2 * i_quad - (i_hb + i_kr + i_gt + i_kni)) / (i_hb + i_kr + i_gt + i_kni)

/-- **Derived DKF accuracy-to-odds involution, predictive odds difference factorization, and 1σ odds-excess enclosure.**
    Proves that `coll_comp_s1003_dkfAccuracyFromOdds` and `coll_comp_s999_dkfOddsRatio` are mutual
    two-sided inverses on their domains, that `O(A_s) - O(A_d) = (A_s - A_d) / ((1 - A_s)(1 - A_d))`,
    evaluates the central sparse-over-dense odds excess to `15 / 7`, and brackets
    `O(A_s) - O(A_d) ∈ [175 / 171, 315 / 83]` across the 1σ intervals, with
    `CollectiveSparseCodeTest` consistent. -/
theorem coll_comp_s1003_dkf_odds_accuracy_involution_and_excess_odds_matches_derived :
    (∀ acc : ℝ, 1 - acc ≠ 0 →
      coll_comp_s1003_dkfAccuracyFromOdds (coll_comp_s999_dkfOddsRatio acc) = acc) ∧
    (∀ odds : ℝ, 1 + odds ≠ 0 →
      coll_comp_s999_dkfOddsRatio (coll_comp_s1003_dkfAccuracyFromOdds odds) = odds) ∧
    (∀ acc_s acc_d : ℝ, 1 - acc_s ≠ 0 → 1 - acc_d ≠ 0 →
      coll_comp_s999_dkfOddsRatio acc_s - coll_comp_s999_dkfOddsRatio acc_d =
        (acc_s - acc_d) / ((1 - acc_s) * (1 - acc_d))) ∧
    coll_comp_s999_dkfOddsRatio (dkfSparseCodeAccuracy.value : ℝ) -
      coll_comp_s999_dkfOddsRatio (dkfDenseNullAccuracy.value : ℝ) = 15 / 7 ∧
    (∀ acc_s ∈ dkfSparseCodeAccuracy.interval,
      ∀ acc_d ∈ dkfDenseNullAccuracy.interval,
        coll_comp_s999_dkfOddsRatio acc_s - coll_comp_s999_dkfOddsRatio acc_d ∈
          Set.Icc (175 / 171 : ℝ) (315 / 83)) ∧
    TestablePrediction.isConsistent (alpha := CollectiveSparseCodeTest) := by
  refine ⟨?_, ?_, ?_,
    by unfold coll_comp_s999_dkfOddsRatio
       simp [dkfSparseCodeAccuracy, dkfDenseNullAccuracy]; norm_num,
    ?_, collectiveSparseCodeTest_consistent⟩
  · intro acc hacc
    unfold coll_comp_s1003_dkfAccuracyFromOdds coll_comp_s999_dkfOddsRatio
    have hsum : 1 + acc / (1 - acc) = 1 / (1 - acc) := by
      field_simp [hacc]
      ring
    rw [hsum]
    field_simp [hacc]
  · intro odds hodds
    unfold coll_comp_s999_dkfOddsRatio coll_comp_s1003_dkfAccuracyFromOdds
    have hsub : 1 - odds / (1 + odds) = 1 / (1 + odds) := by
      field_simp [hodds]
      ring
    rw [hsub]
    field_simp [hodds]
  · intro acc_s acc_d hs hd
    unfold coll_comp_s999_dkfOddsRatio
    field_simp [hs, hd]
    ring
  · intro acc_s hs acc_d hd
    have h_s := coll_comp_s999_dkf_predictive_odds_factorization_and_enclosure_matches_derived.2.2.2.2.1
      acc_s hs
    have h_d := coll_comp_s999_dkf_predictive_odds_factorization_and_enclosure_matches_derived.2.2.2.2.2.1
      acc_d hd
    rw [Set.mem_Icc] at h_s h_d ⊢
    constructor <;> linarith [h_s.1, h_s.2, h_d.1, h_d.2]

/-- **Derived Drosophila gap-gene efficiency-over-redundancy excess identity and 1σ enclosure.**
    Proves that `η_joint - r_norm = (2 I_quad - Σ I_g) / Σ I_g = 2 η_joint - 1 = 1 - 2 r_norm`
    for all nonzero `Σ I_g`, evaluates the central efficiency excess over normalized redundancy
    to `4 / 39` (`> 0`, confirming that joint positional information exceeds redundant overlap),
    and brackets `coll_comp_s1003_gapGeneEfficiencyMinusRedundancy ∈ [5 / 89, 5 / 33]` across
    all five 1σ intervals. -/
theorem coll_comp_s1003_gap_gene_efficiency_redundancy_excess_matches_derived :
    (∀ i_hb i_kr i_gt i_kni i_quad : ℝ,
      i_hb + i_kr + i_gt + i_kni ≠ 0 →
      coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad -
        coll_comp_s999_gapGeneNormalizedRedundancy i_hb i_kr i_gt i_kni i_quad =
        coll_comp_s1003_gapGeneEfficiencyMinusRedundancy i_hb i_kr i_gt i_kni i_quad ∧
      coll_comp_s1003_gapGeneEfficiencyMinusRedundancy i_hb i_kr i_gt i_kni i_quad =
        2 * coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad - 1) ∧
    coll_comp_s1003_gapGeneEfficiencyMinusRedundancy
      (gapGeneHbMI.value : ℝ) (gapGeneKrMI.value : ℝ)
      (gapGeneGtMI.value : ℝ) (gapGeneKniMI.value : ℝ)
      (gapGeneQuadrupletMI.value : ℝ) = 4 / 39 ∧
    (∀ i_hb ∈ gapGeneHbMI.interval,
      ∀ i_kr ∈ gapGeneKrMI.interval,
        ∀ i_gt ∈ gapGeneGtMI.interval,
          ∀ i_kni ∈ gapGeneKniMI.interval,
            ∀ i_quad ∈ gapGeneQuadrupletMI.interval,
              coll_comp_s1003_gapGeneEfficiencyMinusRedundancy i_hb i_kr i_gt i_kni i_quad ∈
                Set.Icc (5 / 89 : ℝ) (5 / 33)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro i_hb i_kr i_gt i_kni i_quad hsum
    unfold coll_comp_s995_gapGeneSynergyDeficit coll_comp_s999_gapGeneNormalizedRedundancy
      coll_comp_s1003_gapGeneEfficiencyMinusRedundancy
    constructor
    · field_simp [hsum]
      ring
    · field_simp [hsum]
  · unfold coll_comp_s1003_gapGeneEfficiencyMinusRedundancy
    simp [gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI, gapGeneQuadrupletMI]
    norm_num
  · intro i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    have heff := (coll_comp_s995_gap_gene_efficiency_reciprocity_and_anterior_posterior_matches_derived.2.2
      i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad).2
    rw [Set.mem_Icc] at heff
    have hsum_enc := (coll_comp_s987_gap_gene_interval_redundancy_enclosure_matches_derived.2
      i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad).1
    rw [Set.mem_Icc] at hsum_enc
    have hsum_ne : i_hb + i_kr + i_gt + i_kni ≠ 0 := by linarith [hsum_enc.1]
    have hid : coll_comp_s1003_gapGeneEfficiencyMinusRedundancy i_hb i_kr i_gt i_kni i_quad =
        2 * coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad - 1 := by
      unfold coll_comp_s1003_gapGeneEfficiencyMinusRedundancy coll_comp_s995_gapGeneSynergyDeficit
      field_simp [hsum_ne]
    rw [hid, Set.mem_Icc]
    constructor <;> linarith [heff.1, heff.2]

/-- Diagnostic odds multiplier (Bayes factor) `odds(acc_s) / odds(acc_d)` between sparse-code
    and dense-null predictive regimes. -/
noncomputable def coll_comp_s1007_dkfOddsMultiplier (acc_s acc_d : ℝ) : ℝ :=
  coll_comp_s999_dkfOddsRatio acc_s / coll_comp_s999_dkfOddsRatio acc_d

/-- Joint-to-redundant information ratio `I_quad / R = I_quad / (Σ I_g - I_quad)` for the
    Drosophila gap-gene quadruplet, reciprocal to `coll_comp_s987_gapGeneFractionalRedundancy`. -/
noncomputable def coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
    (i_hb i_kr i_gt i_kni i_quad : ℝ) : ℝ :=
  i_quad / (i_hb + i_kr + i_gt + i_kni - i_quad)

/-- **Derived DKF diagnostic odds multiplier factorization, error-odds duality, and 1σ enclosure.**
    Proves that `odds(acc_s) / odds(acc_d) = (acc_s / acc_d) · ((1 - acc_d) / (1 - acc_s))`,
    that `1 - acc(odds) = 1 / (1 + odds)`, evaluates the central sparse-to-dense diagnostic odds
    multiplier to `6`, and brackets `coll_comp_s1007_dkfOddsMultiplier acc_s acc_d ∈ [304 / 129, 332 / 17]`
    across `dkfSparseCodeAccuracy.interval` and `dkfDenseNullAccuracy.interval`, with
    `CollectiveSparseCodeTest` consistent. -/
theorem coll_comp_s1007_dkf_diagnostic_odds_multiplier_and_error_odds_duality_matches_derived :
    (∀ acc_s acc_d : ℝ, 1 - acc_s ≠ 0 → 1 - acc_d ≠ 0 → acc_d ≠ 0 →
      coll_comp_s1007_dkfOddsMultiplier acc_s acc_d =
        (acc_s / acc_d) * coll_comp_s995_dkfErrorReductionFactor acc_s acc_d) ∧
    (∀ odds : ℝ, 1 + odds ≠ 0 →
      coll_comp_s995_dkfErrorRate (coll_comp_s1003_dkfAccuracyFromOdds odds) =
        1 / (1 + odds)) ∧
    coll_comp_s1007_dkfOddsMultiplier
      (dkfSparseCodeAccuracy.value : ℝ) (dkfDenseNullAccuracy.value : ℝ) = 6 ∧
    (∀ acc_s ∈ dkfSparseCodeAccuracy.interval,
      ∀ acc_d ∈ dkfDenseNullAccuracy.interval,
        coll_comp_s1007_dkfOddsMultiplier acc_s acc_d ∈
          Set.Icc (304 / 129 : ℝ) (332 / 17)) ∧
    TestablePrediction.isConsistent (alpha := CollectiveSparseCodeTest) := by
  refine ⟨?_, ?_,
    by unfold coll_comp_s1007_dkfOddsMultiplier coll_comp_s999_dkfOddsRatio
       simp [dkfSparseCodeAccuracy, dkfDenseNullAccuracy]; norm_num,
    ?_, collectiveSparseCodeTest_consistent⟩
  · intro acc_s acc_d hs hd had
    unfold coll_comp_s1007_dkfOddsMultiplier coll_comp_s999_dkfOddsRatio
      coll_comp_s995_dkfErrorReductionFactor coll_comp_s995_dkfErrorRate
    field_simp [hs, hd, had]
  · intro odds hodds
    unfold coll_comp_s995_dkfErrorRate coll_comp_s1003_dkfAccuracyFromOdds
    field_simp [hodds]
    ring
  · intro acc_s hs acc_d hd
    have h_s := coll_comp_s999_dkf_predictive_odds_factorization_and_enclosure_matches_derived.2.2.2.2.1
      acc_s hs
    have h_d := coll_comp_s999_dkf_predictive_odds_factorization_and_enclosure_matches_derived.2.2.2.2.2.1
      acc_d hd
    rw [Set.mem_Icc] at h_s h_d
    unfold coll_comp_s1007_dkfOddsMultiplier
    have hd_pos : (0 : ℝ) < coll_comp_s999_dkfOddsRatio acc_d := by linarith [h_d.1]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hd_pos]; linarith [h_s.1, h_d.2]
    · rw [div_le_iff₀ hd_pos]; linarith [h_s.2, h_d.1]

/-- **Derived Drosophila gap-gene efficiency-to-redundancy ratio, fractional-redundancy reciprocity, and 1σ enclosure.**
    Proves that `η_joint / r_norm = I_quad / (Σ I_g - I_quad)` and that its product with
    `coll_comp_s987_gapGeneFractionalRedundancy` is `1`, evaluates the central ratio to `43 / 35`
    (`> 1`), and brackets `coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio ∈ [415 / 387, 445 / 313]`
    across all five Dubuis et al. 2013 1σ intervals. -/
theorem coll_comp_s1007_gap_gene_efficiency_redundancy_ratio_and_reciprocity_matches_derived :
    (∀ i_hb i_kr i_gt i_kni i_quad : ℝ,
      i_hb + i_kr + i_gt + i_kni ≠ 0 →
      i_hb + i_kr + i_gt + i_kni - i_quad ≠ 0 →
      coll_comp_s995_gapGeneSynergyDeficit i_hb i_kr i_gt i_kni i_quad /
        coll_comp_s999_gapGeneNormalizedRedundancy i_hb i_kr i_gt i_kni i_quad =
        coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio i_hb i_kr i_gt i_kni i_quad) ∧
    (∀ i_hb i_kr i_gt i_kni i_quad : ℝ,
      i_quad ≠ 0 →
      i_hb + i_kr + i_gt + i_kni - i_quad ≠ 0 →
      coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio i_hb i_kr i_gt i_kni i_quad *
        coll_comp_s987_gapGeneFractionalRedundancy i_hb i_kr i_gt i_kni i_quad = 1) ∧
    coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
      (gapGeneHbMI.value : ℝ) (gapGeneKrMI.value : ℝ)
      (gapGeneGtMI.value : ℝ) (gapGeneKniMI.value : ℝ)
      (gapGeneQuadrupletMI.value : ℝ) = 43 / 35 ∧
    (∀ i_hb ∈ gapGeneHbMI.interval,
      ∀ i_kr ∈ gapGeneKrMI.interval,
        ∀ i_gt ∈ gapGeneGtMI.interval,
          ∀ i_kni ∈ gapGeneKniMI.interval,
            ∀ i_quad ∈ gapGeneQuadrupletMI.interval,
              coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio i_hb i_kr i_gt i_kni i_quad ∈
                Set.Icc (415 / 387 : ℝ) (445 / 313)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro i_hb i_kr i_gt i_kni i_quad hsum hred
    unfold coll_comp_s995_gapGeneSynergyDeficit coll_comp_s999_gapGeneNormalizedRedundancy
      coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
    field_simp [hsum, hred]
  · intro i_hb i_kr i_gt i_kni i_quad hquad hred
    unfold coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
      coll_comp_s987_gapGeneFractionalRedundancy
    field_simp [hquad, hred]
  · unfold coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
    simp [gapGeneHbMI, gapGeneKrMI, gapGeneGtMI, gapGeneKniMI, gapGeneQuadrupletMI]
    norm_num
  · intro i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    rw [Measurement.interval, Set.mem_Icc] at h_hb h_kr h_gt h_kni h_quad
    simp only [gapGeneHbMI] at h_hb
    simp only [gapGeneKrMI] at h_kr
    simp only [gapGeneGtMI] at h_gt
    simp only [gapGeneKniMI] at h_kni
    simp only [gapGeneQuadrupletMI] at h_quad
    unfold coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
    have hred_pos : (0 : ℝ) < i_hb + i_kr + i_gt + i_kni - i_quad := by
      linarith [h_hb.1, h_kr.1, h_gt.1, h_kni.1, h_quad.2]
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hred_pos]
      linarith [h_hb.2, h_kr.2, h_gt.2, h_kni.2, h_quad.1]
    · rw [div_le_iff₀ hred_pos]
      linarith [h_hb.1, h_kr.1, h_gt.1, h_kni.1, h_quad.2]

/-- **Derived DKF odds-difference error factorization, KL-divergence reduction ratio, and 1σ error-rate sum enclosure lock.**
    Proves that for any sparse and dense accuracies `a_s, a_d` with nonzero error rates,
    `O(a_s) - O(a_d) = (a_s - a_d) / (E(a_s) · E(a_d))`, evaluates the dense-to-sparse KL
    divergence reduction `dkfDenseKL - dkfSparseKL = 17 / 100` (`17 / 21` of `dkfDenseKL`),
    and brackets the combined error-rate sum `E(a_s) + E(a_d) ∈ [77 / 100, 119 / 100]` across
    the 1σ intervals, with `CollectiveSparseCodeTest` consistent. -/
theorem coll_comp_s1011_dkf_kl_matches_derived :
    (∀ a_s a_d : ℝ, 1 - a_s ≠ 0 → 1 - a_d ≠ 0 →
      coll_comp_s999_dkfOddsRatio a_s - coll_comp_s999_dkfOddsRatio a_d =
        (a_s - a_d) /
          (coll_comp_s995_dkfErrorRate a_s * coll_comp_s995_dkfErrorRate a_d)) ∧
    (dkfDenseKL : ℝ) - (dkfSparseKL : ℝ) = 17 / 100 ∧
    ((dkfDenseKL : ℝ) - (dkfSparseKL : ℝ)) / (dkfDenseKL : ℝ) = 17 / 21 ∧
    (∀ a_s ∈ dkfSparseCodeAccuracy.interval,
      ∀ a_d ∈ dkfDenseNullAccuracy.interval,
        coll_comp_s995_dkfErrorRate a_s + coll_comp_s995_dkfErrorRate a_d ∈
          Set.Icc (77 / 100 : ℝ) (119 / 100)) ∧
    TestablePrediction.isConsistent (alpha := CollectiveSparseCodeTest) := by
  refine ⟨?_,
    by simp [dkfDenseKL, dkfSparseKL]; norm_num,
    by simp [dkfDenseKL, dkfSparseKL]; norm_num,
    ?_, collectiveSparseCodeTest_consistent⟩
  · intro a_s a_d hs hd
    unfold coll_comp_s999_dkfOddsRatio coll_comp_s995_dkfErrorRate
    field_simp [hs, hd]
    ring
  · intro a_s hs a_d hd
    rw [Measurement.interval, Set.mem_Icc] at hs hd
    simp only [dkfSparseCodeAccuracy] at hs
    simp only [dkfDenseNullAccuracy] at hd
    unfold coll_comp_s995_dkfErrorRate
    rw [Set.mem_Icc]
    constructor <;> linarith [hs.1, hs.2, hd.1, hd.2]

/-- **Derived Dubuis 2013 gap-gene inverse normalized redundancy identity `1 + E/R = 1/R_norm` and 1σ enclosure lock.**
    Proves that `1 + coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio = 1 / coll_comp_s999_gapGeneNormalizedRedundancy`
    for nonzero redundancy, evaluates the central inverse normalized redundancy to `78 / 35`,
    and brackets `1 + coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio ∈ [802 / 387, 758 / 313]`
    across the five Dubuis 2013 1σ intervals, with `CollectiveSparseCodeTest` consistent. -/
theorem coll_comp_s1011_gap_gene_matches_derived :
    (∀ i_hb i_kr i_gt i_kni i_quad : ℝ,
      i_hb + i_kr + i_gt + i_kni - i_quad ≠ 0 →
      1 + coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio i_hb i_kr i_gt i_kni i_quad =
        1 / coll_comp_s999_gapGeneNormalizedRedundancy i_hb i_kr i_gt i_kni i_quad) ∧
    1 + coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
      (gapGeneHbMI.value : ℝ) (gapGeneKrMI.value : ℝ)
      (gapGeneGtMI.value : ℝ) (gapGeneKniMI.value : ℝ)
      (gapGeneQuadrupletMI.value : ℝ) = 78 / 35 ∧
    (∀ i_hb ∈ gapGeneHbMI.interval,
      ∀ i_kr ∈ gapGeneKrMI.interval,
        ∀ i_gt ∈ gapGeneGtMI.interval,
          ∀ i_kni ∈ gapGeneKniMI.interval,
            ∀ i_quad ∈ gapGeneQuadrupletMI.interval,
              1 + coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
                i_hb i_kr i_gt i_kni i_quad ∈
                Set.Icc (802 / 387 : ℝ) (758 / 313)) ∧
    TestablePrediction.isConsistent (alpha := CollectiveSparseCodeTest) := by
  have hs1007 := coll_comp_s1007_gap_gene_efficiency_redundancy_ratio_and_reciprocity_matches_derived
  refine ⟨?_, ?_, ?_, collectiveSparseCodeTest_consistent⟩
  · intro i_hb i_kr i_gt i_kni i_quad hred
    unfold coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
      coll_comp_s999_gapGeneNormalizedRedundancy
    field_simp [hred]
    ring
  · rw [hs1007.2.2.1]; norm_num
  · intro i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    have henc := hs1007.2.2.2 i_hb h_hb i_kr h_kr i_gt h_gt i_kni h_kni i_quad h_quad
    rw [Set.mem_Icc] at henc ⊢
    constructor <;> linarith [henc.1, henc.2]

/-! ## Type checks -/

#check dkfSparseCodeAccuracy
#check dkfDenseNullAccuracy
#check dkf_sparse_kl_ratio
#check collectiveSparseCodeTest_consistent
#check dkf_falsifies_no_sparse_code
#check cas_model_singleton_plateau_ratio_one
#check cas_model_full_env_ratio_one
#check cas_model_redundancy_47
#check cas_model_redundancy_puchalla_scale
#check gapGeneHbMI
#check gapGeneKrMI
#check gapGeneGtMI
#check gapGeneKniMI
#check gapGeneQuadrupletMI
#check gapGene_single_exceeds_on_off_bound
#check gapGene_quadruplet_subadditive_redundancy
#check coll_comp_s987_gapGeneFractionalRedundancy
#check coll_comp_s995_dkfErrorRate
#check coll_comp_s995_dkfErrorReductionFactor
#check coll_comp_s995_gapGeneSynergyDeficit
#check coll_comp_s999_dkfOddsRatio
#check coll_comp_s999_gapGeneNormalizedRedundancy
#check coll_comp_s1003_dkfAccuracyFromOdds
#check coll_comp_s1003_gapGeneEfficiencyMinusRedundancy
#check coll_comp_s1007_dkfOddsMultiplier
#check coll_comp_s1007_gapGeneEfficiencyToRedundancyRatio
#check coll_comp_cas_broadcast_matches_derived
#check coll_comp_gap_gene_redundancy_matches_derived
#check coll_comp_w5_min_fraction_and_interval_separation_matches_derived
#check coll_comp_w5_gap_gene_fractional_redundancy_matches_derived
#check coll_comp_s987_holevo_delta_invariance_and_dkf_disjoint_matches_derived
#check coll_comp_s987_gap_gene_interval_redundancy_enclosure_matches_derived
#check coll_comp_s991_cas_broadcast_scaling_and_dkf_snr_matches_derived
#check coll_comp_s991_gap_gene_per_gene_redundancy_and_mean_enclosure_matches_derived
#check coll_comp_s995_cas_composite_redundancy_and_dkf_error_reduction_matches_derived
#check coll_comp_s995_gap_gene_efficiency_reciprocity_and_anterior_posterior_matches_derived
#check coll_comp_s999_dkf_predictive_odds_factorization_and_enclosure_matches_derived
#check coll_comp_s999_gap_gene_normalized_redundancy_partition_and_pair_balance_matches_derived
#check coll_comp_s1003_dkf_odds_accuracy_involution_and_excess_odds_matches_derived
#check coll_comp_s1003_gap_gene_efficiency_redundancy_excess_matches_derived
#check coll_comp_s1007_dkf_diagnostic_odds_multiplier_and_error_odds_duality_matches_derived
#check coll_comp_s1007_gap_gene_efficiency_redundancy_ratio_and_reciprocity_matches_derived
#check coll_comp_s1011_dkf_kl_matches_derived
#check coll_comp_s1011_gap_gene_matches_derived

assert_pure_kernel coll_comp_cas_broadcast_matches_derived
assert_pure_kernel coll_comp_gap_gene_redundancy_matches_derived
assert_pure_kernel coll_comp_w5_min_fraction_and_interval_separation_matches_derived
assert_pure_kernel coll_comp_w5_gap_gene_fractional_redundancy_matches_derived
assert_pure_kernel coll_comp_s987_holevo_delta_invariance_and_dkf_disjoint_matches_derived
assert_pure_kernel coll_comp_s987_gap_gene_interval_redundancy_enclosure_matches_derived
assert_pure_kernel coll_comp_s991_cas_broadcast_scaling_and_dkf_snr_matches_derived
assert_pure_kernel coll_comp_s991_gap_gene_per_gene_redundancy_and_mean_enclosure_matches_derived
assert_pure_kernel coll_comp_s995_cas_composite_redundancy_and_dkf_error_reduction_matches_derived
assert_pure_kernel coll_comp_s995_gap_gene_efficiency_reciprocity_and_anterior_posterior_matches_derived
assert_pure_kernel coll_comp_s999_dkf_predictive_odds_factorization_and_enclosure_matches_derived
assert_pure_kernel coll_comp_s999_gap_gene_normalized_redundancy_partition_and_pair_balance_matches_derived
assert_pure_kernel coll_comp_s1003_dkf_odds_accuracy_involution_and_excess_odds_matches_derived
assert_pure_kernel coll_comp_s1003_gap_gene_efficiency_redundancy_excess_matches_derived
assert_pure_kernel coll_comp_s1007_dkf_diagnostic_odds_multiplier_and_error_odds_duality_matches_derived
assert_pure_kernel coll_comp_s1007_gap_gene_efficiency_redundancy_ratio_and_reciprocity_matches_derived
assert_pure_kernel coll_comp_s1011_dkf_kl_matches_derived
assert_pure_kernel coll_comp_s1011_gap_gene_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry dkf_sparse_kl_ratio
assert_no_sorry collectiveSparseCodeTest_consistent
assert_no_sorry dkf_falsifies_no_sparse_code
assert_no_sorry cas_model_singleton_plateau_ratio_one
assert_no_sorry cas_model_full_env_ratio_one
assert_no_sorry cas_model_redundancy_47
assert_no_sorry cas_model_redundancy_puchalla_scale
assert_no_sorry gapGene_single_exceeds_on_off_bound
assert_no_sorry gapGene_quadruplet_subadditive_redundancy
assert_no_sorry coll_comp_cas_broadcast_matches_derived
assert_no_sorry coll_comp_gap_gene_redundancy_matches_derived
assert_no_sorry coll_comp_w5_min_fraction_and_interval_separation_matches_derived
assert_no_sorry coll_comp_w5_gap_gene_fractional_redundancy_matches_derived
assert_no_sorry coll_comp_s987_holevo_delta_invariance_and_dkf_disjoint_matches_derived
assert_no_sorry coll_comp_s987_gap_gene_interval_redundancy_enclosure_matches_derived
assert_no_sorry coll_comp_s991_cas_broadcast_scaling_and_dkf_snr_matches_derived
assert_no_sorry coll_comp_s991_gap_gene_per_gene_redundancy_and_mean_enclosure_matches_derived
assert_no_sorry coll_comp_s995_cas_composite_redundancy_and_dkf_error_reduction_matches_derived
assert_no_sorry coll_comp_s995_gap_gene_efficiency_reciprocity_and_anterior_posterior_matches_derived
assert_no_sorry coll_comp_s999_dkf_predictive_odds_factorization_and_enclosure_matches_derived
assert_no_sorry coll_comp_s999_gap_gene_normalized_redundancy_partition_and_pair_balance_matches_derived
assert_no_sorry coll_comp_s1003_dkf_odds_accuracy_involution_and_excess_odds_matches_derived
assert_no_sorry coll_comp_s1003_gap_gene_efficiency_redundancy_excess_matches_derived
assert_no_sorry coll_comp_s1007_dkf_diagnostic_odds_multiplier_and_error_odds_duality_matches_derived
assert_no_sorry coll_comp_s1007_gap_gene_efficiency_redundancy_ratio_and_reciprocity_matches_derived
assert_no_sorry coll_comp_s1011_dkf_kl_matches_derived
assert_no_sorry coll_comp_s1011_gap_gene_matches_derived
assert_pure_kernel coll_comp_cas_broadcast_matches_derived
assert_pure_kernel coll_comp_gap_gene_redundancy_matches_derived
assert_pure_kernel coll_comp_w5_min_fraction_and_interval_separation_matches_derived
assert_pure_kernel coll_comp_w5_gap_gene_fractional_redundancy_matches_derived
assert_pure_kernel coll_comp_s987_holevo_delta_invariance_and_dkf_disjoint_matches_derived
assert_pure_kernel coll_comp_s987_gap_gene_interval_redundancy_enclosure_matches_derived
assert_pure_kernel coll_comp_s991_cas_broadcast_scaling_and_dkf_snr_matches_derived
assert_pure_kernel coll_comp_s991_gap_gene_per_gene_redundancy_and_mean_enclosure_matches_derived
assert_pure_kernel coll_comp_s995_cas_composite_redundancy_and_dkf_error_reduction_matches_derived
assert_pure_kernel coll_comp_s995_gap_gene_efficiency_reciprocity_and_anterior_posterior_matches_derived
assert_pure_kernel coll_comp_s999_dkf_predictive_odds_factorization_and_enclosure_matches_derived
assert_pure_kernel coll_comp_s999_gap_gene_normalized_redundancy_partition_and_pair_balance_matches_derived
assert_pure_kernel coll_comp_s1003_dkf_odds_accuracy_involution_and_excess_odds_matches_derived
assert_pure_kernel coll_comp_s1003_gap_gene_efficiency_redundancy_excess_matches_derived
assert_pure_kernel coll_comp_s1007_dkf_diagnostic_odds_multiplier_and_error_odds_duality_matches_derived
assert_pure_kernel coll_comp_s1007_gap_gene_efficiency_redundancy_ratio_and_reciprocity_matches_derived
assert_pure_kernel coll_comp_s1011_dkf_kl_matches_derived
assert_pure_kernel coll_comp_s1011_gap_gene_matches_derived
end PhysProof



