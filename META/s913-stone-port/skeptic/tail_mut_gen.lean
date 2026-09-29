
/-! ## SKEPTIC S5 — MUTANT of the generator identity (EXPECTED TO FAIL) -/

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem negℂ_measurable : Measurable fun t : ℝ => -(t : ℂ) := Complex.measurable_ofReal.neg

/-- MUTANT: symbol negated; proof script identical to `generator_stoneGroupB`. -/
theorem generator_stoneGroupB_MUT (E : BorelPVM H) :
    (stoneGroupB E).generator = unbOperatorB E (fun t : ℝ => -(t : ℂ)) negℂ_measurable := by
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

end BorelPVM
end PhysProof
