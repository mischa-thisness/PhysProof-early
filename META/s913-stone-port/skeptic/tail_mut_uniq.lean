
/-! ## SKEPTIC S5 — MUTANTS of uniqueness (EXPECTED TO FAIL) -/

namespace PhysProof.StronglyContUnitaryGroup

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- MUTANT A: generator hypothesis dropped; same proof script as `eq_of_generator_eq`. -/
theorem eq_of_generator_eq_MUT (G₁ G₂ : StronglyContUnitaryGroup H) : G₁ = G₂ := by
  apply ext_of_U
  funext t
  apply UnitaryOp.ext'
  exact ContinuousLinearMap.ext (fun x => toClm_apply_eq_of_generator_eq G₁ G₂ h t x)

/-- MUTANT B: hypothesis weakened to domain agreement; same opening as the pointwise proof. -/
theorem toClm_apply_eq_of_generator_domain_eq_MUT (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.generator.domain = G₂.generator.domain) (t : ℝ) (x : H) :
    (G₁.U t).toClm x = (G₂.U t).toClm x := by
  set A := G₁.generator with hA_def
  have hA₁ : G₁.generator = A := rfl
  have hA₂ : G₂.generator = A := h.symm
  sorry

end PhysProof.StronglyContUnitaryGroup
