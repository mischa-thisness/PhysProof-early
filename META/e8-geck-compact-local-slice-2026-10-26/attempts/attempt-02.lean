import PhysProof.Algebra.LieGroup.E8GeckCompactExponential
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.FDeriv
import Mathlib.LinearAlgebra.Projection

/-!
# A local complement slice for the actual compact E8 automorphisms

The linear bracket defect has precisely the actual derivations as its kernel.
A genuine complementary subspace has a quantitative defect bound; the exact
quadratic bracket equation therefore excludes small complementary motions.
The ambient inverse function theorem then supplies local exponential coverage.
No assertion about all automorphisms being connected, or group simplicity, is made.
-/

noncomputable section
namespace PhysProof.E8GeckCompactLocalSlice
open E8GeckCompactAutomorphism E8GeckCompactDerivation E8GeckCompactExponential
open scoped Topology

abbrev Operator := Space →L[ℝ] Space
abbrev Bilinear := Space →L[ℝ] Space →L[ℝ] Space

local instance : NormedAlgebra ℚ Operator := NormedAlgebra.restrictScalars ℚ ℝ _

/-- The linear part of the actual bracket-preserving equation at the identity. -/
def defect : Operator →L[ℝ] Bilinear := LinearMap.toContinuousLinearMap {
  toFun T :=
    (ContinuousLinearMap.compL ℝ Space Space Space T).comp continuousBracket -
      continuousBracket.comp T -
      ((ContinuousLinearMap.compL ℝ Space Space Space).flip T).comp continuousBracket
  map_add' T S := by
    ext x y
    simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.compL_apply, ContinuousLinearMap.flip_apply,
      ContinuousLinearMap.add_apply, map_add]
    abel
  map_smul' c T := by
    ext x y
    simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.compL_apply, ContinuousLinearMap.flip_apply,
      ContinuousLinearMap.smul_apply, map_smul, RingHom.id_apply, smul_sub] }

@[simp] theorem defect_apply (T : Operator) (x y : Space) :
    defect T x y = T ⁅x,y⁆ - ⁅T x,y⁆ - ⁅x,T y⁆ := rfl

/-- The genuine linear kernel, before choosing any complement. -/
def kernel : Submodule ℝ Operator := LinearMap.ker defect.toLinearMap

theorem mem_kernel_iff (T : Operator) : T ∈ kernel ↔
    ∀ x y, T ⁅x,y⁆ = ⁅x,T y⁆ + ⁅T x,y⁆ := by
  change defect T = 0 ↔ _
  constructor
  · intro h x y
    have he := congrArg (fun b : Bilinear => b x y) h
    simp only [defect_apply, ContinuousLinearMap.zero_apply] at he
    exact sub_eq_iff_eq_add.mp (sub_eq_zero.mp he)
  · intro h
    ext x y
    simp only [defect_apply, ContinuousLinearMap.zero_apply]
    rw [h]
    abel

theorem continuousOperator_mem_kernel (D : Derivation) : continuousOperator D ∈ kernel :=
  (mem_kernel_iff _).mpr D.apply_lie_eq_add

/-- A point of the actual kernel, with its derivation structure recovered from the equation. -/
def kernelDerivation (X : kernel) : Derivation where
  toLinearMap := (X : Operator).toLinearMap
  leibniz' x y := by
    change (X : Operator) ⁅x,y⁆ = ⁅x,(X : Operator) y⁆ - ⁅y,(X : Operator) x⁆
    rw [(mem_kernel_iff _).mp X.property, sub_eq_add_neg, lie_skew]

@[simp] theorem continuousOperator_kernelDerivation (X : kernel) :
    continuousOperator (kernelDerivation X) = X := rfl

theorem kernel_eq_derivation_image (T : Operator) :
    T ∈ kernel ↔ ∃ D : Derivation, continuousOperator D = T := by
  constructor
  · intro h
    exact ⟨kernelDerivation ⟨T,h⟩, rfl⟩
  · rintro ⟨D,rfl⟩
    exact continuousOperator_mem_kernel D

/-- The exact nonlinear remainder of the bracket-preserving equation. -/
def quadratic (T : Operator) : Bilinear :=
  ((continuousBracket.comp T).flip.comp T).flip

@[simp] theorem quadratic_apply (T : Operator) (x y : Space) :
    quadratic T x y = ⁅T x,T y⁆ := rfl

