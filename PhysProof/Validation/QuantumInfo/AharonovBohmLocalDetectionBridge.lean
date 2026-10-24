/- @dashboard
id: aharonov_bohm_local_detection_bridge
label: Fixed local correlation test for specified extensions
domain: quantum_info
phase: 10
difficulty: medium
blocks:
blockedBy: aharonov_bohm_local_measurement
desc: Links sequential local readouts to joint correlations and a fixed five-copy test.
relevance: Quantifies finite detection with fresh copies and coherent record-basis access.
ref: Schwindt et al., Quantitative wave-particle duality and non-erasing quantum erasure (1999)
url: https://arxiv.org/abs/quant-ph/9908072
-/
/- PLAIN
Reading the path and record in suitable bases gives correlated paired answers.
For two specified preparations, five independent pairs give a useful but fallible
decision. Reading the record in the wrong basis loses that distinguishing signal.
confidence: 95
breaks: The test needs specified preparations, basis access and independent fresh copies.
-/
import PhysProof.Physics.Quantum.AharonovBohmLocalMeasurement
import PhysProof.Validation.QuantumInfo.AharonovBohmPhaseChannelBridge

/-! The five-copy test and its settings are fixed before data. All outcomes are
retained and paired; no record conditioning or optional stopping is used.
The alternative consists of two specified finite extensions, not all possible
environments consistent with a reduced path channel. The optical source motivates
basis access; it supplies neither these synthetic weights nor this decision rule.
The predecessor's stored phase uncertainty and all experiment data stay unchanged.
-/

namespace PhysProof.AharonovBohmLocalDetectionBridge
noncomputable section
open Matrix ComplexConjugate
open scoped BigOperators ComplexOrder RealInnerProductSpace Kronecker
open AharonovBohmLocalMeasurement AharonovBohmPhaseChannelBridge
set_option autoImplicit false

/-- The local Kraus-square effect is exactly the predecessor's joint projector. -/
theorem effect_identification (o : Pair) : localReadout.mats o = jointReadout.mats o := by
  apply HermitianMat.ext
  change (jointK o)ᴴ * jointK o = _
  rw [joint_square]
  simp only [jointReadout, HermitianMat.mat_smul]
  ext ⟨i,j⟩ ⟨k,l⟩
  rcases o with ⟨a,b⟩
  fin_cases a <;> fin_cases b <;> fin_cases i <;> fin_cases j <;>
    fin_cases k <;> fin_cases l <;>
    norm_num [jointK, Matrix.kronecker_apply, zProjector, xProjector, signX,
      Matrix.diagonal_apply, jointReadout, rankOne, analysisVector, Matrix.vecMulVec,
      Complex.real_smul, -HermitianMat.mat_apply]

/-- This operational identification holds for every density, not only the controls. -/
theorem operational_readout (ρ : MState Pair) :
    localReadout.measure ρ = jointReadout.measure ρ := by
  apply ProbDistribution.ext
  intro o
  apply Subtype.ext
  change ⟪localReadout.mats o, ρ.M⟫ = ⟪jointReadout.mats o, ρ.M⟫
  rw [effect_identification]

theorem both_orders_born (ρ : MState Pair) (o : Pair) :
    (Matrix.trace (pathThenRecord o ρ.M.mat)).re = (jointReadout.measure ρ o : ℝ) ∧
    (Matrix.trace (recordThenPath o ρ.M.mat)).re = (jointReadout.measure ρ o : ℝ) := by
  have h := sequential_probability o ρ
  rw [operational_readout] at h
  constructor
  · exact h
  · rw [(sequential_branches o ρ.M.mat).2,
      ← (sequential_branches o ρ.M.mat).1]
    exact h

def pairedLaw (ρ : MState Pair) : ProbDistribution Qubit := agreement (localReadout.measure ρ)

theorem coherent_agreement : (pairedLaw coherentControl 0 : ℝ) = 49/50 := by
  change (localReadout.measure coherentControl (0,0) : ℝ) +
    (localReadout.measure coherentControl (1,1) : ℝ) = _
  rw [operational_readout, coherent_joint_probability, coherent_joint_probability]
  norm_num

theorem classical_agreement : (pairedLaw classicalControl 0 : ℝ) = 1/2 := by
  change (localReadout.measure classicalControl (0,0) : ℝ) +
    (localReadout.measure classicalControl (1,1) : ℝ) = _
  rw [operational_readout, classical_joint_probability, classical_joint_probability]
  norm_num

/-- An actual normalized finite law of fresh, paired local measurements. -/
def decisionLaw (ρ : MState Pair) := fiveCopies (pairedLaw ρ)

/-- Exact positive false-positive probability, below five percent. -/
theorem classical_error :
    (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) = 1/32 ∧
    0 < (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) ∧
    (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) < 1/20 := by
  simp only [decisionLaw, five_agreements, classical_agreement]
  norm_num

