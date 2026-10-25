import PhysProof.Algebra.LieGroup.SpecialOrthogonalReflections
import Mathlib.RingTheory.Norm.Transitivity

/-!
# Faithful realification of the native special unitary group

The explicit real basis `1, I` in each complex coordinate identifies complex
Euclidean n-space with real Euclidean 2n-space. Conjugating the matrix action by
this isometry gives a continuous faithful homomorphism SU(n) → SO(2n).
The determinant calculation uses restriction of scalars, without a covering
lift or a hypothesis asserting that the image lies in the desired group.
-/

noncomputable section

-- The real scalar actions inherited through PiLp and complex inner products are
-- definitionally equal; allow elaboration to unfold their instance wrappers.
set_option backward.isDefEq.respectTransparency false

namespace PhysProof.SpecialUnitaryRealification

open Matrix
open scoped InnerProductSpace

abbrev SU (n : ℕ) := ↥(Matrix.specialUnitaryGroup (Fin n) ℂ)
abbrev CVec (n : ℕ) := EuclideanSpace ℂ (Fin n)
abbrev RVec (n : ℕ) := EuclideanSpace ℝ (Fin (n * 2))

local instance (n : ℕ) : IsScalarTower ℝ ℂ (CVec n) where
  smul_assoc a b z := by ext i; exact smul_assoc a b (z i)

local instance (n : ℕ) : SMulCommClass ℂ ℝ (CVec n) where
  smul_comm a b z := by ext i; exact smul_comm a b (z i)

local instance (n : ℕ) : LinearMap.CompatibleSMul (CVec n) (CVec n) ℝ ℂ where
  map_smul f c x := by
    rw [← smul_one_smul ℂ c x, map_smul, smul_one_smul]

/-- Coordinate `i` contributes its real part followed by its imaginary part. -/
def coordinateIndex (n : ℕ) : (Σ _ : Fin n, Fin 2) ≃ Fin (n * 2) :=
  (Equiv.sigmaEquivProd (Fin n) (Fin 2)).trans finProdFinEquiv

/-- The real orthonormal coordinates are explicitly the pairs `(re zᵢ, im zᵢ)`. -/
def realCoordinates (n : ℕ) : CVec n ≃ₗᵢ[ℝ] RVec n :=
  ((Pi.orthonormalBasis fun _ : Fin n => Complex.orthonormalBasisOneI).reindex
    (coordinateIndex n)).repr

@[simp] theorem realCoordinates_apply (n : ℕ) (z : CVec n) (i : Fin n) (j : Fin 2) :
    realCoordinates n z (coordinateIndex n ⟨i, j⟩) = ![(z i).re, (z i).im] j := by
  simp only [realCoordinates, OrthonormalBasis.repr_reindex, Equiv.symm_apply_apply]
  rfl

/-- Realification of every complex matrix, before imposing the unitary equations. -/
def realMatrix (n : ℕ) : Matrix (Fin n) (Fin n) ℂ →ₗ[ℝ]
    Matrix (Fin (n * 2)) (Fin (n * 2)) ℝ :=
  (Matrix.toEuclideanLin.symm.toLinearMap).comp
    ((realCoordinates n).toLinearEquiv.conj.toLinearMap.comp
      ((LinearMap.restrictScalarsₗ (S := ℂ) (M := CVec n) (N := CVec n)
        (R := ℝ) (R₁ := ℝ)).comp
        ((Matrix.toEuclideanLin : Matrix (Fin n) (Fin n) ℂ ≃ₗ[ℂ]
          (CVec n →ₗ[ℂ] CVec n)).restrictScalars ℝ).toLinearMap))

theorem realMatrix_apply (n : ℕ) (A : Matrix (Fin n) (Fin n) ℂ) (v : RVec n) :
    (realMatrix n A).toEuclideanLin v =
      realCoordinates n (A.toEuclideanLin ((realCoordinates n).symm v)) := by
  change (Matrix.toEuclideanLin (Matrix.toEuclideanLin.symm _)) v = _
  rw [LinearEquiv.apply_symm_apply]
  rfl

