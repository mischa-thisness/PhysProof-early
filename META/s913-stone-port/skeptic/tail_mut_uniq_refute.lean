
/-! ## SKEPTIC S5 — kernel refutations of the uniqueness mutants -/

namespace PhysProof.StronglyContUnitaryGroup

/-- MUTANT A refuted: not all groups on `ℂ` are equal. -/
theorem eq_of_generator_eq_MUT_refuted : ¬ (∀ G₁ G₂ : StronglyContUnitaryGroup ℂ, G₁ = G₂) :=
  fun h => phaseGroup_ne_trivialGroup (h _ _)

/-- The trivial group's generator has full domain (the quotient is identically `0`). -/
theorem trivialGroup_generator_domain_eq_top : trivialGroup.generator.domain = ⊤ := by
  ext x
  simp only [Submodule.mem_top, iff_true]
  refine ⟨0, ?_⟩
  have h : ∀ t : ℝ, ((t : ℂ) * Complex.I)⁻¹ • ((trivialGroup.U t).toClm x - x) = 0 := by
    intro t; simp [trivialGroup, UnitaryOp.one]
  simp only [h]
  exact tendsto_const_nhds

/-- The phase group's generator has full domain (the quotient is `q_t(1) • x → x`). -/
theorem phaseGroup_generator_domain_eq_top : phaseGroup.generator.domain = ⊤ := by
  ext x
  simp only [Submodule.mem_top, iff_true]
  refine ⟨((1 : ℝ) : ℂ) • x, ?_⟩
  have h : ∀ t : ℝ, ((t : ℂ) * Complex.I)⁻¹ • ((phaseGroup.U t).toClm x - x)
      = stoneQuotFun t 1 • x := by
    intro t
    have he : Complex.exp ((t : ℂ) * Complex.I) = expFun t 1 := by
      unfold expFun; push_cast; ring_nf
    simp only [phaseGroup, phaseUnitary, ContinuousLinearMap.smul_apply,
      ContinuousLinearMap.id_apply, he, stoneQuotFun, ← smul_smul, sub_smul, one_smul]
  simp only [h]
  exact (stoneQuotFun_tendsto 1).smul_const x

/-- MUTANT B refuted: domain agreement of the generators does NOT force group equality —
the phase group and the trivial group on `ℂ` both have generator domain `⊤` and differ. -/
theorem eq_of_generator_domain_eq_MUT_refuted :
    ¬ (∀ G₁ G₂ : StronglyContUnitaryGroup ℂ,
        G₁.generator.domain = G₂.generator.domain → G₁ = G₂) :=
  fun h => phaseGroup_ne_trivialGroup (h _ _ (by
    rw [phaseGroup_generator_domain_eq_top, trivialGroup_generator_domain_eq_top]))

end PhysProof.StronglyContUnitaryGroup

#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq_MUT_refuted
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_domain_eq_MUT_refuted
