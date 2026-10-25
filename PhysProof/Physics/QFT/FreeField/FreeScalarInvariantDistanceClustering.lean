import PhysProof.Physics.QFT.FreeField.FreeScalarLorentzFrameClustering

/-!
# Invariant-distance clustering for the actual bounded-box family

The original all-pairs Lorentz-square premise is used without changing its sign
or quantifiers. For simultaneous Poincare images of two unit boxes separated by
`L ≥ 0`, their centers force `d ≤ L`, and `d = L - 4` is attained when `L > 4`.
The resulting constant `exp (8 * pi * m)` is uniform over this family and all its
local observables. This does not establish the arbitrary-region HK mass gap.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FreeScalarInvariantDistanceClustering
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarCompactLocalMode
open FreeScalarLocalityBoundaryMatching FreeScalarSpatialExponentialClustering
open FreeScalarLorentzFrameClustering

/-- The two actual centers belong to the public transformed regions. -/
theorem centers_mem (g : PoincareCover) (L : ℝ) :
    pointAction g 0 ∈ poincareActOnRegion g box ∧
      pointAction g (Pi.single 1 L) ∈ poincareActOnRegion g (translatedBox L) := by
  constructor
  · exact mem_image_of_mem _ zero_mem_box
  · apply mem_image_of_mem
    rw [translatedBox_image]
    exact ⟨0, zero_mem_box, zero_add _⟩

/-- The center pair bounds every positive invariant all-pairs distance parameter. -/
theorem distance_le_translation (g : PoincareCover) {L d : ℝ} (hL : 0 ≤ L) (hd : 0 < d)
    (hsep : ∀ x ∈ poincareActOnRegion g box,
      ∀ y ∈ poincareActOnRegion g (translatedBox L),
        d ^ 2 ≤ lorentzInner (x - y) (x - y)) : d ≤ L := by
  have h := hsep _ (centers_mem g L).1 _ (centers_mem g L).2
  rw [pointAction_square] at h
  have hsq : lorentzInner (0 - (Pi.single 1 L : MinkowskiSpace))
      (0 - (Pi.single 1 L : MinkowskiSpace)) = L ^ 2 := by
    simp [lorentzInner_apply, Fin.ext_iff, pow_two]
  rw [hsq] at h
  nlinarith

/-- A direct coordinate estimate, before applying the Lorentz transformation. -/
theorem box_pair_lower {L : ℝ} (hL : 4 < L) {x y : MinkowskiSpace}
    (hx : x ∈ box) (hy : y ∈ translatedBox L) :
    L ^ 2 - 4 * L ≤ lorentzInner (x - y) (x - y) := by
  rw [translatedBox_image] at hy
  obtain ⟨z, hz, rfl⟩ := hy
  have hx0 := abs_lt.mp (hx 0)
  have hx1 := abs_lt.mp (hx 1)
  have hz0 := abs_lt.mp (hz 0)
  have hz1 := abs_lt.mp (hz 1)
  have ht : |x 0 - z 0| < 2 := by rw [abs_lt]; constructor <;> linarith
  have hs : L - 2 < z 1 + L - x 1 := by linarith
  have ht2 : (x 0 - z 0) ^ 2 < (2 : ℝ) ^ 2 := by
    simpa only [sq_abs] using
      (sq_lt_sq₀ (abs_nonneg (x 0 - z 0)) (by norm_num : (0 : ℝ) ≤ 2)).mpr ht
  have hs2 : (L - 2) ^ 2 < (z 1 + L - x 1) ^ 2 :=
    (sq_lt_sq₀ (by linarith) (by linarith)).mpr hs
  rw [lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same,
    Pi.single_eq_of_ne (by decide : (0 : Fin 4) ≠ 1),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 1),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 1), add_zero]
  nlinarith [sq_nonneg (x 2 - z 2), sq_nonneg (x 3 - z 3)]

/-- Every pair in the actual transformed regions obeys the same lower bound. -/
theorem frame_pair_lower (g : PoincareCover) {L : ℝ} (hL : 4 < L) :
    ∀ x ∈ poincareActOnRegion g box, ∀ y ∈ poincareActOnRegion g (translatedBox L),
      L ^ 2 - 4 * L ≤ lorentzInner (x - y) (x - y) := by
  rw [region_eq_image, region_eq_image]
  rintro _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩
  rw [pointAction_square]
  exact box_pair_lower hL hx hy

/-- In particular a positive distance parameter is earned, not assumed. -/
theorem positive_distance_control (g : PoincareCover) {L : ℝ} (hL : 4 < L) :
    0 < L - 4 ∧
      ∀ x ∈ poincareActOnRegion g box, ∀ y ∈ poincareActOnRegion g (translatedBox L),
        (L - 4) ^ 2 ≤ lorentzInner (x - y) (x - y) := by
  refine ⟨by linarith, fun x hx y hy => ?_⟩
  have h := frame_pair_lower g hL x hx y hy
  nlinarith

