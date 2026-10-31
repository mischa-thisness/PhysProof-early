import PhysProof.Physics.QFT.FreeField.FreeScalarCompactLocalMode
import PhysProof.Physics.QFT.FreeField.FreeScalarComplexTimeCorrelation

/-!
# The lower continuation and actual local boundary matching

The reversed observable coefficient at negative complex time is analytic below
the real axis. Vacuum invariance identifies its boundary with the reverse-ordered
actual coefficient. Actual locality therefore matches the two boundaries on a
proved time interval. No analytic gluing or uniform Haag–Kastler decay is asserted.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.FreeScalarLocalityBoundaryMatching
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarComplexTimeCorrelation
open FreeScalarCompactLocalMode FreeScalarEuclideanDecay

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

/-- Pure coordinate-time translation in the existing Poincare cover. -/
def timeElement (t : ℝ) : PoincareCover := ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C))

@[simp] theorem timeElement_neg (t : ℝ) : timeElement (-t) = (timeElement t)⁻¹ := by
  apply Prod.ext
  · change Pi.single 0 (-t) = -lorentzAction (sl2c_to_lorentz (1 : SL2C)⁻¹) (Pi.single 0 t)
    simp only [inv_one, map_one, lorentzAction, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
    ext i
    by_cases hi : i = 0 <;> simp [Pi.single_apply, hi]
  · change (1 : SL2C) = (1 : SL2C)⁻¹
    simp

variable (m : ℝ) (hm : 0 < m)

/-- Reverse the actual observables and complex time, giving the lower companion. -/
def lower (A B : globalAlgebra m hm) (z : ℂ) : ℂ :=
  observableCorrelation m hm B A (-z)

theorem analyticOnNhd_lower (A B : globalAlgebra m hm) :
    AnalyticOnNhd ℂ (lower m hm A B) {z : ℂ | z.im < 0} := by
  apply (analyticOnNhd_observableCorrelation m hm B A).comp
    (analyticOnNhd_id.neg) ?_
  intro z hz
  change 0 < (-z).im
  simpa only [mem_setOf_eq, Complex.neg_im, neg_pos] using hz

theorem continuousOn_lower (A B : globalAlgebra m hm) :
    ContinuousOn (lower m hm A B) {z : ℂ | z.im ≤ 0} := by
  apply (continuousOn_observableCorrelation m hm B A).comp continuous_neg.continuousOn ?_
  intro z hz
  simpa only [mem_setOf_eq, Complex.neg_im, neg_nonneg] using hz

theorem norm_lower_le (A B : globalAlgebra m hm) {z : ℂ} (hz : z.im ≤ 0) :
    ‖lower m hm A B z‖ ≤ Real.exp ((2 * Real.pi * m) * z.im) *
      ‖centered m hm ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
        (vacuum (OneParticleSpace m hm)))‖ *
      ‖centered m hm ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        (vacuum (OneParticleSpace m hm)))‖ := by
  simpa only [lower, observableCorrelation, Complex.neg_im, neg_mul, mul_neg, neg_neg]
    using norm_correlation_le m hm
      ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
        (vacuum (OneParticleSpace m hm)))
      ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        (vacuum (OneParticleSpace m hm))) (show 0 ≤ (-z).im by simpa using hz)

/-- Vacuum invariance gives the reverse-ordered boundary in the same public action. -/
theorem lower_real (A B : globalAlgebra m hm) (t : ℝ) :
    lower m hm A B (t : ℂ) =
      vacuumState m hm (action m hm (timeElement t) B * A) -
        vacuumState m hm A * vacuumState m hm B := by
  unfold lower
  rw [← Complex.ofReal_neg, observableCorrelation_real]
  change vacuumState m hm (B * action m hm (timeElement (-t)) A) - _ = _
  have he := vacuumState_invariant m hm (timeElement t)
    (B * action m hm (timeElement (-t)) A)
  rw [map_mul, timeElement_neg, ← action_mul, mul_inv_cancel, action_one] at he
  rw [timeElement_neg, ← he, mul_comm (vacuumState m hm B)]

