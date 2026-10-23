/- @dashboard
id: qd_repeated_witness_bridge
label: Fixed finite-data target-witness certification
domain: quantum_info
phase: 3
difficulty: medium
blocks:
blockedBy: repeated_measurement_witness, qd_density_witness_bridge
desc: Derives a calibrated false-positive bound for a fixed all-success test from the actual target POVM and represented-mixture ceiling.
relevance: Separates a hypothetical repeated binary test from reconstructed tomography fidelity and its reported uncertainty.
ref: Chen et al. (2019), branching state B and tomography; repeated-test extension derived here
url: https://arxiv.org/html/1808.07388v2
-/
/- PLAIN
Fix the target and the number of independent copies before observing outcomes.
Requiring forty yes outcomes has a false-positive bound below five percent in
the stated calibration model. Passing is possible even for a separable control;
the result is a testing guarantee, not a certain conclusion about one sample.
confidence: 100
breaks: The actual experiment uses tomography; this hypothetical binary procedure does not certify its existing data.
-/
import PhysProof.Physics.Quantum.RepeatedMeasurementWitness
import PhysProof.Validation.QuantumInfo.QDDensityWitnessBridge

/-!
The original target, values, uncertainties and finite-mixture notion are unchanged.
The 40-copy rule and 0.01 absolute probability tolerance below are synthetic
protocol parameters, not the paper's trial count or reported error bar.
The target projector may be a global measurement: local implementation is not
proved. The null is finite represented mixtures across physical bipartitions.
The sampling law requires independently and identically prepared copies.
-/
set_option linter.style.longLine false
set_option autoImplicit false
set_option relaxedAutoImplicit false
open scoped BigOperators RealInnerProductSpace
noncomputable section
namespace PhysProof.Validation.QDRepeatedWitnessBridge
open FiniteEnsembleWitness RepeatedMeasurementWitness GHZBipartitionMap
open QDBranchingBBridge QDBiseparableBridge QDDensityWitnessBridge

/-- A calibrated actual binary POVM, with a mathematically derived null bound. -/
theorem represented_false_positive (ρ : MState (Fin 6 → Bool))
    (hρ : RepresentedBiseparable ρ) (Λ : POVM Bool (Fin 6 → Bool))
    (delta : ℝ) (hcal : |(Λ.measure ρ true : ℝ) - acceptance targetB targetB_norm ρ| ≤ delta)
    (n : ℕ) : allSuccess (Λ.measure ρ) n ≤ (cutCeiling+delta)^n :=
  calibrated_bound _ n _ cutCeiling delta (represented_acceptance_bound ρ hρ) hcal

theorem ceiling_lt_91 : cutCeiling < (91/100 : ℝ) := by
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  have hn := Real.sqrt_nonneg (5 : ℝ)
  unfold cutCeiling
  nlinarith

/-- Positive trial count and a useful radius are explicit in this populated protocol. -/
theorem forty_trial_false_positive (ρ : MState (Fin 6 → Bool))
    (hρ : RepresentedBiseparable ρ) (Λ : POVM Bool (Fin 6 → Bool))
    (hcal : |(Λ.measure ρ true : ℝ) - acceptance targetB targetB_norm ρ| ≤ 1 / 100) :
    allSuccess (Λ.measure ρ) 40 < (1/20 : ℝ) := by
  have hb := represented_false_positive ρ hρ Λ (1/100) hcal 40
  have hc : cutCeiling + (1/100 : ℝ) ≤ 23/25 := by linarith [ceiling_lt_91]
  have hp := pow_le_pow_left₀ (show 0 ≤ cutCeiling+(1/100 : ℝ) by
    linarith [cutCeiling_pos]) hc 40
  have hr : (23/25 : ℝ)^40 < 1/20 := by norm_num
  linarith

/-- The actual normalized target density has detection probability one. -/
theorem ideal_allSuccess (n : ℕ) :
    allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) n = 1 := by
  rw [allSuccess_eq]
  change (acceptance targetB targetB_norm (density targetB targetB_norm))^n = 1
  rw [acceptance_pure, ideal_target_above_cut_ceiling.1, one_pow]

def boundaryEnsemble : CutEnsemble 6 1 where
  cut _ := ⟨photon5Cut, photon5Cut_nontrivial⟩
  weight _ := 1
  left _ := productLeft
  right _ := productRight 0
  nonneg _ := by norm_num
  normalized := by simp
  left_unit _ := productLeft_norm
  right_unit _ := productRight_norm 0

def boundaryDensity := boundaryEnsemble.toDensity

theorem boundary_represented : RepresentedBiseparable boundaryDensity :=
  ⟨1, boundaryEnsemble, rfl⟩

theorem boundary_acceptance : acceptance targetB targetB_norm boundaryDensity = cutCeiling := by
  rw [boundaryDensity, CutEnsemble.acceptance]
  simpa [GHZFidelityWitness.ensembleFidelity, boundaryEnsemble, CutEnsemble.vector,
    productState] using attaining_product_fidelity

