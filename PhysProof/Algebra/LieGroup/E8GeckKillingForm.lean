import PhysProof.Algebra.LieGroup.E8GeckRealStructure
import PhysProof.Algebra.LieGroup.PositiveAdjointMatrixLieAlgebra

/-!
# Killing geometry of the actual real E8 matrix algebra

The proved positive Gram matrix, adjoint stability and zero center imply that
the actual generated algebra is semisimple with nondegenerate Killing form.
Its adjoint-twisted Killing quadratic form is positive definite. The ordinary
Killing form is positive on the symmetric part and negative on the skew part;
actual nonzero generators witness both signs.

No dimension of the whole Lie algebra, compact real form or compact group is
asserted here. All original E8 interfaces and axioms remain unchanged.
-/

noncomputable section
namespace PhysProof.E8GeckKillingForm
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckContravariantForm
open E8GeckRealStructure
local instance : DecidableEq Root := Classical.decEq _

private theorem adjoint_stable : ∀ A ∈ matrixAlgebra,
    PositiveAdjointMatrixLieAlgebra.adjoint gram A ∈ matrixAlgebra := by
  intro A hA
  exact adjoint_mem hA

/-- The actual E8 matrix algebra has zero Killing-form radical. -/
theorem isKilling : LieAlgebra.IsKilling ℝ Algebra :=
  PositiveAdjointMatrixLieAlgebra.isKilling_of_center_eq_bot gram_positive
    matrixAlgebra adjoint_stable center_eq_bot

theorem killingForm_nondegenerate : (killingForm ℝ Algebra).Nondegenerate :=
  PositiveAdjointMatrixLieAlgebra.killingForm_nondegenerate gram_positive
    matrixAlgebra adjoint_stable center_eq_bot

/-- Semisimplicity follows from actual proved geometry and center, without a new assumption. -/
theorem isSemisimple : LieAlgebra.IsSemisimple ℝ Algebra :=
  PositiveAdjointMatrixLieAlgebra.isSemisimple_of_center_eq_bot gram_positive
    matrixAlgebra adjoint_stable center_eq_bot

private theorem killing_dagger_nonneg_and_zero (x : Algebra) :
    0 ≤ killingForm ℝ Algebra (dagger x) x ∧
      (killingForm ℝ Algebra (dagger x) x = 0 ↔ x = 0) := by
  classical
  letI : InnerProductSpace.Core ℝ Algebra :=
    PositiveAdjointMatrixLieAlgebra.traceCore gram_positive matrixAlgebra
  letI : NormedAddCommGroup Algebra :=
    InnerProductSpace.Core.toNormedAddCommGroup (𝕜 := ℝ)
  letI : InnerProductSpace ℝ Algebra :=
    InnerProductSpace.ofCore (inferInstance : PreInnerProductSpace.Core ℝ Algebra)
  let b := stdOrthonormalBasis ℝ Algebra
  have hJ : ∀ (A X Y : Algebra), inner ℝ ⁅A, X⁆ Y = inner ℝ X ⁅dagger A, Y⁆ := by
    intro A X Y
    exact PositiveAdjointMatrixLieAlgebra.tracePair_lie gram_positive A X Y
  have hsum := PositiveAdjointMatrixLieAlgebra.killing_adjoint_sum b dagger hJ x
  constructor
  · rw [hsum]
    exact Finset.sum_nonneg (fun _ _ => real_inner_self_nonneg)
  · constructor
    · intro hz
      rw [hsum] at hz
      have hb : ∀ i, ⁅x, b i⁆ = 0 := by
        intro i
        exact inner_self_eq_zero.mp
          ((Finset.sum_eq_zero_iff_of_nonneg (fun j _ => real_inner_self_nonneg)).mp hz i
            (Finset.mem_univ i))
      have ha : LieAlgebra.ad ℝ Algebra x = 0 := by
        apply b.toBasis.ext
        intro i
        exact hb i
      apply central_eq_zero x
      rw [← LieAlgebra.self_module_ker_eq_center, ← LieAlgebra.ad_ker_eq_self_module_ker]
      exact ha
    · rintro rfl
      simp

theorem killing_dagger_nonneg (x : Algebra) : 0 ≤ killingForm ℝ Algebra (dagger x) x :=
  (killing_dagger_nonneg_and_zero x).1

