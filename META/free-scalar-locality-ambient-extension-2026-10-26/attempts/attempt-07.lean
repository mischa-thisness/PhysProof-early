import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityFourierExtension
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.ContDiff

/-!
# Actual ambient continuation near a bounded locality neighborhood

The inverse below is the genuine local inverse of the nonlinear sine chart. Its
neighborhood is earned before choosing observables. No global inverse or uniform
arbitrary-region mass-gap estimate is asserted.
-/

noncomputable section
namespace PhysProof.FreeScalarLocalityAmbientExtension
open Complex Filter Set Metric
open FreeScalarFutureTubeCorrelation FreeScalarLocalityNeighborhood
open FreeScalarLocalityFourierExtension UniformStripFourierExtension
open scoped Topology

/-- Coordinate conjugation on the actual complex spacetime. -/
def conjugate (z : ComplexSpacetime) : ComplexSpacetime := fun i => starRingEnd ℂ (z i)

@[simp] theorem conjugate_zero : conjugate 0 = 0 := by ext i; simp [conjugate]

@[simp] theorem conjugate_conjugate (z : ComplexSpacetime) :
    conjugate (conjugate z) = z := by ext i; simp [conjugate]

theorem continuous_conjugate : Continuous conjugate :=
  continuous_pi fun i => Complex.continuous_conj.comp (continuous_apply i)

@[simp] theorem conjugate_ofReal (x : MinkowskiSpace) :
    conjugate (ofRealSpace x) = ofRealSpace x := by ext i; simp [conjugate, ofRealSpace]

@[simp] theorem complexChart_zero (a : ℝ) : complexChart a 0 = 0 := by
  simp [complexChart]

theorem complexChart_conjugate (a : ℝ) (z : ComplexSpacetime) :
    complexChart a (conjugate z) = conjugate (complexChart a z) := by
  ext j
  simp [complexChart, conjugate, Finset.sum_apply, ofRealSpace, map_sum,
    ← Complex.sin_conj, map_mul, map_ofNat]

theorem contDiff_complexChart (a : ℝ) : ContDiff ℂ 1 (complexChart a) := by
  apply ContDiff.sum
  intro i _
  have hp : ContDiff ℂ 1 (fun z : ComplexSpacetime => z i) :=
    (ContinuousLinearMap.proj i : ComplexSpacetime →L[ℂ] ℂ).contDiff
  have h : ContDiff ℂ 1 (fun z : ComplexSpacetime =>
      (a : ℂ) * Complex.sin (2 * Real.pi * z i)) :=
    contDiff_const.mul ((contDiff_const.mul hp).csin)
  exact h.smul contDiff_const

/-- The proved derivative, packaged with its earned inverse. -/
def derivativeEquiv (a : ℝ) (ha : a ≠ 0) : ComplexSpacetime ≃L[ℂ] ComplexSpacetime :=
  (LinearEquiv.ofBijective (chartDerivative a).toLinearMap
    (chartDerivative_bijective ha)).toContinuousLinearEquiv

@[simp] theorem derivativeEquiv_coe (a : ℝ) (ha : a ≠ 0) :
    (derivativeEquiv a ha : ComplexSpacetime →L[ℂ] ComplexSpacetime) = chartDerivative a := rfl

theorem chart_strictDerivative (a : ℝ) (ha : a ≠ 0) :
    HasStrictFDerivAt (complexChart a) (derivativeEquiv a ha :
      ComplexSpacetime →L[ℂ] ComplexSpacetime) 0 :=
  (contDiff_complexChart a).contDiffAt.hasStrictFDerivAt'
    (hasFDerivAt_complexChart a) (by simp)

/-- A genuine local inverse theorem for the nonlinear sine chart. -/
def localChart (a : ℝ) (ha : a ≠ 0) :
    OpenPartialHomeomorph ComplexSpacetime ComplexSpacetime :=
  (chart_strictDerivative a ha).toOpenPartialHomeomorph (complexChart a)

@[simp] theorem localChart_apply (a : ℝ) (ha : a ≠ 0) (z : ComplexSpacetime) :
    localChart a ha z = complexChart a z := rfl

theorem zero_mem_source (a : ℝ) (ha : a ≠ 0) : 0 ∈ (localChart a ha).source :=
  (chart_strictDerivative a ha).mem_toOpenPartialHomeomorph_source

theorem zero_mem_target (a : ℝ) (ha : a ≠ 0) : 0 ∈ (localChart a ha).target := by
  simpa using (chart_strictDerivative a ha).image_mem_toOpenPartialHomeomorph_target

/-- The actual inverse function, used only in its earned neighborhoods. -/
def localInverse (a : ℝ) (ha : a ≠ 0) : ComplexSpacetime → ComplexSpacetime :=
  (localChart a ha).symm

