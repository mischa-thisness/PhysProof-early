/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumProjectiveDiscord

/- @dashboard
id: spectrum_broadcast_common_pointer
label: Actual common pointer criterion
phase: 6
difficulty: hard
blocks:
blockedBy: finite_quantum_projective_discord
desc: One attained eigenbasis-constrained minimum tests simultaneous local records.
relevance: Earns a basis-existential SBS criterion on actual quantum states.
integrity: 100
findings: 0
contagion: 0
---
One system basis is shared by all fragments. Admissible bases diagonalize the
actual system marginal; degeneracies and singular states are included. This
constrained quantity is not independently optimized discord, environment-side
measurement, or arbitrary-POVM discord. Original opaque QD interfaces are unchanged.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder Kronecker

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastCommonPointer
open FiniteQuantumProjectiveDiscord SpectrumBroadcastConditionalIndependence
open SpectrumBroadcastInformationLoss SpectrumBroadcastPointerDephasing
open SpectrumBroadcastQuantumCriterion SpectrumBroadcastQuantumApproximation
open FiniteQuantumRecordNondisturbance FiniteQuantumHolevoSaturation
open SpectrumBroadcastDiagonalCriterion

variable {ι a b c : Type*} [Fintype ι] [DecidableEq ι]
  [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]
  [Fintype c] [DecidableEq c]

/-- Exactly the bases in which the actual system marginal is diagonal. -/
def AdmissiblePointer (ρ : MState (ι × a)) (U : Matrix.unitaryGroup ι ℂ) : Prop :=
  (pointerDephase (rotated ρ U)).traceRight = (rotated ρ U).traceRight

theorem admissible_nonempty (ρ : MState (ι × a)) :
    Set.Nonempty {U : Matrix.unitaryGroup ι ℂ | AdmissiblePointer ρ U} := by
  let U : Matrix.unitaryGroup ι ℂ := star ρ.traceRight.M.H.eigenvectorUnitary
  refine ⟨U, ?_⟩
  have hd : (rotated ρ U).traceRight.m =
      Matrix.diagonal (RCLike.ofReal ∘ ρ.traceRight.M.H.eigenvalues) := by
    rw [rotated_traceRight]
    change Unitary.conjStarAlgAut ℂ (Matrix ι ι ℂ)
      (star ρ.traceRight.M.H.eigenvectorUnitary) ρ.traceRight.m = _
    exact ρ.traceRight.M.H.conjStarAlgAut_star_eigenvectorUnitary
  change (pointerDephase (rotated ρ U)).traceRight = (rotated ρ U).traceRight
  rw [dephase_traceRight]
  apply MState.ext_m
  ext i j
  rw [SpectrumBroadcastIndependenceBoundary.classical_apply]
  by_cases hij : i = j
  · subst j
    rw [if_pos rfl]
    exact (pointerPrior_diagonal (rotated ρ U) i).symm
  · rw [if_neg hij, hd, Matrix.diagonal_apply_ne _ hij]

theorem admissible_closed (ρ : MState (ι × a)) :
    IsClosed {U : Matrix.unitaryGroup ι ℂ | AdmissiblePointer ρ U} := by
  have hR : Continuous (MState.traceRight : MState (ι × a) → MState ι) := by
    change Continuous (fun σ : MState (ι × a) =>
      (CPTPMap.traceRight (d₁ := ι) (d₂ := a)).toPTPMap σ)
    exact map_continuous _
  have hD : Continuous (pointerDephase : MState (ι × a) → MState (ι × a)) := by
    change Continuous (fun σ : MState (ι × a) =>
      (pointerDephasingChannel (ι := ι) (d := a)).toPTPMap σ)
    exact map_continuous _
  exact isClosed_eq (hR.comp (hD.comp (rotated_continuous ρ)))
    (hR.comp (rotated_continuous ρ))

theorem admissible_compact (ρ : MState (ι × a)) :
    IsCompact {U : Matrix.unitaryGroup ι ℂ | AdmissiblePointer ρ U} := by
  letI : CompactSpace (Matrix.unitaryGroup ι ℂ) :=
    isCompact_iff_compactSpace.mp unitary_carrier_compact
  exact (admissible_closed ρ).isCompact

