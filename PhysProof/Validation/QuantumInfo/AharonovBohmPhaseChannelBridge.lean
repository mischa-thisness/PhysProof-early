/- @dashboard
id: aharonov_bohm_phase_channel_bridge
label: Equal path readouts and distinct joint records
domain: quantum_info
phase: 10
difficulty: medium
blocks:
blockedBy: aharonov_bohm_phase_channel
desc: Compares specified coherent and classically flagged finite phase constructions.
relevance: Access to a record changes which preparations can be distinguished.
ref: Schwindt, Kwiat and Englert, Quantitative wave-particle duality (1999)
url: https://arxiv.org/abs/quant-ph/9908072
-/
/- PLAIN
Two preparations can have identical path readings and identical separate record
readings while differing in correlations between them. Here an actual joint
measurement separates a coherent record construction from a specified classical
flag. Every outcome remains possible, so the comparison uses all recorded data.
confidence: 90
breaks: Requires access to the specified record basis; it does not identify an apparatus.
-/
import PhysProof.Physics.Quantum.AharonovBohmPhaseChannel
import PhysProof.Validation.QuantumInfo.AharonovBohmVisibilityBridge

/-! This finite model does not authenticate the predecessor's stored ±0.03
uncertainty, reconstruct an apparatus, or identify a unique environment from a
channel. Joint discrimination below is conditional on access to the specified
record basis. All older source, observations and theorem types are preserved. -/

namespace PhysProof.AharonovBohmPhaseChannelBridge
noncomputable section
open Matrix ComplexConjugate
open scoped BigOperators ComplexOrder RealInnerProductSpace
open AharonovBohmPhaseChannel AharonovBohmInterference AharonovBohmVisibility
set_option autoImplicit false

/-- A populated phase law with nonzero intermediate coherence. -/
def partialLaw : PhaseLaw (Fin 2) where
  weight := ![16/25, 9/25]
  angle := ![0, Real.pi]
  nonneg k := by fin_cases k <;> norm_num
  normalized := by norm_num [Fin.sum_univ_two]

theorem partialLaw_coherence : coherence partialLaw = 7/25 := by
  norm_num [coherence, partialLaw, Fin.sum_univ_two, phase] <;>
    apply Complex.ext <;> norm_num

/-- A balanced pure path input, with an actual density matrix. -/
def balancedState : MState (Fin 2) :=
  Quantum.HOMMeasurementBridge.density (fun _ => ((Real.sqrt 2 / 2 : ℝ) : ℂ)) (by
    simp only [Fin.sum_univ_two, Complex.normSq_ofReal]
    nlinarith [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)])

lemma balancedState_matrix (i j : Fin 2) : balancedState.M.mat i j = (1/2 : ℂ) := by
  change ((Real.sqrt 2 / 2 : ℝ) : ℂ) * star ((Real.sqrt 2 / 2 : ℝ) : ℂ) = _
  have h : (Real.sqrt 2 / 2 : ℝ) * (Real.sqrt 2 / 2) = 1/2 := by
    nlinarith [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
  simpa using congrArg Complex.ofReal h

/-- Both extensions use the very same input and the very same finite phase law. -/
def coherentControl : MState (Fin 2 × Fin 2) := recordChannel partialLaw balancedState
def classicalControl : MState (Fin 2 × Fin 2) := flaggedChannel partialLaw balancedState

/-- The path states coincide for all measurements, including any later recombiner. -/
theorem control_path_marginals : coherentControl.traceRight = classicalControl.traceRight := by
  rw [coherentControl, classicalControl, reduced_record_eq_phase, reduced_flagged_eq_phase]

/-- Rational square-root amplitudes of the chosen phase branches. -/
def controlAmplitude (ik : Fin 2 × Fin 2) : ℂ :=
  if ik.2 = 0 then 4/5 else if ik.1 = 0 then 3/5 else -3/5

lemma coherentControl_matrix (i j : Fin 2 × Fin 2) :
    coherentControl.M.mat i j = controlAmplitude i * controlAmplitude j / 2 := by
  rw [coherentControl, recordChannel_matrix]
  rcases i with ⟨i,k⟩
  rcases j with ⟨j,l⟩
  simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply,
    recordIsometry, balancedState_matrix]
  fin_cases i <;> fin_cases k <;> fin_cases j <;> fin_cases l <;>
    norm_num [kraus, pathPhase, partialLaw, phase, controlAmplitude, Real.sqrt_div] <;>
    apply Complex.ext <;> norm_num

lemma classicalControl_matrix (i j : Fin 2 × Fin 2) :
    classicalControl.M.mat i j =
      if i.2 = j.2 then controlAmplitude i * controlAmplitude j / 2 else 0 := by
  rw [classicalControl, flaggedChannel_matrix]
  rcases i with ⟨i,k⟩
  rcases j with ⟨j,l⟩
  simp only [Matrix.sum_apply, Fin.sum_univ_two, Matrix.mul_apply,
    Matrix.conjTranspose_apply, balancedState_matrix]
  fin_cases i <;> fin_cases k <;> fin_cases j <;> fin_cases l <;>
    norm_num [recordFlag, kraus, pathPhase, partialLaw, phase, controlAmplitude, Real.sqrt_div] <;>
    apply Complex.ext <;> norm_num

/-- Even the record density alone agrees; the difference is in joint correlations. -/
theorem control_record_marginals : coherentControl.traceLeft = classicalControl.traceLeft := by
  apply MState.ext_m
  change coherentControl.M.mat.traceLeft = classicalControl.M.mat.traceLeft
  ext i j
  simp only [Matrix.traceLeft, Matrix.of_apply, Fin.sum_univ_two,
    coherentControl_matrix, classicalControl_matrix]
  fin_cases i <;> fin_cases j <;> norm_num [controlAmplitude]

/-- Positive rank-one effects need no normalization premise. -/
def rankOne {d : Type*} [Fintype d] (v : d → ℂ) : HermitianMat d ℂ :=
  ⟨Matrix.vecMulVec v (star v), (Matrix.PosSemidef.outer_self_conj v).1⟩