theorem lower_boundary_value (A B : globalAlgebra m hm) (t : ℝ) :
    Tendsto (lower m hm A B) (𝓝[{z : ℂ | z.im ≤ 0}] (t : ℂ))
      (𝓝 (vacuumState m hm (action m hm (timeElement t) B * A) -
        vacuumState m hm A * vacuumState m hm B)) := by
  rw [← lower_real]
  exact continuousOn_lower m hm A B (t : ℂ) (by simp)

/-- Actual commutation identifies the two actual continuous boundary values. -/
theorem boundary_match_of_commute (A B : globalAlgebra m hm) (t : ℝ)
    (h : Commute A (action m hm (timeElement t) B)) :
    observableCorrelation m hm A B (t : ℂ) = lower m hm A B (t : ℂ) := by
  rw [observableCorrelation_real, lower_real]
  change vacuumState m hm (A * action m hm (timeElement t) B) - _ = _
  rw [h.eq]

/-- A geometric time collar supplies actual covariance and locality throughout its interval. -/
theorem local_boundary_match (O V : Set MinkowskiSpace) (r : ℝ)
    (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    (t : ℝ) (ht : |t| < r) :
    observableCorrelation m hm (embed m hm O A) (embed m hm V B) (t : ℂ) =
      lower m hm (embed m hm O A) (embed m hm V B) (t : ℂ) := by
  apply boundary_match_of_commute
  obtain ⟨B', hB'⟩ := action_compatible m hm (timeElement t) V B
  rw [hB']
  exact locality m hm O _ (hcollar t ht) A B'

/-- Pure translations act by the actual coordinate translation on regions. -/
theorem translation_region (a : MinkowskiSpace) (O : Set MinkowskiSpace) :
    poincareActOnRegion (a, (1 : SL2C)) O = (fun x => x + a) '' O := by
  simp [poincareActOnRegion, lorentzAction, RestrictedLorentzGroup.one_val]

/-- The second box is the actual spatial translate by eight units. -/
def spaceElement : PoincareCover := ((Pi.single 1 8 : MinkowskiSpace), (1 : SL2C))

def rightBox : Set MinkowskiSpace := poincareActOnRegion spaceElement box

theorem rightBox_image : rightBox =
    (fun x : MinkowskiSpace => x + Pi.single 1 8) '' box := translation_region _ _

theorem rightBox_open : IsOpen rightBox := by
  rw [rightBox_image]
  exact (Homeomorph.addRight (Pi.single 1 8 : MinkowskiSpace)).isOpenMap box box_open

theorem rightBox_bounded : Bornology.IsBounded rightBox := by
  obtain ⟨C, hC⟩ := box_bounded.exists_norm_le
  apply isBounded_iff_forall_norm_le.mpr
  refine ⟨C + ‖(Pi.single 1 8 : MinkowskiSpace)‖, ?_⟩
  rw [rightBox_image]
  rintro y ⟨x, hx, rfl⟩
  exact (norm_add_le _ _).trans (add_le_add (hC x hx) le_rfl)

theorem rightBox_nonempty : rightBox.Nonempty := by
  rw [rightBox_image]
  exact ⟨_, mem_image_of_mem _ zero_mem_box⟩

/-- Coordinates explicitly retain the project's signature (-,+,+,+). -/
theorem lorentz_square (x : MinkowskiSpace) :
    lorentzInner x x = -(x 0)^2 + (x 1)^2 + (x 2)^2 + (x 3)^2 :=
  PauliJordan.lorentzSquare_coordinates (WithLp.toLp 2 x)

/-- The two bounded boxes have a concrete, nonempty coordinate-time locality interval. -/
theorem boxes_time_collar (t : ℝ) (ht : |t| < 1) :
    poincareActOnRegion (timeElement t) rightBox ⊆ causalComplement box := by
  rw [timeElement, translation_region, rightBox_image]
  rintro _ ⟨_, ⟨y, hy, rfl⟩, rfl⟩ x hx
  have hx0 := abs_lt.mp (hx 0)
  have hx1 := abs_lt.mp (hx 1)
  have hy0 := abs_lt.mp (hy 0)
  have hy1 := abs_lt.mp (hy 1)
  have ht' := abs_lt.mp ht
  have htime : |y 0 + t - x 0| < 3 := by rw [abs_lt]; constructor <;> linarith
  have htime2 : (y 0 + t - x 0)^2 < 9 := by
    nlinarith [sq_lt_sq₀ (abs_nonneg (y 0 + t - x 0)) (by norm_num : (0 : ℝ) ≤ 3),
      sq_abs (y 0 + t - x 0)]
  have hspace : 6 < y 1 + 8 - x 1 := by linarith
  have hspace2 : 36 < (y 1 + 8 - x 1)^2 := by nlinarith
  rw [lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same, Pi.single_eq_of_ne (by decide :
    (0 : Fin 4) ≠ 1), Pi.single_eq_of_ne (by decide : (1 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 1),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 1),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 0), add_zero]
  nlinarith [sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]

/-- Every pair of actual box-local observables has matching continuous boundaries. -/
theorem boxes_boundary_match (A : regionAlgebra m hm box)
    (B : regionAlgebra m hm rightBox) (t : ℝ) (ht : |t| < 1) :
    observableCorrelation m hm (embed m hm box A) (embed m hm rightBox B) (t : ℂ) =
      lower m hm (embed m hm box A) (embed m hm rightBox B) (t : ℂ) :=
  local_boundary_match m hm box rightBox 1 boxes_time_collar A B t ht

/-- Zero expectation and positive variance exclude every scalar operator. -/
theorem nonscalar_of_positive_variance (O : Set MinkowskiSpace) (A : regionAlgebra m hm O)
    (hzero : vacuumState m hm (embed m hm O A) = 0)
    (hpos : 0 < (vacuumState m hm (star (embed m hm O A) * embed m hm O A)).re) :
    ∀ c : ℂ, (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
      c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm) := by
  intro c hc
  let Ω := vacuum (OneParticleSpace m hm)
  have hΩ : inner ℂ Ω Ω = 1 := vacuumState_one m hm
  change inner ℂ Ω ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω) = 0 at hzero
  have hc0 : c = 0 := by
    rw [hc, ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply] at hzero
    have hi : inner ℂ Ω (c • Ω) = c * inner ℂ Ω Ω := inner_smul_right _ _ _
    calc
      c = c * inner ℂ Ω Ω := by rw [hΩ, mul_one]
      _ = inner ℂ Ω (c • Ω) := hi.symm
      _ = 0 := hzero
  rw [vacuumState_star_mul, Complex.ofReal_re, embed_coe, hc, hc0] at hpos
  simp only [zero_smul, ContinuousLinearMap.zero_apply, norm_zero, ne_eq, OfNat.ofNat_ne_zero,
    not_false_eq_true, zero_pow, lt_self_iff_false] at hpos

