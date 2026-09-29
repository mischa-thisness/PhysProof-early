
/-! ## Rule-6 mutation control: the sign-flipped skeptic headline is kernel-refuted -/

namespace PhysProof
namespace BorelPVM

/-- The mutant `generator (e^{itδ_a}) = (−a)·id` is FALSE: at `a = 1`, `x = 1` on `ℂ` it
would give `1 = -1`. -/
theorem generator_stoneGroupB_dirac_apply_MUT_refuted :
    ¬ (∀ (a : ℝ) (x : ℂ),
        (stoneGroupB (dirac a)).generator.toFun ⟨x, mem_generator_domain_dirac a x⟩
          = ((-a : ℝ) : ℂ) • x) := by
  intro hmut
  have h := hmut 1 1
  rw [generator_stoneGroupB_dirac_apply] at h
  norm_num at h

end BorelPVM
end PhysProof

/-! ## Skeptic headline axioms -/
#print axioms PhysProof.BorelPVM.generator_stoneGroupB_dirac_apply
#print axioms PhysProof.BorelPVM.stonesEquivB_diracOpB
#print axioms PhysProof.BorelPVM.stonesEquivB_diracOpB_one_ne_two
#print axioms PhysProof.BorelPVM.stone_map_unique
#print axioms PhysProof.proved_has_axiom_type
#print axioms PhysProof.axiom_statement_from_proved
#print axioms PhysProof.BorelPVM.generator_stoneGroupB_MUT_refuted
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq_MUT_refuted
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_domain_eq_MUT_refuted
#print axioms PhysProof.BorelPVM.generator_stoneGroupB_dirac_apply_MUT_refuted
