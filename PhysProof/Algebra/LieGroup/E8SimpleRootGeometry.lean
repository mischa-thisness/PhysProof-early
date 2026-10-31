import PhysProof.Algebra.LieGroup.E8CartanGeometry
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Reflection

/-!
# Concrete E8 simple roots and their reflections

Eight explicit vectors in real coordinate space realize the proved Bourbaki
Cartan matrix. They form a basis, and their actual orthogonal reflections
preserve the integer span. These are root-geometry foundations, not a
dimension theorem for a Serre quotient or a compact-group construction.
-/

noncomputable section
namespace PhysProof.E8SimpleRootGeometry

open Matrix E8CartanGeometry

/-- Simple-root rows, in the same numbering as the actual Cartan matrix. -/
def roots : Matrix (Fin 8) (Fin 8) ℝ :=
  !![1/2, -1/2, -1/2, -1/2, -1/2, -1/2, -1/2, 1/2;
     1, 1, 0, 0, 0, 0, 0, 0;
     -1, 1, 0, 0, 0, 0, 0, 0;
     0, -1, 1, 0, 0, 0, 0, 0;
     0, 0, -1, 1, 0, 0, 0, 0;
     0, 0, 0, -1, 1, 0, 0, 0;
     0, 0, 0, 0, -1, 1, 0, 0;
     0, 0, 0, 0, 0, -1, 1, 0]

#check roots

theorem gram : roots * rootsᵀ = cartan := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [roots, Matrix.mul_apply, Matrix.transpose_apply,
      cartan, CartanMatrix.E_eight_eq, Fin.sum_univ_succ]

theorem root_dot_root (i j : Fin 8) : roots i ⬝ᵥ roots j = cartan i j := by
  exact congrFun (congrFun gram i) j

theorem root_square (i : Fin 8) : roots i ⬝ᵥ roots i = 2 := by
  rw [root_dot_root, diagonal_two]

theorem root_ne_zero (i : Fin 8) : roots i ≠ 0 := by
  intro h
  have := root_square i
  simp [h] at this

/-- The explicit root matrix is invertible, using the earned Cartan determinant. -/
theorem roots_isUnit : IsUnit roots := by
  apply (Matrix.isUnit_iff_isUnit_det _).mpr
  apply isUnit_iff_ne_zero.mpr
  intro h
  have hd := congrArg Matrix.det gram
  rw [Matrix.det_mul, Matrix.det_transpose, h, zero_mul, real_det] at hd
  norm_num at hd

theorem roots_linearIndependent : LinearIndependent ℝ roots := by
  exact Matrix.linearIndependent_rows_of_isUnit roots_isUnit

theorem roots_span : Submodule.span ℝ (Set.range roots) = ⊤ := by
  change Submodule.span ℝ (Set.range roots.row) = ⊤
  rw [← range_vecMulLinear roots]
  exact LinearMap.range_eq_top.mpr (Matrix.vecMul_surjective_iff_isUnit.mpr roots_isUnit)

