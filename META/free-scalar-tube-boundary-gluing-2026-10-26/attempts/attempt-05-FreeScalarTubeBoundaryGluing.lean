import PhysProof.Physics.QFT.FreeField.FreeScalarFutureTubeCorrelation

/-!
# Opposite future tubes and actual local boundary matching

The lower coefficient reverses actual observables and translations. Locality
matches its boundary with the upper coefficient on an explicitly defined real
translation set. Timelike affine slices retain their explicit locality collar;
no openness or radius estimate for arbitrary regions is presumed.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FreeScalarTubeBoundaryGluing
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarMassiveJointSupport
open FreeScalarFutureTubeCorrelation FreeScalarLocalityBoundaryMatching FreeScalarCompactLocalMode

/-- The opposite open tube, defined by the same actual spectral convention. -/
def pastTube : Set ComplexSpacetime := {z | -z ∈ futureTube}
def closedPastTube : Set ComplexSpacetime := {z | -z ∈ closedFutureTube}

theorem isOpen_pastTube : IsOpen pastTube := isOpen_futureTube.preimage continuous_neg

theorem imagPart_neg (z : ComplexSpacetime) : imagPart (-z) = -imagPart z := by
  ext i
  simp [imagPart]

theorem lorentz_neg (y : MinkowskiSpace) : lorentzInner (-y) (-y) = lorentzInner y y := by
  simp [lorentzInner, Matrix.mulVec_neg]

/-- The actual pure-translation Poincare element. -/
def translationElement (x : MinkowskiSpace) : PoincareCover := (x, 1)

theorem translationElement_neg (x : MinkowskiSpace) :
    translationElement (-x) = (translationElement x)⁻¹ := by
  apply Prod.ext
  · change -x = -lorentzAction (sl2c_to_lorentz (1 : SL2C)⁻¹) x
    simp only [inv_one, map_one, lorentzAction, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
  · change (1 : SL2C) = (1 : SL2C)⁻¹
    simp

variable (m : ℝ) (hm : 0 < m)

/-- The lower coefficient uses reversed actual observables and translation. -/
def lower (A B : globalAlgebra m hm) (z : ComplexSpacetime) : ℂ :=
  FreeScalarFutureTubeCorrelation.observableCorrelation m hm B A (-z)

/-- Explicit full complex-linear derivative in the opposite tube. -/
def lowerDerivative (A B : globalAlgebra m hm) (z : ComplexSpacetime) :
    ComplexSpacetime →L[ℂ] ℂ :=
  (correlationDerivative m hm
    ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint (vacuum _))
    ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) (vacuum _)) (-z)).comp
      (-ContinuousLinearMap.id ℂ ComplexSpacetime)

theorem hasFDerivAt_lower (A B : globalAlgebra m hm) {z : ComplexSpacetime}
    (hz : z ∈ pastTube) : HasFDerivAt (lower m hm A B) (lowerDerivative m hm A B z) z := by
  exact (hasFDerivAt_correlation m hm _ _ hz).comp z (hasFDerivAt_id z).neg

theorem continuousOn_upper (A B : globalAlgebra m hm) :
    ContinuousOn (FreeScalarFutureTubeCorrelation.observableCorrelation m hm A B)
      closedFutureTube :=
  continuousOn_iff_continuous_restrict.mpr (continuous_observableCorrelation m hm A B)

theorem continuousOn_lower (A B : globalAlgebra m hm) :
    ContinuousOn (lower m hm A B) closedPastTube :=
  (continuousOn_upper m hm B A).comp continuous_neg.continuousOn (fun _ hz => hz)

theorem norm_lower_le (A B : globalAlgebra m hm) {z : ComplexSpacetime}
    (hz : z ∈ closedPastTube) :
    ‖lower m hm A B z‖ ≤ Real.exp (-(2 * Real.pi * m) *
      Real.sqrt (-lorentzInner (imagPart z) (imagPart z))) *
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  have h := norm_observableCorrelation_le m hm B A hz
  rw [imagPart_neg, lorentz_neg] at h
  simpa only [lower, mul_right_comm] using h

