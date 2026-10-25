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
        d^2 ≤ lorentzInner (x - y) (x - y)) : d ≤ L := by
  have h := hsep _ (centers_mem g L).1 _ (centers_mem g L).2
  rw [pointAction_square] at h
  have hsq : lorentzInner (0 - (Pi.single 1 L : MinkowskiSpace))
      (0 - (Pi.single 1 L : MinkowskiSpace)) = L^2 := by
    simp [lorentzInner_apply, Pi.single_apply, Fin.ext_iff, pow_two]
  rw [hsq] at h
  nlinarith

/-- A direct coordinate estimate, before applying the Lorentz transformation. -/
theorem box_pair_lower {L : ℝ} (hL : 4 < L) {x y : MinkowskiSpace}
    (hx : x ∈ box) (hy : y ∈ translatedBox L) :
    L^2 - 4*L ≤ lorentzInner (x - y) (x - y) := by
  rw [translatedBox_image] at hy
  obtain ⟨z, hz, rfl⟩ := hy
  have hx0 := abs_lt.mp (hx 0)
  have hx1 := abs_lt.mp (hx 1)
  have hz0 := abs_lt.mp (hz 0)
  have hz1 := abs_lt.mp (hz 1)
  have ht : |x 0 - z 0| < 2 := by rw [abs_lt]; constructor <;> linarith
  have hs : L - 2 < z 1 + L - x 1 := by linarith
  have ht2 : (x 0 - z 0)^2 < (2 : ℝ)^2 := by
    simpa only [sq_abs] using
      (sq_lt_sq₀ (abs_nonneg (x 0 - z 0)) (by norm_num : (0 : ℝ) ≤ 2)).mpr ht
  have hs2 : (L - 2)^2 < (z 1 + L - x 1)^2 :=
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
      L^2 - 4*L ≤ lorentzInner (x - y) (x - y) := by
  rw [region_eq_image, region_eq_image]
  rintro _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩
  rw [pointAction_square]
  exact box_pair_lower hL hx hy

/-- In particular a positive distance parameter is earned, not assumed. -/
theorem positive_distance_control (g : PoincareCover) {L : ℝ} (hL : 4 < L) :
    0 < L - 4 ∧
      ∀ x ∈ poincareActOnRegion g box, ∀ y ∈ poincareActOnRegion g (translatedBox L),
        (L - 4)^2 ≤ lorentzInner (x - y) (x - y) := by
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
        d^2 ≤ lorentzInner (x - y) (x - y)) := by
  intro h
  have := distance_le_translation g (le_refl 0) hd h
  linarith

#check positive_distance_control
#check region_geometry

assert_pure_kernel centers_mem
assert_pure_kernel distance_le_translation
assert_pure_kernel box_pair_lower
assert_pure_kernel frame_pair_lower
assert_pure_kernel positive_distance_control
assert_pure_kernel region_geometry
assert_pure_kernel zero_distance_negative_control
#print axioms distance_le_translation
#print axioms positive_distance_control
#print axioms region_geometry
#print axioms zero_distance_negative_control

end PhysProof.FreeScalarInvariantDistanceClustering
