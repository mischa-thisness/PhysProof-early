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
      exact Finset.prod_le_one (fun _ _ => norm_nonneg _) (fun _ _ => dilation_norm n)
    _ ≤ derivativeBound (E := E) j := by
      rw [mul_one]
      exact SchwartzMap.norm_iteratedFDeriv_le_seminorm ℝ
        ((bump (E := E)).hasCompactSupport.toSchwartzMap (bump (E := E)).contDiff) j (dilation n x)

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
assert_pure_kernel cutoff_eq_on_ball
assert_pure_kernel derivativeBound
assert_pure_kernel derivativeBound_nonneg
assert_pure_kernel multiplier_derivative_bound
#print axioms cutoff_support_region
#print axioms multiplier_derivative_bound

end PhysProof.SchwartzCutoffApproximation
