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
   cross-reference scale. The Dubuis et al. 2013 gap-gene ≈4.2 bits is
   deliberately OMITTED: its exact uncertainty could not be verified
   against the primary full text at authoring time (fabricating an
   error bar would violate Core Principle 5).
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
Puchalla et al. report for the retinal population code.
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
end PhysProof