/-- Path Z and record X basis amplitudes before the factor one over square root two. -/
def analysisVector (outcome ij : Fin 2 × Fin 2) : ℂ :=
  if ij.1 = outcome.1 then
    if outcome.2 = 0 ∨ ij.2 = 0 then 1 else -1
  else 0

/-- An actual four-outcome joint projective readout with coherent record access. -/
def jointReadout : POVM (Fin 2 × Fin 2) (Fin 2 × Fin 2) where
  mats outcome := (1/2 : ℝ) • rankOne (analysisVector outcome)
  nonneg outcome := smul_nonneg (by norm_num)
    (HermitianMat.zero_le_iff.mpr (Matrix.PosSemidef.outer_self_conj _))
  normalized := by
    apply HermitianMat.ext
    simp only [HermitianMat.mat_finset_sum, HermitianMat.mat_one, HermitianMat.mat_smul]
    ext ⟨i,j⟩ ⟨k,l⟩
    fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
      norm_num [Fintype.sum_prod_type, Fin.sum_univ_two, rankOne, analysisVector,
        Matrix.vecMulVec, Complex.real_smul, -HermitianMat.mat_apply]

/-- A balanced recombiner readout on the path density itself. -/
def portReadout : POVM (Fin 2) (Fin 2) where
  mats o := (1/2 : ℝ) • rankOne (fun i => if o = 0 ∨ i = 0 then 1 else -1)
  nonneg o := smul_nonneg (by norm_num)
    (HermitianMat.zero_le_iff.mpr (Matrix.PosSemidef.outer_self_conj _))
  normalized := by
    apply HermitianMat.ext
    simp only [HermitianMat.mat_finset_sum, HermitianMat.mat_one, HermitianMat.mat_smul]
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [Fin.sum_univ_two, rankOne, Matrix.vecMulVec, Complex.real_smul,
        -HermitianMat.mat_apply]

lemma control_path_matrix (i j : Fin 2) :
    coherentControl.traceRight.M.mat i j = if i = j then 1/2 else 7/50 := by
  change (coherentControl.M.mat.traceRight) i j = _
  simp only [Matrix.traceRight, Matrix.of_apply, Fin.sum_univ_two, coherentControl_matrix]
  fin_cases i <;> fin_cases j <;> norm_num [controlAmplitude]

/-- Born probabilities from an actual density and POVM, not an assumed fringe. -/
theorem control_port_probability (o : Fin 2) :
    (portReadout.measure coherentControl.traceRight o : ℝ) =
      if o = 0 then 16/25 else 9/25 := by
  change ⟪portReadout.mats o, coherentControl.traceRight.M⟫ = _
  rw [HermitianMat.inner_eq_re_trace]
  simp only [portReadout, jointReadout, HermitianMat.mat_smul]
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fin.sum_univ_two,
    control_path_matrix]
  fin_cases o <;>
    norm_num [portReadout, rankOne, Matrix.vecMulVec, Complex.real_smul,
      -HermitianMat.mat_apply]

/-- The predecessor's norm-derived port formula now uses the channel's actual records. -/
theorem partial_fringe (α β : ℝ) :
    born (recordA partialLaw) (recordB partialLaw) α β =
      (1 + (7/25) * Real.cos (β - α)) / 2 := by
  rw [record_fringe, partialLaw_coherence]
  simp [phase, Complex.mul_re]
  ring

/-- The density/POVM reading agrees with the dilation amplitude reading at the origin. -/
theorem port_amplitude_agreement :
    (portReadout.measure coherentControl.traceRight 0 : ℝ) =
      born (recordA partialLaw) (recordB partialLaw) 0 0 := by
  rw [control_port_probability, partial_fringe]
  norm_num

/-- An attained intermediate fringe, with extrema determined by the record overlap. -/
theorem partial_contrast :
    contrast (recordA partialLaw) (recordB partialLaw) = 7/25 := by
  apply contrast_eq_overlap _ _ (recordA_normalized partialLaw) (recordB_normalized partialLaw)
    (7/25)
  rw [record_overlap, partialLaw_coherence]
  norm_num

/-- The coherent construction has nonzero correlations in the joint readout. -/
theorem coherent_joint_probability (o : Fin 2 × Fin 2) :
    (jointReadout.measure coherentControl o : ℝ) =
      if o.1 = o.2 then 49/100 else 1/100 := by
  change ⟪jointReadout.mats o, coherentControl.M⟫ = _
  rw [HermitianMat.inner_eq_re_trace]
  simp only [portReadout, jointReadout, HermitianMat.mat_smul]
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fintype.sum_prod_type,
    Fin.sum_univ_two, coherentControl_matrix]
  rcases o with ⟨i,j⟩
  fin_cases i <;> fin_cases j <;>
    norm_num [jointReadout, rankOne, analysisVector, controlAmplitude,
      Matrix.vecMulVec, Complex.real_smul, -HermitianMat.mat_apply]

/-- The specified classical flag removes exactly these joint coherences. -/
theorem classical_joint_probability (o : Fin 2 × Fin 2) :
    (jointReadout.measure classicalControl o : ℝ) = 1/4 := by
  change ⟪jointReadout.mats o, classicalControl.M⟫ = _
  rw [HermitianMat.inner_eq_re_trace]
  simp only [portReadout, jointReadout, HermitianMat.mat_smul]
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fintype.sum_prod_type,
    Fin.sum_univ_two, classicalControl_matrix]
  rcases o with ⟨i,j⟩
  fin_cases i <;> fin_cases j <;>
    norm_num [jointReadout, rankOne, analysisVector, controlAmplitude,
      Matrix.vecMulVec, Complex.real_smul, -HermitianMat.mat_apply]

/-- Both distributions are populated: no outcome was postselected or discarded. -/
theorem populated_joint_control (o : Fin 2 × Fin 2) :
    0 < (jointReadout.measure coherentControl o : ℝ) ∧
    0 < (jointReadout.measure classicalControl o : ℝ) := by
  rw [coherent_joint_probability, classical_joint_probability]
  split_ifs <;> norm_num

