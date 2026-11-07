import DensityLeafExpMoments
open PhysProof.DensityRoute MeasureTheory
/-- Instrument control: same statement, planted sorry. `#print axioms` must show sorryAx. -/
theorem planted_sorry {h : E3 → ℝ} (hc : Continuous h) {R : ℝ}
    (hm : ∀ a : E3, ∫ x in Metric.closedBall (0 : E3) R, Real.exp (inner ℝ a x) * h x = 0) :
    ∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by sorry
#print axioms planted_sorry
/-- Instrument control: a false widening of the leaf must be rejected by the elaborator. -/
theorem mutant_all_of_space {h : E3 → ℝ} (hc : Continuous h) {R : ℝ}
    (hm : ∀ a : E3, ∫ x in Metric.closedBall (0 : E3) R, Real.exp (inner ℝ a x) * h x = 0) :
    ∀ x, h x = 0 := eq_zero_of_exp_moments hc hm
