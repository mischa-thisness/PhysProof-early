import Mathlib.Analysis.Distribution.SchwartzSpace.Basic
import Mathlib.Analysis.Calculus.BumpFunction.InnerProduct
import Mathlib.Analysis.Calculus.ContDiff.Bounds
import PhysProof.Util.AssertPureKernel

/-! Compact cutoffs preserving support and converging in the Schwartz topology. -/

noncomputable section
open Set Filter Metric
open scoped Topology ContDiff

namespace PhysProof.SchwartzCutoffApproximation

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E]

/-- The same fixed smooth bump is dilated for every cutoff. -/
def bump : ContDiffBump (0 : E) := ⟨1, 2, by norm_num, by norm_num⟩

def radius (n : ℕ) : ℝ := n + 1

theorem radius_ge_one (n : ℕ) : 1 ≤ radius n := by
  dsimp [radius]
  linarith [Nat.cast_nonneg (α := ℝ) n]

theorem radius_pos (n : ℕ) : 0 < radius n := lt_of_lt_of_le zero_lt_one (radius_ge_one n)

def dilation (n : ℕ) : E →L[ℝ] E := (radius n)⁻¹ • ContinuousLinearMap.id ℝ E

omit [FiniteDimensional ℝ E] in
theorem dilation_apply (n : ℕ) (x : E) : dilation n x = (radius n)⁻¹ • x := rfl

omit [FiniteDimensional ℝ E] in
theorem dilation_norm (n : ℕ) : ‖dilation (E := E) n‖ ≤ 1 := by
  calc
    ‖dilation (E := E) n‖ ≤ ‖(radius n)⁻¹‖ * 1 := by
      rw [dilation, norm_smul]
      gcongr
      exact ContinuousLinearMap.norm_id_le
    _ ≤ 1 := by
      rw [mul_one, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr (radius_pos n))]
      exact inv_le_one_of_one_le₀ (radius_ge_one n)

def multiplier (n : ℕ) (x : E) : ℝ := (bump (E := E) : E → ℝ) (dilation n x)

theorem multiplier_smooth (n : ℕ) : ContDiff ℝ ∞ (multiplier (E := E) n) :=
  (bump (E := E)).contDiff.comp (dilation n).contDiff

theorem multiplier_one (n : ℕ) {x : E} (hx : ‖x‖ ≤ radius n) : multiplier n x = 1 := by
  apply (bump (E := E)).one_of_mem_closedBall
  change dist ((radius n)⁻¹ • x) 0 ≤ 1
  rw [dist_zero_right, norm_smul, Real.norm_eq_abs,
    abs_of_pos (inv_pos.mpr (radius_pos n)), ← div_eq_inv_mul]
  exact (div_le_one (radius_pos n)).mpr hx

theorem multiplier_support (n : ℕ) :
    Function.support (multiplier (E := E) n) ⊆ Metric.closedBall 0 (2 * radius n) := by
  intro x hx
  have hb : dilation n x ∈ Function.support (bump (E := E) : E → ℝ) := hx
  rw [(bump (E := E)).support_eq] at hb
  change dist ((radius n)⁻¹ • x) 0 < 2 at hb
  rw [dist_zero_right, norm_smul, Real.norm_eq_abs,
    abs_of_pos (inv_pos.mpr (radius_pos n)), ← div_eq_inv_mul] at hb
  simpa only [Metric.mem_closedBall, dist_zero_right] using
    ((div_lt_iff₀ (radius_pos n)).mp hb).le

theorem multiplier_compact (n : ℕ) : HasCompactSupport (multiplier (E := E) n) :=
  (isCompact_closedBall 0 (2 * radius n)).of_isClosed_subset isClosed_closure
    (closure_minimal (multiplier_support n) isClosed_closedBall)

