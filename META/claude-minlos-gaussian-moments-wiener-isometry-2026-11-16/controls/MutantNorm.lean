import PhysProof.Analysis.Measure.GaussianCylindricalMoments
open MeasureTheory ProbabilityTheory
namespace PhysProof.CylindricalMeasure
-- Mutant M2: the naive "norm = variance" ‖W f‖ = B f f (square dropped).
theorem mutant_norm_wienerMap {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]
    (B : LinearMap.BilinForm ℝ E) (hsymm : ∀ f g, B f g = B g f) (hpos : ∀ f, 0 ≤ B f f)
    {ν : Measure (WeakDual ℝ E)} (hν : Extends ν (gaussian B hsymm hpos)) (f : E) :
    ‖wienerMap B hsymm hpos hν f‖ = B f f := by
  rw [norm_wienerMap]
  first
  | rfl
  | (simp; done)
  | (nlinarith [hpos f, Real.sqrt_nonneg (B f f), Real.sq_sqrt (hpos f)])
end PhysProof.CylindricalMeasure
