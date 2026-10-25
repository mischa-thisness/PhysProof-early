/- @dashboard
id: poisson_minkowski_poincare_law
label: Poisson Poincare Invariance
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_lorentz_law
desc: Actual whole-space Poisson law invariance under translations, Poincare group and cover.
relevance: Completes affine spacetime covariance of the constructed locally finite random measure.
-/

import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiLorentzLaw

/-!
# Actual Poisson laws under the Poincare action

The forward point action is `x ↦ a + Λ x`, with the existing semidirect product
law. Translation preserves actual four-volume. Full bounded-window laws move
with the window, including null windows and zero density. Whole-space law
equality then follows from the proved Giry determining theorem for bounded
restrictions; scalar marginals alone are not used to infer independence or law
equality. The SL(2,C) cover acts through the existing covering homomorphism.

The auxiliary homeomorphism result uses actual volume preservation, earned
window normalization and full finite-measure laws. No finite total spacetime
mass, causal-order conclusion or identification with the opaque legacy
sprinkling interface is asserted. All predecessor sources remain unchanged.
-/

/- PLAIN
Sliding or boosting the entire random cloud leaves its probability law unchanged.
Looking in the moved window gives the moved law of the original window, even
when the window has zero volume. The examples really move a cube and retain a
positive chance of exactly one point; zero density gives the empty measure.
confidence: 95
breaks: This proves invariance of the constructed measure law under the existing
proper orthochronous Poincare action. It does not replace the legacy sprinkling
interface or assert parity, time reversal or a causal-order embedding.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Set
open scoped NNReal ENNReal

namespace PhysProof.PoissonMinkowskiPoincareLaw
open PoissonMinkowskiLocallyFinite PoissonMinkowskiWindowLaw PoissonMinkowskiLorentzLaw
open PoincareFourierAction
open Pregeometry.PoissonSpatial (finiteMeasure_map_measurable countingMeasureLaw_map)
open PoissonMinkowskiCovariance (windowLaw unitCube unitCube_measurable unitCube_volume)

/-- In finite-dimensional spacetime a homeomorphism sends bounded sets to bounded sets. -/
theorem window_image_bounded (T : Spacetime ≃ₜ Spacetime) (W : Set Spacetime)
    (hbW : Bornology.IsBounded W) : Bornology.IsBounded (T '' W) :=
  (hbW.isCompact_closure.image T.continuous).isBounded.subset
    (Set.image_mono subset_closure)

theorem window_image_measurable (T : Spacetime ≃ₜ Spacetime) (W : Set Spacetime)
    (hW : MeasurableSet W) : MeasurableSet (T '' W) :=
  T.measurableEmbedding.measurableSet_image.mpr hW