/-- High power still leaves a nonzero failure probability in the coherent model. -/
theorem coherent_power :
    (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) = (49/50 : ℝ)^5 ∧
    9/10 < (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) ∧
    0 < 1 - (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) := by
  simp only [decisionLaw, five_agreements, coherent_agreement]
  norm_num

/-- Replacing record X by record Z is an actual local product-basis POVM. -/
def recordZReadout : POVM Pair Pair where
  mats o := ⟨Matrix.diagonal (fun i => if i = o then 1 else 0),
    (Matrix.posSemidef_diagonal_iff.mpr (by intro i; split_ifs <;> norm_num)).1⟩
  nonneg o := HermitianMat.zero_le_iff.mpr
    (Matrix.posSemidef_diagonal_iff.mpr (by intro i; split_ifs <;> norm_num))
  normalized := by
    apply HermitianMat.ext
    refine (HermitianMat.mat_finset_sum
      (fun o : Pair => (⟨Matrix.diagonal (fun i => if i = o then 1 else 0),
        (Matrix.posSemidef_diagonal_iff.mpr
          (by intro i; split_ifs <;> norm_num)).1⟩ : HermitianMat Pair ℂ))
      Finset.univ).trans ?_
    change (∑ o : Pair, Matrix.diagonal (fun i => if i = o then (1 : ℂ) else 0)) = 1
    ext i j
    simp [Matrix.sum_apply, Matrix.diagonal_apply, Matrix.one_apply]

/-- The basis control also consists of local tensor-factor projectors. -/
theorem recordZ_local_effect (o : Pair) :
    (recordZReadout.mats o).mat = zProjector o.1 ⊗ₖ zProjector o.2 := by
  change Matrix.diagonal (fun i => if i = o then (1 : ℂ) else 0) = _
  ext ⟨i,j⟩ ⟨k,l⟩
  rcases o with ⟨a,b⟩
  fin_cases a <;> fin_cases b <;> fin_cases i <;> fin_cases j <;>
    fin_cases k <;> fin_cases l <;>
    norm_num [recordZReadout, zProjector, Matrix.kronecker_apply, Matrix.diagonal_apply,
      -HermitianMat.mat_apply]

theorem recordZ_probability (ρ : MState Pair) (o : Pair) :
    (recordZReadout.measure ρ o : ℝ) = (ρ.M.mat o o).re := by
  change ⟪recordZReadout.mats o, ρ.M⟫ = _
  rw [HermitianMat.inner_eq_re_trace]
  change (Matrix.trace (Matrix.diagonal (fun i => if i = o then (1 : ℂ) else 0) *
    ρ.M.mat)).re = _
  simp [recordZReadout, Matrix.trace, Matrix.mul_apply, Matrix.diagonal_apply,
    -HermitianMat.mat_apply]

/-- With record Z, the complete joint laws coincide, despite the states differing. -/
theorem wrong_basis_control :
    recordZReadout.measure coherentControl = recordZReadout.measure classicalControl := by
  apply ProbDistribution.ext
  intro o
  apply Subtype.ext
  change (recordZReadout.measure coherentControl o : ℝ) =
    (recordZReadout.measure classicalControl o : ℝ)
  rw [recordZ_probability, recordZ_probability, coherentControl_matrix, classicalControl_matrix]
  simp

/-- Record access and paired correlations are needed for this operational separation. -/
theorem access_control {X : Type*} [Fintype X] (M : POVM X Qubit) :
    M.measure coherentControl.traceRight = M.measure classicalControl.traceRight :=
  control_all_path_readouts M

example : (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) < 1/20 :=
  classical_error.2.2

/-- Coherent versus classical paired local readout agreement gap (`49/50 - 1/2 = 12/25`)
and strict separation of their five-copy all-agreement decision probabilities. -/
theorem ab_local_paired_agreement_gap_matches_derived :
    (pairedLaw coherentControl 0 : ℝ) - (pairedLaw classicalControl 0 : ℝ) = 12 / 25 ∧
    (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) <
      (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) := by
  refine ⟨?_, ?_⟩
  · rw [coherent_agreement, classical_agreement]
    norm_num
  · linarith [classical_error.2.2, coherent_power.2.1]

/-- Sequential path-then-record and record-then-path readouts yield identical Born probabilities,
while switching the record readout to the Z basis erases the coherent/classical distinction. -/
theorem ab_sequential_commutation_and_basis_erasure_matches_derived (ρ : MState Pair) (o : Pair) :
    (Matrix.trace (pathThenRecord o ρ.M.mat)).re =
      (Matrix.trace (recordThenPath o ρ.M.mat)).re ∧
    recordZReadout.measure coherentControl o = recordZReadout.measure classicalControl o := by
  refine ⟨?_, ?_⟩
  · rw [(both_orders_born ρ o).1, (both_orders_born ρ o).2]
  · rw [wrong_basis_control]

