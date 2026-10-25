import PhysProof.Analysis.ComplexAnalysis.AnalyticCollarDecay
import PhysProof.Physics.QFT.FreeField.FreeScalarAnalyticGluing

/-!
# Quantitative free scalar decay from an explicit local time collar

The actual centered vacuum covariance decays with the full radius of a coordinate
time collar earned by locality. The constant is the maximum of the two centered
vacuum-leg products, bounded by the actual operator norms. The collar remains an
explicit geometric premise: this does not discharge the original all-pairs
Lorentz-distance Haag--Kastler interface.
-/

noncomputable section
open Set

namespace PhysProof.FreeScalarLocalityDecay
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarComplexTimeCorrelation
open FreeScalarLocalityBoundaryMatching FreeScalarCompactLocalMode FreeScalarEuclideanDecay
open FreeScalarAnalyticGluing

variable (m : ℝ) (hm : 0 < m)

/-- Centering and application to the unit vacuum cannot increase the operator norm. -/
theorem centered_vacuum_le (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) :
    ‖centered m hm (A (vacuum (OneParticleSpace m hm)))‖ ≤ ‖A‖ := by
  have hn : ‖(vacuum (OneParticleSpace m hm) : ScalarFockSpace m hm)‖ = 1 :=
    vacuum_norm (OneParticleSpace m hm)
  exact (norm_centered_le m hm (A (vacuum (OneParticleSpace m hm)))).trans
    ((A.le_opNorm _).trans (mul_le_of_le_one_right (norm_nonneg _) hn.le))


/-- The actual vacuum-leg constant is controlled by the usual operator norms. -/
theorem legBound_le (A B : globalAlgebra m hm) :
    legBound m hm A B ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  have ha := centered_vacuum_le m hm
    (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
  have hae : ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint‖ =
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
    LinearIsometryEquiv.norm_map ContinuousLinearMap.adjoint _
  exact mul_le_mul (ha.trans_eq hae) (centered_vacuum_le m hm B) (norm_nonneg _) (norm_nonneg _)

theorem max_legBound_le (A B : globalAlgebra m hm) :
    max (legBound m hm A B) (legBound m hm B A) ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  exact max_le (legBound_le m hm A B) (by simpa [mul_comm] using legBound_le m hm B A)

theorem continuation_zero (A B : globalAlgebra m hm) :
    continuation m hm A B 0 = vacuumState m hm (A * B) -
      vacuumState m hm A * vacuumState m hm B := by
  have ht : timeElement 0 = 1 := by
    apply Prod.ext
    · change (Pi.single 0 (0 : ℝ) : MinkowskiSpace) = 0
      simp
    · rfl
  have ha : action m hm (timeElement 0) B = B :=
    (congrArg (fun g => action m hm g B) ht).trans (action_one m hm B)
  exact (continuation_real m hm A B 0).trans
    (congrArg (fun X : globalAlgebra m hm => vacuumState m hm (A * X) -
      vacuumState m hm A * vacuumState m hm B) ha)

/-- The analytic collar gives the exact centered vacuum-leg prefactor and gap rate. -/
theorem vacuum_covariance_le_legs (O V : Set MinkowskiSpace) {r : ℝ} (hr : 0 < r)
    (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    ‖vacuumState m hm (embed m hm O A * embed m hm V B) -
        vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B)‖ ≤
      max (legBound m hm (embed m hm O A) (embed m hm V B))
        (legBound m hm (embed m hm V B) (embed m hm O A)) *
        Real.exp (-(2 * Real.pi * m) * r) := by
  have h := AnalyticCollarDecay.collar_decay
    (F := continuation m hm (embed m hm O A) (embed m hm V B))
    (r := r) (μ := 2 * Real.pi * m)
    (C := max (legBound m hm (embed m hm O A) (embed m hm V B))
      (legBound m hm (embed m hm V B) (embed m hm O A))) hr
    (mul_nonneg (mul_nonneg (by norm_num) Real.pi_pos.le) hm.le)
    (le_trans (legBound_nonneg m hm (embed m hm O A) (embed m hm V B)) (le_max_left _ _))
    (analyticOnNhd_continuation m hm O V r hcollar A B)
    (fun z _ => norm_continuation_le m hm (embed m hm O A) (embed m hm V B) z)
  exact (le_of_eq (congrArg norm
    (continuation_zero m hm (embed m hm O A) (embed m hm V B))).symm).trans h

/-- The faithful local inclusion preserves the actual operator norm. -/
theorem norm_embed (O : Set MinkowskiSpace) (A : regionAlgebra m hm O) :
    ‖(embed m hm O A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
  congrArg (fun T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm => ‖T‖)
    (embed_coe m hm O A)

/-- The public algebra covariance has the ordinary bounded-operator prefactor. -/
theorem vacuum_covariance_le_norms (O V : Set MinkowskiSpace) {r : ℝ} (hr : 0 < r)
    (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    ‖vacuumState m hm (embed m hm O A * embed m hm V B) -
        vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B)‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * r) := by
  have h := (vacuum_covariance_le_legs m hm O V hr hcollar A B).trans
    (mul_le_mul_of_nonneg_right
      (max_legBound_le m hm (embed m hm O A) (embed m hm V B)) (Real.exp_pos _).le)
  exact h.trans_eq (congrArg₂ (fun x y : ℝ => x * y * Real.exp (-(2 * Real.pi * m) * r))
    (norm_embed m hm O A) (norm_embed m hm V B))

/-- The two concrete bounded boxes satisfy the geometric hypothesis at radius one. -/
theorem boxes_covariance_le (A : regionAlgebra m hm box) (B : regionAlgebra m hm rightBox) :
    ‖vacuumState m hm (embed m hm box A * embed m hm rightBox B) -
        vacuumState m hm (embed m hm box A) * vacuumState m hm (embed m hm rightBox B)‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m)) := by
  simpa only [mul_one] using vacuum_covariance_le_norms m hm box rightBox
    (by norm_num : (0 : ℝ) < 1) boxes_time_collar A B

