import PhysProof.Physics.QFT.FreeField.FreeScalarSpatialExponentialClustering
import PhysProof.Physics.QFT.Axioms.MinkowskiCausal

/-!
# Actual frame covariance and the limit of a common time-collar strategy

Simultaneous Poincare transformations preserve the actual bounded-observable
covariance estimate. The geometric obstruction below concerns only an attempted
inference from invariant pairwise distance to one common unit-timelike collar;
it does not refute the original Haag--Kastler mass-gap statement.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FreeScalarLorentzFrameClustering
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarCompactLocalMode
open FreeScalarLocalityBoundaryMatching FreeScalarSpatialExponentialClustering

/-- The actual affine spacetime map underlying `poincareActOnRegion`. -/
def pointAction (g : PoincareCover) (x : MinkowskiSpace) : MinkowskiSpace :=
  lorentzAction (sl2c_to_lorentz g.2) x + g.1

theorem region_eq_image (g : PoincareCover) (O : Set MinkowskiSpace) :
    poincareActOnRegion g O = pointAction g '' O := rfl

theorem pointAction_continuous (g : PoincareCover) : Continuous (pointAction g) :=
  (continuous_const.matrix_mulVec continuous_id).add continuous_const

/-- The transformed local regions are still bounded. -/
theorem transformed_bounded (g : PoincareCover) {O : Set MinkowskiSpace}
    (hO : Bornology.IsBounded O) : Bornology.IsBounded (poincareActOnRegion g O) := by
  rw [region_eq_image]
  exact ((hO.isCompact_closure.image (pointAction_continuous g)).isBounded).subset
    (image_mono subset_closure)

theorem lorentz_inner_map (Λ : RestrictedLorentzGroup) (x y : MinkowskiSpace) :
    lorentzInner (lorentzAction Λ x) (lorentzAction Λ y) = lorentzInner x y := by
  change dotProduct (minkowskiMetric.mulVec (Λ.val.mulVec x)) (Λ.val.mulVec y) =
    dotProduct (minkowskiMetric.mulVec x) y
  calc
    _ = dotProduct y (Λ.val.transpose.mulVec
        (minkowskiMetric.mulVec (Λ.val.mulVec x))) := by
      symm
      rw [Matrix.dotProduct_mulVec, Matrix.vecMul_transpose, dotProduct_comm]
    _ = dotProduct y ((Λ.val.transpose * minkowskiMetric * Λ.val).mulVec x) := by
      simp only [Matrix.mulVec_mulVec, Matrix.mul_assoc]
    _ = _ := by rw [Λ.property.1, dotProduct_comm]

theorem pointAction_sub (g : PoincareCover) (x y : MinkowskiSpace) :
    pointAction g x - pointAction g y = lorentzAction (sl2c_to_lorentz g.2) (x - y) := by
  simp only [pointAction, add_sub_add_right_eq_sub, lorentzAction, Matrix.mulVec_sub]

theorem pointAction_square (g : PoincareCover) (x y : MinkowskiSpace) :
    lorentzInner (pointAction g x - pointAction g y) (pointAction g x - pointAction g y) =
      lorentzInner (x - y) (x - y) := by
  rw [pointAction_sub, lorentz_inner_map]

/-- The transformed time axis is an actual unit timelike direction. -/
def frameTime (g : PoincareCover) : MinkowskiSpace :=
  lorentzAction (sl2c_to_lorentz g.2) (Pi.single 0 1)

theorem frameTime_unit (g : PoincareCover) : lorentzInner (frameTime g) (frameTime g) = -1 := by
  rw [frameTime, lorentz_inner_map]
  norm_num [lorentzInner_apply, Pi.single_apply, Fin.ext_iff]

theorem pointAction_add_time (g : PoincareCover) (x : MinkowskiSpace) (t : ℝ) :
    pointAction g (x + Pi.single 0 t) = pointAction g x + t • frameTime g := by
  have he : (Pi.single 0 t : MinkowskiSpace) = t • (Pi.single 0 1 : MinkowskiSpace) := by
    ext i
    by_cases hi : i = 0 <;> simp [Pi.single_apply, hi]
  simp only [pointAction, frameTime, he, lorentzAction, Matrix.mulVec_add,
    Matrix.mulVec_smul]
  abel