/-- The null bound is attained with positive probability: a pass is not a logical proof. -/
theorem boundary_allSuccess (n : ℕ) :
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) n = cutCeiling^n ∧
    0 < allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) n := by
  have he : allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) n =
      cutCeiling^n := by rw [allSuccess_eq]; change (acceptance _ _ _)^n = _; rw [boundary_acceptance]
  exact ⟨he, he.symm ▸ pow_pos cutCeiling_pos n⟩

/-- An explicit nondegenerate mixed preparation; it is not identified with laboratory data. -/
def highPowerDensity : MState (Fin 6 → Bool) :=
  mixture (fun j : Fin 2 => if j=0 then 99/100 else 1/100)
    (fun j => if j=0 then density targetB targetB_norm else density flippedTarget flippedTarget_norm)
    (by intro j; dsimp; split_ifs <;> norm_num) (by norm_num [Fin.sum_univ_two])

theorem highPower_acceptance : acceptance targetB targetB_norm highPowerDensity = 99/100 := by
  rw [highPowerDensity, acceptance_mixture]
  have hi : acceptance targetB targetB_norm (density targetB targetB_norm) = 1 := by
    rw [acceptance_pure, ideal_target_above_cut_ceiling.1]
  simp [Fin.sum_univ_two, hi, flipped_target_zero_acceptance]

theorem nondegenerate_sample :
    0 < allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 40 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 40 = (99/100 : ℝ)^40 ∧
    (99/100 : ℝ)^40 < 1 := by
  have he : allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 40 =
      (99/100 : ℝ)^40 := by
    rw [allSuccess_eq]; change (acceptance _ _ _)^40 = _; rw [highPower_acceptance]
  rw [he]
  norm_num

theorem calibration_failure :
    allSuccess (alwaysYes.measure boundaryDensity) 40 = 1 ∧
    ¬ |(alwaysYes.measure boundaryDensity true : ℝ)-
      acceptance targetB targetB_norm boundaryDensity| ≤ (1/100 : ℝ) := by
  rw [allSuccess_eq, alwaysYes_probability, one_pow, boundary_acceptance]
  constructor
  · rfl
  · have h := ceiling_lt_91
    rw [abs_of_pos (by linarith : 0 < (1 : ℝ)-cutCeiling)]
    linarith

theorem boundary_correlation_control :
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 <
      eventMass (copiedLaw ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1)
        (fun s => s = constantSample 2 true) := by
  apply copied_two_exceeds_independent
  · change 0 < acceptance _ _ _; rw [boundary_acceptance]; exact cutCeiling_pos
  · change acceptance _ _ _ < 1; rw [boundary_acceptance]; exact ideal_target_above_cut_ceiling.2

/-- Repeating the testing opportunity changes the null error; the fixed plan matters. -/
theorem boundary_two_chances :
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 <
      eventMass
        ((trials ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40).prod
          (trials ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40))
        (fun s => s.1 = constantSample 40 true ∨ s.2 = constantSample 40 true) := by
  apply two_chances_increase
  · exact (boundary_allSuccess 40).2
  · rw [(boundary_allSuccess 40).1]
    exact pow_lt_one₀ cutCeiling_pos.le ideal_target_above_cut_ceiling.2 (by decide)

/-- A nonrepresented state can have zero power for this fixed target test. -/
theorem nonrepresented_zero_power (n : ℕ) :
    ¬ RepresentedBiseparable (density flippedTarget flippedTarget_norm) ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure
      (density flippedTarget flippedTarget_norm)) (n+1) = 0 := by
  refine ⟨flipped_density_not_represented, ?_⟩
  rw [allSuccess_eq]
  change (acceptance targetB targetB_norm (density flippedTarget flippedTarget_norm))^(n+1) = 0
  rw [flipped_target_zero_acceptance, zero_pow (Nat.succ_ne_zero n)]

example : allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 0 = 1 := by
  rw [allSuccess_eq, pow_zero]

/-- Every represented state realizing a fidelity `f ∈ qdPhotonicBranchingFidelityB.interval`
has 40-trial all-success probability `f^40` under the ideal target POVM and `< 1/20` under
any `1/100`-calibrated binary POVM. -/
theorem qd_forty_trial_interval_control_matches_derived (f : ℝ)
    (hf : f ∈ qdPhotonicBranchingFidelityB.interval)
    (Λ : POVM Bool (Fin 6 → Bool))
    (hcal : |(Λ.measure (intervalEnsemble f hf).toDensity true : ℝ) -
      acceptance targetB targetB_norm (intervalEnsemble f hf).toDensity| ≤ 1 / 100) :
    allSuccess ((targetPOVM targetB targetB_norm).measure (intervalEnsemble f hf).toDensity) 40 =
      f ^ 40 ∧
    allSuccess (Λ.measure (intervalEnsemble f hf).toDensity) 40 < 1 / 20 := by
  refine ⟨?_, forty_trial_false_positive _ (interval_density_control f hf).1 Λ hcal⟩
  rw [allSuccess_eq]
  change (acceptance targetB targetB_norm (intervalEnsemble f hf).toDensity) ^ 40 = f ^ 40
  rw [(interval_density_control f hf).2.1]