/-- A nonvacuous actual-observable application: both variances are positive and
both operators nonscalar. No nonzero separated cross covariance is asserted. -/
theorem local_pair_decay_control :
    ∃ (A : regionAlgebra m hm box) (B : regionAlgebra m hm rightBox),
      vacuumState m hm (embed m hm box A) = 0 ∧
      vacuumState m hm (embed m hm rightBox B) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm box A) * embed m hm box A)).re ∧
      0 < (vacuumState m hm (star (embed m hm rightBox B) * embed m hm rightBox B)).re ∧
      (∀ c : ℂ, (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      (∀ c : ℂ, (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      action m hm spaceElement (embed m hm box A) = embed m hm rightBox B ∧
      ‖vacuumState m hm (embed m hm box A * embed m hm rightBox B)‖ ≤
        ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          Real.exp (-(2 * Real.pi * m)) := by
  obtain ⟨A, B, hA0, hB0, hAp, hBp, hAn, hBn, hAB, _⟩ := local_pair_control m hm
  refine ⟨A, B, hA0, hB0, hAp, hBp, hAn, hBn, hAB, ?_⟩
  simpa only [hA0, hB0, zero_mul, sub_zero] using boxes_covariance_le m hm A B

#check vacuum_covariance_le_legs
#check vacuum_covariance_le_norms
#check local_pair_decay_control

assert_pure_kernel centered_vacuum_le
assert_pure_kernel legBound_le
assert_pure_kernel max_legBound_le
assert_pure_kernel continuation_zero
assert_pure_kernel vacuum_covariance_le_legs
assert_pure_kernel norm_embed
assert_pure_kernel vacuum_covariance_le_norms
assert_pure_kernel boxes_covariance_le
assert_pure_kernel local_pair_decay_control
assert_pure_kernel lorentz_distance_does_not_supply_time_collar

#print axioms vacuum_covariance_le_legs
#print axioms vacuum_covariance_le_norms
#print axioms local_pair_decay_control
#print axioms lorentz_distance_does_not_supply_time_collar

end PhysProof.FreeScalarLocalityDecay