/-- The image equality is derived from geometric volume preservation. -/
theorem window_image_volume (T : Spacetime ≃ₜ Spacetime)
    (hT : MeasurePreserving T volume volume) (W : Set Spacetime) (hW : MeasurableSet W) :
    volume (T '' W) = volume W := by
  calc
    volume (T '' W) = (volume.map T) (T '' W) :=
      congrArg (fun μ : Measure Spacetime => μ (T '' W)) hT.map_eq.symm
    _ = volume (T ⁻¹' (T '' W)) :=
      Measure.map_apply hT.measurable (window_image_measurable T W hW)
    _ = volume W := by rw [Set.preimage_image_eq _ T.injective]

/-- Only the window is normalized; the ambient volume need not be finite. -/
theorem window_placement_map (T : Spacetime ≃ₜ Spacetime)
    (hT : MeasurePreserving T volume volume) (W : Set Spacetime) (hW : MeasurableSet W) :
    (volume[|W] : Measure Spacetime).map T = volume[|T '' W] := by
  unfold ProbabilityTheory.cond
  rw [Measure.map_smul, window_image_volume T hT W hW]
  congr 1
  have h := T.toMeasurableEquiv.restrict_map (volume : Measure Spacetime) (T '' W)
  change (volume.map T).restrict (T '' W) =
    (volume.restrict (T ⁻¹' (T '' W))).map T at h
  rw [hT.map_eq, Set.preimage_image_eq _ T.injective] at h
  exact h.symm

/-- Full window-law covariance from the actual finite Poisson construction.
Null windows are handled as earned zero-measure laws, without normalization. -/
theorem sampleWindowLaw_transport (ρ : ℝ≥0) (T : Spacetime ≃ₜ Spacetime)
    (hT : MeasurePreserving T volume volume) (W : Set Spacetime)
    (hW : MeasurableSet W) (hbW : Bornology.IsBounded W) :
    (sampleWindowLaw ρ W hW hbW).map (fun ν : FiniteMeasure Spacetime => ν.map T) =
      sampleWindowLaw ρ (T '' W) (window_image_measurable T W hW)
        (window_image_bounded T W hbW) := by
  by_cases h0 : volume W = 0
  · rw [sampleWindowLaw_of_null ρ W hW hbW h0,
      sampleWindowLaw_of_null ρ _ _ _ (by rw [window_image_volume T hT W hW, h0]),
      Measure.map_dirac' (finiteMeasure_map_measurable T hT.measurable)]
    congr 1
    apply Subtype.ext
    exact Measure.map_zero _
  · rw [sampleWindowLaw_eq_windowLaw ρ W hW hbW h0,
      sampleWindowLaw_eq_windowLaw ρ _ _ _ (by rwa [window_image_volume T hT W hW])]
    letI : IsProbabilityMeasure (volume[|W] : Measure Spacetime) :=
      cond_isProbabilityMeasure_of_finite h0 hbW.measure_lt_top.ne
    letI : IsProbabilityMeasure (volume[|T '' W] : Measure Spacetime) :=
      cond_isProbabilityMeasure_of_finite
        (by rwa [window_image_volume T hT W hW])
        (by rw [window_image_volume T hT W hW]; exact hbW.measure_lt_top.ne)
    letI : IsProbabilityMeasure ((volume[|W] : Measure Spacetime).map T) :=
      Measure.isProbabilityMeasure_map hT.measurable.aemeasurable
    unfold windowLaw
    calc
      _ = Pregeometry.PoissonSpatial.countingMeasureLaw (ρ * (volume W).toNNReal)
          ((volume[|W] : Measure Spacetime).map T) :=
        countingMeasureLaw_map _ _ _ hT.measurable
      _ = _ := by
        congr 1
        · rw [window_image_volume T hT W hW]
        · exact window_placement_map T hT W hW

/-- Full Giry law invariance, earned by moving every bounded restriction. -/
theorem countingMeasureLaw_transport (ρ : ℝ≥0) (T : Spacetime ≃ₜ Spacetime)
    (hT : MeasurePreserving T volume volume) :
    (countingMeasureLaw ρ).map (fun ν : Measure Spacetime => ν.map T) =
      countingMeasureLaw ρ := by
  have hmT : Measurable (fun ν : Measure Spacetime => ν.map T) :=
    Measure.measurable_map T hT.measurable
  letI : IsProbabilityMeasure ((countingMeasureLaw ρ).map (fun ν => ν.map T)) :=
    Measure.isProbabilityMeasure_map hmT.aemeasurable
  apply measureLaw_ext_of_bounded_restrictions
  intro W hW hbW
  let V := T ⁻¹' W
  have hV : MeasurableSet V := hT.measurable hW
  have hbV : Bornology.IsBounded V := by
    rw [show V = T.symm '' W from (T.image_symm_eq_preimage W).symm]
    exact window_image_bounded T.symm W hbW
  have himage : T '' V = W := Set.image_preimage_eq W T.surjective
  have hc : Measurable (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime)) :=
    measurable_subtype_coe
  have hfm := finiteMeasure_map_measurable T hT.measurable
  have hcov : (sampleWindowLaw ρ V hV hbV).map (fun ν => ν.map T) =
      sampleWindowLaw ρ W hW hbW := by
    simpa only [himage] using sampleWindowLaw_transport ρ T hT V hV hbV
  calc
    ((countingMeasureLaw ρ).map (fun ν => ν.map T)).map (fun ν => ν.restrict W) =
        ((countingMeasureLaw ρ).map (fun ν => ν.restrict V)).map (fun ν => ν.map T) := by
      rw [Measure.map_map (measure_restrict_measurable W hW) hmT,
        Measure.map_map hmT (measure_restrict_measurable V hV)]
      congr 1
      funext ν
      exact Measure.restrict_map hT.measurable hW
    _ = ((sampleWindowLaw ρ V hV hbV).map
        (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime))).map
          (fun ν => ν.map T) := by rw [countingMeasureLaw_restrict_bounded ρ V hV hbV]
    _ = ((sampleWindowLaw ρ V hV hbV).map (fun ν => ν.map T)).map
        (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime)) := by
      rw [Measure.map_map hmT hc, Measure.map_map hc hfm]
      rfl
    _ = (sampleWindowLaw ρ W hW hbW).map
        (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime)) := by rw [hcov]
    _ = (countingMeasureLaw ρ).map (fun ν => ν.restrict W) :=
      (countingMeasureLaw_restrict_bounded ρ W hW hbW).symm

