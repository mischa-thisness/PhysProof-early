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
  have hs := Real.sqrt_le_sqrt (show d ^ 2 ≤ d ^ 2 + D ^ 2 by nlinarith [sq_nonneg D])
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

/-- Bounded region pairs have some finite cross-time bound. The bound is allowed
to depend on the pair; this does not create one universal HK constant. -/
theorem exists_time_width_of_bounded {O V : Set MinkowskiSpace}
    (hO : Bornology.IsBounded O) (hV : Bornology.IsBounded V) :
    ∃ D : ℝ, 0 ≤ D ∧ ∀ x ∈ O, ∀ y ∈ V, |x 0 - y 0| ≤ D := by
  obtain ⟨R, hR, hxR⟩ := hO.exists_pos_norm_le
  obtain ⟨S, hS, hyS⟩ := hV.exists_pos_norm_le
  refine ⟨R + S, by positivity, ?_⟩
  intro x hx y hy
  calc
    |x 0 - y 0| ≤ |x 0| + |y 0| := abs_sub _ _
    _ ≤ ‖x‖ + ‖y‖ := add_le_add
      (by simpa only [Real.norm_eq_abs] using norm_le_pi_norm x 0)
      (by simpa only [Real.norm_eq_abs] using norm_le_pi_norm y 0)
    _ ≤ R + S := add_le_add (hxR x hx) (hyS y hy)

/-- Every bounded pair has a constant before every operator and distance, with
no spatial-shape restriction. Its dependence on the pair is explicit in the order. -/
theorem bounded_pair_bound (O V : Set MinkowskiSpace)
    (hO : Bornology.IsBounded O) (hV : Bornology.IsBounded V) :
    ∃ C : ℝ, 0 < C ∧ ∀ (g : PoincareCover),
      ∀ (A : regionAlgebra m hm (poincareActOnRegion g O))
        (B : regionAlgebra m hm (poincareActOnRegion g V)),
      ∀ d : ℝ, 0 < d →
        (∀ x ∈ poincareActOnRegion g O, ∀ y ∈ poincareActOnRegion g V,
          d ^ 2 ≤ lorentzInner (x - y) (x - y)) →
        ‖localCovariance m hm (poincareActOnRegion g O) (poincareActOnRegion g V) A B‖ ≤
          C * ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
            ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
              Real.exp (-(2 * Real.pi * m) * d) := by
  obtain ⟨D, hD, hw⟩ := exists_time_width_of_bounded hO hV
  refine ⟨Real.exp ((2 * Real.pi * m) * D), Real.exp_pos _, ?_⟩
  intro g A B d hd hs
  exact frame_covariance_le_distance m hm g O V hd hD hw hs A B

/-- Concrete rational point whose coordinate-time collar has exactly radius two. -/
def sharpPoint : MinkowskiSpace := ![(3 : ℝ), 5, 0, 0]

theorem sharp_geometry :
    |(0 : MinkowskiSpace) 0 - sharpPoint 0| = 3 ∧
      lorentzInner (0 - sharpPoint) (0 - sharpPoint) = 4 ^ 2 ∧
      collarRadius 4 3 = 2 := by
  norm_num [sharpPoint, lorentz_square, collarRadius, Matrix.cons_val_two, Matrix.cons_val_three]