/-- Both bounded separated regions contain centered nonscalar observables with
positive actual variances, related by the public spatial action. Their two
cross-correlation boundaries match; no nonzero cross coefficient is claimed. -/
theorem local_pair_control :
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
      ∀ t : ℝ, |t| < 1 →
        observableCorrelation m hm (embed m hm box A) (embed m hm rightBox B) (t : ℂ) =
          lower m hm (embed m hm box A) (embed m hm rightBox B) (t : ℂ) := by
  obtain ⟨A, hA0, hAp, hAn⟩ := local_observable_control m hm
  obtain ⟨B, hB⟩ := action_compatible m hm spaceElement box A
  change action m hm spaceElement (embed m hm box A) = embed m hm rightBox B at hB
  have hB0 : vacuumState m hm (embed m hm rightBox B) = 0 := by
    rw [← hB, vacuumState_invariant, hA0]
  have hBp : 0 < (vacuumState m hm
      (star (embed m hm rightBox B) * embed m hm rightBox B)).re := by
    have hv := vacuumState_invariant m hm spaceElement
      (star (embed m hm box A) * embed m hm box A)
    rw [map_mul, map_star, hB] at hv
    rw [hv]
    exact hAp
  refine ⟨A, B, hA0, hB0, hAp, hBp, hAn,
    nonscalar_of_positive_variance m hm rightBox B hB0 hBp, hB, ?_⟩
  exact boxes_boundary_match m hm A B

/-- A rational spacelike vector with invariant distance one. -/
def collarCounterexample : MinkowskiSpace := ![(3/4 : ℝ), 5/4, 0, 0]

