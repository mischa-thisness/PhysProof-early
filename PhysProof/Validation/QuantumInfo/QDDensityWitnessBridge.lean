/- @dashboard
id: qd_density_witness_bridge
label: Density-operator witness for the six-photon branching target
domain: quantum_info
phase: 3
difficulty: hard
blocks:
blockedBy: finite_ensemble_witness
desc: Derives the target witness at actual densities and constructs low-fidelity controls.
relevance: Distinguishes a negative witness from an inconclusive low target fidelity.
ref: Chen et al. (2019), Eq.1 and tomography supplement; Bourennane et al. (2004), Eq.1
url: https://arxiv.org/html/1808.07388v2
-/
/- PLAIN
The ideal target test has a precise probability for every normalized density
operator. All finite mixtures of products across genuine photon cuts obey a
sharp ceiling. Exceeding it rules out that representation. The recorded scalar
interval is also realized by explicitly constructed product mixtures; this does
not identify the experiment's reconstructed density with any of those mixtures.
confidence: 100
breaks: Local tomography, reconstruction, calibration and uncertainty coverage remain separate.
-/
import PhysProof.Physics.Quantum.FiniteEnsembleWitness
import PhysProof.Validation.QuantumInfo.QDBiseparableBridge

/-!
The primary experiment reconstructs a density matrix using 729 local Pauli
settings (Chen et al., arXiv:1808.07388v2, supplementary tomography section).
The binary projector here models the fidelity functional of that density, not
the actual laboratory instrument. No reconstruction or error-bar theorem is
asserted. Bourennane et al., arXiv:quant-ph/0309043, Eq.1 and Appendix Eq.13,
motivate the witness; their local measurement decomposition is also separate.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

open scoped BigOperators ComplexConjugate RealInnerProductSpace

namespace PhysProof.Validation.QDDensityWitnessBridge

open GHZBipartitionMap BranchingStateCuts FiniteEnsembleWitness
open QDBranchingBBridge QDBiseparableBridge

/-- The former ensemble overlap bound now applies to an actual Born probability. -/
theorem cutEnsemble_acceptance_bound {N : ℕ} (E : CutEnsemble 6 N) :
    acceptance targetB targetB_norm E.toDensity ≤ cutCeiling := by
  rw [E.acceptance]
  exact targetB_biseparable_bound E.cut E.weight E.left E.right E.nonneg
    E.normalized E.left_unit E.right_unit

theorem represented_acceptance_bound (ρ : MState (Fin 6 → Bool))
    (hρ : RepresentedBiseparable ρ) : acceptance targetB targetB_norm ρ ≤ cutCeiling := by
  rcases hρ with ⟨N, E, rfl⟩
  exact cutEnsemble_acceptance_bound E

theorem represented_witness_nonneg (ρ : MState (Fin 6 → Bool))
    (hρ : RepresentedBiseparable ρ) :
    0 ≤ ⟪witness targetB targetB_norm cutCeiling, ρ.M⟫ := by
  rw [witness_expectation]
  exact sub_nonneg.mpr (represented_acceptance_bound ρ hρ)

/-- A negative witness excludes every finite mixture of normalized cut products. -/
theorem negative_witness_excludes_representation (ρ : MState (Fin 6 → Bool))
    (h : ⟪witness targetB targetB_norm cutCeiling, ρ.M⟫ < 0) :
    ¬ RepresentedBiseparable ρ := fun hρ =>
  (not_lt_of_ge (represented_witness_nonneg ρ hρ)) h

/-- The normalized ideal state is an inhabited strict detection control. -/
theorem ideal_density_detected :
    ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ < 0 ∧
    ¬ RepresentedBiseparable (density targetB targetB_norm) := by
  have h : ⟪witness targetB targetB_norm cutCeiling,
      (density targetB targetB_norm).M⟫ < 0 := by
    rw [witness_expectation, acceptance_pure, ideal_target_above_cut_ceiling.1]
    linarith [ideal_target_above_cut_ceiling.2]
  exact ⟨h, negative_witness_excludes_representation _ h⟩

theorem attaining_density_boundary :
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 0) (productState_norm 0)).M⟫ = 0 := by
  rw [witness_expectation, acceptance_pure, attaining_product_fidelity, sub_self]

/-- Explicit normalized preparation realizing any scalar in the preserved interval. -/
noncomputable def intervalEnsemble (f : ℝ)
    (hf : f ∈ qdPhotonicBranchingFidelityB.interval) : CutEnsemble 6 2 where
  cut _ := ⟨photon5Cut, photon5Cut_nontrivial⟩
  weight := mixtureWeight f
  left _ := productLeft
  right := productRight
  nonneg := (recorded_interval_reproduced f hf).1
  normalized := (recorded_interval_reproduced f hf).2.1
  left_unit _ := productLeft_norm
  right_unit := productRight_norm

theorem interval_density_control (f : ℝ)
    (hf : f ∈ qdPhotonicBranchingFidelityB.interval) :
    RepresentedBiseparable (intervalEnsemble f hf).toDensity ∧
    acceptance targetB targetB_norm (intervalEnsemble f hf).toDensity = f ∧
    0 < ⟪witness targetB targetB_norm cutCeiling, (intervalEnsemble f hf).toDensity.M⟫ := by
  have ha : acceptance targetB targetB_norm (intervalEnsemble f hf).toDensity = f := by
    rw [CutEnsemble.acceptance]
    exact (recorded_interval_reproduced f hf).2.2.2
  refine ⟨⟨2, intervalEnsemble f hf, rfl⟩, ha, ?_⟩
  rw [witness_expectation, ha]
  exact sub_pos.mpr (recorded_interval_below_product f hf)