/-- The reversed real boundary uses the same public action. -/
theorem lower_real (A B : globalAlgebra m hm) (x : MinkowskiSpace) :
    lower m hm A B (ofRealSpace x) =
      vacuumState m hm (action m hm (translationElement x) B * A) -
        vacuumState m hm A * vacuumState m hm B := by
  have hn : -ofRealSpace x = ofRealSpace (-x) := by ext i; simp [ofRealSpace]
  unfold lower
  rw [hn, FreeScalarFutureTubeCorrelation.observableCorrelation_real]
  change vacuumState m hm (B * action m hm (translationElement (-x)) A) - _ = _
  have he := vacuumState_invariant m hm (translationElement x)
    (B * action m hm (translationElement (-x)) A)
  rw [map_mul, translationElement_neg, ← action_mul, mul_inv_cancel, action_one] at he
  rw [translationElement_neg, ← he, mul_comm (vacuumState m hm B)]

theorem ofRealSpace_past (x : MinkowskiSpace) : ofRealSpace x ∈ closedPastTube := by
  have hn : -ofRealSpace x = ofRealSpace (-x) := by ext i; simp [ofRealSpace]
  change -ofRealSpace x ∈ closedFutureTube
  rw [hn]
  exact ofRealSpace_mem _

theorem lower_boundary_value (A B : globalAlgebra m hm) (x : MinkowskiSpace) :
    Tendsto (lower m hm A B) (𝓝[closedPastTube] (ofRealSpace x))
      (𝓝 (vacuumState m hm (action m hm (translationElement x) B * A) -
        vacuumState m hm A * vacuumState m hm B)) := by
  rw [← lower_real]
  exact continuousOn_lower m hm A B _ (ofRealSpace_past x)

/-- The exact real translations where locality supplies boundary equality.
No openness assertion is made for arbitrary regions. -/
def localityDomain (O V : Set MinkowskiSpace) : Set MinkowskiSpace :=
  {x | poincareActOnRegion (translationElement x) V ⊆ causalComplement O}

theorem boundary_match_of_commute (A B : globalAlgebra m hm) (x : MinkowskiSpace)
    (h : Commute A (action m hm (translationElement x) B)) :
    FreeScalarFutureTubeCorrelation.observableCorrelation m hm A B (ofRealSpace x) =
      lower m hm A B (ofRealSpace x) := by
  rw [FreeScalarFutureTubeCorrelation.observableCorrelation_real, lower_real]
  change vacuumState m hm (A * action m hm (translationElement x) B) - _ = _
  rw [h.eq]