/-- Exact five-copy all-agreement decision probabilities (`(49/50)^5` for coherent vs `1/32`
for classical) place the coherent detection power inside the `[9/10, 11/10]`
`AharonovBohmTest` band while excluding the classical false-positive rate. -/
theorem ab_loc_w6_five_copy_decision_bounds_matches_derived :
    (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) = (49 / 50 : ℝ) ^ 5 ∧
    (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) = 1 / 32 ∧
    (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) ∈
      TestablePrediction.theoreticalBound (alpha := AharonovBohmTest) ∧
    (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) ∉
      TestablePrediction.theoreticalBound (alpha := AharonovBohmTest) := by
  refine ⟨coherent_power.1, classical_error.1, ?_, ?_⟩
  · change (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) ∈ Set.Icc (9 / 10) (11 / 10)
    rw [coherent_power.1, Set.mem_Icc]
    constructor <;> norm_num
  · change (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) ∉ Set.Icc (9 / 10) (11 / 10)
    rw [classical_error.1, Set.mem_Icc]
    norm_num

/-- Measuring the record in the Z basis yields identical outcome probabilities (`8/25` when
`o.2 = 0` and `9/50` when `o.2 = 1`) for both coherent and classical extensions, whereas
the X-basis paired agreement/disagreement law is normalized to `aharonov_bohm_phase_ratio.value = 1`
with agreement `49/50` vs `1/2`. -/
theorem ab_loc_w6_wrong_basis_diagonal_probabilities_matches_derived :
    (∀ o : Pair, (recordZReadout.measure coherentControl o : ℝ) =
      if o.2 = 0 then 8 / 25 else 9 / 50) ∧
    (∀ o : Pair, (recordZReadout.measure classicalControl o : ℝ) =
      if o.2 = 0 then 8 / 25 else 9 / 50) ∧
    (pairedLaw coherentControl 0 : ℝ) + (pairedLaw coherentControl 1 : ℝ) =
      (aharonov_bohm_phase_ratio.value : ℝ) := by
  refine ⟨?_, ?_, ?_⟩
  · intro ⟨a, b⟩
    rw [recordZ_probability, coherentControl_matrix]
    fin_cases a <;> fin_cases b <;> norm_num [controlAmplitude]
  · intro ⟨a, b⟩
    rw [← wrong_basis_control, recordZ_probability, coherentControl_matrix]
    fin_cases a <;> fin_cases b <;> norm_num [controlAmplitude]
  · have hnorm := (pairedLaw coherentControl).normalized
    simp only [Fin.sum_univ_two] at hnorm
    rw [aharonov_bohm_phase_ratio_value]
    exact hnorm

/-- Derived paired disagreement probabilities (`1/50` coherent vs `1/2` classical) and
single-copy parity expectations (`24/25` coherent vs `0` classical), with the coherent
parity expectation lying inside `TestablePrediction.theoreticalBound (alpha := AharonovBohmTest)`. -/
theorem ab_loc_w3_paired_disagreement_and_parity_expectation_matches_derived :
    (pairedLaw coherentControl 1 : ℝ) = 1 / 50 ∧
    (pairedLaw classicalControl 1 : ℝ) = 1 / 2 ∧
    (pairedLaw coherentControl 0 : ℝ) - (pairedLaw coherentControl 1 : ℝ) = 24 / 25 ∧
    (pairedLaw classicalControl 0 : ℝ) - (pairedLaw classicalControl 1 : ℝ) = 0 ∧
    (pairedLaw coherentControl 0 : ℝ) - (pairedLaw coherentControl 1 : ℝ) ∈
      TestablePrediction.theoreticalBound (alpha := AharonovBohmTest) := by
  have hnorm_coh := (pairedLaw coherentControl).normalized
  simp only [Fin.sum_univ_two] at hnorm_coh
  have hcoh1 : (pairedLaw coherentControl 1 : ℝ) = 1 / 50 := by
    linarith [hnorm_coh, coherent_agreement]
  have hnorm_cls := (pairedLaw classicalControl).normalized
  simp only [Fin.sum_univ_two] at hnorm_cls
  have hcls1 : (pairedLaw classicalControl 1 : ℝ) = 1 / 2 := by
    linarith [hnorm_cls, classical_agreement]
  refine ⟨hcoh1, hcls1, ?_, ?_, ?_⟩
  · rw [coherent_agreement, hcoh1]
    norm_num
  · rw [classical_agreement, hcls1]
    norm_num
  · change (pairedLaw coherentControl 0 : ℝ) - (pairedLaw coherentControl 1 : ℝ) ∈
      Set.Icc (9 / 10) (11 / 10)
    rw [coherent_agreement, hcoh1, Set.mem_Icc]
    constructor <;> norm_num