/-- Directional translation of a region, with the direction stated explicitly. -/
def directionTranslate (u : MinkowskiSpace) (t : ℝ) (O : Set MinkowskiSpace) :
    Set MinkowskiSpace := (fun x => x + t • u) '' O

theorem frame_direction_translate (g : PoincareCover) (t : ℝ) (O : Set MinkowskiSpace) :
    directionTranslate (frameTime g) t (poincareActOnRegion g O) =
      poincareActOnRegion g (poincareActOnRegion (timeElement t) O) := by
  rw [timeElement, translation_region, region_eq_image, region_eq_image,
    directionTranslate, image_image, image_image]
  congr 1
  funext x
  exact (pointAction_add_time g x t).symm

/-- The transformed boxes retain their earned collar along the transformed time axis. -/
theorem transformed_boxes_collar (g : PoincareCover) {L : ℝ} (hL : 4 < L)
    (t : ℝ) (ht : |t| < L - 4) :
    directionTranslate (frameTime g) t (poincareActOnRegion g (translatedBox L)) ⊆
      causalComplement (poincareActOnRegion g box) := by
  rw [frame_direction_translate, region_eq_image, region_eq_image]
  rintro _ ⟨y, hy, rfl⟩ _ ⟨x, hx, rfl⟩
  change 0 < lorentzInner (pointAction g y - pointAction g x)
    (pointAction g y - pointAction g x)
  rw [pointAction_square]
  exact translatedBox_time_collar hL t ht hy x hx

/-- A common unit-timelike collar would require spacelike separation throughout this interval. -/
def HasDirectionCollar (O V : Set MinkowskiSpace) (u : MinkowskiSpace) (r : ℝ) : Prop :=
  ∀ t : ℝ, |t| < r → directionTranslate u t V ⊆ causalComplement O

