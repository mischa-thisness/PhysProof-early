
/-! ## Rule-6 MUTANT of the skeptic headline (EXPECTED TO FAIL): sign of the generator flipped -/

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem generator_stoneGroupB_dirac_apply_MUT (a : ℝ) (x : H) :
    (stoneGroupB (dirac a)).generator.toFun ⟨x, mem_generator_domain_dirac a x⟩
      = ((-a : ℝ) : ℂ) • x :=
  tendsto_nhds_unique (mem_generator_domain_dirac a x).choose_spec (tendsto_diffQuot_dirac a x)

end BorelPVM
end PhysProof
