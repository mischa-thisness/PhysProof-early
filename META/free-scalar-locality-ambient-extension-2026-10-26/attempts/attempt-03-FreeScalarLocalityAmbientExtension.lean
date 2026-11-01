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
    ← Complex.sin_conj, map_mul]

theorem contDiff_complexChart (a : ℝ) : ContDiff ℂ 1 (complexChart a) := by
  apply ContDiff.sum
  intro i _
  have h : ContDiff ℂ 1 (fun z : ComplexSpacetime =>
      (a : ℂ) * Complex.sin (2 * Real.pi * z i)) :=
    ((contDiff_apply i).const_mul (2 * Real.pi)).csin.const_mul (a : ℂ)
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
#print axioms localInverse_strictDerivative
#print axioms localInverse_conjugate_eventually
end PhysProof.FreeScalarLocalityAmbientExtension
