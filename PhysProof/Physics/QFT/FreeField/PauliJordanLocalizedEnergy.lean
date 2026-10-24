import PhysProof.Physics.QFT.FreeField.PauliJordanLocalEnergy
import Mathlib.Analysis.Calculus.LineDeriv.IntegrationByParts
import Mathlib.Analysis.Calculus.ParametricIntegral

/-!
# Compactly localized energy of the actual real Pauli–Jordan field

A smooth compact spacetime weight localizes the existing real classical field.
Compact support supplies actual integrability and a common compact spatial
majorant for differentiation under the integral. No finiteness of the total
unweighted field energy is assumed. Shrinking-cone weights and finite
propagation are not asserted here.
-/

noncomputable section

open MeasureTheory
open scoped Topology ContDiff

namespace PhysProof.PauliJordan

/-- A compact spacetime support projects to a common compact spatial support. -/
theorem compact_spatial_slice {F : ClassicalParameter → ℝ} (hc : HasCompactSupport F)
    (t : ℝ) : HasCompactSupport (fun x : Momentum => F (t, x)) := by
  refine HasCompactSupport.intro (hc.image continuous_snd) ?_
  intro x hx
  apply image_eq_zero_of_notMem_tsupport
  intro ht
  exact hx ⟨(t, x), ht, rfl⟩

/-- Every time slice of a continuous compact spacetime function is integrable. -/
theorem integrable_compact_spatial_slice {F : ClassicalParameter → ℝ}
    (hF : Continuous F) (hc : HasCompactSupport F) (t : ℝ) :
    Integrable (fun x : Momentum => F (t, x)) :=
  (hF.comp (continuous_const.prodMk continuous_id)).integrable_of_hasCompactSupport
    (compact_spatial_slice hc t)

/-- An actual integrable indicator majorant, uniform in time. In particular it
is a common spatial majorant on every neighborhood of every time. -/
theorem compact_spatial_majorant {F : ClassicalParameter → ℝ}
    (hF : Continuous F) (hc : HasCompactSupport F) :
    ∃ K : Set Momentum, ∃ C : ℝ, IsCompact K ∧
      Integrable (K.indicator (fun _ => C)) ∧
      ∀ (t : ℝ) (x : Momentum), ‖F (t, x)‖ ≤ K.indicator (fun _ => C) x := by
  let K : Set Momentum := Prod.snd '' tsupport F
  have hK : IsCompact K := hc.image continuous_snd
  obtain ⟨C, hC⟩ := hF.bounded_above_of_compact_support hc
  refine ⟨K, C, hK, (integrableOn_const hK.measure_ne_top).integrable_indicator
    hK.measurableSet, ?_⟩
  intro t x
  by_cases hx : x ∈ K
  · simpa only [Set.indicator_of_mem hx] using hC (t, x)
  · have hz : F (t, x) = 0 := by
      apply image_eq_zero_of_notMem_tsupport
      intro ht
      exact hx ⟨(t, x), ht, rfl⟩
    simp only [hz, norm_zero, Set.indicator_of_notMem hx, le_refl]

/-- Actual directional derivative in the joint spacetime parameter. -/
def jointDerivative (F : ClassicalParameter → ℝ) (v z : ClassicalParameter) : ℝ :=
  fderiv ℝ F z v

@[fun_prop] theorem contDiff_jointDerivative {F : ClassicalParameter → ℝ}
    (hF : ContDiff ℝ ∞ F) (v : ClassicalParameter) :
    ContDiff ℝ ∞ (jointDerivative F v) :=
  (ContinuousLinearMap.apply ℝ ℝ v).contDiff.comp (contDiff_infty_iff_fderiv.mp hF).2

theorem compact_jointDerivative {F : ClassicalParameter → ℝ} (hc : HasCompactSupport F)
    (v : ClassicalParameter) : HasCompactSupport (jointDerivative F v) :=
  hc.fderiv_apply ℝ v

