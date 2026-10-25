/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastInformationLoss

/- @dashboard
id: spectrum_broadcast_conditional_independence
label: Original-state quantum conditional independence
phase: 6
difficulty: hard
blocks:
blockedBy: spectrum_broadcast_information_loss
desc: Premeasurement conditional total correlation detects coherence hidden by local records.
relevance: Earns an actual strong-independence SBS criterion without changing opaque interfaces.
integrity: 100
findings: 0
contagion: 0
---
The pointer basis is fixed. Full quantum conditional correlation of the original
state is distinguished from correlation of the records after pointer dephasing.
The original opaque StrongQD assertion and entropy-oracle interfaces are unchanged.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastConditionalIndependence
open SpectrumBroadcastInformationLoss SpectrumBroadcastPointerDephasing
open SpectrumBroadcastQuantumCriterion SpectrumBroadcastQuantumApproximation
open FiniteQuantumRecordNondisturbance FiniteQuantumHolevoSaturation
open SpectrumBroadcastDiagonalCriterion

variable {ι a b c : Type*} [Fintype ι] [DecidableEq ι]
  [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]
  [Fintype c] [DecidableEq c]

/-- Conditional subadditivity on actual marginals, with the pointer in the center of SSA. -/
theorem conditional_subadditivity (ρ : MState (ι × (a × b))) :
    Sᵥₙ ρ + Sᵥₙ ρ.traceRight ≤ Sᵥₙ ρ.assoc'.traceRight +
      Sᵥₙ ((ρ.relabel ((Equiv.refl ι).prodCongr (Equiv.prodComm b a))).assoc'.traceRight) := by
  let σ := (ρ.relabel ((Equiv.refl ι).prodCongr (Equiv.prodComm b a))).assoc'.traceRight
  have hc : ρ.assoc'.SWAP.assoc'.traceRight = σ.SWAP := by
    apply MState.ext_m
    rfl
  have h := Sᵥₙ_strong_subadditivity ρ.assoc'.SWAP
  rw [hc] at h
  simpa only [MState.traceLeft_SWAP, MState.traceRight_right_assoc',
    Sᵥₙ_of_SWAP_eq, Sᵥₙ_of_assoc'_eq, add_comm] using h

theorem other_pointer_marginal (ρ : MState (ι × (a × b))) :
    ((ρ.relabel ((Equiv.refl ι).prodCongr (Equiv.prodComm b a))).assoc'.traceRight).traceRight =
      ρ.traceRight := by
  let σ := (ρ.relabel ((Equiv.refl ι).prodCongr (Equiv.prodComm b a))).assoc'.traceRight
  have hc : ρ.assoc'.SWAP.assoc'.traceRight = σ.SWAP := by
    apply MState.ext_m
    rfl
  have h := congrArg (fun η : MState (b × ι) => η.traceLeft) hc
  have hh : σ.traceRight = ρ.traceRight := by
    simpa only [MState.traceRight_left_assoc', MState.traceLeft_SWAP,
      MState.traceRight_right_assoc'] using h.symm
  exact hh

theorem fragment_pointer_marginals (ρ : MState (ι × (a × b × c))) :
    (firstFragment ρ).traceRight = ρ.traceRight ∧
    (lastTwoFragments ρ).traceRight = ρ.traceRight ∧
    (secondFragment ρ).traceRight = ρ.traceRight ∧
    (thirdFragment ρ).traceRight = ρ.traceRight := by
  have hl : (lastTwoFragments ρ).traceRight = ρ.traceRight := other_pointer_marginal ρ
  refine ⟨MState.traceRight_right_assoc' ρ,hl,?_,?_⟩
  · exact (MState.traceRight_right_assoc' (lastTwoFragments ρ)).trans hl
  · exact (other_pointer_marginal (lastTwoFragments ρ)).trans hl

/-- Full quantum conditional total correlation before any measurement, in natural logs. -/
def conditionalTotalCorrelation (ρ : MState (ι × (a × b × c))) : ℝ :=
  Sᵥₙ (firstFragment ρ) + Sᵥₙ (secondFragment ρ) + Sᵥₙ (thirdFragment ρ) -
    2 * Sᵥₙ ρ.traceRight - Sᵥₙ ρ

theorem conditionalTotalCorrelation_nonneg (ρ : MState (ι × (a × b × c))) :
    0 ≤ conditionalTotalCorrelation ρ := by
  have h₁ := conditional_subadditivity ρ
  have h₂ := conditional_subadditivity (lastTwoFragments ρ)
  change Sᵥₙ ρ + Sᵥₙ ρ.traceRight ≤
    Sᵥₙ (firstFragment ρ) + Sᵥₙ (lastTwoFragments ρ) at h₁
  change Sᵥₙ (lastTwoFragments ρ) + Sᵥₙ (lastTwoFragments ρ).traceRight ≤
    Sᵥₙ (secondFragment ρ) + Sᵥₙ (thirdFragment ρ) at h₂
  rw [(fragment_pointer_marginals ρ).2.1] at h₂
  unfold conditionalTotalCorrelation
  linarith

theorem first_reduction_dephase (ρ : MState (ι × (a × b))) :
    (pointerDephase ρ).assoc'.traceRight = pointerDephase ρ.assoc'.traceRight := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  change (∑ z, (pointerDephase ρ).m (s,x,z) (t,y,z)) = _
  simp only [pointerDephase_apply, Finset.sum_ite_irrel, Finset.sum_const_zero]
  rfl

theorem other_reduction_dephase (ρ : MState (ι × (a × b))) :
    ((pointerDephase ρ).relabel
      ((Equiv.refl ι).prodCongr (Equiv.prodComm b a))).assoc'.traceRight =
      pointerDephase ((ρ.relabel
        ((Equiv.refl ι).prodCongr (Equiv.prodComm b a))).assoc'.traceRight) := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  change (∑ z, (pointerDephase ρ).m (s,z,x) (t,z,y)) = _
  simp only [pointerDephase_apply, Finset.sum_ite_irrel, Finset.sum_const_zero]
  rfl

theorem fragment_dephase (ρ : MState (ι × (a × b × c))) :
    firstFragment (pointerDephase ρ) = pointerDephase (firstFragment ρ) ∧
    lastTwoFragments (pointerDephase ρ) = pointerDephase (lastTwoFragments ρ) ∧
    secondFragment (pointerDephase ρ) = pointerDephase (secondFragment ρ) ∧
    thirdFragment (pointerDephase ρ) = pointerDephase (thirdFragment ρ) := by
  have hl : lastTwoFragments (pointerDephase ρ) = pointerDephase (lastTwoFragments ρ) :=
    other_reduction_dephase ρ
  refine ⟨first_reduction_dephase ρ,hl,?_,?_⟩
  · simp only [secondFragment,hl,first_reduction_dephase]
  · simp only [thirdFragment,hl,other_reduction_dephase]

theorem cq_fragments (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) :
    firstFragment (cqState p τ) = cqState p (fun i => (τ i).traceRight) ∧
    secondFragment (cqState p τ) = cqState p (fun i => (τ i).traceLeft.traceRight) ∧
    thirdFragment (cqState p τ) = cqState p (fun i => (τ i).traceLeft.traceLeft) := by
  simp [firstFragment,secondFragment,thirdFragment,lastTwoFragments,
    cq_first_fragment,cq_second_fragment]

theorem conditionalTotalCorrelation_cq (p : ProbDistribution ι)
    (τ : ι → MState (a × b × c)) :
    conditionalTotalCorrelation (cqState p τ) = quantumConditionalCorrelation p τ := by
  rw [conditionalTotalCorrelation,(cq_fragments p τ).1,(cq_fragments p τ).2.1,
    (cq_fragments p τ).2.2,cq_pointer_marginal,Sᵥₙ_ofClassical]
  simp only [cq_entropy,quantumConditionalCorrelation,totalCorrelation,
    mul_sub,mul_add,Finset.sum_sub_distrib,Finset.sum_add_distrib]
  ring

theorem conditionalTotalCorrelation_dephase (ρ : MState (ι × (a × b × c))) :
    conditionalTotalCorrelation (pointerDephase ρ) =
      quantumConditionalCorrelation (pointerPrior ρ) (pointerConditional ρ) := by
  rw [pointerDephase_eq_cq,conditionalTotalCorrelation_cq]

/-- The full identity retains the three local costs and the pointer marginal cost. -/
theorem conditionalTotalCorrelation_identity (ρ : MState (ι × (a × b × c))) :
    conditionalTotalCorrelation ρ = conditionalTotalCorrelation (pointerDephase ρ) +
      dephasingGap ρ - (dephasingGap (firstFragment ρ) +
        dephasingGap (secondFragment ρ) + dephasingGap (thirdFragment ρ)) +
      2 * pointerMarginalCost ρ := by
  simp only [conditionalTotalCorrelation,dephasingGap,pointerMarginalCost,
    (fragment_dephase ρ).1,(fragment_dephase ρ).2.2.1,(fragment_dephase ρ).2.2.2,
    dephase_traceRight,Sᵥₙ_ofClassical]
  ring

/-- Actual local reductions are fixed by the same pointer measurement. -/
def LocalPointerFixed (ρ : MState (ι × (a × b × c))) : Prop :=
  pointerDephase (firstFragment ρ) = firstFragment ρ ∧
  pointerDephase (secondFragment ρ) = secondFragment ρ ∧
  pointerDephase (thirdFragment ρ) = thirdFragment ρ

theorem local_fixed_pointer_stationary (ρ : MState (ι × (a × b × c)))
    (h : LocalPointerFixed ρ) : (pointerDephase ρ).traceRight = ρ.traceRight := by
  have hf : firstFragment (pointerDephase ρ) = firstFragment ρ :=
    (fragment_dephase ρ).1.trans h.1
  have hm := congrArg MState.traceRight hf
  simpa only [(fragment_pointer_marginals (pointerDephase ρ)).1,
    (fragment_pointer_marginals ρ).1] using hm

theorem conditionalTotalCorrelation_of_local_fixed (ρ : MState (ι × (a × b × c)))
    (h : LocalPointerFixed ρ) : conditionalTotalCorrelation ρ =
      quantumConditionalCorrelation (pointerPrior ρ) (pointerConditional ρ) + dephasingGap ρ := by
  rw [conditionalTotalCorrelation_identity,conditionalTotalCorrelation_dephase]
  have hp := (pointerMarginalCost_zero_iff ρ).mpr (local_fixed_pointer_stationary ρ h)
  simp only [dephasingGap,h.1,h.2.1,h.2.2,sub_self,hp]
  ring

/-- Information saturation of the actual, unmeasured single-fragment reductions. -/
def OriginalLocalSaturation (ρ : MState (ι × (a × b × c))) : Prop :=
  qMutualInfo (firstFragment ρ) = Sᵥₙ ρ.traceRight ∧
  qMutualInfo (secondFragment ρ) = Sᵥₙ ρ.traceRight ∧
  qMutualInfo (thirdFragment ρ) = Sᵥₙ ρ.traceRight

theorem local_saturation_transfer (ρ : MState (ι × (a × b × c)))
    (hf : LocalPointerFixed ρ) (hs : OriginalLocalSaturation ρ) :
    LocalInformationSaturation (pointerPrior ρ) (pointerConditional ρ) := by
  have hp : Hₛ (pointerPrior ρ) = Sᵥₙ ρ.traceRight := by
    have h := congrArg Sᵥₙ (local_fixed_pointer_stationary ρ hf)
    simpa only [dephase_traceRight,Sᵥₙ_ofClassical] using h
  have h₁ := (cq_fragments (pointerPrior ρ) (pointerConditional ρ)).1
  have h₂ := (cq_fragments (pointerPrior ρ) (pointerConditional ρ)).2.1
  have h₃ := (cq_fragments (pointerPrior ρ) (pointerConditional ρ)).2.2
  rw [← pointerDephase_eq_cq,(fragment_dephase ρ).1,hf.1] at h₁
  rw [← pointerDephase_eq_cq,(fragment_dephase ρ).2.2.1,hf.2.1] at h₂
  rw [← pointerDephase_eq_cq,(fragment_dephase ρ).2.2.2,hf.2.2] at h₃
  exact ⟨h₁ ▸ hs.1.trans hp.symm,h₂ ▸ hs.2.1.trans hp.symm,
    h₃ ▸ hs.2.2.trans hp.symm⟩

/-- Original-state strong independence controls both hidden coherence and record correlations. -/
theorem sbs_iff_original_conditional_independence (ρ : MState (ι × (a × b × c)))
    (hf : LocalPointerFixed ρ) (hs : OriginalLocalSaturation ρ) :
    FixedPointerSBS3 (pointerPrior ρ) ρ ↔ conditionalTotalCorrelation ρ = 0 := by
  rw [arbitrary_state_sbs_iff,conditionalTotalCorrelation_of_local_fixed ρ hf]
  have hl := local_saturation_transfer ρ hf hs
  have hg := dephasingGap_nonneg ρ
  have hc := quantumConditionalCorrelation_nonneg (pointerPrior ρ) (pointerConditional ρ)
  constructor
  · rintro ⟨h₁,_,h₂⟩; rw [h₁,h₂,add_zero]
  · intro h; exact ⟨by linarith,hl,by linarith⟩

/-- Nonsharp quantitative result: natural logs, half trace norm, and coefficient sqrt 2. -/
theorem sbs_original_conditional_approximation (ρ : MState (ι × (a × b × c)))
    (hf : LocalPointerFixed ρ) (hs : OriginalLocalSaturation ρ) :
    FixedPointerSBS3 (pointerPrior ρ)
        (quantumProductReference (pointerPrior ρ) (pointerConditional ρ)) ∧
      TrDistance ρ (quantumProductReference (pointerPrior ρ) (pointerConditional ρ)) ≤
        Real.sqrt (2 * conditionalTotalCorrelation ρ) := by
  obtain ⟨hr,he⟩ := arbitrary_state_sbs_approximation ρ (local_saturation_transfer ρ hf hs)
  refine ⟨hr,he.trans ?_⟩
  rw [conditionalTotalCorrelation_of_local_fixed ρ hf]
  have hg := dephasingGap_nonneg ρ
  have hc := quantumConditionalCorrelation_nonneg (pointerPrior ρ) (pointerConditional ρ)
  have hgs := Real.sq_sqrt hg
  have hcs := Real.sq_sqrt hc
  have hsum := Real.sq_sqrt (show 0 ≤ 2 *
    (quantumConditionalCorrelation (pointerPrior ρ) (pointerConditional ρ) +
      dephasingGap ρ) by positivity)
  have hdiff := sq_nonneg (Real.sqrt (dephasingGap ρ) -
    Real.sqrt (quantumConditionalCorrelation (pointerPrior ρ) (pointerConditional ρ)))
  nlinarith [Real.sqrt_nonneg (dephasingGap ρ),
    Real.sqrt_nonneg (quantumConditionalCorrelation (pointerPrior ρ) (pointerConditional ρ)),
    Real.sqrt_nonneg (2 * (quantumConditionalCorrelation (pointerPrior ρ)
      (pointerConditional ρ) + dephasingGap ρ))]


theorem local_fixed_cq (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) :
    LocalPointerFixed (cqState p τ) := by
  simp only [LocalPointerFixed,(cq_fragments p τ).1,(cq_fragments p τ).2.1,
    (cq_fragments p τ).2.2,pointerDephase_cq]
  exact ⟨rfl,rfl,rfl⟩

theorem original_saturation_cq (p : ProbDistribution ι) (τ : ι → MState (a × b × c))
    (h : LocalInformationSaturation p τ) : OriginalLocalSaturation (cqState p τ) := by
  simpa only [OriginalLocalSaturation,(cq_fragments p τ).1,(cq_fragments p τ).2.1,
    (cq_fragments p τ).2.2,cq_pointer_marginal,Sᵥₙ_ofClassical] using h

theorem coherent_local_fixed : LocalPointerFixed coherentDensity := by
  simp only [LocalPointerFixed,coherent_local_states.1,coherent_local_states.2.1,
    coherent_local_states.2.2,pointerDephase_cq]
  exact ⟨rfl,rfl,rfl⟩

theorem coherent_original_saturation : OriginalLocalSaturation coherentDensity := by
  simpa only [OriginalLocalSaturation,coherent_pointer_state,Sᵥₙ_ofClassical] using
    coherent_local_information

theorem coherent_conditionalTotalCorrelation :
    conditionalTotalCorrelation coherentDensity = Hₛ coherentPrior := by
  have h := conditionalTotalCorrelation_of_local_fixed coherentDensity coherent_local_fixed
  rw [← conditionalTotalCorrelation_dephase,coherent_dephase,
    conditionalTotalCorrelation_cq,coherent_control.2.2.2.2.2.1,zero_add] at h
  rw [h,coherent_gap]
  exact (Hₛ_coin _).symm

/-- The original conditional correlation sees the coherence erased by measuring the pointer. -/
theorem ghz_strong_independence_boundary :
    LocalPointerFixed coherentDensity ∧ OriginalLocalSaturation coherentDensity ∧
    conditionalTotalCorrelation coherentDensity = Hₛ coherentPrior ∧
    0 < conditionalTotalCorrelation coherentDensity ∧
    conditionalTotalCorrelation (pointerDephase coherentDensity) = 0 ∧
    ¬ FixedPointerSBS3 coherentPrior coherentDensity := by
  refine ⟨coherent_local_fixed,coherent_original_saturation,
    coherent_conditionalTotalCorrelation,?_,?_,coherent_control.2.2.2.2.2.2⟩
  · rw [coherent_conditionalTotalCorrelation,Hₛ_coin]
    exact Real.binEntropy_pos (by norm_num) (by norm_num)
  · rw [coherent_dephase,conditionalTotalCorrelation_cq]
    exact coherent_control.2.2.2.2.2.1

open SpectrumBroadcastIndependenceBoundary in
/-- Parity supplies a separate correlation obstruction and a positive error bound below one. -/
theorem parity_conditional_control :
    LocalPointerFixed (cqState fairWeights conditionalState) ∧
    OriginalLocalSaturation (cqState fairWeights conditionalState) ∧
    conditionalTotalCorrelation (cqState fairWeights conditionalState) = (1/2 : ℝ)*Real.log 2 ∧
    0 < conditionalTotalCorrelation (cqState fairWeights conditionalState) ∧
    dephasingGap (cqState fairWeights conditionalState) = 0 ∧
    Real.sqrt (2 * conditionalTotalCorrelation (cqState fairWeights conditionalState)) < 1 ∧
    ¬ FixedPointerSBS3 fairWeights (cqState fairWeights conditionalState) := by
  have hc : conditionalTotalCorrelation (cqState fairWeights conditionalState) =
      (1/2 : ℝ)*Real.log 2 := by
    rw [conditionalTotalCorrelation_cq]
    exact parity_saturation_without_sbs.2.1
  refine ⟨local_fixed_cq _ _,original_saturation_cq _ _ parity_saturation_without_sbs.1,
    hc,?_,parity_control.1,?_,parity_saturation_without_sbs.2.2.2.2⟩
  · rw [conditionalTotalCorrelation_cq]
    exact parity_saturation_without_sbs.2.2.1
  · rw [hc]
    have hl : Real.log 2 < 1 := by
      have := Real.log_lt_sub_one_of_pos (by norm_num : (0 : ℝ) < 2)
        (by norm_num : (2 : ℝ) ≠ 1)
      linarith
    have hp : 0 ≤ 2*((1/2 : ℝ)*Real.log 2) := by positivity
    nlinarith [Real.sq_sqrt hp,Real.sqrt_nonneg (2*((1/2 : ℝ)*Real.log 2))]

theorem mixed_conditional_control :
    LocalPointerFixed (cqState (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple) ∧
    OriginalLocalSaturation (cqState
      (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple) ∧
    conditionalTotalCorrelation (cqState
      (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple) = 0 ∧
    FixedPointerSBS3 (ProbDistribution.uniform : ProbDistribution (Fin 3))
      (cqState ProbDistribution.uniform mixedTriple) ∧
    ∀ i, (FiniteQuantumPerfectRecords.blockRecord i).m *
      (FiniteQuantumPerfectRecords.blockRecord i).m ≠
        (FiniteQuantumPerfectRecords.blockRecord i).m := by
  refine ⟨local_fixed_cq _ _,original_saturation_cq _ _
    three_mixed_saturation_control.2.2.1,?_,three_mixed_sbs_control⟩
  rw [conditionalTotalCorrelation_cq]
  exact three_mixed_saturation_control.2.2.2

theorem inactive_conditional_control :
    conditionalTotalCorrelation (cqState
      (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) = 0 ∧
    LocalPointerFixed (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) ∧
    OriginalLocalSaturation (cqState
      (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) ∧
    principalBlock (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) 1 = 0 ∧
    0 < totalCorrelation (inactiveQuantumBlocks 1) ∧
    (inactiveQuantumBlocks 0).traceRight.m * (inactiveQuantumBlocks 1).traceRight.m ≠ 0 := by
  refine ⟨?_,local_fixed_cq _ _,original_saturation_cq _ _
    inactive_entanglement_saturation_control.1,inactive_control⟩
  rw [conditionalTotalCorrelation_cq]
  exact inactive_entanglement_saturation_control.2.1

theorem first_reduction_product (κ : MState ι) (τ : MState (a × b)) :
    (κ.prod τ).assoc'.traceRight = κ.prod τ.traceRight := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  change (∑ z, κ.m s t * τ.m (x,z) (y,z)) = κ.m s t * ∑ z, τ.m (x,z) (y,z)
  rw [Finset.mul_sum]

theorem other_reduction_product (κ : MState ι) (τ : MState (a × b)) :
    ((κ.prod τ).relabel ((Equiv.refl ι).prodCongr
      (Equiv.prodComm b a))).assoc'.traceRight = κ.prod τ.traceLeft := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  change (∑ z, κ.m s t * τ.m (z,x) (z,y)) = κ.m s t * ∑ z, τ.m (z,x) (z,y)
  rw [Finset.mul_sum]

/-- No new ket or artificial state hypotheses: the existing coherent pointer is a factor. -/
def coherentProductTriple : MState (Fin 2 × (Fin 2 × Fin 2 × Fin 2)) :=
  (MState.pure coherentPointerKet).prod (coherentRecords 0)

theorem coherentProductTriple_fragments :
    firstFragment coherentProductTriple = coherentProduct ∧
    secondFragment coherentProductTriple = coherentProduct ∧
    thirdFragment coherentProductTriple = coherentProduct := by
  simp [firstFragment,secondFragment,thirdFragment,lastTwoFragments,coherentProductTriple,
    first_reduction_product,other_reduction_product,coherentRecords,coherentProduct]

theorem coherentProductTriple_dephase : pointerDephase coherentProductTriple =
    (MState.ofClassical coherentPrior).prod (coherentRecords 0) := by
  apply MState.ext_m
  ext ⟨s,x⟩ ⟨t,y⟩
  rw [pointerDephase_apply]
  simp only [coherentProductTriple,SpectrumBroadcastIndependenceBoundary.prod_apply,
    MState.pure_apply,coherentPointerKet,Ket.apply,
    SpectrumBroadcastIndependenceBoundary.classical_apply]
  fin_cases s <;> fin_cases t <;>
    norm_num [coherentPrior,ProbDistribution.coin,map_ofNat]

theorem coherentProductTriple_gap : dephasingGap coherentProductTriple =
    Real.binEntropy (9/25) := by
  rw [dephasingGap,coherentProductTriple_dephase]
  simp only [coherentProductTriple,entropy_product,Sᵥₙ_ofClassical,Sᵥₙ_of_pure_zero,
    zero_add,add_sub_cancel_right]
  exact Hₛ_coin _

theorem coherentProductTriple_correlation : conditionalTotalCorrelation coherentProductTriple = 0 := by
  simp only [conditionalTotalCorrelation,coherentProductTriple_fragments.1,
    coherentProductTriple_fragments.2.1,coherentProductTriple_fragments.2.2,
    coherentProductTriple,coherentProduct,entropy_product,MState.traceRight_prod_eq,
    Sᵥₙ_of_pure_zero,coherentRecords_entropy,zero_add]
  rw [basisRecord_pure,Sᵥₙ_of_pure_zero]
  ring

theorem coherentProductTriple_local_saturation : OriginalLocalSaturation coherentProductTriple := by
  have h : qMutualInfo coherentProduct = 0 :=
    (mutualInfo_zero_iff_product _).mpr (by simp [coherentProduct])
  simp only [OriginalLocalSaturation,coherentProductTriple_fragments.1,
    coherentProductTriple_fragments.2.1,coherentProductTriple_fragments.2.2,h,
    coherentProductTriple,MState.traceRight_prod_eq,Sᵥₙ_of_pure_zero]
  exact ⟨rfl,rfl,rfl⟩

/-- Conditional independence alone does not select a pointer basis: local fixedness matters. -/
theorem local_fixedness_necessary_control :
    conditionalTotalCorrelation coherentProductTriple = 0 ∧
    OriginalLocalSaturation coherentProductTriple ∧
    0 < dephasingGap coherentProductTriple ∧
    ¬ LocalPointerFixed coherentProductTriple ∧
    ¬ FixedPointerSBS3 (pointerPrior coherentProductTriple) coherentProductTriple := by
  have hp : 0 < dephasingGap coherentProductTriple := by
    rw [coherentProductTriple_gap]
    exact Real.binEntropy_pos (by norm_num) (by norm_num)
  refine ⟨coherentProductTriple_correlation,coherentProductTriple_local_saturation,hp,?_,?_⟩
  · intro h
    have hzero := conditionalTotalCorrelation_of_local_fixed coherentProductTriple h
    rw [coherentProductTriple_correlation] at hzero
    have hc := quantumConditionalCorrelation_nonneg (pointerPrior coherentProductTriple)
      (pointerConditional coherentProductTriple)
    linarith
  · intro h
    have hz := (arbitrary_state_sbs_iff _).mp h
    exact hp.ne' hz.1

#check conditionalTotalCorrelation
#check sbs_iff_original_conditional_independence
#check sbs_original_conditional_approximation
assert_pure_kernel conditional_subadditivity
assert_pure_kernel other_pointer_marginal
assert_pure_kernel fragment_pointer_marginals
assert_pure_kernel conditionalTotalCorrelation
assert_pure_kernel conditionalTotalCorrelation_nonneg
assert_pure_kernel first_reduction_dephase
assert_pure_kernel other_reduction_dephase
assert_pure_kernel fragment_dephase
assert_pure_kernel cq_fragments
assert_pure_kernel conditionalTotalCorrelation_cq
assert_pure_kernel conditionalTotalCorrelation_dephase
assert_pure_kernel conditionalTotalCorrelation_identity
assert_pure_kernel LocalPointerFixed
assert_pure_kernel local_fixed_pointer_stationary
assert_pure_kernel conditionalTotalCorrelation_of_local_fixed
assert_pure_kernel OriginalLocalSaturation
assert_pure_kernel local_saturation_transfer
assert_pure_kernel sbs_iff_original_conditional_independence
assert_pure_kernel sbs_original_conditional_approximation
assert_pure_kernel local_fixed_cq
assert_pure_kernel original_saturation_cq
assert_pure_kernel coherent_local_fixed
assert_pure_kernel coherent_original_saturation
assert_pure_kernel coherent_conditionalTotalCorrelation
assert_pure_kernel ghz_strong_independence_boundary
assert_pure_kernel parity_conditional_control
assert_pure_kernel mixed_conditional_control
assert_pure_kernel inactive_conditional_control
assert_pure_kernel first_reduction_product
assert_pure_kernel other_reduction_product
assert_pure_kernel coherentProductTriple
assert_pure_kernel coherentProductTriple_fragments
assert_pure_kernel coherentProductTriple_dephase
assert_pure_kernel coherentProductTriple_gap
assert_pure_kernel coherentProductTriple_correlation
assert_pure_kernel coherentProductTriple_local_saturation
assert_pure_kernel local_fixedness_necessary_control
#print axioms conditionalTotalCorrelation_nonneg
#print axioms conditionalTotalCorrelation_identity
#print axioms sbs_iff_original_conditional_independence
#print axioms sbs_original_conditional_approximation
#print axioms ghz_strong_independence_boundary
#print axioms parity_conditional_control
#print axioms mixed_conditional_control
#print axioms inactive_conditional_control
#print axioms local_fixedness_necessary_control

end PhysProof.QuantumDarwinism.SpectrumBroadcastConditionalIndependence
