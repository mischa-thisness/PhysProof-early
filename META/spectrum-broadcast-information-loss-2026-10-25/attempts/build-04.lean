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
  dsimp only at h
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

/-- Three actual single-fragment reductions, allowing unequal fragment dimensions. -/
def firstFragment (ρ : MState (ι × (a × b × c))) : MState (ι × a) :=
  ρ.assoc'.traceRight

def lastTwoFragments (ρ : MState (ι × (a × b × c))) : MState (ι × (b × c)) :=
  (ρ.relabel ((Equiv.refl ι).prodCongr (Equiv.prodComm (b × c) a))).assoc'.traceRight

def secondFragment (ρ : MState (ι × (a × b × c))) : MState (ι × b) :=
  (lastTwoFragments ρ).assoc'.traceRight

def thirdFragment (ρ : MState (ι × (a × b × c))) : MState (ι × c) :=
  ((lastTwoFragments ρ).relabel ((Equiv.refl ι).prodCongr
    (Equiv.prodComm c b))).assoc'.traceRight

theorem coherent_local_preservation :
    firstFragment coherentDensity = firstFragment (pointerDephase coherentDensity) ∧
    secondFragment coherentDensity = secondFragment (pointerDephase coherentDensity) ∧
    thirdFragment coherentDensity = thirdFragment (pointerDephase coherentDensity) := by
  refine ⟨?_,?_,?_⟩
  · apply MState.ext_m
    ext ⟨s,x⟩ ⟨t,y⟩
    change (∑ z : Fin 2 × Fin 2, coherentDensity.m (s,x,z) (t,y,z)) =
      ∑ z : Fin 2 × Fin 2, (pointerDephase coherentDensity).m (s,x,z) (t,y,z)
    fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
      norm_num [Fintype.sum_prod_type, Fin.sum_univ_two,
        coherentDensity_apply, pointerDephase_apply]
  · apply MState.ext_m
    ext ⟨s,x⟩ ⟨t,y⟩
    change (∑ v : Fin 2, ∑ u : Fin 2, coherentDensity.m (s,u,x,v) (t,u,y,v)) =
      ∑ v : Fin 2, ∑ u : Fin 2, (pointerDephase coherentDensity).m (s,u,x,v) (t,u,y,v)
    fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
      norm_num [Fin.sum_univ_two, coherentDensity_apply, pointerDephase_apply]
  · apply MState.ext_m
    ext ⟨s,x⟩ ⟨t,y⟩
    change (∑ v : Fin 2, ∑ u : Fin 2, coherentDensity.m (s,u,v,x) (t,u,v,y)) =
      ∑ v : Fin 2, ∑ u : Fin 2, (pointerDephase coherentDensity).m (s,u,v,x) (t,u,v,y)
    fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
      norm_num [Fin.sum_univ_two, coherentDensity_apply, pointerDephase_apply]

theorem coherent_local_states :
    firstFragment coherentDensity = cqState coherentPrior basisRecord ∧
    secondFragment coherentDensity = cqState coherentPrior basisRecord ∧
    thirdFragment coherentDensity = cqState coherentPrior basisRecord := by
  rw [coherent_local_preservation.1, coherent_local_preservation.2.1,
    coherent_local_preservation.2.2, coherent_dephase]
  simp only [firstFragment, secondFragment, thirdFragment, lastTwoFragments,
    cq_first_fragment, cq_second_fragment, coherentRecords,
    MState.traceRight_prod_eq, MState.traceLeft_prod_eq]
  simp

theorem coherent_pointer_state : coherentDensity.traceRight =
    MState.ofClassical coherentPrior := by
  apply MState.ext_m
  ext s t
  change (∑ z : Fin 2 × Fin 2 × Fin 2, coherentDensity.m (s,z) (t,z)) = _
  fin_cases s <;> fin_cases t <;>
    norm_num [Fintype.sum_prod_type, Fin.sum_univ_two, coherentDensity_apply,
      SpectrumBroadcastIndependenceBoundary.classical_apply,
      coherentPrior, ProbDistribution.coin]