/-- Actual partial trace commutes with changing only the system basis. -/
theorem first_reduction_rotated (ρ : MState (ι × (a × b)))
    (U : Matrix.unitaryGroup ι ℂ) :
    (rotated ρ U).assoc'.traceRight = rotated ρ.assoc'.traceRight U := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  change (∑ z, (rotated ρ U).m (s,x,z) (t,y,z)) = _
  rw [rotated_apply]
  simp_rw [rotated_apply]
  change (∑ z, ∑ k, ∑ l, U.val s k * ρ.m (k,x,z) (l,y,z) * star (U.val t l)) =
    ∑ k, ∑ l, U.val s k * (∑ z, ρ.m (k,x,z) (l,y,z)) * star (U.val t l)
  simp_rw [Finset.mul_sum, Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.sum_comm]

theorem other_reduction_rotated (ρ : MState (ι × (a × b)))
    (U : Matrix.unitaryGroup ι ℂ) :
    ((rotated ρ U).relabel ((Equiv.refl ι).prodCongr
      (Equiv.prodComm b a))).assoc'.traceRight =
      rotated ((ρ.relabel ((Equiv.refl ι).prodCongr
        (Equiv.prodComm b a))).assoc'.traceRight) U := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  change (∑ z, (rotated ρ U).m (s,z,x) (t,z,y)) = _
  rw [rotated_apply]
  simp_rw [rotated_apply]
  change (∑ z, ∑ k, ∑ l, U.val s k * ρ.m (k,z,x) (l,z,y) * star (U.val t l)) =
    ∑ k, ∑ l, U.val s k * (∑ z, ρ.m (k,z,x) (l,z,y)) * star (U.val t l)
  simp_rw [Finset.mul_sum, Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.sum_comm]

theorem fragment_rotated (ρ : MState (ι × (a × b × c)))
    (U : Matrix.unitaryGroup ι ℂ) :
    firstFragment (rotated ρ U) = rotated (firstFragment ρ) U ∧
    lastTwoFragments (rotated ρ U) = rotated (lastTwoFragments ρ) U ∧
    secondFragment (rotated ρ U) = rotated (secondFragment ρ) U ∧
    thirdFragment (rotated ρ U) = rotated (thirdFragment ρ) U := by
  have hl : lastTwoFragments (rotated ρ U) = rotated (lastTwoFragments ρ) U :=
    other_reduction_rotated ρ U
  refine ⟨first_reduction_rotated ρ U,hl,?_,?_⟩
  · simp only [secondFragment,hl,first_reduction_rotated]
  · simp only [thirdFragment,hl,other_reduction_rotated]

theorem conditionalTotalCorrelation_rotated (ρ : MState (ι × (a × b × c)))
    (U : Matrix.unitaryGroup ι ℂ) :
    conditionalTotalCorrelation (rotated ρ U) = conditionalTotalCorrelation ρ := by
  simp only [conditionalTotalCorrelation,(fragment_rotated ρ U).1,
    (fragment_rotated ρ U).2.2.1,(fragment_rotated ρ U).2.2.2,rotated_entropy,
    rotated_traceRight]
  simp [Sᵥₙ]

theorem original_saturation_rotated (ρ : MState (ι × (a × b × c)))
    (U : Matrix.unitaryGroup ι ℂ) :
    OriginalLocalSaturation (rotated ρ U) ↔ OriginalLocalSaturation ρ := by
  simp only [OriginalLocalSaturation,(fragment_rotated ρ U).1,
    (fragment_rotated ρ U).2.2.1,(fragment_rotated ρ U).2.2.2,rotated_information,
    rotated_traceRight]
  simp [Sᵥₙ]

/-- Losses of the three actual reductions, evaluated in the same system basis. -/
def localLossSum (ρ : MState (ι × (a × b × c)))
    (U : Matrix.unitaryGroup ι ℂ) : ℝ :=
  projectiveLoss (firstFragment ρ) U + projectiveLoss (secondFragment ρ) U +
    projectiveLoss (thirdFragment ρ) U

theorem localLossSum_nonneg (ρ : MState (ι × (a × b × c)))
    (U : Matrix.unitaryGroup ι ℂ) : 0 ≤ localLossSum ρ U :=
  add_nonneg (add_nonneg (projectiveLoss_bounds _ _).1
    (projectiveLoss_bounds _ _).1) (projectiveLoss_bounds _ _).1

theorem localLossSum_continuous (ρ : MState (ι × (a × b × c))) :
    Continuous (localLossSum ρ) :=
  ((continuous_const.sub (projectiveInformation_continuous (firstFragment ρ))).add
    (continuous_const.sub (projectiveInformation_continuous (secondFragment ρ)))).add
    (continuous_const.sub (projectiveInformation_continuous (thirdFragment ρ)))

theorem exists_common_minimum (ρ : MState (ι × (a × b × c))) :
    ∃ U, AdmissiblePointer ρ U ∧
      ∀ V, AdmissiblePointer ρ V → localLossSum ρ U ≤ localLossSum ρ V := by
  obtain ⟨U,hU,hmin⟩ := (admissible_compact ρ).exists_isMinOn
    (admissible_nonempty ρ) (localLossSum_continuous ρ).continuousOn
  exact ⟨U,hU,fun V hV => hmin hV⟩

/-- The genuine constrained infimum, not three separately optimized discords. -/
def commonPointerLoss (ρ : MState (ι × (a × b × c))) : ℝ :=
  sInf (localLossSum ρ '' {U | AdmissiblePointer ρ U})

theorem common_loss_attained (ρ : MState (ι × (a × b × c))) :
    ∃ U, AdmissiblePointer ρ U ∧ commonPointerLoss ρ = localLossSum ρ U := by
  obtain ⟨U,hU,hmin⟩ := exists_common_minimum ρ
  refine ⟨U,hU,le_antisymm ?_ ?_⟩
  · exact csInf_le ⟨0,by rintro _ ⟨V,_,rfl⟩; exact localLossSum_nonneg ρ V⟩ ⟨U,hU,rfl⟩
  · exact le_csInf ⟨_,⟨U,hU,rfl⟩⟩ (by rintro _ ⟨V,hV,rfl⟩; exact hmin V hV)

theorem common_loss_nonneg (ρ : MState (ι × (a × b × c))) :
    0 ≤ commonPointerLoss ρ := by
  obtain ⟨U,_,hU⟩ := common_loss_attained ρ
  rw [hU]
  exact localLossSum_nonneg ρ U

theorem common_loss_le (ρ : MState (ι × (a × b × c)))
    (U : Matrix.unitaryGroup ι ℂ) (hU : AdmissiblePointer ρ U) :
    commonPointerLoss ρ ≤ localLossSum ρ U :=
  csInf_le ⟨0,by rintro _ ⟨V,_,rfl⟩; exact localLossSum_nonneg ρ V⟩ ⟨U,hU,rfl⟩

/-- Actual local pointer marginals inherit stationarity from the joint state. -/
theorem fragment_stationary (ρ : MState (ι × (a × b × c)))
    (h : (pointerDephase ρ).traceRight = ρ.traceRight) :
    (pointerDephase (firstFragment ρ)).traceRight = (firstFragment ρ).traceRight ∧
    (pointerDephase (secondFragment ρ)).traceRight = (secondFragment ρ).traceRight ∧
    (pointerDephase (thirdFragment ρ)).traceRight = (thirdFragment ρ).traceRight := by
  rw [← (fragment_dephase ρ).1,← (fragment_dephase ρ).2.2.1,
    ← (fragment_dephase ρ).2.2.2,(fragment_pointer_marginals (pointerDephase ρ)).1,
    (fragment_pointer_marginals (pointerDephase ρ)).2.2.1,
    (fragment_pointer_marginals (pointerDephase ρ)).2.2.2,
    (fragment_pointer_marginals ρ).1,(fragment_pointer_marginals ρ).2.2.1,
    (fragment_pointer_marginals ρ).2.2.2]
  exact ⟨h,h,h⟩

theorem localLossSum_eq_information_losses (ρ : MState (ι × (a × b × c)))
    (U : Matrix.unitaryGroup ι ℂ) :
    localLossSum ρ U = informationLoss (firstFragment (rotated ρ U)) +
      informationLoss (secondFragment (rotated ρ U)) +
      informationLoss (thirdFragment (rotated ρ U)) := by
  simp only [localLossSum,informationLoss,projectiveLoss,projectiveInformation,
    (fragment_rotated ρ U).1,(fragment_rotated ρ U).2.2.1,
    (fragment_rotated ρ U).2.2.2,rotated_information]

theorem local_loss_zero_iff (ρ : MState (ι × (a × b × c)))
    (U : Matrix.unitaryGroup ι ℂ) (hU : AdmissiblePointer ρ U) :
    localLossSum ρ U = 0 ↔ LocalPointerFixed (rotated ρ U) := by
  have hs := fragment_stationary (rotated ρ U) hU
  rw [localLossSum_eq_information_losses]
  have h₁ := informationLoss_nonneg (firstFragment (rotated ρ U))
  have h₂ := informationLoss_nonneg (secondFragment (rotated ρ U))
  have h₃ := informationLoss_nonneg (thirdFragment (rotated ρ U))
  constructor
  · intro h
    exact ⟨((zero_loss_iff_of_stationary_pointer _ hs.1).mp (by linarith)).symm,
      ((zero_loss_iff_of_stationary_pointer _ hs.2.1).mp (by linarith)).symm,
      ((zero_loss_iff_of_stationary_pointer _ hs.2.2).mp (by linarith)).symm⟩
  · intro h
    rw [(zero_loss_iff_of_stationary_pointer _ hs.1).mpr h.1.symm,
      (zero_loss_iff_of_stationary_pointer _ hs.2.1).mpr h.2.1.symm,
      (zero_loss_iff_of_stationary_pointer _ hs.2.2).mpr h.2.2.symm]
    ring

/-- Zero attained common loss means simultaneous classical local reductions in one basis. -/
theorem common_loss_zero_iff (ρ : MState (ι × (a × b × c))) :
    commonPointerLoss ρ = 0 ↔ ∃ U, LocalPointerFixed (rotated ρ U) := by
  constructor
  · intro h
    obtain ⟨U,hU,he⟩ := common_loss_attained ρ
    exact ⟨U,(local_loss_zero_iff ρ U hU).mp (he.symm.trans h)⟩
  · rintro ⟨U,hU⟩
    have ha : AdmissiblePointer ρ U := local_fixed_pointer_stationary _ hU
    have hz := (local_loss_zero_iff ρ U ha).mpr hU
    exact le_antisymm (by simpa only [hz] using common_loss_le ρ U ha)
      (common_loss_nonneg ρ)

theorem common_loss_zero_of_local_fixed (ρ : MState (ι × (a × b × c)))
    (h : LocalPointerFixed ρ) : commonPointerLoss ρ = 0 :=
  (common_loss_zero_iff ρ).mpr ⟨1,by simpa only [rotated_one] using h⟩

theorem sbs_local_fixed (ρ : MState (ι × (a × b × c)))
    (h : FixedPointerSBS3 (pointerPrior ρ) ρ) : LocalPointerFixed ρ := by
  have he := sbs_fixed_by_dephase _ _ h
  have hf := fragment_dephase ρ
  rw [he] at hf
  exact ⟨hf.1.symm,hf.2.2.1.symm,hf.2.2.2.symm⟩

/-- Basis-existential actual SBS, with the original-state correlation and one shared basis. -/
theorem exists_basis_sbs_iff (ρ : MState (ι × (a × b × c)))
    (hs : OriginalLocalSaturation ρ) :
    (∃ U, FixedPointerSBS3 (pointerPrior (rotated ρ U)) (rotated ρ U)) ↔
      commonPointerLoss ρ = 0 ∧ conditionalTotalCorrelation ρ = 0 := by
  constructor
  · rintro ⟨U,hU⟩
    have hf := sbs_local_fixed _ hU
    refine ⟨(common_loss_zero_iff ρ).mpr ⟨U,hf⟩,?_⟩
    have hc := (sbs_iff_original_conditional_independence _ hf
      ((original_saturation_rotated ρ U).mpr hs)).mp hU
    simpa only [conditionalTotalCorrelation_rotated] using hc
  · rintro ⟨hl,hc⟩
    obtain ⟨U,hU⟩ := (common_loss_zero_iff ρ).mp hl
    refine ⟨U,(sbs_iff_original_conditional_independence _ hU
      ((original_saturation_rotated ρ U).mpr hs)).mpr ?_⟩
    simpa only [conditionalTotalCorrelation_rotated] using hc

/-- GHZ coherence obstructs SBS in every system basis, despite perfect local records. -/
theorem ghz_every_basis_obstruction :
    commonPointerLoss coherentDensity = 0 ∧ OriginalLocalSaturation coherentDensity ∧
    conditionalTotalCorrelation coherentDensity = Hₛ coherentPrior ∧
    0 < conditionalTotalCorrelation coherentDensity ∧
    ¬ ∃ U, FixedPointerSBS3 (pointerPrior (rotated coherentDensity U))
      (rotated coherentDensity U) := by
  obtain ⟨hf,hs,hc,hpos,_,_⟩ := ghz_strong_independence_boundary
  refine ⟨common_loss_zero_of_local_fixed _ hf,hs,hc,hpos,?_⟩
  intro h
  exact hpos.ne' ((exists_basis_sbs_iff _ hs).mp h).2

open SpectrumBroadcastIndependenceBoundary in
/-- Parity is a distinct all-bases obstruction from full conditional correlation. -/
theorem parity_every_basis_obstruction :
    commonPointerLoss (cqState fairWeights conditionalState) = 0 ∧
    OriginalLocalSaturation (cqState fairWeights conditionalState) ∧
    conditionalTotalCorrelation (cqState fairWeights conditionalState) = (1/2 : ℝ)*Real.log 2 ∧
    0 < conditionalTotalCorrelation (cqState fairWeights conditionalState) ∧
    ¬ ∃ U, FixedPointerSBS3 (pointerPrior (rotated (cqState fairWeights conditionalState) U))
      (rotated (cqState fairWeights conditionalState) U) := by
  obtain ⟨hf,hs,hc,hpos,_,_,_⟩ := parity_conditional_control
  refine ⟨common_loss_zero_of_local_fixed _ hf,hs,hc,hpos,?_⟩
  intro h
  exact hpos.ne' ((exists_basis_sbs_iff _ hs).mp h).2

/-- Three genuinely mixed, positive-prior records meet the common-basis criterion. -/
theorem mixed_common_pointer_control :
    commonPointerLoss (cqState (ProbDistribution.uniform : ProbDistribution (Fin 3))
      mixedTriple) = 0 ∧
    OriginalLocalSaturation (cqState ProbDistribution.uniform mixedTriple) ∧
    conditionalTotalCorrelation (cqState ProbDistribution.uniform mixedTriple) = 0 ∧
    (∃ U, FixedPointerSBS3
      (pointerPrior (rotated (cqState ProbDistribution.uniform mixedTriple) U))
      (rotated (cqState ProbDistribution.uniform mixedTriple) U)) ∧
    ∀ i, (FiniteQuantumPerfectRecords.blockRecord i).m *
      (FiniteQuantumPerfectRecords.blockRecord i).m ≠
        (FiniteQuantumPerfectRecords.blockRecord i).m := by
  obtain ⟨hf,hs,hc,_,hm⟩ := mixed_conditional_control
  have hl := common_loss_zero_of_local_fixed _ hf
  exact ⟨hl,hs,hc,(exists_basis_sbs_iff _ hs).mpr ⟨hl,hc⟩,hm⟩

/-- Zero-prior conditional blocks remain unrestricted, including entanglement and overlap. -/
theorem inactive_common_pointer_control :
    commonPointerLoss (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) = 0 ∧
    (∃ U, FixedPointerSBS3
      (pointerPrior (rotated (cqState (ProbDistribution.constant (0 : Fin 2))
        inactiveQuantumBlocks) U))
      (rotated (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) U)) ∧
    principalBlock (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) 1 = 0 ∧
    0 < totalCorrelation (inactiveQuantumBlocks 1) ∧
    (inactiveQuantumBlocks 0).traceRight.m * (inactiveQuantumBlocks 1).traceRight.m ≠ 0 := by
  obtain ⟨hc,hf,hs,hblock,hent,hoverlap⟩ := inactive_conditional_control
  have hl := common_loss_zero_of_local_fixed _ hf
  exact ⟨hl,(exists_basis_sbs_iff _ hs).mpr ⟨hl,hc⟩,hblock,hent,hoverlap⟩

/-- Product states have zero loss in every basis, even if that basis is not admissible. -/
theorem projectiveLoss_product (κ : MState ι) (τ : MState a)
    (U : Matrix.unitaryGroup ι ℂ) : projectiveLoss (κ.prod τ) U = 0 := by
  have hi : qMutualInfo (κ.prod τ) = 0 := (mutualInfo_zero_iff_product _).mpr (by simp)
  simp only [projectiveLoss,(product_control κ τ).1 U,hi,sub_self]

/-- A coordinate-basis obstruction can disappear in an admissible optimizing basis. -/
theorem coherent_product_basis_control :
    commonPointerLoss coherentProductTriple = 0 ∧
    conditionalTotalCorrelation coherentProductTriple = 0 ∧
    0 < dephasingGap coherentProductTriple ∧
    ¬ LocalPointerFixed coherentProductTriple ∧
    (∃ U, FixedPointerSBS3 (pointerPrior (rotated coherentProductTriple U))
      (rotated coherentProductTriple U)) := by
  obtain ⟨hc,hs,hgap,hn,_⟩ := local_fixedness_necessary_control
  have hl : commonPointerLoss coherentProductTriple = 0 := by
    obtain ⟨U,_,hU⟩ := common_loss_attained coherentProductTriple
    rw [hU,localLossSum,coherentProductTriple_fragments.1,
      coherentProductTriple_fragments.2.1,coherentProductTriple_fragments.2.2]
    simp only [coherentProduct,projectiveLoss_product,add_zero]
  exact ⟨hl,hc,hgap,hn,(exists_basis_sbs_iff _ hs).mpr ⟨hl,hc⟩⟩

theorem lastTwo_assoc_product (κ : MState (ι × a)) (τ : MState (b × c)) :
    lastTwoFragments ((κ.prod τ).assoc) = κ.traceRight.prod τ := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  change (∑ z, κ.m (s,z) (t,z) * τ.m x y) =
    (∑ z, κ.m (s,z) (t,z)) * τ.m x y
  rw [Finset.sum_mul]

/-- A Bell pair and two uncorrelated nonempty spectators. -/
def bellSpectators : MState (Fin 2 × (Fin 2 × Fin 2 × Fin 2)) :=
  (bellDensity.prod ((basisRecord 0).prod (basisRecord 0))).assoc

theorem bell_spectator_fragments :
    firstFragment bellSpectators = bellDensity ∧
    secondFragment bellSpectators = bellDensity.traceRight.prod (basisRecord 0) ∧
    thirdFragment bellSpectators = bellDensity.traceRight.prod (basisRecord 0) := by
  have hl : lastTwoFragments bellSpectators =
      bellDensity.traceRight.prod ((basisRecord 0).prod (basisRecord 0)) :=
    lastTwo_assoc_product _ _
  refine ⟨by simp [bellSpectators,firstFragment],?_,?_⟩
  · simp only [secondFragment,hl,first_reduction_product,MState.traceRight_prod_eq]
  · simp only [thirdFragment,hl,other_reduction_product,MState.traceLeft_prod_eq]

theorem bell_spectator_loss (U : Matrix.unitaryGroup (Fin 2) ℂ) :
    localLossSum bellSpectators U = Real.log 2 := by
  simp only [localLossSum,bell_spectator_fragments.1,bell_spectator_fragments.2.1,
    bell_spectator_fragments.2.2,(bell_all_bases_control.1 U).2,
    projectiveLoss_product,add_zero]

theorem bell_spectator_correlation : conditionalTotalCorrelation bellSpectators = 0 := by
  rw [conditionalTotalCorrelation,bell_spectator_fragments.1,
    bell_spectator_fragments.2.1,bell_spectator_fragments.2.2]
  simp only [bellSpectators,MState.traceRight_assoc,MState.traceRight_prod_eq,
    Sᵥₙ_of_assoc_eq,entropy_product]
  ring

/-- Zero conditional correlation alone does not give a common record basis. -/
theorem bell_spectator_positive_control :
    commonPointerLoss bellSpectators = Real.log 2 ∧
    0 < commonPointerLoss bellSpectators ∧
    conditionalTotalCorrelation bellSpectators = 0 ∧
    ¬ ∃ U, LocalPointerFixed (rotated bellSpectators U) := by
  have hl : commonPointerLoss bellSpectators = Real.log 2 := by
    obtain ⟨U,_,hU⟩ := common_loss_attained bellSpectators
    exact hU.trans (bell_spectator_loss U)
  have hp : 0 < commonPointerLoss bellSpectators := by
    rw [hl]; exact Real.log_pos (by norm_num)
  exact ⟨hl,hp,bell_spectator_correlation,fun h => hp.ne'
    ((common_loss_zero_iff _).mpr h)⟩


#check AdmissiblePointer
#check common_loss_attained
#check common_loss_zero_iff
#check exists_basis_sbs_iff

assert_pure_kernel AdmissiblePointer
assert_pure_kernel admissible_nonempty
assert_pure_kernel admissible_closed
assert_pure_kernel admissible_compact
assert_pure_kernel first_reduction_rotated
assert_pure_kernel other_reduction_rotated
assert_pure_kernel fragment_rotated
assert_pure_kernel conditionalTotalCorrelation_rotated
assert_pure_kernel original_saturation_rotated
assert_pure_kernel localLossSum
assert_pure_kernel localLossSum_nonneg
assert_pure_kernel localLossSum_continuous
assert_pure_kernel exists_common_minimum
assert_pure_kernel commonPointerLoss
assert_pure_kernel common_loss_attained
assert_pure_kernel common_loss_nonneg
assert_pure_kernel common_loss_le
assert_pure_kernel fragment_stationary
assert_pure_kernel localLossSum_eq_information_losses
assert_pure_kernel local_loss_zero_iff
assert_pure_kernel common_loss_zero_iff
assert_pure_kernel common_loss_zero_of_local_fixed
assert_pure_kernel sbs_local_fixed
assert_pure_kernel exists_basis_sbs_iff
assert_pure_kernel ghz_every_basis_obstruction
assert_pure_kernel parity_every_basis_obstruction
assert_pure_kernel mixed_common_pointer_control
assert_pure_kernel inactive_common_pointer_control
assert_pure_kernel projectiveLoss_product
assert_pure_kernel coherent_product_basis_control
assert_pure_kernel lastTwo_assoc_product
assert_pure_kernel bellSpectators
assert_pure_kernel bell_spectator_fragments
assert_pure_kernel bell_spectator_loss
assert_pure_kernel bell_spectator_correlation
assert_pure_kernel bell_spectator_positive_control
#print axioms admissible_nonempty
#print axioms common_loss_attained
#print axioms fragment_rotated
#print axioms common_loss_zero_iff
#print axioms exists_basis_sbs_iff
#print axioms ghz_every_basis_obstruction
#print axioms parity_every_basis_obstruction
#print axioms mixed_common_pointer_control
#print axioms inactive_common_pointer_control
#print axioms coherent_product_basis_control
#print axioms bell_spectator_positive_control
end PhysProof.QuantumDarwinism.SpectrumBroadcastCommonPointer