/-- Derived five-copy all-agreement likelihood ratio (`32 * (49/50)^5`), Youden informedness
lower bound (`> 17/20`), combined type-I plus type-II error upper bound (`< 3/20`), and
path-only recombiner indistinguishability. -/
theorem ab_loc_w3_five_copy_likelihood_ratio_and_error_sum_matches_derived :
    (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) /
      (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) =
      32 * (49 / 50 : ℝ) ^ 5 ∧
    17 / 20 < (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) -
      (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) ∧
    (decisionLaw classicalControl (((0,0),(0,0)),0) : ℝ) +
      ((aharonov_bohm_phase_ratio.value : ℝ) -
        (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ)) < 3 / 20 ∧
    portReadout.measure coherentControl.traceRight =
      portReadout.measure classicalControl.traceRight := by
  refine ⟨?_, ?_, ?_, access_control portReadout⟩
  · rw [coherent_power.1, classical_error.1]
    ring
  · linarith [coherent_power.2.1, classical_error.2.2]
  · rw [aharonov_bohm_phase_ratio_value]
    linarith [coherent_power.2.1, classical_error.2.2]

/-- Derived individual local readout outcome probabilities (`49/100` correlated and `1/100`
anticorrelated for `coherentControl`, vs uniform `1/4` for `classicalControl`), together with
the exact five-copy coherent false-negative rate `1 - (49/50)^5` bracketed in `[9/100, 1/10]`
and `AharonovBohmTest` consistency. -/
theorem ab_loc_s992_local_outcome_distribution_and_false_negative_bounds_matches_derived :
    (localReadout.measure coherentControl (0, 0) : ℝ) = 49 / 100 ∧
    (localReadout.measure coherentControl (0, 1) : ℝ) = 1 / 100 ∧
    (localReadout.measure classicalControl (0, 0) : ℝ) = 1 / 4 ∧
    (aharonov_bohm_phase_ratio.value : ℝ) -
      (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) =
        1 - (49 / 50 : ℝ) ^ 5 ∧
    (aharonov_bohm_phase_ratio.value : ℝ) -
      (decisionLaw coherentControl (((0,0),(0,0)),0) : ℝ) ∈
        Set.Icc (9 / 100 : ℝ) (1 / 10) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [operational_readout, coherent_joint_probability (0, 0)]
    norm_num
  · rw [operational_readout, coherent_joint_probability (0, 1)]
    norm_num
  · rw [operational_readout, classical_joint_probability (0, 0)]
  · rw [aharonov_bohm_phase_ratio_value, coherent_power.1]
  · rw [aharonov_bohm_phase_ratio_value, coherent_power.1, Set.mem_Icc]
    constructor <;> norm_num

/-- Derived Z-basis record readout marginal sum (`8/25 + 9/50 = 1/2` on each path branch),
complete four-outcome Z-basis normalization (`aharonov_bohm_phase_ratio.value = 1`), and
classical paired agreement/disagreement normalization. -/
theorem ab_loc_s992_recordZ_parity_erasure_and_marginal_conservation_matches_derived :
    (recordZReadout.measure coherentControl (0, 0) : ℝ) +
      (recordZReadout.measure coherentControl (0, 1) : ℝ) = 1 / 2 ∧
    (recordZReadout.measure coherentControl (1, 0) : ℝ) +
      (recordZReadout.measure coherentControl (1, 1) : ℝ) = 1 / 2 ∧
    ((recordZReadout.measure coherentControl (0, 0) : ℝ) +
      (recordZReadout.measure coherentControl (1, 1) : ℝ)) =
    ((recordZReadout.measure classicalControl (0, 0) : ℝ) +
      (recordZReadout.measure classicalControl (1, 1) : ℝ)) ∧
    (pairedLaw classicalControl 0 : ℝ) + (pairedLaw classicalControl 1 : ℝ) =
      (aharonov_bohm_phase_ratio.value : ℝ) := by
  have hz := ab_loc_w6_wrong_basis_diagonal_probabilities_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [hz (0, 0), hz (0, 1)]
    norm_num
  · rw [hz (1, 0), hz (1, 1)]
    norm_num
  · rw [wrong_basis_control]
  · have hnorm := (pairedLaw classicalControl).normalized
    simp only [Fin.sum_univ_two] at hnorm
    rw [aharonov_bohm_phase_ratio_value]
    exact hnorm