theorem coherent_pointer_stationary :
    (pointerDephase coherentDensity).traceRight = coherentDensity.traceRight := by
  rw [dephase_traceRight, coherent_prior, coherent_pointer_state]

theorem coherent_local_information :
    qMutualInfo (firstFragment coherentDensity) = Hₛ coherentPrior ∧
    qMutualInfo (secondFragment coherentDensity) = Hₛ coherentPrior ∧
    qMutualInfo (thirdFragment coherentDensity) = Hₛ coherentPrior := by
  rw [coherent_local_states.1, coherent_local_states.2.1, coherent_local_states.2.2]
  have h : qMutualInfo (cqState coherentPrior basisRecord) = Hₛ coherentPrior :=
    (cq_mutualInfo_eq_pointerEntropy_iff _ _).mpr (fun i j hij _ _ =>
      basisRecord_orthogonal i j hij)
  exact ⟨h,h,h⟩

theorem coherent_local_losses :
    informationLoss (firstFragment coherentDensity) = 0 ∧
    informationLoss (secondFragment coherentDensity) = 0 ∧
    informationLoss (thirdFragment coherentDensity) = 0 := by
  rw [coherent_local_states.1, coherent_local_states.2.1, coherent_local_states.2.2]
  simp [informationLoss, pointerDephase_cq]

theorem coherent_global_information :
    qMutualInfo coherentDensity = 2 * Hₛ coherentPrior ∧
    informationLoss coherentDensity = Hₛ coherentPrior := by
  have hl := informationLoss_of_stationary_pointer coherentDensity coherent_pointer_stationary
  have hg : dephasingGap coherentDensity = Hₛ coherentPrior := by
    simpa [coherentPrior, Hₛ_coin] using coherent_gap
  have hd : qMutualInfo (pointerDephase coherentDensity) = Hₛ coherentPrior := by
    rw [coherent_dephase]
    exact cq_global_information_of_local _ _ coherent_control.2.2.2.2.1
  rw [hg] at hl
  refine ⟨?_,hl⟩
  rw [informationLoss, hd] at hl
  linarith

/-- Actual local saturation and zero local loss miss global coherent information.
    This is a fixed-pointer finite-state countercontrol, not a refutation of an opaque axiom. -/
theorem local_conditions_miss_global_coherence :
    qMutualInfo (firstFragment coherentDensity) = Sᵥₙ coherentDensity.traceRight ∧
    qMutualInfo (secondFragment coherentDensity) = Sᵥₙ coherentDensity.traceRight ∧
    qMutualInfo (thirdFragment coherentDensity) = Sᵥₙ coherentDensity.traceRight ∧
    informationLoss (firstFragment coherentDensity) = 0 ∧
    informationLoss (secondFragment coherentDensity) = 0 ∧
    informationLoss (thirdFragment coherentDensity) = 0 ∧
    quantumConditionalCorrelation coherentPrior coherentRecords = 0 ∧
    0 < informationLoss coherentDensity ∧
    ¬ FixedPointerSBS3 coherentPrior coherentDensity := by
  rw [coherent_pointer_state, Sᵥₙ_ofClassical]
  have hp : 0 < informationLoss coherentDensity := by
    rw [informationLoss_of_stationary_pointer _ coherent_pointer_stationary]
    exact coherent_control.1
  exact ⟨coherent_local_information.1,coherent_local_information.2.1,
    coherent_local_information.2.2,coherent_local_losses.1,coherent_local_losses.2.1,
    coherent_local_losses.2.2,coherent_control.2.2.2.2.2.1,hp,
    coherent_control.2.2.2.2.2.2⟩

def coherentPointerKet : Ket (Fin 2) where
  vec i := if i=0 then (3/5 : ℂ) else 4/5
  normalized' := by
    norm_num [Fin.sum_univ_two, ← Complex.normSq_eq_norm_sq,
      Complex.normSq_div, Complex.normSq_ofReal]