theorem local_boundary_match (O V : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {x : MinkowskiSpace} (hx : x ∈ localityDomain O V) :
    FreeScalarFutureTubeCorrelation.observableCorrelation m hm
      (embed m hm O A) (embed m hm V B) (ofRealSpace x) =
        lower m hm (embed m hm O A) (embed m hm V B) (ofRealSpace x) := by
  apply boundary_match_of_commute
  obtain ⟨B', hB'⟩ := action_compatible m hm (translationElement x) V B
  rw [hB']
  exact locality m hm O _ hx A B'

/-- A complex affine slice with real base and direction. -/
def slice (x u : MinkowskiSpace) (w : ℂ) : ComplexSpacetime :=
  ofRealSpace x + w • ofRealSpace u

theorem slice_real (x u : MinkowskiSpace) (t : ℝ) :
    slice x u t = ofRealSpace (x + t • u) := by
  ext i
  change (x i : ℂ) + (t : ℂ) * (u i : ℂ) = ((x i + t * u i : ℝ) : ℂ)
  push_cast
  rfl

theorem slice_imagPart (x u : MinkowskiSpace) (w : ℂ) :
    imagPart (slice x u w) = w.im • u := by
  ext i
  simp [imagPart, slice, ofRealSpace]

theorem spatialPart_smul (t : ℝ) (u : MinkowskiSpace) :
    spatialPart (t • u) = t • spatialPart u := by
  ext i
  rfl

theorem slice_margin (x u : MinkowskiSpace) (w : ℂ) :
    margin (slice x u w) = w.im * u 0 - |w.im| * ‖spatialPart u‖ := by
  rw [margin, slice_imagPart, spatialPart_smul, norm_smul, Real.norm_eq_abs]
  rfl

theorem slice_future (x : MinkowskiSpace) {u : MinkowskiSpace} (hu : FutureTimelike u)
    {w : ℂ} (hw : 0 < w.im) : slice x u w ∈ futureTube := by
  change 0 < margin (slice x u w)
  rw [slice_margin, abs_of_pos hw, ← mul_sub]
  exact mul_pos hw (sub_pos.mpr hu)

theorem slice_closed_future (x : MinkowskiSpace) {u : MinkowskiSpace}
    (hu : FutureTimelike u) {w : ℂ} (hw : 0 ≤ w.im) : slice x u w ∈ closedFutureTube := by
  change 0 ≤ margin (slice x u w)
  rw [slice_margin, abs_of_nonneg hw, ← mul_sub]
  exact mul_nonneg hw (sub_nonneg.mpr hu.le)

theorem neg_slice (x u : MinkowskiSpace) (w : ℂ) :
    -slice x u w = slice (-x) u (-w) := by
  ext i
  simp [slice, ofRealSpace]
  ring

theorem slice_past (x : MinkowskiSpace) {u : MinkowskiSpace} (hu : FutureTimelike u)
    {w : ℂ} (hw : w.im < 0) : slice x u w ∈ pastTube := by
  change -slice x u w ∈ futureTube
  rw [neg_slice]
  exact slice_future _ hu (by simpa using hw)

theorem slice_closed_past (x : MinkowskiSpace) {u : MinkowskiSpace} (hu : FutureTimelike u)
    {w : ℂ} (hw : w.im ≤ 0) : slice x u w ∈ closedPastTube := by
  change -slice x u w ∈ closedFutureTube
  rw [neg_slice]
  exact slice_closed_future _ hu (by simpa using hw)

theorem lorentz_smul (t : ℝ) (u : MinkowskiSpace) :
    lorentzInner (t • u) (t • u) = t^2 * lorentzInner u u := by
  simp only [lorentzInner_apply, Pi.smul_apply, smul_eq_mul]
  ring

theorem slice_radius (x u : MinkowskiSpace) (w : ℂ) :
    Real.sqrt (-lorentzInner (imagPart (slice x u w)) (imagPart (slice x u w))) =
      |w.im| * Real.sqrt (-lorentzInner u u) := by
  rw [slice_imagPart, lorentz_smul, ← mul_neg,
    Real.sqrt_mul (sq_nonneg w.im), Real.sqrt_sq_eq_abs]


/-- The earned spectral rate in a future timelike direction. -/
def sliceGap (u : MinkowskiSpace) : ℝ :=
  (2 * Real.pi * m) * Real.sqrt (-lorentzInner u u)

include hm in
theorem sliceGap_pos {u : MinkowskiSpace} (hu : FutureTimelike u) : 0 < sliceGap m u := by
  unfold sliceGap
  exact mul_pos (by positivity) (Real.sqrt_pos.mpr (futureTimelike_mass_pos hu))

theorem continuous_slice (x u : MinkowskiSpace) : Continuous (slice x u) := by
  unfold slice
  fun_prop

theorem differentiable_slice (x u : MinkowskiSpace) : Differentiable ℂ (slice x u) := by
  unfold slice
  fun_prop

/-- The actual two opposite-tube restrictions, joined along their real slice. -/
def gluedSlice (A B : globalAlgebra m hm) (x u : MinkowskiSpace) : ℂ → ℂ :=
  RealAxisGluing.glue
    (fun w => FreeScalarFutureTubeCorrelation.observableCorrelation m hm A B (slice x u w))
    (fun w => lower m hm A B (slice x u w))

theorem gluedSlice_real (A B : globalAlgebra m hm) (x u : MinkowskiSpace) (t : ℝ) :
    gluedSlice m hm A B x u t =
      vacuumState m hm (A * action m hm (translationElement (x + t • u)) B) -
        vacuumState m hm A * vacuumState m hm B := by
  rw [gluedSlice, RealAxisGluing.glue_upper _ _ _ (by simp), slice_real,
    FreeScalarFutureTubeCorrelation.observableCorrelation_real]
  rfl

theorem continuousOn_upper_slice (A B : globalAlgebra m hm) (x : MinkowskiSpace)
    {u : MinkowskiSpace} (hu : FutureTimelike u) :
    ContinuousOn (fun w => FreeScalarFutureTubeCorrelation.observableCorrelation m hm A B
      (slice x u w)) {w : ℂ | 0 ≤ w.im} :=
  (continuousOn_upper m hm A B).comp (continuous_slice x u).continuousOn
    (fun _ hw => slice_closed_future x hu hw)

theorem continuousOn_lower_slice (A B : globalAlgebra m hm) (x : MinkowskiSpace)
    {u : MinkowskiSpace} (hu : FutureTimelike u) :
    ContinuousOn (fun w => lower m hm A B (slice x u w)) {w : ℂ | w.im ≤ 0} :=
  (continuousOn_lower m hm A B).comp (continuous_slice x u).continuousOn
    (fun _ hw => slice_closed_past x hu hw)

theorem analyticOnNhd_upper_slice (A B : globalAlgebra m hm) (x : MinkowskiSpace)
    {u : MinkowskiSpace} (hu : FutureTimelike u) :
    AnalyticOnNhd ℂ (fun w => FreeScalarFutureTubeCorrelation.observableCorrelation m hm A B
      (slice x u w)) {w : ℂ | 0 < w.im} := by
  apply DifferentiableOn.analyticOnNhd _ (isOpen_lt continuous_const Complex.continuous_im)
  intro w hw
  exact ((differentiableAt_observableCorrelation m hm A B (slice_future x hu hw)).comp w
    (differentiable_slice x u w)).differentiableWithinAt

theorem analyticOnNhd_lower_slice (A B : globalAlgebra m hm) (x : MinkowskiSpace)
    {u : MinkowskiSpace} (hu : FutureTimelike u) :
    AnalyticOnNhd ℂ (fun w => lower m hm A B (slice x u w)) {w : ℂ | w.im < 0} := by
  apply DifferentiableOn.analyticOnNhd _ (isOpen_lt Complex.continuous_im continuous_const)
  intro w hw
  exact ((hasFDerivAt_lower m hm A B (slice_past x hu hw)).differentiableAt.comp w
    (differentiable_slice x u w)).differentiableWithinAt

/-- Actual locality supplies the boundary match on precisely the stated collar. -/
theorem analyticOnNhd_gluedSlice (O V : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    (x : MinkowskiSpace) {u : MinkowskiSpace} (hu : FutureTimelike u) (r : ℝ)
    (hcollar : ∀ t : ℝ, |t| < r → x + t • u ∈ localityDomain O V) :
    AnalyticOnNhd ℂ (gluedSlice m hm (embed m hm O A) (embed m hm V B) x u)
      (RealAxisGluing.collarDomain r) := by
  apply RealAxisGluing.analyticOnNhd_glue r
    (continuousOn_upper_slice m hm _ _ x hu) (continuousOn_lower_slice m hm _ _ x hu)
    (analyticOnNhd_upper_slice m hm _ _ x hu) (analyticOnNhd_lower_slice m hm _ _ x hu)
  intro t ht
  rw [slice_real]
  exact local_boundary_match m hm O V A B (hcollar t ht)

/-- Uniform spectral domination on both halves, with the actual operator norms. -/
theorem norm_gluedSlice_le (A B : globalAlgebra m hm) (x : MinkowskiSpace)
    {u : MinkowskiSpace} (hu : FutureTimelike u) (w : ℂ) :
    ‖gluedSlice m hm A B x u w‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-sliceGap m u * |w.im|) := by
  have alg (c a b : ℝ) : Real.exp (-(2 * Real.pi * m) * (|w.im| * c)) * a * b =
      a * b * Real.exp (-((2 * Real.pi * m) * c) * |w.im|) := by
    rw [show -(2 * Real.pi * m) * (|w.im| * c) =
      -((2 * Real.pi * m) * c) * |w.im| by ring]
    ring
  by_cases hw : 0 ≤ w.im
  · rw [gluedSlice, RealAxisGluing.glue_upper _ _ _ hw]
    have h := norm_observableCorrelation_le m hm A B (slice_closed_future x hu hw)
    rw [slice_radius] at h
    simpa only [alg, sliceGap] using h
  · rw [gluedSlice, RealAxisGluing.glue_lower _ _ _ (lt_of_not_ge hw)]
    have h := norm_lower_le m hm A B (slice_closed_past x hu (lt_of_not_ge hw).le)
    rw [slice_radius] at h
    simpa only [alg, sliceGap] using h

/-- The actual covariance bound has prefactor one. The geometric collar is explicit. -/
theorem vacuum_covariance_le_slice (O V : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    (x : MinkowskiSpace) {u : MinkowskiSpace} (hu : FutureTimelike u)
    {r : ℝ} (hr : 0 < r)
    (hcollar : ∀ t : ℝ, |t| < r → x + t • u ∈ localityDomain O V) :
    ‖vacuumState m hm (embed m hm O A *
        action m hm (translationElement x) (embed m hm V B)) -
      vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B)‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-sliceGap m u * r) := by
  have h := AnalyticCollarDecay.collar_decay
    (F := gluedSlice m hm (embed m hm O A) (embed m hm V B) x u)
    hr (sliceGap_pos m hm hu).le (mul_nonneg (norm_nonneg _) (norm_nonneg _))
    (analyticOnNhd_gluedSlice m hm O V A B x hu r hcollar)
    (fun w _ => norm_gluedSlice_le m hm _ _ x hu w)
  have hz := gluedSlice_real m hm (embed m hm O A) (embed m hm V B) x u 0
  simp only [Complex.ofReal_zero, zero_smul, add_zero] at hz
  rw [hz, FreeScalarLocalityDecay.norm_embed, FreeScalarLocalityDecay.norm_embed] at h
  exact h


/-- The coordinate-time direction is a concrete future timelike vector. -/
def timeDirection : MinkowskiSpace := Pi.single 0 1

theorem timeDirection_future : FutureTimelike timeDirection := by
  have hs : spatialPart timeDirection = 0 := by
    ext i
    simp [spatialPart, timeDirection]
  rw [FutureTimelike, hs, norm_zero]
  norm_num [timeDirection]

theorem sliceGap_time : sliceGap m timeDirection = 2 * Real.pi * m := by
  norm_num [sliceGap, lorentzInner_apply, timeDirection, Pi.single_apply,
    show (1 : Fin 4) ≠ 0 by decide, show (2 : Fin 4) ≠ 0 by decide,
    show (3 : Fin 4) ≠ 0 by decide]

theorem slice_time (w : ℂ) : slice 0 timeDirection w = temporal w := by
  ext i
  by_cases hi : i = 0 <;> simp [slice, timeDirection, temporal, ofRealSpace, Pi.single_apply, hi]

theorem translationElement_time (t : ℝ) :
    translationElement (t • timeDirection) = timeElement t := by
  apply Prod.ext
  · ext i
    by_cases hi : i = 0 <;> simp [translationElement, timeElement, timeDirection, hi]
  · rfl

/-- The earlier bounded boxes instantiate the explicit new locality-domain collar. -/
theorem boxes_collar : ∀ t : ℝ, |t| < 1 →
    (0 : MinkowskiSpace) + t • timeDirection ∈ localityDomain box rightBox := by
  intro t ht
  change poincareActOnRegion (translationElement (0 + t • timeDirection)) rightBox ⊆ _
  rw [zero_add, translationElement_time]
  exact boxes_time_collar t ht

theorem boxes_slice_bound (A : regionAlgebra m hm box)
    (B : regionAlgebra m hm rightBox) :
    ‖vacuumState m hm (embed m hm box A * embed m hm rightBox B) -
      vacuumState m hm (embed m hm box A) * vacuumState m hm (embed m hm rightBox B)‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m)) := by
  have h := vacuum_covariance_le_slice m hm box rightBox A B 0 timeDirection_future
    (by norm_num : (0 : ℝ) < 1) boxes_collar
  have hg : translationElement 0 = (1 : PoincareCover) := rfl
  simpa only [hg, action_one, sliceGap_time, mul_one] using h