/-- Derived paired-parity collision probability (`(49/50)² + (1/50)² = 1201/1250` for `coherentControl`
versus `(1/2)² + (1/2)² = 1/2` for `classicalControl`), collision excess `288/625`, single-copy
agreement likelihood ratio `49/25` and disagreement suppression ratio `25`, and
`TestablePrediction.isConsistent` witness. -/
theorem ab_loc_s996_paired_collision_purity_and_single_copy_likelihood_matches_derived :
    (pairedLaw coherentControl 0 : ℝ) ^ 2 + (pairedLaw coherentControl 1 : ℝ) ^ 2 = 1201 / 1250 ∧
    (pairedLaw classicalControl 0 : ℝ) ^ 2 + (pairedLaw classicalControl 1 : ℝ) ^ 2 = 1 / 2 ∧
    ((pairedLaw coherentControl 0 : ℝ) ^ 2 + (pairedLaw coherentControl 1 : ℝ) ^ 2) -
      ((pairedLaw classicalControl 0 : ℝ) ^ 2 + (pairedLaw classicalControl 1 : ℝ) ^ 2) = 288 / 625 ∧
    (pairedLaw coherentControl 0 : ℝ) / (pairedLaw classicalControl 0 : ℝ) = 49 / 25 ∧
    (pairedLaw classicalControl 1 : ℝ) / (pairedLaw coherentControl 1 : ℝ) = 25 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hw3 := ab_loc_w3_paired_disagreement_and_parity_expectation_matches_derived
  refine ⟨?_, ?_, ?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [coherent_agreement, hw3.1]
    norm_num
  · rw [classical_agreement, hw3.2.1]
    norm_num
  · rw [coherent_agreement, hw3.1, classical_agreement, hw3.2.1]
    norm_num
  · rw [coherent_agreement, classical_agreement]
    norm_num
  · rw [hw3.1, hw3.2.1]
    norm_num

/-- Derived five-copy Youden J-statistic (`(49/50)⁵ - 1/32 ∈ [872/1000, 873/1000]`),
four-outcome Z-basis record readout collision probability (`2(8/25)² + 2(9/50)² = 337/1250`,
matching the classical control), and interval membership of `aharonov_bohm_phase_ratio.value`. -/
theorem ab_loc_s996_five_copy_youden_index_enclosure_and_recordZ_collision_matches_derived :
    (decisionLaw coherentControl (((0, 0), (0, 0)), 0) : ℝ) -
      (decisionLaw classicalControl (((0, 0), (0, 0)), 0) : ℝ) =
      (49 / 50 : ℝ) ^ 5 - 1 / 32 ∧
    (decisionLaw coherentControl (((0, 0), (0, 0)), 0) : ℝ) -
      (decisionLaw classicalControl (((0, 0), (0, 0)), 0) : ℝ) ∈
      Set.Icc (872 / 1000 : ℝ) (873 / 1000) ∧
    (recordZReadout.measure coherentControl (0, 0) : ℝ) ^ 2 +
      (recordZReadout.measure coherentControl (0, 1) : ℝ) ^ 2 +
      (recordZReadout.measure coherentControl (1, 0) : ℝ) ^ 2 +
      (recordZReadout.measure coherentControl (1, 1) : ℝ) ^ 2 = 337 / 1250 ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  have hz := ab_loc_w6_wrong_basis_diagonal_probabilities_matches_derived.1
  refine ⟨?_, ?_, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  · rw [coherent_power.1, classical_error.1]
  · rw [coherent_power.1, classical_error.1, Set.mem_Icc]
    constructor <;> norm_num
  · rw [hz (0, 0), hz (0, 1), hz (1, 0), hz (1, 1)]
    norm_num

/-- Derived binary paired-parity total variation distance (`12/25`), single-copy coherent
agreement odds ratio (`49/1 = 49`), classical agreement odds ratio (`1`), and
`TestablePrediction.isConsistent` witness. -/
theorem ab_loc_s1000_paired_total_variation_and_single_copy_odds_ratio_matches_derived :
    (1 / 2 : ℝ) *
      (|(pairedLaw coherentControl 0 : ℝ) - (pairedLaw classicalControl 0 : ℝ)| +
        |(pairedLaw coherentControl 1 : ℝ) - (pairedLaw classicalControl 1 : ℝ)|) = 12 / 25 ∧
    (pairedLaw coherentControl 0 : ℝ) / (pairedLaw coherentControl 1 : ℝ) = 49 ∧
    (pairedLaw classicalControl 0 : ℝ) / (pairedLaw classicalControl 1 : ℝ) =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hw3 := ab_loc_w3_paired_disagreement_and_parity_expectation_matches_derived
  refine ⟨?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [coherent_agreement, hw3.1, classical_agreement, hw3.2.1]
    norm_num
  · rw [coherent_agreement, hw3.1]
    norm_num
  · rw [classical_agreement, hw3.2.1, aharonov_bohm_phase_ratio_value]
    norm_num