@[simp] theorem localInverse_zero (a : ℝ) (ha : a ≠ 0) : localInverse a ha 0 = 0 := by
  simpa [localInverse, localChart, HasStrictFDerivAt.localInverse_def] using
    (chart_strictDerivative a ha).localInverse_apply_image

theorem localInverse_left (a : ℝ) (ha : a ≠ 0) {z : ComplexSpacetime}
    (hz : z ∈ (localChart a ha).source) :
    localInverse a ha (complexChart a z) = z := (localChart a ha).left_inv hz

theorem localInverse_right (a : ℝ) (ha : a ≠ 0) {z : ComplexSpacetime}
    (hz : z ∈ (localChart a ha).target) :
    complexChart a (localInverse a ha z) = z := (localChart a ha).right_inv hz

theorem localInverse_contDiffAt (a : ℝ) (ha : a ≠ 0) :
    ContDiffAt ℂ 1 (localInverse a ha) 0 := by
  simpa [localInverse, localChart, ContDiffAt.localInverse,
    HasStrictFDerivAt.localInverse_def, chart_strictDerivative] using
    (contDiff_complexChart a).contDiffAt.to_localInverse
      (f' := derivativeEquiv a ha) (hasFDerivAt_complexChart a) (by simp)

theorem localInverse_strictDerivative (a : ℝ) (ha : a ≠ 0) :
    HasStrictFDerivAt (localInverse a ha)
      ((derivativeEquiv a ha).symm : ComplexSpacetime →L[ℂ] ComplexSpacetime) 0 := by
  simpa [localInverse, localChart, HasStrictFDerivAt.localInverse_def] using
    (chart_strictDerivative a ha).to_localInverse

/-- Reality is earned from conjugation and the actual local injectivity domain. -/
theorem localInverse_conjugate_eventually (a : ℝ) (ha : a ≠ 0) :
    ∀ᶠ z in 𝓝 (0 : ComplexSpacetime),
      localInverse a ha (conjugate z) = conjugate (localInverse a ha z) := by
  have ht : (localChart a ha).target ∈ 𝓝 (0 : ComplexSpacetime) :=
    (localChart a ha).open_target.mem_nhds (zero_mem_target a ha)
  have hs : (localChart a ha).source ∈ 𝓝 (0 : ComplexSpacetime) :=
    (localChart a ha).open_source.mem_nhds (zero_mem_source a ha)
  have hc : ContinuousAt conjugate (0 : ComplexSpacetime) :=
    continuous_conjugate.continuousAt
  have hi : ContinuousAt (localInverse a ha) 0 :=
    (localInverse_contDiffAt a ha).continuousAt
  have hct : ∀ᶠ z in 𝓝 (0 : ComplexSpacetime), conjugate z ∈ (localChart a ha).target :=
    hc.preimage_mem_nhds (by simpa using ht)
  have hcis : ∀ᶠ z in 𝓝 (0 : ComplexSpacetime),
      conjugate (localInverse a ha z) ∈ (localChart a ha).source :=
    ((continuous_conjugate.continuousAt).comp hi).preimage_mem_nhds
      (by simpa using hs)
  filter_upwards [ht, hct, hcis] with z hz hcz hciz
  apply (localChart a ha).injOn ((localChart a ha).map_target hcz) hciz
  change complexChart a (localInverse a ha (conjugate z)) =
    complexChart a (conjugate (localInverse a ha z))
  rw [localInverse_right a ha hcz, complexChart_conjugate,
    localInverse_right a ha hz]

/-- Real coordinates used to express the actual real boundary. -/
def realPart (z : ComplexSpacetime) : MinkowskiSpace := fun i => (z i).re

theorem ofReal_realPart_of_conjugate {z : ComplexSpacetime} (hz : conjugate z = z) :
    ofRealSpace (realPart z) = z := by
  funext i
  apply Complex.ext
  · rfl
  · have h := congrArg (fun w : ComplexSpacetime => (w i).im) hz
    simp only [conjugate, Complex.conj_im] at h
    change 0 = (z i).im
    linarith

/-- All inverse obligations hold together on an actual open neighborhood. -/
theorem inverse_neighborhood (a : ℝ) (ha : a ≠ 0) :
    ∀ᶠ z in 𝓝 (0 : ComplexSpacetime),
      DifferentiableAt ℂ (localInverse a ha) z ∧
      z ∈ (localChart a ha).target ∧
      localInverse a ha z ∈ smallStrip stripWidth ∧
      localInverse a ha (conjugate z) = conjugate (localInverse a ha z) := by
  have hd := (localInverse_contDiffAt a ha).eventually (by simp)
  have ht : (localChart a ha).target ∈ 𝓝 (0 : ComplexSpacetime) :=
    (localChart a ha).open_target.mem_nhds (zero_mem_target a ha)
  have h0 : (0 : ComplexSpacetime) ∈ smallStrip stripWidth := by
    intro i
    simpa using (show 0 < stripWidth / 8 from div_pos stripWidth_pos (by norm_num))
  have hm : ∀ᶠ z in 𝓝 (0 : ComplexSpacetime),
      localInverse a ha z ∈ smallStrip stripWidth :=
    (localInverse_contDiffAt a ha).continuousAt.preimage_mem_nhds
      (by simpa using (isOpen_smallStrip stripWidth).mem_nhds h0)
  filter_upwards [hd, ht, hm, localInverse_conjugate_eventually a ha] with z hz ht hm hc
  exact ⟨hz.differentiableAt (by norm_num), ht, hm, hc⟩

/-- The geometric hypotheses provide a radius before any region or operator is chosen. -/
theorem exists_inverse_radius {d M : ℝ} (hd : 0 < d) (hM : 0 ≤ M) :
    ∃ ε : ℝ, 0 < ε ∧ ε ≤ neighborhoodRadius d M / 16 ∧
      ∀ z ∈ ball (0 : ComplexSpacetime) (4 * ε),
        DifferentiableAt ℂ
          (localInverse (neighborhoodRadius d M / 16)
            (ne_of_gt (div_pos (neighborhoodRadius_pos hd hM) (by norm_num)))) z ∧
        z ∈ (localChart (neighborhoodRadius d M / 16)
          (ne_of_gt (div_pos (neighborhoodRadius_pos hd hM) (by norm_num)))).target ∧
        localInverse (neighborhoodRadius d M / 16)
          (ne_of_gt (div_pos (neighborhoodRadius_pos hd hM) (by norm_num))) z ∈
            smallStrip stripWidth ∧
        localInverse (neighborhoodRadius d M / 16)
            (ne_of_gt (div_pos (neighborhoodRadius_pos hd hM) (by norm_num))) (conjugate z) =
          conjugate (localInverse (neighborhoodRadius d M / 16)
            (ne_of_gt (div_pos (neighborhoodRadius_pos hd hM) (by norm_num))) z) := by
  have hρ := neighborhoodRadius_pos hd hM
  obtain ⟨r, hr, hh⟩ := Metric.eventually_nhds_iff.mp
    (inverse_neighborhood (neighborhoodRadius d M / 16)
      (ne_of_gt (div_pos hρ (by norm_num))))
  refine ⟨min (r / 8) (neighborhoodRadius d M / 16),
    lt_min (by positivity) (by positivity), min_le_right _ _, ?_⟩
  intro z hz
  apply hh
  have hb : min (r / 8) (neighborhoodRadius d M / 16) ≤ r / 8 := min_le_left _ _
  rw [mem_ball] at hz
  linarith

/-- This choice depends only on the proved geometric bounds. -/
def ambientRadius (d M : ℝ) (hd : 0 < d) (hM : 0 ≤ M) : ℝ :=
  Classical.choose (exists_inverse_radius hd hM)

theorem ambientRadius_pos {d M : ℝ} (hd : 0 < d) (hM : 0 ≤ M) :
    0 < ambientRadius d M hd hM := (Classical.choose_spec (exists_inverse_radius hd hM)).1

theorem ambientRadius_le {d M : ℝ} (hd : 0 < d) (hM : 0 ≤ M) :
    ambientRadius d M hd hM ≤ neighborhoodRadius d M / 16 :=
  (Classical.choose_spec (exists_inverse_radius hd hM)).2.1

/-- The actual inverse for the geometric amplitude. -/
def geometricInverse (d M : ℝ) (hd : 0 < d) (hM : 0 ≤ M) :
    ComplexSpacetime → ComplexSpacetime :=
  localInverse (neighborhoodRadius d M / 16)
    (ne_of_gt (div_pos (neighborhoodRadius_pos hd hM) (by norm_num)))

theorem geometricInverse_spec {d M : ℝ} (hd : 0 < d) (hM : 0 ≤ M)
    {z : ComplexSpacetime} (hz : z ∈ ball 0 (4 * ambientRadius d M hd hM)) :
    DifferentiableAt ℂ (geometricInverse d M hd hM) z ∧
    complexChart (neighborhoodRadius d M / 16) (geometricInverse d M hd hM z) = z ∧
    geometricInverse d M hd hM z ∈ smallStrip stripWidth ∧
    geometricInverse d M hd hM (conjugate z) = conjugate (geometricInverse d M hd hM z) := by
  obtain ⟨hdiff, ht, hm, hc⟩ :=
    (Classical.choose_spec (exists_inverse_radius hd hM)).2.2 z hz
  exact ⟨hdiff, localInverse_right _ _ ht, hm, hc⟩

theorem ofRealSpace_injective : Function.Injective ofRealSpace := by
  intro x y h
  funext i
  exact Complex.ofReal_injective (congrFun h i)

theorem norm_ofRealSpace (x : MinkowskiSpace) : ‖ofRealSpace x‖ = ‖x‖ := by
  apply le_antisymm
  · apply (pi_norm_le_iff_of_nonneg (norm_nonneg x)).mpr
    intro i
    simpa [ofRealSpace] using norm_le_pi_norm x i
  · apply (pi_norm_le_iff_of_nonneg (norm_nonneg (ofRealSpace x))).mpr
    intro i
    simpa [ofRealSpace] using norm_le_pi_norm (ofRealSpace x) i

theorem norm_realPart_le (z : ComplexSpacetime) : ‖realPart z‖ ≤ ‖z‖ := by
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg z)).mpr
  intro i
  exact (Complex.abs_re_le_norm (z i)).trans (norm_le_pi_norm z i)