open FreeScalarLorentzFrameClustering

theorem localityDomain_direction_iff (O V : Set MinkowskiSpace) (u : MinkowskiSpace) (r : ℝ) :
    (∀ t : ℝ, |t| < r → (0 : MinkowskiSpace) + t • u ∈ localityDomain O V) ↔
      HasDirectionCollar O V u r := by
  simp only [zero_add, localityDomain, mem_setOf_eq, translationElement, translation_region,
    HasDirectionCollar, directionTranslate]

/-- The rational boosted single-pair collar has full unit proper-time radius. -/
theorem boosted_singleton_control :
    FutureTimelike singletonTime ∧ sliceGap m singletonTime = 2 * Real.pi * m ∧
      ∀ t : ℝ, |t| < 1 → (0 : MinkowskiSpace) + t • singletonTime ∈
        localityDomain {0} {obstructionPlus} := by
  have hs : ‖spatialPart singletonTime‖^2 = (3 / 4 : ℝ)^2 := by
    rw [EuclideanSpace.real_norm_sq_eq]
    norm_num [spatialPart, singletonTime, Fin.sum_univ_succ]
  refine ⟨?_, ?_, (localityDomain_direction_iff _ _ _ _).mpr singleton_control.2.2.2⟩
  · change ‖spatialPart singletonTime‖ < singletonTime 0
    rw [show singletonTime 0 = (5 / 4 : ℝ) from rfl]
    nlinarith [norm_nonneg (spatialPart singletonTime)]
  · rw [sliceGap, singleton_control.1]
    norm_num

