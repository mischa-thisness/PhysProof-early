/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastConditionalIndependence
import Mathlib.Topology.Algebra.Star.Unitary

/- @dashboard
id: finite_quantum_projective_discord
label: Actual optimized projective discord
phase: 6
difficulty: hard
blocks:
blockedBy: spectrum_broadcast_conditional_independence
desc: Actual measurement information has an attained optimum over all unitary bases.
relevance: Supplies measured conditional entropy without altering the original opaque QD interface.
integrity: 100
findings: 0
contagion: 0
---
Measurements act on the first factor. Swap the state to measure the other side.
The optimization is over complete rank-one projective measurements, not arbitrary
POVMs. No converse classicality classification or common-pointer claim is made.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder Kronecker

namespace PhysProof.QuantumDarwinism.FiniteQuantumProjectiveDiscord
open SpectrumBroadcastInformationLoss SpectrumBroadcastPointerDephasing
open SpectrumBroadcastQuantumCriterion FiniteQuantumHolevoSaturation
open FiniteQuantumRecordNondisturbance
open SpectrumBroadcastDiagonalCriterion

variable {a b : Type*} [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]

/-- Apply a basis-changing unitary only to the measured factor. -/
def liftedUnitary (U : Matrix.unitaryGroup a ℂ) : Matrix.unitaryGroup (a × b) ℂ :=
  ⟨(U : Matrix a a ℂ) ⊗ₖ (1 : Matrix b b ℂ),
    Matrix.kronecker_mem_unitary U.property (by simp)⟩

/-- The actual density matrix before the coordinate projective measurement. -/
def rotated (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) : MState (a × b) :=
  ρ.U_conj (liftedUnitary U)

theorem rotated_apply (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ)
    (i j : a) (x y : b) :
    (rotated ρ U).m (i,x) (j,y) =
      ∑ k, ∑ l, U.val i k * ρ.m (k,x) (l,y) * star (U.val j l) := by
  change (((U.val ⊗ₖ (1 : Matrix b b ℂ)) * ρ.m) *
    (U.val ⊗ₖ (1 : Matrix b b ℂ)).conjTranspose) (i,x) (j,y) = _
  suffices h : (∑ l, ∑ k, U.val i k * ρ.m (k,x) (l,y) * star (U.val j l)) =
      ∑ k, ∑ l, U.val i k * ρ.m (k,x) (l,y) * star (U.val j l) by
    simpa [Matrix.mul_apply, Fintype.sum_prod_type, Matrix.kroneckerMap_apply,
      Matrix.conjTranspose_apply, Matrix.one_apply, Finset.sum_mul, apply_ite] using h
  rw [Finset.sum_comm]

theorem rotated_traceRight (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    (rotated ρ U).traceRight = ρ.traceRight.U_conj U := by
  apply MState.ext_m
  ext i j
  change (∑ x, (rotated ρ U).m (i,x) (j,x)) =
    (U.val * ρ.traceRight.m * U.val.conjTranspose) i j
  simp_rw [rotated_apply, Matrix.mul_apply, Matrix.conjTranspose_apply,
    Finset.sum_mul]
  change (∑ x, ∑ k, ∑ l, U.val i k * ρ.m (k,x) (l,x) * star (U.val j l)) =
    ∑ l, ∑ k, U.val i k * (∑ x, ρ.m (k,x) (l,x)) * star (U.val j l)
  simp_rw [Finset.mul_sum, Finset.sum_mul]
  rw [Finset.sum_comm]
  conv_rhs => rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.sum_comm]

