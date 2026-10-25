/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastPointerDephasing

/- @dashboard
id: spectrum_broadcast_information_loss
label: Actual quantum information loss
phase: 6
difficulty: hard
blocks:
blockedBy: spectrum_broadcast_pointer_dephasing
desc: Actual pointer measurement information loss and its global coherence boundary.
relevance: Distinguishes whole-environment information from saturated individual records.
ref: Strong subadditivity and finite projective measurement
integrity: 100
findings: 0
contagion: 0
---
The pointer basis is fixed. Actual mutual-information loss is not identified
with optimized discord, and local losses are not substituted for global loss.
The original opaque QD assertion and its oracle interfaces remain unchanged.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastInformationLoss
open SpectrumBroadcastPointerDephasing SpectrumBroadcastQuantumCriterion
open FiniteQuantumRecordNondisturbance FiniteQuantumHolevoSaturation
open SpectrumBroadcastQuantumApproximation SpectrumBroadcastDiagonalCriterion

variable {ι d a b c : Type*} [Fintype ι] [DecidableEq ι]
  [Fintype d] [DecidableEq d] [Fintype a] [DecidableEq a]
  [Fintype b] [DecidableEq b] [Fintype c] [DecidableEq c]

assert_pure_kernel Sᵥₙ_strong_subadditivity
assert_pure_kernel qMutualInfo_strong_subadditivity

theorem entropy_product (ρ : MState a) (σ : MState b) :
    Sᵥₙ (ρ.prod σ) = Sᵥₙ ρ + Sᵥₙ σ := by
  have h := (mutualInfo_zero_iff_product (ρ.prod σ)).mpr (by simp)
  simp only [qMutualInfo, MState.traceRight_prod_eq, MState.traceLeft_prod_eq] at h
  linarith

theorem dephase_traceLeft (ρ : MState (ι × d)) :
    (pointerDephase ρ).traceLeft = ρ.traceLeft := by
  apply MState.ext_m
  ext x y
  change (∑ s, (pointerDephase ρ).m (s,x) (s,y)) = ∑ s, ρ.m (s,x) (s,y)
  simp [pointerDephase_apply]

theorem dephase_traceRight (ρ : MState (ι × d)) :
    (pointerDephase ρ).traceRight = MState.ofClassical (pointerPrior ρ) := by
  rw [pointerDephase_eq_cq, cq_pointer_marginal]

/-- Entropy cost on the actual pointer marginal, in the same fixed basis. -/
def pointerMarginalCost (ρ : MState (ι × d)) : ℝ :=
  Hₛ (pointerPrior ρ) - Sᵥₙ ρ.traceRight

/-- Information lost between the pointer and the entire environment. -/
def informationLoss (ρ : MState (ι × d)) : ℝ :=
  qMutualInfo ρ - qMutualInfo (pointerDephase ρ)

theorem informationLoss_identity (ρ : MState (ι × d)) :
    informationLoss ρ = dephasingGap ρ - pointerMarginalCost ρ := by
  simp only [informationLoss, qMutualInfo, dephase_traceLeft, dephase_traceRight,
    Sᵥₙ_ofClassical, dephasingGap, pointerMarginalCost]
  ring

/-- A permutation implementing coherent copying into an initially pure ancilla. -/
def copyEquiv (i0 : ι) : ((ι × d) × ι) ≃ (d × (ι × ι)) where
  toFun z := (z.1.2, (z.1.1, Equiv.swap i0 z.1.1 z.2))
  invFun z := ((z.2.1,z.1), Equiv.swap i0 z.2.1 z.2.2)
  left_inv z := by rcases z with ⟨⟨s,x⟩,t⟩; simp
  right_inv z := by rcases z with ⟨x,s,t⟩; simp

def copiedState (i0 : ι) (ρ : MState (ι × d)) : MState (d × (ι × ι)) :=
  (ρ.prod (MState.pure (Ket.basis i0))).relabel (copyEquiv i0).symm