/-- A concrete accessible joint measurement separates the two specified states. -/
theorem joint_states_distinct : coherentControl ≠ classicalControl := by
  intro h
  have hp := coherent_joint_probability (0,0)
  rw [h, classical_joint_probability] at hp
  norm_num at hp

/-- Equal path and record marginals do not determine a joint state. -/
theorem same_marginals_distinct_joint :
    coherentControl.traceRight = classicalControl.traceRight ∧
    coherentControl.traceLeft = classicalControl.traceLeft ∧
    coherentControl ≠ classicalControl :=
  ⟨control_path_marginals, control_record_marginals, joint_states_distinct⟩

/-- The agreement extends to every finite POVM on the path subsystem. -/
theorem control_all_path_readouts {X : Type*} [Fintype X] (M : POVM X (Fin 2)) :
    M.measure coherentControl.traceRight = M.measure classicalControl.traceRight := by
  rw [control_path_marginals]

/-- The recombiner port probability imbalance (`16/25 - 9/25 = 7/25`) on the reduced path state
matches the derived fringe contrast of the partial-coherence phase channel. -/
theorem ab_port_imbalance_contrast_matches_derived :
    (portReadout.measure coherentControl.traceRight 0 : ℝ) -
      (portReadout.measure coherentControl.traceRight 1 : ℝ) =
      contrast (recordA partialLaw) (recordB partialLaw) ∧
    contrast (recordA partialLaw) (recordB partialLaw) = 7 / 25 := by
  refine ⟨?_, partial_contrast⟩
  rw [control_port_probability 0, control_port_probability 1, partial_contrast]
  norm_num

/-- Joint path-record readout on correlated outcomes exceeds the classical flagged baseline
by `49/100 - 1/4 = 6/25`, even though reduced path readouts are identical. -/
theorem ab_joint_correlation_excess_matches_derived :
    (jointReadout.measure coherentControl (0, 0) : ℝ) -
      (jointReadout.measure classicalControl (0, 0) : ℝ) = 6 / 25 ∧
    portReadout.measure coherentControl.traceRight =
      portReadout.measure classicalControl.traceRight := by
  refine ⟨?_, control_all_path_readouts portReadout⟩
  rw [coherent_joint_probability (0, 0), classical_joint_probability (0, 0)]
  norm_num

/-- Both recombiner output port probabilities on the reduced path state match the
Stinespring dilation record-amplitude Born probabilities at phases `0` and `π` (`16/25`
and `9/25`), and sum to `aharonov_bohm_phase_ratio.value = 1`. -/
theorem ab_chan_w6_both_ports_dilation_agreement_matches_derived :
    (portReadout.measure coherentControl.traceRight 0 : ℝ) =
      born (recordA partialLaw) (recordB partialLaw) 0 0 ∧
    (portReadout.measure coherentControl.traceRight 1 : ℝ) =
      born (recordA partialLaw) (recordB partialLaw) Real.pi 0 ∧
    (portReadout.measure classicalControl.traceRight 0 : ℝ) +
      (portReadout.measure classicalControl.traceRight 1 : ℝ) =
        (aharonov_bohm_phase_ratio.value : ℝ) ∧
    (portReadout.measure coherentControl.traceRight 0 : ℝ) = 16 / 25 ∧
    (portReadout.measure coherentControl.traceRight 1 : ℝ) = 9 / 25 := by
  refine ⟨port_amplitude_agreement, ?_, ?_, control_port_probability 0,
    control_port_probability 1⟩
  · rw [control_port_probability 1, partial_fringe Real.pi 0]
    norm_num [Real.cos_pi]
  · rw [← control_all_path_readouts portReadout,
      control_port_probability 0, control_port_probability 1,
      aharonov_bohm_phase_ratio_value]
    norm_num

/-- Full four-outcome joint parity contrast (correlated minus anticorrelated outcomes)
equals `24/25` for the coherent record channel and `0` for the classical flagged channel,
despite identical path and record marginals. -/
theorem ab_chan_w6_joint_parity_contrast_matches_derived :
    ((jointReadout.measure coherentControl (0, 0) : ℝ) +
      (jointReadout.measure coherentControl (1, 1) : ℝ)) -
    ((jointReadout.measure coherentControl (0, 1) : ℝ) +
      (jointReadout.measure coherentControl (1, 0) : ℝ)) = 24 / 25 ∧
    ((jointReadout.measure classicalControl (0, 0) : ℝ) +
      (jointReadout.measure classicalControl (1, 1) : ℝ)) -
    ((jointReadout.measure classicalControl (0, 1) : ℝ) +
      (jointReadout.measure classicalControl (1, 0) : ℝ)) = 0 ∧
    coherentControl.traceRight = classicalControl.traceRight ∧
    coherentControl.traceLeft = classicalControl.traceLeft := by
  refine ⟨?_, ?_, control_path_marginals, control_record_marginals⟩
  · rw [coherent_joint_probability (0, 0), coherent_joint_probability (1, 1),
      coherent_joint_probability (0, 1), coherent_joint_probability (1, 0)]
    norm_num
  · rw [classical_joint_probability (0, 0), classical_joint_probability (1, 1),
      classical_joint_probability (0, 1), classical_joint_probability (1, 0)]
    norm_num

/-- Derived reduced-path off-diagonal coherence (`2 * ρ₀₁ = coherence partialLaw = 7/25`),
unit trace (`aharonov_bohm_phase_ratio.value = 1`), complementary-phase fringe conservation,
and quadrature midpoint probability `1/2`. -/
theorem ab_chan_w3_reduced_path_coherence_and_fringe_complement_matches_derived
    (α β : ℝ) :
    2 * coherentControl.traceRight.M.mat 0 1 = coherence partialLaw ∧
    coherentControl.traceRight.M.mat 0 0 + coherentControl.traceRight.M.mat 1 1 =
      ((aharonov_bohm_phase_ratio.value : ℝ) : ℂ) ∧
    born (recordA partialLaw) (recordB partialLaw) α β +
      born (recordA partialLaw) (recordB partialLaw) (α + Real.pi) β =
        (aharonov_bohm_phase_ratio.value : ℝ) ∧
    born (recordA partialLaw) (recordB partialLaw) (Real.pi / 2) 0 = 1 / 2 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [control_path_matrix 0 1, partialLaw_coherence]
    norm_num
  · rw [control_path_matrix 0 0, control_path_matrix 1 1, aharonov_bohm_phase_ratio_value]
    norm_num
  · rw [partial_fringe α β, partial_fringe (α + Real.pi) β,
      show β - (α + Real.pi) = (β - α) - Real.pi by ring, Real.cos_sub_pi,
      aharonov_bohm_phase_ratio_value]
    ring
  · rw [partial_fringe (Real.pi / 2) 0]
    simp [Real.cos_neg, Real.cos_pi_div_two]

