import PhysProof.Algebra.LieGroup.E8GeckCompactLocalSlice
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.GroupTheory.Subgroup.Simple
import Mathlib.Topology.Algebra.OpenSubgroup

/-!
# Normal subgroups of the actual compact E8 identity component

The span of the actual differences x-gx is invariant under the identity component.
Actual exponential derivatives turn it into a Lie ideal. Commutator curves and
the earned local slice will supply the group-level openness argument.
The original opaque E8 interfaces are unchanged.
-/

noncomputable section
namespace PhysProof.E8GeckCompactGroupSimplicity
open E8GeckCompactAutomorphism E8GeckCompactDerivation E8GeckCompactExponential
open E8GeckCompactLocalSlice
open scoped Topology

abbrev Group := IdentityAut

instance spaceSimple : LieAlgebra.IsSimple ℝ Space := by
  letI : LieAlgebra.IsSimple ℝ E8GeckCompactDual.Compact := E8GeckCompactSimplicity.isSimple
  exact inferInstanceAs (LieAlgebra.IsSimple ℝ E8GeckCompactDual.Compact)

/-- The actual faithful action of the actual identity-component subgroup. -/
def act (g : Group) : Space ≃L[ℝ] Space := equiv g.val

@[simp] theorem act_one (x : Space) : act 1 x = x := rfl
@[simp] theorem act_mul (g h : Group) (x : Space) : act (g * h) x = act g (act h x) := rfl
@[simp] theorem act_inv_apply (g : Group) (x : Space) : act g⁻¹ (act g x) = x :=
  (act g).symm_apply_apply x

theorem act_injective : Function.Injective act := by
  intro g h he
  apply Subtype.ext
  apply Subtype.ext
  apply Units.ext
  ext x
  exact DFunLike.congr_fun he x

/-- Earned exponentials live in the actual identity component for every real parameter. -/
def expIdentity (x : Space) (t : ℝ) : Group :=
  ⟨expAut (innerEquiv x) t, expAut_mem_identityComponent _ _⟩

@[simp] theorem act_expIdentity (x : Space) (t : ℝ) (y : Space) :
    act (expIdentity x t) y = expOperator (innerEquiv x) t y := rfl

/-- Differences from actual subgroup elements, with no closure or density assumption. -/
def differences (N : Subgroup Group) : Set Space :=
  {y | ∃ g : Group, g ∈ N ∧ ∃ x : Space, y = x - act g x}

def differenceSpan (N : Subgroup Group) : Submodule ℝ Space :=
  Submodule.span ℝ (differences N)

theorem difference_mem (N : Subgroup Group) (g : Group) (hg : g ∈ N) (x : Space) :
    x - act g x ∈ differenceSpan N := Submodule.subset_span ⟨g, hg, x, rfl⟩

theorem differenceSpan_invariant (N : Subgroup Group) [N.Normal] (g : Group)
    {w : Space} (hw : w ∈ differenceSpan N) : act g w ∈ differenceSpan N := by
  induction hw using Submodule.span_induction with
  | mem y hy =>
    obtain ⟨h, hh, x, rfl⟩ := hy
    have hm := difference_mem N (g * h * g⁻¹) (Subgroup.Normal.conj_mem inferInstance h hh g)
      (act g x)
    simpa only [map_sub, act_mul, act_inv_apply] using hm
  | zero => simpa only [map_zero] using (differenceSpan N).zero_mem
  | add x y _ _ hx hy => simpa only [map_add] using (differenceSpan N).add_mem hx hy
  | smul c x _ hx => simpa only [map_smul] using (differenceSpan N).smul_mem c hx

/-- Closedness of the finite-dimensional span allows genuine exponential derivatives inside it. -/
theorem differenceSpan_lie (N : Subgroup Group) [N.Normal] (a w : Space)
    (hw : w ∈ differenceSpan N) : ⁅a, w⁆ ∈ differenceSpan N := by
  have hd : HasDerivAt (fun t : ℝ => expOperator (innerEquiv a) t w) ⁅a, w⁆ 0 := by
    simpa only [expOperator_zero, ContinuousLinearMap.one_apply, innerEquiv_apply] using
      hasDerivAt_expOperator_apply (innerEquiv a) w 0
  apply (differenceSpan N).closed_of_finiteDimensional.mem_of_tendsto hd.tendsto_slope_zero
  filter_upwards [] with t
  simp only [zero_add, expOperator_zero, ContinuousLinearMap.one_apply]
  apply (differenceSpan N).smul_mem
  apply (differenceSpan N).sub_mem _ hw
  exact differenceSpan_invariant N (expIdentity a t) hw

/-- Normality has now earned a genuine Lie ideal of the actual compact algebra. -/
def differenceIdeal (N : Subgroup Group) [N.Normal] : LieIdeal ℝ Space where
  __ := differenceSpan N
  lie_mem {x y} hy := differenceSpan_lie N x y hy

theorem differenceSpan_ne_bot (N : Subgroup Group) (hN : N ≠ ⊥) : differenceSpan N ≠ ⊥ := by
  intro hW
  apply hN
  apply le_antisymm ?_ bot_le
  intro g hg
  rw [Subgroup.mem_bot]
  apply act_injective
  ext x
  have hm := difference_mem N g hg x
  rw [hW, Submodule.mem_bot] at hm
  exact (sub_eq_zero.mp hm).symm

/-- Every nontrivial normal subgroup supplies actual differences spanning the full algebra. -/
theorem differences_span_top (N : Subgroup Group) [N.Normal] (hN : N ≠ ⊥) :
    differenceSpan N = ⊤ := by
  rcases LieAlgebra.IsSimple.eq_bot_or_eq_top (differenceIdeal N) with h | h
  · have hz := congrArg LieSubmodule.toSubmodule h
    exact False.elim (differenceSpan_ne_bot N hN hz)
  · exact congrArg LieSubmodule.toSubmodule h

#check differenceSpan_lie
#check differences_span_top
assert_pure_kernel differenceSpan_lie
assert_pure_kernel differences_span_top
#print axioms differenceSpan_lie
#print axioms differences_span_top
end PhysProof.E8GeckCompactGroupSimplicity
