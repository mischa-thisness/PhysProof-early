import Mathlib.Analysis.Distribution.SchwartzSpace.Basic
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension
import PhysProof.Util.AssertPureKernel

/-!
# Compact smooth functions as restrictions to a graph

A smooth compactly supported function on a real normed vector space
extends to a Schwartz function on one extra real coordinate, along any continuous
graph. A time cutoff equal to one over the compact support supplies the extension.
This is an analytic ingredient for density of free-field mass-shell restrictions;
it uses no field, representation, or spectral assumption.
-/

noncomputable section
open Set Function
open scoped ContDiff

namespace PhysProof.GraphRestrictionDensity

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- Every compact smooth function is the restriction of a Schwartz function to
    the graph of a continuous real function. The graph need not be linear. -/
theorem exists_schwartz_extension (a : E → ℝ) (ha : Continuous a)
    (g : E → ℂ) (hg : HasCompactSupport g) (hgs : ContDiff ℝ ∞ g) :
    ∃ F : SchwartzMap (ℝ × E) ℂ, ∀ x, F (a x, x) = g x := by
  obtain ⟨R, hR, hbound⟩ := (hg.image ha).isBounded.exists_pos_norm_le
  let b : ContDiffBump (0 : ℝ) := ⟨R, R + 1, hR, by linarith⟩
  let F : ℝ × E → ℂ := fun z => (b z.1 : ℂ) * g z.2
  have hFc : HasCompactSupport F := by
    apply HasCompactSupport.of_support_subset_isCompact (b.hasCompactSupport.prod hg)
    intro z hz
    have hne : (b z.1 : ℂ) * g z.2 ≠ 0 := hz
    exact ⟨subset_tsupport b (Complex.ofReal_ne_zero.mp (mul_ne_zero_iff.mp hne).1),
      subset_tsupport g (mul_ne_zero_iff.mp hne).2⟩
  have hFs : ContDiff ℝ ∞ F :=
    (Complex.ofRealCLM.contDiff.comp (b.contDiff.comp contDiff_fst)).mul
      (hgs.comp contDiff_snd)
  refine ⟨hFc.toSchwartzMap hFs, ?_⟩
  intro x
  change (b (a x) : ℂ) * g x = g x
  by_cases hx : g x = 0
  · simp [hx]
  · have hb : b (a x) = 1 := b.one_of_mem_closedBall (by
      simpa only [Metric.mem_closedBall, dist_zero_right] using
        hbound (a x) (mem_image_of_mem a (subset_tsupport g hx)))
    simp [hb]

private def controlBump : ContDiffBump (0 : ℝ) := ⟨1, 2, by norm_num, by norm_num⟩

/-- A genuinely nonlinear graph admits an extension of a nonzero compact
    packet, with its central value exactly preserved. -/
theorem nonlinear_graph_nonzero_control :
    ∃ F : SchwartzMap (ℝ × ℝ) ℂ,
      (∀ x : ℝ, F (x ^ 2, x) = (controlBump x : ℂ)) ∧ F (0, 0) = 1 := by
  have hg : HasCompactSupport (fun x : ℝ => (controlBump x : ℂ)) :=
    controlBump.hasCompactSupport.comp_left (g := fun y : ℝ => (y : ℂ)) (by simp)
  obtain ⟨F, hF⟩ := exists_schwartz_extension (fun x : ℝ => x ^ 2)
    (continuous_id.pow 2) _ hg (Complex.ofRealCLM.contDiff.comp controlBump.contDiff)
  refine ⟨F, hF, ?_⟩
  have hb : controlBump 0 = 1 := controlBump.one_of_mem_closedBall (by
    simp [controlBump, Metric.mem_closedBall])
  simpa [hb] using hF 0

assert_pure_kernel nonlinear_graph_nonzero_control

#check @exists_schwartz_extension
assert_pure_kernel exists_schwartz_extension

end PhysProof.GraphRestrictionDensity
