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
def conjugate (z : ComplexSpacetime) : ComplexSpacetime := fun i => conj (z i)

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
    Complex.sin_conj, map_mul]

theorem contDiff_complexChart (a : ℝ) : ContDiff ℂ 1 (complexChart a) := by
  apply contDiff_sum
  intro i _
  exact ((((contDiff_apply i).const_mul (2 * Real.pi)).csin.const_mul (a : ℂ)).smul
    contDiff_const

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
#print axioms localInverse_strictDerivative
end PhysProof.FreeScalarLocalityAmbientExtension
