import DensityDefs
import Mathlib.Topology.ContinuousMap.StoneWeierstrass
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Integral.IntegrableOn
import Mathlib.MeasureTheory.Measure.OpenPos

/-! LEAF M. Exponential moments on a closed ball determine a continuous function on the ball. -/

noncomputable section
open MeasureTheory

namespace PhysProof.DensityRoute

theorem eq_zero_of_exp_moments {h : E3 → ℝ} (hc : Continuous h) {R : ℝ}
    (hm : ∀ a : E3, ∫ x in Metric.closedBall (0 : E3) R, Real.exp (inner ℝ a x) * h x = 0) :
    ∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by
  sorry

#print axioms eq_zero_of_exp_moments

end PhysProof.DensityRoute