/-- A density represented with two different assigned cuts; no claim that it
lacks another representation using a common cut is made. -/
noncomputable def heterogeneousEnsemble : CutEnsemble 6 2 where
  cut := mixedCuts
  weight _ := 1 / 2
  left := mixedLeft
  right := mixedRight
  nonneg _ := by norm_num
  normalized := by norm_num
  left_unit i := (mixed_factors_normalized i).1
  right_unit i := (mixed_factors_normalized i).2

theorem heterogeneous_density_control :
    RepresentedBiseparable heterogeneousEnsemble.toDensity ∧
    acceptance targetB targetB_norm heterogeneousEnsemble.toDensity =
      (9 + Real.sqrt 5) / 16 ∧
    (9 + Real.sqrt 5) / 16 ∈ qdPhotonicBranchingFidelityB.interval := by
  refine ⟨⟨2, heterogeneousEnsemble, rfl⟩, ?_, heterogeneous_mixture_control.2.2.2.2.2⟩
  rw [CutEnsemble.acceptance]
  exact heterogeneous_mixture_control.2.2.2.2.1

/-- Reverse the sign of the first excited local branch. The local cosine
overlaps, and therefore every cut ceiling, are unchanged. -/
noncomputable def flippedAngles (i : Fin 6) : ℝ :=
  if i = 0 then -(Real.pi / 2) else halfAngles i

theorem flipped_cos (i : Fin 6) : Real.cos (flippedAngles i) = Real.cos (halfAngles i) := by
  by_cases hi : i = 0
  · subst i
    norm_num [flippedAngles, halfAngles, Fin.ext_iff]
  · simp [flippedAngles, hi]

theorem flipped_rotated : rotatedProduct flippedAngles = -rotatedProduct halfAngles := by
  ext z : 1
  simp only [rotatedProduct, productVector, PiLp.neg_apply]
  change (∏ i, localRotation (flippedAngles i) (z i)) =
    -(∏ i, localRotation (halfAngles i) (z i))
  rw [Fin.prod_univ_succ (fun i : Fin 6 => localRotation (flippedAngles i) (z i)),
    Fin.prod_univ_succ (fun i : Fin 6 => localRotation (halfAngles i) (z i))]
  have ht : (∏ i : Fin 5, localRotation (flippedAngles i.succ) (z i.succ)) =
      ∏ i : Fin 5, localRotation (halfAngles i.succ) (z i.succ) := by
    apply Finset.prod_congr rfl
    intro i _
    simp [flippedAngles, Fin.succ_ne_zero]
  rw [ht]
  cases z 0 <;> simp [flippedAngles, halfAngles, localRotation, Fin.ext_iff]

noncomputable def flippedTarget : Register 6 := branchingVector flippedAngles

theorem branches_orthogonal :
    inner ℂ (zeroVector (Fin 6)) (rotatedProduct halfAngles) = 0 := by
  rw [zero_rotated_inner]
  change (overlap halfAngles : ℂ) = 0
  rw [overlap_eq_zero halfAngles 0 system_overlap_zero]
  norm_num

theorem flippedTarget_norm : ‖flippedTarget‖ = 1 := by
  have hr : inner ℂ (rotatedProduct halfAngles) (zeroVector (Fin 6)) = 0 := by
    rw [← inner_conj_symm, branches_orthogonal]
    simp
  have hi : inner ℂ flippedTarget flippedTarget = 1 := by
    simp only [flippedTarget, branchingVector, flipped_rotated]
    rw [inner_smul_left, inner_smul_right, inner_add_left, inner_add_right, inner_add_right]
    simp only [inner_neg_left, inner_neg_right, inner_self_eq_norm_sq_to_K,
      zeroVector_norm, branches_orthogonal, hr]
    norm_num [Complex.star_def]
    field_simp
    norm_cast
    norm_num [Real.sq_sqrt, rotatedProduct_norm]
  have hn : ‖flippedTarget‖ ^ 2 = 1 := by
    rw [← inner_self_eq_norm_sq (𝕜 := ℂ), hi]
    norm_num
  nlinarith [norm_nonneg flippedTarget]

theorem flipped_target_zero_acceptance :
    acceptance targetB targetB_norm (density flippedTarget flippedTarget_norm) = 0 := by
  have hr : inner ℂ (rotatedProduct halfAngles) (zeroVector (Fin 6)) = 0 := by
    rw [← inner_conj_symm, branches_orthogonal]
    simp
  rw [acceptance_pure]
  simp [GHZFidelityWitness.pureFidelity, ← branchingVector_eq_targetB,
    flippedTarget, branchingVector, flipped_rotated, inner_smul_left, inner_smul_right,
    inner_add_left, inner_add_right, inner_self_eq_norm_sq_to_K,
    zeroVector_norm, rotatedProduct_norm, branches_orthogonal, hr]