/-- Time differentiation of a compact spacetime integral with an earned
integrable majorant for its actual derivative. -/
theorem hasDerivAt_integral_compact_spacetime {F : ClassicalParameter → ℝ}
    (hF : ContDiff ℝ ∞ F) (hc : HasCompactSupport F) (t : ℝ) :
    HasDerivAt (fun s : ℝ => ∫ x : Momentum, F (s, x))
      (∫ x : Momentum, jointDerivative F timeDirection (t, x)) t := by
  have hD := contDiff_jointDerivative hF timeDirection
  have hDc := compact_jointDerivative hc timeDirection
  obtain ⟨K, C, _, hbound, hb⟩ := compact_spatial_majorant hD.continuous hDc
  have hd (s : ℝ) (x : Momentum) : HasDerivAt (fun r => F (r, x))
      (jointDerivative F timeDirection (s, x)) s := by
    have h := ((hF.differentiable (by simp) (s, x)).hasFDerivAt).comp_hasDerivAt s
      ((hasDerivAt_id s).prodMk (hasDerivAt_const s x))
    simpa only [Function.comp_def, id_eq, jointDerivative, timeDirection] using h
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (F := fun s : ℝ => fun x : Momentum => F (s, x))
    (F' := fun s : ℝ => fun x : Momentum => jointDerivative F timeDirection (s, x))
    (x₀ := t) (bound := K.indicator (fun _ => C))
    (s := Set.univ) Filter.univ_mem
    (Filter.Eventually.of_forall fun s =>
      (hF.continuous.comp (continuous_const.prodMk continuous_id)).aestronglyMeasurable)
    (integrable_compact_spatial_slice hF.continuous hc t)
    ((hD.continuous.comp (continuous_const.prodMk continuous_id)).aestronglyMeasurable)
    (Filter.Eventually.of_forall fun x s _ => hb s x) hbound
    (Filter.Eventually.of_forall fun x s _ => hd s x)).2

/-- Spatial differentiation of a slice is the joint spatial directional derivative. -/
theorem fderiv_spatial_slice {F : ClassicalParameter → ℝ} (hF : ContDiff ℝ ∞ F)
    (t : ℝ) (x : Momentum) (i : Fin 3) :
    fderiv ℝ (fun y : Momentum => F (t, y)) x (EuclideanSpace.single i (1 : ℝ)) =
      jointDerivative F (spaceDirection i) (t, x) := by
  have hj := (hF.differentiable (by simp) (t, x)).hasFDerivAt
  have hs := hj.comp x ((hasFDerivAt_const t x).prodMk (hasFDerivAt_id x))
  simpa only [Function.comp_def, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.prod_apply, ContinuousLinearMap.zero_apply,
    ContinuousLinearMap.id_apply, spaceDirection, jointDerivative] using
    congrArg (fun L : Momentum →L[ℝ] ℝ => L (EuclideanSpace.single i (1 : ℝ))) hs.fderiv

/-- Integrability of a compact smooth factor times a continuous spacetime function. -/
theorem integrable_compact_slice_product {F G : ClassicalParameter → ℝ}
    (hF : Continuous F) (hc : HasCompactSupport F) (hG : Continuous G) (t : ℝ) :
    Integrable (fun x : Momentum => F (t, x) * G (t, x)) :=
  integrable_compact_spatial_slice (hF.mul hG) hc.mul_right t

/-- Spatial integration by parts with all three product integrability obligations
proved from the weight's compact support and the functions' smoothness. -/
theorem integral_compact_spatial_parts {F G : ClassicalParameter → ℝ}
    (hF : ContDiff ℝ ∞ F) (hc : HasCompactSupport F) (hG : ContDiff ℝ ∞ G)
    (t : ℝ) (i : Fin 3) :
    (∫ x : Momentum, F (t, x) * jointDerivative G (spaceDirection i) (t, x)) =
      -(∫ x : Momentum, jointDerivative F (spaceDirection i) (t, x) * G (t, x)) := by
  have hDF := contDiff_jointDerivative hF (spaceDirection i)
  have hDG := contDiff_jointDerivative hG (spaceDirection i)
  have h1 := integrable_compact_slice_product hDF.continuous
    (compact_jointDerivative hc (spaceDirection i)) hG.continuous t
  have h2 := integrable_compact_slice_product hF.continuous hc hDG.continuous t
  have h3 := integrable_compact_slice_product hF.continuous hc hG.continuous t
  simp_rw [← fderiv_spatial_slice hF, ← fderiv_spatial_slice hG] at h1 h2 ⊢
  exact integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable h1 h2 h3
    (fun x _ => (hF.comp (contDiff_const.prodMk contDiff_id)).differentiable (by simp) x)
    (fun x _ => (hG.comp (contDiff_const.prodMk contDiff_id)).differentiable (by simp) x)