def coherentProduct : MState (Fin 2 × Fin 2) :=
  (MState.pure coherentPointerKet).prod (basisRecord 0)

theorem coherent_product_dephase : pointerDephase coherentProduct =
    (MState.ofClassical coherentPrior).prod (basisRecord 0) := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  rw [pointerDephase_apply]
  simp only [coherentProduct, SpectrumBroadcastIndependenceBoundary.prod_apply,
    MState.pure_apply, coherentPointerKet, Ket.apply,
    SpectrumBroadcastIndependenceBoundary.classical_apply]
  fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
    norm_num [coherentPrior, ProbDistribution.coin, basisRecord,
      SpectrumBroadcastIndependenceBoundary.classical_apply, ProbDistribution.constant, map_ofNat]

theorem coherent_product_gap : dephasingGap coherentProduct =
    Real.binEntropy (9/25) := by
  rw [dephasingGap, coherent_product_dephase]
  simp only [coherentProduct, entropy_product, Sᵥₙ_ofClassical, Sᵥₙ_of_pure_zero,
    zero_add, add_sub_cancel_right]
  exact Hₛ_coin _

theorem coherent_product_loss : informationLoss coherentProduct = 0 := by
  have h₁ : qMutualInfo coherentProduct = 0 :=
    (mutualInfo_zero_iff_product _).mpr (by simp [coherentProduct])
  have h₂ : qMutualInfo (pointerDephase coherentProduct) = 0 := by
    rw [coherent_product_dephase]
    apply (mutualInfo_zero_iff_product _).mpr
    simp
  rw [informationLoss, h₁, h₂, sub_self]

/-- Zero information loss alone does not imply a stationary state or small coherence cost. -/
theorem marginal_coherence_cancellation_control :
    informationLoss coherentProduct = 0 ∧
    0 < dephasingGap coherentProduct ∧
    pointerMarginalCost coherentProduct = dephasingGap coherentProduct ∧
    0 < pointerMarginalCost coherentProduct ∧
    (pointerDephase coherentProduct).traceRight ≠ coherentProduct.traceRight ∧
    coherentProduct ≠ pointerDephase coherentProduct := by
  have hp : 0 < dephasingGap coherentProduct := by
    rw [coherent_product_gap]
    exact Real.binEntropy_pos (by norm_num) (by norm_num)
  have he : pointerMarginalCost coherentProduct = dephasingGap coherentProduct := by
    have h := informationLoss_identity coherentProduct
    rw [coherent_product_loss] at h
    linarith
  refine ⟨coherent_product_loss,hp,he,he.symm ▸ hp,?_,?_⟩
  · intro h
    have hz := (pointerMarginalCost_zero_iff _).mpr h
    rw [he] at hz
    exact hp.ne' hz
  · intro h
    exact hp.ne' ((dephasingGap_zero_iff _).mpr h)