/-- The orthogonal phase-flipped target also violates its own all-cut ceiling. -/
theorem flipped_density_not_represented :
    ¬ RepresentedBiseparable (density flippedTarget flippedTarget_norm) := by
  rintro ⟨N, E, heq⟩
  have hb : acceptance flippedTarget flippedTarget_norm E.toDensity ≤ cutCeiling := by
    rw [CutEnsemble.acceptance, ← cutCeiling_eq]
    exact all_cut_mixture_fidelity_le flippedAngles 0 (Real.cos angle5)
      (by rw [flipped_cos]; exact system_overlap_zero)
      (fun i => by rw [flipped_cos]; exact (local_overlap_bounds i).1)
      (fun i => by rw [flipped_cos]; exact (local_overlap_bounds i).2)
      overlap5_domain.2 E.cut E.weight E.left E.right E.nonneg E.normalized
      E.left_unit E.right_unit
  rw [heq, acceptance_pure] at hb
  have hs : GHZFidelityWitness.pureFidelity flippedTarget flippedTarget = 1 := by
    simp [GHZFidelityWitness.pureFidelity, inner_self_eq_norm_sq_to_K, flippedTarget_norm]
  rw [hs] at hb
  exact (not_le_of_gt ideal_target_above_cut_ceiling.2) hb

/-- Zero acceptance of this one target does not imply biseparable representation. -/
theorem low_fidelity_not_converse :
    ∃ ρ : MState (Fin 6 → Bool), acceptance targetB targetB_norm ρ = 0 ∧
      ¬ RepresentedBiseparable ρ :=
  ⟨density flippedTarget flippedTarget_norm, flipped_target_zero_acceptance,
    flipped_density_not_represented⟩

example : RepresentedBiseparable
    (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
      (by norm_num [Measurement.interval, qdPhotonicBranchingFidelityB])).toDensity :=
  (interval_density_control _ _).1

/-- The density-operator witness evaluates to `< 0` on the ideal target density, `= 0` on the
attaining photon-5 product density, and `> 0` on the represented ensemble for every scalar in
`qdPhotonicBranchingFidelityB.interval`. -/
theorem qd_density_witness_sign_separation_matches_derived (f : ℝ)
    (hf : f ∈ qdPhotonicBranchingFidelityB.interval) :
    ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ < 0 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 0) (productState_norm 0)).M⟫ = 0 ∧
    0 < ⟪witness targetB targetB_norm cutCeiling, (intervalEnsemble f hf).toDensity.M⟫ :=
  ⟨ideal_density_detected.1, attaining_density_boundary, (interval_density_control f hf).2.2⟩

/-- The heterogeneous two-cut density has Born acceptance `(9 + √5) / 16` inside the recorded
setting-B interval and positive witness expectation `(1 + √5) / 16`. -/
theorem qd_heterogeneous_density_witness_matches_derived :
    acceptance targetB targetB_norm heterogeneousEnsemble.toDensity ∈
      qdPhotonicBranchingFidelityB.interval ∧
    ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ =
      (1 + Real.sqrt 5) / 16 := by
  refine ⟨?_, ?_⟩
  · rw [heterogeneous_density_control.2.1]
    exact heterogeneous_density_control.2.2
  · rw [witness_expectation, heterogeneous_density_control.2.1]
    unfold cutCeiling
    ring

theorem qd_den_w7_centerMem :
    (qdPhotonicBranchingFidelityB.value : ℝ) ∈ qdPhotonicBranchingFidelityB.interval := by
  norm_num [Measurement.interval, qdPhotonicBranchingFidelityB]

/-- At the recorded setting-B central fidelity `qdPhotonicBranchingFidelityB.value`, the
represented cut-ensemble density `(intervalEnsemble _ qd_den_w7_centerMem).toDensity` has exact
Born acceptance `qdPhotonicBranchingFidelityB.value ∈ QDPhotonicObjectivityTestB.theoreticalBound`
and positive witness expectation `cutCeiling - qdPhotonicBranchingFidelityB.value`, whereas the
ideal target density has negative witness expectation `cutCeiling - 1 < 0`. -/
theorem qd_den_w7_center_density_witness_expectation_matches_derived :
    RepresentedBiseparable
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ) qd_den_w7_centerMem).toDensity ∧
    acceptance targetB targetB_norm
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ) qd_den_w7_centerMem).toDensity =
      (qdPhotonicBranchingFidelityB.value : ℝ) ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity.M⟫ =
      cutCeiling - (qdPhotonicBranchingFidelityB.value : ℝ) ∧
    ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ =
      cutCeiling - 1 ∧
    acceptance targetB targetB_norm
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ) qd_den_w7_centerMem).toDensity ∈
      TestablePrediction.theoreticalBound QDPhotonicObjectivityTestB := by
  have hctrl :=
    interval_density_control (qdPhotonicBranchingFidelityB.value : ℝ) qd_den_w7_centerMem
  refine ⟨hctrl.1, hctrl.2.1, ?_, ?_, ?_⟩
  · rw [witness_expectation, hctrl.2.1]
  · rw [witness_expectation, acceptance_pure, ideal_target_above_cut_ceiling.1]
  · rw [hctrl.2.1]
    exact qdPhotonicObjectivityTestB_consistent qd_den_w7_centerMem