/-- Derived joint readout correlated-to-anticorrelated odds ratio (`49` for the coherent
record channel vs `aharonov_bohm_phase_ratio.value = 1` for the classical flagged channel),
anticorrelated suppression `6/25`, and record-basis off-diagonal matrix coherence (`6/25`
vs `0`). -/
theorem ab_chan_w3_joint_odds_ratio_and_offdiagonal_erasure_matches_derived :
    (jointReadout.measure coherentControl (0, 0) : ℝ) /
      (jointReadout.measure coherentControl (0, 1) : ℝ) = 49 ∧
    (jointReadout.measure classicalControl (0, 0) : ℝ) /
      (jointReadout.measure classicalControl (0, 1) : ℝ) =
        (aharonov_bohm_phase_ratio.value : ℝ) ∧
    (jointReadout.measure classicalControl (0, 1) : ℝ) -
      (jointReadout.measure coherentControl (0, 1) : ℝ) = 6 / 25 ∧
    coherentControl.M.mat (0, 0) (0, 1) = 6 / 25 ∧
    classicalControl.M.mat (0, 0) (0, 1) = 0 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [coherent_joint_probability (0, 0), coherent_joint_probability (0, 1)]
    norm_num
  · rw [classical_joint_probability (0, 0), classical_joint_probability (0, 1),
      aharonov_bohm_phase_ratio_value]
    norm_num
  · rw [classical_joint_probability (0, 1), coherent_joint_probability (0, 1)]
    norm_num
  · rw [coherentControl_matrix (0, 0) (0, 1)]
    norm_num [controlAmplitude]
  · rw [classicalControl_matrix (0, 0) (0, 1)]
    norm_num

/-- Derived reduced record density matrix entries (`16/25` and `9/25` on the diagonal with
vanishing off-diagonal `0`, summing to `aharonov_bohm_phase_ratio.value = 1`) and recombiner
port collision probability `(16/25)^2 + (9/25)^2 = 337/625`, alongside `AharonovBohmTest`
consistency. -/
theorem ab_chan_s992_record_marginal_diagonal_and_purity_matches_derived :
    coherentControl.traceLeft.M.mat 0 0 = 16 / 25 ∧
    coherentControl.traceLeft.M.mat 1 1 = 9 / 25 ∧
    coherentControl.traceLeft.M.mat 0 1 = 0 ∧
    coherentControl.traceLeft.M.mat 0 0 + coherentControl.traceLeft.M.mat 1 1 =
      ((aharonov_bohm_phase_ratio.value : ℝ) : ℂ) ∧
    (portReadout.measure coherentControl.traceRight 0 : ℝ) ^ 2 +
      (portReadout.measure coherentControl.traceRight 1 : ℝ) ^ 2 = 337 / 625 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have h00 : coherentControl.traceLeft.M.mat 0 0 = 16 / 25 := by
    change coherentControl.M.mat.traceLeft 0 0 = 16 / 25
    simp only [Matrix.traceLeft, Matrix.of_apply, Fin.sum_univ_two, coherentControl_matrix]
    norm_num [controlAmplitude]
  have h11 : coherentControl.traceLeft.M.mat 1 1 = 9 / 25 := by
    change coherentControl.M.mat.traceLeft 1 1 = 9 / 25
    simp only [Matrix.traceLeft, Matrix.of_apply, Fin.sum_univ_two, coherentControl_matrix]
    norm_num [controlAmplitude]
  have h01 : coherentControl.traceLeft.M.mat 0 1 = 0 := by
    change coherentControl.M.mat.traceLeft 0 1 = 0
    simp only [Matrix.traceLeft, Matrix.of_apply, Fin.sum_univ_two, coherentControl_matrix]
    norm_num [controlAmplitude]
  refine ⟨h00, h11, h01, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [h00, h11, aharonov_bohm_phase_ratio_value]
    norm_num
  · rw [control_port_probability 0, control_port_probability 1]
    norm_num

/-- Derived partial-coherence fringe envelope (`9/25 ≤ born (recordA partialLaw) (recordB partialLaw) α β ≤ 16/25`
for all phases `α, β`), exact Michelson visibility ratio
`(I_max - I_min) / (I_max + I_min) = 7/25 = contrast`, and interval membership of
`aharonov_bohm_phase_ratio.value`. -/
theorem ab_chan_s992_phase_channel_extrema_and_visibility_ratio_matches_derived :
    (∀ α β : ℝ,
      9 / 25 ≤ born (recordA partialLaw) (recordB partialLaw) α β ∧
      born (recordA partialLaw) (recordB partialLaw) α β ≤ 16 / 25) ∧
    (born (recordA partialLaw) (recordB partialLaw) 0 0 -
      born (recordA partialLaw) (recordB partialLaw) Real.pi 0) /
    (born (recordA partialLaw) (recordB partialLaw) 0 0 +
      born (recordA partialLaw) (recordB partialLaw) Real.pi 0) =
      contrast (recordA partialLaw) (recordB partialLaw) ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  refine ⟨?_, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  · intro α β
    rw [partial_fringe α β]
    have hcos_lo := Real.neg_one_le_cos (β - α)
    have hcos_hi := Real.cos_le_one (β - α)
    exact ⟨by linarith, by linarith⟩
  · rw [ ← port_amplitude_agreement,
         ← ab_chan_w6_both_ports_dilation_agreement_matches_derived.2.1,
         control_port_probability 0, control_port_probability 1, partial_contrast]
    norm_num

