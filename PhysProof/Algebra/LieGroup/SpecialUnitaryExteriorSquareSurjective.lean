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

theorem pencil_apply (k : Fin 15) (c s : ℝ) (i j : Fin 4) :
    pencil k c s i j = (c : ℂ) * (if i = j then 1 else 0) +
      (s : ℂ) * generator k i j := rfl

theorem pencil_conjTranspose (k : Fin 15) (c s : ℝ) :
    (pencil k c s).conjTranspose = (c : ℂ) • 1 - (s : ℂ) • generator k := by
  rw [pencil, Matrix.conjTranspose_add, Matrix.conjTranspose_smul,
    Matrix.conjTranspose_smul, generator_conjTranspose]
  simp [sub_eq_add_neg]

theorem pencil_mul_conjTranspose (k : Fin 15) (c s : ℝ) :
    pencil k c s * (pencil k c s).conjTranspose =
      ((c : ℂ)^2 + (s : ℂ)^2) • (1 : Matrix (Fin 4) (Fin 4) ℂ) := by
  rw [pencil_conjTranspose, pencil]
  simp only [add_mul, mul_sub, smul_mul_assoc, mul_smul_comm, one_mul, mul_one,
    generator_sq, smul_neg]
  module

set_option maxHeartbeats 4000000 in
-- Fifteen fixed 4-by-4 determinant polynomial certificates exceed the default elaboration budget.
/-- The determinant certificate is a finite polynomial identity for every table entry. -/
theorem pencil_det (k : Fin 15) (c s : ℝ) :
    (pencil k c s).det = ((c : ℂ)^2 + (s : ℂ)^2)^2 := by
  fin_cases k <;> apply Complex.ext <;>
    simp [pencil_apply, generator, Matrix.det_succ_row_zero,
      Fin.sum_univ_succ, Matrix.submatrix, Fin.succAbove, pow_two,
      Complex.mul_re, Complex.mul_im, Complex.neg_re, Complex.neg_im] <;>
    ring_nf <;> norm_num <;> ring

/-- Polynomial rotation before restricting the two parameters to the unit circle. -/
def polynomialRotation (k : Fin 15) (c s : ℝ) (x : Fin 6 → ℝ) : Fin 6 → ℝ :=
  fun i => if i = planeLeft k then (c^2-s^2) * x i - (2*c*s) * x (planeRight k)
    else if i = planeRight k then (2*c*s) * x (planeLeft k) + (c^2-s^2) * x i
    else (c^2+s^2) * x i

section FixedPlaneCertificates
-- Each fixed plane checks its six coordinate polynomials separately. The scoped finite
-- budget is per declaration; the assembled public theorem retains all fifteen planes.
set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_0 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 0 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 0 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_1 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 1 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 1 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_2 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 2 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 2 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_3 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 3 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 3 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_4 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 4 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 4 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_5 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 5 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 5 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_6 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 6 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 6 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_7 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 7 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 7 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_8 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 8 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 8 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_9 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 9 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 9 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_10 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 10 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 10 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_11 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 11 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 11 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_12 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 12 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 12 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_13 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 13 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 13 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf <;> simp

set_option maxHeartbeats 1000000 in
-- Six explicit real-coordinate polynomial certificates require a bounded local budget.
private theorem pencil_full_action_14 (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil 14 c s)).toEuclideanLin (embed z)))) =
    polynomialRotation 14 c s (ofLp (realCoordinates 3 z)) := by
  rw [realCoordinates_six, realCoordinates_six]
  ext i
  fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, pencil_apply, generator, extract,
      embed, compound, lowerIndex, upperIndex, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;>
    ring_nf

end FixedPlaneCertificates

/-- Every coordinate of every explicit pencil has the stated polynomial action. -/
theorem pencil_full_action (k : Fin 15) (c s : ℝ) (z : MixedSpace) :
    ofLp (realCoordinates 3 (extract
      ((compound (pencil k c s)).toEuclideanLin (embed z)))) =
    polynomialRotation k c s (ofLp (realCoordinates 3 z)) := by
  fin_cases k
  · exact pencil_full_action_0 c s z
  · exact pencil_full_action_1 c s z
  · exact pencil_full_action_2 c s z
  · exact pencil_full_action_3 c s z
  · exact pencil_full_action_4 c s z
  · exact pencil_full_action_5 c s z
  · exact pencil_full_action_6 c s z
  · exact pencil_full_action_7 c s z
  · exact pencil_full_action_8 c s z
  · exact pencil_full_action_9 c s z
  · exact pencil_full_action_10 c s z
  · exact pencil_full_action_11 c s z
  · exact pencil_full_action_12 c s z
  · exact pencil_full_action_13 c s z
  · exact pencil_full_action_14 c s z