/-- Both `targetB` and the orthogonal phase-flipped target `flippedTarget` are excluded from
`RepresentedBiseparable`, while `flippedTarget` has zero `targetB` acceptance and witness
expectation `cutCeiling` strictly exceeding every fidelity in
`qdPhotonicBranchingFidelityB.interval`. -/
theorem qd_den_w7_flipped_target_and_witness_exclusion_matches_derived :
    ¬ RepresentedBiseparable (density targetB targetB_norm) ∧
    ¬ RepresentedBiseparable (density flippedTarget flippedTarget_norm) ∧
    acceptance targetB targetB_norm (density flippedTarget flippedTarget_norm) = 0 ∧
    ⟪witness targetB targetB_norm cutCeiling, (density flippedTarget flippedTarget_norm).M⟫ =
      cutCeiling ∧
    (∀ f ∈ qdPhotonicBranchingFidelityB.interval,
      acceptance targetB targetB_norm (density flippedTarget flippedTarget_norm) < f ∧
      f < ⟪witness targetB targetB_norm cutCeiling,
        (density flippedTarget flippedTarget_norm).M⟫) := by
  have hw_flip :
      ⟪witness targetB targetB_norm cutCeiling, (density flippedTarget flippedTarget_norm).M⟫ =
        cutCeiling := by
    rw [witness_expectation, flipped_target_zero_acceptance, sub_zero]
  refine ⟨ideal_density_detected.2, flipped_density_not_represented,
    flipped_target_zero_acceptance, hw_flip, ?_⟩
  intro f hf
  rw [flipped_target_zero_acceptance, hw_flip]
  refine ⟨?_, recorded_interval_below_product f hf⟩
  have hlo := hf.1
  norm_num [Measurement.interval, qdPhotonicBranchingFidelityB] at hlo
  linarith

/-- For every scalar fidelity `f ∈ qdPhotonicBranchingFidelityB.interval`, the represented density
`(intervalEnsemble f hf).toDensity` has witness expectation `cutCeiling - f` strictly bracketed in
`(19/100, 21/100)`, whereas the ideal target density has negative witness expectation
`(-3 + √5) / 8 < 0`. -/
theorem qd_den_w4_interval_witness_expectation_bracket_matches_derived (f : ℝ)
    (hf : f ∈ qdPhotonicBranchingFidelityB.interval) :
    ⟪witness targetB targetB_norm cutCeiling, (intervalEnsemble f hf).toDensity.M⟫ =
      cutCeiling - f ∧
    (19 / 100 : ℝ) <
      ⟪witness targetB targetB_norm cutCeiling, (intervalEnsemble f hf).toDensity.M⟫ ∧
    ⟪witness targetB targetB_norm cutCeiling, (intervalEnsemble f hf).toDensity.M⟫ <
      21 / 100 ∧
    ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ =
      (-3 + Real.sqrt 5) / 8 ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hw :
      ⟪witness targetB targetB_norm cutCeiling, (intervalEnsemble f hf).toDensity.M⟫ =
        cutCeiling - f := by
    rw [witness_expectation, (interval_density_control f hf).2.1]
  have hlo := hf.1
  have hhi := hf.2
  norm_num [Measurement.interval, qdPhotonicBranchingFidelityB] at hlo hhi
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  refine ⟨hw, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hw]
    unfold cutCeiling
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hw]
    unfold cutCeiling
    nlinarith [Real.sqrt_nonneg 5]
  · rw [witness_expectation, acceptance_pure, ideal_target_above_cut_ceiling.1]
    unfold cutCeiling
    ring

/-- Exhibits the exact Born-acceptance and witness-expectation degeneracy between the orthogonal
cut-product state `density (productState 1) (productState_norm 1)` and the non-biseparable
phase-flipped target `density flippedTarget flippedTarget_norm` (`acceptance = 0` and
`⟪witness ..., _.M⟫ = cutCeiling` for both), paired with `represented_witness_nonneg`. -/
theorem qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived :
    acceptance targetB targetB_norm (density (productState 1) (productState_norm 1)) = 0 ∧
    acceptance targetB targetB_norm (density flippedTarget flippedTarget_norm) = 0 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 1) (productState_norm 1)).M⟫ = cutCeiling ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density flippedTarget flippedTarget_norm).M⟫ = cutCeiling ∧
    ¬ RepresentedBiseparable (density flippedTarget flippedTarget_norm) ∧
    (∀ ρ : MState (Fin 6 → Bool),
      RepresentedBiseparable ρ →
      0 ≤ ⟪witness targetB targetB_norm cutCeiling, ρ.M⟫) := by
  have hp1 :
      acceptance targetB targetB_norm (density (productState 1) (productState_norm 1)) = 0 := by
    rw [acceptance_pure, crossed_product_fidelity]
  refine ⟨hp1, flipped_target_zero_acceptance, ?_, ?_,
    flipped_density_not_represented, represented_witness_nonneg⟩
  · rw [witness_expectation, hp1, sub_zero]
  · rw [witness_expectation, flipped_target_zero_acceptance, sub_zero]