/-- Derived dephasing-law weight bias (`partialLaw.weight 0 - partialLaw.weight 1 = 16/25 - 9/25 = 7/25 = contrast`),
weight normalization (`16/25 + 9/25 = aharonov_bohm_phase_ratio.value = 1`), reduced path-state
Frobenius purity `Tr(ρ_path²) = (1/2)² + 2(7/50)² + (1/2)² = 337/625 = (1 + contrast²)/2`,
and `TestablePrediction.isConsistent` witness. -/
theorem ab_chan_s996_weight_bias_contrast_and_reduced_path_purity_matches_derived :
    partialLaw.weight 0 - partialLaw.weight 1 =
      contrast (recordA partialLaw) (recordB partialLaw) ∧
    partialLaw.weight 0 + partialLaw.weight 1 =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    coherentControl.traceRight.M.mat 0 0 ^ 2 +
      2 * (coherentControl.traceRight.M.mat 0 1 * coherentControl.traceRight.M.mat 1 0) +
      coherentControl.traceRight.M.mat 1 1 ^ 2 = (337 / 625 : ℂ) ∧
    (1 + contrast (recordA partialLaw) (recordB partialLaw) ^ 2) / 2 = 337 / 625 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  refine ⟨?_, ?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [partial_contrast]
    simp [partialLaw]
    norm_num
  · rw [aharonov_bohm_phase_ratio_value]
    simp [partialLaw]
    norm_num
  · rw [control_path_matrix 0 0, control_path_matrix 0 1,
        control_path_matrix 1 0, control_path_matrix 1 1]
    norm_num
  · rw [partial_contrast]
    norm_num

/-- Derived four-outcome joint readout collision purity (`∑ p_ij² = 1201/2500` for `coherentControl`
versus `1/4` for `classicalControl`), exact excess `1201/2500 - 1/4 = 144/625 = (12/25)²`,
and interval membership of `aharonov_bohm_phase_ratio.value`. -/
theorem ab_chan_s996_joint_collision_purity_and_excess_square_matches_derived :
    (jointReadout.measure coherentControl (0, 0) : ℝ) ^ 2 +
      (jointReadout.measure coherentControl (0, 1) : ℝ) ^ 2 +
      (jointReadout.measure coherentControl (1, 0) : ℝ) ^ 2 +
      (jointReadout.measure coherentControl (1, 1) : ℝ) ^ 2 = 1201 / 2500 ∧
    (jointReadout.measure classicalControl (0, 0) : ℝ) ^ 2 +
      (jointReadout.measure classicalControl (0, 1) : ℝ) ^ 2 +
      (jointReadout.measure classicalControl (1, 0) : ℝ) ^ 2 +
      (jointReadout.measure classicalControl (1, 1) : ℝ) ^ 2 = 1 / 4 ∧
    ((jointReadout.measure coherentControl (0, 0) : ℝ) ^ 2 +
      (jointReadout.measure coherentControl (0, 1) : ℝ) ^ 2 +
      (jointReadout.measure coherentControl (1, 0) : ℝ) ^ 2 +
      (jointReadout.measure coherentControl (1, 1) : ℝ) ^ 2) -
    ((jointReadout.measure classicalControl (0, 0) : ℝ) ^ 2 +
      (jointReadout.measure classicalControl (0, 1) : ℝ) ^ 2 +
      (jointReadout.measure classicalControl (1, 0) : ℝ) ^ 2 +
      (jointReadout.measure classicalControl (1, 1) : ℝ) ^ 2) = (12 / 25 : ℝ) ^ 2 ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  have hcoh :
      (jointReadout.measure coherentControl (0, 0) : ℝ) ^ 2 +
        (jointReadout.measure coherentControl (0, 1) : ℝ) ^ 2 +
        (jointReadout.measure coherentControl (1, 0) : ℝ) ^ 2 +
        (jointReadout.measure coherentControl (1, 1) : ℝ) ^ 2 = 1201 / 2500 := by
    rw [coherent_joint_probability (0, 0), coherent_joint_probability (0, 1),
        coherent_joint_probability (1, 0), coherent_joint_probability (1, 1)]
    norm_num
  have hclass :
      (jointReadout.measure classicalControl (0, 0) : ℝ) ^ 2 +
        (jointReadout.measure classicalControl (0, 1) : ℝ) ^ 2 +
        (jointReadout.measure classicalControl (1, 0) : ℝ) ^ 2 +
        (jointReadout.measure classicalControl (1, 1) : ℝ) ^ 2 = 1 / 4 := by
    rw [classical_joint_probability (0, 0), classical_joint_probability (0, 1),
        classical_joint_probability (1, 0), classical_joint_probability (1, 1)]
    norm_num
  refine ⟨hcoh, hclass, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  rw [hcoh, hclass]
  norm_num

/-- Derived two-port Born collision purity (`(16/25)² + (9/25)² = 337/625`), linear entropy
deficit (`1 - 337/625 = 288/625 = 2 (12/25)²`), port odds ratio (`16/9`), and
`TestablePrediction.isConsistent` witness. -/
theorem ab_chan_s1000_port_collision_purity_and_linear_entropy_deficit_matches_derived :
    (portReadout.measure coherentControl.traceRight 0 : ℝ) ^ 2 +
      (portReadout.measure coherentControl.traceRight 1 : ℝ) ^ 2 = 337 / 625 ∧
    (aharonov_bohm_phase_ratio.value : ℝ) -
      ((portReadout.measure coherentControl.traceRight 0 : ℝ) ^ 2 +
        (portReadout.measure coherentControl.traceRight 1 : ℝ) ^ 2) =
      2 * (12 / 25 : ℝ) ^ 2 ∧
    (portReadout.measure coherentControl.traceRight 0 : ℝ) /
      (portReadout.measure coherentControl.traceRight 1 : ℝ) = 16 / 9 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  refine ⟨?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [control_port_probability 0, control_port_probability 1]
    norm_num
  · rw [control_port_probability 0, control_port_probability 1, aharonov_bohm_phase_ratio_value]
    norm_num
  · rw [control_port_probability 0, control_port_probability 1]
    norm_num

