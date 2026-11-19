import PhysProof.Analysis.Measure.GaussianCylindricalMoments
open MeasureTheory ProbabilityTheory
namespace PhysProof.CylindricalMeasure
-- Mutant M3: drop the `Extends` hypothesis from the second-moment identity
-- (any probability measure on the weak dual).
theorem mutant_second_moment_any {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]
    (B : LinearMap.BilinForm ℝ E) (hsymm : ∀ f g, B f g = B g f) (hpos : ∀ f, 0 ≤ B f f)
    (ν : Measure (WeakDual ℝ E)) [IsProbabilityMeasure ν] (f g : E) :
    ∫ ω, ω f * ω g ∂ν = B f g := by
  rw [integral_eval_mul_eval_of_extends_gaussian B hsymm hpos (ν := ν)]
end PhysProof.CylindricalMeasure