/-- Establishes the conservation identity `acceptance + ⟪witness, ρ⟫ = cutCeiling` on the
heterogeneous biseparable mixture `heterogeneousEnsemble.toDensity`, strict rational brackets
`1/5 < ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ < 21/100`
and `7/10 < acceptance targetB targetB_norm heterogeneousEnsemble.toDensity < 703/1000`, and
confirms that `acceptance ... heterogeneousEnsemble.toDensity` lies inside the experimental 1σ
interval `qdPhotonicBranchingFidelityB.interval` despite its non-negative witness expectation. -/
theorem qd_den_w15_heterogeneous_witness_bracket_and_conservation_matches_derived :
    acceptance targetB targetB_norm heterogeneousEnsemble.toDensity +
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ =
      cutCeiling ∧
    (1 / 5 : ℝ) <
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ ∧
    ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ <
      21 / 100 ∧
    (7 / 10 : ℝ) <
      acceptance targetB targetB_norm heterogeneousEnsemble.toDensity ∧
    acceptance targetB targetB_norm heterogeneousEnsemble.toDensity < 703 / 1000 ∧
    acceptance targetB targetB_norm heterogeneousEnsemble.toDensity ∈
      qdPhotonicBranchingFidelityB.interval := by
  have hacc := heterogeneous_density_control.2.1
  have hw := qd_heterogeneous_density_witness_matches_derived.2
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [witness_expectation]
    ring
  · rw [hw]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hw]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hacc]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hacc]
    nlinarith [Real.sqrt_nonneg 5]
  · rw [hacc, Measurement.interval, Set.mem_Icc]
    simp only [qdPhotonicBranchingFidelityB]
    push_cast
    constructor <;> nlinarith [Real.sqrt_nonneg 5]

/-- Proves that for every fidelity `f ∈ qdPhotonicBranchingFidelityB.interval`, the witness
expectation gap between the experimental interval density `(intervalEnsemble f hf).toDensity` and
the ideal pure target `density targetB targetB_norm` equals `1 - f` (cancelling `cutCeiling`), is
bilaterally bounded by `293/1000 ≤ ... ≤ 301/1000`, evaluates to `297/1000` at the central value
`qdPhotonicBranchingFidelityB.value`, and pairs with `TestablePrediction.isConsistent` on
`QDPhotonicObjectivityTestB`. -/
theorem qd_den_w15_witness_separation_identity_and_interval_span_matches_derived :
    (∀ f ∈ qdPhotonicBranchingFidelityB.interval,
      ∀ hf : f ∈ qdPhotonicBranchingFidelityB.interval,
        ⟪witness targetB targetB_norm cutCeiling,
          (intervalEnsemble f hf).toDensity.M⟫ -
        ⟪witness targetB targetB_norm cutCeiling,
          (density targetB targetB_norm).M⟫ = 1 - f ∧
        (293 / 1000 : ℝ) ≤
          ⟪witness targetB targetB_norm cutCeiling,
            (intervalEnsemble f hf).toDensity.M⟫ -
          ⟪witness targetB targetB_norm cutCeiling,
            (density targetB targetB_norm).M⟫ ∧
        ⟪witness targetB targetB_norm cutCeiling,
          (intervalEnsemble f hf).toDensity.M⟫ -
        ⟪witness targetB targetB_norm cutCeiling,
          (density targetB targetB_norm).M⟫ ≤ 301 / 1000) ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ) qd_den_w7_centerMem).toDensity.M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (density targetB targetB_norm).M⟫ = 297 / 1000 ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hgap : ∀ f (hf : f ∈ qdPhotonicBranchingFidelityB.interval),
      ⟪witness targetB targetB_norm cutCeiling,
        (intervalEnsemble f hf).toDensity.M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (density targetB targetB_norm).M⟫ = 1 - f := by
    intro f hf
    rw [(qd_den_w4_interval_witness_expectation_bracket_matches_derived f hf).1,
        qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1]
    ring
  refine ⟨?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · intro f _ hf
    have hg := hgap f hf
    have hf_mem := hf
    rw [Measurement.interval, Set.mem_Icc] at hf_mem
    simp only [qdPhotonicBranchingFidelityB] at hf_mem
    push_cast at hf_mem
    refine ⟨hg, by linarith [hf_mem.2], by linarith [hf_mem.1]⟩
  · rw [hgap _ qd_den_w7_centerMem]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Connects the boundary witness expectation `0` on `productState 0` and `cutCeiling` on
`productState 1` to the unit witness-expectation gap `1` between the orthogonal targets
`flippedTarget` and `targetB`, paired with `qdPhotonicBranchingFidelityB` 1σ consistency
`[699/1000, 707/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_den_w18_attaining_vs_crossed_witness_span_and_unit_gap_matches_derived :
    acceptance targetB targetB_norm (density (productState 0) (productState_norm 0)) =
      cutCeiling ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 0) (productState_norm 0)).M⟫ = 0 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 1) (productState_norm 1)).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 0) (productState_norm 0)).M⟫ = cutCeiling ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density flippedTarget flippedTarget_norm).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (density targetB targetB_norm).M⟫ = 1 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨?_, attaining_density_boundary, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [acceptance_pure, attaining_product_fidelity]
  · rw [qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived.2.2.1,
        attaining_density_boundary, sub_zero]
  · rw [qd_den_w7_flipped_target_and_witness_exclusion_matches_derived.2.2.2.1,
        qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact witness-expectation difference `(281 - 125 * √5) / 2000 > 0` between
`heterogeneousEnsemble.toDensity` and the central interval density
`(intervalEnsemble qdPhotonicBranchingFidelityB.value qd_den_w7_centerMem).toDensity`, proving
strict ordering of their witness expectations and pairing with `qdPhotonicPointerCoherenceB`
1σ consistency `[14/1000, 26/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_den_w18_heterogeneous_vs_center_witness_and_ordering_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ =
      (1 + Real.sqrt 5) / 16 ∧
    ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity.M⟫ =
      (281 - 125 * Real.sqrt 5) / 2000 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity.M⟫ <
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ ∧
    qdPhotonicPointerCoherenceB.consistentWith (Set.Icc (14 / 1000 : ℝ) (26 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hhet := qd_heterogeneous_density_witness_matches_derived.2
  have hctr := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.1
  have hs := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  have hdiff :
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ -
        ⟪witness targetB targetB_norm cutCeiling,
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity.M⟫ =
        (281 - 125 * Real.sqrt 5) / 2000 := by
    rw [hhet, hctr]
    unfold cutCeiling
    norm_num [qdPhotonicBranchingFidelityB]
    ring
  refine ⟨hhet, hdiff, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · have hpos : (0 : ℝ) < (281 - 125 * Real.sqrt 5) / 2000 := by
      nlinarith [Real.sqrt_nonneg 5]
    linarith [hdiff, hpos]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicPointerCoherenceB]

/-- Decomposes the unit witness-expectation span `1` between the crossed product density
`productState 1` and the ideal target density `targetB` through the heterogeneous cut-ensemble
density `heterogeneousEnsemble.toDensity` into `(7 - √5) / 16` and `(9 + √5) / 16`, paired with
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_den_w22_ideal_vs_heterogeneous_witness_span_and_midpoint_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ -
      ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ =
      (7 - Real.sqrt 5) / 16 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 1) (productState_norm 1)).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ =
      (9 + Real.sqrt 5) / 16 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 1) (productState_norm 1)).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ = 1 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hhet := qd_heterogeneous_density_witness_matches_derived.2
  have hideal := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1
  have hcross := qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived.2.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hhet, hideal]
    unfold cutCeiling
    ring
  · rw [hcross, hhet]
    unfold cutCeiling
    ring
  · rw [hcross, hideal]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact witness-expectation offsets of the setting-B center ensemble density above