/-- Across 40 independent copies, the exact target POVM bounds the biseparable boundary pass
rate below `1/20` while achieving `(99/100)^40 > 1/2` on `highPowerDensity` and `1` on the ideal target. -/
theorem qd_repeated_witness_power_gap_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 < 1 / 20 ∧
    (1 / 2 : ℝ) < allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 40 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 40 = 1 := by
  have hcal : |((targetPOVM targetB targetB_norm).measure boundaryDensity true : ℝ) -
      acceptance targetB targetB_norm boundaryDensity| ≤ 1 / 100 := by
    change |acceptance targetB targetB_norm boundaryDensity -
      acceptance targetB targetB_norm boundaryDensity| ≤ 1 / 100
    norm_num
  refine ⟨forty_trial_false_positive boundaryDensity boundary_represented _ hcal, ?_,
    ideal_allSuccess 40⟩
  rw [nondegenerate_sample.2.1]
  norm_num

/-- Under 40 independent copies of the exact `targetPOVM`, the heterogeneous two-cut density
`heterogeneousEnsemble.toDensity` achieves all-success probability `((9 + √5) / 16)^40`, strictly
below the biseparable boundary rate `cutCeiling^40 < 1/20`, while its single-copy acceptance lies
in `qdPhotonicBranchingFidelityB.interval` and `QDPhotonicObjectivityTestB.theoreticalBound`. -/
theorem qd_rep_w7_heterogeneous_and_boundary_forty_trial_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure heterogeneousEnsemble.toDensity) 40 =
      ((9 + Real.sqrt 5) / 16) ^ 40 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 =
      cutCeiling ^ 40 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure heterogeneousEnsemble.toDensity) 40 <
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 < 1 / 20 ∧
    acceptance targetB targetB_norm heterogeneousEnsemble.toDensity ∈
      qdPhotonicBranchingFidelityB.interval ∧
    acceptance targetB targetB_norm heterogeneousEnsemble.toDensity ∈
      TestablePrediction.theoreticalBound QDPhotonicObjectivityTestB := by
  have hhet :
      allSuccess ((targetPOVM targetB targetB_norm).measure heterogeneousEnsemble.toDensity) 40 =
        ((9 + Real.sqrt 5) / 16) ^ 40 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm heterogeneousEnsemble.toDensity) ^ 40 = _
    rw [heterogeneous_density_control.2.1]
  have hbd :
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 =
        cutCeiling ^ 40 := (boundary_allSuccess 40).1
  refine ⟨hhet, hbd, ?_, qd_repeated_witness_power_gap_matches_derived.1,
    qd_heterogeneous_density_witness_matches_derived.1,
    qdPhotonicObjectivityTestB_consistent qd_heterogeneous_density_witness_matches_derived.1⟩
  rw [hhet, hbd]
  have hlt : (9 + Real.sqrt 5) / 16 < cutCeiling :=
    recorded_interval_below_product _ heterogeneous_density_control.2.2
  have hnn : (0 : ℝ) ≤ (9 + Real.sqrt 5) / 16 := by
    nlinarith [Real.sqrt_nonneg 5]
  exact pow_lt_pow_left₀ hlt hnn (by decide)

/-- Connects the repeated-trial protocol soundness controls (`calibration_failure`,
`boundary_correlation_control`, and `nonrepresented_zero_power 39`) to
`qdPhotonicObjectivityTestB_consistent`. -/
theorem qd_rep_w7_protocol_soundness_and_zero_power_matches_derived :
    (allSuccess (alwaysYes.measure boundaryDensity) 40 = 1 ∧
      ¬ |(alwaysYes.measure boundaryDensity true : ℝ) -
        acceptance targetB targetB_norm boundaryDensity| ≤ (1 / 100 : ℝ)) ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 <
      eventMass (copiedLaw ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1)
        (fun s => s = constantSample 2 true) ∧
    (¬ RepresentedBiseparable (density flippedTarget flippedTarget_norm) ∧
      allSuccess ((targetPOVM targetB targetB_norm).measure
        (density flippedTarget flippedTarget_norm)) 40 = 0) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) :=
  ⟨calibration_failure, boundary_correlation_control, nonrepresented_zero_power 39,
    qdPhotonicObjectivityTestB_consistent⟩