theorem copiedState_apply (i0 : ι) (ρ : MState (ι × d)) (x y : d) (s t u v : ι) :
    (copiedState i0 ρ).m (x,s,u) (y,t,v) =
      if u=s ∧ v=t then ρ.m (s,x) (t,y) else 0 := by
  change (ρ.prod (MState.pure (Ket.basis i0))).m
    ((s,x),Equiv.swap i0 s u) ((t,y),Equiv.swap i0 t v) = _
  rw [SpectrumBroadcastIndependenceBoundary.prod_apply, MState.pure_apply]
  simp only [Ket.basis, Ket.apply]
  have hs : i0 = Equiv.swap i0 s u ↔ u=s := by
    rw [eq_comm, Equiv.swap_apply_eq_iff, Equiv.swap_apply_left]
  have ht : i0 = Equiv.swap i0 t v ↔ v=t := by
    rw [eq_comm, Equiv.swap_apply_eq_iff, Equiv.swap_apply_left]
  by_cases hu : u=s <;> by_cases hv : v=t <;> simp [hs, ht, hu, hv]

theorem copiedState_retained (i0 : ι) (ρ : MState (ι × d)) :
    (copiedState i0 ρ).assoc'.traceRight = (pointerDephase ρ).SWAP := by
  apply MState.ext_m
  ext ⟨x,s⟩ ⟨y,t⟩
  change (∑ u, (copiedState i0 ρ).m (x,s,u) (y,t,u)) =
    (pointerDephase ρ).m (s,x) (t,y)
  simp_rw [copiedState_apply]
  rw [Finset.sum_eq_single s]
  · simp [pointerDephase_apply]
  · intro u _ hu; simp [hu]
  · simp

theorem copiedState_environment (i0 : ι) (ρ : MState (ι × d)) :
    (copiedState i0 ρ).traceRight = ρ.traceLeft := by
  apply MState.ext_m
  ext x y
  change (∑ z : ι × ι, (copiedState i0 ρ).m (x,z) (y,z)) =
    ∑ s, ρ.m (s,x) (s,y)
  rw [Fintype.sum_prod_type]
  simp_rw [copiedState_apply]
  simp

def marginalCopyEquiv (i0 : ι) : (ι × ι) ≃ (ι × ι) where
  toFun z := (z.1, Equiv.swap i0 z.1 z.2)
  invFun z := (z.1, Equiv.swap i0 z.1 z.2)
  left_inv z := by rcases z with ⟨s,t⟩; simp
  right_inv z := by rcases z with ⟨s,t⟩; simp

theorem marginalCopy_apply (i0 : ι) (σ : MState ι) (s t u v : ι) :
    ((σ.prod (MState.pure (Ket.basis i0))).relabel (marginalCopyEquiv i0)).m
      (s,u) (t,v) = if u=s ∧ v=t then σ.m s t else 0 := by
  change (σ.prod (MState.pure (Ket.basis i0))).m
    (s,Equiv.swap i0 s u) (t,Equiv.swap i0 t v) = _
  rw [SpectrumBroadcastIndependenceBoundary.prod_apply, MState.pure_apply]
  simp only [Ket.basis, Ket.apply]
  have hs : i0 = Equiv.swap i0 s u ↔ u=s := by
    rw [eq_comm, Equiv.swap_apply_eq_iff, Equiv.swap_apply_left]
  have ht : i0 = Equiv.swap i0 t v ↔ v=t := by
    rw [eq_comm, Equiv.swap_apply_eq_iff, Equiv.swap_apply_left]
  by_cases hu : u=s <;> by_cases hv : v=t <;> simp [hs, ht, hu, hv]

