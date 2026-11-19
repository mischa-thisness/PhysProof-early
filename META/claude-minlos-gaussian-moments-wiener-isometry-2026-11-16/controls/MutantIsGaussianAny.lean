import PhysProof.Analysis.Measure.GaussianCylindricalMoments
open MeasureTheory ProbabilityTheory
namespace PhysProof.CylindricalMeasure
-- Mutant M5: drop the `Extends ν (gaussian B ..)` hypothesis from
-- isGaussian_of_extends_gaussian (claim: every probability measure on a weak dual is
-- Gaussian). The proof script keeps the representation step; what remains is the
-- false content, the law of omega -> omega f being a real Gaussian.
theorem mutant_isGaussian_any {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]
    (ν : Measure (WeakDual ℝ E)) [IsProbabilityMeasure ν] : IsGaussian ν := by
  refine ⟨fun L => ?_⟩
  obtain ⟨f, hf⟩ := WeakDual.exists_eq_eval_of_strongDual L
  have hL : (⇑L : WeakDual ℝ E → ℝ) = fun ω => ω f := funext hf
  rw [hL]
end PhysProof.CylindricalMeasure
