-- L1 probe G (CODEX-only content, outside the requested merge): `section StrongBoundedConvergence`
-- of sourcehut/codex/session-replay-strong-convergence (BGC 1892-1986 at d9a7e1e9b), VERBATIM, on top
-- of OURS' BorelGradeCalculus (import BGC only; BGC's own scoping: lines 87-94 and 967).
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus

open Finset MeasureTheory

namespace PhysProof

namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open Set Filter

-- ===== BEGIN CODEX BGC 1892-1986 verbatim =====
section StrongBoundedConvergence

open Filter

/-- Pointwise convergence of uniformly bounded measurable symbols gives strong
convergence of their Borel spectral integrals: the outputs converge in norm for
each fixed state. The squared norm of the difference is a scalar integral;
dominated convergence applies with the bound `(2 * C) ^ 2` against the finite
scalar spectral measure of that state. This does not assert convergence in
operator norm, which pointwise symbol convergence does not imply.

This is the bounded-convergence step needed for strong continuity of the
Borel-grade exponential group in Stone's theorem. -/
theorem offDiagOpB_tendsto_strong (E : BorelPVM H)
    {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hmG : Measurable G) (hbG : ∀ t, ‖G t‖ ≤ C)
    (hlim : ∀ t, Tendsto (fun n => g n t) atTop (nhds (G t))) (x : H) :
    Tendsto (fun n => offDiagOpB E (g n) (hmeas n) (hbdd n) x)
      atTop (nhds (offDiagOpB E G hmG hbG x)) := by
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

#check @offDiagOpB_tendsto_strong

/-- A nonconstant sequence of symbols on a nonzero complex state: the gain
`2⁻ⁿ` tends to zero, and so does the filtered state. -/
example (E : BorelPVM ℂ) :
    Tendsto
      (fun n : ℕ => offDiagOpB E (fun _ : ℝ => Complex.ofReal ((1 / 2 : ℝ) ^ n))
        measurable_const (C := 1) (fun _ => by
          change ‖Complex.ofReal ((1 / 2 : ℝ) ^ n)‖ ≤ 1
          rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
          exact pow_le_one₀ (by norm_num) (by norm_num)) Complex.I)
      atTop (nhds 0) := by
  have hlim : ∀ t : ℝ, Tendsto (fun n : ℕ => Complex.ofReal ((1 / 2 : ℝ) ^ n)) atTop
      (nhds (0 : ℂ)) := fun _ => by
    simpa only [Function.comp_apply, Complex.ofReal_zero] using
      (Complex.continuous_ofReal.tendsto 0).comp
      (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2)
        (by norm_num : (1 / 2 : ℝ) < 1))
  simpa only [offDiagOpB_zero, ContinuousLinearMap.zero_apply] using
    offDiagOpB_tendsto_strong E (g := fun n _ => Complex.ofReal ((1 / 2 : ℝ) ^ n))
      (G := fun _ => 0) (fun _ => measurable_const)
      (C := 1) (fun n _ => by
        change ‖Complex.ofReal ((1 / 2 : ℝ) ^ n)‖ ≤ 1
        rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_one₀ (by norm_num) (by norm_num))
      measurable_const (fun _ => by simp) hlim Complex.I

/-- A nonzero complex limit fixes the sign of the conclusion. -/
example (E : BorelPVM ℂ) :
    Tendsto (fun _n : ℕ => offDiagOpB E (fun _ : ℝ => (1 : ℂ))
      measurable_const (C := 1) (fun _ => by simp) Complex.I) atTop
      (nhds Complex.I) := by
  simpa only [offDiagOpB_one, ContinuousLinearMap.one_apply] using
    offDiagOpB_tendsto_strong E (g := fun _ _ => (1 : ℂ)) (G := fun _ => 1)
      (fun _ => measurable_const)
      (C := 1) (fun _ _ => by simp) measurable_const (fun _ => by simp)
      (fun _ => tendsto_const_nhds) Complex.I


end StrongBoundedConvergence
-- ===== END =====

end BorelPVM

end PhysProof

#print axioms PhysProof.BorelPVM.offDiagOpB_tendsto_strong
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_tendsto_strong
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_strong