/-- These are nonempty bounded regions with actual spacelike separation. -/
theorem region_geometry (g : PoincareCover) {L : ℝ} (hL : 4 < L) :
    Bornology.IsBounded (poincareActOnRegion g box) ∧
      Bornology.IsBounded (poincareActOnRegion g (translatedBox L)) ∧
      (poincareActOnRegion g box).Nonempty ∧
      (poincareActOnRegion g (translatedBox L)).Nonempty ∧
      poincareActOnRegion g (translatedBox L) ⊆ causalComplement (poincareActOnRegion g box) := by
  refine ⟨transformed_bounded g box_bounded, transformed_bounded g (translatedBox_bounded L),
    ⟨_, (centers_mem g L).1⟩, ⟨_, (centers_mem g L).2⟩, ?_⟩
  intro y hy x hx
  have h := (positive_distance_control g hL).2 x hx y hy
  change 0 < lorentzInner (y - x) (y - x)
  have he : lorentzInner (y - x) (y - x) = lorentzInner (x - y) (x - y) := by
    simp only [lorentzInner_apply, Pi.sub_apply]
    ring
  rw [he]
  nlinarith [sq_pos_of_pos (show 0 < L - 4 by linarith)]

/-- At zero separation the original positive-distance premise is impossible. -/
theorem zero_distance_negative_control (g : PoincareCover) {d : ℝ} (hd : 0 < d) :
    ¬ (∀ x ∈ poincareActOnRegion g box,
      ∀ y ∈ poincareActOnRegion g (translatedBox 0),
        d ^ 2 ≤ lorentzInner (x - y) (x - y)) := by
  intro h
  have := distance_le_translation g (le_refl 0) hd h
  linarith

variable (m : ℝ) (hm : 0 < m)

/-- Exact algebra covariance earns surjectivity onto every transformed local algebra. -/
theorem transform_surjective (g : PoincareCover) (O : Set MinkowskiSpace) :
    Function.Surjective (transform m hm g O) := by
  intro B
  have he := FreeScalarLocalAlgebras.covariance m hm g (WithLp.ofLp ⁻¹' O)
  rw [poincareRegion_preimage] at he
  have hB := B.property
  change B.val ∈ FreeScalarLocalAlgebras.algebra m hm
    (WithLp.ofLp ⁻¹' poincareActOnRegion g O) at hB
  rw [← he] at hB
  obtain ⟨A, hA, hAB⟩ := StarSubalgebra.mem_map.mp hB
  refine ⟨⟨A, hA⟩, ?_⟩
  apply Subtype.ext
  exact hAB

theorem translate_surjective (L : ℝ) : Function.Surjective (translate m hm L) :=
  transform_surjective m hm (spatialElement L) box

/-- Actual vacuum covariance for arbitrary local operators in the two transformed regions. -/
def actualCovariance (g : PoincareCover) (L : ℝ)
    (A : regionAlgebra m hm (poincareActOnRegion g box))
    (B : regionAlgebra m hm (poincareActOnRegion g (translatedBox L))) : ℂ :=
  vacuumState m hm (embed m hm (poincareActOnRegion g box) A *
    embed m hm (poincareActOnRegion g (translatedBox L)) B) -
      vacuumState m hm (embed m hm (poincareActOnRegion g box) A) *
        vacuumState m hm (embed m hm (poincareActOnRegion g (translatedBox L)) B)

/-- The fixed prefactor is valid for every observable, every frame and every positive
original distance parameter of this family. -/
theorem invariant_distance_bound (g : PoincareCover) {L d : ℝ} (hL : 0 ≤ L) (hd : 0 < d)
    (hsep : ∀ x ∈ poincareActOnRegion g box,
      ∀ y ∈ poincareActOnRegion g (translatedBox L),
        d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (A : regionAlgebra m hm (poincareActOnRegion g box))
    (B : regionAlgebra m hm (poincareActOnRegion g (translatedBox L))) :
    ‖actualCovariance m hm g L A B‖ ≤ Real.exp (8 * Real.pi * m) *
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * d) := by
  obtain ⟨a, rfl⟩ := transform_surjective m hm g box A
  obtain ⟨b, rfl⟩ := transform_surjective m hm g (translatedBox L) B
  obtain ⟨b, rfl⟩ := translate_surjective m hm L b
  have hdist := distance_le_translation g hL hd hsep
  have hexp : Real.exp (-(2 * Real.pi * m) * L) ≤
      Real.exp (-(2 * Real.pi * m) * d) := by
    apply Real.exp_le_exp.mpr
    have hr : 0 < 2 * Real.pi * m := by positivity
    nlinarith
  change ‖frameCovariance m hm g a b L‖ ≤ _
  calc
    _ ≤ ‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L) :=
      frameCovariance_le_exp m hm g a b L
    _ ≤ ‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * d) :=
      mul_le_mul_of_nonneg_left hexp (by positivity)
    _ = _ := by
      rw [norm_transform, norm_transform, norm_translate]
      have he : (2 * Real.pi * m) * 4 = 8 * Real.pi * m := by ring
      rw [he]
      ring