/-- Translation in the forward point-action convention. -/
noncomputable def translation (a : Spacetime) : Spacetime ≃ₜ Spacetime :=
  (IsometryEquiv.addLeft a).toHomeomorph

#check translation

@[simp] theorem translation_apply (a x : Spacetime) : translation a x = a + x := rfl

theorem translation_measurePreserving (a : Spacetime) :
    MeasurePreserving (translation a) volume volume :=
  measurePreserving_add_left volume a

theorem countingMeasureLaw_translation (ρ : ℝ≥0) (a : Spacetime) :
    (countingMeasureLaw ρ).map (fun ν : Measure Spacetime => ν.map (fun x => a + x)) =
      countingMeasureLaw ρ :=
  countingMeasureLaw_transport ρ (translation a) (translation_measurePreserving a)

theorem sampleWindowLaw_translation (ρ : ℝ≥0) (a : Spacetime)
    (W : Set Spacetime) (hW : MeasurableSet W) (hbW : Bornology.IsBounded W) :
    (sampleWindowLaw ρ W hW hbW).map
        (fun ν : FiniteMeasure Spacetime => ν.map (translation a)) =
      sampleWindowLaw ρ ((translation a) '' W)
        (window_image_measurable _ _ hW) (window_image_bounded _ _ hbW) :=
  sampleWindowLaw_transport ρ _ (translation_measurePreserving a) W hW hbW

/-- The existing semidirect product acts on points by `x ↦ a + Λ x`. -/
noncomputable def poincarePoint (g : PoincareGroup) : Spacetime ≃ₜ Spacetime :=
  (lorentzEuclidean g.2).toHomeomorph.trans (translation (WithLp.toLp 2 g.1))

#check poincarePoint

@[simp] theorem poincarePoint_apply (g : PoincareGroup) (x : Spacetime) :
    poincarePoint g x = WithLp.toLp 2 g.1 + lorentzEuclidean g.2 x := rfl

@[simp] theorem poincarePoint_one (x : Spacetime) : poincarePoint 1 x = x := by
  change WithLp.toLp 2 (0 : MinkowskiSpace) + lorentzEuclidean 1 x = x
  simp [lorentzEuclidean_apply, RestrictedLorentzGroup.one_val]

/-- Composition agrees with the actual noncommutative semidirect product. -/
theorem poincarePoint_mul (g h : PoincareGroup) (x : Spacetime) :
    poincarePoint (g * h) x = poincarePoint g (poincarePoint h x) := by
  change WithLp.toLp 2 (g.1 + lorentzAction g.2 h.1) +
    lorentzEuclidean (g.2 * h.2) x = _
  simp only [poincarePoint_apply, lorentzEuclidean_apply, WithLp.toLp_add,
    WithLp.ofLp_add, lorentzAction,
    RestrictedLorentzGroup.mul_val, Matrix.mulVec_add, Matrix.mulVec_mulVec, add_assoc]

theorem poincarePoint_measurePreserving (g : PoincareGroup) :
    MeasurePreserving (poincarePoint g) volume volume :=
  (translation_measurePreserving (WithLp.toLp 2 g.1)).comp
    (lorentzEuclidean_measurePreserving g.2)

/-- Whole-space invariance for every element of the existing Poincare group. -/
theorem countingMeasureLaw_poincare (ρ : ℝ≥0) (g : PoincareGroup) :
    (countingMeasureLaw ρ).map (fun ν : Measure Spacetime => ν.map (poincarePoint g)) =
      countingMeasureLaw ρ :=
  countingMeasureLaw_transport ρ _ (poincarePoint_measurePreserving g)

/-- The actual bounded-window law moves with the full affine Poincare action. -/
theorem sampleWindowLaw_poincare (ρ : ℝ≥0) (g : PoincareGroup)
    (W : Set Spacetime) (hW : MeasurableSet W) (hbW : Bornology.IsBounded W) :
    (sampleWindowLaw ρ W hW hbW).map
        (fun ν : FiniteMeasure Spacetime => ν.map (poincarePoint g)) =
      sampleWindowLaw ρ ((poincarePoint g) '' W)
        (window_image_measurable _ _ hW) (window_image_bounded _ _ hbW) :=
  sampleWindowLaw_transport ρ _ (poincarePoint_measurePreserving g) W hW hbW