theorem norm_quadratic_le (T : Operator) :
    ‖quadratic T‖ ≤ ‖continuousBracket‖ * ‖T‖ ^ 2 := by
  calc
    ‖quadratic T‖ = ‖(continuousBracket.comp T).flip.comp T‖ :=
      ContinuousLinearMap.opNorm_flip _
    _ ≤ ‖(continuousBracket.comp T).flip‖ * ‖T‖ :=
      ContinuousLinearMap.opNorm_comp_le _ _
    _ = ‖continuousBracket.comp T‖ * ‖T‖ := by rw [ContinuousLinearMap.opNorm_flip]
    _ ≤ (‖continuousBracket‖ * ‖T‖) * ‖T‖ :=
      mul_le_mul_of_nonneg_right (ContinuousLinearMap.opNorm_comp_le _ _) (norm_nonneg _)
    _ = ‖continuousBracket‖ * ‖T‖ ^ 2 := by ring

theorem defect_eq_quadratic_of_preserves (T : Operator)
    (hT : ∀ x y, (1 + T : Operator) ⁅x,y⁆ = ⁅(1 + T : Operator) x,(1 + T : Operator) y⁆) :
    defect T = quadratic T := by
  ext x y
  have h := hT x y
  simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.one_apply,
    add_lie, lie_add] at h
  simp only [defect_apply, quadratic_apply]
  calc
    T ⁅x,y⁆ - ⁅T x,y⁆ - ⁅x,T y⁆ =
        (⁅x,y⁆ + T ⁅x,y⁆) -
          (⁅x,y⁆ + ⁅x,T y⁆ + (⁅T x,y⁆ + ⁅T x,T y⁆)) + ⁅T x,T y⁆ := by abel
    _ = ⁅T x,T y⁆ := by rw [h]; abel

/-- Choose a complementary subspace; its existence uses only finite-dimensional linear algebra. -/
def complement : Submodule ℝ Operator := Classical.choose kernel.exists_isCompl

theorem isCompl_kernel_complement : IsCompl kernel complement :=
  Classical.choose_spec kernel.exists_isCompl

theorem complement_defect_injective :
    Function.Injective (defect.toLinearMap.comp complement.subtype) := by
  apply LinearMap.ker_eq_bot.mp
  apply eq_bot_iff.mpr
  intro X hX
  have hk : (X : Operator) ∈ kernel := hX
  have hz : (X : Operator) = 0 :=
    Submodule.disjoint_def.mp isCompl_kernel_complement.disjoint _ hk X.property
  exact Subtype.ext hz

/-- The actual complementary defect is bounded below; no spectral estimate is assumed. -/
theorem complement_defect_bound : ∃ c : ℝ, 0 < c ∧
    ∀ T ∈ complement, ‖T‖ ≤ c * ‖defect T‖ := by
  obtain ⟨c,hc,h⟩ := (defect.toLinearMap.comp complement.subtype).injective_iff_antilipschitz.mp
    complement_defect_injective
  refine ⟨c, hc, fun T hT => ?_⟩
  have hb := h.le_mul_dist ⟨T,hT⟩ 0
  simpa only [dist_zero_right, map_zero, LinearMap.comp_apply, Submodule.subtype_apply,
    ContinuousLinearMap.coe_coe, Submodule.coe_norm] using hb

/-- Exact bracket preservation cannot have a sufficiently small nonzero complement component. -/
theorem complement_rigidity : ∃ r : ℝ, 0 < r ∧ ∀ T ∈ complement, ‖T‖ < r →
    (∀ x y, (1 + T : Operator) ⁅x,y⁆ = ⁅(1 + T : Operator) x,(1 + T : Operator) y⁆) → T = 0 := by
  obtain ⟨c,hc,hbound⟩ := complement_defect_bound
  refine ⟨(c * (‖continuousBracket‖ + 1))⁻¹, inv_pos.mpr (by positivity), ?_⟩
  intro T hT hr hpres
  have hb := hbound T hT
  rw [defect_eq_quadratic_of_preserves T hpres] at hb
  have hq := norm_quadratic_le T
  have hn := norm_nonneg T
  have hcB : 0 < c * (‖continuousBracket‖ + 1) := by positivity
  have hr' : ‖T‖ * (c * (‖continuousBracket‖ + 1)) < 1 :=
    (lt_div_iff₀ hcB).mp (by simpa only [one_div] using hr)
  apply norm_eq_zero.mp
  by_contra hne
  have hp : 0 < ‖T‖ := lt_of_le_of_ne hn (Ne.symm hne)
  have hb' : ‖T‖ ≤ c * (‖continuousBracket‖ * ‖T‖ ^ 2) :=
    hb.trans (mul_le_mul_of_nonneg_left hq hc.le)
  nlinarith [mul_pos hp (sub_pos.mpr hr')]

#check kernel_eq_derivation_image
#check complement_rigidity
assert_pure_kernel defect
assert_pure_kernel kernel_eq_derivation_image
assert_pure_kernel complement_defect_bound
assert_pure_kernel complement_rigidity
#print axioms kernel_eq_derivation_image
#print axioms complement_rigidity
end PhysProof.E8GeckCompactLocalSlice
