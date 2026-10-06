import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! M3: StronglyContUnitaryGroup.eq_of_generator_eq — verbatim _m + hypothesis mutants with the
ORIGINAL proof. Expected: _m compiles (kernel three); mutants error INSIDE their declarations. -/
namespace PhysProof
namespace StronglyContUnitaryGroup
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem eq_of_generator_eq_m (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.generator = G₂.generator) : G₁ = G₂ := by
  apply ext_of_U
  funext t
  apply UnitaryOp.ext'
  exact ContinuousLinearMap.ext (fun x => toClm_apply_eq_of_generator_eq G₁ G₂ h t x)
#print axioms eq_of_generator_eq_m

/-- M3a: hypothesis weakened to agreement at t = 0 -/
theorem m3a_dies (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.U 0 = G₂.U 0) : G₁ = G₂ := by
  apply ext_of_U
  funext t
  apply UnitaryOp.ext'
  exact ContinuousLinearMap.ext (fun x => toClm_apply_eq_of_generator_eq G₁ G₂ h t x)

/-- M3b: hypothesis weakened to agreement at t = 2π -/
theorem m3b_dies (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.U (2 * Real.pi) = G₂.U (2 * Real.pi)) : G₁ = G₂ := by
  apply ext_of_U
  funext t
  apply UnitaryOp.ext'
  exact ContinuousLinearMap.ext (fun x => toClm_apply_eq_of_generator_eq G₁ G₂ h t x)

/-- M3c: hypothesis weakened to equal generator DOMAINS -/
theorem m3c_dies (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.generator.domain = G₂.generator.domain) : G₁ = G₂ := by
  apply ext_of_U
  funext t
  apply UnitaryOp.ext'
  exact ContinuousLinearMap.ext (fun x => toClm_apply_eq_of_generator_eq G₁ G₂ h t x)

/-- M3d: hypothesis weakened to a tautology (both generators self-adjoint) -/
theorem m3d_dies (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.generator.IsSelfAdjoint ∧ G₂.generator.IsSelfAdjoint) : G₁ = G₂ := by
  apply ext_of_U
  funext t
  apply UnitaryOp.ext'
  exact ContinuousLinearMap.ext (fun x => toClm_apply_eq_of_generator_eq G₁ G₂ h t x)

end StronglyContUnitaryGroup
end PhysProof