/-- The cover projection is the existing SL(2,C) Lorentz homomorphism on the second factor. -/
noncomputable def coverProjection : PoincareCover →* PoincareGroup where
  toFun g := (g.1, sl2c_to_lorentz g.2)
  map_one' := by change (0, sl2c_to_lorentz 1) = (0, 1); rw [map_one]
  map_mul' g h := by
    change (g.1 + lorentzAction (sl2c_to_lorentz g.2) h.1,
      sl2c_to_lorentz (g.2 * h.2)) =
      (g.1 + lorentzAction (sl2c_to_lorentz g.2) h.1,
        sl2c_to_lorentz g.2 * sl2c_to_lorentz h.2)
    rw [map_mul]

noncomputable def coverPoint (g : PoincareCover) : Spacetime ≃ₜ Spacetime :=
  poincarePoint (coverProjection g)

#check coverProjection
#check coverPoint

@[simp] theorem coverPoint_one (x : Spacetime) : coverPoint 1 x = x := by
  unfold coverPoint
  rw [map_one, poincarePoint_one]

theorem coverPoint_mul (g h : PoincareCover) (x : Spacetime) :
    coverPoint (g * h) x = coverPoint g (coverPoint h x) := by
  simp only [coverPoint, map_mul, poincarePoint_mul]

theorem countingMeasureLaw_cover (ρ : ℝ≥0) (g : PoincareCover) :
    (countingMeasureLaw ρ).map (fun ν : Measure Spacetime => ν.map (coverPoint g)) =
      countingMeasureLaw ρ :=
  countingMeasureLaw_poincare ρ (coverProjection g)

theorem sampleWindowLaw_cover (ρ : ℝ≥0) (g : PoincareCover)
    (W : Set Spacetime) (hW : MeasurableSet W) (hbW : Bornology.IsBounded W) :
    (sampleWindowLaw ρ W hW hbW).map
        (fun ν : FiniteMeasure Spacetime => ν.map (coverPoint g)) =
      sampleWindowLaw ρ ((coverPoint g) '' W)
        (window_image_measurable _ _ hW) (window_image_bounded _ _ hbW) :=
  sampleWindowLaw_poincare ρ (coverProjection g) W hW hbW

/-- Pushforward measures themselves satisfy the group action law, before taking any law. -/
theorem poincare_measure_mul (g h : PoincareGroup) (ν : Measure Spacetime) :
    ν.map (poincarePoint (g * h)) = (ν.map (poincarePoint h)).map (poincarePoint g) := by
  rw [Measure.map_map (poincarePoint_measurePreserving g).measurable
    (poincarePoint_measurePreserving h).measurable]
  congr 1
  funext x
  exact poincarePoint_mul g h x

/-- The inverse of the forward cover action agrees with the existing test-function convention. -/
theorem coverPoint_inverse_coordinate (g : PoincareCover) (x : Spacetime) :
    (coverPoint g).symm x = WithLp.toLp 2 (poincareInverseCoordinate g (WithLp.ofLp x)) := by
  change (lorentzEuclidean (sl2c_to_lorentz g.2)).symm
    (-WithLp.toLp 2 g.1 + x) = _
  simp only [lorentzEuclidean_symm_apply, poincareInverseCoordinate,
    WithLp.ofLp_add, WithLp.ofLp_neg, sub_eq_add_neg, add_comm]

/-- The old Schwartz action is exactly pullback along the inverse of this forward point map. -/
theorem coverPoint_testFn (g : PoincareCover) (f : SchwartzSpace4) (x : Spacetime) :
    poincareActTestFn g f x = f ((coverPoint g).symm x) := by
  rw [coverPoint_inverse_coordinate]
  exact poincareActTestFn_apply g f x

/-- A nonzero, concrete forward time translation. -/
noncomputable def timeShift : Spacetime := WithLp.toLp 2 ![2, 0, 0, 0]

#check timeShift

/-- This coordinate check is a tautology of construction: `timeShift` is defined
with time coordinate two. The substantive controls below prove window movement,
a positive count event, and noncommutation with the rational boost. -/
example : (translation timeShift 0) 0 = 2 := by
  simp [timeShift]

/-- The translation moves an actual point of the cube outside it. -/
theorem translation_moves_unitCube : (translation timeShift) '' unitCube ≠ unitCube := by
  have hx : (0 : Spacetime) ∈ unitCube := by
    refine ⟨0, ?_, by simp⟩
    constructor <;> intro i <;> norm_num
  have htx : translation timeShift 0 ∉ unitCube := by
    rintro ⟨y, hy, heq⟩
    have hcoord := congrArg (fun z : Spacetime => z 0) heq
    have hy0 := hy.2 (0 : Fin 4)
    change y 0 = (translation timeShift 0) 0 at hcoord
    norm_num [timeShift] at hcoord
    change y 0 ≤ 1 at hy0
    linarith
  intro h
  exact htx (h ▸ Set.mem_image_of_mem _ hx)

