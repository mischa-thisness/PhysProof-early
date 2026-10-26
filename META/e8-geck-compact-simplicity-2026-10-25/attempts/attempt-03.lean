import PhysProof.Algebra.LieGroup.E8GeckCompactComplexification
import PhysProof.Algebra.LieGroup.E8GeckScalarCentroid
import Mathlib.LinearAlgebra.Projection

/-!
# Simplicity of the actual compact real E8 algebra

The split real scalar centroid controls the complex adjoint endomorphisms by
their real and imaginary parts. The earned complex Lie equivalence transports
the Killing-complement projection of any compact ideal into that centroid.
Idempotence forces the projection to be zero or identity. This argument uses
the actual Lie bracket, rather than transporting simplicity along a real
linear equivalence.
-/

noncomputable section
namespace PhysProof.E8GeckCompactSimplicity
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckCompactDual
open E8GeckCompactComplexification TensorProduct
open scoped TensorProduct

local instance : LieRing SplitComplex := splitLieRing
local instance : LieAlgebra ℂ SplitComplex := splitLieAlgebra
local instance : LieRingModule SplitComplex SplitComplex := lieRingSelfModule
local instance : LieModule ℂ SplitComplex SplitComplex := lieAlgebraSelfModule

abbrev ComplexAdjointEnd := SplitComplex →ₗ⁅ℂ, SplitComplex⁆ SplitComplex

/-- Real coefficient extraction on the actual split complexification. -/
def realPart : SplitComplex →ₗ[ℝ] Algebra :=
  (TensorProduct.lid ℝ Algebra).toLinearMap.comp
    (TensorProduct.map Complex.reLm LinearMap.id)

/-- Imaginary coefficient extraction on the actual split complexification. -/
def imagPart : SplitComplex →ₗ[ℝ] Algebra :=
  (TensorProduct.lid ℝ Algebra).toLinearMap.comp
    (TensorProduct.map Complex.imLm LinearMap.id)

@[simp] theorem realPart_tmul (z : ℂ) (x : Algebra) :
    realPart (z ⊗ₜ[ℝ] x) = z.re • x := rfl

@[simp] theorem imagPart_tmul (z : ℂ) (x : Algebra) :
    imagPart (z ⊗ₜ[ℝ] x) = z.im • x := rfl

set_option backward.isDefEq.respectTransparency false in
theorem real_imag_decomposition (u : SplitComplex) :
    (1 : ℂ) ⊗ₜ[ℝ] realPart u + Complex.I ⊗ₜ[ℝ] imagPart u = u := by
  induction u using TensorProduct.induction_on with
  | zero => simp
  | tmul z x =>
    rw [realPart_tmul, imagPart_tmul, ← smul_tmul, ← smul_tmul, ← add_tmul]
    simpa only [Complex.real_smul, mul_one] using
      congrArg (fun c : ℂ => c ⊗ₜ[ℝ] x) (Complex.re_add_im z)
  | add u v hu hv =>
    simp only [map_add, tmul_add]
    rw [add_add_add_comm, hu, hv]

set_option backward.isDefEq.respectTransparency false in
theorem realPart_lie (x : Algebra) (u : SplitComplex) :
    realPart ⁅(1 : ℂ) ⊗ₜ[ℝ] x, u⁆ = ⁅x, realPart u⁆ := by
  induction u using TensorProduct.induction_on with
  | zero => simp
  | tmul z y => simp [LieAlgebra.ExtendScalars.bracket_tmul, lie_smul]
  | add u v hu hv => simp only [lie_add, map_add, hu, hv]

set_option backward.isDefEq.respectTransparency false in
theorem imagPart_lie (x : Algebra) (u : SplitComplex) :
    imagPart ⁅(1 : ℂ) ⊗ₜ[ℝ] x, u⁆ = ⁅x, imagPart u⁆ := by
  induction u using TensorProduct.induction_on with
  | zero => simp
  | tmul z y => simp [LieAlgebra.ExtendScalars.bracket_tmul, lie_smul]
  | add u v hu hv => simp only [lie_add, map_add, hu, hv]

set_option backward.isDefEq.respectTransparency false in
private def realEnd (T : ComplexAdjointEnd) : E8GeckScalarCentroid.AdjointEnd where
  toLinearMap := realPart.comp
    (T.toLinearMap.restrictScalars ℝ |>.comp (TensorProduct.mk ℝ ℂ Algebra 1))
  map_lie' := by
    intro x y
    change realPart (T ((1 : ℂ) ⊗ₜ[ℝ] ⁅x,y⁆)) =
      ⁅x, realPart (T ((1 : ℂ) ⊗ₜ[ℝ] y))⁆
    rw [show (1 : ℂ) ⊗ₜ[ℝ] ⁅x,y⁆ = ⁅(1 : ℂ) ⊗ₜ[ℝ] x, (1 : ℂ) ⊗ₜ[ℝ] y⁆ by
      simp [LieAlgebra.ExtendScalars.bracket_tmul], T.map_lie, realPart_lie]

