-- UNIT C probe 3 (NEGATIVE CONTROL): the CODEX runner's sign-flipped mutant, rebuilt on OURS.
-- Expected: FAILS at the final `simpa` (type mismatch), and assert_pure_kernel reports sorryAx.
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
open MeasureTheory Filter
namespace PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
theorem strongConvergenceExtracted (E : BorelPVM H)
    {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hmG : Measurable G) (hbG : ∀ t, ‖G t‖ ≤ C)
    (hlim : ∀ t, Tendsto (fun n => g n t) atTop (nhds (G t))) (x : H) :
    Tendsto (fun n => offDiagOpB E (g n) (hmeas n) (hbdd n) x)
      atTop (nhds (-(offDiagOpB E G hmG hbG x))) := by
  have hmd : ∀ n, Measurable (fun t => g n t - G t) :=
    fun n => (hmeas n).sub hmG
  have hbd : ∀ n t, ‖g n t - G t‖ ≤ 2 * C := by
    intro n t
    calc
      ‖g n t - G t‖ ≤ ‖g n t‖ + ‖G t‖ := norm_sub_le _ _
      _ ≤ C + C := add_le_add (hbdd n t) (hbG t)
      _ = 2 * C := by ring
  have hsq (n : ℕ) :
      ‖offDiagOpB E (g n) (hmeas n) (hbdd n) x - offDiagOpB E G hmG hbG x‖ ^ 2
        = ∫ t, ‖g n t - G t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
    have h := norm_offDiagOpB_apply_sq E (fun t => g n t - G t) (hmd n) (hbd n) x
    rw [offDiagOpB_sub E (g n) G (hmeas n) (hbdd n) hmG hbG (hmd n) (hbd n)] at h
    exact h
  have hi : Tendsto
      (fun n => ∫ t, ‖g n t - G t‖ ^ 2 ∂(scalarPVMMeasureB E x)) atTop
      (nhds (∫ _t, (0 : ℝ) ∂(scalarPVMMeasureB E x))) := by
    apply tendsto_integral_of_dominated_convergence (fun _ => (2 * C) ^ 2)
    · exact fun n => ((hmd n).norm.pow_const 2).aestronglyMeasurable
    · exact integrable_const _
    · refine fun n => Eventually.of_forall (fun t => ?_)
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hbd n t) 2
    · refine Eventually.of_forall (fun t => ?_)
      simpa using (((hlim t).sub
        (tendsto_const_nhds : Tendsto (fun _n : ℕ => G t) atTop (nhds (G t)))).norm.pow 2)
  have hnormsq : Tendsto
      (fun n => ‖offDiagOpB E (g n) (hmeas n) (hbdd n) x -
        offDiagOpB E G hmG hbG x‖ ^ 2) atTop (nhds 0) := by
    simpa only [hsq, integral_zero] using hi
  apply tendsto_iff_dist_tendsto_zero.mpr
  have hnorm := (Real.continuous_sqrt.tendsto 0).comp hnormsq
  simpa only [Function.comp_def, Real.sqrt_sq_eq_abs, abs_norm, Real.sqrt_zero,
    dist_eq_norm] using hnorm


end PhysProof.BorelPVM
assert_pure_kernel PhysProof.BorelPVM.strongConvergenceExtracted