/-- Actual special unitary preimage, with the half angle needed by the exterior action. -/
def planePreimage (k : Fin 15) (θ : ℝ) : SU4 :=
  ⟨pencil k (Real.cos (θ/2)) (Real.sin (θ/2)), by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    have hc : (Real.cos (θ/2) : ℂ)^2 + (Real.sin (θ/2) : ℂ)^2 = 1 := by
      exact_mod_cast Real.cos_sq_add_sin_sq (θ/2)
    constructor
    · rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose,
        pencil_mul_conjTranspose, hc, one_smul]
    · rw [pencil_det, hc, one_pow]⟩

/-- The half-angle polynomial action is exactly the specified Givens rotation. -/
theorem polynomialRotation_halfAngle (k : Fin 15) (θ : ℝ) (x : Fin 6 → ℝ) :
    polynomialRotation k (Real.cos (θ/2)) (Real.sin (θ/2)) x =
      givensRotation (planeLeft k) (planeRight k) θ *ᵥ x := by
  have hc : Real.cos θ = (Real.cos (θ/2))^2 - (Real.sin (θ/2))^2 := by
    calc
      Real.cos θ = Real.cos (2 * (θ/2)) := by congr 1; ring
      _ = (Real.cos (θ/2))^2 - (Real.sin (θ/2))^2 := Real.cos_two_mul' (θ/2)
  have hs : Real.sin θ = 2 * Real.cos (θ/2) * Real.sin (θ/2) := by
    calc
      Real.sin θ = Real.sin (2 * (θ/2)) := by congr 1; ring
      _ = 2 * Real.cos (θ/2) * Real.sin (θ/2) := by rw [Real.sin_two_mul]; ring
  have h1 := Real.cos_sq_add_sin_sq (θ/2)
  fin_cases k <;> ext i <;> fin_cases i <;>
    simp [polynomialRotation, planeLeft, planeRight, givensRotation,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, hc, hs, h1, sub_eq_add_neg]

/-- Every coordinate-plane preimage has the complete prescribed six-axis action. -/
theorem planePreimage_full_action (k : Fin 15) (θ : ℝ) (z : MixedSpace) :
    (exteriorSquareAction (planePreimage k θ)).val *ᵥ ofLp (realCoordinates 3 z) =
      givensRotation (planeLeft k) (planeRight k) θ *ᵥ ofLp (realCoordinates 3 z) := by
  rw [exteriorSquareAction_coordinates]
  change ofLp (realCoordinates 3 (extract
    ((compound (pencil k (Real.cos (θ/2)) (Real.sin (θ/2)))).toEuclideanLin (embed z)))) = _
  rw [pencil_full_action, polynomialRotation_halfAngle]

/-- Equality of the actual SO matrices follows from equality on all six-dimensional vectors. -/
theorem exteriorSquareAction_planePreimage (k : Fin 15) (θ : ℝ) :
    exteriorSquareAction (planePreimage k θ) =
      givensRotationSO (planeLeft k) (planeRight k) (ne_of_lt (plane_lt k)) θ := by
  apply Subtype.ext
  apply Matrix.ext_iff_mulVec.mpr
  intro x
  let z := (realCoordinates 3).symm (toLp 2 x)
  have hx : ofLp (realCoordinates 3 z) = x :=
    congrArg ofLp ((realCoordinates 3).apply_symm_apply (toLp 2 x))
  rw [← hx]
  exact planePreimage_full_action k θ z

/-- The finite table covers every pair of distinct coordinate axes. -/
theorem exists_plane (p q : Fin 6) (hpq : p ≠ q) :
    ∃ k : Fin 15, (p = planeLeft k ∧ q = planeRight k) ∨
      (q = planeLeft k ∧ p = planeRight k) := by
  fin_cases p <;> fin_cases q <;> first | exact False.elim (hpq rfl) | decide