/-- Energy of the actual field localized by a spacetime weight. -/
def localizedEnergy (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (φ : ClassicalParameter → ℝ) (t : ℝ) : ℝ :=
  ∫ x : Momentum, φ (t, x) * localEnergy m hm h (t, x)

/-- The local weight-work density, with the actual energy and flux. -/
def localizedEnergyRate (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (φ : ClassicalParameter → ℝ) (z : ClassicalParameter) : ℝ :=
  jointDerivative φ timeDirection z * localEnergy m hm h z +
    ∑ i : Fin 3, jointDerivative φ (spaceDirection i) z * localFlux m hm h z i

/-- The weighted energy integral is convergent at every time. -/
theorem integrable_localizedEnergy (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    {φ : ClassicalParameter → ℝ} (hφ : ContDiff ℝ ∞ φ) (hc : HasCompactSupport φ)
    (t : ℝ) : Integrable (fun x : Momentum => φ (t, x) * localEnergy m hm h (t, x)) :=
  integrable_compact_slice_product hφ.continuous hc (contDiff_localEnergy m hm h).continuous t

/-- Each term of the actual weight-work rate has a convergent spatial integral. -/
theorem integrable_localizedEnergyRate (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    {φ : ClassicalParameter → ℝ} (hφ : ContDiff ℝ ∞ φ) (hc : HasCompactSupport φ)
    (t : ℝ) : Integrable (fun x : Momentum => localizedEnergyRate m hm h φ (t, x)) := by
  apply Integrable.add
  · exact integrable_compact_slice_product
      (contDiff_jointDerivative hφ timeDirection).continuous
      (compact_jointDerivative hc timeDirection) (contDiff_localEnergy m hm h).continuous t
  · exact integrable_finset_sum _ (fun i _ => integrable_compact_slice_product
      (contDiff_jointDerivative hφ (spaceDirection i)).continuous
      (compact_jointDerivative hc (spaceDirection i))
      (contDiff_localFlux_apply m hm h i).continuous t)

/-- Product rule for actual joint directional derivatives. -/
theorem jointDerivative_mul {F G : ClassicalParameter → ℝ}
    (hF : ContDiff ℝ ∞ F) (hG : ContDiff ℝ ∞ G) (v z : ClassicalParameter) :
    jointDerivative (fun y => F y * G y) v z =
      jointDerivative F v z * G z + F z * jointDerivative G v z := by
  unfold jointDerivative
  rw [fderiv_fun_mul (hF.differentiable (by simp) z) (hG.differentiable (by simp) z)]
  simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply, smul_eq_mul]
  ring

/-- The actual compact-weight identity. The only auxiliary hypotheses are
smoothness and compact support of the chosen weight. -/
theorem hasDerivAt_localizedEnergy (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    {φ : ClassicalParameter → ℝ} (hφ : ContDiff ℝ ∞ φ) (hc : HasCompactSupport φ)
    (t : ℝ) : HasDerivAt (localizedEnergy m hm h φ)
      (∫ x : Momentum, localizedEnergyRate m hm h φ (t, x)) t := by
  let e := localEnergy m hm h
  let J (i : Fin 3) : ClassicalParameter → ℝ := fun z => localFlux m hm h z i
  have he : ContDiff ℝ ∞ e := contDiff_localEnergy m hm h
  have hJ (i : Fin 3) : ContDiff ℝ ∞ (J i) := contDiff_localFlux_apply m hm h i
  let A : Momentum → ℝ := fun x => jointDerivative φ timeDirection (t, x) * e (t, x)
  let B (i : Fin 3) : Momentum → ℝ :=
    fun x => jointDerivative φ (spaceDirection i) (t, x) * J i (t, x)
  let C (i : Fin 3) : Momentum → ℝ :=
    fun x => φ (t, x) * jointDerivative (J i) (spaceDirection i) (t, x)
  have hA : Integrable A := integrable_compact_slice_product
    (contDiff_jointDerivative hφ timeDirection).continuous
    (compact_jointDerivative hc timeDirection) he.continuous t
  have hB (i : Fin 3) : Integrable (B i) := integrable_compact_slice_product
    (contDiff_jointDerivative hφ (spaceDirection i)).continuous
    (compact_jointDerivative hc (spaceDirection i)) (hJ i).continuous t
  have hC (i : Fin 3) : Integrable (C i) := integrable_compact_slice_product
    hφ.continuous hc (contDiff_jointDerivative (hJ i) (spaceDirection i)).continuous t
  have hp (x : Momentum) :
      jointDerivative (fun z => φ z * e z) timeDirection (t, x) = A x - ∑ i, C i x := by
    rw [jointDerivative_mul hφ he]
    have hcons : jointDerivative e timeDirection (t, x) +
        (∑ i : Fin 3, jointDerivative (J i) (spaceDirection i) (t, x)) = 0 :=
      localEnergy_conservation m hm h (t, x)
    have htime := eq_neg_of_add_eq_zero_left hcons
    rw [htime]
    simp only [A, C, mul_neg, Finset.mul_sum, sub_eq_add_neg]
  have hibp (i : Fin 3) : (∫ x, C i x) = -(∫ x, B i x) :=
    integral_compact_spatial_parts hφ hc (hJ i) t i
  have hid : (∫ x : Momentum, jointDerivative (fun z => φ z * e z) timeDirection (t, x)) =
      ∫ x : Momentum, localizedEnergyRate m hm h φ (t, x) := by
    calc
      _ = ∫ x : Momentum, A x - ∑ i : Fin 3, C i x :=
        integral_congr_ae (Filter.Eventually.of_forall hp)
      _ = (∫ x, A x) - ∑ i : Fin 3, ∫ x, C i x := by
        rw [integral_sub hA (integrable_finset_sum _ (fun i _ => hC i)),
          integral_finset_sum _ (fun i _ => hC i)]
      _ = (∫ x, A x) + ∑ i : Fin 3, ∫ x, B i x := by
        simp_rw [hibp]
        rw [Finset.sum_neg_distrib, sub_neg_eq_add]
      _ = ∫ x : Momentum, A x + ∑ i : Fin 3, B i x := by
        rw [integral_add hA (integrable_finset_sum _ (fun i _ => hB i)),
          integral_finset_sum _ (fun i _ => hB i)]
      _ = _ := rfl
  exact (hasDerivAt_integral_compact_spacetime (hφ.mul he) hc.mul_right t).congr_deriv hid

/-- The ordinary derivative form of the earned compact-weight integral identity. -/
theorem deriv_localizedEnergy (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    {φ : ClassicalParameter → ℝ} (hφ : ContDiff ℝ ∞ φ) (hc : HasCompactSupport φ)
    (t : ℝ) : deriv (localizedEnergy m hm h φ) t =
      ∫ x : Momentum, localizedEnergyRate m hm h φ (t, x) :=
  (hasDerivAt_localizedEnergy m hm h hφ hc t).deriv

/-- Nonnegative weights give nonnegative actual localized energy. -/
theorem localizedEnergy_nonneg (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    {φ : ClassicalParameter → ℝ} (hφ : ∀ z, 0 ≤ φ z) (t : ℝ) :
    0 ≤ localizedEnergy m hm h φ t :=
  integral_nonneg (fun x => mul_nonneg (hφ (t, x)) (localEnergy_nonneg m hm h (t, x)))

/-- A nonzero smooth compact weight and a compact real test have strictly
positive localized initial energy. This checks the weight assumptions on an
actual nonzero field, without imposing a global compact-time monotonicity condition. -/
theorem localizedEnergy_compact_positive (m : ℝ) (hm : 0 < m) :
    ∃ h : SpatialSchwartz, HasCompactSupport (h : Momentum → ℝ) ∧
      ∃ φ : ClassicalParameter → ℝ, ContDiff ℝ ∞ φ ∧ HasCompactSupport φ ∧
        (∀ z, 0 ≤ φ z) ∧ φ 0 = 1 ∧ 0 < localizedEnergy m hm h φ 0 := by
  obtain ⟨h, hhc, he⟩ := localEnergy_compact_positive m hm
  obtain ⟨φ, _, hc, hφ, hrange, hzero⟩ :=
    exists_contDiff_tsupport_subset (s := Set.univ) (x := (0 : ClassicalParameter))
      (n := ⊤) Filter.univ_mem
  have hnonneg (z : ClassicalParameter) : 0 ≤ φ z := (hrange ⟨z, rfl⟩).1
  refine ⟨h, hhc, φ, hφ, hc, hnonneg, hzero, ?_⟩
  apply integral_pos_of_integrable_nonneg_nonzero (x := (0 : Momentum))
    ((hφ.continuous.comp (continuous_const.prodMk continuous_id)).mul
      ((contDiff_localEnergy m hm h).continuous.comp
        (continuous_const.prodMk continuous_id)))
    (integrable_localizedEnergy m hm h hφ hc 0)
    (fun x => mul_nonneg (hnonneg (0, x)) (localEnergy_nonneg m hm h (0, x)))
  have hz : φ (0, 0) = 1 := hzero
  change φ (0, 0) * localEnergy m hm h (0, 0) ≠ 0
  simpa only [hz, one_mul] using ne_of_gt he

#check hasDerivAt_localizedEnergy
#check localizedEnergy_compact_positive

example (h : SpatialSchwartz) {φ : ClassicalParameter → ℝ}
    (hφ : ContDiff ℝ ∞ φ) (hc : HasCompactSupport φ) :
    HasDerivAt (localizedEnergy 1 one_pos h φ)
      (∫ x : Momentum, localizedEnergyRate 1 one_pos h φ (0, x)) 0 :=
  hasDerivAt_localizedEnergy 1 one_pos h hφ hc 0

assert_pure_kernel compact_spatial_majorant
assert_pure_kernel hasDerivAt_integral_compact_spacetime
assert_pure_kernel integral_compact_spatial_parts
assert_pure_kernel integrable_localizedEnergy
assert_pure_kernel integrable_localizedEnergyRate
assert_pure_kernel hasDerivAt_localizedEnergy
assert_pure_kernel deriv_localizedEnergy
assert_pure_kernel localizedEnergy_compact_positive

#print axioms hasDerivAt_localizedEnergy
#print axioms integral_compact_spatial_parts
#print axioms localizedEnergy_compact_positive

end PhysProof.PauliJordan