the ideal target density (`297 / 1000`) and below the crossed product density (`703 / 1000`),
proves that these two rational offsets sum to `1`, and pairs with `qdPhotonicBranchingFidelityA`
1σ consistency `[857/1000, 861/1000]` and `QDPhotonicObjectivityTestA`. -/
theorem qd_den_w22_center_vs_ideal_witness_offset_and_crossed_gap_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling,
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity.M⟫ -
      ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ =
      297 / 1000 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 1) (productState_norm 1)).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity.M⟫ =
      703 / 1000 ∧
    (⟪witness targetB targetB_norm cutCeiling,
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity.M⟫ -
      ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫) +
    (⟪witness targetB targetB_norm cutCeiling,
      (density (productState 1) (productState_norm 1)).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity.M⟫) = 1 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hctr := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.1
  have hideal := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1
  have hcross := qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived.2.2.1
  have hval : (qdPhotonicBranchingFidelityB.value : ℝ) = 703 / 1000 := by
    norm_num [qdPhotonicBranchingFidelityB]
  have h1 :
      ⟪witness targetB targetB_norm cutCeiling,
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity.M⟫ -
        ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ =
        297 / 1000 := by
    rw [hctr, hideal, hval]
    ring
  have h2 :
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 1) (productState_norm 1)).M⟫ -
        ⟪witness targetB targetB_norm cutCeiling,
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity.M⟫ =
        703 / 1000 := by
    rw [hcross, hctr, hval]
    ring
  refine ⟨h1, h2, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [h1, h2]
    norm_num
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the witness-expectation deficits from the boundary-attaining product density
`productState 0` (witness expectation `0`) to the ideal target density (`1 - cutCeiling`) and to the
setting-B center ensemble density (`703 / 1000 - cutCeiling`), proves that their difference is
`297 / 1000`, and pairs with `qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]`
and `QDPhotonicObjectivityTestB`. -/
theorem qd_den_w26_attaining_vs_ideal_and_center_witness_decomposition_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 0) (productState_norm 0)).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ =
      1 - cutCeiling ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 0) (productState_norm 0)).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity.M⟫ =
      703 / 1000 - cutCeiling ∧
    (⟪witness targetB targetB_norm cutCeiling,
      (density (productState 0) (productState_norm 0)).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫) -
    (⟪witness targetB targetB_norm cutCeiling,
      (density (productState 0) (productState_norm 0)).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity.M⟫) =
      297 / 1000 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hatt := attaining_density_boundary
  have hideal := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1
  have hctr := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.1
  have hval : (qdPhotonicBranchingFidelityB.value : ℝ) = 703 / 1000 := by
    norm_num [qdPhotonicBranchingFidelityB]
  have h1 :
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 0) (productState_norm 0)).M⟫ -
        ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ =
        1 - cutCeiling := by
    rw [hatt, hideal]
    ring
  have h2 :
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 0) (productState_norm 0)).M⟫ -
        ⟪witness targetB targetB_norm cutCeiling,
          (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
            qd_den_w7_centerMem).toDensity.M⟫ =
        703 / 1000 - cutCeiling := by
    rw [hatt, hctr, hval]
    ring
  refine ⟨h1, h2, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [h1, h2]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the witness-expectation gaps from the orthogonal non-biseparable state `flippedTarget`