/-- The real and complex matrix actions intertwine on every vector. -/
theorem realMatrix_action (n : ℕ) (A : Matrix (Fin n) (Fin n) ℂ) (z : CVec n) :
    (realMatrix n A).toEuclideanLin (realCoordinates n z) =
      realCoordinates n (A.toEuclideanLin z) := by
  rw [realMatrix_apply, LinearIsometryEquiv.symm_apply_apply]

@[simp] theorem realMatrix_one (n : ℕ) : realMatrix n 1 = 1 := by
  apply Matrix.toEuclideanLin.injective
  apply LinearMap.ext
  intro v
  rw [realMatrix_apply, Matrix.toLpLin_one, Matrix.toLpLin_one]
  exact (realCoordinates n).apply_symm_apply v

theorem realMatrix_mul (n : ℕ) (A B : Matrix (Fin n) (Fin n) ℂ) :
    realMatrix n (A * B) = realMatrix n A * realMatrix n B := by
  apply Matrix.toEuclideanLin.injective
  apply LinearMap.ext
  intro v
  rw [Matrix.toLpLin_mul_same]
  change (realMatrix n (A * B)).toEuclideanLin v =
    (realMatrix n A).toEuclideanLin ((realMatrix n B).toEuclideanLin v)
  rw [realMatrix_apply, realMatrix_apply, realMatrix_apply,
    LinearIsometryEquiv.symm_apply_apply, Matrix.toLpLin_mul_same]
  rfl

theorem realMatrix_injective (n : ℕ) : Function.Injective (realMatrix n) := by
  intro A B h
  apply Matrix.toEuclideanLin.injective
  apply LinearMap.ext
  intro z
  apply (realCoordinates n).injective
  simpa only [realMatrix_action] using
    congrArg (fun M : Matrix (Fin (n * 2)) (Fin (n * 2)) ℝ =>
      M.toEuclideanLin (realCoordinates n z)) h

/-- The real determinant is the algebra norm of the original complex determinant. -/
theorem realMatrix_det (n : ℕ) (A : Matrix (Fin n) (Fin n) ℂ) :
    (realMatrix n A).det = Algebra.norm ℝ A.det := by
  have h : (realMatrix n A).toEuclideanLin =
      (realCoordinates n).toLinearEquiv.toLinearMap ∘ₗ
        A.toEuclideanLin.restrictScalars ℝ ∘ₗ
          (realCoordinates n).toLinearEquiv.symm.toLinearMap := by
    apply LinearMap.ext
    intro v
    exact realMatrix_apply n A v
  rw [← LinearMap.det_toLpLin 2 (realMatrix n A)]
  change LinearMap.det (realMatrix n A).toEuclideanLin = _
  rw [h, LinearMap.det_conj, LinearMap.det_restrictScalars, LinearMap.det_toLpLin]

/-- A native special unitary matrix acts isometrically on complex Euclidean space. -/
def complexIsometry {n : ℕ} (U : SU n) : CVec n ≃ₗᵢ[ℂ] CVec n := by
  have hu : U.val * U.val.conjTranspose = 1 :=
    Matrix.mem_unitaryGroup_iff.mp (Matrix.specialUnitaryGroup_le_unitaryGroup U.prop)
  let e : CVec n ≃ₗ[ℂ] CVec n :=
    { U.val.toEuclideanLin with
      invFun := U.val.conjTranspose.toEuclideanLin
      left_inv := by
        intro x
        change (U.val.conjTranspose.toEuclideanLin ∘ₗ U.val.toEuclideanLin) x = x
        rw [← Matrix.toLpLin_mul_same, mul_eq_one_comm.mp hu, Matrix.toLpLin_one]
        rfl
      right_inv := by
        intro x
        change (U.val.toEuclideanLin ∘ₗ U.val.conjTranspose.toEuclideanLin) x = x
        rw [← Matrix.toLpLin_mul_same, hu, Matrix.toLpLin_one]
        rfl }
  refine e.isometryOfInner ?_
  intro x y
  change inner ℂ (U.val.toEuclideanLin x) (U.val.toEuclideanLin y) = inner ℂ x y
  rw [← LinearMap.adjoint_inner_right]
  erw [← Matrix.toEuclideanLin_conjTranspose_eq_adjoint U.val]
  change inner ℂ x ((U.val.conjTranspose.toEuclideanLin ∘ₗ U.val.toEuclideanLin) y) = _
  rw [← Matrix.toLpLin_mul_same, mul_eq_one_comm.mp hu, Matrix.toLpLin_one]
  rfl

