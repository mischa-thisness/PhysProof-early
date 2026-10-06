import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! retire lens, probe 07 (PLANTED MUTANT — expected to FAIL): the landed proof body of
`BorelPVM.generator_stoneGroupB` (StonesTheorem.lean:3397-3412) with the conclusion mutated to
`∫ (−λ) dE`. -/

namespace RetireLens
open PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem negIdℂ_measurable : Measurable (fun t : ℝ => -(t : ℂ)) :=
  Complex.continuous_ofReal.neg.measurable

theorem generator_stoneGroupB_MUTANT (E : BorelPVM H) :
    (stoneGroupB E).generator = unbOperatorB E (fun t : ℝ => -(t : ℂ)) negIdℂ_measurable := by
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_unbDomainB_idℂ_of_mem_generator_domain E hx⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E idℂ idℂ_measurable x) = (x, (stoneGroupB E).generator.toFun ⟨x, hx⟩)
    rw [generator_stoneGroupB_apply E hx (mem_unbDomainB_idℂ_of_mem_generator_domain E hx)]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩, ?_⟩
    rw [← hxy]
    show (x, (stoneGroupB E).generator.toFun ⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩)
      = (x, unbOpB E idℂ idℂ_measurable x)
    rw [generator_stoneGroupB_apply E _ hx]

end RetireLens
