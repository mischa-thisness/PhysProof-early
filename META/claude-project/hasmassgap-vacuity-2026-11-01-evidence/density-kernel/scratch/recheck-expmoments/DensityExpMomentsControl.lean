import DensityLeafExpMoments
import Mathlib.Analysis.InnerProductSpace.PiL2

/-! Controls for `eq_zero_of_exp_moments`. Not part of the chain. -/

noncomputable section
open MeasureTheory

namespace PhysProof.DensityRoute

/-- Statement pin: the leaf's exact statement, retyped independently of the leaf file. -/
theorem exp_moments_pin {h : E3 → ℝ} (hc : Continuous h) {R : ℝ}
    (hm : ∀ a : E3, ∫ x in Metric.closedBall (0 : E3) R, Real.exp (inner ℝ a x) * h x = 0) :
    ∀ x ∈ Metric.ball (0 : E3) R, h x = 0 :=
  eq_zero_of_exp_moments hc hm

/-- The hypothesis is not a junk-zero integral: for `h = 1`, `a = 0`, the integral is the volume
of the unit ball, which is strictly positive. Proved directly, without the leaf. -/
theorem exp_moments_integral_one_pos :
    0 < ∫ x in Metric.closedBall (0 : E3) 1, Real.exp (inner ℝ (0 : E3) x) * (1 : ℝ) := by
  have h1 : ∀ x : E3, Real.exp (inner ℝ (0 : E3) x) * (1 : ℝ) = 1 := fun x => by simp
  simp_rw [h1]
  rw [setIntegral_const, smul_eq_mul, mul_one]
  have hpos : 0 < (volume : Measure E3) (Metric.closedBall (0 : E3) 1) :=
    Metric.measure_closedBall_pos _ _ one_pos
  have hfin : (volume : Measure E3) (Metric.closedBall (0 : E3) 1) ≠ ⊤ :=
    (isCompact_closedBall (0 : E3) 1).measure_lt_top.ne
  exact ENNReal.toReal_pos hpos.ne' hfin

/-- The leaf has content: it refutes the moment hypothesis for the constant function 1, and that
agrees with the direct computation above. -/
theorem exp_moments_hyp_fails_for_one :
    ¬ ∀ a : E3, ∫ x in Metric.closedBall (0 : E3) 1, Real.exp (inner ℝ a x) * (1 : ℝ) = 0 := by
  intro H
  have h0 := eq_zero_of_exp_moments (h := fun _ => (1 : ℝ)) continuous_const H 0 (by simp)
  exact one_ne_zero h0

/-- The ball in the conclusion cannot be widened to all of `E3`: `max (‖x‖ - 1) 0` is continuous,
satisfies every moment hypothesis at `R = 1`, and is nonzero at a point outside the ball. -/
theorem exp_moments_conclusion_is_local :
    ∃ h : E3 → ℝ, Continuous h ∧
      (∀ a : E3, ∫ x in Metric.closedBall (0 : E3) 1, Real.exp (inner ℝ a x) * h x = 0) ∧
      ∃ x, h x ≠ 0 := by
  refine ⟨fun x => max (‖x‖ - 1) 0, by fun_prop, ?_, EuclideanSpace.single 0 2, ?_⟩
  · intro a
    have hz : ∀ x ∈ Metric.closedBall (0 : E3) 1,
        Real.exp (inner ℝ a x) * max (‖x‖ - 1) 0 = 0 := by
      intro x hx
      have hx' : ‖x‖ ≤ 1 := by simpa using hx
      have : max (‖x‖ - 1) 0 = 0 := max_eq_right (by linarith)
      rw [this, mul_zero]
    rw [setIntegral_congr_fun measurableSet_closedBall hz]
    simp
  · have hn : ‖(EuclideanSpace.single 0 2 : E3)‖ = 2 := by
      simp
    simp only [hn]
    norm_num

#print axioms exp_moments_pin
#print axioms exp_moments_integral_one_pos
#print axioms exp_moments_hyp_fails_for_one
#print axioms exp_moments_conclusion_is_local

end PhysProof.DensityRoute