/-- Derived Z-basis record readout branch asymmetry (`8/25 - 9/50 = 7/50` on each path branch),
five-copy classical true-negative specificity (`1 - 1/32 = 31/32`), balanced two-class accuracy
enclosure in `[936/1000, 937/1000]`, and interval membership of
`aharonov_bohm_phase_ratio.value`. -/
theorem ab_loc_s1000_recordZ_asymmetry_and_five_copy_specificity_matches_derived :
    (recordZReadout.measure coherentControl (0, 0) : ℝ) -
      (recordZReadout.measure coherentControl (0, 1) : ℝ) = 7 / 50 ∧
    (recordZReadout.measure coherentControl (1, 0) : ℝ) -
      (recordZReadout.measure coherentControl (1, 1) : ℝ) = 7 / 50 ∧
    (aharonov_bohm_phase_ratio.value : ℝ) -
      (decisionLaw classicalControl (((0, 0), (0, 0)), 0) : ℝ) = 31 / 32 ∧
    ((decisionLaw coherentControl (((0, 0), (0, 0)), 0) : ℝ) +
      ((aharonov_bohm_phase_ratio.value : ℝ) -
        (decisionLaw classicalControl (((0, 0), (0, 0)), 0) : ℝ))) / 2 ∈
      Set.Icc (936 / 1000 : ℝ) (937 / 1000) ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  have hz := ab_loc_w6_wrong_basis_diagonal_probabilities_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  · rw [hz (0, 0), hz (0, 1)]
    norm_num
  · rw [hz (1, 0), hz (1, 1)]
    norm_num
  · rw [aharonov_bohm_phase_ratio_value, classical_error.1]
    norm_num
  · rw [coherent_power.1, aharonov_bohm_phase_ratio_value, classical_error.1, Set.mem_Icc]
    constructor <;> norm_num

/-- Derived binary paired-parity Bernoulli variance (`(49/50)(1/50) = 49/2500` for
`coherentControl` versus `1/4` for `classicalControl`), squared Euclidean (`ℓ₂²`) distance
`2 (12/25)² = 288/625` between their paired-parity laws, and `TestablePrediction.isConsistent`
witness. -/
theorem ab_loc_s1004_paired_bernoulli_variance_and_euclidean_distance_matches_derived :
    (pairedLaw coherentControl 0 : ℝ) * (pairedLaw coherentControl 1 : ℝ) = 49 / 2500 ∧
    (pairedLaw classicalControl 0 : ℝ) * (pairedLaw classicalControl 1 : ℝ) = 1 / 4 ∧
    ((pairedLaw coherentControl 0 : ℝ) - (pairedLaw classicalControl 0 : ℝ)) ^ 2 +
      ((pairedLaw coherentControl 1 : ℝ) - (pairedLaw classicalControl 1 : ℝ)) ^ 2 =
      2 * (12 / 25 : ℝ) ^ 2 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hw3 := ab_loc_w3_paired_disagreement_and_parity_expectation_matches_derived
  refine ⟨?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [coherent_agreement, hw3.1]
    norm_num
  · rw [classical_agreement, hw3.2.1]
    norm_num
  · rw [coherent_agreement, hw3.1, classical_agreement, hw3.2.1]
    norm_num

/-- Derived Z-basis record readout branch odds ratio (`(8/25)/(9/50) = 16/9` on each path branch),
four-outcome Z-basis linear entropy (`1 - 337/1250 = 913/1250`), and interval membership of
`aharonov_bohm_phase_ratio.value`. -/
theorem ab_loc_s1004_recordZ_branch_odds_ratio_and_linear_entropy_matches_derived :
    (recordZReadout.measure coherentControl (0, 0) : ℝ) /
      (recordZReadout.measure coherentControl (0, 1) : ℝ) = 16 / 9 ∧
    (recordZReadout.measure coherentControl (1, 0) : ℝ) /
      (recordZReadout.measure coherentControl (1, 1) : ℝ) = 16 / 9 ∧
    (aharonov_bohm_phase_ratio.value : ℝ) -
      ((recordZReadout.measure coherentControl (0, 0) : ℝ) ^ 2 +
        (recordZReadout.measure coherentControl (0, 1) : ℝ) ^ 2 +
        (recordZReadout.measure coherentControl (1, 0) : ℝ) ^ 2 +
        (recordZReadout.measure coherentControl (1, 1) : ℝ) ^ 2) = 913 / 1250 ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  have hz := ab_loc_w6_wrong_basis_diagonal_probabilities_matches_derived.1
  refine ⟨?_, ?_, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  · rw [hz (0, 0), hz (0, 1)]
    norm_num
  · rw [hz (1, 0), hz (1, 1)]
    norm_num
  · rw [hz (0, 0), hz (0, 1), hz (1, 0), hz (1, 1), aharonov_bohm_phase_ratio_value]
    norm_num

/-- Derived binary paired-parity cross-collision inner product (`1/2`) between `coherentControl`
and `classicalControl`, harmonic mean `49/1250` of coherent agreement and disagreement,
symmetrized odds difference `49 - 1/49 = 2400/49`, and `TestablePrediction.isConsistent`
witness. -/
theorem ab_loc_s1008_paired_cross_inner_product_and_harmonic_mean_matches_derived :
    (pairedLaw coherentControl 0 : ℝ) * (pairedLaw classicalControl 0 : ℝ) +
      (pairedLaw coherentControl 1 : ℝ) * (pairedLaw classicalControl 1 : ℝ) = 1 / 2 ∧
    2 / (1 / (pairedLaw coherentControl 0 : ℝ) + 1 / (pairedLaw coherentControl 1 : ℝ)) =
      49 / 1250 ∧
    (pairedLaw coherentControl 0 : ℝ) / (pairedLaw coherentControl 1 : ℝ) -
      (pairedLaw coherentControl 1 : ℝ) / (pairedLaw coherentControl 0 : ℝ) = 2400 / 49 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hw3 := ab_loc_w3_paired_disagreement_and_parity_expectation_matches_derived
  refine ⟨?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [coherent_agreement, hw3.1, classical_agreement, hw3.2.1]
    norm_num
  · rw [coherent_agreement, hw3.1]
    norm_num
  · rw [coherent_agreement, hw3.1]
    norm_num