theorem norm_imagPart_le (z : ComplexSpacetime) : ‖imagPart z‖ ≤ ‖z‖ := by
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg z)).mpr
  intro i
  exact (Complex.abs_im_le_norm (z i)).trans (norm_le_pi_norm z i)

open FreeScalarVacuumAlgebraNet BoseFockSpace
variable (m : ℝ) (hm : 0 < m)

/-- Pull the earned joint coefficient through the genuine nonlinear inverse. -/
def ambientCorrelation (A B : globalAlgebra m hm) (d M : ℝ)
    (hd : 0 < d) (hM : 0 ≤ M) : ComplexSpacetime → ℂ :=
  fun z => jointCorrelation m hm A B d M (geometricInverse d M hd hM z)

/-- The full complex derivative is the actual derivative composition. -/
theorem hasFDerivAt_ambientCorrelation {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ ball 0 (4 * ambientRadius d M hd hM)) :
    HasFDerivAt (ambientCorrelation m hm (embed m hm O A) (embed m hm V B) d M hd hM)
      ((fderiv ℂ (jointCorrelation m hm (embed m hm O A) (embed m hm V B) d M)
        (geometricInverse d M hd hM z)).comp (fderiv ℂ (geometricInverse d M hd hM) z)) z := by
  have hs := geometricInverse_spec hd hM hz
  have hj := hasFDerivAt_jointCorrelation m hm hd hM hsep hbound A B hs.2.2.1
  exact hj.differentiableAt.hasFDerivAt.comp z hs.1.hasFDerivAt