/-- Derived four-outcome joint readout total variation distance (`12/25`) between
`coherentControl` and `classicalControl`, Pythagorean identity `(7/25)² + (24/25)² = 1`
linking `contrast` (`7/25`) to twice the total variation distance (`24/25`), and interval
membership of `aharonov_bohm_phase_ratio.value`. -/
theorem ab_chan_s1000_joint_total_variation_and_marginal_invariance_matches_derived :
    (1 / 2 : ℝ) *
      (|(jointReadout.measure coherentControl (0, 0) : ℝ) -
          (jointReadout.measure classicalControl (0, 0) : ℝ)| +
        |(jointReadout.measure coherentControl (0, 1) : ℝ) -
          (jointReadout.measure classicalControl (0, 1) : ℝ)| +
        |(jointReadout.measure coherentControl (1, 0) : ℝ) -
          (jointReadout.measure classicalControl (1, 0) : ℝ)| +
        |(jointReadout.measure coherentControl (1, 1) : ℝ) -
          (jointReadout.measure classicalControl (1, 1) : ℝ)|) = 12 / 25 ∧
    contrast (recordA partialLaw) (recordB partialLaw) ^ 2 +
      (2 * (12 / 25 : ℝ)) ^ 2 = (aharonov_bohm_phase_ratio.value : ℝ) ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  refine ⟨?_, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  · rw [coherent_joint_probability (0, 0), coherent_joint_probability (0, 1),
        coherent_joint_probability (1, 0), coherent_joint_probability (1, 1),
        classical_joint_probability (0, 0), classical_joint_probability (0, 1),
        classical_joint_probability (1, 0), classical_joint_probability (1, 1)]
    norm_num
  · rw [partial_contrast, aharonov_bohm_phase_ratio_value]
    norm_num

/-- Derived squared Euclidean (`ℓ₂²`) distance (`(12/25)² = 144/625`) between the four-outcome
joint readout distributions of `coherentControl` and `classicalControl`, exact ratio `625/433` of
classical to coherent joint linear entropy, and `TestablePrediction.isConsistent` witness. -/
theorem ab_chan_s1004_joint_euclidean_distance_and_linear_entropy_ratio_matches_derived :
    ((jointReadout.measure coherentControl (0, 0) : ℝ) -
        (jointReadout.measure classicalControl (0, 0) : ℝ)) ^ 2 +
      ((jointReadout.measure coherentControl (0, 1) : ℝ) -
        (jointReadout.measure classicalControl (0, 1) : ℝ)) ^ 2 +
      ((jointReadout.measure coherentControl (1, 0) : ℝ) -
        (jointReadout.measure classicalControl (1, 0) : ℝ)) ^ 2 +
      ((jointReadout.measure coherentControl (1, 1) : ℝ) -
        (jointReadout.measure classicalControl (1, 1) : ℝ)) ^ 2 = (12 / 25 : ℝ) ^ 2 ∧
    ((aharonov_bohm_phase_ratio.value : ℝ) -
      ((jointReadout.measure classicalControl (0, 0) : ℝ) ^ 2 +
        (jointReadout.measure classicalControl (0, 1) : ℝ) ^ 2 +
        (jointReadout.measure classicalControl (1, 0) : ℝ) ^ 2 +
        (jointReadout.measure classicalControl (1, 1) : ℝ) ^ 2)) /
    ((aharonov_bohm_phase_ratio.value : ℝ) -
      ((jointReadout.measure coherentControl (0, 0) : ℝ) ^ 2 +
        (jointReadout.measure coherentControl (0, 1) : ℝ) ^ 2 +
        (jointReadout.measure coherentControl (1, 0) : ℝ) ^ 2 +
        (jointReadout.measure coherentControl (1, 1) : ℝ) ^ 2)) = 625 / 433 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  refine ⟨?_, ?_, aharonovBohmTest_consistent⟩
  · rw [coherent_joint_probability (0, 0), coherent_joint_probability (0, 1),
        coherent_joint_probability (1, 0), coherent_joint_probability (1, 1),
        classical_joint_probability (0, 0), classical_joint_probability (0, 1),
        classical_joint_probability (1, 0), classical_joint_probability (1, 1)]
    norm_num
  · rw [coherent_joint_probability (0, 0), coherent_joint_probability (0, 1),
        coherent_joint_probability (1, 0), coherent_joint_probability (1, 1),
        classical_joint_probability (0, 0), classical_joint_probability (0, 1),
        classical_joint_probability (1, 0), classical_joint_probability (1, 1),
        aharonov_bohm_phase_ratio_value]
    norm_num

/-- Derived two-port Bernoulli variance (`P(0) P(1) = (16/25)(9/25) = (12/25)²`), exact
variance-contrast decomposition `4 P(0) P(1) + contrast² = aharonov_bohm_phase_ratio.value`,
and interval membership of `aharonov_bohm_phase_ratio.value`. -/
theorem ab_chan_s1004_port_variance_and_contrast_pythagorean_complement_matches_derived :
    (portReadout.measure coherentControl.traceRight 0 : ℝ) *
      (portReadout.measure coherentControl.traceRight 1 : ℝ) = (12 / 25 : ℝ) ^ 2 ∧
    4 * ((portReadout.measure coherentControl.traceRight 0 : ℝ) *
      (portReadout.measure coherentControl.traceRight 1 : ℝ)) +
      contrast (recordA partialLaw) (recordB partialLaw) ^ 2 =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  refine ⟨?_, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  · rw [control_port_probability 0, control_port_probability 1]
    norm_num
  · rw [control_port_probability 0, control_port_probability 1,
        partial_contrast, aharonov_bohm_phase_ratio_value]
    norm_num

