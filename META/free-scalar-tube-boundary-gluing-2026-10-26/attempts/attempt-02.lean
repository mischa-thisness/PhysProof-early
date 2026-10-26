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
open FreeScalarFutureTubeCorrelation FreeScalarLocalityBoundaryMatching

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
      a * b * Real.exp (-((2 * Real.pi * m) * c) * |w.im|) := by congr 1 <;> ring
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

end PhysProof.FreeScalarTubeBoundaryGluing