theorem collarCounterexample_square :
    lorentzInner collarCounterexample collarCounterexample = 1 := by
  norm_num [lorentz_square, collarCounterexample, Matrix.vecHead, Matrix.vecTail,
      Matrix.cons_val_two, Matrix.cons_val_three]

theorem shifted_counterexample_square :
    lorentzInner (collarCounterexample + Pi.single 0 (3/4))
      (collarCounterexample + Pi.single 0 (3/4)) = -(11/16 : ℝ) := by
  norm_num [lorentz_square, collarCounterexample, Pi.single_apply, Fin.ext_iff,
    Matrix.vecHead, Matrix.vecTail,
    Matrix.cons_val_two, Matrix.cons_val_three]

/-- The exact all-pairs invariant distance premise does not provide a coordinate-time
collar of that radius. This concerns geometry only, not the full mass-gap target. -/
theorem lorentz_distance_does_not_supply_time_collar :
    ({collarCounterexample} : Set MinkowskiSpace) ⊆ causalComplement {0} ∧
      (∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ ({collarCounterexample} : Set MinkowskiSpace),
        (1 : ℝ)^2 ≤ lorentzInner (x-y) (x-y)) ∧
      |(3/4 : ℝ)| < 1 ∧
      ¬ poincareActOnRegion (timeElement (3/4)) {collarCounterexample} ⊆ causalComplement {0} := by
  refine ⟨?_, ?_, by norm_num, ?_⟩
  · rintro x (rfl : x = collarCounterexample) y (rfl : y = 0)
    simpa only [sub_zero, collarCounterexample_square] using (by norm_num : (0 : ℝ) < 1)
  · rintro x (rfl : x = 0) y (rfl : y = collarCounterexample)
    norm_num [lorentz_square, collarCounterexample, Matrix.vecHead, Matrix.vecTail,
      Matrix.cons_val_two, Matrix.cons_val_three]
  · intro h
    have hc := h (by
      rw [timeElement, translation_region]
      exact mem_image_of_mem _ (mem_singleton _))
      0 (mem_singleton _)
    rw [sub_zero, shifted_counterexample_square] at hc
    norm_num at hc

#check lower
#check local_pair_control
example : ∃ A : regionAlgebra 1 (by norm_num) box,
    vacuumState 1 (by norm_num) (embed 1 (by norm_num) box A) = 0 ∧
    0 < (vacuumState 1 (by norm_num)
      (star (embed 1 (by norm_num) box A) * embed 1 (by norm_num) box A)).re := by
  obtain ⟨A, h0, hp, _⟩ := local_observable_control 1 (by norm_num)
  exact ⟨A, h0, hp⟩

assert_pure_kernel timeElement
assert_pure_kernel timeElement_neg
assert_pure_kernel lower
assert_pure_kernel analyticOnNhd_lower
assert_pure_kernel continuousOn_lower
assert_pure_kernel norm_lower_le
assert_pure_kernel lower_real
assert_pure_kernel lower_boundary_value
assert_pure_kernel boundary_match_of_commute
assert_pure_kernel local_boundary_match
assert_pure_kernel translation_region
assert_pure_kernel spaceElement
assert_pure_kernel rightBox
assert_pure_kernel rightBox_image
assert_pure_kernel rightBox_open
assert_pure_kernel rightBox_bounded
assert_pure_kernel rightBox_nonempty
assert_pure_kernel lorentz_square
assert_pure_kernel boxes_time_collar
assert_pure_kernel boxes_boundary_match
assert_pure_kernel nonscalar_of_positive_variance
assert_pure_kernel local_pair_control
assert_pure_kernel collarCounterexample
assert_pure_kernel collarCounterexample_square
assert_pure_kernel shifted_counterexample_square
assert_pure_kernel lorentz_distance_does_not_supply_time_collar

#print axioms analyticOnNhd_lower
#print axioms norm_lower_le
#print axioms lower_boundary_value
#print axioms local_boundary_match
#print axioms boxes_time_collar
#print axioms local_pair_control
#print axioms lorentz_distance_does_not_supply_time_collar

end PhysProof.FreeScalarLocalityBoundaryMatching
