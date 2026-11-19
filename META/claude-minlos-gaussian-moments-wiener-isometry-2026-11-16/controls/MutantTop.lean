import PhysProof.Analysis.Measure.GaussianCylindricalMoments
open MeasureTheory ProbabilityTheory
open scoped ENNReal
namespace PhysProof.CylindricalMeasure
-- Mutant M1: drop `hp : p ≠ ∞` from memLp_eval_of_extends_gaussian (claim L^∞ too),
-- with the original proof script.
theorem mutant_memLp_eval_top {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]
    (B : LinearMap.BilinForm ℝ E) (hsymm : ∀ f g, B f g = B g f) (hpos : ∀ f, 0 ≤ B f f)
    {ν : Measure (WeakDual ℝ E)} (hν : Extends ν (gaussian B hsymm hpos)) (f : E) :
    MemLp (fun ω : WeakDual ℝ E => ω f) ∞ ν := by
  have h := memLp_id_gaussianReal' (μ := 0) (v := (B f f).toNNReal) ∞ (by simp)
  rw [← map_eval_of_extends_gaussian B hsymm hpos hν f] at h
  exact (memLp_map_measure_iff aestronglyMeasurable_id
    (WeakDual.measurable_eval f).aemeasurable).1 h
end PhysProof.CylindricalMeasure
