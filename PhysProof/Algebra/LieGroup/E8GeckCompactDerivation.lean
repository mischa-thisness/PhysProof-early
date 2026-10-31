import PhysProof.Algebra.LieGroup.E8GeckCompactAutomorphism
import Mathlib.Algebra.Lie.Derivation.Killing
import Mathlib.Analysis.InnerProductSpace.Adjoint

/-!
# Derivations of the actual compact E8 algebra

Every derivation is uniquely an adjoint action. The resulting genuine Lie
algebra equivalence gives dimension 248. These actions are continuous and
skew-adjoint for the earned negative Killing inner product, and transform
covariantly under the actual automorphism group. No manifold tangent algebra
or exponential map is identified here.
-/

noncomputable section
namespace PhysProof.E8GeckCompactDerivation
open E8GeckCompactAutomorphism E8GeckCompactDual E8SimpleBase
open scoped InnerProductSpace
-- RC2: `LieRing.ofAssociativeRing` is an `@[instance_reducible] def`, no longer a global
-- instance (Mathlib/Algebra/Lie/OfAssociative.lean:45-63); restore the 4.30 instance locally,
-- at the priority 4.30 gave it. Needed for `LieRing (Module.End ℝ Space)` in the proof of
-- `adjointOperator_lie` (`(LieAlgebra.ad ℝ Space).map_lie`). Being file-scoped, it also makes the
-- bracket in that statement elaborate through the 4.30 instance; without it RC2 would pick
-- `Ring.instBracket`, a definitionally equal commutator.
attribute [local instance 100] LieRing.ofAssociativeRing

abbrev Derivation := LieDerivation ℝ Space Space

/-- Nondegeneracy is transferred through the genuine compact-algebra Lie equivalence. -/
instance spaceIsKilling : LieAlgebra.IsKilling ℝ Space := by
  letI : LieAlgebra.IsKilling ℝ Compact := compact_isKilling
  exact toCompact.symm.isKilling

theorem inner_injective : Function.Injective (LieDerivation.ad ℝ Space) :=
  LieDerivation.injective_ad_of_center_eq_bot (LieAlgebra.center_eq_bot ℝ Space)

theorem inner_surjective : Function.Surjective (LieDerivation.ad ℝ Space) :=
  fun D => LieDerivation.IsKilling.exists_eq_ad D

/-- The actual adjoint map is a bijective Lie homomorphism, not just a linear bijection. -/
def innerEquiv : Space ≃ₗ⁅ℝ⁆ Derivation :=
  LieEquiv.ofBijective (LieDerivation.ad ℝ Space) ⟨inner_injective, inner_surjective⟩

@[simp] theorem innerEquiv_apply (x y : Space) : innerEquiv x y = ⁅x,y⁆ := by
  change (LieDerivation.ad ℝ Space x) y = ⁅x,y⁆
  simp

theorem unique_inner (D : Derivation) : ∃! x : Space, LieDerivation.ad ℝ Space x = D :=
  ⟨innerEquiv.symm D, innerEquiv.apply_symm_apply D,
    fun _ hx => inner_injective (hx.trans (innerEquiv.apply_symm_apply D).symm)⟩

instance derivationFinite : Module.Finite ℝ Derivation :=
  Module.Finite.equiv innerEquiv.toLinearEquiv

theorem derivation_dimension : Module.finrank ℝ Derivation = 248 :=
  innerEquiv.toLinearEquiv.finrank_eq.symm.trans space_dimension

/-- Every actual derivation is a continuous linear operator on the Killing-normed copy. -/
def continuousOperator (D : Derivation) : Space →L[ℝ] Space :=
  LinearMap.toContinuousLinearMap D.toLinearMap

@[simp] theorem continuousOperator_apply (D : Derivation) (x : Space) :
    continuousOperator D x = D x := rfl

/-- The adjoint action depends continuously and linearly on its actual generator. -/
def adjointOperator : Space →L[ℝ] Space →L[ℝ] Space := continuousBracket

@[simp] theorem adjointOperator_apply (x y : Space) : adjointOperator x y = ⁅x,y⁆ := rfl

theorem continuousOperator_inner (x : Space) :
    continuousOperator (innerEquiv x) = adjointOperator x := by
  ext y
  exact innerEquiv_apply x y

theorem adjointOperator_lie (x y : Space) :
    adjointOperator ⁅x,y⁆ = ⁅adjointOperator x,adjointOperator y⁆ := by
  ext z
  exact DFunLike.congr_fun ((LieAlgebra.ad ℝ Space).map_lie x y) z

theorem continuous_adjoint : Continuous adjointOperator := adjointOperator.continuous

theorem inner_eq_negative_killing (x y : Space) :
    inner ℝ x y = -killingForm ℝ Space x y := by
  change -killingForm ℝ Compact (toCompact x) (toCompact y) = _
  rw [LieAlgebra.killingForm_of_equiv_apply]

/-- Killing invariance makes the actual adjoint action skew for the positive inner product. -/
theorem adjoint_inner_skew (x y z : Space) :
    inner ℝ (adjointOperator x y) z = -inner ℝ y (adjointOperator x z) := by
  rw [adjointOperator_apply, adjointOperator_apply,
    inner_eq_negative_killing, inner_eq_negative_killing]
  have h := LieModule.traceForm_apply_lie_apply' ℝ Space Space x y z
  change killingForm ℝ Space ⁅x,y⁆ z = -killingForm ℝ Space y ⁅x,z⁆ at h
  linarith

