import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Targets.ItFromBitBridge
/-! M7 falsity control at the number operator N_max on ℓ² with its legacy spectral measure:
"spectralUnitaryGroup E t = stoneUnitaryB E_B (-t)" is FALSE. Route: with the landed
identification it forces U(t) = U(-t), hence U ≡ 1, hence the generator ∫λ dE_B vanishes on its
domain, hence N_max e₁ = e₁ = 0. -/
namespace PhysProof
open UnboundedOperator Filter Topology

noncomputable abbrev Nsm : SpectralMeasure numberOperatorMax (diagOpMax_isSelfAdjoint_direct _) :=
  diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)

theorem m7a_refuted :
    ¬ ∀ t : ℝ, spectralUnitaryGroup Nsm t = BorelPVM.stoneUnitaryB Nsm.pvm.toBorelPVM (-t) := by
  intro hm
  set E' := Nsm.pvm.toBorelPVM with hE'
  -- Step 1: U(t) = U(-t)
  have hsym : ∀ t, BorelPVM.stoneOpB E' t = BorelPVM.stoneOpB E' (-t) := by
    intro t
    have h1 := hm t
    rw [spectralUnitaryGroup_eq_stoneUnitaryB] at h1
    exact congrArg UnitaryOp.toClm h1
  -- Step 2: U ≡ 1
  have hone : ∀ s, BorelPVM.stoneOpB E' s = 1 := by
    intro s
    have hc := BorelPVM.stoneOpB_comp E' (s / 2) (s / 2)
    rw [add_halves] at hc
    calc BorelPVM.stoneOpB E' s
        = (BorelPVM.stoneOpB E' (s / 2)).comp (BorelPVM.stoneOpB E' (s / 2)) := hc.symm
      _ = (BorelPVM.stoneOpB E' (s / 2)).comp (BorelPVM.stoneOpB E' (-(s / 2))) := by
          rw [← hsym (s / 2)]
      _ = BorelPVM.stoneOpB E' 0 := by rw [BorelPVM.stoneOpB_comp, add_neg_cancel]
      _ = 1 := BorelPVM.stoneOpB_zero E'
  -- Step 3: the generator vanishes on D_id
  have hzero : ∀ x, x ∈ BorelPVM.unbDomainB E' idℂ →
      BorelPVM.unbOpB E' idℂ idℂ_measurable x = 0 := by
    intro x hx
    have ht := BorelPVM.tendsto_stoneGroupB_diffQuot E' hx
    have hconst : (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ •
        (((BorelPVM.stoneGroupB E').U t).toClm x - x)) = fun _ => (0 : DiagH) := by
      funext t
      show ((t : ℂ) * Complex.I)⁻¹ • (BorelPVM.stoneOpB E' t x - x) = 0
      rw [hone, ContinuousLinearMap.one_apply, sub_self, smul_zero]
    rw [hconst] at ht
    exact tendsto_nhds_unique ht tendsto_const_nhds
  -- Step 4: the eigenvector e₁ of N_max
  obtain ⟨v, hv0, hvg⟩ : ∃ v : DiagH, v ≠ 0 ∧ (v, v) ∈ numberOperatorMax.graph := by
    obtain ⟨x, hx0, hx⟩ := numberOperatorMax_firstExcited_mem
    have hNx : numberOperatorMax.toFun x = (x : DiagH) := by
      have h' : numberOperatorMax.toFun x - (1 : ℂ) • (x : DiagH) = 0 := hx
      rw [one_smul] at h'
      exact sub_eq_zero.mp h'
    exact ⟨x, fun h => hx0 (Submodule.coe_eq_zero.mp h), ⟨x, by rw [hNx]⟩⟩
  have hT := eq_unbOperatorB_of_spectralMeasure numberOperatorMax
    (diagOpMax_isSelfAdjoint_direct _) Nsm
  rw [hT] at hvg
  obtain ⟨⟨z, hz⟩, hzv⟩ := hvg
  have hz1 : z = v := congrArg Prod.fst hzv
  have hval : BorelPVM.unbOpB E' idℂ idℂ_measurable z = v := congrArg Prod.snd hzv
  rw [hzero z hz] at hval
  exact hv0 hval.symm

#print axioms m7a_refuted
end PhysProof
