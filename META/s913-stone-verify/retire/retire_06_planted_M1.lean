import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! retire lens, probe 06 (PLANTED MUTANT — expected to FAIL): the landed proof body of
`StronglyContUnitaryGroup.eq_of_generator_eq` (StonesTheorem.lean:3559-3564) under the
mutated hypothesis (equal generator domains instead of equal generators). -/

namespace RetireLens
open PhysProof PhysProof.StronglyContUnitaryGroup
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem eq_of_generator_eq_MUTANT (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.generator.domain = G₂.generator.domain) : G₁ = G₂ := by
  apply ext_of_U
  funext t
  apply UnitaryOp.ext'
  exact ContinuousLinearMap.ext (fun x => toClm_apply_eq_of_generator_eq G₁ G₂ h t x)

end RetireLens