set_option backward.isDefEq.respectTransparency false in
private def imagEnd (T : ComplexAdjointEnd) : E8GeckScalarCentroid.AdjointEnd where
  toLinearMap := imagPart.comp
    (T.toLinearMap.restrictScalars ℝ |>.comp (TensorProduct.mk ℝ ℂ Algebra 1))
  map_lie' := by
    intro x y
    change imagPart (T ((1 : ℂ) ⊗ₜ[ℝ] ⁅x,y⁆)) =
      ⁅x, imagPart (T ((1 : ℂ) ⊗ₜ[ℝ] y))⁆
    rw [show (1 : ℂ) ⊗ₜ[ℝ] ⁅x,y⁆ = ⁅(1 : ℂ) ⊗ₜ[ℝ] x, (1 : ℂ) ⊗ₜ[ℝ] y⁆ by
      simp [LieAlgebra.ExtendScalars.bracket_tmul], T.map_lie, imagPart_lie]

/-- The actual split complexification also has only scalar adjoint endomorphisms. -/
set_option backward.isDefEq.respectTransparency false in
theorem complex_exists_scalar (T : ComplexAdjointEnd) :
    ∃ z : ℂ, ∀ u : SplitComplex, T u = z • u := by
  obtain ⟨a, ha⟩ := E8GeckScalarCentroid.exists_scalar (realEnd T)
  obtain ⟨b, hb⟩ := E8GeckScalarCentroid.exists_scalar (imagEnd T)
  have hreal (x : Algebra) : realPart (T ((1 : ℂ) ⊗ₜ[ℝ] x)) = a • x :=
    congrArg (fun F : E8GeckScalarCentroid.AdjointEnd => F x) ha
  have himag (x : Algebra) : imagPart (T ((1 : ℂ) ⊗ₜ[ℝ] x)) = b • x :=
    congrArg (fun F : E8GeckScalarCentroid.AdjointEnd => F x) hb
  let z : ℂ := a + b * Complex.I
  have hone (x : Algebra) : T ((1 : ℂ) ⊗ₜ[ℝ] x) = z ⊗ₜ[ℝ] x := by
    rw [← real_imag_decomposition (T ((1 : ℂ) ⊗ₜ[ℝ] x)), hreal, himag,
      ← smul_tmul, ← smul_tmul, ← add_tmul]
    congr 1
    simp [z, Complex.real_smul]
  refine ⟨z, fun u => ?_⟩
  induction u using TensorProduct.induction_on with
  | zero => simp
  | tmul c x =>
    have h := map_smul T c ((1 : ℂ) ⊗ₜ[ℝ] x)
    simpa only [smul_tmul', smul_eq_mul, mul_one, hone, mul_comm] using h
  | add u v hu hv => simp only [map_add, hu, hv, smul_add]

theorem split_root_nonzero :
    (1 : ℂ) ⊗ₜ[ℝ] generators.e (baseIndex 0) ≠ (0 : SplitComplex) := by
  intro h
  exact (generators.sl2 (baseIndex 0)).e_ne_zero
    ((Module.FaithfullyFlat.one_tmul_eq_zero_iff ℝ Algebra (A := ℂ) _).mp h)

theorem complex_idempotent_dichotomy (T : ComplexAdjointEnd)
    (hT : ∀ u, T (T u) = T u) :
    (∀ u, T u = 0) ∨ (∀ u, T u = u) := by
  obtain ⟨z, hz⟩ := complex_exists_scalar T
  have he : (z*z-z) • ((1 : ℂ) ⊗ₜ[ℝ] generators.e (baseIndex 0)) = 0 := by
    rw [sub_smul, mul_smul]
    exact sub_eq_zero.mpr (by simpa only [hz] using
      (hT ((1 : ℂ) ⊗ₜ[ℝ] generators.e (baseIndex 0))))
  have hh : z*z-z = 0 := (smul_eq_zero.mp he).resolve_right split_root_nonzero
  have hf : z*(z-1) = 0 := by calc
    z*(z-1) = z*z-z := by ring
    _ = 0 := hh
  rcases mul_eq_zero.mp hf with h | h
  · left; intro u; simp [hz, h]
  · right; intro u; simp [hz, sub_eq_zero.mp h]

assert_pure_kernel realPart
assert_pure_kernel imagPart
assert_pure_kernel real_imag_decomposition
assert_pure_kernel realPart_lie
assert_pure_kernel imagPart_lie
assert_pure_kernel complex_exists_scalar
assert_pure_kernel split_root_nonzero
assert_pure_kernel complex_idempotent_dichotomy
#print axioms complex_exists_scalar
#print axioms complex_idempotent_dichotomy
end PhysProof.E8GeckCompactSimplicity
