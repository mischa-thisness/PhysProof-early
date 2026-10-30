import PhysProof.Algebra.LieGroup.E8SimpleBase
import Mathlib.LinearAlgebra.RootSystem.GeckConstruction.Basis

/-!
# A concrete real matrix Lie algebra from the E8 root system

Geck's construction is applied to the proved 240-root system and its explicit
simple base. The defining space has dimension 248, while the Cartan subalgebra
has dimension eight. These are distinct from a proof that the whole Lie algebra
has dimension 248. No compact real form or compact E8 group is assumed here.
-/

noncomputable section
namespace PhysProof.E8GeckConstruction
open Matrix E8RootSystem E8SimpleBase
local instance : DecidableEq Root := Classical.decEq _
-- RC2: `LieRing.ofAssociativeRing` is an `@[instance_reducible] def`, no longer a global
-- instance (Mathlib/Algebra/Lie/OfAssociative.lean:45-63); restore the 4.30 instance locally,
-- at the priority 4.30 gave it, exactly as Mathlib's own consumers do.
attribute [local instance 100] LieRing.ofAssociativeRing

/-- The bipartition signs of the actual E8 Dynkin tree. -/
def treeSign : Fin 8 → ℤ := ![1, -1, -1, 1, -1, 1, -1, 1]

theorem treeSign_conjugation :
    Matrix.diagonal treeSign * CartanMatrix.E₈ * Matrix.diagonal treeSign =
      4 - CartanMatrix.E₈ := by
  decide +kernel

theorem treeSign_det : (Matrix.diagonal treeSign).det = 1 := by
  rw [Matrix.det_diagonal]
  norm_num [treeSign, Fin.prod_univ_succ]

/-- The extra determinant condition in the irreducibility construction is proved. -/
theorem complementary_cartan_det : (4 - CartanMatrix.E₈).det = 1 := by
  rw [← treeSign_conjugation, Matrix.det_mul, Matrix.det_mul,
    treeSign_det, E8CartanGeometry.integer_det]
  norm_num

theorem actual_complementary_cartan_det : (4 - base.cartanMatrix).det = 1 := by
  have hm : (4 - base.cartanMatrix).submatrix baseEquiv baseEquiv =
      4 - CartanMatrix.E₈ := by
    ext i j
    simp only [Matrix.submatrix_apply, Matrix.sub_apply]
    change (4 : Matrix base.support base.support ℤ) (baseIndex i) (baseIndex j) -
      base.cartanMatrix (baseIndex i) (baseIndex j) =
      (4 : Matrix (Fin 8) (Fin 8) ℤ) i j - CartanMatrix.E 8 i j
    rw [cartan_matrix]
    by_cases hij : i = j
    · subst j; simp [Matrix.ofNat_apply]
    · have h : baseIndex i ≠ baseIndex j := fun h => hij (baseIndex_bijective.1 h)
      simp [Matrix.ofNat_apply, hij, h]
  have hd := congrArg Matrix.det hm
  rw [Matrix.det_submatrix_equiv_self, complementary_cartan_det] at hd
  exact hd

instance complementary_cartan_nondegenerate : Fact ((4 - base.cartanMatrix).det ≠ 0) :=
  ⟨by rw [actual_complementary_cartan_det]; norm_num⟩

abbrev Coordinate := base.support ⊕ Root
abbrev DefiningSpace := Coordinate → ℝ

/-- The actual generated subalgebra of 248 by 248 real matrices. -/
def matrixAlgebra : LieSubalgebra ℝ (Matrix Coordinate Coordinate ℝ) :=
  RootPairing.GeckConstruction.lieAlgebra base

abbrev Algebra := ↥matrixAlgebra

#check matrixAlgebra

-- RC2 STATEMENT CHANGE (approved by Mischa, 2026-10-30): was `abbrev Cartan := generators.cartan`
-- (declared after `generators`). RC2 `LieAlgebra.Basis` takes the Cartan subalgebra as a
-- parameter instead of a `cartan` field (Mathlib/Algebra/Lie/Basis/Basic.lean:52-62), so
-- `Cartan` must be named before `generators`. In 4.30 `generators.cartan` is by definition
-- (`RootPairing.GeckConstruction.basis`, field `cartan := cartanSubalgebra' b`) this term.
abbrev Cartan : LieSubalgebra ℝ Algebra := RootPairing.GeckConstruction.cartanSubalgebra' base

-- RC2 STATEMENT CHANGE (approved by Mischa, 2026-10-30): was
-- `def generators : LieAlgebra.Basis base.support ℝ Algebra :=`
-- (RC2 signature `Basis (ι : Type*) {R L : Type*} ... (H : LieSubalgebra R L)`); same body.
/-- Chevalley generators and relations, not a vector-space basis of the whole algebra. -/
def generators : LieAlgebra.Basis base.support Cartan :=
  RootPairing.GeckConstruction.basis base