/-- Connects the exact two-block union probability identity `two_block_probability` on
`boundaryDensity` (`2 * cutCeiling^40 - (cutCeiling^40)^2`), the strict optional-stopping
inflation `boundary_two_chances`, and the single-copy cloning identity `copied_allSuccess`
(`= cutCeiling`) to the placement of `cutCeiling` inside `QDPhotonicObjectivityTestB.theoreticalBound`. -/
theorem qd_rep_w4_two_block_and_copied_law_identities_matches_derived :
    eventMass
      ((trials ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40).prod
        (trials ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40))
      (fun s => s.1 = constantSample 40 true ∨ s.2 = constantSample 40 true) =
      2 * cutCeiling ^ 40 - (cutCeiling ^ 40) ^ 2 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 <
      eventMass
        ((trials ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40).prod
          (trials ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40))
        (fun s => s.1 = constantSample 40 true ∨ s.2 = constantSample 40 true) ∧
    eventMass (copiedLaw ((targetPOVM targetB targetB_norm).measure boundaryDensity) 39)
      (fun s => s = constantSample 40 true) = cutCeiling ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 <
      eventMass (copiedLaw ((targetPOVM targetB targetB_norm).measure boundaryDensity) 39)
        (fun s => s = constantSample 40 true) ∧
    cutCeiling ∈ TestablePrediction.theoreticalBound QDPhotonicObjectivityTestB := by
  have hcopy :
      eventMass (copiedLaw ((targetPOVM targetB targetB_norm).measure boundaryDensity) 39)
        (fun s => s = constantSample 40 true) = cutCeiling := by
    rw [copied_allSuccess]
    exact boundary_acceptance
  have hhalf_c : (1 / 2 : ℝ) ≤ cutCeiling := by
    unfold cutCeiling
    nlinarith [Real.sqrt_nonneg 5]
  refine ⟨?_, boundary_two_chances, hcopy, ?_, ?_⟩
  · rw [two_block_probability, (boundary_allSuccess 40).1]
  · rw [hcopy]
    have h40 := qd_repeated_witness_power_gap_matches_derived.1
    linarith
  · change cutCeiling ∈ Set.Icc (1 / 2 : ℝ) 1
    rw [Set.mem_Icc]
    exact ⟨hhalf_c, ideal_target_above_cut_ceiling.2.le⟩

/-- Proves that `highPowerDensity` has negative witness expectation `cutCeiling - 99/100 < 0` and
is therefore excluded from `RepresentedBiseparable`, while the central setting-B ensemble
`(intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ) qd_den_w7_centerMem).toDensity` has
40-copy all-success probability `(qdPhotonicBranchingFidelityB.value : ℝ)^40` strictly below
`boundaryDensity`'s `cutCeiling^40`. -/
theorem qd_rep_w4_high_power_witness_and_center_forty_trial_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling, highPowerDensity.M⟫ =
      cutCeiling - 99 / 100 ∧
    ⟪witness targetB targetB_norm cutCeiling, highPowerDensity.M⟫ < 0 ∧
    ¬ RepresentedBiseparable highPowerDensity ∧
    allSuccess
      ((targetPOVM targetB targetB_norm).measure
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity) 40 =
      (qdPhotonicBranchingFidelityB.value : ℝ) ^ 40 ∧
    allSuccess
      ((targetPOVM targetB targetB_norm).measure
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity) 40 <
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 := by
  have hw :
      ⟪witness targetB targetB_norm cutCeiling, highPowerDensity.M⟫ =
        cutCeiling - 99 / 100 := by
    rw [witness_expectation, highPower_acceptance]
  have hw_neg : ⟪witness targetB targetB_norm cutCeiling, highPowerDensity.M⟫ < 0 := by
    rw [hw]
    linarith [ceiling_lt_91]
  have h40 :
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 40 =
        (qdPhotonicBranchingFidelityB.value : ℝ) ^ 40 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity) ^ 40 = _
    rw [(interval_density_control _ qd_den_w7_centerMem).2.1]
  refine ⟨hw, hw_neg, negative_witness_excludes_representation highPowerDensity hw_neg, h40, ?_⟩
  rw [h40, (boundary_allSuccess 40).1]
  exact pow_lt_pow_left₀ (recorded_interval_below_product _ qd_den_w7_centerMem)
    (by norm_num [qdPhotonicBranchingFidelityB]) (by decide)

/-- Evaluates the exact radical closed form `(-73 + 25 * √5) / 200` and strict rational bracket
`-(9/100) < ⟪witness ..., highPowerDensity.M⟫ < -(8/100)` for the high-power non-biseparable state,
together with the single-step boundary all-success decay `cutCeiling - cutCeiling^2 = (5 - √5) / 32`
and `TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB)`. -/
theorem qd_rep_w15_high_power_witness_bracket_and_single_step_decay_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling, highPowerDensity.M⟫ =
      (-73 + 25 * Real.sqrt 5) / 200 ∧
    -(9 / 100 : ℝ) <
      ⟪witness targetB targetB_norm cutCeiling, highPowerDensity.M⟫ ∧
    ⟪witness targetB targetB_norm cutCeiling, highPowerDensity.M⟫ <
      -(8 / 100 : ℝ) ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 -
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 =
      (5 - Real.sqrt 5) / 32 ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  have hw :
      ⟪witness targetB targetB_norm cutCeiling, highPowerDensity.M⟫ =
        (-73 + 25 * Real.sqrt 5) / 200 := by
    rw [qd_rep_w4_high_power_witness_and_center_forty_trial_matches_derived.1]
    unfold cutCeiling
    ring
  refine ⟨hw, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hw]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hw]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [(boundary_allSuccess 1).1, (boundary_allSuccess 2).1]
    unfold cutCeiling
    nlinarith [Real.sqrt_nonneg 5]