/-- A positive count event survives in the genuinely translated window. -/
theorem translated_cube_one_pos (ρ : ℝ≥0) (hρ : 0 < ρ) :
    0 < ((sampleWindowLaw ρ ((translation timeShift) '' unitCube)
      (window_image_measurable _ _ unitCube_measurable)
      (window_image_bounded _ _ unitCube_bounded)).map
      (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime).real Set.univ)).real {1} :=
  sampleWindowLaw_one_pos ρ hρ _ _ _ (by
    rw [window_image_volume _ (translation_measurePreserving timeShift) _ unitCube_measurable,
      unitCube_volume]
    norm_num)

/-- A boost and translation together give a nonidentity affine map and the same whole law. -/
theorem translated_boost_law :
    let g : PoincareGroup := (![2, 0, 0, 0], rationalBoost)
    poincarePoint g 0 ≠ 0 ∧
      (countingMeasureLaw 1).map (fun ν : Measure Spacetime => ν.map (poincarePoint g)) =
        countingMeasureLaw 1 := by
  dsimp only
  refine ⟨?_, countingMeasureLaw_poincare 1 _⟩
  intro h
  have hc := congrArg (fun x : Spacetime => x 0) h
  norm_num [poincarePoint_apply] at hc

/-- Order matters for the actual boost/translation action used above. -/
theorem boost_translation_noncommute :
    let g : PoincareGroup := (0, rationalBoost)
    let h : PoincareGroup := (![2, 0, 0, 0], 1)
    poincarePoint (g * h) 0 ≠ poincarePoint (h * g) 0 := by
  dsimp only
  rw [poincarePoint_mul, poincarePoint_mul]
  intro h
  have hc := congrArg (fun x : Spacetime => x 0) h
  norm_num [poincarePoint_apply, lorentzEuclidean_apply, rationalBoost_matrix,
    Matrix.mulVec, dotProduct, Fin.sum_univ_four, RestrictedLorentzGroup.one_val] at hc

/-- Zero density remains the entire zero-measure law under every Poincare map. -/
theorem poincare_zero_density (g : PoincareGroup) :
    (countingMeasureLaw 0).map (fun ν : Measure Spacetime => ν.map (poincarePoint g)) =
      Measure.dirac (0 : Measure Spacetime) := by
  rw [countingMeasureLaw_poincare, countingMeasureLaw_zero]

/-- A translated singleton is nonempty but still has the full null-window law. -/
theorem translated_origin_window (ρ : ℝ≥0) (a : Spacetime) :
    sampleWindowLaw ρ ((translation a) '' {0})
      (window_image_measurable _ _ (measurableSet_singleton _))
      (window_image_bounded _ _ Bornology.isBounded_singleton) =
        Measure.dirac (0 : FiniteMeasure Spacetime) :=
  sampleWindowLaw_of_null ρ _ _ _ (by
    rw [window_image_volume _ (translation_measurePreserving a) _ (measurableSet_singleton _)]
    simp)

example (a : Spacetime) : ((translation a) '' ({0} : Set Spacetime)).Nonempty :=
  ⟨translation a 0, Set.mem_image_of_mem _ rfl⟩

assert_pure_kernel sampleWindowLaw_transport
assert_pure_kernel countingMeasureLaw_transport
assert_pure_kernel translation_measurePreserving
assert_pure_kernel countingMeasureLaw_translation
assert_pure_kernel sampleWindowLaw_translation
assert_pure_kernel poincarePoint_one
assert_pure_kernel poincarePoint_mul
assert_pure_kernel poincare_measure_mul
assert_pure_kernel coverPoint_inverse_coordinate
assert_pure_kernel coverPoint_testFn
assert_pure_kernel countingMeasureLaw_poincare
assert_pure_kernel sampleWindowLaw_poincare
assert_pure_kernel coverPoint_one
assert_pure_kernel coverPoint_mul
assert_pure_kernel countingMeasureLaw_cover
assert_pure_kernel sampleWindowLaw_cover
assert_pure_kernel translation_moves_unitCube
assert_pure_kernel translated_cube_one_pos
assert_pure_kernel translated_boost_law
assert_pure_kernel boost_translation_noncommute
assert_pure_kernel poincare_zero_density
assert_pure_kernel translated_origin_window

#print axioms countingMeasureLaw_transport
#print axioms countingMeasureLaw_poincare
#print axioms countingMeasureLaw_cover
#print axioms coverPoint_testFn
#print axioms boost_translation_noncommute

end PhysProof.PoissonMinkowskiPoincareLaw