/-- The same isometry in the explicit real coordinate system. -/
def realIsometry {n : ℕ} (U : SU n) : RVec n ≃ₗᵢ[ℝ] RVec n :=
  let e : CVec n ≃ₗᵢ[ℝ] CVec n :=
    { (complexIsometry U).toLinearEquiv.restrictScalars ℝ with
      norm_map' := (complexIsometry U).norm_map }
  ((realCoordinates n).symm.trans e).trans (realCoordinates n)

theorem realMatrix_orthogonal {n : ℕ} (U : SU n) :
    realMatrix n U.val * (realMatrix n U.val).transpose = 1 :=
  SpecialOrthogonalReflections.matrixHom_orthogonal (realIsometry U)

/-- The faithful realification homomorphism on the actual native SU(n) carrier. -/
def realification (n : ℕ) : SU n →* SpecialOrthogonalGroup (n * 2) where
  toFun U := ⟨realMatrix n U.val, realMatrix_orthogonal U, by
    rw [realMatrix_det, show U.val.det = 1 from U.prop.2, map_one]⟩
  map_one' := Subtype.ext (realMatrix_one n)
  map_mul' U V := Subtype.ext (realMatrix_mul n U.val V.val)

theorem realification_action {n : ℕ} (U : SU n) (z : CVec n) :
    (realification n U).val.toEuclideanLin (realCoordinates n z) =
      realCoordinates n (U.val.toEuclideanLin z) :=
  realMatrix_action n U.val z

theorem realification_injective (n : ℕ) : Function.Injective (realification n) := by
  intro U V h
  exact Subtype.ext (realMatrix_injective n (congrArg Subtype.val h))

/-- Continuity uses the given matrix subspace topologies. -/
theorem continuous_realification (n : ℕ) : Continuous (realification n) :=
  ((realMatrix n).continuous_of_finiteDimensional.comp continuous_subtype_val).subtype_mk _

/-- Rank zero has the unique empty matrix, and its image is identity. -/
theorem realification_zero_control (U : SU 0) : U = 1 ∧ realification 0 U = 1 := by
  have hu : U = 1 := by
    apply Subtype.ext
    ext i
    exact Fin.elim0 i
  exact ⟨hu, hu ▸ (realification 0).map_one⟩

/-- The determinant-one condition makes SU(1) a singleton. -/
theorem realification_one_control (U : SU 1) : U = 1 ∧ realification 1 U = 1 := by
  have hu : U = 1 := by
    apply Subtype.ext
    ext i j
    fin_cases i
    fin_cases j
    have hd : U.val.det = 1 := U.prop.2
    simpa only [Matrix.det_fin_one, Matrix.one_apply_eq] using hd
  exact ⟨hu, hu ▸ (realification 1).map_one⟩

/-- A genuine SU(5) phase rotation in the first two complex coordinates. -/
def su5Phase : SU 5 := ⟨Matrix.diagonal ![Complex.I, -Complex.I, 1, 1, 1], by
  apply Matrix.mem_specialUnitaryGroup_iff.mpr
  constructor
  · apply Matrix.mem_unitaryGroup_iff.mpr
    rw [Matrix.star_eq_conjTranspose, Matrix.diagonal_conjTranspose,
      Matrix.diagonal_mul_diagonal]
    ext i j
    fin_cases i <;> fin_cases j <;> norm_num
  · norm_num [Matrix.det_diagonal, Fin.prod_univ_succ]⟩

theorem su5Phase_complex_action (z : ℂ) :
    su5Phase.val.toEuclideanLin (EuclideanSpace.single 0 z) =
      EuclideanSpace.single 0 (Complex.I * z) := by
  change WithLp.toLp 2
    (Matrix.diagonal ![Complex.I, -Complex.I, 1, 1, 1] *ᵥ Pi.single 0 z) = _
  rw [Matrix.diagonal_mulVec_single]
  rfl

/-- This image rotates the first real axis into its imaginary partner. -/
theorem su5Phase_real_action :
    (realification 5 su5Phase).val.toEuclideanLin
        (realCoordinates 5 (EuclideanSpace.single 0 1)) =
      realCoordinates 5 (EuclideanSpace.single 0 Complex.I) := by
  rw [realification_action, su5Phase_complex_action, mul_one]

theorem su5Phase_nonidentity : realification 5 su5Phase ≠ 1 := by
  intro h
  have hu : su5Phase = 1 := realification_injective 5 (h.trans (map_one _).symm)
  have hi := congrArg (fun U : SU 5 => (U.val 0 0).im) hu
  norm_num [su5Phase] at hi

/-- Squaring the phase gives the paired-sign half-turn in SU(5). -/
def su5HalfTurn : SU 5 := su5Phase ^ 2

theorem su5HalfTurn_matrix :
    su5HalfTurn.val = Matrix.diagonal ![-1, -1, 1, 1, 1] := by
  simp only [su5HalfTurn, pow_two]
  change (su5Phase * su5Phase).val = _
  change Matrix.diagonal _ * Matrix.diagonal _ = _
  rw [Matrix.diagonal_mul_diagonal]
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num

theorem su5HalfTurn_real_action :
    (realification 5 su5HalfTurn).val.toEuclideanLin
        (realCoordinates 5 (EuclideanSpace.single 0 1)) =
      realCoordinates 5 (EuclideanSpace.single 0 (-1)) := by
  rw [realification_action, su5HalfTurn_matrix]
  congr 1
  change WithLp.toLp 2
    (Matrix.diagonal ![-1, -1, 1, 1, 1] *ᵥ Pi.single 0 (1 : ℂ)) = _
  rw [Matrix.diagonal_mulVec_single]
  simp only [Matrix.cons_val_zero, mul_one]
  rfl

theorem su5HalfTurn_nonidentity : realification 5 su5HalfTurn ≠ 1 := by
  intro h
  have hu : su5HalfTurn = 1 := realification_injective 5 (h.trans (map_one _).symm)
  have hi := congrArg (fun U : SU 5 => (U.val 0 0).re) hu
  norm_num [su5HalfTurn_matrix] at hi

example (z : CVec 5) :
    realCoordinates 5 z (coordinateIndex 5 ⟨0, 0⟩) = (z 0).re :=
  realCoordinates_apply 5 z 0 0

example (z : CVec 5) :
    realCoordinates 5 z (coordinateIndex 5 ⟨0, 1⟩) = (z 0).im :=
  realCoordinates_apply 5 z 0 1

#check realCoordinates
#check realification
#check realification_action

assert_pure_kernel realCoordinates
assert_pure_kernel realCoordinates_apply
assert_pure_kernel realMatrix_det
assert_pure_kernel realification
assert_pure_kernel realification_action
assert_pure_kernel realification_injective
assert_pure_kernel continuous_realification
assert_pure_kernel realification_zero_control
assert_pure_kernel realification_one_control
assert_pure_kernel su5Phase
assert_pure_kernel su5Phase_complex_action
assert_pure_kernel su5Phase_real_action
assert_pure_kernel su5Phase_nonidentity
assert_pure_kernel su5HalfTurn_matrix
assert_pure_kernel su5HalfTurn_real_action
assert_pure_kernel su5HalfTurn_nonidentity

#print axioms realMatrix_det
#print axioms realification
#print axioms realification_injective
#print axioms continuous_realification
#print axioms su5Phase_nonidentity
#print axioms su5HalfTurn_real_action

end PhysProof.SpecialUnitaryRealification