theorem killing_dagger_eq_zero_iff (x : Algebra) :
    killingForm ℝ Algebra (dagger x) x = 0 ↔ x = 0 :=
  (killing_dagger_nonneg_and_zero x).2

/-- The adjoint-twisted Killing form is strictly positive on every nonzero element. -/
theorem killing_dagger_pos {x : Algebra} (hx : x ≠ 0) :
    0 < killingForm ℝ Algebra (dagger x) x := by
  by_contra h
  exact hx ((killing_dagger_eq_zero_iff x).mp
    (le_antisymm (le_of_not_gt h) (killing_dagger_nonneg x)))

/-- The proved negative-adjoint Lie involution has the Cartan positivity property. -/
theorem involution_positive {x : Algebra} (hx : x ≠ 0) :
    0 < -killingForm ℝ Algebra (involution x) x := by
  change 0 < -killingForm ℝ Algebra (-dagger x) x
  simpa only [map_neg, LinearMap.neg_apply, neg_neg] using killing_dagger_pos hx

theorem killing_positive_on_symmetric {x : Algebra} (hs : x ∈ symmetricSpace)
    (hx : x ≠ 0) : 0 < killingForm ℝ Algebra x x := by
  have h := killing_dagger_pos hx
  change dagger x = x at hs
  rwa [hs] at h

theorem killing_negative_on_skew {x : Algebra} (hk : x ∈ skewAlgebra)
    (hx : x ≠ 0) : killingForm ℝ Algebra x x < 0 := by
  have h := killing_dagger_pos hx
  change dagger x = -x at hk
  simpa only [hk, map_neg, LinearMap.neg_apply, neg_pos] using h

/-- Both signs occur on actual nonzero Chevalley generators. -/
theorem generator_signs (i : base.support) :
    0 < killingForm ℝ Algebra (generators.h i) (generators.h i) ∧
      killingForm ℝ Algebra (generators.e i - generators.f i)
        (generators.e i - generators.f i) < 0 := by
  obtain ⟨hk, _, hs, hkn, hsn⟩ := generator_controls i
  exact ⟨killing_positive_on_symmetric hs hsn, killing_negative_on_skew hk hkn⟩

/-- The ordinary Killing form is indefinite, despite positivity after twisting. -/
theorem untwisted_indefinite :
    (∃ x : Algebra, 0 < killingForm ℝ Algebra x x) ∧
      (∃ x : Algebra, killingForm ℝ Algebra x x < 0) := by
  exact ⟨⟨generators.h (baseIndex 0), (generator_signs (baseIndex 0)).1⟩,
    ⟨generators.e (baseIndex 0) - generators.f (baseIndex 0),
      (generator_signs (baseIndex 0)).2⟩⟩

theorem untwisted_negative_control :
    ¬ (∀ x : Algebra, 0 ≤ killingForm ℝ Algebra x x) ∧
      ¬ (∀ x : Algebra, killingForm ℝ Algebra x x ≤ 0) := by
  obtain ⟨⟨p, hp⟩, ⟨n, hn⟩⟩ := untwisted_indefinite
  exact ⟨fun h => (not_le_of_gt hn) (h n), fun h => (not_le_of_gt hp) (h p)⟩

example : LieAlgebra.IsSemisimple ℝ Algebra := isSemisimple
example : killingForm ℝ Algebra (dagger 0) 0 = 0 := by simp
example : 0 < killingForm ℝ Algebra (generators.h (baseIndex 0))
    (generators.h (baseIndex 0)) := (generator_signs (baseIndex 0)).1

#check isSemisimple
#check killing_dagger_pos
assert_pure_kernel isKilling
assert_pure_kernel killingForm_nondegenerate
assert_pure_kernel isSemisimple
assert_pure_kernel killing_dagger_nonneg
assert_pure_kernel killing_dagger_eq_zero_iff
assert_pure_kernel killing_dagger_pos
assert_pure_kernel involution_positive
assert_pure_kernel killing_positive_on_symmetric
assert_pure_kernel killing_negative_on_skew
assert_pure_kernel generator_signs
assert_pure_kernel untwisted_indefinite
assert_pure_kernel untwisted_negative_control
#print axioms isKilling
#print axioms killingForm_nondegenerate
#print axioms isSemisimple
#print axioms killing_dagger_pos
#print axioms generator_signs
#print axioms untwisted_negative_control
end PhysProof.E8GeckKillingForm