/-- Reversing the order of a coordinate plane reverses its angle. -/
theorem givens_swap {n : ℕ} (p q : Fin n) (hpq : p ≠ q) (θ : ℝ) :
    givensRotationSO p q hpq θ = givensRotationSO q p hpq.symm (-θ) := by
  apply Subtype.ext
  ext i j
  simp only [givensRotationSO, givensRotation, Real.cos_neg, Real.sin_neg, neg_neg]
  split_ifs <;> simp_all

/-- Every actual SO(6) matrix has a preimage under the existing exterior-square map. -/
theorem exteriorSquareAction_surjective : Function.Surjective exteriorSquareAction := by
  apply MonoidHom.range_eq_top.mp
  apply SpecialOrthogonalGivensGeneration.eq_top_of_givens_mem
  intro p q hpq θ
  obtain ⟨k, h | h⟩ := exists_plane p q hpq
  · rcases h with ⟨rfl, rfl⟩
    exact ⟨planePreimage k θ, exteriorSquareAction_planePreimage k θ⟩
  · rcases h with ⟨rfl, rfl⟩
    rw [givens_swap]
    exact ⟨planePreimage k (-θ), exteriorSquareAction_planePreimage k (-θ)⟩

/-- Onto SO and the independently computed Clifford sign reach both lifts in every fiber. -/
theorem exteriorSpinLift_surjective : Function.Surjective exteriorSpinLift := by
  intro g
  obtain ⟨U, hU⟩ := exteriorSquareAction_surjective (toSpecialOrthogonal 6 g)
  have hf : g ∈ (toSpecialOrthogonal 6) ⁻¹' {toSpecialOrthogonal 6 (exteriorSpinLift U)} := by
    change toSpecialOrthogonal 6 g = _
    rw [exteriorSpinLift_projection, hU]
  rw [toSpecialOrthogonal_fiber_set (0 : Fin 6)] at hf
  rcases hf with h | h
  · exact ⟨U, h.symm⟩
  · refine ⟨U * negativeIdentity, ?_⟩
    rw [map_mul, exteriorSpinLift_negativeIdentity]
    exact h.symm

/-- The group identification uses precisely the existing faithful pointed lift. -/
def exteriorSpinEquiv : SU4 ≃* Spin 6 :=
  MulEquiv.ofBijective exteriorSpinLift
    ⟨exteriorSpinLift_injective, exteriorSpinLift_surjective⟩

@[simp] theorem exteriorSpinEquiv_apply (U : SU4) :
    exteriorSpinEquiv U = exteriorSpinLift U := rfl

/-- Compactness of native SU(4) makes the same map a homeomorphism. -/
def exteriorSpinHomeomorph : SU4 ≃ₜ Spin 6 := by
  letI : CompactSpace SU4 := (SpecialUnitaryGroup.nativeHomeomorph 4).compactSpace
  exact Continuous.homeoOfEquivCompactToT2 (f := exteriorSpinEquiv.toEquiv)
    continuous_exteriorSpinLift

@[simp] theorem exteriorSpinHomeomorph_apply (U : SU4) :
    exteriorSpinHomeomorph U = exteriorSpinLift U := rfl

theorem exteriorSpinHomeomorph_mul (U V : SU4) :
    exteriorSpinHomeomorph (U * V) = exteriorSpinHomeomorph U * exteriorSpinHomeomorph V :=
  exteriorSpinLift.map_mul U V

@[simp] theorem planePreimage_zero (k : Fin 15) : planePreimage k 0 = 1 := by
  apply Subtype.ext
  simp [planePreimage, pencil]

/-- One full vector turn gives the nonidentity source and Clifford signs. -/
theorem full_turn_control (k : Fin 15) :
    planePreimage k (2 * Real.pi) = negativeIdentity ∧
      exteriorSpinEquiv (planePreimage k (2 * Real.pi)) = minusOne (0 : Fin 6) := by
  have h : planePreimage k (2 * Real.pi) = negativeIdentity := by
    apply Subtype.ext
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [planePreimage, pencil, negativeIdentity, Matrix.diagonal_apply,
        Matrix.one_apply, Matrix.smul_apply, smul_eq_mul]
  exact ⟨h, by rw [h, exteriorSpinEquiv_apply, exteriorSpinLift_negativeIdentity]⟩