/-- Quantifies the two-trial boundary all-success probability `(15 + 5 * √5) / 32 > 4/5` and its
exact deficit `(5 - √5) / 32` below the single-draw copied-law probability `cutCeiling`, while
showing that every recorded interval density `(intervalEnsemble f hf).toDensity` has two-trial
all-success probability `f^2` strictly inside `(48/100, 1/2)`. -/
theorem qd_rep_w15_two_trial_copied_gap_and_interval_half_threshold_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 =
      (15 + 5 * Real.sqrt 5) / 32 ∧
    (4 / 5 : ℝ) <
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 ∧
    eventMass (copiedLaw ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1)
      (fun s => s = constantSample 2 true) -
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 =
      (5 - Real.sqrt 5) / 32 ∧
    (∀ f ∈ qdPhotonicBranchingFidelityB.interval,
      ∀ hf : f ∈ qdPhotonicBranchingFidelityB.interval,
        (48 / 100 : ℝ) <
          allSuccess
            ((targetPOVM targetB targetB_norm).measure (intervalEnsemble f hf).toDensity) 2 ∧
        allSuccess
          ((targetPOVM targetB targetB_norm).measure (intervalEnsemble f hf).toDensity) 2 <
          1 / 2) := by
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  have hb2 :
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 =
        (15 + 5 * Real.sqrt 5) / 32 := by
    rw [(boundary_allSuccess 2).1]
    unfold cutCeiling
    nlinarith [Real.sqrt_nonneg 5]
  refine ⟨hb2, ?_, ?_, ?_⟩
  · rw [hb2]
    nlinarith [Real.sqrt_nonneg 5]
  · have hcopy :
        eventMass (copiedLaw ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1)
          (fun s => s = constantSample 2 true) = cutCeiling := by
      rw [copied_allSuccess]
      exact boundary_acceptance
    rw [hcopy, hb2]
    unfold cutCeiling
    ring
  · intro f _ hf
    have hf_acc :
        allSuccess
          ((targetPOVM targetB targetB_norm).measure (intervalEnsemble f hf).toDensity) 2 =
          f ^ 2 := by
      rw [allSuccess_eq]
      change (acceptance targetB targetB_norm (intervalEnsemble f hf).toDensity) ^ 2 = f ^ 2
      rw [(interval_density_control f hf).2.1]
    have hf_mem := hf
    rw [Measurement.interval, Set.mem_Icc] at hf_mem
    simp only [qdPhotonicBranchingFidelityB] at hf_mem
    push_cast at hf_mem
    rw [hf_acc]
    constructor <;> nlinarith [hf_mem.1, hf_mem.2]