theorem rotated_traceLeft (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    (rotated ρ U).traceLeft = ρ.traceLeft := by
  apply MState.ext_m
  ext x y
  change (∑ i, (rotated ρ U).m (i,x) (i,y)) = ∑ k, ρ.m (k,x) (k,y)
  simp_rw [rotated_apply]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.sum_comm]
  have hu (l : a) : (∑ i, star (U.val i l) * U.val i k) = if l = k then 1 else 0 := by
    have h := congrArg (fun M : Matrix a a ℂ => M l k) U.property.1
    simpa only [Matrix.mul_apply, Matrix.star_apply, Matrix.one_apply] using h
  calc
    (∑ l, ∑ i, U.val i k * ρ.m (k,x) (l,y) * star (U.val i l)) =
        ∑ l, ρ.m (k,x) (l,y) * (∑ i, star (U.val i l) * U.val i k) := by
      congr 1; ext l; rw [Finset.mul_sum]; congr 1; ext i; ring
    _ = ρ.m (k,x) (k,y) := by simp_rw [hu]; simp

theorem rotated_entropy (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    Sᵥₙ (rotated ρ U) = Sᵥₙ ρ := by
  simp [rotated, Sᵥₙ]

theorem rotated_information (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    qMutualInfo (rotated ρ U) = qMutualInfo ρ := by
  simp only [qMutualInfo,rotated_traceLeft,rotated_traceRight,rotated_entropy]
  simp [Sᵥₙ]

theorem rotated_one (ρ : MState (a × b)) : rotated ρ 1 = ρ := by
  apply MState.ext_m
  ext ⟨i,x⟩ ⟨j,y⟩
  simp [rotated_apply, Matrix.one_apply]

/-- Actual measured mutual information in a chosen complete projective basis. -/
def projectiveInformation (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) : ℝ :=
  qMutualInfo (pointerDephase (rotated ρ U))

/-- Information lost by this particular measurement; natural logarithms throughout. -/
def projectiveLoss (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) : ℝ :=
  qMutualInfo ρ - projectiveInformation ρ U

theorem projectiveInformation_born (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    projectiveInformation ρ U = Sᵥₙ ρ.traceLeft -
      ∑ k, (pointerPrior (rotated ρ U) k : ℝ) *
        Sᵥₙ (pointerConditional (rotated ρ U) k) := by
  have hm := congrArg MState.traceLeft (pointerDephase_eq_cq (rotated ρ U))
  rw [dephase_traceLeft,rotated_traceLeft] at hm
  rw [projectiveInformation,pointerDephase_eq_cq,cq_mutualInfo_eq_holevo,holevoInformation]
  change ρ.traceLeft = ensembleMean _ _ at hm
  rw [← hm]

theorem projectiveInformation_nonneg (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    0 ≤ projectiveInformation ρ U := mutualInfo_nonneg _

theorem projectiveInformation_le (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    projectiveInformation ρ U ≤ qMutualInfo ρ := by
  simpa only [projectiveInformation,rotated_information] using
    pointer_measurement_information_le (rotated ρ U)

theorem projectiveInformation_le_entropy (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    projectiveInformation ρ U ≤ Sᵥₙ ρ.traceLeft := by
  rw [projectiveInformation_born]
  exact sub_le_self _ (Finset.sum_nonneg fun k _ =>
    mul_nonneg (pointerPrior (rotated ρ U) k).2.1 (Sᵥₙ_nonneg _))

theorem projectiveLoss_bounds (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    0 ≤ projectiveLoss ρ U ∧ projectiveLoss ρ U ≤ qMutualInfo ρ := by
  constructor
  · exact sub_nonneg.mpr (projectiveInformation_le ρ U)
  · exact sub_le_self _ (projectiveInformation_nonneg ρ U)

/-- A closed subset of a finite product of compact complex disks. -/
theorem unitary_carrier_compact :
    IsCompact (Matrix.unitaryGroup a ℂ : Set (Matrix a a ℂ)) := by
  let K : Set (Matrix a a ℂ) := Set.pi Set.univ (fun _ : a =>
    Set.pi Set.univ (fun _ : a => Metric.closedBall (0 : ℂ) 1))
  have hK : IsCompact K := isCompact_univ_pi (fun _ =>
    isCompact_univ_pi (fun _ => isCompact_closedBall (0 : ℂ) 1))
  apply hK.of_isClosed_subset
    (show IsClosed (Matrix.unitaryGroup a ℂ : Set _) from isClosed_unitary)
  intro U hU i hi j hj
  simpa only [Metric.mem_closedBall, dist_zero_right] using
    entry_norm_bound_of_unitary hU i j

/-- Continuity is proved on the actual density matrix, without dividing by Born weights. -/
theorem rotated_continuous (ρ : MState (a × b)) : Continuous (rotated ρ) := by
  have hk : Continuous (fun U : Matrix.unitaryGroup a ℂ =>
      U.val ⊗ₖ (1 : Matrix b b ℂ)) := by
    apply continuous_pi; intro i
    apply continuous_pi; intro j
    change Continuous (fun U : Matrix.unitaryGroup a ℂ =>
      U.val i.1 j.1 * (1 : Matrix b b ℂ) i.2 j.2)
    exact ((continuous_apply_apply i.1 j.1).comp
      (continuous_subtype_val : Continuous (Subtype.val : Matrix.unitaryGroup a ℂ → Matrix a a ℂ))).mul
      continuous_const
  apply continuous_induced_rng.mpr
  change Continuous (fun U : Matrix.unitaryGroup a ℂ =>
    ρ.M.conj (U.val ⊗ₖ (1 : Matrix b b ℂ)))
  exact (HermitianMat.continuous_conj ρ.M).comp hk

theorem projectiveInformation_continuous (ρ : MState (a × b)) :
    Continuous (projectiveInformation ρ) := by
  have hL : Continuous (MState.traceLeft : MState (a × b) → MState b) := by
    change Continuous (fun σ : MState (a × b) =>
      (CPTPMap.traceLeft (d₁ := a) (d₂ := b)).toPTPMap σ)
    exact map_continuous _
  have hR : Continuous (MState.traceRight : MState (a × b) → MState a) := by
    change Continuous (fun σ : MState (a × b) =>
      (CPTPMap.traceRight (d₁ := a) (d₂ := b)).toPTPMap σ)
    exact map_continuous _
  have hD : Continuous (pointerDephase : MState (a × b) → MState (a × b)) := by
    change Continuous (fun σ : MState (a × b) =>
      (pointerDephasingChannel (ι := a) (d := b)).toPTPMap σ)
    exact map_continuous _
  have hI : Continuous (qMutualInfo : MState (a × b) → ℝ) :=
    ((Sᵥₙ_continuous.comp hL).add (Sᵥₙ_continuous.comp hR)).sub Sᵥₙ_continuous
  exact hI.comp (hD.comp (rotated_continuous ρ))

/-- The all-unitary measurement optimization has an actual maximizer. -/
theorem exists_optimal_basis (ρ : MState (a × b)) :
    ∃ U, ∀ V, projectiveInformation ρ V ≤ projectiveInformation ρ U := by
  letI : CompactSpace (Matrix.unitaryGroup a ℂ) :=
    isCompact_iff_compactSpace.mp unitary_carrier_compact
  obtain ⟨U, -, hU⟩ := (isCompact_univ :
    IsCompact (Set.univ : Set (Matrix.unitaryGroup a ℂ))).exists_isMaxOn
      ⟨1, Set.mem_univ _⟩ (projectiveInformation_continuous ρ).continuousOn
  exact ⟨U, fun V => hU (Set.mem_univ V)⟩

/-- Supremum of actual measured information over every complete unitary basis. -/
def projectiveClassicalCorrelation (ρ : MState (a × b)) : ℝ :=
  sSup (Set.range (projectiveInformation ρ))

/-- Optimized projective discord on the first factor; no arbitrary-POVM identification. -/
def projectiveDiscord (ρ : MState (a × b)) : ℝ :=
  qMutualInfo ρ - projectiveClassicalCorrelation ρ

theorem correlation_attained (ρ : MState (a × b)) :
    ∃ U, projectiveClassicalCorrelation ρ = projectiveInformation ρ U := by
  obtain ⟨U,hU⟩ := exists_optimal_basis ρ
  refine ⟨U,le_antisymm ?_ ?_⟩
  · exact csSup_le (Set.range_nonempty _) (by rintro _ ⟨V,rfl⟩; exact hU V)
  · exact le_csSup ⟨projectiveInformation ρ U,by rintro _ ⟨V,rfl⟩; exact hU V⟩ ⟨U,rfl⟩

theorem information_le_correlation (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    projectiveInformation ρ U ≤ projectiveClassicalCorrelation ρ := by
  change projectiveInformation ρ U ≤ sSup (Set.range (projectiveInformation ρ))
  have hb : BddAbove (Set.range (projectiveInformation ρ)) :=
    ⟨qMutualInfo ρ,by rintro _ ⟨V,rfl⟩; exact projectiveInformation_le ρ V⟩
  exact le_csSup hb (Set.mem_range_self U)

theorem correlation_bounds (ρ : MState (a × b)) :
    0 ≤ projectiveClassicalCorrelation ρ ∧
      projectiveClassicalCorrelation ρ ≤ qMutualInfo ρ ∧
      projectiveClassicalCorrelation ρ ≤ Sᵥₙ ρ.traceLeft := by
  obtain ⟨U,hU⟩ := correlation_attained ρ
  rw [hU]
  exact ⟨projectiveInformation_nonneg ρ U,projectiveInformation_le ρ U,
    projectiveInformation_le_entropy ρ U⟩

theorem discord_bounds (ρ : MState (a × b)) :
    0 ≤ projectiveDiscord ρ ∧ projectiveDiscord ρ ≤ qMutualInfo ρ :=
  ⟨sub_nonneg.mpr (correlation_bounds ρ).2.1,sub_le_self _ (correlation_bounds ρ).1⟩

theorem discord_minimum (ρ : MState (a × b)) :
    ∃ U, projectiveDiscord ρ = projectiveLoss ρ U ∧
      ∀ V, projectiveDiscord ρ ≤ projectiveLoss ρ V := by
  obtain ⟨U,hU⟩ := correlation_attained ρ
  refine ⟨U,by simp only [projectiveDiscord,projectiveLoss,hU],?_⟩
  intro V
  exact sub_le_sub_left (information_le_correlation ρ V) _

/-- Products have no correlations for any measurement to preserve or destroy. -/
theorem product_control (ρ : MState a) (σ : MState b) :
    (∀ U, projectiveInformation (ρ.prod σ) U = 0) ∧
      projectiveClassicalCorrelation (ρ.prod σ) = 0 ∧
      projectiveDiscord (ρ.prod σ) = 0 := by
  have hI : qMutualInfo (ρ.prod σ) = 0 :=
    (mutualInfo_zero_iff_product _).mpr (by simp)
  have hC : projectiveClassicalCorrelation (ρ.prod σ) = 0 :=
    le_antisymm (hI ▸ (correlation_bounds (ρ.prod σ)).2.1)
      (correlation_bounds (ρ.prod σ)).1
  exact ⟨fun U => le_antisymm (hI ▸ projectiveInformation_le (ρ.prod σ) U)
    (projectiveInformation_nonneg _ _),hC,by simp [projectiveDiscord,hI,hC]⟩

/-- An actual cq state is preserved by the coordinate measurement on its classical side. -/
theorem cq_zero_discord (p : ProbDistribution a) (τ : a → MState b) :
    projectiveClassicalCorrelation (cqState p τ) = qMutualInfo (cqState p τ) ∧
      projectiveDiscord (cqState p τ) = 0 := by
  have h : projectiveInformation (cqState p τ) 1 = qMutualInfo (cqState p τ) := by
    rw [projectiveInformation,rotated_one,pointerDephase_cq]
  have hC := le_antisymm (correlation_bounds (cqState p τ)).2.1
    (h ▸ information_le_correlation (cqState p τ) 1)
  exact ⟨hC,by simp only [projectiveDiscord,hC,sub_self]⟩

/-- Positive classical information with three genuinely mixed, active records. -/
theorem mixed_cq_control :
    projectiveClassicalCorrelation
        (cqState (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple) = Real.log 3 ∧
      projectiveDiscord
        (cqState (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple) = 0 ∧
      0 < projectiveClassicalCorrelation
        (cqState (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple) ∧
      ∀ i, (FiniteQuantumPerfectRecords.blockRecord i).m *
        (FiniteQuantumPerfectRecords.blockRecord i).m ≠
          (FiniteQuantumPerfectRecords.blockRecord i).m := by
  have h := cq_zero_discord (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple
  have he := h.1.trans mixed_records_zero_loss_control.1
  exact ⟨he,h.2,he.symm ▸ Real.log_pos (by norm_num),
    FiniteQuantumPerfectRecords.blockRecord_mixed⟩

/-- At a zero Born weight the actual block and weighted conditional entropy vanish. -/
theorem inactive_outcome (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ)
    (k : a) (hk : pointerPrior (rotated ρ U) k = 0) :
    principalBlock (rotated ρ U) k = 0 ∧
      (pointerPrior (rotated ρ U) k : ℝ) * Sᵥₙ (pointerConditional (rotated ρ U) k) = 0 :=
  ⟨principalBlock_zero _ _ hk,by simp [hk]⟩

/-- A pure conditional Bell record is constructed without division by an outcome weight. -/
def rotatedBellRecord (U : Matrix.unitaryGroup (Fin 2) ℂ) (k : Fin 2) : MState (Fin 2) :=
  (MState.pure (Ket.basis k)).U_conj (Matrix.UnitaryGroup.transpose U)

theorem rotatedBellRecord_apply (U : Matrix.unitaryGroup (Fin 2) ℂ) (k x y : Fin 2) :
    (rotatedBellRecord U k).m x y = U.val k x * star (U.val k y) := by
  change ((U.val.transpose * (MState.pure (Ket.basis k)).m) *
    U.val.transpose.conjTranspose) x y = _
  simp [Matrix.mul_apply,Matrix.conjTranspose_apply,Matrix.transpose_apply,
    MState.pure_apply,Ket.basis,Ket.apply,mul_ite,ite_mul,Finset.sum_ite_irrel]

theorem rotated_bell_apply (U : Matrix.unitaryGroup (Fin 2) ℂ) (s t x y : Fin 2) :
    (rotated bellDensity U).m (s,x) (t,y) = (1/2 : ℂ)*U.val s x*star (U.val t y) := by
  rw [rotated_apply,Finset.sum_eq_single x]
  · rw [Finset.sum_eq_single y]
    · simp only [bellDensity_matrix,and_self,ite_true]; ring
    · intro l hl hly; simp [bellDensity_matrix,hly]
    · simp
  · intro k hk hkx; simp [bellDensity_matrix,hkx]
  · simp

theorem dephase_rotated_bell (U : Matrix.unitaryGroup (Fin 2) ℂ) :
    pointerDephase (rotated bellDensity U) = cqState fairWeights (rotatedBellRecord U) := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  rw [pointerDephase_apply,rotated_bell_apply,quantum_cq_blocks,rotatedBellRecord_apply]
  have hp : (fairWeights s : ℂ) = 1/2 := by
    change ((fairWeights s : ℝ) : ℂ) = _
    rw [fairWeights_apply]; norm_num
  rw [hp]
  by_cases h : s=t
  · subst t; simp [mul_assoc]
  · simp [h]

theorem bell_projective_information (U : Matrix.unitaryGroup (Fin 2) ℂ) :
    projectiveInformation bellDensity U = Real.log 2 := by
  have he (k : Fin 2) : Sᵥₙ (rotatedBellRecord U k) = 0 := by
    simpa only [rotatedBellRecord,Sᵥₙ,MState.U_conj_spectrum_eq] using
      Sᵥₙ_of_pure_zero (Ket.basis k)
  have hm : ensembleMean fairWeights (rotatedBellRecord U) = bellDensity.traceLeft := by
    have h := congrArg MState.traceLeft (dephase_rotated_bell U)
    rw [dephase_traceLeft,rotated_traceLeft] at h
    exact h.symm
  rw [projectiveInformation,dephase_rotated_bell,cq_mutualInfo_eq_holevo,
    holevoInformation,hm]
  simp only [he,mul_zero,Finset.sum_const_zero,sub_zero]
  rw [bellDensity,Sᵥₙ_of_partial_eq,traceRight_pure_MES,
    MState.uniform,Sᵥₙ_ofClassical,Hₛ_uniform]
  norm_num

/-- Every complete projective basis loses log 2 of the actual Bell mutual information. -/
theorem bell_all_bases_control :
    (∀ U, projectiveInformation bellDensity U = Real.log 2 ∧
      projectiveLoss bellDensity U = Real.log 2) ∧
      projectiveClassicalCorrelation bellDensity = Real.log 2 ∧
      projectiveDiscord bellDensity = Real.log 2 ∧ 0 < projectiveDiscord bellDensity := by
  obtain ⟨U,hU⟩ := correlation_attained bellDensity
  have hC := hU.trans (bell_projective_information U)
  have hD : projectiveDiscord bellDensity = Real.log 2 := by
    rw [projectiveDiscord,hC,bell_exact_mutualInfo_control]; ring
  refine ⟨fun V => ⟨bell_projective_information V,?_⟩,hC,hD,?_⟩
  · rw [projectiveLoss,bell_exact_mutualInfo_control,bell_projective_information]; ring
  · rw [hD]; exact Real.log_pos (by norm_num)

/-- Two distinct nonorthogonal pure system states paired with classical environment labels. -/
def orientationRecords : Fin 2 → MState (Fin 2) :=
  ![basisRecord 0,MState.pure coherentPointerKet]

/-- The system is first, and the environment is the classical second factor. -/
def orientationState : MState (Fin 2 × Fin 2) :=
  (cqState fairWeights orientationRecords).SWAP

theorem orientation_records_entropy (k : Fin 2) : Sᵥₙ (orientationRecords k) = 0 := by
  fin_cases k <;> simp [orientationRecords,basisRecord_pure,Sᵥₙ_of_pure_zero]

theorem orientation_information :
    qMutualInfo orientationState = Sᵥₙ orientationState.traceRight ∧
      0 < qMutualInfo orientationState := by
  have hi : qMutualInfo orientationState = qMutualInfo (cqState fairWeights orientationRecords) :=
    qMutualInfo_symm _
  have he : qMutualInfo orientationState = Sᵥₙ orientationState.traceRight := by
    rw [hi,cq_mutualInfo_eq_holevo,holevoInformation]
    simp only [orientation_records_entropy,mul_zero,Finset.sum_const_zero,sub_zero]
    rfl
  refine ⟨he,lt_of_le_of_ne (mutualInfo_nonneg _) ?_⟩
  intro hz
  rw [hi] at hz
  have h0 := cq_mutualInfo_zero_active fairWeights orientationRecords hz.symm 0 (by
    intro h; have hh := congrArg (fun p : Prob => (p : ℝ)) h
    norm_num [fairWeights_apply] at hh)
  have h1 := cq_mutualInfo_zero_active fairWeights orientationRecords hz.symm 1 (by
    intro h; have hh := congrArg (fun p : Prob => (p : ℝ)) h
    norm_num [fairWeights_apply] at hh)
  have hh := congrArg (fun σ : MState (Fin 2) => σ.m 1 1) (h0.trans h1.symm)
  simp only [orientationRecords, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
    basisRecord, SpectrumBroadcastIndependenceBoundary.classical_apply] at hh
  norm_num [ProbDistribution.constant, MState.pure_apply, coherentPointerKet, Ket.apply] at hh

theorem orientation_offdiagonal : orientationState.m (0,1) (1,1) = (6/25 : ℂ) := by
  change (cqState fairWeights orientationRecords).m (1,0) (1,1) = _
  rw [quantum_cq_blocks]
  have hp : (fairWeights (1 : Fin 2) : ℂ) = 1/2 := by
    change ((fairWeights 1 : ℝ) : ℂ) = _
    rw [fairWeights_apply]; norm_num
  norm_num [hp,orientationRecords,MState.pure_apply,coherentPointerKet,Ket.apply,map_ofNat]

/-- Environment zero discord does not assert invariance in the chosen system basis. -/
theorem orientation_control :
    projectiveDiscord orientationState.SWAP = 0 ∧
      qMutualInfo orientationState = Sᵥₙ orientationState.traceRight ∧
      0 < qMutualInfo orientationState ∧ pointerDephase orientationState ≠ orientationState := by
  refine ⟨?_,orientation_information.1,orientation_information.2,?_⟩
  · simpa only [orientationState,MState.SWAP_SWAP] using
      (cq_zero_discord fairWeights orientationRecords).2
  · intro h
    have hh := congrArg (fun σ : MState (Fin 2 × Fin 2) => σ.m (0,1) (1,1)) h
    rw [pointerDephase_apply,orientation_offdiagonal] at hh
    norm_num at hh

/-- An actually inactive entangled record remains unrestricted, with zero realized block. -/
theorem inactive_control :
    projectiveDiscord (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) = 0 ∧
      principalBlock (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) 1 = 0 ∧
      0 < totalCorrelation (inactiveQuantumBlocks 1) :=
  ⟨(cq_zero_discord _ _).2,SpectrumBroadcastPointerDephasing.inactive_control.1,
    SpectrumBroadcastPointerDephasing.inactive_control.2.1⟩

#check projectiveInformation_born
#check correlation_attained
#check discord_minimum
assert_pure_kernel liftedUnitary
assert_pure_kernel rotated
assert_pure_kernel rotated_apply
assert_pure_kernel rotated_traceRight
assert_pure_kernel rotated_traceLeft
assert_pure_kernel rotated_entropy
assert_pure_kernel rotated_information
assert_pure_kernel rotated_one
assert_pure_kernel projectiveInformation
assert_pure_kernel projectiveLoss
assert_pure_kernel projectiveInformation_born
assert_pure_kernel projectiveInformation_nonneg
assert_pure_kernel projectiveInformation_le
assert_pure_kernel projectiveInformation_le_entropy
assert_pure_kernel projectiveLoss_bounds
assert_pure_kernel unitary_carrier_compact
assert_pure_kernel rotated_continuous
assert_pure_kernel projectiveInformation_continuous
assert_pure_kernel exists_optimal_basis
assert_pure_kernel projectiveClassicalCorrelation
assert_pure_kernel projectiveDiscord
assert_pure_kernel correlation_attained
assert_pure_kernel information_le_correlation
assert_pure_kernel correlation_bounds
assert_pure_kernel discord_bounds
assert_pure_kernel discord_minimum
assert_pure_kernel product_control
assert_pure_kernel cq_zero_discord
assert_pure_kernel mixed_cq_control
assert_pure_kernel inactive_outcome
assert_pure_kernel rotatedBellRecord
assert_pure_kernel rotatedBellRecord_apply
assert_pure_kernel rotated_bell_apply
assert_pure_kernel dephase_rotated_bell
assert_pure_kernel bell_projective_information
assert_pure_kernel bell_all_bases_control
assert_pure_kernel orientationRecords
assert_pure_kernel orientationState
assert_pure_kernel orientation_records_entropy
assert_pure_kernel orientation_information
assert_pure_kernel orientation_offdiagonal
assert_pure_kernel orientation_control
assert_pure_kernel inactive_control
#print axioms rotated_information
#print axioms projectiveInformation_born
#print axioms correlation_attained
#print axioms discord_minimum
#print axioms product_control
#print axioms mixed_cq_control
#print axioms bell_all_bases_control
#print axioms orientation_control
#print axioms inactive_control
end PhysProof.QuantumDarwinism.FiniteQuantumProjectiveDiscord