/-- The rational pair attains the guaranteed collar. A larger coordinate-time
collar fails at a null displacement. This limits this method, not the physical
covariance estimate and not the original HK assertion. -/
theorem sharp_collar_control :
    (∀ t : ℝ, |t| < 2 →
      poincareActOnRegion (timeElement t) {sharpPoint} ⊆ causalComplement {0}) ∧
    (∀ r : ℝ, 2 < r → ¬ (∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) {sharpPoint} ⊆ causalComplement {0})) := by
  constructor
  · have hw : ∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ ({sharpPoint} : Set MinkowskiSpace),
        |x 0 - y 0| ≤ 3 := by
      intro x hx y hy
      rw [mem_singleton_iff.mp hx, mem_singleton_iff.mp hy, sharp_geometry.1]
    have hs : ∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ ({sharpPoint} : Set MinkowskiSpace),
        (4 : ℝ) ^ 2 ≤ lorentzInner (x - y) (x - y) := by
      intro x hx y hy
      rw [mem_singleton_iff.mp hx, mem_singleton_iff.mp hy, sharp_geometry.2.1]
    simpa only [sharp_geometry.2.2] using time_collar (by norm_num : (0 : ℝ) < 4)
      (by norm_num : (0 : ℝ) ≤ 3) hw hs
  · intro r hr h
    have hh := h 2 (by simpa using hr)
    rw [timeElement, translation_region] at hh
    have hp := hh (mem_image_of_mem _ (mem_singleton sharpPoint)) 0 (mem_singleton 0)
    change 0 < lorentzInner (sharpPoint + Pi.single 0 2 - (0 : MinkowskiSpace))
      (sharpPoint + Pi.single 0 2 - (0 : MinkowskiSpace)) at hp
    rw [time_shift_square, sharp_geometry.2.1] at hp
    norm_num [sharpPoint] at hp

/-- The actual support mode and every spatial translate have cross-time width two. -/
theorem mode_time_width (L : ℝ) :
    ∀ x ∈ modeRegion m hm, ∀ y ∈ translatedMode m hm L, |x 0 - y 0| ≤ 2 := by
  intro x hx y hy
  have hx0 := modeRegion_subset_box m hm hx 0
  have hy' := translatedMode_subset m hm L hy
  rw [translatedBox_image] at hy'
  obtain ⟨z, hz, rfl⟩ := hy'
  have hz0 := hz 0
  simp only [Pi.add_apply, Pi.single_eq_of_ne (by decide : (0 : Fin 4) ≠ 1), add_zero]
  exact (abs_sub _ _).trans (by linarith)