-- RC2 STATEMENT CHANGE (approved by Mischa, 2026-10-30): new instance. 4.30 provided it globally as
-- `instance [IsNoetherian R L] : b.cartan.IsCartanSubalgebra` (Mathlib/Algebra/Lie/Basis.lean:480);
-- RC2 demoted it to `theorem LieAlgebra.Basis.isCartanSubalgebra` (Basis/Basic.lean:490), and the
-- Geck instance on `cartanSubalgebra' b` is stated over `↥(lieAlgebra b)`, which instance search
-- does not see through the plain `def matrixAlgebra`.
instance cartan_isCartanSubalgebra : Cartan.IsCartanSubalgebra :=
  generators.isCartanSubalgebra

-- RC2 STATEMENT CHANGE (approved by Mischa, 2026-10-30): new instance. 4.30 provided it globally as
-- `instance : IsLieAbelian b.cartan` (Mathlib/Algebra/Lie/Basis.lean:94); RC2 demoted it to
-- `theorem LieAlgebra.Basis.isLieAbelian_cartan` (Basis/Basic.lean:93).
instance cartan_isLieAbelian : IsLieAbelian Cartan :=
  generators.isLieAbelian_cartan

theorem defining_dimension : Module.finrank ℝ DefiningSpace = 248 := by
  change Module.finrank ℝ (base.support ⊕ Root → ℝ) = 248
  rw [Module.finrank_fintype_fun_eq_card, Fintype.card_sum, base_card, root_type_card]

theorem cartan_dimension : Module.finrank ℝ Cartan = 8 := by
  change Module.finrank ℝ ↥Cartan.toSubmodule = 8
  rw [generators.coe_cartan_eq_span, finrank_span_eq_card generators.linInd, base_card]

theorem actual_cartan_matrix (i j : Fin 8) :
    generators.A (baseIndex i) (baseIndex j) = CartanMatrix.E₈ i j :=
  cartan_matrix i j

theorem defining_action_faithful : LieModule.IsFaithful ℝ Algebra DefiningSpace :=
  inferInstance

theorem defining_action_irreducible : LieModule.IsIrreducible ℝ Algebra DefiningSpace := by
  letI : Nonempty Root := ⟨simpleIndex 0⟩
  exact RootPairing.GeckConstruction.instIsIrreducible (b := base)

theorem defining_action_trace_zero (x : Algebra) :
    LinearMap.trace ℝ DefiningSpace (LieModule.toEnd ℝ Algebra DefiningSpace x) = 0 :=
  RootPairing.GeckConstruction.trace_toEnd_eq_zero x

/-- The defining representation really is noncommutative. -/
theorem nonzero_bracket_control :
    ⁅generators.e (baseIndex 0), generators.f (baseIndex 0)⁆ ≠ 0 := by
  rw [(generators.sl2 (baseIndex 0)).lie_e_f]
  exact (generators.sl2 (baseIndex 0)).h_ne_zero

/-- Adjacent and orthogonal simple roots give different actual brackets. -/
theorem adjacent_control :
    ⁅generators.h (baseIndex 2), generators.e (baseIndex 0)⁆ =
      -generators.e (baseIndex 0) := by
  rw [generators.lie_h_e, actual_cartan_matrix]
  change (-1 : ℤ) • generators.e (baseIndex 0) = -generators.e (baseIndex 0)
  simp

theorem orthogonal_control :
    ⁅generators.h (baseIndex 1), generators.e (baseIndex 0)⁆ = 0 := by
  rw [generators.lie_h_e, actual_cartan_matrix]
  norm_num [CartanMatrix.E]

example : Module.finrank ℝ DefiningSpace = 248 := defining_dimension
example : Module.finrank ℝ Cartan = 8 := cartan_dimension

assert_pure_kernel treeSign_conjugation
assert_pure_kernel treeSign_det
assert_pure_kernel complementary_cartan_det
assert_pure_kernel actual_complementary_cartan_det
assert_pure_kernel matrixAlgebra
assert_pure_kernel generators
assert_pure_kernel defining_dimension
assert_pure_kernel cartan_dimension
assert_pure_kernel actual_cartan_matrix
assert_pure_kernel defining_action_faithful
assert_pure_kernel defining_action_irreducible
assert_pure_kernel defining_action_trace_zero
assert_pure_kernel nonzero_bracket_control
assert_pure_kernel adjacent_control
assert_pure_kernel orthogonal_control
#print axioms generators
#print axioms defining_action_irreducible
#print axioms cartan_dimension
#print axioms nonzero_bracket_control
end PhysProof.E8GeckConstruction
