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
open SpectrumBroadcastQuantumCriterion FiniteQuantumHolevoSaturation FiniteQuantumRecordNondisturbance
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
  simp [Matrix.mul_apply, Fintype.sum_prod_type, Matrix.kroneckerMap_apply,
    Matrix.conjTranspose_apply, Matrix.one_apply, Finset.sum_mul, apply_ite]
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
    exact (((continuous_apply j.1).comp (continuous_apply i.1)).comp
      continuous_subtype_val).mul continuous_const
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
  apply le_csSup ?_ ⟨U,rfl⟩
  exact ⟨qMutualInfo ρ,by rintro _ ⟨V,rfl⟩; exact projectiveInformation_le ρ V⟩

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

#check projectiveInformation_born
#check discord_minimum
assert_pure_kernel rotated_traceLeft
assert_pure_kernel rotated_traceRight
assert_pure_kernel projectiveInformation_born
assert_pure_kernel correlation_attained
assert_pure_kernel discord_minimum
#print axioms projectiveInformation_born
#print axioms discord_minimum
end PhysProof.QuantumDarwinism.FiniteQuantumProjectiveDiscord