/-- The linear form used by the actual Euclidean root reflection. -/
def rootForm (i : Fin 8) : Module.Dual ℝ (Fin 8 → ℝ) :=
  { toFun := fun x => roots i ⬝ᵥ x
    map_add' := dotProduct_add _
    map_smul' := fun c x => dotProduct_smul c _ x }

theorem rootForm_self (i : Fin 8) : rootForm i (roots i) = 2 := root_square i

/-- Reflection in the hyperplane perpendicular to the ith simple root. -/
def reflection (i : Fin 8) : (Fin 8 → ℝ) ≃ₗ[ℝ] (Fin 8 → ℝ) :=
  Module.reflection (rootForm_self i)

#check reflection

theorem reflection_apply (i : Fin 8) (x : Fin 8 → ℝ) :
    reflection i x = x - (roots i ⬝ᵥ x) • roots i :=
  Module.reflection_apply x (rootForm_self i)

theorem reflection_involutive (i : Fin 8) : Function.Involutive (reflection i) :=
  Module.involutive_reflection (rootForm_self i)

theorem reflection_root (i j : Fin 8) :
    reflection i (roots j) = roots j - cartan i j • roots i := by
  rw [reflection_apply, root_dot_root]

theorem reflection_self (i : Fin 8) : reflection i (roots i) = -roots i :=
  Module.reflection_apply_self (rootForm_self i)

/-- The same transformation preserves the full Euclidean bilinear form. -/
theorem reflection_dot (i : Fin 8) (x y : Fin 8 → ℝ) :
    reflection i x ⬝ᵥ reflection i y = x ⬝ᵥ y := by
  simp only [reflection_apply, sub_dotProduct, dotProduct_sub,
    smul_dotProduct, dotProduct_smul, root_square, smul_eq_mul]
  rw [dotProduct_comm x (roots i)]
  ring

theorem reflection_square (i : Fin 8) (x : Fin 8 → ℝ) :
    reflection i x ⬝ᵥ reflection i x = x ⬝ᵥ x := reflection_dot i x x

/-- The lattice is the integer span of these concrete roots. -/
def rootLattice : Submodule ℤ (Fin 8 → ℝ) := Submodule.span ℤ (Set.range roots)

theorem root_mem_lattice (i : Fin 8) : roots i ∈ rootLattice :=
  Submodule.subset_span (Set.mem_range_self i)

theorem reflected_root_mem_lattice (i j : Fin 8) : reflection i (roots j) ∈ rootLattice := by
  rw [reflection_root]
  have h : cartan i j • roots i = CartanMatrix.E 8 i j • roots i := by
    simp [cartan, Matrix.map_apply, Int.cast_smul_eq_zsmul]
  rw [h]
  exact rootLattice.sub_mem (root_mem_lattice j)
    (rootLattice.smul_mem _ (root_mem_lattice i))

theorem reflection_mem_lattice (i : Fin 8) {x : Fin 8 → ℝ} (hx : x ∈ rootLattice) :
    reflection i x ∈ rootLattice := by
  induction hx using Submodule.span_induction with
  | mem x hx => obtain ⟨j, rfl⟩ := hx; exact reflected_root_mem_lattice i j
  | zero => simp
  | add x y _ _ hx hy => simpa using rootLattice.add_mem hx hy
  | smul n x _ hx =>
    rw [map_zsmul]
    exact rootLattice.smul_mem n hx

theorem reflection_lattice_iff (i : Fin 8) (x : Fin 8 → ℝ) :
    reflection i x ∈ rootLattice ↔ x ∈ rootLattice := by
  constructor
  · intro h
    simpa only [reflection_involutive i x] using reflection_mem_lattice i h
  · exact reflection_mem_lattice i

/-- Adjacent roots are moved by the actual reflection. -/
theorem adjacent_control : reflection 0 (roots 2) = roots 2 + roots 0 := by
  rw [reflection_root, E8CartanGeometry.adjacent_control]
  simp

theorem adjacent_moved : reflection 0 (roots 2) ≠ roots 2 := by
  rw [adjacent_control]
  simpa using root_ne_zero 0

/-- The actual orthogonal root is fixed. -/
theorem orthogonal_control : reflection 0 (roots 1) = roots 1 := by
  rw [reflection_root, E8CartanGeometry.orthogonal_control]
  simp

example : LinearIndependent ℝ roots := roots_linearIndependent
example (x : Fin 8 → ℝ) : reflection 0 (reflection 0 x) = x := reflection_involutive 0 x

assert_pure_kernel gram
assert_pure_kernel root_dot_root
assert_pure_kernel root_square
assert_pure_kernel root_ne_zero
assert_pure_kernel roots_isUnit
assert_pure_kernel roots_linearIndependent
assert_pure_kernel roots_span
assert_pure_kernel rootForm_self
assert_pure_kernel reflection_involutive
assert_pure_kernel reflection_root
assert_pure_kernel reflection_self
assert_pure_kernel reflection_dot
assert_pure_kernel reflection_square
assert_pure_kernel reflected_root_mem_lattice
assert_pure_kernel reflection_mem_lattice
assert_pure_kernel reflection_lattice_iff
assert_pure_kernel adjacent_control
assert_pure_kernel adjacent_moved
assert_pure_kernel orthogonal_control

#print axioms gram
#print axioms roots_linearIndependent
#print axioms reflection_dot
#print axioms reflection_lattice_iff

end PhysProof.E8SimpleRootGeometry
