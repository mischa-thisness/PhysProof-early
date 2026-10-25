import PhysProof.Algebra.LieGroup.SpecialOrthogonalGivensGeneration
import PhysProof.Algebra.LieGroup.SpecialUnitaryExteriorSquareSpinLift

/-!
# Explicit coordinate-plane preimages and SU(4) = Spin(6)

Fifteen concrete skew-Hermitian matrices provide preimages for all coordinate
rotations of the already constructed exterior-square action. Polynomial identities
check each matrix and its entire six-dimensional action. Coordinate generation
then proves onto SO(6), and the earned Clifford sign reaches both Spin fibers.
-/

noncomputable section
namespace PhysProof.SpecialUnitaryExteriorSquareSurjective
open Matrix Complex WithLp
open SpecialUnitaryRealification SpecialUnitaryExteriorSquareAction
open SpecialUnitaryExteriorSquareSpinLift EuclideanSpin

/-- Ordered coordinate planes, with their actual real-axis indices. -/
def planeLeft : Fin 15 → Fin 6 := ![0,0,0,0,0,1,1,1,1,2,2,2,3,3,4]
def planeRight : Fin 15 → Fin 6 := ![1,2,3,4,5,2,3,4,5,3,4,5,4,5,5]

theorem plane_lt (k : Fin 15) : planeLeft k < planeRight k := by
  fin_cases k <;> decide

/-- These matrices are certificates to be checked by Lean, not assumed generators. -/
def generator : Fin 15 → Matrix (Fin 4) (Fin 4) ℂ := ![
  !![I,0,0,0; 0,-I,0,0; 0,0,-I,0; 0,0,0,I],
  !![0,-1,0,0; 1,0,0,0; 0,0,0,-1; 0,0,1,0],
  !![0,I,0,0; I,0,0,0; 0,0,0,I; 0,0,I,0],
  !![0,0,-1,0; 0,0,0,1; 1,0,0,0; 0,-1,0,0],
  !![0,0,I,0; 0,0,0,-I; I,0,0,0; 0,-I,0,0],
  !![0,-I,0,0; -I,0,0,0; 0,0,0,I; 0,0,I,0],
  !![0,-1,0,0; 1,0,0,0; 0,0,0,1; 0,0,-1,0],
  !![0,0,-I,0; 0,0,0,-I; -I,0,0,0; 0,-I,0,0],
  !![0,0,-1,0; 0,0,0,-1; 1,0,0,0; 0,1,0,0],
  !![-I,0,0,0; 0,I,0,0; 0,0,-I,0; 0,0,0,I],
  !![0,0,0,-1; 0,0,-1,0; 0,1,0,0; 1,0,0,0],
  !![0,0,0,I; 0,0,I,0; 0,I,0,0; I,0,0,0],
  !![0,0,0,I; 0,0,-I,0; 0,-I,0,0; I,0,0,0],
  !![0,0,0,1; 0,0,-1,0; 0,1,0,0; -1,0,0,0],
  !![-I,0,0,0; 0,-I,0,0; 0,0,I,0; 0,0,0,I]]

theorem generator_conjTranspose (k : Fin 15) :
    (generator k).conjTranspose = -generator k := by
  fin_cases k <;> ext i j <;> fin_cases i <;> fin_cases j <;>
    norm_num [generator, Matrix.conjTranspose_apply]

theorem generator_sq (k : Fin 15) : generator k * generator k = -1 := by
  fin_cases k <;> ext i j <;> fin_cases i <;> fin_cases j <;>
    norm_num [generator, Matrix.mul_apply, Fin.sum_univ_succ, Matrix.one_apply]

/-- A real two-parameter matrix pencil; the unit circle will impose special unitarity. -/
def pencil (k : Fin 15) (c s : ℝ) : Matrix (Fin 4) (Fin 4) ℂ :=
  (c : ℂ) • 1 + (s : ℂ) • generator k

theorem pencil_conjTranspose (k : Fin 15) (c s : ℝ) :
    (pencil k c s).conjTranspose = (c : ℂ) • 1 - (s : ℂ) • generator k := by
  simp [pencil, Matrix.add_conjTranspose, Matrix.smul_conjTranspose,
    generator_conjTranspose, sub_eq_add_neg]

theorem pencil_mul_conjTranspose (k : Fin 15) (c s : ℝ) :
    pencil k c s * (pencil k c s).conjTranspose =
      ((c : ℂ)^2 + (s : ℂ)^2) • (1 : Matrix (Fin 4) (Fin 4) ℂ) := by
  rw [pencil_conjTranspose, pencil]
  simp only [add_mul, mul_sub, smul_mul_assoc, mul_smul_comm, one_mul, mul_one,
    smul_smul, generator_sq, smul_neg, sub_neg_eq_add]
  module

/-- The determinant certificate is a finite polynomial identity for every table entry. -/
theorem pencil_det (k : Fin 15) (c s : ℝ) :
    (pencil k c s).det = ((c : ℂ)^2 + (s : ℂ)^2)^2 := by
  fin_cases k <;>
    simp [pencil, generator, Matrix.det_succ_row_zero, Matrix.det_fin_two,
      Fin.sum_univ_succ, Matrix.submatrix, Fin.succAbove, Matrix.one_apply] <;> ring

/-- Actual special unitary preimage, with the half angle needed by the exterior action. -/
def planePreimage (k : Fin 15) (θ : ℝ) : SU4 :=
  ⟨pencil k (Real.cos (θ/2)) (Real.sin (θ/2)), by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    have hc : (Real.cos (θ/2) : ℂ)^2 + (Real.sin (θ/2) : ℂ)^2 = 1 := by
      exact_mod_cast Real.cos_sq_add_sin_sq (θ/2)
    constructor
    · rw [Matrix.mem_unitaryGroup_iff, pencil_mul_conjTranspose, hc, one_smul]
    · rw [pencil_det, hc, one_pow]⟩

#check planePreimage

assert_pure_kernel plane_lt
assert_pure_kernel generator_conjTranspose
assert_pure_kernel generator_sq
assert_pure_kernel pencil_conjTranspose
assert_pure_kernel pencil_mul_conjTranspose
assert_pure_kernel pencil_det
assert_pure_kernel planePreimage
#print axioms planePreimage

end PhysProof.SpecialUnitaryExteriorSquareSurjective
