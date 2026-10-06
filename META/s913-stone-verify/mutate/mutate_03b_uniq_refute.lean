import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! M3 falsity controls on ℂ (phaseGroup vs trivialGroup). -/
namespace PhysProof
namespace StronglyContUnitaryGroup

theorem phaseUnitary_two_pi : phaseUnitary (2 * Real.pi) = UnitaryOp.one := by
  apply UnitaryOp.ext'
  show Complex.exp (((2 * Real.pi : ℝ) : ℂ) * Complex.I) • ContinuousLinearMap.id ℂ ℂ = _
  have : ((2 * Real.pi : ℝ) : ℂ) * Complex.I = 2 * Real.pi * Complex.I := by push_cast; ring
  rw [this, Complex.exp_two_pi_mul_I, one_smul]
  rfl

/-- M3a refuted -/
theorem m3a_refuted :
    ¬ ∀ (G₁ G₂ : StronglyContUnitaryGroup ℂ), G₁.U 0 = G₂.U 0 → G₁ = G₂ := by
  intro hm
  exact phaseGroup_ne_trivialGroup (hm _ _ (by rw [phaseGroup.map_zero, trivialGroup.map_zero]))

/-- M3b refuted -/
theorem m3b_refuted :
    ¬ ∀ (G₁ G₂ : StronglyContUnitaryGroup ℂ),
      G₁.U (2 * Real.pi) = G₂.U (2 * Real.pi) → G₁ = G₂ := by
  intro hm
  refine phaseGroup_ne_trivialGroup (hm _ _ ?_)
  show phaseUnitary (2 * Real.pi) = UnitaryOp.one
  exact phaseUnitary_two_pi

/-- M3d refuted -/
theorem m3d_refuted :
    ¬ ∀ (G₁ G₂ : StronglyContUnitaryGroup ℂ),
      G₁.generator.IsSelfAdjoint ∧ G₂.generator.IsSelfAdjoint → G₁ = G₂ := by
  intro hm
  exact phaseGroup_ne_trivialGroup
    (hm _ _ ⟨stones_theorem_reverse _, stones_theorem_reverse _⟩)

#print axioms m3a_refuted
#print axioms m3b_refuted
#print axioms m3d_refuted
end StronglyContUnitaryGroup
end PhysProof
