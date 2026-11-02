import PhysProof.Physics.QFT.FreeField.FreeScalarTubeErrorProjection

/-!
# The exact closed-image condition for local minimizer attainment

For a fixed tube and nonnegative operator norm budget, every ambient target
operator has an actual budget-feasible local minimizer if and only if the set
of feasible vacuum images is closed in vector norm. Closedness turns the
preceding closure-vector projection into an actual local witness. Conversely,
rank-one ambient operators realize every vacuum target vector, so universal
attainment forces every closure point to be an actual feasible image.

This equivalence characterizes the missing condition. It does not assert
closedness or universal attainment for positive budgets in the concrete local
algebra. No closure is substituted for that algebra. The zero-budget and
zero-target controls supply actual optimizing operators without these premises.
-/

noncomputable section
open Set
open scoped Topology

namespace PhysProof.FreeScalarTubeErrorAttainment

open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarNormControlledApproximation
open FreeScalarFiniteTubeGeometry FreeScalarTubeApproximationError FreeScalarTubeErrorProjection

variable (m : ℝ) (hm : 0 < m)

/-- Predicate specifying an actual local operator that realizes the existing
best error while satisfying the original norm budget. -/
def HasLocalMinimizer (D : Op m hm) (K : ℝ) (n : ℕ) : Prop :=
  ∃ B : regionAlgebra m hm (tubeSequence n), ‖(B : Op m hm)‖ ≤ K ∧
    ‖((B : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖ = bestError m hm D K n

#check HasLocalMinimizer

/-- Every vector is the vacuum image of an ambient rank-one bounded operator.
No locality or norm-budget assertion is made about this target operator. -/
theorem rankOne_vacuum_image (v : ScalarFockSpace m hm) :
    (InnerProductSpace.rankOne ℂ v
      (vacuum (OneParticleSpace m hm) : ScalarFockSpace m hm))
        (vacuum (OneParticleSpace m hm)) = v := by
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  have hΩ : inner ℂ Ω Ω = 1 := vacuum_inner_self
  change inner ℂ Ω Ω • v = v
  rw [hΩ, one_smul]

/-- Closedness of the original feasible image set suffices for an actual
local minimizer of each ambient target. The closedness premise is explicit. -/
theorem hasLocalMinimizer_of_isClosed (D : Op m hm) (K : ℝ) (hK : 0 ≤ K) (n : ℕ)
    (hclosed : IsClosed (feasibleImages m hm K n)) : HasLocalMinimizer m hm D K n := by
  obtain ⟨v, ⟨hv, he⟩, _⟩ := existsUnique_closest_vacuum_image m hm D K hK n
  rw [hclosed.closure_eq] at hv
  obtain ⟨B, hB, hBv⟩ := hv
  refine ⟨B, hB, ?_⟩
  change ‖(B : Op m hm) (vacuum (OneParticleSpace m hm)) -
    D (vacuum (OneParticleSpace m hm))‖ = _
  rw [hBv]
  exact he

/-- If every ambient target admits an actual local minimizer, then the
original feasible image set is closed. Rank-one targets test all closure points. -/
theorem isClosed_of_all_targets_have_local_minimizer (K : ℝ) (hK : 0 ≤ K) (n : ℕ)
    (hall : ∀ D : Op m hm, HasLocalMinimizer m hm D K n) :
    IsClosed (feasibleImages m hm K n) := by
  apply isClosed_of_closure_subset
  intro v hv
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  let D : Op m hm := InnerProductSpace.rankOne ℂ v Ω
  have hD : D Ω = v := rankOne_vacuum_image m hm v
  have he : bestError m hm D K n = 0 :=
    (bestError_eq_zero_iff_vacuum_mem_closure m hm D K hK n).mpr (hD.symm ▸ hv)
  obtain ⟨B, hB, hmin⟩ := hall D
  have hzero : ‖(B : Op m hm) Ω - D Ω‖ = 0 := hmin.trans he
  have hBv : (B : Op m hm) Ω = v :=
    (sub_eq_zero.mp (norm_eq_zero.mp hzero)).trans hD
  exact ⟨B, hB, hBv⟩

/-- Exact missing-condition characterization for a fixed tube and nonnegative
budget. Neither side is asserted unconditionally by this equivalence. -/
theorem all_targets_have_local_minimizer_iff_isClosed (K : ℝ) (hK : 0 ≤ K) (n : ℕ) :
    (∀ D : Op m hm, HasLocalMinimizer m hm D K n) ↔
      IsClosed (feasibleImages m hm K n) := by
  constructor
  · exact isClosed_of_all_targets_have_local_minimizer m hm K hK n
  · intro hclosed D
    exact hasLocalMinimizer_of_isClosed m hm D K hK n hclosed

/-- At zero budget the actual zero local operator minimizes every target's
error. This supplies a nonvacuous instance of universal attainment. -/
theorem zero_budget_hasLocalMinimizer (D : Op m hm) (n : ℕ) :
    HasLocalMinimizer m hm D 0 n := by
  refine ⟨0, ?_, ?_⟩
  · change ‖(0 : Op m hm)‖ ≤ 0
    simp only [norm_zero, le_refl]
  · change ‖((0 : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖ = _
    rw [zero_operator_error, bestError_zero_budget]

/-- Zero-budget feasible images form a closed singleton in vector norm. -/
theorem zero_budget_feasibleImages_isClosed (n : ℕ) :
    IsClosed (feasibleImages m hm 0 n) := by
  rw [feasibleImages_zero_budget]
  exact isClosed_singleton

/-- The zero target is actually attained by the zero local operator at any
nonnegative budget, without requiring the entire image set to be closed. -/
theorem zero_target_hasLocalMinimizer (K : ℝ) (hK : 0 ≤ K) (n : ℕ) :
    HasLocalMinimizer m hm 0 K n := by
  refine ⟨0, ?_, ?_⟩
  · change ‖(0 : Op m hm)‖ ≤ K
    simpa only [norm_zero] using hK
  · rw [bestError_zero_target m hm K hK n]
    change ‖((0 : Op m hm) - 0) (vacuum (OneParticleSpace m hm))‖ = 0
    rw [zero_operator_error]
    change ‖(0 : ScalarFockSpace m hm)‖ = 0
    exact norm_zero

#check rankOne_vacuum_image
#check hasLocalMinimizer_of_isClosed
#check all_targets_have_local_minimizer_iff_isClosed

example (n : ℕ) : HasLocalMinimizer m hm 1 0 n :=
  zero_budget_hasLocalMinimizer m hm 1 n

example (n : ℕ) : HasLocalMinimizer 1 (by norm_num) 0 3 n :=
  zero_target_hasLocalMinimizer 1 (by norm_num) 3 (by norm_num) n

example (n : ℕ) : ∀ D : Op m hm, HasLocalMinimizer m hm D 0 n :=
  (all_targets_have_local_minimizer_iff_isClosed m hm 0 (le_refl 0) n).mpr
    (zero_budget_feasibleImages_isClosed m hm n)

assert_pure_kernel HasLocalMinimizer
assert_pure_kernel rankOne_vacuum_image
assert_pure_kernel hasLocalMinimizer_of_isClosed
assert_pure_kernel isClosed_of_all_targets_have_local_minimizer
assert_pure_kernel all_targets_have_local_minimizer_iff_isClosed
assert_pure_kernel zero_budget_hasLocalMinimizer
assert_pure_kernel zero_budget_feasibleImages_isClosed
assert_pure_kernel zero_target_hasLocalMinimizer

#print axioms HasLocalMinimizer
#print axioms rankOne_vacuum_image
#print axioms hasLocalMinimizer_of_isClosed
#print axioms isClosed_of_all_targets_have_local_minimizer
#print axioms all_targets_have_local_minimizer_iff_isClosed
#print axioms zero_budget_hasLocalMinimizer
#print axioms zero_budget_feasibleImages_isClosed
#print axioms zero_target_hasLocalMinimizer

end PhysProof.FreeScalarTubeErrorAttainment