theorem copiedState_pointer (i0 : ι) (ρ : MState (ι × d)) :
    (copiedState i0 ρ).traceLeft =
      (ρ.traceRight.prod (MState.pure (Ket.basis i0))).relabel (marginalCopyEquiv i0) := by
  apply MState.ext_m
  ext ⟨s,u⟩ ⟨t,v⟩
  change (∑ x, (copiedState i0 ρ).m (x,s,u) (x,t,v)) = _
  rw [marginalCopy_apply]
  simp_rw [copiedState_apply]
  rw [Finset.sum_ite_irrel, Finset.sum_const_zero]
  rfl

theorem copiedState_information (i0 : ι) (ρ : MState (ι × d)) :
    qMutualInfo (copiedState i0 ρ) = qMutualInfo ρ := by
  simp only [qMutualInfo, copiedState_pointer, copiedState_environment,
    Sᵥₙ_relabel, entropy_product, Sᵥₙ_of_pure_zero, add_zero]
  rw [copiedState, Sᵥₙ_relabel, entropy_product, Sᵥₙ_of_pure_zero]
  ring

/-- Measurement data processing is earned by an explicit dilation and proved SSA. -/
theorem pointer_measurement_information_le (ρ : MState (ι × d)) :
    qMutualInfo (pointerDephase ρ) ≤ qMutualInfo ρ := by
  let i0 : ι := Classical.choice (nonempty_prod.mp ρ.nonempty).1
  have h := qMutualInfo_strong_subadditivity (copiedState i0 ρ)
  rwa [copiedState_information, copiedState_retained, qMutualInfo_symm] at h

theorem informationLoss_nonneg (ρ : MState (ι × d)) : 0 ≤ informationLoss ρ :=
  sub_nonneg.mpr (pointer_measurement_information_le ρ)

theorem pointerPrior_diagonal (ρ : MState (ι × d)) (i : ι) :
    ρ.traceRight.m i i = (pointerPrior ρ i : ℂ) := by
  have h := congrArg (fun σ : MState ι => σ.m i i) (dephase_traceRight ρ)
  have he : (pointerDephase ρ).traceRight.m i i = ρ.traceRight.m i i := by
    change (∑ x, (pointerDephase ρ).m (i,x) (i,x)) = ∑ x, ρ.m (i,x) (i,x)
    simp [pointerDephase_apply]
  rw [he] at h
  simpa [SpectrumBroadcastIndependenceBoundary.classical_apply] using h

theorem pointerMarginalCost_nonneg (ρ : MState (ι × d)) : 0 ≤ pointerMarginalCost ρ :=
  sub_nonneg.mpr (entropy_le_diagonal ρ.traceRight (pointerPrior ρ) (pointerPrior_diagonal ρ))

theorem pointerMarginalCost_zero_iff (ρ : MState (ι × d)) :
    pointerMarginalCost ρ = 0 ↔ (pointerDephase ρ).traceRight = ρ.traceRight := by
  rw [pointerMarginalCost, sub_eq_zero, eq_comm, entropy_eq_diagonal_iff
    ρ.traceRight (pointerPrior ρ) (pointerPrior_diagonal ρ), dephase_traceRight, eq_comm]

theorem informationLoss_le_gap (ρ : MState (ι × d)) :
    informationLoss ρ ≤ dephasingGap ρ := by
  rw [informationLoss_identity]
  exact sub_le_self _ (pointerMarginalCost_nonneg ρ)

theorem informationLoss_of_stationary_pointer (ρ : MState (ι × d))
    (h : (pointerDephase ρ).traceRight = ρ.traceRight) :
    informationLoss ρ = dephasingGap ρ := by
  rw [informationLoss_identity, (pointerMarginalCost_zero_iff ρ).mpr h, sub_zero]

theorem zero_loss_iff_of_stationary_pointer (ρ : MState (ι × d))
    (h : (pointerDephase ρ).traceRight = ρ.traceRight) :
    informationLoss ρ = 0 ↔ ρ = pointerDephase ρ := by
  rw [informationLoss_of_stationary_pointer ρ h, dephasingGap_zero_iff]