(witness expectation `cutCeiling`) to the setting-B center ensemble density (`703 / 1000`), to the
heterogeneous cut-ensemble density (`(9 + √5) / 16`), and to the ideal target density (`1`), paired
with `qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_den_w26_flipped_target_vs_center_and_heterogeneous_witness_gaps_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling, (density flippedTarget flippedTarget_norm).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity.M⟫ =
      703 / 1000 ∧
    ⟪witness targetB targetB_norm cutCeiling, (density flippedTarget flippedTarget_norm).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ =
      (9 + Real.sqrt 5) / 16 ∧
    ⟪witness targetB targetB_norm cutCeiling, (density flippedTarget flippedTarget_norm).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ = 1 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hflip := qd_den_w7_flipped_target_and_witness_exclusion_matches_derived.2.2.2.1
  have hctr := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.1
  have hhet := qd_heterogeneous_density_witness_matches_derived.2
  have hideal := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1
  have hval : (qdPhotonicBranchingFidelityB.value : ℝ) = 703 / 1000 := by
    norm_num [qdPhotonicBranchingFidelityB]
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [hflip, hctr, hval]
    ring
  · rw [hflip, hhet]
    unfold cutCeiling
    ring
  · rw [hflip, hideal]
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the exact witness-expectation sums of `productState 0` with `productState 1`
(`(5 + √5) / 8`), `productState 0` with `heterogeneousEnsemble.toDensity` (`(1 + √5) / 16`), and
`productState 1` with the ideal target density `targetB` (`(1 + √5) / 4`), paired with
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_den_w30_attaining_vs_crossed_and_heterogeneous_witness_sums_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 0) (productState_norm 0)).M⟫ +
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 1) (productState_norm 1)).M⟫ =
      (5 + Real.sqrt 5) / 8 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 0) (productState_norm 0)).M⟫ +
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ =
      (1 + Real.sqrt 5) / 16 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (density (productState 1) (productState_norm 1)).M⟫ +
      ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ =
      (1 + Real.sqrt 5) / 4 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hatt := attaining_density_boundary
  have hcross := qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived.2.2.1
  have hhet := qd_heterogeneous_density_witness_matches_derived.2
  have hideal := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hatt, hcross]
    unfold cutCeiling
    ring
  · rw [hatt, hhet]
    ring
  · rw [hcross, hideal]
    unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the witness-expectation differences from `flippedTarget` to `productState 0`
(`(5 + √5) / 8`) and to `productState 1` (`0`), together with the combined witness expectation
`(250√5 - 453) / 1000` of the ideal target density and the setting-B center ensemble density,
paired with `qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_den_w30_flipped_target_vs_attaining_and_crossed_witness_identities_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling, (density flippedTarget flippedTarget_norm).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 0) (productState_norm 0)).M⟫ =
      (5 + Real.sqrt 5) / 8 ∧
    ⟪witness targetB targetB_norm cutCeiling, (density flippedTarget flippedTarget_norm).M⟫ -
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 1) (productState_norm 1)).M⟫ = 0 ∧
    ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ +
      ⟪witness targetB targetB_norm cutCeiling,
        (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
          qd_den_w7_centerMem).toDensity.M⟫ =
      (250 * Real.sqrt 5 - 453) / 1000 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hflip := qd_den_w7_flipped_target_and_witness_exclusion_matches_derived.2.2.2.1
  have hatt := attaining_density_boundary
  have hcross := qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived.2.2.1
  have hideal := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1
  have hctr := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.1
  have hval : (qdPhotonicBranchingFidelityB.value : ℝ) = 703 / 1000 := by
    norm_num [qdPhotonicBranchingFidelityB]
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [hflip, hatt]
    unfold cutCeiling
    ring
  · rw [hflip, hcross]
    ring
  · rw [hideal, hctr, hval]
    unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Evaluates the exact witness-expectation sums of the ideal target density `targetB` with
`heterogeneousEnsemble.toDensity` (`(-5 + 3√5) / 16`), `flippedTarget` with
`heterogeneousEnsemble.toDensity` (`(11 + 3√5) / 16`), and `flippedTarget` with `productState 1`
(`(5 + √5) / 4`), paired with `qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]`
and `QDPhotonicObjectivityTestB`. -/
theorem qd_den_w34_ideal_het_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ +
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ =
      (-5 + 3 * Real.sqrt 5) / 16 ∧
    ⟪witness targetB targetB_norm cutCeiling, (density flippedTarget flippedTarget_norm).M⟫ +
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ =
      (11 + 3 * Real.sqrt 5) / 16 ∧
    ⟪witness targetB targetB_norm cutCeiling, (density flippedTarget flippedTarget_norm).M⟫ +
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 1) (productState_norm 1)).M⟫ =
      (5 + Real.sqrt 5) / 4 ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have hideal := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1
  have hhet := qd_heterogeneous_density_witness_matches_derived.2
  have hflip := qd_den_w7_flipped_target_and_witness_exclusion_matches_derived.2.2.2.1
  have hcross := qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived.2.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [hideal, hhet]
    unfold cutCeiling
    ring
  · rw [hflip, hhet]
    unfold cutCeiling
    ring
  · rw [hflip, hcross]
    unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Evaluates the exact witness-expectation sums of the setting-B center ensemble density with
