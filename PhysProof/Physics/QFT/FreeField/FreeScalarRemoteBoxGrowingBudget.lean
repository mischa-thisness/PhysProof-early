import PhysProof.Physics.QFT.FreeField.FreeScalarRemoteBoxApproximationObstruction

/-!
# Remote-box error floors with growing operator norm budgets

The positive approximation-error floor survives any nonnegative budget whose
product with the proved massive decay tends to zero. The threshold is uniform
over every budget-feasible operator in each translated box. In particular,
exponential budgets with exponent below `2 * pi * m` satisfy the criterion;
positive prefactors and positive exponents give genuinely unbounded budgets.

At the critical exponent the weighted budget is exactly its prefactor, so a
positive prefactor fails the vanishing-cost criterion. This scalar boundary
control does not show that critical budgets suffice for approximation, nor
assert existence of local approximants. The zero-prefactor exception is retained.
All physical conclusions concern the translated bounded-box family, with its
proved time-collar decay, and require no assumed clustering interface.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FreeScalarRemoteBoxGrowingBudget

open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarNormControlledApproximation
open FreeScalarUniformCovarianceTransfer FreeScalarTubeApproximationError
open FreeScalarSpatialExponentialClustering FreeScalarCompactLocalMode
open FreeScalarRemoteBoxApproximationObstruction

variable (m : ℝ) (hm : 0 < m)

