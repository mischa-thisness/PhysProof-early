import Mathlib.Analysis.Normed.Group.Tannery
import Mathlib.Analysis.CStarAlgebra.Exponential
import Mathlib.Analysis.Normed.Operator.Bilinear
import PhysProof.Util.AssertPureKernel

/-!
# Strong exponential continuity under a uniform operator bound

The bound is used for varying vectors, powers, and a uniform exponential-series
majorant. Limits are taken along an arbitrary filter; no separability is required.
-/

noncomputable section
open Filter NormedSpace
open scoped Topology

namespace PhysProof.StrongExponentialApproximation
variable {H : Type*} [NormedAddCommGroup H] [NormedSpace ℂ H]
  {α : Type*} {l : Filter α}

/-- A uniform norm bound allows simultaneous strong convergence and varying vectors. -/
theorem tendsto_apply_of_bound (T : α → H →L[ℂ] H) (T₀ : H →L[ℂ] H)
    (hT : ∀ v, Tendsto (fun a => T a v) l (𝓝 (T₀ v)))
    {C : ℝ} (hC : 0 ≤ C) (hbound : ∀ a, ‖T a‖ ≤ C)
    {v : α → H} {v₀ : H} (hv : Tendsto v l (𝓝 v₀)) :
    Tendsto (fun a => T a (v a)) l (𝓝 (T₀ v₀)) := by
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  have hp : 0 < C + 1 := by positivity
  filter_upwards [Metric.tendsto_nhds.mp hv (ε / (2 * (C + 1))) (by positivity),
    Metric.tendsto_nhds.mp (hT v₀) (ε / 2) (by positivity)] with a ha hb
  have he : dist (T a (v a)) (T a v₀) ≤ C * dist (v a) v₀ := by
    rw [dist_eq_norm, ← map_sub, dist_eq_norm]
    exact ((T a).le_opNorm _).trans (mul_le_mul_of_nonneg_right (hbound a) (norm_nonneg _))
  have hh : C * dist (v a) v₀ < ε / 2 := by
    have h := (mul_lt_mul_of_pos_left ha hp)
    have hc : (C + 1) * (ε / (2 * (C + 1))) = ε / 2 := by field_simp
    rw [hc] at h
    nlinarith [(dist_nonneg : 0 ≤ dist (v a) v₀)]
  exact (dist_triangle _ (T a v₀) _).trans_lt (add_lt_add (he.trans_lt hh) hb) |>.trans_eq
    (by ring)

/-- Every fixed power preserves strong convergence on a uniformly bounded family. -/
theorem tendsto_pow_apply (T : α → H →L[ℂ] H) (T₀ : H →L[ℂ] H)
    (hT : ∀ v, Tendsto (fun a => T a v) l (𝓝 (T₀ v)))
    {C : ℝ} (hC : 0 ≤ C) (hbound : ∀ a, ‖T a‖ ≤ C) (k : ℕ) (v : H) :
    Tendsto (fun a => (T a ^ k) v) l (𝓝 ((T₀ ^ k) v)) := by
  induction k with
  | zero => exact tendsto_const_nhds
  | succ k ih =>
    simpa only [pow_succ', ContinuousLinearMap.mul_apply] using
      tendsto_apply_of_bound T T₀ hT hC hbound ih

variable [CompleteSpace H]

/-- The actual operator exponential series evaluated on a vector. -/
theorem exp_apply_eq_tsum (T : H →L[ℂ] H) (v : H) :
    (exp T) v = ∑' k : ℕ, ((k.factorial : ℂ)⁻¹) • (T ^ k) v := by
  exact ((ContinuousLinearMap.apply ℂ H v).hasSum
    (exp_series_hasSum_exp' (𝕂 := ℂ) T)).tsum_eq.symm

/-- The actual Banach-algebra exponential is strongly continuous on bounded families. -/
theorem tendsto_exp_apply_of_uniform_bound (T : α → H →L[ℂ] H) (T₀ : H →L[ℂ] H)
    (hT : ∀ v, Tendsto (fun a => T a v) l (𝓝 (T₀ v)))
    {C : ℝ} (hC : 0 ≤ C) (hbound : ∀ a, ‖T a‖ ≤ C) (v : H) :
    Tendsto (fun a => (exp (T a)) v) l (𝓝 ((exp T₀) v)) := by
  have hs : Summable (fun k : ℕ => (k.factorial : ℝ)⁻¹ * C ^ k * ‖v‖) := by
    simpa only [norm_smul, norm_inv, Real.norm_natCast, norm_pow,
      Real.norm_of_nonneg hC] using (norm_expSeries_summable' (𝕂 := ℝ) C).mul_right ‖v‖
  have ht := tendsto_tsum_of_dominated_convergence hs
    (fun k : ℕ => (tendsto_pow_apply T T₀ hT hC hbound k v).const_smul ((k.factorial : ℂ)⁻¹))
    (Eventually.of_forall (fun a k => show
      ‖((k.factorial : ℂ)⁻¹) • (T a ^ k) v‖ ≤ (k.factorial : ℝ)⁻¹ * C ^ k * ‖v‖ by
      rw [norm_smul, norm_inv, Complex.norm_natCast]
      calc
        _ ≤ (k.factorial : ℝ)⁻¹ * (‖T a ^ k‖ * ‖v‖) := by
          gcongr
          exact (T a ^ k).le_opNorm v
        _ ≤ (k.factorial : ℝ)⁻¹ * (‖T a‖ ^ k * ‖v‖) := by
          gcongr
          cases k with
          | zero => exact ContinuousLinearMap.norm_id_le
          | succ k => exact norm_pow_le' (T a) (Nat.succ_pos k)
        _ ≤ (k.factorial : ℝ)⁻¹ * (C ^ k * ‖v‖) := by
          gcongr
          exact hbound a
        _ = _ := (mul_assoc _ _ _).symm))
  simpa only [exp_apply_eq_tsum] using ht

#check @tendsto_exp_apply_of_uniform_bound
assert_pure_kernel tendsto_apply_of_bound
assert_pure_kernel tendsto_pow_apply
assert_pure_kernel exp_apply_eq_tsum
assert_pure_kernel tendsto_exp_apply_of_uniform_bound
#print axioms tendsto_exp_apply_of_uniform_bound

end PhysProof.StrongExponentialApproximation
