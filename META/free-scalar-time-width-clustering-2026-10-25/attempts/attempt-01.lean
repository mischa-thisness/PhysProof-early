import PhysProof.Physics.QFT.FreeField.FreeScalarSubregionClustering

/-!
# Clustering for arbitrary shapes with a fixed cross-time width

A Lorentz-square separation `d²` and cross-time bound `D` earn a coordinate-time
locality collar of radius `sqrt (d² + D²) - D`. The actual free-field analytic
estimate therefore has constant `exp (2*pi*m*D)`, independent of spatial size,
region shape and observables. Simultaneous Poincare transport covers every local
operator in the transformed regions. The original uniform arbitrary-region HK
predicate and generic OS reconstruction remain unchanged.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FreeScalarTimeWidthClustering
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarCompactLocalMode
open FreeScalarLocalityBoundaryMatching FreeScalarSpatialExponentialClustering
open FreeScalarLorentzFrameClustering FreeScalarInvariantDistanceClustering
open FreeScalarSubregionClustering

/-- Guaranteed coordinate-time collar radius from separation and cross-time width. -/
def collarRadius (d D : ℝ) : ℝ := Real.sqrt (d ^ 2 + D ^ 2) - D

theorem collarRadius_pos {d D : ℝ} (hd : 0 < d) (hD : 0 ≤ D) :
    0 < collarRadius d D := by
  have hs := Real.sqrt_lt_sqrt (sq_nonneg D)
    (show D ^ 2 < d ^ 2 + D ^ 2 by nlinarith)
  rw [Real.sqrt_sq hD] at hs
  exact sub_pos.mpr hs

theorem collarRadius_identity {d D : ℝ} :
    collarRadius d D ^ 2 + 2 * D * collarRadius d D = d ^ 2 := by
  have hs := Real.sq_sqrt (show 0 ≤ d ^ 2 + D ^ 2 by positivity)
  dsimp [collarRadius]
  nlinarith

theorem distance_sub_width_le_radius {d D : ℝ} (hd : 0 ≤ d) :
    d - D ≤ collarRadius d D := by
  have hs := Real.sqrt_le_sqrt (show d ^ 2 ≤ d ^ 2 + D ^ 2 by positivity)
  rw [Real.sqrt_sq hd] at hs
  exact sub_le_sub_right hs D

/-- The actual time shift retains the project's Lorentz signature (-,+,+,+). -/
theorem time_shift_square (x y : MinkowskiSpace) (t : ℝ) :
    lorentzInner (y + Pi.single 0 t - x) (y + Pi.single 0 t - x) =
      lorentzInner (x - y) (x - y) + 2 * t * (x 0 - y 0) - t ^ 2 := by
  rw [lorentz_square, lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same,
    Pi.single_eq_of_ne (by decide : (1 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 0), add_zero]
  ring

/-- Arbitrary shapes and spatial diameters are allowed: the two explicit geometric
bounds earn the locality interval used by the actual analytic continuation. -/
theorem time_collar {O V : Set MinkowskiSpace} {d D : ℝ}
    (hd : 0 < d) (hD : 0 ≤ D)
    (hwidth : ∀ x ∈ O, ∀ y ∈ V, |x 0 - y 0| ≤ D)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y)) :
    ∀ t : ℝ, |t| < collarRadius d D →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O := by
  intro t ht
  rw [timeElement, translation_region]
  rintro _ ⟨y, hy, rfl⟩ x hx
  rw [time_shift_square]
  have hprod : |t * (x 0 - y 0)| ≤ |t| * D := by
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_left (hwidth x hx y hy) (abs_nonneg t)
  have hneg := neg_abs_le (t * (x 0 - y 0))
  have hs := collarRadius_identity (d := d) (D := D)
  have hp := collarRadius_pos hd hD
  have hsq := (sq_lt_sq₀ (abs_nonneg t) hp.le).mpr ht
  have hlin := mul_le_mul_of_nonneg_left ht.le hD
  have hsep' := hsep x hx y hy
  nlinarith [sq_abs t]

variable (m : ℝ) (hm : 0 < m)

/-- The earned collar feeds the actual holomorphic continuation and operator norms. -/
theorem covariance_le_radius {O V : Set MinkowskiSpace} {d D : ℝ}
    (hd : 0 < d) (hD : 0 ≤ D)
    (hwidth : ∀ x ∈ O, ∀ y ∈ V, |x 0 - y 0| ≤ D)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    ‖localCovariance m hm O V A B‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * collarRadius d D) :=
  FreeScalarLocalityDecay.vacuum_covariance_le_norms m hm O V
    (collarRadius_pos hd hD) (time_collar hd hD hwidth hsep) A B