/-- Derived Z-basis record readout product-state determinant vanishing (`P_Z(0,0) P_Z(1,1) -
P_Z(0,1) P_Z(1,0) = 0`), squared Euclidean (`ℓ₂²`) distance `49/2500` from the four-outcome
uniform distribution, and five-copy total error sum enclosure in `[127/1000, 128/1000]`,
alongside `TestablePrediction.isConsistent` witness. -/
theorem ab_loc_s1008_recordZ_determinant_and_uniform_distance_matches_derived :
    (recordZReadout.measure coherentControl (0, 0) : ℝ) *
        (recordZReadout.measure coherentControl (1, 1) : ℝ) -
      (recordZReadout.measure coherentControl (0, 1) : ℝ) *
        (recordZReadout.measure coherentControl (1, 0) : ℝ) = 0 ∧
    ((recordZReadout.measure coherentControl (0, 0) : ℝ) - 1 / 4) ^ 2 +
      ((recordZReadout.measure coherentControl (0, 1) : ℝ) - 1 / 4) ^ 2 +
      ((recordZReadout.measure coherentControl (1, 0) : ℝ) - 1 / 4) ^ 2 +
      ((recordZReadout.measure coherentControl (1, 1) : ℝ) - 1 / 4) ^ 2 = 49 / 2500 ∧
    (((aharonov_bohm_phase_ratio.value : ℝ) -
      (decisionLaw coherentControl (((0, 0), 0, 0), 0) : ℝ)) +
      (decisionLaw classicalControl (((0, 0), 0, 0), 0) : ℝ)) ∈
      Set.Icc (127 / 1000 : ℝ) (128 / 1000) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hz := ab_loc_w6_wrong_basis_diagonal_probabilities_matches_derived.1
  refine ⟨?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [hz (0, 0), hz (0, 1), hz (1, 0), hz (1, 1)]
    norm_num
  · rw [hz (0, 0), hz (0, 1), hz (1, 0), hz (1, 1)]
    norm_num
  · rw [coherent_power.1, aharonov_bohm_phase_ratio_value, classical_error.1, Set.mem_Icc]
    constructor <;> norm_num