/-- The ambient change of coordinates preserves the exact operator-norm majorant. -/
theorem norm_ambientCorrelation_le {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ ball 0 (4 * ambientRadius d M hd hM)) :
    ‖ambientCorrelation m hm (embed m hm O A) (embed m hm V B) d M hd hM z‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
  norm_jointCorrelation_le m hm hd hM hsep hbound A B
    (geometricInverse_spec hd hM hz).2.2.1

/-- Real ambient points recover the actual public vacuum-subtracted translation coefficient. -/
theorem ambientCorrelation_real {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {x : MinkowskiSpace} (hx : ofRealSpace x ∈ ball 0 (4 * ambientRadius d M hd hM)) :
    ambientCorrelation m hm (embed m hm O A) (embed m hm V B) d M hd hM (ofRealSpace x) =
      observableCorrelation m hm (embed m hm O A) (embed m hm V B) (ofRealSpace x) := by
  have hs := geometricInverse_spec hd hM hx
  have hc : conjugate (geometricInverse d M hd hM (ofRealSpace x)) =
      geometricInverse d M hd hM (ofRealSpace x) := by
    simpa using hs.2.2.2.symm
  have he := ofReal_realPart_of_conjugate hc
  have hec : chart (neighborhoodRadius d M / 16)
      (fun i => (realPart (geometricInverse d M hd hM (ofRealSpace x)) i : UnitAddCircle)) = x := by
    apply ofRealSpace_injective
    rw [← complexChart_real, he]
    exact hs.2.1
  change jointCorrelation m hm (embed m hm O A) (embed m hm V B) d M
    (geometricInverse d M hd hM (ofRealSpace x)) = _
  rw [← he, jointCorrelation_real m hm hd hM hsep hbound A B, hec,
    observableCorrelation_real]

open FreeScalarTubeBoundaryGluing FreeScalarMassiveJointSupport

theorem norm_slice_le (x u : MinkowskiSpace) (w : ℂ) :
    ‖slice x u w‖ ≤ ‖x‖ + ‖w‖ * ‖u‖ := by
  calc ‖slice x u w‖ ≤ ‖ofRealSpace x‖ + ‖w • ofRealSpace u‖ := norm_add_le _ _
    _ = ‖x‖ + ‖w‖ * ‖u‖ := by rw [norm_smul, norm_ofRealSpace, norm_ofRealSpace]

theorem slice_mem_ambient_ball {d M : ℝ} (hd : 0 < d) (hM : 0 ≤ M)
    {x u : MinkowskiSpace} (hx : ‖x‖ ≤ ambientRadius d M hd hM) (hu : ‖u‖ ≤ 1)
    {w : ℂ} (hw : w ∈ ball 0 (2 * ambientRadius d M hd hM)) :
    slice x u w ∈ ball 0 (4 * ambientRadius d M hd hM) := by
  rw [mem_ball_zero_iff] at hw ⊢
  have hh := norm_slice_le x u w
  have hm := mul_le_of_le_one_right (norm_nonneg w) hu
  have hp := ambientRadius_pos hd hM
  linarith

/-- Real-interval accumulation, with a genuine open disc rather than a single boundary value. -/
theorem eqOn_ball_of_real {r : ℝ} (hr : 0 < r) {f g : ℂ → ℂ}
    (hf : AnalyticOnNhd ℂ f (ball 0 r)) (hg : AnalyticOnNhd ℂ g (ball 0 r))
    (he : ∀ t : ℝ, |t| < r → f t = g t) : EqOn f g (ball 0 r) := by
  letI : IsBoundedSMul ℝ ℂ := NormedSpace.toIsBoundedSMul
  letI : ContinuousSMul ℝ ℂ := IsBoundedSMul.continuousSMul
  apply hf.eqOn_of_preconnected_of_mem_closure hg (convex_ball (0 : ℂ) r).isPreconnected
    (mem_ball_self hr)
  rw [Metric.mem_closure_iff]
  intro ε hε
  have ht : 0 < min (ε / 2) (r / 2) := lt_min (half_pos hε) (half_pos hr)
  refine ⟨((min (ε / 2) (r / 2) : ℝ) : ℂ), ⟨he _ ?_, ?_⟩, ?_⟩
  · rw [abs_of_pos ht]
    exact lt_of_le_of_lt (min_le_right _ _) (half_lt_self hr)
  · simp only [mem_singleton_iff, Complex.ofReal_eq_zero]
    exact ne_of_gt ht
  · simpa only [dist_zero_left, Complex.norm_real, Real.norm_eq_abs, abs_of_pos ht] using
      lt_of_le_of_lt (min_le_left (ε / 2) (r / 2)) (half_lt_self hε)

/-- The ambient continuation agrees with every earned timelike glued slice in the small disc. -/
theorem ambient_slice_eq_gluedSlice {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {x u : MinkowskiSpace} (hx : ‖x‖ ≤ ambientRadius d M hd hM)
    (hu : FutureTimelike u) (hun : ‖u‖ ≤ 1)
    {w : ℂ} (hw : w ∈ ball 0 (2 * ambientRadius d M hd hM)) :
    ambientCorrelation m hm (embed m hm O A) (embed m hm V B) d M hd hM (slice x u w) =
      gluedSlice m hm (embed m hm O A) (embed m hm V B) x u w := by
  have hε := ambientRadius_pos hd hM
  have hρ := neighborhoodRadius_pos hd hM
  have hεle := ambientRadius_le hd hM
  have hx' : x ∈ closedBall 0 (neighborhoodRadius d M / 4) := by
    rw [mem_closedBall_zero_iff]
    linarith
  have hcollar := slice_mem_localityDomain hd hM hsep hbound hx' hun
  have hf : AnalyticOnNhd ℂ
      (fun v => ambientCorrelation m hm (embed m hm O A) (embed m hm V B) d M hd hM
        (slice x u v)) (ball 0 (2 * ambientRadius d M hd hM)) := by
    apply DifferentiableOn.analyticOnNhd _ isOpen_ball
    intro v hv
    exact ((hasFDerivAt_ambientCorrelation m hm hd hM hsep hbound A B
      (slice_mem_ambient_ball hd hM hx hun hv)).differentiableAt.comp v
        (differentiable_slice x u v)).differentiableWithinAt
  have hg : AnalyticOnNhd ℂ
      (gluedSlice m hm (embed m hm O A) (embed m hm V B) x u)
      (ball 0 (2 * ambientRadius d M hd hM)) := by
    apply (analyticOnNhd_gluedSlice m hm O V A B x hu
      (3 * neighborhoodRadius d M / 4) hcollar).mono
    intro v hv
    apply ball_subset_collarDomain
    rw [mem_ball_zero_iff] at hv ⊢
    linarith
  apply eqOn_ball_of_real (by positivity) hf hg ?_ hw
  intro t ht
  have ht' : (t : ℂ) ∈ ball 0 (2 * ambientRadius d M hd hM) := by
    simpa only [mem_ball_zero_iff, Complex.norm_real, Real.norm_eq_abs] using ht
  have hp := slice_mem_ambient_ball hd hM hx hun ht'
  rw [slice_real] at hp ⊢
  rw [ambientCorrelation_real m hm hd hM hsep hbound A B hp,
    gluedSlice, RealAxisGluing.glue_upper _ _ _ (by simp), slice_real]

theorem futureTimelike_ne_zero {y : MinkowskiSpace} (hy : FutureTimelike y) : y ≠ 0 := by
  intro h
  subst y
  change ‖(0 : EuclideanSpace ℝ (Fin 3))‖ < 0 at hy
  simp at hy

theorem futureTimelike_smul {y : MinkowskiSpace} (hy : FutureTimelike y)
    {c : ℝ} (hc : 0 < c) : FutureTimelike (c • y) := by
  unfold FutureTimelike
  rw [spatialPart_smul, norm_smul, Real.norm_eq_abs, abs_of_pos hc]
  exact mul_lt_mul_of_pos_left hy hc

theorem norm_normalized (y : MinkowskiSpace) (hy : y ≠ 0) : ‖‖y‖⁻¹ • y‖ = 1 := by
  rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr (norm_pos_iff.mpr hy)),
    inv_mul_cancel₀ (norm_ne_zero_iff.mpr hy)]