/-- A quarter vector turn is not the identity, witnessed on the actual two plane axes. -/
theorem quarter_turn_control (k : Fin 15) : planePreimage k (Real.pi / 2) ≠ 1 := by
  intro h
  have he := exteriorSquareAction_planePreimage k (Real.pi / 2)
  rw [h, map_one] at he
  have hv := congrArg (fun A : SpecialOrthogonalGroup 6 => A.val (planeRight k) (planeLeft k)) he
  change (1 : Matrix (Fin 6) (Fin 6) ℝ) (planeRight k) (planeLeft k) = _ at hv
  have hn := ne_of_lt (plane_lt k)
  norm_num [givensRotationSO, givensRotation, hn, hn.symm] at hv

/-- The equivalence still distinguishes the central matrix quarter-turn and Clifford sign. -/
theorem central_sign_controls :
    exteriorSpinEquiv negativeIdentity = minusOne (0 : Fin 6) ∧
      exteriorSpinEquiv negativeIdentity ≠ 1 ∧
      (toSpecialOrthogonal 6 (exteriorSpinEquiv quarterIdentity)).val = -1 := by
  exact ⟨exteriorSpinLift_negativeIdentity, negative_sign_control.2.2,
    SpecialUnitaryExteriorSquareSpinLift.quarterIdentity_control.1⟩

/-- A single orientation-reversing reflection is excluded from the SO target. -/
theorem single_reflection_excluded (v : SpecialOrthogonalReflections.Vec 6) (hv : v ≠ 0) :
    ¬ ∃ A : SpecialOrthogonalGroup 6, A.val = SpecialOrthogonalReflections.reflectionMatrix v :=
  SpecialOrthogonalReflections.reflectionMatrix_not_specialOrthogonal hv

example : exteriorSpinEquiv.symm (exteriorSpinEquiv negativeIdentity) = negativeIdentity :=
  exteriorSpinEquiv.symm_apply_apply _
example (g : Spin 6) : exteriorSpinEquiv (exteriorSpinEquiv.symm g) = g :=
  exteriorSpinEquiv.apply_symm_apply g

#check planePreimage
#check exteriorSpinEquiv
#check exteriorSpinHomeomorph

assert_pure_kernel planeLeft
assert_pure_kernel planeRight
assert_pure_kernel plane_lt
assert_pure_kernel generator
assert_pure_kernel generator_conjTranspose
assert_pure_kernel generator_sq
assert_pure_kernel pencil
assert_pure_kernel pencil_apply
assert_pure_kernel pencil_conjTranspose
assert_pure_kernel pencil_mul_conjTranspose
assert_pure_kernel pencil_det
assert_pure_kernel polynomialRotation
assert_pure_kernel pencil_full_action
assert_pure_kernel planePreimage
assert_pure_kernel polynomialRotation_halfAngle
assert_pure_kernel planePreimage_full_action
assert_pure_kernel exteriorSquareAction_planePreimage
assert_pure_kernel exists_plane
assert_pure_kernel givens_swap
assert_pure_kernel exteriorSquareAction_surjective
assert_pure_kernel exteriorSpinLift_surjective
assert_pure_kernel exteriorSpinEquiv
assert_pure_kernel exteriorSpinEquiv_apply
assert_pure_kernel exteriorSpinHomeomorph
assert_pure_kernel exteriorSpinHomeomorph_apply
assert_pure_kernel exteriorSpinHomeomorph_mul
assert_pure_kernel planePreimage_zero
assert_pure_kernel full_turn_control
assert_pure_kernel quarter_turn_control
assert_pure_kernel central_sign_controls
assert_pure_kernel single_reflection_excluded
#print axioms pencil_full_action
#print axioms exteriorSquareAction_planePreimage
#print axioms exteriorSquareAction_surjective
#print axioms exteriorSpinLift_surjective
#print axioms exteriorSpinEquiv
#print axioms exteriorSpinHomeomorph
#print axioms full_turn_control
#print axioms single_reflection_excluded

end PhysProof.SpecialUnitaryExteriorSquareSurjective
