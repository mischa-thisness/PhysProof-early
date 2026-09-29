
/-! ## SKEPTIC S5 — kernel refutation of the generator-identity mutant -/

namespace PhysProof
namespace BorelPVM

theorem negℂ_measurable : Measurable fun t : ℝ => -(t : ℂ) := Complex.measurable_ofReal.neg

/-- The mutated generator identity (symbol `-λ` instead of `λ`) is FALSE: refuted on `H = ℂ`
at `E = δ₁`, where the generator sends `1 ↦ 1` but `∫ (−λ) dδ₁` sends `1 ↦ −1`. -/
theorem generator_stoneGroupB_MUT_refuted :
    ¬ (∀ E : BorelPVM ℂ, (stoneGroupB E).generator
        = unbOperatorB E (fun t : ℝ => -(t : ℂ)) negℂ_measurable) := by
  intro hmut
  have h := hmut (dirac 1)
  rw [generator_stoneGroupB] at h
  have hx : (1 : ℂ) ∈ unbDomainB (dirac 1) idℂ :=
    mem_unbDomainB_idℂ_of_mem_generator_domain _ (mem_generator_domain_dirac 1 1)
  have hg : ((1 : ℂ), unbOpB (dirac 1) idℂ idℂ_measurable 1)
      ∈ (unbOperatorB (dirac 1) idℂ idℂ_measurable).graph := ⟨⟨1, hx⟩, rfl⟩
  rw [h] at hg
  obtain ⟨⟨z, hz⟩, hzx⟩ := hg
  have hz1 : z = 1 := congrArg Prod.fst hzx
  have hval : unbOpB (dirac 1) (fun t : ℝ => -(t : ℂ)) negℂ_measurable z
      = unbOpB (dirac 1) idℂ idℂ_measurable 1 := congrArg Prod.snd hzx
  rw [unbOpB_dirac_idℂ_apply] at hval
  have hin := inner_unbOpB (dirac 1) (fun t : ℝ => -(t : ℂ)) negℂ_measurable hz hz
  rw [hval, offDiagIntegralB_dirac, hz1, inner_smul_right] at hin
  have h0 : @inner ℂ ℂ _ (1 : ℂ) 1 = 0 := by
    simp only [Complex.ofReal_one, one_mul, neg_one_mul] at hin
    linear_combination hin / 2
  exact one_ne_zero (inner_self_eq_zero.mp h0)

end BorelPVM
end PhysProof

#print axioms PhysProof.BorelPVM.generator_stoneGroupB_MUT_refuted
