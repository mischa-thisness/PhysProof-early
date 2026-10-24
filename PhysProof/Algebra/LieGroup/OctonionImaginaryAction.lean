import PhysProof.Algebra.LieGroup.OctonionAutomorphismGeneration
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Topology.Connected.TotallyDisconnected

/-!
# Fixed imaginary vectors of concrete octonion automorphisms

The seven imaginary coordinates carry the Euclidean quadratic norm, distinct
from the ambient maximum norm on the pair of quaternions. Real-part and norm
preservation give an orthogonal action. Connectedness of the actual automorphism
group makes its determinant one. The odd-dimensional determinant identity then
supplies a fixed unit imaginary octonion, which can be normalized to I by an
actual automorphism. No G₂ property instance or invariant quaternion subalgebra
is assumed here.
-/

noncomputable section
open scoped Quaternion Matrix

namespace PhysProof.Octonion

abbrev ImaginaryCoordinates := EuclideanSpace ℝ (Fin 7)

/-- Insert seven Euclidean coordinates as a purely imaginary octonion. -/
def imaginaryEmbed : ImaginaryCoordinates →ₗ[ℝ] Space where
  toFun v := (⟨0, v 0, v 1, v 2⟩, ⟨v 3, v 4, v 5, v 6⟩)
  map_add' v w := by ext <;> simp
  map_smul' r v := by ext <;> simp

/-- Forget the real coordinate of an octonion. -/
def imaginaryProject : Space →ₗ[ℝ] ImaginaryCoordinates where
  toFun x := WithLp.toLp 2 ![x.1.imI, x.1.imJ, x.1.imK,
    x.2.re, x.2.imI, x.2.imJ, x.2.imK]
  map_add' x y := by ext i; fin_cases i <;> simp
  map_smul' r x := by ext i; fin_cases i <;> simp

@[simp] theorem imaginaryEmbed_re (v : ImaginaryCoordinates) :
    (imaginaryEmbed v).1.re = 0 := rfl

@[simp] theorem imaginaryProject_embed (v : ImaginaryCoordinates) :
    imaginaryProject (imaginaryEmbed v) = v := by
  ext i
  fin_cases i <;> rfl

theorem imaginaryEmbed_project (x : Space) (hx : x.1.re = 0) :
    imaginaryEmbed (imaginaryProject x) = x := by
  ext <;> simp [imaginaryEmbed, imaginaryProject, hx]