`productState 1` (`(547 + 250√5) / 1000`), with `heterogeneousEnsemble.toDensity`
(`(-31 + 375√5) / 2000`), and with `productState 0` (`(125√5 - 78) / 1000`), paired with
`qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_den_w34_ctr_cross_matches_derived :
    ⟪witness targetB targetB_norm cutCeiling,
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity.M⟫ +
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 1) (productState_norm 1)).M⟫ =
      (547 + 250 * Real.sqrt 5) / 1000 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity.M⟫ +
      ⟪witness targetB targetB_norm cutCeiling, heterogeneousEnsemble.toDensity.M⟫ =
      (-31 + 375 * Real.sqrt 5) / 2000 ∧
    ⟪witness targetB targetB_norm cutCeiling,
      (intervalEnsemble (qdPhotonicBranchingFidelityB.value : ℝ)
        qd_den_w7_centerMem).toDensity.M⟫ +
      ⟪witness targetB targetB_norm cutCeiling,
        (density (productState 0) (productState_norm 0)).M⟫ =
      (125 * Real.sqrt 5 - 78) / 1000 ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have hctr := qd_den_w7_center_density_witness_expectation_matches_derived.2.2.1
  have hcross := qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived.2.2.1
  have hhet := qd_heterogeneous_density_witness_matches_derived.2
  have hatt := attaining_density_boundary
  have hval : (qdPhotonicBranchingFidelityB.value : ℝ) = 703 / 1000 := by
    norm_num [qdPhotonicBranchingFidelityB]
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [hctr, hcross, hval]
    unfold cutCeiling
    ring
  · rw [hctr, hhet, hval]
    unfold cutCeiling
    ring
  · rw [hctr, hatt, hval]
    unfold cutCeiling
    ring
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

#check negative_witness_excludes_representation
#check low_fidelity_not_converse
#check qd_density_witness_sign_separation_matches_derived
#check qd_heterogeneous_density_witness_matches_derived
#check qd_den_w7_center_density_witness_expectation_matches_derived
#check qd_den_w7_flipped_target_and_witness_exclusion_matches_derived
#check qd_den_w4_interval_witness_expectation_bracket_matches_derived
#check qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived
#check qd_den_w15_heterogeneous_witness_bracket_and_conservation_matches_derived
#check qd_den_w15_witness_separation_identity_and_interval_span_matches_derived
#check qd_den_w18_attaining_vs_crossed_witness_span_and_unit_gap_matches_derived
#check qd_den_w18_heterogeneous_vs_center_witness_and_ordering_matches_derived
#check qd_den_w22_ideal_vs_heterogeneous_witness_span_and_midpoint_matches_derived
#check qd_den_w22_center_vs_ideal_witness_offset_and_crossed_gap_matches_derived
#check qd_den_w26_attaining_vs_ideal_and_center_witness_decomposition_matches_derived
#check qd_den_w26_flipped_target_vs_center_and_heterogeneous_witness_gaps_matches_derived
#check qd_den_w30_attaining_vs_crossed_and_heterogeneous_witness_sums_matches_derived
#check qd_den_w30_flipped_target_vs_attaining_and_crossed_witness_identities_matches_derived
#check qd_den_w34_ideal_het_matches_derived
#check qd_den_w34_ctr_cross_matches_derived
example :
    ⟪witness targetB targetB_norm cutCeiling, (density targetB targetB_norm).M⟫ =
      cutCeiling - 1 :=
  qd_den_w7_center_density_witness_expectation_matches_derived.2.2.2.1
assert_pure_kernel cutEnsemble_acceptance_bound
assert_pure_kernel represented_witness_nonneg
assert_pure_kernel negative_witness_excludes_representation
assert_pure_kernel ideal_density_detected
assert_pure_kernel attaining_density_boundary
assert_pure_kernel interval_density_control
assert_pure_kernel heterogeneous_density_control
assert_pure_kernel flipped_cos
assert_pure_kernel flipped_rotated
assert_pure_kernel flippedTarget_norm
assert_pure_kernel flipped_target_zero_acceptance
assert_pure_kernel flipped_density_not_represented
assert_pure_kernel low_fidelity_not_converse
assert_pure_kernel qd_density_witness_sign_separation_matches_derived
assert_pure_kernel qd_heterogeneous_density_witness_matches_derived
assert_pure_kernel qd_den_w7_centerMem
assert_pure_kernel qd_den_w7_center_density_witness_expectation_matches_derived
assert_pure_kernel qd_den_w7_flipped_target_and_witness_exclusion_matches_derived
assert_pure_kernel qd_den_w4_interval_witness_expectation_bracket_matches_derived
assert_pure_kernel qd_den_w4_crossed_product_vs_flipped_target_degeneracy_matches_derived
assert_pure_kernel qd_den_w15_heterogeneous_witness_bracket_and_conservation_matches_derived
assert_pure_kernel qd_den_w15_witness_separation_identity_and_interval_span_matches_derived
assert_pure_kernel qd_den_w18_attaining_vs_crossed_witness_span_and_unit_gap_matches_derived
assert_pure_kernel qd_den_w18_heterogeneous_vs_center_witness_and_ordering_matches_derived
assert_pure_kernel qd_den_w22_ideal_vs_heterogeneous_witness_span_and_midpoint_matches_derived
assert_pure_kernel qd_den_w22_center_vs_ideal_witness_offset_and_crossed_gap_matches_derived
assert_pure_kernel qd_den_w26_attaining_vs_ideal_and_center_witness_decomposition_matches_derived
assert_pure_kernel qd_den_w26_flipped_target_vs_center_and_heterogeneous_witness_gaps_matches_derived
assert_pure_kernel qd_den_w30_attaining_vs_crossed_and_heterogeneous_witness_sums_matches_derived
assert_pure_kernel qd_den_w30_flipped_target_vs_attaining_and_crossed_witness_identities_matches_derived
assert_pure_kernel qd_den_w34_ideal_het_matches_derived
assert_pure_kernel qd_den_w34_ctr_cross_matches_derived

end PhysProof.Validation.QDDensityWitnessBridge