/-- The constant depends only on the chosen cross-time bound, not spatial size. -/
theorem covariance_le_distance {O V : Set MinkowskiSpace} {d D : ℝ}
    (hd : 0 < d) (hD : 0 ≤ D)
    (hwidth : ∀ x ∈ O, ∀ y ∈ V, |x 0 - y 0| ≤ D)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    ‖localCovariance m hm O V A B‖ ≤ Real.exp ((2 * Real.pi * m) * D) *
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * d) := by
  have he : Real.exp (-(2 * Real.pi * m) * collarRadius d D) ≤
      Real.exp ((2 * Real.pi * m) * D) * Real.exp (-(2 * Real.pi * m) * d) := by
    rw [← Real.exp_add]
    apply Real.exp_le_exp.mpr
    have hr : 0 < 2 * Real.pi * m := by positivity
    have hs := distance_sub_width_le_radius (D := D) hd.le
    nlinarith
  calc
    _ ≤ _ := covariance_le_radius m hm hd hD hwidth hsep A B
    _ ≤ ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          (Real.exp ((2 * Real.pi * m) * D) * Real.exp (-(2 * Real.pi * m) * d)) :=
      mul_le_mul_of_nonneg_left he (by positivity)
    _ = _ := by ring

/-- Actual covariance is invariant under simultaneous public Poincare transport. -/
theorem localCovariance_transform (g : PoincareCover) (O V : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    localCovariance m hm (poincareActOnRegion g O) (poincareActOnRegion g V)
      (transform m hm g O A) (transform m hm g V B) = localCovariance m hm O V A B := by
  simp only [localCovariance, embed_transform, ← map_mul, vacuumState_invariant]

/-- Surjectivity of actual covariance transport covers all target-region operators.
The width hypothesis is measured in the original common frame, and separation is
stated in the transformed regions. -/
theorem frame_covariance_le_distance (g : PoincareCover) (O V : Set MinkowskiSpace)
    {d D : ℝ} (hd : 0 < d) (hD : 0 ≤ D)
    (hwidth : ∀ x ∈ O, ∀ y ∈ V, |x 0 - y 0| ≤ D)
    (hsep : ∀ x ∈ poincareActOnRegion g O, ∀ y ∈ poincareActOnRegion g V,
      d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (A : regionAlgebra m hm (poincareActOnRegion g O))
    (B : regionAlgebra m hm (poincareActOnRegion g V)) :
    ‖localCovariance m hm (poincareActOnRegion g O) (poincareActOnRegion g V) A B‖ ≤
      Real.exp ((2 * Real.pi * m) * D) *
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * d) := by
  obtain ⟨a, rfl⟩ := transform_surjective m hm g O A
  obtain ⟨b, rfl⟩ := transform_surjective m hm g V B
  have hs : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y) := by
    intro x hx y hy
    have h := hsep (pointAction g x) (mem_image_of_mem _ hx)
      (pointAction g y) (mem_image_of_mem _ hy)
    rw [pointAction_square] at h
    exact h
  rw [localCovariance_transform, norm_transform, norm_transform]
  exact covariance_le_distance m hm hd hD hwidth hs a b

/-- One positive constant precedes every region, frame, operator and distance.
Only the fixed cross-time width is chosen before this constant. -/
theorem uniform_time_width_bound (D : ℝ) (hD : 0 ≤ D) :
    ∃ C : ℝ, C = Real.exp ((2 * Real.pi * m) * D) ∧ 0 < C ∧
      ∀ (g : PoincareCover) (O V : Set MinkowskiSpace),
      ∀ (A : regionAlgebra m hm (poincareActOnRegion g O))
        (B : regionAlgebra m hm (poincareActOnRegion g V)),
      ∀ d : ℝ, 0 < d →
        (∀ x ∈ O, ∀ y ∈ V, |x 0 - y 0| ≤ D) →
        (∀ x ∈ poincareActOnRegion g O, ∀ y ∈ poincareActOnRegion g V,
          d ^ 2 ≤ lorentzInner (x - y) (x - y)) →
        ‖localCovariance m hm (poincareActOnRegion g O) (poincareActOnRegion g V) A B‖ ≤
          C * ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
            ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
              Real.exp (-(2 * Real.pi * m) * d) := by
  refine ⟨_, rfl, Real.exp_pos _, ?_⟩
  intro g O V A B d hd hw hs
  exact frame_covariance_le_distance m hm g O V hd hD hw hs A B

assert_pure_kernel collarRadius
assert_pure_kernel collarRadius_pos
assert_pure_kernel collarRadius_identity
assert_pure_kernel distance_sub_width_le_radius
assert_pure_kernel time_shift_square
assert_pure_kernel time_collar
assert_pure_kernel covariance_le_radius
assert_pure_kernel covariance_le_distance
assert_pure_kernel localCovariance_transform
assert_pure_kernel frame_covariance_le_distance
assert_pure_kernel uniform_time_width_bound
#print axioms time_collar
#print axioms uniform_time_width_bound
end PhysProof.FreeScalarTimeWidthClustering