/-- Three active mixed records give the positive fixed-state boundary with log 3 information. -/
theorem mixed_records_zero_loss_control :
    qMutualInfo (cqState (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple) =
      Real.log 3 ∧
    informationLoss (cqState (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple) =
      0 ∧
    FixedPointerSBS3 (ProbDistribution.uniform : ProbDistribution (Fin 3))
      (cqState ProbDistribution.uniform mixedTriple) ∧
    ∀ i, (FiniteQuantumPerfectRecords.blockRecord i).m *
      (FiniteQuantumPerfectRecords.blockRecord i).m ≠
        (FiniteQuantumPerfectRecords.blockRecord i).m := by
  refine ⟨?_,?_,three_mixed_sbs_control.1,FiniteQuantumPerfectRecords.blockRecord_mixed⟩
  · have h := cq_global_information_of_local
      (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple
      three_mixed_saturation_control.2.2.1
    simpa only [Hₛ_uniform, Finset.card_univ, Fintype.card_fin] using h
  · simp [informationLoss, pointerDephase_cq]

/-- The inactive entangled record remains unrestricted at the deterministic-pointer boundary. -/
theorem inactive_zero_loss_control :
    qMutualInfo (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) = 0 ∧
    informationLoss (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) = 0 ∧
    pointerMarginalCost (cqState (ProbDistribution.constant (0 : Fin 2))
      inactiveQuantumBlocks) = 0 ∧
    0 < totalCorrelation (inactiveQuantumBlocks 1) ∧
    (inactiveQuantumBlocks 0).traceRight.m * (inactiveQuantumBlocks 1).traceRight.m ≠ 0 := by
  refine ⟨(constant_prior_saturation _ _).1,?_,?_,
    inactive_entanglement_saturation_control.2.2⟩
  · simp [informationLoss, pointerDephase_cq]
  · apply (pointerMarginalCost_zero_iff _).mpr
    rw [pointerDephase_cq]


#check copiedState
#check global_information_sbs_criterion
#check global_information_sbs_approximation
assert_pure_kernel entropy_product
assert_pure_kernel dephase_traceLeft
assert_pure_kernel dephase_traceRight
assert_pure_kernel pointerMarginalCost
assert_pure_kernel informationLoss
assert_pure_kernel informationLoss_identity
assert_pure_kernel copyEquiv
assert_pure_kernel copiedState
assert_pure_kernel copiedState_apply
assert_pure_kernel copiedState_retained
assert_pure_kernel copiedState_environment
assert_pure_kernel marginalCopyEquiv
assert_pure_kernel marginalCopy_apply
assert_pure_kernel copiedState_pointer
assert_pure_kernel copiedState_information
assert_pure_kernel pointer_measurement_information_le
assert_pure_kernel informationLoss_nonneg
assert_pure_kernel pointerPrior_diagonal
assert_pure_kernel pointerMarginalCost_nonneg
assert_pure_kernel pointerMarginalCost_zero_iff
assert_pure_kernel informationLoss_le_gap
assert_pure_kernel informationLoss_of_stationary_pointer
assert_pure_kernel zero_loss_iff_of_stationary_pointer
assert_pure_kernel traceDistance_le_information_loss
assert_pure_kernel cq_global_information_of_local
assert_pure_kernel dephased_global_information
assert_pure_kernel gap_eq_global_information_excess
assert_pure_kernel global_information_sbs_criterion
assert_pure_kernel global_information_sbs_approximation
assert_pure_kernel firstFragment
assert_pure_kernel lastTwoFragments
assert_pure_kernel secondFragment
assert_pure_kernel thirdFragment
assert_pure_kernel coherent_local_preservation
assert_pure_kernel coherent_local_states
assert_pure_kernel coherent_pointer_state
assert_pure_kernel coherent_pointer_stationary
assert_pure_kernel coherent_local_information
assert_pure_kernel coherent_local_losses
assert_pure_kernel coherent_global_information
assert_pure_kernel local_conditions_miss_global_coherence
assert_pure_kernel coherentPointerKet
assert_pure_kernel coherentProduct
assert_pure_kernel coherent_product_dephase
assert_pure_kernel coherent_product_gap
assert_pure_kernel coherent_product_loss
assert_pure_kernel marginal_coherence_cancellation_control
assert_pure_kernel mixed_records_zero_loss_control
assert_pure_kernel inactive_zero_loss_control
#print axioms pointer_measurement_information_le
#print axioms informationLoss_identity
#print axioms pointerMarginalCost_zero_iff
#print axioms global_information_sbs_criterion
#print axioms global_information_sbs_approximation
#print axioms coherent_global_information
#print axioms local_conditions_miss_global_coherence
#print axioms marginal_coherence_cancellation_control
#print axioms mixed_records_zero_loss_control
#print axioms inactive_zero_loss_control

end PhysProof.QuantumDarwinism.SpectrumBroadcastInformationLoss