/-- The original-distance prefactor improves to exp(4*pi*m) for the genuine
support-localized mode family, in every simultaneous public Poincare frame. -/
theorem modeCorrelation_width_bound (g : PoincareCover)
    (C : regionAlgebra m hm (modeRegion m hm))
    (hC : vacuumState m hm (embed m hm (modeRegion m hm) C) = 0)
    {L d : ℝ} (hd : 0 < d)
    (hsep : ∀ x ∈ poincareActOnRegion g (modeRegion m hm),
      ∀ y ∈ poincareActOnRegion g (translatedMode m hm L),
        d ^ 2 ≤ lorentzInner (x - y) (x - y)) :
    ‖modeCorrelation m hm g C L‖ ≤ Real.exp (4 * Real.pi * m) *
      ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
        Real.exp (-(2 * Real.pi * m) * d) := by
  let A := transform m hm g (modeRegion m hm) (star C)
  let B := transform m hm g (translatedMode m hm L)
    (transform m hm (spatialElement L) (modeRegion m hm) C)
  have hb := frame_covariance_le_distance m hm g (modeRegion m hm)
    (translatedMode m hm L) hd (by norm_num : (0 : ℝ) ≤ 2)
      (mode_time_width m hm L) hsep A B
  have hEA : embed m hm _ A =
      star (action m hm g (embed m hm (modeRegion m hm) C)) := by
    dsimp only [A]
    rw [embed_transform, map_star, map_star]
  have hET : embed m hm (translatedMode m hm L)
      (transform m hm (spatialElement L) (modeRegion m hm) C) =
      action m hm (spatialElement L) (embed m hm (modeRegion m hm) C) :=
    embed_transform m hm (spatialElement L) (modeRegion m hm) C
  have hEB : embed m hm _ B = action m hm g
      (action m hm (spatialElement L) (embed m hm (modeRegion m hm) C)) :=
    (embed_transform m hm g (translatedMode m hm L)
      (transform m hm (spatialElement L) (modeRegion m hm) C)).trans
        (congrArg (action m hm g) hET)
  have he : localCovariance m hm _ _ A B = modeCorrelation m hm g C L := by
    simp only [localCovariance, modeCorrelation, hEA, hEB, vacuumState_invariant,
      hC, mul_zero, sub_zero]
  rw [he] at hb
  dsimp only [A, B] at hb
  rw [norm_transform m hm g (modeRegion m hm) (star C),
    norm_transform m hm g (translatedMode m hm L)
      (transform m hm (spatialElement L) (modeRegion m hm) C),
    norm_transform m hm (spatialElement L) (modeRegion m hm) C] at hb
  have hstar : ‖((star C : regionAlgebra m hm (modeRegion m hm)) :
      ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
    change ‖star (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ = _
    exact norm_star _
  rw [hstar] at hb
  have hr : (2 * Real.pi * m) * 2 = 4 * Real.pi * m := by ring
  rw [hr] at hb
  simpa only [pow_two, mul_assoc] using hb

/-- The sharper estimate acts on a nonscalar, positive-variance actual observable.
Its correlation is nonzero at zero and tends to zero at infinity; no separated
cross coefficient is asserted nonzero. -/
theorem nontrivial_time_width_control :
    ∃ C : regionAlgebra m hm (modeRegion m hm),
      vacuumState m hm (embed m hm (modeRegion m hm) C) = 0 ∧
      (∀ c : ℂ, (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      ∀ g : PoincareCover,
        0 < (modeCorrelation m hm g C 0).re ∧ modeCorrelation m hm g C 0 ≠ 0 ∧
        (∀ L d : ℝ, 0 < d →
          (∀ x ∈ poincareActOnRegion g (modeRegion m hm),
            ∀ y ∈ poincareActOnRegion g (translatedMode m hm L),
              d ^ 2 ≤ lorentzInner (x - y) (x - y)) →
          ‖modeCorrelation m hm g C L‖ ≤ Real.exp (4 * Real.pi * m) *
            ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
              Real.exp (-(2 * Real.pi * m) * d)) ∧
        Tendsto (modeCorrelation m hm g C) atTop (𝓝 0) := by
  obtain ⟨C, hC, hp, hn⟩ := mode_observable_control m hm
  refine ⟨C, hC, hn, fun g => ⟨?_, ?_, ?_, modeCorrelation_tendsto_zero m hm g C hC⟩⟩
  · simpa only [modeCorrelation_zero] using hp
  · intro hz
    have hpos : 0 < (modeCorrelation m hm g C 0).re := by
      simpa only [modeCorrelation_zero] using hp
    rw [hz, Complex.zero_re] at hpos
    exact (lt_irrefl 0) hpos
  · intro L d hd hs
    exact modeCorrelation_width_bound m hm g C hC hd hs

example : collarRadius 4 3 = 2 := sharp_geometry.2.2
example (g : PoincareCover) :
    Bornology.IsBounded (poincareActOnRegion g (modeRegion m hm)) ∧
    (∀ x ∈ poincareActOnRegion g (modeRegion m hm),
      ∀ y ∈ poincareActOnRegion g (translatedMode m hm 5),
        (1 : ℝ) ^ 2 ≤ lorentzInner (x - y) (x - y)) := by
  have h := mode_family_geometry m hm g (by norm_num : (4 : ℝ) < 5)
  exact ⟨h.2.2.1, by simpa only [show (5 : ℝ) - 4 = 1 by norm_num] using h.2.2.2.2.2.2⟩

#check uniform_time_width_bound
#check bounded_pair_bound
#check sharp_collar_control
#check nontrivial_time_width_control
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
assert_pure_kernel exists_time_width_of_bounded
assert_pure_kernel bounded_pair_bound
assert_pure_kernel sharpPoint
assert_pure_kernel sharp_geometry
assert_pure_kernel sharp_collar_control
assert_pure_kernel mode_time_width
assert_pure_kernel modeCorrelation_width_bound
assert_pure_kernel nontrivial_time_width_control
#print axioms time_collar
#print axioms covariance_le_radius
#print axioms uniform_time_width_bound
#print axioms bounded_pair_bound
#print axioms sharp_collar_control
#print axioms modeCorrelation_width_bound
#print axioms nontrivial_time_width_control
end PhysProof.FreeScalarTimeWidthClustering