/-- Every derivation has the same skew identity, because innerness was proved. -/
theorem derivation_inner_skew (D : Derivation) (y z : Space) :
    inner ℝ (continuousOperator D y) z = -inner ℝ y (continuousOperator D z) := by
  have h := adjoint_inner_skew (innerEquiv.symm D) y z
  rw [← continuousOperator_inner, innerEquiv.apply_symm_apply] at h
  exact h

/-- The operator adjoint is literally the negative operator in the earned Hilbert structure. -/
theorem derivation_adjoint (D : Derivation) :
    (continuousOperator D).adjoint = -continuousOperator D := by
  symm
  apply (ContinuousLinearMap.eq_adjoint_iff _ _).mpr
  intro y z
  -- RC2: `ContinuousLinearMap.neg_apply` is a deprecated alias of `_root_.neg_apply`
  -- (Mathlib/Topology/Algebra/Module/ContinuousLinearMap/Basic.lean:827).
  simp only [neg_apply, inner_neg_left]
  linarith [derivation_inner_skew D y z]

/-- Actual automorphisms transport both the adjoint generator and its acted-on vector. -/
theorem adjoint_equivariant (g : Aut) (x y : Space) :
    equiv g (adjointOperator x y) = adjointOperator (equiv g x) (equiv g y) :=
  (lieEquiv g).map_lie x y

/-- The same equality as genuine conjugation of continuous operators. -/
theorem adjoint_conjugation (g : Aut) (x : Space) :
    adjointOperator (equiv g x) =
      (equiv g).toContinuousLinearMap ∘L adjointOperator x ∘L
        (equiv g).symm.toContinuousLinearMap := by
  ext y
  have h := adjoint_equivariant g x ((equiv g).symm y)
  simpa only [ContinuousLinearEquiv.apply_symm_apply, ContinuousLinearMap.comp_apply,
    ContinuousLinearEquiv.coe_coe] using h.symm

/-- The actual skew generator expressed through the normed-copy identification. -/
def skewVector : Space := toCompact.symm (compactSkewGenerator (baseIndex 0))

/-- The actual compact Cartan generator in the same copy. -/
def cartanVector : Space := toCompact.symm (compactCartanGenerator (baseIndex 0))

theorem bracket_control : ⁅skewVector,cartanVector⁆ ≠ 0 := by
  intro h
  have h' := congrArg toCompact h
  rw [toCompact.map_lie, map_zero] at h'
  exact compact_nonzero_bracket (baseIndex 0) h'

/-- A concrete adjoint derivation acts nontrivially on an actual Cartan vector. -/
theorem nonzero_derivation_control : innerEquiv skewVector ≠ 0 := by
  intro h
  have h' := DFunLike.congr_fun h cartanVector
  rw [innerEquiv_apply] at h'
  exact bracket_control h'

/-- The identity endomorphism is not a derivation of this actual nonabelian algebra. -/
theorem identity_not_derivation :
    ¬ ∃ D : Derivation, D.toLinearMap = LinearMap.id := by
  rintro ⟨D, hD⟩
  have hd (x : Space) : D x = x := DFunLike.congr_fun hD x
  have hh := D.apply_lie_eq_add skewVector cartanVector
  rw [hd, hd, hd] at hh
  have hz : 0 = ⁅skewVector,cartanVector⁆ :=
    add_left_cancel ((add_zero ⁅skewVector,cartanVector⁆).trans hh)
  exact bracket_control hz.symm

#check innerEquiv
#check unique_inner
#check derivation_adjoint
#check identity_not_derivation

assert_pure_kernel Derivation
assert_pure_kernel spaceIsKilling
assert_pure_kernel inner_injective
assert_pure_kernel inner_surjective
assert_pure_kernel innerEquiv
assert_pure_kernel innerEquiv_apply
assert_pure_kernel unique_inner
assert_pure_kernel derivationFinite
assert_pure_kernel derivation_dimension
assert_pure_kernel continuousOperator
assert_pure_kernel continuousOperator_apply
assert_pure_kernel adjointOperator
assert_pure_kernel adjointOperator_apply
assert_pure_kernel continuousOperator_inner
assert_pure_kernel adjointOperator_lie
assert_pure_kernel continuous_adjoint
assert_pure_kernel inner_eq_negative_killing
assert_pure_kernel adjoint_inner_skew
assert_pure_kernel derivation_inner_skew
assert_pure_kernel derivation_adjoint
assert_pure_kernel adjoint_equivariant
assert_pure_kernel adjoint_conjugation
assert_pure_kernel skewVector
assert_pure_kernel cartanVector
assert_pure_kernel bracket_control
assert_pure_kernel nonzero_derivation_control
assert_pure_kernel identity_not_derivation
#print axioms unique_inner
#print axioms derivation_dimension
#print axioms derivation_adjoint
#print axioms adjoint_conjugation
#print axioms nonzero_derivation_control
#print axioms identity_not_derivation
end PhysProof.E8GeckCompactDerivation