theorem square_add_direction (q u : MinkowskiSpace) (t : ℝ) :
    lorentzInner (q + t • u) (q + t • u) =
      lorentzInner q q + 2 * t * lorentzInner q u + t^2 * lorentzInner u u := by
  simp only [lorentzInner_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  ring

/-- Two individually unit-spacelike points with opposite time components. -/
def obstructionPlus : MinkowskiSpace := ![(3 / 4 : ℝ), 5 / 4, 0, 0]

def obstructionMinus : MinkowskiSpace := ![(-3 / 4 : ℝ), 5 / 4, 0, 0]

def obstructionRegion : Set MinkowskiSpace := {obstructionPlus, obstructionMinus}

theorem obstruction_squares :
    lorentzInner obstructionPlus obstructionPlus = 1 ∧
      lorentzInner obstructionMinus obstructionMinus = 1 := by
  norm_num [lorentzInner_apply, obstructionPlus, obstructionMinus,
    Matrix.cons_val_two, Matrix.cons_val_three]

theorem obstruction_inner_large (u : MinkowskiSpace) (hu : lorentzInner u u = -1) :
    (3 / 4 : ℝ) ≤ |lorentzInner obstructionPlus u| ∨
      (3 / 4 : ℝ) ≤ |lorentzInner obstructionMinus u| := by
  have hu0 : 1 ≤ |u 0| := by
    rw [lorentzInner_apply] at hu
    nlinarith [sq_nonneg (u 1), sq_nonneg (u 2), sq_nonneg (u 3), sq_abs (u 0), abs_nonneg (u 0)]
  have hd : lorentzInner obstructionMinus u - lorentzInner obstructionPlus u =
      (3 / 2 : ℝ) * u 0 := by
    simp only [lorentzInner_apply, obstructionPlus, obstructionMinus,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.cons_val_three]
    ring
  have h := abs_sub (lorentzInner obstructionMinus u) (lorentzInner obstructionPlus u)
  rw [hd, abs_mul] at h
  norm_num at h
  by_contra! hn
  nlinarith

theorem obstruction_shift {q u : MinkowskiSpace}
    (hq : lorentzInner q q = 1) (hu : lorentzInner u u = -1)
    (hlarge : (3 / 4 : ℝ) ≤ |lorentzInner q u|) :
    ∃ t : ℝ, |t| = 3 / 4 ∧ lorentzInner (q + t • u) (q + t • u) ≤ -(11 / 16 : ℝ) := by
  by_cases h : 0 ≤ lorentzInner q u
  · rw [abs_of_nonneg h] at hlarge
    refine ⟨-3 / 4, by norm_num, ?_⟩
    rw [square_add_direction, hq, hu]
    nlinarith
  · rw [abs_of_neg (lt_of_not_ge h)] at hlarge
    refine ⟨3 / 4, by norm_num, ?_⟩
    rw [square_add_direction, hq, hu]
    nlinarith

/-- Every original invariant-distance premise holds at d=1 for the two-point region. -/
theorem obstruction_all_pairs :
    obstructionRegion ⊆ causalComplement {0} ∧
      ∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ obstructionRegion,
        (1 : ℝ)^2 ≤ lorentzInner (x-y) (x-y) := by
  constructor
  · intro y hy x hx
    rcases mem_insert_iff.mp hy with rfl | hy
    · simpa only [mem_singleton_iff.mp hx, sub_zero, obstruction_squares.1] using
        (by norm_num : (0 : ℝ) < 1)
    · have he := mem_singleton_iff.mp hy
      simpa only [he, mem_singleton_iff.mp hx, sub_zero, obstruction_squares.2] using
        (by norm_num : (0 : ℝ) < 1)
  · rintro x (rfl : x = 0) y hy
    rcases mem_insert_iff.mp hy with rfl | hy
    · norm_num [lorentzInner_apply, obstructionPlus, Matrix.cons_val_two, Matrix.cons_val_three]
    · rw [mem_singleton_iff.mp hy]
      norm_num [lorentzInner_apply, obstructionMinus, Matrix.cons_val_two, Matrix.cons_val_three]

/-- No choice of unit timelike direction supplies a common radius-one collar.
This is a geometric obstruction to that proof strategy, not to HK clustering. -/
theorem no_common_unit_time_collar (u : MinkowskiSpace) (hu : lorentzInner u u = -1) :
    ¬ HasDirectionCollar {0} obstructionRegion u 1 := by
  intro hc
  obtain ⟨q, hq, t, ht, hbad⟩ : ∃ q ∈ obstructionRegion, ∃ t : ℝ,
      |t| = 3 / 4 ∧ lorentzInner (q + t • u) (q + t • u) ≤ -(11 / 16 : ℝ) := by
    rcases obstruction_inner_large u hu with hp | hm
    · obtain ⟨t, ht, hb⟩ := obstruction_shift obstruction_squares.1 hu hp
      exact ⟨obstructionPlus, mem_insert _ _, t, ht, hb⟩
    · obtain ⟨t, ht, hb⟩ := obstruction_shift obstruction_squares.2 hu hm
      exact ⟨obstructionMinus, mem_insert_of_mem _ (mem_singleton _), t, ht, hb⟩
  have hpos := hc t (by rw [ht]; norm_num) (mem_image_of_mem _ hq) 0 (mem_singleton _)
  rw [sub_zero] at hpos
  linarith

/-- In particular, no time axis obtained from a public Poincare frame supplies this collar. -/
theorem no_common_frame_time_collar (g : PoincareCover) :
    ¬ HasDirectionCollar {0} obstructionRegion (frameTime g) 1 :=
  no_common_unit_time_collar _ (frameTime_unit g)

/-- A single rational spacelike point admits a proper unit-timelike collar. -/
def singletonTime : MinkowskiSpace := ![(5 / 4 : ℝ), 3 / 4, 0, 0]

theorem singleton_control :
    lorentzInner singletonTime singletonTime = -1 ∧
      0 < singletonTime 0 ∧
      lorentzInner obstructionPlus singletonTime = 0 ∧
      HasDirectionCollar {0} {obstructionPlus} singletonTime 1 := by
  refine ⟨by norm_num [lorentzInner_apply, singletonTime,
    Matrix.cons_val_two, Matrix.cons_val_three], by norm_num [singletonTime],
    by norm_num [lorentzInner_apply, obstructionPlus, singletonTime,
      Matrix.cons_val_two, Matrix.cons_val_three], ?_⟩
  intro t ht y hy x hx
  obtain ⟨q, hq, rfl⟩ := hy
  rw [mem_singleton_iff.mp hq, mem_singleton_iff.mp hx, sub_zero, square_add_direction]
  norm_num [lorentzInner_apply, obstructionPlus, singletonTime,
      Matrix.cons_val_two, Matrix.cons_val_three]
  have hs := (sq_lt_sq₀ (abs_nonneg t) (by norm_num : (0 : ℝ) ≤ 1)).mpr ht
  nlinarith [sq_abs t]

/-- A rational proper orthochronous boost realizing the singleton's adapted time axis. -/
def singletonBoost : RestrictedLorentzGroup :=
  ⟨!![(5 / 4 : ℝ), 3 / 4, 0, 0; 3 / 4, 5 / 4, 0, 0; 0, 0, 1, 0; 0, 0, 0, 1], by
    constructor
    · ext i j
      fin_cases i <;> fin_cases j <;>
        simp only [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_four]
      · change
          ((5 / 4) * (-1) + (3 / 4) * 0 + 0 * 0 + 0 * 0) * (5 / 4) +
          ((5 / 4) * 0 + (3 / 4) * 1 + 0 * 0 + 0 * 0) * (3 / 4) +
          ((5 / 4) * 0 + (3 / 4) * 0 + 0 * 1 + 0 * 0) * 0 +
          ((5 / 4) * 0 + (3 / 4) * 0 + 0 * 0 + 0 * 1) * 0 = (-1)
        norm_num
      · change
          ((5 / 4) * (-1) + (3 / 4) * 0 + 0 * 0 + 0 * 0) * (3 / 4) +
          ((5 / 4) * 0 + (3 / 4) * 1 + 0 * 0 + 0 * 0) * (5 / 4) +
          ((5 / 4) * 0 + (3 / 4) * 0 + 0 * 1 + 0 * 0) * 0 +
          ((5 / 4) * 0 + (3 / 4) * 0 + 0 * 0 + 0 * 1) * 0 = 0
        norm_num
      · change
          ((5 / 4) * (-1) + (3 / 4) * 0 + 0 * 0 + 0 * 0) * 0 +
          ((5 / 4) * 0 + (3 / 4) * 1 + 0 * 0 + 0 * 0) * 0 +
          ((5 / 4) * 0 + (3 / 4) * 0 + 0 * 1 + 0 * 0) * 1 +
          ((5 / 4) * 0 + (3 / 4) * 0 + 0 * 0 + 0 * 1) * 0 = 0
        norm_num
      · change
          ((5 / 4) * (-1) + (3 / 4) * 0 + 0 * 0 + 0 * 0) * 0 +
          ((5 / 4) * 0 + (3 / 4) * 1 + 0 * 0 + 0 * 0) * 0 +
          ((5 / 4) * 0 + (3 / 4) * 0 + 0 * 1 + 0 * 0) * 0 +
          ((5 / 4) * 0 + (3 / 4) * 0 + 0 * 0 + 0 * 1) * 1 = 0
        norm_num
      · change
          ((3 / 4) * (-1) + (5 / 4) * 0 + 0 * 0 + 0 * 0) * (5 / 4) +
          ((3 / 4) * 0 + (5 / 4) * 1 + 0 * 0 + 0 * 0) * (3 / 4) +
          ((3 / 4) * 0 + (5 / 4) * 0 + 0 * 1 + 0 * 0) * 0 +
          ((3 / 4) * 0 + (5 / 4) * 0 + 0 * 0 + 0 * 1) * 0 = 0
        norm_num
      · change
          ((3 / 4) * (-1) + (5 / 4) * 0 + 0 * 0 + 0 * 0) * (3 / 4) +
          ((3 / 4) * 0 + (5 / 4) * 1 + 0 * 0 + 0 * 0) * (5 / 4) +
          ((3 / 4) * 0 + (5 / 4) * 0 + 0 * 1 + 0 * 0) * 0 +
          ((3 / 4) * 0 + (5 / 4) * 0 + 0 * 0 + 0 * 1) * 0 = 1
        norm_num
      · change
          ((3 / 4) * (-1) + (5 / 4) * 0 + 0 * 0 + 0 * 0) * 0 +
          ((3 / 4) * 0 + (5 / 4) * 1 + 0 * 0 + 0 * 0) * 0 +
          ((3 / 4) * 0 + (5 / 4) * 0 + 0 * 1 + 0 * 0) * 1 +
          ((3 / 4) * 0 + (5 / 4) * 0 + 0 * 0 + 0 * 1) * 0 = 0
        norm_num
      · change
          ((3 / 4) * (-1) + (5 / 4) * 0 + 0 * 0 + 0 * 0) * 0 +
          ((3 / 4) * 0 + (5 / 4) * 1 + 0 * 0 + 0 * 0) * 0 +
          ((3 / 4) * 0 + (5 / 4) * 0 + 0 * 1 + 0 * 0) * 0 +
          ((3 / 4) * 0 + (5 / 4) * 0 + 0 * 0 + 0 * 1) * 1 = 0
        norm_num
      · change
          (0 * (-1) + 0 * 0 + 1 * 0 + 0 * 0) * (5 / 4) +
          (0 * 0 + 0 * 1 + 1 * 0 + 0 * 0) * (3 / 4) +
          (0 * 0 + 0 * 0 + 1 * 1 + 0 * 0) * 0 +
          (0 * 0 + 0 * 0 + 1 * 0 + 0 * 1) * 0 = 0
        norm_num
      · change
          (0 * (-1) + 0 * 0 + 1 * 0 + 0 * 0) * (3 / 4) +
          (0 * 0 + 0 * 1 + 1 * 0 + 0 * 0) * (5 / 4) +
          (0 * 0 + 0 * 0 + 1 * 1 + 0 * 0) * 0 +
          (0 * 0 + 0 * 0 + 1 * 0 + 0 * 1) * 0 = 0
        norm_num
      · change
          (0 * (-1) + 0 * 0 + 1 * 0 + 0 * 0) * 0 +
          (0 * 0 + 0 * 1 + 1 * 0 + 0 * 0) * 0 +
          (0 * 0 + 0 * 0 + 1 * 1 + 0 * 0) * 1 +
          (0 * 0 + 0 * 0 + 1 * 0 + 0 * 1) * 0 = 1
        norm_num
      · change
          (0 * (-1) + 0 * 0 + 1 * 0 + 0 * 0) * 0 +
          (0 * 0 + 0 * 1 + 1 * 0 + 0 * 0) * 0 +
          (0 * 0 + 0 * 0 + 1 * 1 + 0 * 0) * 0 +
          (0 * 0 + 0 * 0 + 1 * 0 + 0 * 1) * 1 = 0
        norm_num
      · change
          (0 * (-1) + 0 * 0 + 0 * 0 + 1 * 0) * (5 / 4) +
          (0 * 0 + 0 * 1 + 0 * 0 + 1 * 0) * (3 / 4) +
          (0 * 0 + 0 * 0 + 0 * 1 + 1 * 0) * 0 +
          (0 * 0 + 0 * 0 + 0 * 0 + 1 * 1) * 0 = 0
        norm_num
      · change
          (0 * (-1) + 0 * 0 + 0 * 0 + 1 * 0) * (3 / 4) +
          (0 * 0 + 0 * 1 + 0 * 0 + 1 * 0) * (5 / 4) +
          (0 * 0 + 0 * 0 + 0 * 1 + 1 * 0) * 0 +
          (0 * 0 + 0 * 0 + 0 * 0 + 1 * 1) * 0 = 0
        norm_num
      · change
          (0 * (-1) + 0 * 0 + 0 * 0 + 1 * 0) * 0 +
          (0 * 0 + 0 * 1 + 0 * 0 + 1 * 0) * 0 +
          (0 * 0 + 0 * 0 + 0 * 1 + 1 * 0) * 1 +
          (0 * 0 + 0 * 0 + 0 * 0 + 1 * 1) * 0 = 0
        norm_num
      · change
          (0 * (-1) + 0 * 0 + 0 * 0 + 1 * 0) * 0 +
          (0 * 0 + 0 * 1 + 0 * 0 + 1 * 0) * 0 +
          (0 * 0 + 0 * 0 + 0 * 1 + 1 * 0) * 0 +
          (0 * 0 + 0 * 0 + 0 * 0 + 1 * 1) * 1 = 1
        norm_num
    · constructor
      · rw [Matrix.det_succ_row_zero]
        norm_num [Matrix.det_fin_three, Fin.sum_univ_four, Matrix.submatrix_apply,
          Matrix.cons_val_two, Matrix.cons_val_three, Fin.succAbove]
        norm_num [Fin.ext_iff, Matrix.cons_val_two, Matrix.cons_val_three]
      · norm_num⟩

theorem singletonBoost_axes :
    lorentzAction singletonBoost (Pi.single 0 1) = singletonTime ∧
      lorentzAction singletonBoost (Pi.single 1 1) = obstructionPlus := by
  constructor <;> ext i <;> fin_cases i <;>
    norm_num [lorentzAction, singletonBoost, singletonTime, obstructionPlus,
      Matrix.mulVec, dotProduct, Fin.sum_univ_four, Pi.single_apply,
      Matrix.cons_val_two, Matrix.cons_val_three]

variable (m : ℝ) (hm : 0 < m)

/-- Actual local transport under an arbitrary public Poincare transformation. -/
def transform (g : PoincareCover) (O : Set MinkowskiSpace) (A : regionAlgebra m hm O) :
    regionAlgebra m hm (poincareActOnRegion g O) :=
  ⟨conjugation m hm g A, conjugation_mem m hm g A.property⟩

theorem embed_transform (g : PoincareCover) (O : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) :
    embed m hm (poincareActOnRegion g O) (transform m hm g O A) =
      action m hm g (embed m hm O A) := by
  apply Subtype.ext
  simp only [action_coe, embed_coe]
  rfl

theorem norm_transform (g : PoincareCover) (O : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) :
    ‖(transform m hm g O A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
  norm_conjugation m hm g A

/-- The coefficient is formed from actual observables in the two transformed regions. -/
def frameCovariance (g : PoincareCover) (A B : regionAlgebra m hm box) (L : ℝ) : ℂ :=
  vacuumState m hm
    (embed m hm (poincareActOnRegion g box) (transform m hm g box A) *
      embed m hm (poincareActOnRegion g (translatedBox L))
        (transform m hm g (translatedBox L) (translate m hm L B))) -
  vacuumState m hm (embed m hm (poincareActOnRegion g box) (transform m hm g box A)) *
    vacuumState m hm (embed m hm (poincareActOnRegion g (translatedBox L))
      (transform m hm g (translatedBox L) (translate m hm L B)))

theorem frameCovariance_eq (g : PoincareCover) (A B : regionAlgebra m hm box) (L : ℝ) :
    frameCovariance m hm g A B L = covariance m hm A B L := by
  simp only [frameCovariance, embed_transform, embed_translate,
    ← map_mul, vacuumState_invariant, covariance]

/-- Simultaneous Poincare transformation preserves the full quantitative estimate. -/
theorem frameCovariance_le_exp (g : PoincareCover) (A B : regionAlgebra m hm box) (L : ℝ) :
    ‖frameCovariance m hm g A B L‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L) := by
  rw [frameCovariance_eq]
  exact covariance_le_exp m hm A B L

theorem frameCovariance_tendsto_zero (g : PoincareCover) (A B : regionAlgebra m hm box) :
    Tendsto (frameCovariance m hm g A B) atTop (𝓝 0) :=
  (covariance_tendsto_zero m hm A B).congr (fun L => (frameCovariance_eq m hm g A B L).symm)

/-- The actual transformed star correlation, with both operators transformed together. -/
def frameStarCorrelation (g : PoincareCover) (C : regionAlgebra m hm box) (L : ℝ) : ℂ :=
  vacuumState m hm (star (action m hm g (embed m hm box C)) *
    action m hm g (action m hm (spatialElement L) (embed m hm box C)))

theorem frameStarCorrelation_eq (g : PoincareCover) (C : regionAlgebra m hm box) (L : ℝ) :
    frameStarCorrelation m hm g C L = starCorrelation m hm C L := by
  simp only [frameStarCorrelation, ← map_star, ← map_mul, vacuumState_invariant, starCorrelation]

/-- Positive variance and nonscalarity are properties of the actual transformed local operator. -/
theorem transform_control (g : PoincareCover) (C : regionAlgebra m hm box)
    (hC : vacuumState m hm (embed m hm box C) = 0)
    (hp : 0 < (vacuumState m hm (star (embed m hm box C) * embed m hm box C)).re) :
    vacuumState m hm (embed m hm (poincareActOnRegion g box) (transform m hm g box C)) = 0 ∧
      0 < (vacuumState m hm
        (star (embed m hm (poincareActOnRegion g box) (transform m hm g box C)) *
          embed m hm (poincareActOnRegion g box) (transform m hm g box C))).re ∧
      ∀ c : ℂ, (transform m hm g box C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm) := by
  have hz : vacuumState m hm
      (embed m hm (poincareActOnRegion g box) (transform m hm g box C)) = 0 := by
    rw [embed_transform, vacuumState_invariant, hC]
  have hpos : 0 < (vacuumState m hm
      (star (embed m hm (poincareActOnRegion g box) (transform m hm g box C)) *
        embed m hm (poincareActOnRegion g box) (transform m hm g box C))).re := by
    rw [embed_transform, ← map_star, ← map_mul, vacuumState_invariant]
    exact hp
  exact ⟨hz, hpos, nonscalar_of_positive_variance m hm _ _ hz hpos⟩

/-- One genuine observable supplies nonzero-at-zero, positive-variance clustering
in every simultaneous public Poincare frame. -/
theorem nontrivial_frame_control :
    ∃ C : regionAlgebra m hm box,
      vacuumState m hm (embed m hm box C) = 0 ∧
      ∀ g : PoincareCover,
        0 < (frameStarCorrelation m hm g C 0).re ∧
        frameStarCorrelation m hm g C 0 ≠ 0 ∧
        (∀ c : ℂ, (transform m hm g box C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
          c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
        (∀ L : ℝ, ‖frameStarCorrelation m hm g C L‖ ≤
          ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
            Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L)) ∧
        Tendsto (frameStarCorrelation m hm g C) atTop (𝓝 0) := by
  obtain ⟨C, hC, hp, hne, _, _, hb, ht⟩ := nontrivial_clustering_control m hm
  have hp' : 0 < (vacuumState m hm (star (embed m hm box C) * embed m hm box C)).re := by
    simpa only [starCorrelation_zero] using hp
  refine ⟨C, hC, fun g => ⟨?_, ?_, (transform_control m hm g C hC hp').2.2, ?_, ?_⟩⟩
  · simpa only [frameStarCorrelation_eq] using hp
  · simpa only [frameStarCorrelation_eq] using hne
  · intro L
    simpa only [frameStarCorrelation_eq] using hb L
  · exact ht.congr (fun L => (frameStarCorrelation_eq m hm g C L).symm)

#check transformed_boxes_collar
#check no_common_unit_time_collar
#check frameCovariance_le_exp
#check nontrivial_frame_control

assert_pure_kernel pointAction
assert_pure_kernel region_eq_image
assert_pure_kernel pointAction_continuous
assert_pure_kernel transformed_bounded
assert_pure_kernel lorentz_inner_map
assert_pure_kernel pointAction_sub
assert_pure_kernel pointAction_square
assert_pure_kernel frameTime
assert_pure_kernel frameTime_unit
assert_pure_kernel pointAction_add_time
assert_pure_kernel directionTranslate
assert_pure_kernel frame_direction_translate
assert_pure_kernel transformed_boxes_collar
assert_pure_kernel HasDirectionCollar
assert_pure_kernel square_add_direction
assert_pure_kernel obstructionPlus
assert_pure_kernel obstructionMinus
assert_pure_kernel obstructionRegion
assert_pure_kernel obstruction_squares
assert_pure_kernel obstruction_inner_large
assert_pure_kernel obstruction_shift
assert_pure_kernel obstruction_all_pairs
assert_pure_kernel no_common_unit_time_collar
assert_pure_kernel no_common_frame_time_collar
assert_pure_kernel singletonTime
assert_pure_kernel singleton_control
assert_pure_kernel singletonBoost
assert_pure_kernel singletonBoost_axes
assert_pure_kernel transform
assert_pure_kernel embed_transform
assert_pure_kernel norm_transform
assert_pure_kernel frameCovariance
assert_pure_kernel frameCovariance_eq
assert_pure_kernel frameCovariance_le_exp
assert_pure_kernel frameCovariance_tendsto_zero
assert_pure_kernel frameStarCorrelation
assert_pure_kernel frameStarCorrelation_eq
assert_pure_kernel transform_control
assert_pure_kernel nontrivial_frame_control
#print axioms transformed_boxes_collar
#print axioms no_common_unit_time_collar
#print axioms no_common_frame_time_collar
#print axioms singleton_control
#print axioms singletonBoost_axes
#print axioms frameCovariance_le_exp
#print axioms nontrivial_frame_control

end PhysProof.FreeScalarLorentzFrameClustering