/-- Multiplication preserves support even when the supplied region is arbitrary. -/
def cutoff (n : ℕ) (f : SchwartzMap E ℝ) : SchwartzMap E ℝ :=
  ((multiplier_compact n).mul_right (f' := f)).toSchwartzMap
    ((multiplier_smooth n).mul (f.smooth ⊤))

theorem cutoff_apply (n : ℕ) (f : SchwartzMap E ℝ) (x : E) :
    cutoff n f x = multiplier n x * f x := rfl

theorem cutoff_compact (n : ℕ) (f : SchwartzMap E ℝ) :
    HasCompactSupport (cutoff n f : E → ℝ) := (multiplier_compact n).mul_right

theorem cutoff_support (n : ℕ) (f : SchwartzMap E ℝ) :
    Function.support (cutoff n f) ⊆
      Function.support f ∩ Metric.closedBall 0 (2 * radius n) := by
  intro x hx
  have he := mul_ne_zero_iff.mp hx
  exact ⟨he.2, multiplier_support n he.1⟩

theorem cutoff_support_region {O : Set E} (n : ℕ) (f : SchwartzMap E ℝ)
    (hf : Function.support f ⊆ O) :
    Function.support (cutoff n f) ⊆ O ∩ Metric.closedBall 0 (2 * radius n) := by
  intro x hx
  exact ⟨hf (cutoff_support n f hx).1, (cutoff_support n f hx).2⟩

theorem cutoff_eq_on_ball (n : ℕ) (f : SchwartzMap E ℝ) :
    EqOn (cutoff n f) f (Metric.closedBall 0 (radius n)) := by
  intro x hx
  rw [cutoff_apply, multiplier_one n (by simpa using hx), one_mul]

/-- A cutoff already agrees exactly when the test is supported in its inner ball. -/
theorem cutoff_eq_of_support_subset (n : ℕ) (f : SchwartzMap E ℝ)
    (hf : Function.support f ⊆ Metric.closedBall 0 (radius n)) : cutoff n f = f := by
  ext x
  by_cases hx : f x = 0
  · simp only [cutoff_apply, hx, mul_zero]
  · exact cutoff_eq_on_ball n f (hf hx)

/-- Compact tests are eventually fixed exactly, not merely approximated. -/
theorem eventually_cutoff_eq (f : SchwartzMap E ℝ) (hf : HasCompactSupport (f : E → ℝ)) :
    ∀ᶠ n : ℕ in atTop, cutoff n f = f := by
  obtain ⟨R, hR⟩ := Metric.isBounded_iff_subset_closedBall (0 : E) |>.mp hf.isCompact.isBounded
  obtain ⟨N, hN⟩ := exists_nat_gt R
  filter_upwards [eventually_ge_atTop N] with n hn
  apply cutoff_eq_of_support_subset
  intro x hx
  have hr := hR (subset_tsupport f hx)
  change dist x 0 ≤ radius n
  have hcast : (N : ℝ) ≤ n := by exact_mod_cast hn
  dsimp [radius]
  exact hr.trans (by linarith)

/-- Fixed derivative bounds for the one bump, independent of cutoff radius. -/
def derivativeBound (j : ℕ) : ℝ :=
  SchwartzMap.seminorm ℝ 0 j
    ((bump (E := E)).hasCompactSupport.toSchwartzMap (bump (E := E)).contDiff : SchwartzMap E ℝ)

theorem derivativeBound_nonneg (j : ℕ) : 0 ≤ derivativeBound (E := E) j :=
  apply_nonneg _ _

theorem multiplier_derivative_bound (n j : ℕ) (x : E) :
    ‖iteratedFDeriv ℝ j (multiplier n) x‖ ≤ derivativeBound (E := E) j := by
  change ‖iteratedFDeriv ℝ j ((bump (E := E) : E → ℝ) ∘ dilation n) x‖ ≤ _
  rw [(dilation n).iteratedFDeriv_comp_right
    ((bump (E := E)).contDiff : ContDiff ℝ ∞ (bump (E := E) : E → ℝ)) x
    (by exact_mod_cast (show (j : ℕ∞) ≤ ⊤ from le_top))]
  calc
    _ ≤ ‖iteratedFDeriv ℝ j (bump (E := E) : E → ℝ) (dilation n x)‖ *
        ∏ _ : Fin j, ‖dilation (E := E) n‖ :=
      ContinuousMultilinearMap.norm_compContinuousLinearMap_le _ _
    _ ≤ ‖iteratedFDeriv ℝ j (bump (E := E) : E → ℝ) (dilation n x)‖ * 1 := by
      gcongr
      exact Finset.prod_le_one₀ (fun _ _ => norm_nonneg _) (fun _ _ => dilation_norm n)
    _ ≤ derivativeBound (E := E) j := by
      rw [mul_one]
      exact SchwartzMap.norm_iteratedFDeriv_le_seminorm ℝ
        ((bump (E := E)).hasCompactSupport.toSchwartzMap (bump (E := E)).contDiff) j (dilation n x)

def errorMultiplier (n : ℕ) (x : E) : ℝ := multiplier n x - 1

theorem errorMultiplier_smooth (n : ℕ) : ContDiff ℝ ∞ (errorMultiplier (E := E) n) :=
  (multiplier_smooth n).sub contDiff_const

theorem errorMultiplier_derivative_bound (n j : ℕ) (x : E) :
    ‖iteratedFDeriv ℝ j (errorMultiplier n) x‖ ≤ derivativeBound (E := E) j + 1 := by
  have hj : ContDiff ℝ j (multiplier (E := E) n) :=
    (multiplier_smooth n).of_le (by exact_mod_cast (show (j : ℕ∞) ≤ ⊤ from le_top))
  change ‖iteratedFDeriv ℝ j (multiplier n - fun _ => (1 : ℝ)) x‖ ≤ _
  rw [iteratedFDeriv_sub_apply hj.contDiffAt contDiffAt_const]
  apply (norm_sub_le _ _).trans
  apply add_le_add (multiplier_derivative_bound n j x)
  cases j with
  | zero => simp
  | succ j => simp [iteratedFDeriv_succ_const]

/-- The extra polynomial weight provides one inverse-radius factor. -/
def errorBound (k j : ℕ) (f : SchwartzMap E ℝ) : ℝ :=
  ∑ i ∈ Finset.range (j + 1), (j.choose i : ℝ) * (derivativeBound (E := E) i + 1) *
    SchwartzMap.seminorm ℝ (k + 1) (j - i) f

theorem errorBound_nonneg (k j : ℕ) (f : SchwartzMap E ℝ) : 0 ≤ errorBound k j f := by
  apply Finset.sum_nonneg
  intro i _
  exact mul_nonneg (mul_nonneg (Nat.cast_nonneg _)
    (add_nonneg (derivativeBound_nonneg i) zero_le_one)) (apply_nonneg _ _)

theorem cutoff_error_coe (n : ℕ) (f : SchwartzMap E ℝ) :
    ⇑(cutoff n f - f) = fun x => errorMultiplier n x * f x := by
  ext x
  simp only [SchwartzMap.sub_apply, cutoff_apply, errorMultiplier]
  ring

/-- A quantitative estimate in every actual Schwartz seminorm. -/
theorem seminorm_error_le (n k j : ℕ) (f : SchwartzMap E ℝ) :
    SchwartzMap.seminorm ℝ k j (cutoff n f - f) ≤ errorBound k j f / radius n := by
  apply SchwartzMap.seminorm_le_bound ℝ k j _
    (div_nonneg (errorBound_nonneg k j f) (radius_pos n).le)
  intro x
  apply (le_div_iff₀ (radius_pos n)).mpr
  by_cases hx : ‖x‖ < radius n
  · have hz : ⇑(cutoff n f - f) =ᶠ[𝓝 x] (fun _ => (0 : ℝ)) := by
      filter_upwards [isOpen_ball.mem_nhds (show x ∈ ball 0 (radius n) by simpa using hx)]
        with y hy
      have he := cutoff_eq_on_ball n f (ball_subset_closedBall hy)
      simp only [SchwartzMap.sub_apply, he, sub_self]
    rw [(hz.iteratedFDeriv ℝ j).self_of_nhds]
    simpa using errorBound_nonneg k j f
  · have hR : radius n ≤ ‖x‖ := le_of_not_gt hx
    rw [cutoff_error_coe]
    have hj : (j : WithTop ℕ∞) ≤ ∞ := by
      exact_mod_cast (show (j : ℕ∞) ≤ ⊤ from le_top)
    have hprod := norm_iteratedFDeriv_mul_le
      (errorMultiplier_smooth n) (f.smooth ⊤) x hj
    calc
      ‖x‖ ^ k * ‖iteratedFDeriv ℝ j (fun y => errorMultiplier n y * f y) x‖ * radius n ≤
          ‖x‖ ^ (k + 1) * ‖iteratedFDeriv ℝ j
            (fun y => errorMultiplier n y * f y) x‖ := by
        rw [pow_succ]
        nlinarith [mul_nonneg (pow_nonneg (norm_nonneg x) k)
          (norm_nonneg (iteratedFDeriv ℝ j (fun y => errorMultiplier n y * f y) x))]
      _ ≤ ‖x‖ ^ (k + 1) * ∑ i ∈ Finset.range (j + 1), (j.choose i : ℝ) *
          ‖iteratedFDeriv ℝ i (errorMultiplier n) x‖ *
          ‖iteratedFDeriv ℝ (j - i) f x‖ := by gcongr
      _ = ∑ i ∈ Finset.range (j + 1), (j.choose i : ℝ) *
          ‖iteratedFDeriv ℝ i (errorMultiplier n) x‖ *
          (‖x‖ ^ (k + 1) * ‖iteratedFDeriv ℝ (j - i) f x‖) := by
        rw [Finset.mul_sum]
        apply Finset.sum_congr rfl
        intro i _
        ring
      _ ≤ errorBound k j f := by
        apply Finset.sum_le_sum
        intro i _
        apply mul_le_mul
        · exact mul_le_mul_of_nonneg_left (errorMultiplier_derivative_bound n i x)
            (Nat.cast_nonneg _)
        · exact SchwartzMap.le_seminorm ℝ (k + 1) (j - i) f x
        · positivity
        · exact mul_nonneg (Nat.cast_nonneg _)
            (add_nonneg (derivativeBound_nonneg i) zero_le_one)

/-- Compact cutoffs converge in the full Schwartz topology, not just pointwise. -/
theorem tendsto_cutoff (f : SchwartzMap E ℝ) :
    Tendsto (fun n : ℕ => cutoff n f) atTop (𝓝 f) := by
  rw [(schwartz_withSeminorms ℝ E ℝ).tendsto_nhds]
  rintro ⟨k, j⟩ ε hε
  have ht : Tendsto (fun n : ℕ => errorBound k j f / radius n) atTop (𝓝 0) := by
    simpa [radius, div_eq_mul_inv] using
      (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).const_mul (errorBound k j f)
  filter_upwards [ht.eventually (gt_mem_nhds hε)] with n hn
  exact (seminorm_error_le n k j f).trans_lt hn

#check @cutoff
#check @tendsto_cutoff

assert_pure_kernel bump
assert_pure_kernel radius
assert_pure_kernel radius_ge_one
assert_pure_kernel radius_pos
assert_pure_kernel dilation
assert_pure_kernel dilation_apply
assert_pure_kernel dilation_norm
assert_pure_kernel multiplier
assert_pure_kernel multiplier_smooth
assert_pure_kernel multiplier_one
assert_pure_kernel multiplier_support
assert_pure_kernel multiplier_compact
assert_pure_kernel cutoff
assert_pure_kernel cutoff_apply
assert_pure_kernel cutoff_compact
assert_pure_kernel cutoff_support
assert_pure_kernel cutoff_support_region
assert_pure_kernel cutoff_eq_of_support_subset
assert_pure_kernel eventually_cutoff_eq
assert_pure_kernel cutoff_eq_on_ball
assert_pure_kernel derivativeBound
assert_pure_kernel derivativeBound_nonneg
assert_pure_kernel multiplier_derivative_bound
assert_pure_kernel errorMultiplier
assert_pure_kernel errorMultiplier_smooth
assert_pure_kernel errorMultiplier_derivative_bound
assert_pure_kernel errorBound
assert_pure_kernel errorBound_nonneg
assert_pure_kernel cutoff_error_coe
assert_pure_kernel seminorm_error_le
assert_pure_kernel tendsto_cutoff
#print axioms cutoff_support_region
#print axioms multiplier_derivative_bound
#print axioms tendsto_cutoff
#print axioms eventually_cutoff_eq

end PhysProof.SchwartzCutoffApproximation