/-- Original all-pairs distance one does not supply a unit-timelike radius-one collar.
This controls the geometric inference, not the physical HK correlation assertion. -/
theorem no_distance_to_collar_control :
    obstructionRegion ⊆ causalComplement {0} ∧
      (∀ x ∈ ({0} : Set MinkowskiSpace), ∀ y ∈ obstructionRegion,
        (1 : ℝ)^2 ≤ lorentzInner (x-y) (x-y)) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ (∀ t : ℝ, |t| < 1 → (0 : MinkowskiSpace) + t • u ∈
          localityDomain {0} obstructionRegion) := by
  refine ⟨obstruction_all_pairs.1, obstruction_all_pairs.2, fun u hu hc => ?_⟩
  exact no_common_unit_time_collar u hu ((localityDomain_direction_iff _ _ _ _).mp hc)

/-- A null direction has zero invariant slice rate, so strict timelikeness is substantive. -/
theorem null_rate_control :
    ¬ FutureTimelike nullDirection ∧ sliceGap m nullDirection = 0 := by
  refine ⟨null_direction_control.2.2, ?_⟩
  rw [sliceGap, null_direction_control.2.1]
  simp

open FreeScalarSubregionClustering in
/-- A genuine bounded local observable remains nonzero at small positive imaginary slice
parameters. Its self-pair is not asserted to have a locality collar through zero. -/
theorem local_mode_control :
    Bornology.IsBounded (modeRegion m hm) ∧ (modeRegion m hm).Nonempty ∧
      ∃ C : regionAlgebra m hm (modeRegion m hm),
        vacuumState m hm (embed m hm (modeRegion m hm) C) = 0 ∧
        (∀ c : ℂ, (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
          c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
        0 < (gluedSlice m hm (star (embed m hm (modeRegion m hm) C))
          (embed m hm (modeRegion m hm) C) 0 timeDirection 0).re ∧
        ∃ ε : ℝ, 0 < ε ∧ ∀ τ : ℝ, 0 < τ → τ < ε →
          gluedSlice m hm (star (embed m hm (modeRegion m hm) C))
            (embed m hm (modeRegion m hm) C) 0 timeDirection ((τ : ℂ) * Complex.I) ≠ 0 := by
  obtain ⟨hb, hn, C, hc, hns, hp, ε, hε, he⟩ :=
    FreeScalarFutureTubeCorrelation.local_observable_control m hm
  refine ⟨hb, hn, C, hc, hns, ?_, ε, hε, ?_⟩
  · rw [gluedSlice, RealAxisGluing.glue_upper _ _ _ (by simp), slice_time]
    simpa [temporal] using hp
  · intro τ hτ hτε
    rw [gluedSlice, RealAxisGluing.glue_upper _ _ _ (by simpa using hτ.le), slice_time]
    exact (he τ hτ hτε).2


/-- Both actual local observables have positive variance and are nonscalar, while their
new slice continuation is analytic and obeys the prefactor-one bound. No separated cross
coefficient is asserted nonzero. -/
theorem local_pair_gluing_control :
    ∃ (A : regionAlgebra m hm box) (B : regionAlgebra m hm rightBox),
      vacuumState m hm (embed m hm box A) = 0 ∧
      vacuumState m hm (embed m hm rightBox B) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm box A) * embed m hm box A)).re ∧
      0 < (vacuumState m hm (star (embed m hm rightBox B) * embed m hm rightBox B)).re ∧
      (∀ c : ℂ, (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      (∀ c : ℂ, (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      AnalyticOnNhd ℂ (gluedSlice m hm (embed m hm box A) (embed m hm rightBox B)
        0 timeDirection) (RealAxisGluing.collarDomain 1) ∧
      ‖vacuumState m hm (embed m hm box A * embed m hm rightBox B)‖ ≤
        ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          Real.exp (-(2 * Real.pi * m)) := by
  obtain ⟨A, B, hA0, hB0, hAp, hBp, hAn, hBn, _, _⟩ :=
    FreeScalarLocalityBoundaryMatching.local_pair_control m hm
  refine ⟨A, B, hA0, hB0, hAp, hBp, hAn, hBn,
    analyticOnNhd_gluedSlice m hm box rightBox A B 0 timeDirection_future 1 boxes_collar, ?_⟩
  simpa only [hA0, hB0, zero_mul, sub_zero] using boxes_slice_bound m hm A B

#check hasFDerivAt_lower
#check local_boundary_match
#check vacuum_covariance_le_slice
#check no_distance_to_collar_control
example : FutureTimelike timeDirection := timeDirection_future
example : sliceGap 1 nullDirection = 0 := (null_rate_control 1).2

assert_pure_kernel pastTube
assert_pure_kernel closedPastTube
assert_pure_kernel isOpen_pastTube
assert_pure_kernel imagPart_neg
assert_pure_kernel lorentz_neg
assert_pure_kernel translationElement
assert_pure_kernel translationElement_neg
assert_pure_kernel lower
assert_pure_kernel lowerDerivative
assert_pure_kernel hasFDerivAt_lower
assert_pure_kernel continuousOn_upper
assert_pure_kernel continuousOn_lower
assert_pure_kernel norm_lower_le
assert_pure_kernel lower_real
assert_pure_kernel ofRealSpace_past
assert_pure_kernel lower_boundary_value
assert_pure_kernel localityDomain
assert_pure_kernel boundary_match_of_commute
assert_pure_kernel local_boundary_match
assert_pure_kernel slice
assert_pure_kernel slice_real
assert_pure_kernel slice_imagPart
assert_pure_kernel spatialPart_smul
assert_pure_kernel slice_margin
assert_pure_kernel slice_future
assert_pure_kernel slice_closed_future
assert_pure_kernel neg_slice
assert_pure_kernel slice_past
assert_pure_kernel slice_closed_past
assert_pure_kernel lorentz_smul
assert_pure_kernel slice_radius
assert_pure_kernel sliceGap
assert_pure_kernel sliceGap_pos
assert_pure_kernel continuous_slice
assert_pure_kernel differentiable_slice
assert_pure_kernel gluedSlice
assert_pure_kernel gluedSlice_real
assert_pure_kernel continuousOn_upper_slice
assert_pure_kernel continuousOn_lower_slice
assert_pure_kernel analyticOnNhd_upper_slice
assert_pure_kernel analyticOnNhd_lower_slice
assert_pure_kernel analyticOnNhd_gluedSlice
assert_pure_kernel norm_gluedSlice_le
assert_pure_kernel vacuum_covariance_le_slice
assert_pure_kernel timeDirection
assert_pure_kernel timeDirection_future
assert_pure_kernel sliceGap_time
assert_pure_kernel slice_time
assert_pure_kernel translationElement_time
assert_pure_kernel boxes_collar
assert_pure_kernel boxes_slice_bound
assert_pure_kernel localityDomain_direction_iff
assert_pure_kernel boosted_singleton_control
assert_pure_kernel no_distance_to_collar_control
assert_pure_kernel null_rate_control
assert_pure_kernel local_mode_control
assert_pure_kernel local_pair_gluing_control
#print axioms local_pair_gluing_control
#print axioms hasFDerivAt_lower
#print axioms lower_boundary_value
#print axioms local_boundary_match
#print axioms analyticOnNhd_gluedSlice
#print axioms vacuum_covariance_le_slice
#print axioms boosted_singleton_control
#print axioms no_distance_to_collar_control
#print axioms null_rate_control
#print axioms local_mode_control

end PhysProof.FreeScalarTubeBoundaryGluing