/-- Derived four-outcome joint cross-collision inner product (`1/4`) between `coherentControl`
and `classicalControl`, correlation determinant `P(0,0) P(1,1) - P(0,1) P(1,0) = 6/25` for
`coherentControl` versus `0` for `classicalControl`, and `TestablePrediction.isConsistent`
witness. -/
theorem ab_chan_s1008_joint_cross_collision_and_correlation_determinant_matches_derived :
    (jointReadout.measure coherentControl (0, 0) : ℝ) *
        (jointReadout.measure classicalControl (0, 0) : ℝ) +
      (jointReadout.measure coherentControl (0, 1) : ℝ) *
        (jointReadout.measure classicalControl (0, 1) : ℝ) +
      (jointReadout.measure coherentControl (1, 0) : ℝ) *
        (jointReadout.measure classicalControl (1, 0) : ℝ) +
      (jointReadout.measure coherentControl (1, 1) : ℝ) *
        (jointReadout.measure classicalControl (1, 1) : ℝ) = 1 / 4 ∧
    (jointReadout.measure coherentControl (0, 0) : ℝ) *
        (jointReadout.measure coherentControl (1, 1) : ℝ) -
      (jointReadout.measure coherentControl (0, 1) : ℝ) *
        (jointReadout.measure coherentControl (1, 0) : ℝ) = 6 / 25 ∧
    (jointReadout.measure classicalControl (0, 0) : ℝ) *
        (jointReadout.measure classicalControl (1, 1) : ℝ) -
      (jointReadout.measure classicalControl (0, 1) : ℝ) *
        (jointReadout.measure classicalControl (1, 0) : ℝ) = 0 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  refine ⟨?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [coherent_joint_probability (0, 0), coherent_joint_probability (0, 1),
        coherent_joint_probability (1, 0), coherent_joint_probability (1, 1),
        classical_joint_probability (0, 0), classical_joint_probability (0, 1),
        classical_joint_probability (1, 0), classical_joint_probability (1, 1)]
    norm_num
  · rw [coherent_joint_probability (0, 0), coherent_joint_probability (0, 1),
        coherent_joint_probability (1, 0), coherent_joint_probability (1, 1)]
    norm_num
  · rw [classical_joint_probability (0, 0), classical_joint_probability (0, 1),
        classical_joint_probability (1, 0), classical_joint_probability (1, 1)]
    norm_num

/-- Derived two-port harmonic mean (`288/625`), symmetrized odds difference
(`P(0)/P(1) - P(1)/P(0) = 175/144`), symmetrized odds sum (`337/144 * aharonov_bohm_phase_ratio.value`),
and interval membership of `aharonov_bohm_phase_ratio.value`. -/
theorem ab_chan_s1008_port_harmonic_mean_and_symmetrized_odds_matches_derived :
    2 / (1 / (portReadout.measure coherentControl.traceRight 0 : ℝ) +
      1 / (portReadout.measure coherentControl.traceRight 1 : ℝ)) = 288 / 625 ∧
    (portReadout.measure coherentControl.traceRight 0 : ℝ) /
        (portReadout.measure coherentControl.traceRight 1 : ℝ) -
      (portReadout.measure coherentControl.traceRight 1 : ℝ) /
        (portReadout.measure coherentControl.traceRight 0 : ℝ) = 175 / 144 ∧
    (portReadout.measure coherentControl.traceRight 0 : ℝ) /
        (portReadout.measure coherentControl.traceRight 1 : ℝ) +
      (portReadout.measure coherentControl.traceRight 1 : ℝ) /
        (portReadout.measure coherentControl.traceRight 0 : ℝ) =
      (337 / 144) * (aharonov_bohm_phase_ratio.value : ℝ) ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  refine ⟨?_, ?_, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  · rw [control_port_probability 0, control_port_probability 1]
    norm_num
  · rw [control_port_probability 0, control_port_probability 1]
    norm_num
  · rw [control_port_probability 0, control_port_probability 1,
        aharonov_bohm_phase_ratio_value]
    norm_num

