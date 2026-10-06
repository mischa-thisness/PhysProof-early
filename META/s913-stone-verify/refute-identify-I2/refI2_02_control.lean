import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! refute-identify-I2, probe 02: FALSITY CONTROL.

Mutant of `refI2_generator_eq_of_spectral` with the `hG` binder dropped — "every strongly
continuous unitary group has generator `A`". Kernel-refuted on `H = ℂ` via the tree's two
distinct groups `phaseGroup ≠ trivialGroup` and `eq_of_generator_eq`. This shows the
identification of F-I2 is carried by `hG` (the orbit agreement), not by the group type. -/

namespace PhysProof

theorem refI2_mutant_no_hG_refuted :
    ¬ (∀ (A : UnboundedOperator ℂ) (G : StronglyContUnitaryGroup ℂ), G.generator = A) := by
  intro h
  exact StronglyContUnitaryGroup.phaseGroup_ne_trivialGroup
    (StronglyContUnitaryGroup.eq_of_generator_eq _ _
      ((h _ StronglyContUnitaryGroup.phaseGroup).trans
        (h StronglyContUnitaryGroup.phaseGroup.generator
          StronglyContUnitaryGroup.trivialGroup).symm))

/-- Second control: the E-free conclusion is NOT a tautology of `[Nontrivial H]` alone —
"every group equals `stonesEquivB ⟨A, hsa⟩`" is refuted the same way. -/
theorem refI2_mutant_all_groups_eq_refuted :
    ¬ (∀ (A : UnboundedOperator ℂ) (hsa : A.IsSelfAdjoint) (G : StronglyContUnitaryGroup ℂ),
        G = stonesEquivB ⟨A, hsa⟩) := by
  intro h
  exact StronglyContUnitaryGroup.phaseGroup_ne_trivialGroup
    ((h _ (stones_theorem_reverse StronglyContUnitaryGroup.phaseGroup) _).trans
      (h StronglyContUnitaryGroup.phaseGroup.generator
        (stones_theorem_reverse StronglyContUnitaryGroup.phaseGroup)
        StronglyContUnitaryGroup.trivialGroup).symm)

#print axioms refI2_mutant_no_hG_refuted
#print axioms refI2_mutant_all_groups_eq_refuted

end PhysProof