/-- Evaluates the 1-trial (`99/100`) and 2-trial (`9801/10000`) all-success probabilities of
`highPowerDensity` and proves that its 2-trial all-success probability strictly dominates
`boundaryDensity`'s 2-trial probability `cutCeiling^2`, paired with `qdPhotonicBranchingFidelityB`
1σ consistency `[699/1000, 707/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_rep_w18_high_power_one_and_two_trial_dominance_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 1 = 99 / 100 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 = 9801 / 10000 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 = cutCeiling ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 <
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hp1 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 1 = 99 / 100 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 1 = _
    rw [highPower_acceptance]
    norm_num
  have hp2 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 = 9801 / 10000 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 2 = _
    rw [highPower_acceptance]
    norm_num
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  refine ⟨hp1, hp2, by rw [(boundary_allSuccess 1).1, pow_one], ?_, ?_,
    qdPhotonicObjectivityTestB_consistent⟩
  · rw [qd_rep_w15_two_trial_copied_gap_and_interval_half_threshold_matches_derived.1, hp2]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Combines the universal `(m + 1)`-trial zero all-success probability of the orthogonal
non-biseparable state `density flippedTarget flippedTarget_norm` with the exact 1-trial
(`703 / 1000`), 2-trial (`494209 / 1000000`), and single-step decay (`208791 / 1000000`)
probabilities of the central setting-B ensemble `(intervalEnsemble qdPhotonicBranchingFidelityB.value qd_den_w7_centerMem).toDensity`. -/
theorem qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived :
    (∀ m : ℕ,
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (density flippedTarget flippedTarget_norm)) (m + 1) = 0) ∧
    allSuccess
      ((targetPOVM targetB targetB_norm).measure
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity) 1 = 703 / 1000 ∧
    allSuccess
      ((targetPOVM targetB targetB_norm).measure
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity) 2 = 494209 / 1000000 ∧
    allSuccess
      ((targetPOVM targetB targetB_norm).measure
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity) 1 -
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 2 = 208791 / 1000000 ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hc1 :
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 1 = 703 / 1000 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity) ^ 1 = _
    rw [(interval_density_control _ qd_den_w7_centerMem).2.1]
    norm_num [qdPhotonicBranchingFidelityB]
  have hc2 :
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 2 = 494209 / 1000000 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity) ^ 2 = _
    rw [(interval_density_control _ qd_den_w7_centerMem).2.1]
    norm_num [qdPhotonicBranchingFidelityB]
  refine ⟨fun m => (nonrepresented_zero_power m).2, hc1, hc2, ?_,
    qdPhotonicObjectivityTestB_consistent⟩
  rw [hc1, hc2]
  norm_num

/-- Evaluates the exact one-trial (`(5 + √5) / 8`) and two-trial (`(15 + 5√5) / 32`) all-success
probabilities of `boundaryDensity` in `ℚ(√5)`, proves that its single-step decay from `n = 1` to
`n = 2` equals `(5 - √5) / 32`, and pairs with `qdPhotonicBranchingFidelityB` 1σ consistency
`[699/1000, 707/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_rep_w22_boundary_one_and_two_trial_closed_form_and_decay_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 =
      (5 + Real.sqrt 5) / 8 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 =
      (15 + 5 * Real.sqrt 5) / 32 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 -
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 =
      (5 - Real.sqrt 5) / 32 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hb2 := qd_rep_w15_two_trial_copied_gap_and_interval_half_threshold_matches_derived.1
  have hdiff :=
    qd_rep_w15_high_power_witness_bracket_and_single_step_decay_matches_derived.2.2.2.1
  have hb1 :
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 =
        (5 + Real.sqrt 5) / 8 := by
    linarith [hb2, hdiff]
  refine ⟨hb1, hb2, hdiff, ?_, qdPhotonicObjectivityTestB_consistent⟩
  rw [Measurement.consistentWith_Icc_iff]
  norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact three-trial all-success probability `970299 / 1000000` of
`highPowerDensity`, its three-trial deficit `29701 / 1000000` below the ideal target density
`targetB`, and its single-step decay `9801 / 1000000` from two to three trials, paired with
`qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_rep_w22_ideal_vs_high_power_three_trial_and_cumulative_drop_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 3 =
      970299 / 1000000 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 3 -
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 3 =
      29701 / 1000000 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 -
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 3 =
      9801 / 1000000 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hp2 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 =
        9801 / 10000 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 2 = _
    rw [highPower_acceptance]
    norm_num
  have hp3 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 3 =
        970299 / 1000000 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 3 = _
    rw [highPower_acceptance]
    norm_num
  refine ⟨hp3, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [ideal_allSuccess 3, hp3]
    norm_num
  · rw [hp2, hp3]
    norm_num
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the exact one-trial (`287 / 1000`) and two-trial (`485891 / 1000000`) all-success
advantages of `highPowerDensity` over the setting-B center ensemble density, establishes strict
two-trial dominance, and pairs with `qdPhotonicBranchingFidelityB` 1σ consistency
`[699/1000, 707/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_rep_w26_high_power_vs_center_one_and_two_trial_advantages_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 1 -
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 1 =
      287 / 1000 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 -
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 2 =
      485891 / 1000000 ∧
    allSuccess
      ((targetPOVM targetB targetB_norm).measure
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity) 2 <
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hp1 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 1 =
        99 / 100 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 1 = _
    rw [highPower_acceptance]
    norm_num
  have hp2 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 =
        9801 / 10000 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 2 = _
    rw [highPower_acceptance]
    norm_num
  have hc1 :=
    qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived.2.1
  have hc2 :=
    qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived.2.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hp1, hc1]
    norm_num
  · rw [hp2, hc2]
    norm_num
  · rw [hc2, hp2]
    norm_num
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact one-trial (`297 / 1000`) and two-trial (`505791 / 1000000`) all-success
deficits of the setting-B center ensemble density below the ideal target density `targetB`, proves
that the deficit growth from `n = 1` to `n = 2` equals the center single-step decay
`208791 / 1000000`, and pairs with `qdPhotonicBranchingFidelityA` 1σ consistency
`[857/1000, 861/1000]` and `QDPhotonicObjectivityTestA`. -/
theorem qd_rep_w26_ideal_vs_center_one_and_two_trial_deficits_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 1 -
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 1 =
      297 / 1000 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 2 -
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 2 =
      505791 / 1000000 ∧
    (allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 2 -
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 2) -
    (allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 1 -
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 1) =
      208791 / 1000000 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hc1 :=
    qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived.2.1
  have hc2 :=
    qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived.2.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [ideal_allSuccess 1, hc1]
    norm_num
  · rw [ideal_allSuccess 2, hc2]
    norm_num
  · rw [ideal_allSuccess 1, ideal_allSuccess 2, hc1, hc2]
    norm_num
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the exact one-trial (`(125√5 - 78) / 1000`) and two-trial
(`(156250√5 - 25459) / 1000000`) all-success advantages of `boundaryDensity` over the setting-B
center ensemble density, together with the two-trial deficit `(17 - 5√5) / 32` of `boundaryDensity`
below the ideal target density `targetB`, paired with `qdPhotonicBranchingFidelityB` 1σ consistency
`[699/1000, 707/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_rep_w30_boundary_vs_center_one_and_two_trial_advantages_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 -
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 1 =
      (125 * Real.sqrt 5 - 78) / 1000 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 -
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 2 =
      (156250 * Real.sqrt 5 - 25459) / 1000000 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 2 -
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 =
      (17 - 5 * Real.sqrt 5) / 32 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hb1 := qd_rep_w22_boundary_one_and_two_trial_closed_form_and_decay_matches_derived.1
  have hb2 := qd_rep_w22_boundary_one_and_two_trial_closed_form_and_decay_matches_derived.2.1
  have hc1 :=
    qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived.2.1
  have hc2 :=
    qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived.2.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hb1, hc1]
    ring
  · rw [hb2, hc2]
    ring
  · rw [ideal_allSuccess 2, hb2]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact one-trial (`(73 - 25√5) / 200`) and two-trial
(`(10227 - 3125√5) / 20000`) all-success advantages of `highPowerDensity` over `boundaryDensity`,
together with the one-trial deficit `(3 - √5) / 8` of `boundaryDensity` below the ideal target
density `targetB`, paired with `qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]`
and `QDPhotonicObjectivityTestA`. -/
theorem qd_rep_w30_high_power_vs_boundary_one_and_two_trial_advantages_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 1 -
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 =
      (73 - 25 * Real.sqrt 5) / 200 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 -
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 =
      (10227 - 3125 * Real.sqrt 5) / 20000 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 1 -
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 =
      (3 - Real.sqrt 5) / 8 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hp1 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 1 =
        99 / 100 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 1 = _
    rw [highPower_acceptance]
    norm_num
  have hp2 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 =
        9801 / 10000 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 2 = _
    rw [highPower_acceptance]
    norm_num
  have hb1 := qd_rep_w22_boundary_one_and_two_trial_closed_form_and_decay_matches_derived.1
  have hb2 := qd_rep_w22_boundary_one_and_two_trial_closed_form_and_decay_matches_derived.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [hp1, hb1]
    ring
  · rw [hp2, hb2]
    ring
  · rw [ideal_allSuccess 1, hb1]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the exact one-plus-two-trial (`19701 / 10000`) and two-plus-three-trial
(`1950399 / 1000000`) all-success sums of `highPowerDensity`, together with the one-plus-two-trial
all-success sum `1197209 / 1000000` of the setting-B center ensemble density, paired with
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_rep_w34_hi_pow_sum_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 1 +
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 =
      19701 / 10000 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 +
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 3 =
      1950399 / 1000000 ∧
    allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 1 +
      allSuccess
        ((targetPOVM targetB targetB_norm).measure
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity) 2 =
      1197209 / 1000000 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hp1 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 1 =
        99 / 100 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 1 = _
    rw [highPower_acceptance]
    norm_num
  have hp2 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 2 =
        9801 / 10000 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 2 = _
    rw [highPower_acceptance]
    norm_num
  have hp3 :
      allSuccess ((targetPOVM targetB targetB_norm).measure highPowerDensity) 3 =
        970299 / 1000000 := by
    rw [allSuccess_eq]
    change (acceptance targetB targetB_norm highPowerDensity) ^ 3 = _
    rw [highPower_acceptance]
    norm_num
  have hc1 :=
    qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived.2.1
  have hc2 :=
    qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived.2.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hp1, hp2]
    norm_num
  · rw [hp2, hp3]
    norm_num
  · rw [hc1, hc2]
    norm_num
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact one-plus-two-trial all-success sum `(35 + 9√5) / 32` of `boundaryDensity`,
together with the one-trial (`(13 + √5) / 8`) and two-trial (`(47 + 5√5) / 32`) all-success sums of
`boundaryDensity` with the ideal target density `targetB`, paired with
`qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_rep_w34_bound_ideal_matches_derived :
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 +
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 =
      (35 + 9 * Real.sqrt 5) / 32 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 1 +
      allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 1 =
      (13 + Real.sqrt 5) / 8 ∧
    allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 2 +
      allSuccess ((targetPOVM targetB targetB_norm).measure (density targetB targetB_norm)) 2 =
      (47 + 5 * Real.sqrt 5) / 32 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hb1 := qd_rep_w22_boundary_one_and_two_trial_closed_form_and_decay_matches_derived.1
  have hb2 := qd_rep_w22_boundary_one_and_two_trial_closed_form_and_decay_matches_derived.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [hb1, hb2]
    ring
  · rw [hb1, ideal_allSuccess 1]
    ring
  · rw [hb2, ideal_allSuccess 2]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