theorem normSq_imaginaryEmbed (v : ImaginaryCoordinates) :
    normSq (imaginaryEmbed v) = ‖v‖ ^ 2 := by
  rw [EuclideanSpace.real_norm_sq_eq]
  simp [imaginaryEmbed, normSq, Quaternion.normSq_def', Fin.sum_univ_succ]
  ring

theorem imaginaryProject_norm_sq (x : Space) (hx : x.1.re = 0) :
    ‖imaginaryProject x‖ ^ 2 = normSq x := by
  rw [← normSq_imaginaryEmbed, imaginaryEmbed_project x hx]

/-- The actual automorphism action restricted to the imaginary coordinates. -/
def imaginaryLinearEquiv (g : Aut) : ImaginaryCoordinates ≃ₗ[ℝ] ImaginaryCoordinates where
  toFun v := imaginaryProject (equiv g (imaginaryEmbed v))
  invFun v := imaginaryProject (equiv g⁻¹ (imaginaryEmbed v))
  left_inv v := by
    change imaginaryProject (equiv g⁻¹
      (imaginaryEmbed (imaginaryProject (equiv g (imaginaryEmbed v))))) = v
    rw [imaginaryEmbed_project _ (by simp), equiv_inv_apply, imaginaryProject_embed]
  right_inv v := by
    change imaginaryProject (equiv g
      (imaginaryEmbed (imaginaryProject (equiv g⁻¹ (imaginaryEmbed v))))) = v
    rw [imaginaryEmbed_project _ (by simp), ← equiv_mul_apply, mul_inv_cancel]
    exact imaginaryProject_embed v
  map_add' v w := by simp
  map_smul' r v := by simp

/-- Norm preservation produces a genuine Euclidean isometry in dimension seven. -/
def imaginaryAction (g : Aut) : ImaginaryCoordinates ≃ₗᵢ[ℝ] ImaginaryCoordinates where
  toLinearEquiv := imaginaryLinearEquiv g
  norm_map' v := by
    apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
    change ‖imaginaryProject (equiv g (imaginaryEmbed v))‖ ^ 2 = ‖v‖ ^ 2
    rw [imaginaryProject_norm_sq _ (by simp), equiv_normSq, normSq_imaginaryEmbed]

@[simp] theorem imaginaryAction_apply (g : Aut) (v : ImaginaryCoordinates) :
    imaginaryAction g v = imaginaryProject (equiv g (imaginaryEmbed v)) := rfl

theorem imaginaryEmbed_action (g : Aut) (v : ImaginaryCoordinates) :
    imaginaryEmbed (imaginaryAction g v) = equiv g (imaginaryEmbed v) :=
  imaginaryEmbed_project _ (by simp)

@[simp] theorem imaginaryAction_one (v : ImaginaryCoordinates) :
    imaginaryAction 1 v = v := imaginaryProject_embed v

theorem imaginaryAction_mul (g h : Aut) (v : ImaginaryCoordinates) :
    imaginaryAction (g * h) v = imaginaryAction g (imaginaryAction h v) := by
  rw [imaginaryAction_apply, imaginaryAction_apply, imaginaryEmbed_action, equiv_mul_apply]

/-- Matrix of the imaginary action in the standard orthonormal basis. -/
def imaginaryMatrix (g : Aut) : Matrix (Fin 7) (Fin 7) ℝ :=
  LinearMap.toMatrix (EuclideanSpace.basisFun (Fin 7) ℝ).toBasis
    (EuclideanSpace.basisFun (Fin 7) ℝ).toBasis (imaginaryAction g).toLinearMap

theorem imaginaryMatrix_apply (g : Aut) (i j : Fin 7) :
    imaginaryMatrix g i j =
      imaginaryAction g (EuclideanSpace.basisFun (Fin 7) ℝ j) i := by
  rw [imaginaryMatrix, LinearMap.toMatrix_apply]
  rfl

theorem imaginaryMatrix_mulVec (g : Aut) (v : ImaginaryCoordinates) :
    imaginaryMatrix g *ᵥ (fun i => v i) = fun i => imaginaryAction g v i :=
  (imaginaryAction g).toLinearMap.toMatrix_mulVec_repr
    (EuclideanSpace.basisFun (Fin 7) ℝ).toBasis
    (EuclideanSpace.basisFun (Fin 7) ℝ).toBasis v

theorem imaginaryMatrix_mul_transpose (g : Aut) :
    imaginaryMatrix g * (imaginaryMatrix g).transpose = 1 := by
  exact (Matrix.mem_orthogonalGroup_iff (Fin 7) ℝ).mp
    ((imaginaryAction g).toMatrix_mem_unitaryGroup
      (EuclideanSpace.basisFun (Fin 7) ℝ) (EuclideanSpace.basisFun (Fin 7) ℝ))

@[simp] theorem imaginaryMatrix_one : imaginaryMatrix 1 = 1 := by
  have h : (imaginaryAction 1).toLinearMap = LinearMap.id := by
    apply LinearMap.ext
    intro v
    exact imaginaryAction_one v
  unfold imaginaryMatrix
  rw [h, LinearMap.toMatrix_id]

theorem continuous_imaginaryMatrix : Continuous imaginaryMatrix := by
  have hg : Continuous (fun g : Aut => (g.val : Space →L[ℝ] Space)) :=
    Units.continuous_val.comp continuous_subtype_val
  apply continuous_pi
  intro i
  apply continuous_pi
  intro j
  simp only [imaginaryMatrix_apply]
  change Continuous (fun g : Aut =>
    imaginaryProject (equiv g (imaginaryEmbed (EuclideanSpace.basisFun (Fin 7) ℝ j))) i)
  exact (PiLp.continuous_apply 2 _ i).comp
    (imaginaryProject.continuous_of_finiteDimensional.comp (hg.clm_apply continuous_const))

theorem imaginaryMatrix_det_sign (g : Aut) :
    (imaginaryMatrix g).det = 1 ∨ (imaginaryMatrix g).det = -1 := by
  have h := congrArg Matrix.det (imaginaryMatrix_mul_transpose g)
  rw [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] at h
  exact sq_eq_one_iff.mp (by nlinarith)

/-- Connectedness of the actual group rules out orientation reversal. -/
theorem imaginaryMatrix_det_eq_one (g : Aut) : (imaginaryMatrix g).det = 1 := by
  have hc : Continuous (fun g : Aut => (imaginaryMatrix g).det) :=
    continuous_imaginaryMatrix.matrix_det
  have hd : IsDiscrete ({1, -1} : Set ℝ) := ((Set.finite_singleton (-1 : ℝ)).insert 1).isDiscrete
  have h := isPreconnected_univ.constant_of_mapsTo hd hc.continuousOn
    (fun a _ => by simpa using imaginaryMatrix_det_sign a)
    (x := g) (y := (1 : Aut)) (Set.mem_univ _) (Set.mem_univ _)
  simpa using h

/-- An orientation-preserving orthogonal transformation in dimension seven
has eigenvalue one, by transposition and the odd determinant sign. -/
theorem imaginaryMatrix_det_sub_one_eq_zero (g : Aut) :
    (imaginaryMatrix g - 1).det = 0 := by
  let A := imaginaryMatrix g
  have hort : A.transpose * A = 1 :=
    mul_eq_one_comm.mp (imaginaryMatrix_mul_transpose g)
  have hdet : A.det = 1 := imaginaryMatrix_det_eq_one g
  have h₁ : (A - 1).det = (1 - A.transpose).det := by
    have h : A.transpose.det * (A - 1).det = (1 - A.transpose).det := by
      rw [← Matrix.det_mul, Matrix.mul_sub, Matrix.mul_one, hort]
    simpa [Matrix.det_transpose, hdet] using h
  have h₂ : (1 - A.transpose).det = (1 - A).det := by
    have h : (1 : Matrix (Fin 7) (Fin 7) ℝ) - A.transpose = (1 - A).transpose := by
      simp [Matrix.transpose_sub]
    rw [h, Matrix.det_transpose]
  have h₃ : (1 - A).det = -(A - 1).det := by
    rw [← neg_sub A 1, Matrix.det_neg, Fintype.card_fin]
    norm_num
  change (A - 1).det = 0
  linarith

/-- Every actual octonion automorphism fixes a nonzero imaginary direction. -/
theorem exists_fixed_imaginary_coordinates (g : Aut) :
    ∃ v : ImaginaryCoordinates, v ≠ 0 ∧ imaginaryAction g v = v := by
  obtain ⟨v, hv, hker⟩ := Matrix.exists_mulVec_eq_zero_iff.mpr
    (imaginaryMatrix_det_sub_one_eq_zero g)
  rw [Matrix.sub_mulVec, Matrix.one_mulVec, sub_eq_zero] at hker
  refine ⟨WithLp.toLp 2 v, ?_, ?_⟩
  · intro h
    exact hv (congrArg (WithLp.ofLp) h)
  · ext i
    have h := congrFun (imaginaryMatrix_mulVec g (WithLp.toLp 2 v)) i
    change (imaginaryMatrix g *ᵥ v) i = _ at h
    rw [hker] at h
    exact h.symm

/-- A fixed unit imaginary octonion exists for every actual automorphism. -/
theorem exists_fixed_unit_imaginary (g : Aut) :
    ∃ x : Space, x.1.re = 0 ∧ normSq x = 1 ∧ equiv g x = x := by
  obtain ⟨v, hv, hfix⟩ := exists_fixed_imaginary_coordinates g
  let w : ImaginaryCoordinates := ‖v‖⁻¹ • v
  have hw : ‖w‖ = 1 := by simp [w, norm_smul, norm_ne_zero_iff.mpr hv]
  have hfw : imaginaryAction g w = w := by simp [w, hfix]
  refine ⟨imaginaryEmbed w, rfl, ?_, ?_⟩
  · rw [normSq_imaginaryEmbed, hw]
    norm_num
  · rw [← imaginaryEmbed_action, hfw]

/-- Every actual automorphism has a conjugate fixing the standard imaginary I. -/
theorem exists_conjugate_fix_axisI (g : Aut) :
    ∃ a : Aut, equiv (a * g * a⁻¹) axisI = axisI := by
  obtain ⟨x, hx, hn, hfix⟩ := exists_fixed_unit_imaginary g
  obtain ⟨a, _, ha⟩ := exists_map_to_I x hx hn
  refine ⟨a, ?_⟩
  have hai : equiv a⁻¹ axisI = x := by rw [← ha, equiv_inv_apply]
  rw [equiv_mul_apply, equiv_mul_apply, hai, hfix, ha]

#check imaginaryAction
#check imaginaryMatrix_det_eq_one
#check exists_fixed_unit_imaginary
#check exists_conjugate_fix_axisI

example : imaginaryAction gradingAut (imaginaryProject axisI) = imaginaryProject axisI := by
  rw [imaginaryAction_apply, imaginaryEmbed_project _ rfl]
  apply congrArg imaginaryProject
  ext <;> norm_num [axisI, gradingAut, gradingEquiv, equiv_ofLinearEquiv]

example : ∃ x : Space, x.1.re = 0 ∧ normSq x = 1 ∧ equiv quaternionExchangeAut x = x :=
  exists_fixed_unit_imaginary _

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.imaginaryAction
assert_pure_kernel PhysProof.Octonion.imaginaryMatrix_det_eq_one
assert_pure_kernel PhysProof.Octonion.imaginaryMatrix_det_sub_one_eq_zero
assert_pure_kernel PhysProof.Octonion.exists_fixed_imaginary_coordinates
assert_pure_kernel PhysProof.Octonion.exists_fixed_unit_imaginary
assert_pure_kernel PhysProof.Octonion.exists_conjugate_fix_axisI
#print axioms PhysProof.Octonion.imaginaryMatrix_det_eq_one
#print axioms PhysProof.Octonion.exists_fixed_unit_imaginary
#print axioms PhysProof.Octonion.exists_conjugate_fix_axisI