/-- The actual supremum norm, rather than a different Euclidean norm, normalizes the direction. -/
theorem slice_normalized_imag (z : ComplexSpacetime) (hy : imagPart z ≠ 0) :
    slice (realPart z) (‖imagPart z‖⁻¹ • imagPart z) (Complex.I * (‖imagPart z‖ : ℂ)) = z := by
  have hn := norm_ne_zero_iff.mpr hy
  funext i
  apply Complex.ext <;>
    simp [slice, realPart, imagPart, ofRealSpace, hn]

theorem slice_normalized_negImag (z : ComplexSpacetime) (hy : imagPart z ≠ 0) :
    slice (realPart z) (‖imagPart z‖⁻¹ • -imagPart z)
      (-Complex.I * (‖imagPart z‖ : ℂ)) = z := by
  have hn := norm_ne_zero_iff.mpr hy
  funext i
  apply Complex.ext <;>
    simp [slice, realPart, imagPart, ofRealSpace, hn]

/-- Matching on the genuine open future tube is earned by one-variable analytic uniqueness. -/
theorem ambientCorrelation_upper {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ ball 0 (ambientRadius d M hd hM))
    (ht : z ∈ futureTube) :
    ambientCorrelation m hm (embed m hm O A) (embed m hm V B) d M hd hM z =
      observableCorrelation m hm (embed m hm O A) (embed m hm V B) z := by
  have hy : FutureTimelike (imagPart z) := sub_pos.mp ht
  have hyn := futureTimelike_ne_zero hy
  have hny := norm_pos_iff.mpr hyn
  have he := ambientRadius_pos hd hM
  have hz' : ‖z‖ < ambientRadius d M hd hM := by simpa using hz
  have hx : ‖realPart z‖ ≤ ambientRadius d M hd hM :=
    ((norm_realPart_le z).trans_lt hz').le
  have hdir := futureTimelike_smul hy (inv_pos.mpr hny)
  have hn : ‖‖imagPart z‖⁻¹ • imagPart z‖ ≤ 1 := (norm_normalized _ hyn).le
  have hw : Complex.I * (‖imagPart z‖ : ℂ) ∈ ball 0 (2 * ambientRadius d M hd hM) := by
    rw [mem_ball_zero_iff, norm_mul, Complex.norm_I, one_mul,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos hny]
    have := norm_imagPart_le z
    linarith
  have hh := ambient_slice_eq_gluedSlice m hm hd hM hsep hbound A B hx hdir hn hw
  rw [gluedSlice, RealAxisGluing.glue_upper _ _ _ (by simp),
    slice_normalized_imag z hyn] at hh
  exact hh

/-- The opposite tube matches the same ambient continuation with the earned reversed ordering. -/
theorem ambientCorrelation_lower {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ ball 0 (ambientRadius d M hd hM))
    (ht : z ∈ pastTube) :
    ambientCorrelation m hm (embed m hm O A) (embed m hm V B) d M hd hM z =
      lower m hm (embed m hm O A) (embed m hm V B) z := by
  have hy : FutureTimelike (-imagPart z) := by
    have ht' : ‖spatialPart (imagPart (-z))‖ < imagPart (-z) 0 := sub_pos.mp ht
    simpa only [imagPart_neg] using ht'
  have hyn : imagPart z ≠ 0 := neg_ne_zero.mp (futureTimelike_ne_zero hy)
  have hny := norm_pos_iff.mpr hyn
  have he := ambientRadius_pos hd hM
  have hz' : ‖z‖ < ambientRadius d M hd hM := by simpa using hz
  have hx : ‖realPart z‖ ≤ ambientRadius d M hd hM :=
    ((norm_realPart_le z).trans_lt hz').le
  have hdir := futureTimelike_smul hy (inv_pos.mpr hny)
  have hn : ‖‖imagPart z‖⁻¹ • -imagPart z‖ ≤ 1 := by
    simpa only [smul_neg, norm_neg] using (norm_normalized _ hyn).le
  have hw : -Complex.I * (‖imagPart z‖ : ℂ) ∈ ball 0 (2 * ambientRadius d M hd hM) := by
    rw [mem_ball_zero_iff, norm_mul, norm_neg, Complex.norm_I, one_mul,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos hny]
    have := norm_imagPart_le z
    linarith
  have hh := ambient_slice_eq_gluedSlice m hm hd hM hsep hbound A B hx hdir hn hw
  rw [gluedSlice, RealAxisGluing.glue_lower _ _ _ (by simpa using neg_neg_of_pos hny),
    slice_normalized_negImag z hyn] at hh
  exact hh

/-- Every positive ambient ball meets the genuine future tube in an open nonempty set. -/
theorem future_patch_control {ε : ℝ} (hε : 0 < ε) :
    IsOpen (ball (0 : ComplexSpacetime) ε ∩ futureTube) ∧
      (ball (0 : ComplexSpacetime) ε ∩ futureTube).Nonempty := by
  refine ⟨isOpen_ball.inter isOpen_futureTube, ?_⟩
  refine ⟨slice 0 timeDirection (Complex.I * (ε / 2 : ℂ)), ?_,
    slice_future 0 timeDirection_future (by simpa using half_pos hε)⟩
  rw [mem_ball_zero_iff]
  change ‖(0 : ComplexSpacetime) + (Complex.I * (ε / 2 : ℂ)) •
    ofRealSpace timeDirection‖ < ε
  rw [zero_add, norm_smul, norm_ofRealSpace, norm_timeDirection, mul_one,
    norm_mul, Complex.norm_I, one_mul, norm_div, Complex.norm_real,
    Real.norm_eq_abs, abs_of_pos hε]
  norm_num
  exact half_lt_self hε

/-- The opposite open tube also has an actual nonempty intersection. -/
theorem past_patch_control {ε : ℝ} (hε : 0 < ε) :
    IsOpen (ball (0 : ComplexSpacetime) ε ∩ pastTube) ∧
      (ball (0 : ComplexSpacetime) ε ∩ pastTube).Nonempty := by
  obtain ⟨z, hz, ht⟩ := (future_patch_control hε).2
  refine ⟨isOpen_ball.inter isOpen_pastTube, -z, ?_, ?_⟩
  · simpa only [mem_ball_zero_iff, norm_neg] using hz
  · change - -z ∈ futureTube
    simpa using ht

/-- Sine periodicity gives a genuine obstruction to a global inverse of this chart. -/
theorem complexChart_not_injective (a : ℝ) : ¬Function.Injective (complexChart a) := by
  intro hinj
  have hs : Complex.sin (2 * (Real.pi : ℂ)) = 0 := by
    simpa only [Complex.ofReal_sin, Complex.ofReal_mul, Complex.ofReal_ofNat,
      Complex.ofReal_zero] using congrArg (fun t : ℝ => (t : ℂ)) Real.sin_two_pi
  have he : complexChart a (Pi.single (0 : Fin 4) (1 : ℂ)) = complexChart a 0 := by
    rw [complexChart_zero]
    unfold complexChart
    apply Finset.sum_eq_zero
    intro i _
    by_cases hi : i = 0
    · subst i
      simp [hs]
    · simp [Pi.single_eq_of_ne hi]
  have he' := congrFun (hinj he) (0 : Fin 4)
  norm_num at he'

/-- Genuine positive-variance local observables instantiate the ambient derivative, exact
majorant, and both open-tube matching statements on one positive geometric ball. -/
theorem local_pair_ambient_control :
    ∃ ε : ℝ, 0 < ε ∧
    ∃ (A : regionAlgebra m hm FreeScalarCompactLocalMode.box)
      (B : regionAlgebra m hm FreeScalarLocalityBoundaryMatching.rightBox),
      vacuumState m hm (embed m hm _ A) = 0 ∧
      vacuumState m hm (embed m hm _ B) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm _ A) * embed m hm _ A)).re ∧
      0 < (vacuumState m hm (star (embed m hm _ B) * embed m hm _ B)).re ∧
      (∀ c : ℂ, (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      (∀ c : ℂ, (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      action m hm FreeScalarLocalityBoundaryMatching.spaceElement (embed m hm _ A) =
        embed m hm _ B ∧
      (ball (0 : ComplexSpacetime) ε ∩ futureTube).Nonempty ∧
      (ball (0 : ComplexSpacetime) ε ∩ pastTube).Nonempty ∧
      ∀ z ∈ ball 0 ε,
        DifferentiableAt ℂ
          (ambientCorrelation m hm (embed m hm _ A) (embed m hm _ B) 5 10
            (by norm_num) (by norm_num)) z ∧
        ‖ambientCorrelation m hm (embed m hm _ A) (embed m hm _ B) 5 10
          (by norm_num) (by norm_num) z‖ ≤
            ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
            ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ∧
        (z ∈ futureTube →
          ambientCorrelation m hm (embed m hm _ A) (embed m hm _ B) 5 10
            (by norm_num) (by norm_num) z =
              observableCorrelation m hm (embed m hm _ A) (embed m hm _ B) z) ∧
        (z ∈ pastTube →
          ambientCorrelation m hm (embed m hm _ A) (embed m hm _ B) 5 10
            (by norm_num) (by norm_num) z =
              lower m hm (embed m hm _ A) (embed m hm _ B) z) := by
  let ε := ambientRadius 5 10 (by norm_num) (by norm_num)
  have hε : 0 < ε := ambientRadius_pos (by norm_num) (by norm_num)
  obtain ⟨A, B, hA0, hB0, hAp, hBp, hAn, hBn, htr, _⟩ :=
    FreeScalarLocalityBoundaryMatching.local_pair_control m hm
  refine ⟨ε, hε, A, B, hA0, hB0, hAp, hBp, hAn, hBn, htr,
    (future_patch_control hε).2, (past_patch_control hε).2, ?_⟩
  intro z hz
  have hz' : z ∈ ball 0 (4 * ε) := ball_subset_ball (by linarith) hz
  exact ⟨(hasFDerivAt_ambientCorrelation m hm (by norm_num) (by norm_num)
      boxes_separation boxes_pair_bound A B hz').differentiableAt,
    norm_ambientCorrelation_le m hm (by norm_num) (by norm_num)
      boxes_separation boxes_pair_bound A B hz',
    ambientCorrelation_upper m hm (by norm_num) (by norm_num)
      boxes_separation boxes_pair_bound A B hz,
    ambientCorrelation_lower m hm (by norm_num) (by norm_num)
      boxes_separation boxes_pair_bound A B hz⟩

#check localChart
#check localInverse_strictDerivative
assert_pure_kernel conjugate
assert_pure_kernel conjugate_zero
assert_pure_kernel conjugate_conjugate
assert_pure_kernel continuous_conjugate
assert_pure_kernel conjugate_ofReal
assert_pure_kernel complexChart_zero
assert_pure_kernel complexChart_conjugate
assert_pure_kernel contDiff_complexChart
assert_pure_kernel derivativeEquiv
assert_pure_kernel derivativeEquiv_coe
assert_pure_kernel chart_strictDerivative
assert_pure_kernel localChart
assert_pure_kernel localChart_apply
assert_pure_kernel zero_mem_source
assert_pure_kernel zero_mem_target
assert_pure_kernel localInverse
assert_pure_kernel localInverse_zero
assert_pure_kernel localInverse_left
assert_pure_kernel localInverse_right
assert_pure_kernel localInverse_contDiffAt
assert_pure_kernel localInverse_strictDerivative
assert_pure_kernel localInverse_conjugate_eventually
assert_pure_kernel realPart
assert_pure_kernel ofReal_realPart_of_conjugate
assert_pure_kernel inverse_neighborhood
assert_pure_kernel exists_inverse_radius
assert_pure_kernel ambientRadius
assert_pure_kernel ambientRadius_pos
assert_pure_kernel ambientRadius_le
assert_pure_kernel geometricInverse
assert_pure_kernel geometricInverse_spec
assert_pure_kernel ofRealSpace_injective
assert_pure_kernel norm_ofRealSpace
assert_pure_kernel norm_realPart_le
assert_pure_kernel norm_imagPart_le
assert_pure_kernel ambientCorrelation
assert_pure_kernel hasFDerivAt_ambientCorrelation
assert_pure_kernel norm_ambientCorrelation_le
assert_pure_kernel ambientCorrelation_real
assert_pure_kernel norm_slice_le
assert_pure_kernel slice_mem_ambient_ball
assert_pure_kernel eqOn_ball_of_real
assert_pure_kernel ambient_slice_eq_gluedSlice
assert_pure_kernel futureTimelike_ne_zero
assert_pure_kernel futureTimelike_smul
assert_pure_kernel norm_normalized
assert_pure_kernel slice_normalized_imag
assert_pure_kernel slice_normalized_negImag
assert_pure_kernel ambientCorrelation_upper
assert_pure_kernel ambientCorrelation_lower
assert_pure_kernel future_patch_control
assert_pure_kernel past_patch_control
assert_pure_kernel complexChart_not_injective
assert_pure_kernel local_pair_ambient_control
#print axioms local_pair_ambient_control
#print axioms complexChart_not_injective
#print axioms future_patch_control
#print axioms ambientCorrelation_upper
#print axioms ambientCorrelation_lower
#print axioms ambient_slice_eq_gluedSlice
#print axioms hasFDerivAt_ambientCorrelation
#print axioms ambientCorrelation_real
#print axioms localInverse_strictDerivative
#print axioms localInverse_conjugate_eventually
end PhysProof.FreeScalarLocalityAmbientExtension