/-- Derived four-outcome joint cubic collision moment (`∑ P_coh(i,j)³ = 2353/10000`), classical
baseline (`∑ P_cl(i,j)³ = 1/16`), their difference (`108/625 * aharonov_bohm_phase_ratio.value`),
and `TestablePrediction.isConsistent` witness. -/
theorem ab_chan_s1012_joint_matches_derived :
    (jointReadout.measure coherentControl (0, 0) : ℝ) ^ 3 +
      (jointReadout.measure coherentControl (0, 1) : ℝ) ^ 3 +
      (jointReadout.measure coherentControl (1, 0) : ℝ) ^ 3 +
      (jointReadout.measure coherentControl (1, 1) : ℝ) ^ 3 = 2353 / 10000 ∧
    (jointReadout.measure classicalControl (0, 0) : ℝ) ^ 3 +
      (jointReadout.measure classicalControl (0, 1) : ℝ) ^ 3 +
      (jointReadout.measure classicalControl (1, 0) : ℝ) ^ 3 +
      (jointReadout.measure classicalControl (1, 1) : ℝ) ^ 3 = 1 / 16 ∧
    ((jointReadout.measure coherentControl (0, 0) : ℝ) ^ 3 +
      (jointReadout.measure coherentControl (0, 1) : ℝ) ^ 3 +
      (jointReadout.measure coherentControl (1, 0) : ℝ) ^ 3 +
      (jointReadout.measure coherentControl (1, 1) : ℝ) ^ 3) -
    ((jointReadout.measure classicalControl (0, 0) : ℝ) ^ 3 +
      (jointReadout.measure classicalControl (0, 1) : ℝ) ^ 3 +
      (jointReadout.measure classicalControl (1, 0) : ℝ) ^ 3 +
      (jointReadout.measure classicalControl (1, 1) : ℝ) ^ 3) =
      (108 / 625) * (aharonov_bohm_phase_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  refine ⟨?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [coherent_joint_probability (0, 0), coherent_joint_probability (0, 1),
        coherent_joint_probability (1, 0), coherent_joint_probability (1, 1)]
    norm_num
  · rw [classical_joint_probability (0, 0), classical_joint_probability (0, 1),
        classical_joint_probability (1, 0), classical_joint_probability (1, 1)]
    norm_num
  · rw [coherent_joint_probability (0, 0), coherent_joint_probability (0, 1),
        coherent_joint_probability (1, 0), coherent_joint_probability (1, 1),
        classical_joint_probability (0, 0), classical_joint_probability (0, 1),
        classical_joint_probability (1, 0), classical_joint_probability (1, 1),
        aharonov_bohm_phase_ratio_value]
    norm_num

/-- Derived two-port cubic probability sum (`P(0)³ + P(1)³ = 193/625`), cubic difference
(`P(0)³ - P(1)³ = 3367/15625 * aharonov_bohm_phase_ratio.value`), port product (`144/625`),
and interval membership of `aharonov_bohm_phase_ratio.value`. -/
theorem ab_chan_s1012_port_matches_derived :
    (portReadout.measure coherentControl.traceRight 0 : ℝ) ^ 3 +
      (portReadout.measure coherentControl.traceRight 1 : ℝ) ^ 3 = 193 / 625 ∧
    (portReadout.measure coherentControl.traceRight 0 : ℝ) ^ 3 -
      (portReadout.measure coherentControl.traceRight 1 : ℝ) ^ 3 =
      (3367 / 15625) * (aharonov_bohm_phase_ratio.value : ℝ) ∧
    (portReadout.measure coherentControl.traceRight 0 : ℝ) *
      (portReadout.measure coherentControl.traceRight 1 : ℝ) = 144 / 625 ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  refine ⟨?_, ?_, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  · rw [control_port_probability 0, control_port_probability 1]
    norm_num
  · rw [control_port_probability 0, control_port_probability 1,
        aharonov_bohm_phase_ratio_value]
    norm_num
  · rw [control_port_probability 0, control_port_probability 1]
    norm_num

#check ab_port_imbalance_contrast_matches_derived
#check ab_joint_correlation_excess_matches_derived
#check ab_chan_w6_both_ports_dilation_agreement_matches_derived
#check ab_chan_w6_joint_parity_contrast_matches_derived
#check ab_chan_w3_reduced_path_coherence_and_fringe_complement_matches_derived
#check ab_chan_w3_joint_odds_ratio_and_offdiagonal_erasure_matches_derived
#check ab_chan_s992_record_marginal_diagonal_and_purity_matches_derived
#check ab_chan_s992_phase_channel_extrema_and_visibility_ratio_matches_derived
#check ab_chan_s996_weight_bias_contrast_and_reduced_path_purity_matches_derived
#check ab_chan_s996_joint_collision_purity_and_excess_square_matches_derived
#check ab_chan_s1000_port_collision_purity_and_linear_entropy_deficit_matches_derived
#check ab_chan_s1000_joint_total_variation_and_marginal_invariance_matches_derived
#check ab_chan_s1004_joint_euclidean_distance_and_linear_entropy_ratio_matches_derived
#check ab_chan_s1004_port_variance_and_contrast_pythagorean_complement_matches_derived
#check ab_chan_s1008_joint_cross_collision_and_correlation_determinant_matches_derived
#check ab_chan_s1008_port_harmonic_mean_and_symmetrized_odds_matches_derived
#check ab_chan_s1012_joint_matches_derived
#check ab_chan_s1012_port_matches_derived

assert_pure_kernel portReadout
assert_pure_kernel control_path_matrix
assert_pure_kernel control_port_probability
assert_pure_kernel partial_fringe
assert_pure_kernel port_amplitude_agreement
assert_pure_kernel partial_contrast
assert_pure_kernel coherentControl_matrix
assert_pure_kernel classicalControl_matrix
assert_pure_kernel control_record_marginals
assert_pure_kernel coherent_joint_probability
assert_pure_kernel classical_joint_probability
assert_pure_kernel populated_joint_control
assert_pure_kernel joint_states_distinct
assert_pure_kernel same_marginals_distinct_joint
assert_pure_kernel control_all_path_readouts
assert_pure_kernel ab_port_imbalance_contrast_matches_derived
assert_pure_kernel ab_joint_correlation_excess_matches_derived
assert_pure_kernel ab_chan_w6_both_ports_dilation_agreement_matches_derived
assert_pure_kernel ab_chan_w6_joint_parity_contrast_matches_derived
assert_pure_kernel ab_chan_w3_reduced_path_coherence_and_fringe_complement_matches_derived
assert_pure_kernel ab_chan_w3_joint_odds_ratio_and_offdiagonal_erasure_matches_derived
assert_pure_kernel ab_chan_s992_record_marginal_diagonal_and_purity_matches_derived
assert_pure_kernel ab_chan_s992_phase_channel_extrema_and_visibility_ratio_matches_derived
assert_pure_kernel ab_chan_s996_weight_bias_contrast_and_reduced_path_purity_matches_derived
assert_pure_kernel ab_chan_s996_joint_collision_purity_and_excess_square_matches_derived
assert_pure_kernel ab_chan_s1000_port_collision_purity_and_linear_entropy_deficit_matches_derived
assert_pure_kernel ab_chan_s1000_joint_total_variation_and_marginal_invariance_matches_derived
assert_pure_kernel ab_chan_s1004_joint_euclidean_distance_and_linear_entropy_ratio_matches_derived
assert_pure_kernel ab_chan_s1004_port_variance_and_contrast_pythagorean_complement_matches_derived
assert_pure_kernel ab_chan_s1008_joint_cross_collision_and_correlation_determinant_matches_derived
assert_pure_kernel ab_chan_s1008_port_harmonic_mean_and_symmetrized_odds_matches_derived
assert_pure_kernel ab_chan_s1012_joint_matches_derived
assert_pure_kernel ab_chan_s1012_port_matches_derived

#check coherentControl
#check classicalControl
#check jointReadout

assert_pure_kernel balancedState
assert_pure_kernel balancedState_matrix
assert_pure_kernel control_path_marginals
assert_pure_kernel jointReadout

assert_pure_kernel partialLaw_coherence
end
end PhysProof.AharonovBohmPhaseChannelBridge