/-- The constant is chosen before all frames, separations, observables and distances.
The region family remains explicit; this is not the arbitrary-region HK predicate. -/
theorem uniform_family_bound :
    ∃ C : ℝ, 0 < C ∧ C = Real.exp (8 * Real.pi * m) ∧
      ∀ (g : PoincareCover) (L : ℝ), 0 ≤ L →
      ∀ (A : regionAlgebra m hm (poincareActOnRegion g box))
        (B : regionAlgebra m hm (poincareActOnRegion g (translatedBox L))) (d : ℝ), 0 < d →
      (∀ x ∈ poincareActOnRegion g box, ∀ y ∈ poincareActOnRegion g (translatedBox L),
        d ^ 2 ≤ lorentzInner (x - y) (x - y)) →
      ‖actualCovariance m hm g L A B‖ ≤ C *
        ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          Real.exp (-(2 * Real.pi * m) * d) := by
  exact ⟨Real.exp (8 * Real.pi * m), Real.exp_pos _, rfl,
    fun g L hL A B d hd hsep => invariant_distance_bound m hm g hL hd hsep A B⟩

/-- A nonvacuous instance of the distance endpoint for every `L > 4`. -/
theorem attained_distance_bound (g : PoincareCover) {L : ℝ} (hL : 4 < L)
    (A : regionAlgebra m hm (poincareActOnRegion g box))
    (B : regionAlgebra m hm (poincareActOnRegion g (translatedBox L))) :
    ‖actualCovariance m hm g L A B‖ ≤ Real.exp (8 * Real.pi * m) *
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * (L - 4)) :=
  invariant_distance_bound m hm g (by linarith) (positive_distance_control g hL).1
    (positive_distance_control g hL).2 A B

/-- A genuine centered local observable has positive variance, is nonscalar in every
frame, has nonzero correlation at zero, and obeys the distance bound with decay at infinity. -/
theorem nontrivial_invariant_control :
    ∃ C : regionAlgebra m hm box,
      vacuumState m hm (embed m hm box C) = 0 ∧
      ∀ g : PoincareCover,
        0 < (frameStarCorrelation m hm g C 0).re ∧
        frameStarCorrelation m hm g C 0 ≠ 0 ∧
        (∀ c : ℂ, (transform m hm g box C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
          c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
        (∀ L d : ℝ, 0 ≤ L → 0 < d →
          (∀ x ∈ poincareActOnRegion g box, ∀ y ∈ poincareActOnRegion g (translatedBox L),
            d ^ 2 ≤ lorentzInner (x - y) (x - y)) →
          ‖frameStarCorrelation m hm g C L‖ ≤
            Real.exp (8 * Real.pi * m) *
              ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
                Real.exp (-(2 * Real.pi * m) * d)) ∧
        Tendsto (frameStarCorrelation m hm g C) atTop (𝓝 0) := by
  obtain ⟨C, hC, h⟩ := nontrivial_frame_control m hm
  refine ⟨C, hC, fun g => ⟨(h g).1, (h g).2.1, (h g).2.2.1, ?_, (h g).2.2.2.2⟩⟩
  intro L d hL hd hsep
  have hdist := distance_le_translation g hL hd hsep
  have hexp : Real.exp (-(2 * Real.pi * m) * L) ≤
      Real.exp (-(2 * Real.pi * m) * d) := by
    apply Real.exp_le_exp.mpr
    have hr : 0 < 2 * Real.pi * m := by positivity
    nlinarith
  calc
    _ ≤ ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
        Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L) :=
      (h g).2.2.2.1 L
    _ ≤ ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
        Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * d) :=
      mul_le_mul_of_nonneg_left hexp (by positivity)
    _ = _ := by
      have he : (2 * Real.pi * m) * 4 = 8 * Real.pi * m := by ring
      rw [he]
      ring

#check positive_distance_control
#check region_geometry
#check invariant_distance_bound
#check nontrivial_invariant_control

example (g : PoincareCover) :
    ∀ x ∈ poincareActOnRegion g box, ∀ y ∈ poincareActOnRegion g (translatedBox 5),
      1 ≤ lorentzInner (x - y) (x - y) := by
  have h := (positive_distance_control g (by norm_num : (4 : ℝ) < 5)).2
  norm_num at h
  exact h

assert_pure_kernel centers_mem
assert_pure_kernel distance_le_translation
assert_pure_kernel box_pair_lower
assert_pure_kernel frame_pair_lower
assert_pure_kernel positive_distance_control
assert_pure_kernel region_geometry
assert_pure_kernel zero_distance_negative_control
assert_pure_kernel transform_surjective
assert_pure_kernel translate_surjective
assert_pure_kernel actualCovariance
assert_pure_kernel invariant_distance_bound
assert_pure_kernel uniform_family_bound
assert_pure_kernel attained_distance_bound
assert_pure_kernel nontrivial_invariant_control
#print axioms distance_le_translation
#print axioms positive_distance_control
#print axioms region_geometry
#print axioms zero_distance_negative_control
#print axioms transform_surjective
#print axioms invariant_distance_bound
#print axioms uniform_family_bound
#print axioms nontrivial_invariant_control

end PhysProof.FreeScalarInvariantDistanceClustering