#check represented_false_positive
#check forty_trial_false_positive
#check qd_forty_trial_interval_control_matches_derived
#check qd_repeated_witness_power_gap_matches_derived
#check qd_rep_w7_heterogeneous_and_boundary_forty_trial_matches_derived
#check qd_rep_w7_protocol_soundness_and_zero_power_matches_derived
#check qd_rep_w4_two_block_and_copied_law_identities_matches_derived
#check qd_rep_w4_high_power_witness_and_center_forty_trial_matches_derived
#check qd_rep_w15_high_power_witness_bracket_and_single_step_decay_matches_derived
#check qd_rep_w15_two_trial_copied_gap_and_interval_half_threshold_matches_derived
#check qd_rep_w18_high_power_one_and_two_trial_dominance_matches_derived
#check qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived
#check qd_rep_w22_boundary_one_and_two_trial_closed_form_and_decay_matches_derived
#check qd_rep_w22_ideal_vs_high_power_three_trial_and_cumulative_drop_matches_derived
#check qd_rep_w26_high_power_vs_center_one_and_two_trial_advantages_matches_derived
#check qd_rep_w26_ideal_vs_center_one_and_two_trial_deficits_matches_derived
#check qd_rep_w30_boundary_vs_center_one_and_two_trial_advantages_matches_derived
#check qd_rep_w30_high_power_vs_boundary_one_and_two_trial_advantages_matches_derived
#check qd_rep_w34_hi_pow_sum_matches_derived
#check qd_rep_w34_bound_ideal_matches_derived
example :
    allSuccess ((targetPOVM targetB targetB_norm).measure heterogeneousEnsemble.toDensity) 40 <
      allSuccess ((targetPOVM targetB targetB_norm).measure boundaryDensity) 40 :=
  qd_rep_w7_heterogeneous_and_boundary_forty_trial_matches_derived.2.2.1
