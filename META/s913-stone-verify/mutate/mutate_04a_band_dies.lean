import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
/-! M4: BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero — verbatim _m + band mutants with the
ORIGINAL proof. Expected: _m compiles (kernel three); mutants error INSIDE their declarations. -/
namespace PhysProof
namespace BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem mem_resolventSet_of_proj_Ioo_eq_zero_m (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    ((l : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  set T := unbOperatorB E idℂ idℂ_measurable with hT
  set R := offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε)
    with hR
  have hleft : ∀ x : T.domain, R (T.shiftByScalar (l : ℂ) x) = (x : H) := by
    intro x
    show R (unbOpB E idℂ idℂ_measurable (x : H) - (l : ℂ) • (x : H)) = (x : H)
    exact bandInv_left_inverse E l ε hε h0 x.2
  have hmem : ∀ y : H, R y ∈ T.domain := fun y => mem_unbDomainB_bandInvSym E l ε hε y
  have hright : ∀ y : H, T.shiftByScalar (l : ℂ) ⟨R y, hmem y⟩ = y := by
    intro y
    show unbOpB E idℂ idℂ_measurable (R y) - (l : ℂ) • R y = y
    exact bandInv_right_inverse E l ε hε h0 y
  rw [UnboundedOperator.resolventSet, Set.mem_setOf_eq]
  refine ⟨⟨fun x₁ x₂ h => ?_, fun y => ⟨⟨R y, hmem y⟩, hright y⟩⟩,
    R, fun y => ⟨⟨R y, hmem y⟩, hright y, rfl⟩⟩
  apply Subtype.ext
  calc (x₁ : H) = R (T.shiftByScalar (l : ℂ) x₁) := (hleft x₁).symm
    _ = R (T.shiftByScalar (l : ℂ) x₂) := by rw [h]
    _ = (x₂ : H) := hleft x₂
#print axioms mem_resolventSet_of_proj_Ioo_eq_zero_m

/-- M4a: band → right half-band (l, l+ε) -/
theorem m4a_dies (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo l (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    ((l : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  set T := unbOperatorB E idℂ idℂ_measurable with hT
  set R := offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε)
    with hR
  have hleft : ∀ x : T.domain, R (T.shiftByScalar (l : ℂ) x) = (x : H) := by
    intro x
    show R (unbOpB E idℂ idℂ_measurable (x : H) - (l : ℂ) • (x : H)) = (x : H)
    exact bandInv_left_inverse E l ε hε h0 x.2
  have hmem : ∀ y : H, R y ∈ T.domain := fun y => mem_unbDomainB_bandInvSym E l ε hε y
  have hright : ∀ y : H, T.shiftByScalar (l : ℂ) ⟨R y, hmem y⟩ = y := by
    intro y
    show unbOpB E idℂ idℂ_measurable (R y) - (l : ℂ) • R y = y
    exact bandInv_right_inverse E l ε hε h0 y
  rw [UnboundedOperator.resolventSet, Set.mem_setOf_eq]
  refine ⟨⟨fun x₁ x₂ h => ?_, fun y => ⟨⟨R y, hmem y⟩, hright y⟩⟩,
    R, fun y => ⟨⟨R y, hmem y⟩, hright y, rfl⟩⟩
  apply Subtype.ext
  calc (x₁ : H) = R (T.shiftByScalar (l : ℂ) x₁) := (hleft x₁).symm
    _ = R (T.shiftByScalar (l : ℂ) x₂) := by rw [h]
    _ = (x₂ : H) := hleft x₂

/-- M4b: band → displaced band (l+ε, l+2ε) -/
theorem m4b_dies (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l + ε) (l + 2 * ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    ((l : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  set T := unbOperatorB E idℂ idℂ_measurable with hT
  set R := offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε)
    with hR
  have hleft : ∀ x : T.domain, R (T.shiftByScalar (l : ℂ) x) = (x : H) := by
    intro x
    show R (unbOpB E idℂ idℂ_measurable (x : H) - (l : ℂ) • (x : H)) = (x : H)
    exact bandInv_left_inverse E l ε hε h0 x.2
  have hmem : ∀ y : H, R y ∈ T.domain := fun y => mem_unbDomainB_bandInvSym E l ε hε y
  have hright : ∀ y : H, T.shiftByScalar (l : ℂ) ⟨R y, hmem y⟩ = y := by
    intro y
    show unbOpB E idℂ idℂ_measurable (R y) - (l : ℂ) • R y = y
    exact bandInv_right_inverse E l ε hε h0 y
  rw [UnboundedOperator.resolventSet, Set.mem_setOf_eq]
  refine ⟨⟨fun x₁ x₂ h => ?_, fun y => ⟨⟨R y, hmem y⟩, hright y⟩⟩,
    R, fun y => ⟨⟨R y, hmem y⟩, hright y, rfl⟩⟩
  apply Subtype.ext
  calc (x₁ : H) = R (T.shiftByScalar (l : ℂ) x₁) := (hleft x₁).symm
    _ = R (T.shiftByScalar (l : ℂ) x₂) := by rw [h]
    _ = (x₂ : H) := hleft x₂

/-- M4c: conclusion point l → l + ε (the band's endpoint) -/
theorem m4c_dies (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    ((l + ε : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  set T := unbOperatorB E idℂ idℂ_measurable with hT
  set R := offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε)
    with hR
  have hleft : ∀ x : T.domain, R (T.shiftByScalar (l : ℂ) x) = (x : H) := by
    intro x
    show R (unbOpB E idℂ idℂ_measurable (x : H) - (l : ℂ) • (x : H)) = (x : H)
    exact bandInv_left_inverse E l ε hε h0 x.2
  have hmem : ∀ y : H, R y ∈ T.domain := fun y => mem_unbDomainB_bandInvSym E l ε hε y
  have hright : ∀ y : H, T.shiftByScalar (l : ℂ) ⟨R y, hmem y⟩ = y := by
    intro y
    show unbOpB E idℂ idℂ_measurable (R y) - (l : ℂ) • R y = y
    exact bandInv_right_inverse E l ε hε h0 y
  rw [UnboundedOperator.resolventSet, Set.mem_setOf_eq]
  refine ⟨⟨fun x₁ x₂ h => ?_, fun y => ⟨⟨R y, hmem y⟩, hright y⟩⟩,
    R, fun y => ⟨⟨R y, hmem y⟩, hright y, rfl⟩⟩
  apply Subtype.ext
  calc (x₁ : H) = R (T.shiftByScalar (l : ℂ) x₁) := (hleft x₁).symm
    _ = R (T.shiftByScalar (l : ℂ) x₂) := by rw [h]
    _ = (x₂ : H) := hleft x₂

end BorelPVM
end PhysProof
