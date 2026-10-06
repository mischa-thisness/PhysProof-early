import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! M3c falsity control: "equal generator domains ⇒ equal groups" is FALSE on ℂ, where every
generator domain is ⊤ (a dense submodule of the field ℂ over itself). -/
namespace PhysProof
namespace StronglyContUnitaryGroup

theorem generator_domain_eq_top_on_C (G : StronglyContUnitaryGroup ℂ) :
    G.generator.domain = ⊤ := by
  rcases Ideal.eq_bot_or_top (G.generator.domain : Ideal ℂ) with h | h
  · exfalso
    have hd := G.generator.domain_dense
    have h' : (G.generator.domain : Set ℂ) = ({0} : Set ℂ) := by
      rw [show G.generator.domain = ⊥ from h, Submodule.bot_coe]
    rw [h'] at hd
    have h1 : (1 : ℂ) ∈ closure ({0} : Set ℂ) := by rw [hd.closure_eq]; trivial
    rw [closure_singleton, Set.mem_singleton_iff] at h1
    exact one_ne_zero h1
  · exact h

theorem m3c_refuted :
    ¬ ∀ (G₁ G₂ : StronglyContUnitaryGroup ℂ),
      G₁.generator.domain = G₂.generator.domain → G₁ = G₂ := by
  intro hm
  exact phaseGroup_ne_trivialGroup
    (hm _ _ (by rw [generator_domain_eq_top_on_C, generator_domain_eq_top_on_C]))

#print axioms m3c_refuted
end StronglyContUnitaryGroup
end PhysProof