assert_pure_kernel represented_false_positive
assert_pure_kernel ceiling_lt_91
assert_pure_kernel forty_trial_false_positive
assert_pure_kernel ideal_allSuccess
assert_pure_kernel boundary_represented
assert_pure_kernel boundary_acceptance
assert_pure_kernel boundary_allSuccess
assert_pure_kernel highPower_acceptance
assert_pure_kernel nondegenerate_sample
assert_pure_kernel calibration_failure
assert_pure_kernel boundary_correlation_control
assert_pure_kernel boundary_two_chances
assert_pure_kernel nonrepresented_zero_power
assert_pure_kernel qd_forty_trial_interval_control_matches_derived
assert_pure_kernel qd_repeated_witness_power_gap_matches_derived
assert_pure_kernel qd_rep_w7_heterogeneous_and_boundary_forty_trial_matches_derived
assert_pure_kernel qd_rep_w7_protocol_soundness_and_zero_power_matches_derived
assert_pure_kernel qd_rep_w4_two_block_and_copied_law_identities_matches_derived
assert_pure_kernel qd_rep_w4_high_power_witness_and_center_forty_trial_matches_derived
assert_pure_kernel qd_rep_w15_high_power_witness_bracket_and_single_step_decay_matches_derived
assert_pure_kernel qd_rep_w15_two_trial_copied_gap_and_interval_half_threshold_matches_derived
assert_pure_kernel qd_rep_w18_high_power_one_and_two_trial_dominance_matches_derived
assert_pure_kernel qd_rep_w18_flipped_target_all_trials_zero_and_center_single_step_matches_derived
assert_pure_kernel qd_rep_w22_boundary_one_and_two_trial_closed_form_and_decay_matches_derived
assert_pure_kernel qd_rep_w22_ideal_vs_high_power_three_trial_and_cumulative_drop_matches_derived
assert_pure_kernel qd_rep_w26_high_power_vs_center_one_and_two_trial_advantages_matches_derived
assert_pure_kernel qd_rep_w26_ideal_vs_center_one_and_two_trial_deficits_matches_derived
assert_pure_kernel qd_rep_w30_boundary_vs_center_one_and_two_trial_advantages_matches_derived
assert_pure_kernel qd_rep_w30_high_power_vs_boundary_one_and_two_trial_advantages_matches_derived
assert_pure_kernel qd_rep_w34_hi_pow_sum_matches_derived
assert_pure_kernel qd_rep_w34_bound_ideal_matches_derived
end PhysProof.Validation.QDRepeatedWitnessBridge
