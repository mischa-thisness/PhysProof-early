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

#check conditionalTotalCorrelation
#check sbs_iff_original_conditional_independence
#check sbs_original_conditional_approximation
assert_pure_kernel conditionalTotalCorrelation_nonneg
assert_pure_kernel conditionalTotalCorrelation_identity
assert_pure_kernel sbs_iff_original_conditional_independence
assert_pure_kernel sbs_original_conditional_approximation
#print axioms conditionalTotalCorrelation_nonneg
#print axioms sbs_iff_original_conditional_independence
#print axioms sbs_original_conditional_approximation

end PhysProof.QuantumDarwinism.SpectrumBroadcastConditionalIndependence