/-- Derived binary paired-parity cubic collision moment (`P_coh(0)³ + P_coh(1)³ = 2353/2500`),
classical baseline (`P_cl(0)³ + P_cl(1)³ = 1/4`), their difference
(`432/625 * aharonov_bohm_phase_ratio.value`), and `TestablePrediction.isConsistent` witness. -/
theorem ab_loc_s1012_paired_matches_derived :
    (pairedLaw coherentControl 0 : ℝ) ^ 3 + (pairedLaw coherentControl 1 : ℝ) ^ 3 =
      2353 / 2500 ∧
    (pairedLaw classicalControl 0 : ℝ) ^ 3 + (pairedLaw classicalControl 1 : ℝ) ^ 3 =
      1 / 4 ∧
    ((pairedLaw coherentControl 0 : ℝ) ^ 3 + (pairedLaw coherentControl 1 : ℝ) ^ 3) -
      ((pairedLaw classicalControl 0 : ℝ) ^ 3 + (pairedLaw classicalControl 1 : ℝ) ^ 3) =
      (432 / 625) * (aharonov_bohm_phase_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hw3 := ab_loc_w3_paired_disagreement_and_parity_expectation_matches_derived
  refine ⟨?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [coherent_agreement, hw3.1]
    norm_num
  · rw [classical_agreement, hw3.2.1]
    norm_num
  · rw [coherent_agreement, hw3.1, classical_agreement, hw3.2.1,
        aharonov_bohm_phase_ratio_value]
    norm_num

/-- Derived four-outcome Z-basis cubic probability sum (`∑ P_Z(i,j)³ = 193/2500`), four-outcome
Z-basis harmonic mean (`144/625 * aharonov_bohm_phase_ratio.value`), and interval membership of
`aharonov_bohm_phase_ratio.value`. -/
theorem ab_loc_s1012_recZ_cub_matches_derived :
    (recordZReadout.measure coherentControl (0, 0) : ℝ) ^ 3 +
      (recordZReadout.measure coherentControl (0, 1) : ℝ) ^ 3 +
      (recordZReadout.measure coherentControl (1, 0) : ℝ) ^ 3 +
      (recordZReadout.measure coherentControl (1, 1) : ℝ) ^ 3 = 193 / 2500 ∧
    4 / (1 / (recordZReadout.measure coherentControl (0, 0) : ℝ) +
      1 / (recordZReadout.measure coherentControl (0, 1) : ℝ) +
      1 / (recordZReadout.measure coherentControl (1, 0) : ℝ) +
      1 / (recordZReadout.measure coherentControl (1, 1) : ℝ)) =
      (144 / 625) * (aharonov_bohm_phase_ratio.value : ℝ) ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  have hz := ab_loc_w6_wrong_basis_diagonal_probabilities_matches_derived.1
  refine ⟨?_, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  · rw [hz (0, 0), hz (0, 1), hz (1, 0), hz (1, 1)]
    norm_num
  · rw [hz (0, 0), hz (0, 1), hz (1, 0), hz (1, 1), aharonov_bohm_phase_ratio_value]
    norm_num

#check ab_local_paired_agreement_gap_matches_derived
#check ab_sequential_commutation_and_basis_erasure_matches_derived
#check ab_loc_w6_five_copy_decision_bounds_matches_derived
#check ab_loc_w6_wrong_basis_diagonal_probabilities_matches_derived
#check ab_loc_w3_paired_disagreement_and_parity_expectation_matches_derived
#check ab_loc_w3_five_copy_likelihood_ratio_and_error_sum_matches_derived
#check ab_loc_s992_local_outcome_distribution_and_false_negative_bounds_matches_derived
#check ab_loc_s992_recordZ_parity_erasure_and_marginal_conservation_matches_derived
#check ab_loc_s996_paired_collision_purity_and_single_copy_likelihood_matches_derived
#check ab_loc_s996_five_copy_youden_index_enclosure_and_recordZ_collision_matches_derived
#check ab_loc_s1000_paired_total_variation_and_single_copy_odds_ratio_matches_derived
#check ab_loc_s1000_recordZ_asymmetry_and_five_copy_specificity_matches_derived
#check ab_loc_s1004_paired_bernoulli_variance_and_euclidean_distance_matches_derived
#check ab_loc_s1004_recordZ_branch_odds_ratio_and_linear_entropy_matches_derived
#check ab_loc_s1008_paired_cross_inner_product_and_harmonic_mean_matches_derived
#check ab_loc_s1008_recordZ_determinant_and_uniform_distance_matches_derived
#check ab_loc_s1012_paired_matches_derived
#check ab_loc_s1012_recZ_cub_matches_derived

assert_pure_kernel effect_identification
assert_pure_kernel operational_readout
assert_pure_kernel both_orders_born
assert_pure_kernel coherent_agreement
assert_pure_kernel classical_agreement
assert_pure_kernel decisionLaw
assert_pure_kernel classical_error
assert_pure_kernel coherent_power
assert_pure_kernel recordZReadout
assert_pure_kernel recordZ_local_effect
assert_pure_kernel recordZ_probability
assert_pure_kernel wrong_basis_control
assert_pure_kernel access_control
assert_pure_kernel ab_local_paired_agreement_gap_matches_derived
assert_pure_kernel ab_sequential_commutation_and_basis_erasure_matches_derived
assert_pure_kernel ab_loc_w6_five_copy_decision_bounds_matches_derived
assert_pure_kernel ab_loc_w6_wrong_basis_diagonal_probabilities_matches_derived
assert_pure_kernel ab_loc_w3_paired_disagreement_and_parity_expectation_matches_derived
assert_pure_kernel ab_loc_w3_five_copy_likelihood_ratio_and_error_sum_matches_derived
assert_pure_kernel ab_loc_s992_local_outcome_distribution_and_false_negative_bounds_matches_derived
assert_pure_kernel ab_loc_s992_recordZ_parity_erasure_and_marginal_conservation_matches_derived
assert_pure_kernel ab_loc_s996_paired_collision_purity_and_single_copy_likelihood_matches_derived
assert_pure_kernel ab_loc_s996_five_copy_youden_index_enclosure_and_recordZ_collision_matches_derived
assert_pure_kernel ab_loc_s1000_paired_total_variation_and_single_copy_odds_ratio_matches_derived
assert_pure_kernel ab_loc_s1000_recordZ_asymmetry_and_five_copy_specificity_matches_derived
assert_pure_kernel ab_loc_s1004_paired_bernoulli_variance_and_euclidean_distance_matches_derived
assert_pure_kernel ab_loc_s1004_recordZ_branch_odds_ratio_and_linear_entropy_matches_derived
assert_pure_kernel ab_loc_s1008_paired_cross_inner_product_and_harmonic_mean_matches_derived
assert_pure_kernel ab_loc_s1008_recordZ_determinant_and_uniform_distance_matches_derived
assert_pure_kernel ab_loc_s1012_paired_matches_derived
assert_pure_kernel ab_loc_s1012_recZ_cub_matches_derived
end
end PhysProof.AharonovBohmLocalDetectionBridge


