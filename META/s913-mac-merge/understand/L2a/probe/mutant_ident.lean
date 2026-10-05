import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! NEGATIVE CONTROL for the L2a probes: these MUST fail. -/
noncomputable section
namespace PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
namespace BorelPVM
-- mutant 1: wrong time parameter, by rfl
example (E : BorelPVM H) : stoneOpB E 1 = stoneOpB E 0 := rfl
-- mutant 2: THEIRS' argument order against OURS' norm_offDiagOpB_sub_unbOpB_sq
example (E : BorelPVM H) (g f : ℝ → ℂ) {C : ℝ} (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C)
    (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) :
    ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2 =
      ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x) :=
  norm_offDiagOpB_sub_unbOpB_sq E g f hg hgb hf hx
end BorelPVM
-- mutant 3: uniqueness without the hypothesis
example (G K : StronglyContUnitaryGroup H) : G = K := StronglyContUnitaryGroup.eq_of_generator_eq G K rfl
end PhysProof