/-- Vanishing budget times the actual massive decay gives a positive eventual
error floor, uniform over all local B. Nonnegative budgets ensure nonempty
feasible classes, witnessed by the zero local operator. -/
theorem eventually_remote_box_error_floor_of_weighted_budget
    (A : regionAlgebra m hm box) (D : Op m hm)
    (hne : vacuumCovariance m hm A D ≠ 0) (K : ℝ → ℝ) (_hK : ∀ L, 0 ≤ K L)
    (hbudget : Tendsto (fun L => K L * Real.exp (-(2 * Real.pi * m) * (L - 4)))
      atTop (𝓝 0)) :
    0 < ‖vacuumCovariance m hm A D‖ / (2 * ‖(A : Op m hm)‖) ∧
    ∀ᶠ L : ℝ in atTop, ∀ B : regionAlgebra m hm (translatedBox L),
      ‖(B : Op m hm)‖ ≤ K L →
        ‖vacuumCovariance m hm A D‖ / (2 * ‖(A : Op m hm)‖) ≤
          ‖((B : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖ := by
  have hA := (positive_norms_of_nonzero_covariance m hm A D hne).1
  have hc : 0 < ‖vacuumCovariance m hm A D‖ := norm_pos_iff.mpr hne
  refine ⟨div_pos hc (mul_pos (by norm_num) hA), ?_⟩
  have hmaj : Tendsto
      (fun L : ℝ => ‖(A : Op m hm)‖ * K L * Real.exp (-(2 * Real.pi * m) * (L - 4)))
      atTop (𝓝 0) := by
    simpa only [mul_zero, mul_assoc] using hbudget.const_mul ‖(A : Op m hm)‖
  filter_upwards [eventually_gt_atTop (4 : ℝ),
    hmaj.eventually (gt_mem_nhds (half_pos hc))] with L hL hsmall
  intro B hB
  have hfloor := covariance_norm_le_remote_error m hm A D (K L) hL B hB
  apply (div_le_iff₀ (mul_pos (by norm_num) hA)).mpr
  nlinarith

/-- Scalar exponential norm budget measured from the collar threshold. -/
def exponentialBudget (K₀ α L : ℝ) : ℝ := K₀ * Real.exp (α * (L - 4))

/-- A nonnegative prefactor makes the budget nonnegative at every translation. -/
theorem exponentialBudget_nonneg (K₀ : ℝ) (hK₀ : 0 ≤ K₀) (α L : ℝ) :
    0 ≤ exponentialBudget K₀ α L :=
  mul_nonneg hK₀ (Real.exp_pos _).le

private theorem collar_parameter_tendsto_atTop :
    Tendsto (fun L : ℝ => L - 4) atTop atTop := by
  simpa only [sub_eq_add_neg, id_eq] using
    tendsto_atTop_add_const_right atTop (-4 : ℝ) tendsto_id

/-- Every subcritical exponent gives vanishing weighted cost. This scalar
limit permits any real prefactor; physical budgets below require it nonnegative. -/
theorem subcritical_budget_weighted_tendsto_zero (K₀ α : ℝ) (hα : α < 2 * Real.pi * m) :
    Tendsto (fun L : ℝ => exponentialBudget K₀ α L *
      Real.exp (-(2 * Real.pi * m) * (L - 4))) atTop (𝓝 0) := by
  have heq (L : ℝ) : exponentialBudget K₀ α L *
      Real.exp (-(2 * Real.pi * m) * (L - 4)) =
      K₀ * Real.exp (-(2 * Real.pi * m - α) * (L - 4)) := by
    unfold exponentialBudget
    rw [mul_assoc, ← Real.exp_add]
    congr 2
    ring
  have he : Tendsto (fun L : ℝ => Real.exp (-(2 * Real.pi * m - α) * (L - 4)))
      atTop (𝓝 0) := by
    simpa only [Function.comp_def, neg_mul] using
      Real.tendsto_exp_neg_atTop_nhds_zero.comp
        (Tendsto.const_mul_atTop (sub_pos.mpr hα) collar_parameter_tendsto_atTop)
  simp_rw [heq]
  simpa only [mul_zero] using he.const_mul K₀

/-- Subcritical exponential budgets retain the physical remote-box error floor.
No local approximant, cyclicity, or minimizing operator is assumed. -/
theorem eventually_remote_box_error_floor_of_subcritical_budget
    (A : regionAlgebra m hm box) (D : Op m hm)
    (hne : vacuumCovariance m hm A D ≠ 0) (K₀ : ℝ) (hK₀ : 0 ≤ K₀)
    (α : ℝ) (hα : α < 2 * Real.pi * m) :
    0 < ‖vacuumCovariance m hm A D‖ / (2 * ‖(A : Op m hm)‖) ∧
    ∀ᶠ L : ℝ in atTop, ∀ B : regionAlgebra m hm (translatedBox L),
      ‖(B : Op m hm)‖ ≤ exponentialBudget K₀ α L →
        ‖vacuumCovariance m hm A D‖ / (2 * ‖(A : Op m hm)‖) ≤
          ‖((B : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖ :=
  eventually_remote_box_error_floor_of_weighted_budget m hm A D hne
    (exponentialBudget K₀ α) (exponentialBudget_nonneg K₀ hK₀ α)
    (subcritical_budget_weighted_tendsto_zero m K₀ α hα)

/-- Positive exponential budgets really grow without bound, so the subcritical
control includes budgets that are not uniformly bounded in operator norm. -/
theorem exponentialBudget_tendsto_atTop (K₀ : ℝ) (hK₀ : 0 < K₀) (α : ℝ) (hα : 0 < α) :
    Tendsto (exponentialBudget K₀ α) atTop atTop :=
  Tendsto.const_mul_atTop hK₀
    (Real.tendsto_exp_atTop.comp (Tendsto.const_mul_atTop hα collar_parameter_tendsto_atTop))

/-- At the critical exponent the weighted cost is exactly the prefactor.
This is scalar cancellation, not an approximation-sufficiency statement. -/
theorem critical_budget_weighted_eq (K₀ L : ℝ) :
    exponentialBudget K₀ (2 * Real.pi * m) L *
      Real.exp (-(2 * Real.pi * m) * (L - 4)) = K₀ := by
  unfold exponentialBudget
  rw [mul_assoc, ← Real.exp_add, neg_mul, add_neg_cancel, Real.exp_zero, mul_one]

/-- A positive critical prefactor fails the vanishing-weighted-cost premise.
The zero-prefactor case is deliberately excluded. -/
theorem critical_budget_not_tendsto_zero (K₀ : ℝ) (hK₀ : 0 < K₀) :
    ¬ Tendsto (fun L : ℝ => exponentialBudget K₀ (2 * Real.pi * m) L *
      Real.exp (-(2 * Real.pi * m) * (L - 4))) atTop (𝓝 0) := by
  intro h
  simp_rw [critical_budget_weighted_eq] at h
  have hz : K₀ = 0 := tendsto_nhds_unique tendsto_const_nhds h
  exact (ne_of_gt hK₀) hz

#check exponentialBudget
#check eventually_remote_box_error_floor_of_weighted_budget
#check subcritical_budget_weighted_tendsto_zero
#check eventually_remote_box_error_floor_of_subcritical_budget
#check exponentialBudget_tendsto_atTop
#check critical_budget_weighted_eq
#check critical_budget_not_tendsto_zero

include hm in
example : Tendsto (exponentialBudget 1 (Real.pi * m)) atTop atTop ∧
    Tendsto (fun L : ℝ => exponentialBudget 1 (Real.pi * m) L *
      Real.exp (-(2 * Real.pi * m) * (L - 4))) atTop (𝓝 0) := by
  have hpm : 0 < Real.pi * m := mul_pos Real.pi_pos hm
  exact ⟨exponentialBudget_tendsto_atTop 1 zero_lt_one (Real.pi * m) hpm,
    subcritical_budget_weighted_tendsto_zero m 1 (Real.pi * m) (by nlinarith)⟩

example (L : ℝ) : exponentialBudget 0 (2 * Real.pi * m) L *
    Real.exp (-(2 * Real.pi * m) * (L - 4)) = 0 :=
  critical_budget_weighted_eq m 0 L

example : ¬ Tendsto (fun L : ℝ => exponentialBudget 3 (2 * Real.pi * m) L *
    Real.exp (-(2 * Real.pi * m) * (L - 4))) atTop (𝓝 0) :=
  critical_budget_not_tendsto_zero m 3 (by norm_num)

assert_pure_kernel eventually_remote_box_error_floor_of_weighted_budget
assert_pure_kernel exponentialBudget
assert_pure_kernel exponentialBudget_nonneg
assert_pure_kernel subcritical_budget_weighted_tendsto_zero
assert_pure_kernel eventually_remote_box_error_floor_of_subcritical_budget
assert_pure_kernel exponentialBudget_tendsto_atTop
assert_pure_kernel critical_budget_weighted_eq
assert_pure_kernel critical_budget_not_tendsto_zero

#print axioms eventually_remote_box_error_floor_of_weighted_budget
#print axioms exponentialBudget
#print axioms exponentialBudget_nonneg
#print axioms subcritical_budget_weighted_tendsto_zero
#print axioms eventually_remote_box_error_floor_of_subcritical_budget
#print axioms exponentialBudget_tendsto_atTop
#print axioms critical_budget_weighted_eq
#print axioms critical_budget_not_tendsto_zero

end PhysProof.FreeScalarRemoteBoxGrowingBudget