theorem traceDistance_le_information_loss (ρ : MState (ι × d))
    (h : (pointerDephase ρ).traceRight = ρ.traceRight) :
    TrDistance ρ (pointerDephase ρ) ≤ Real.sqrt (informationLoss ρ) := by
  rw [informationLoss_of_stationary_pointer ρ h]
  exact traceDistance_dephase_le ρ

/-- One genuinely saturated local record already saturates global cq information. -/
theorem cq_global_information_of_local (p : ProbDistribution ι)
    (τ : ι → MState (a × b × c)) (h : LocalInformationSaturation p τ) :
    qMutualInfo (cqState p τ) = Hₛ p := by
  apply le_antisymm (cq_mutualInfo_le_pointerEntropy p τ)
  have hssa := qMutualInfo_strong_subadditivity (cqState p τ)
  rwa [cq_first_fragment, h.1] at hssa

theorem dephased_global_information (ρ : MState (ι × (a × b × c)))
    (h : LocalInformationSaturation (pointerPrior ρ) (pointerConditional ρ)) :
    qMutualInfo (pointerDephase ρ) = Hₛ (pointerPrior ρ) := by
  rw [pointerDephase_eq_cq]
  exact cq_global_information_of_local _ _ h

/-- The global information excess is the coherence cost only when the pointer marginal
    is stationary and the actual dephased records saturate the pointer entropy. -/
theorem gap_eq_global_information_excess (ρ : MState (ι × (a × b × c)))
    (hp : (pointerDephase ρ).traceRight = ρ.traceRight)
    (hl : LocalInformationSaturation (pointerPrior ρ) (pointerConditional ρ)) :
    dephasingGap ρ = qMutualInfo ρ - Sᵥₙ ρ.traceRight := by
  rw [← informationLoss_of_stationary_pointer ρ hp, informationLoss,
    dephased_global_information ρ hl]
  have h := (pointerMarginalCost_zero_iff ρ).mpr hp
  exact congrArg (fun x => qMutualInfo ρ - x) (sub_eq_zero.mp h)

theorem global_information_sbs_criterion (ρ : MState (ι × (a × b × c)))
    (hp : (pointerDephase ρ).traceRight = ρ.traceRight)
    (hl : LocalInformationSaturation (pointerPrior ρ) (pointerConditional ρ)) :
    FixedPointerSBS3 (pointerPrior ρ) ρ ↔
      qMutualInfo ρ = Sᵥₙ ρ.traceRight ∧
      quantumConditionalCorrelation (pointerPrior ρ) (pointerConditional ρ) = 0 := by
  rw [arbitrary_state_sbs_iff, gap_eq_global_information_excess ρ hp hl, sub_eq_zero]
  tauto

theorem global_information_sbs_approximation (ρ : MState (ι × (a × b × c)))
    (hp : (pointerDephase ρ).traceRight = ρ.traceRight)
    (hl : LocalInformationSaturation (pointerPrior ρ) (pointerConditional ρ)) :
    FixedPointerSBS3 (pointerPrior ρ)
        (quantumProductReference (pointerPrior ρ) (pointerConditional ρ)) ∧
      TrDistance ρ (quantumProductReference (pointerPrior ρ) (pointerConditional ρ)) ≤
        Real.sqrt (qMutualInfo ρ - Sᵥₙ ρ.traceRight) +
        Real.sqrt (quantumConditionalCorrelation (pointerPrior ρ) (pointerConditional ρ)) := by
  simpa only [gap_eq_global_information_excess ρ hp hl] using
    arbitrary_state_sbs_approximation ρ hl

assert_pure_kernel informationLoss_identity
assert_pure_kernel pointer_measurement_information_le
assert_pure_kernel pointerMarginalCost_zero_iff
assert_pure_kernel global_information_sbs_criterion
assert_pure_kernel global_information_sbs_approximation
#print axioms pointer_measurement_information_le
#print axioms global_information_sbs_approximation

end PhysProof.QuantumDarwinism.SpectrumBroadcastInformationLoss
