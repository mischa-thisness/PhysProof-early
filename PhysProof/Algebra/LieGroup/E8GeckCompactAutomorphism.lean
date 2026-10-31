import PhysProof.Algebra.LieGroup.E8GeckCompactSimplicity
import PhysProof.Algebra.LieGroup.OctonionAutomorphismNSS

/-!
# The actual compact E8 algebra automorphism group

The negative Killing form equips a named copy of the actual compact algebra with
an inner product. Its bracket-preserving invertible linear maps form a closed,
compact topological group and have no small subgroups. The identification with
the existing compact algebra preserves its actual bracket. Connectedness and
simplicity of this group are separate obligations.
-/

noncomputable section
namespace PhysProof.E8GeckCompactAutomorphism
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckCompactDual
open E8GeckRealStructure E8GeckCompactComplexification
open Filter
open scoped Topology InnerProductSpace
local instance : DecidableEq Root := Classical.decEq _
-- RC2: `LieRing.ofAssociativeRing` is an `@[instance_reducible] def`, no longer a global
-- instance (Mathlib/Algebra/Lie/OfAssociative.lean:45-63); restore the 4.30 instance locally,
-- at the priority 4.30 gave it. Needed for `LieRing (Matrix Doubled Doubled ℝ)` under
-- `compactAlgebra` and `LieRing (Module.End ℝ Space)` under `LieAlgebra.ad`.
attribute [local instance 100] LieRing.ofAssociativeRing

/-- A named copy permits the earned Killing norm without replacing an existing norm. -/
def Space : Type := Compact
instance spaceLieRing : LieRing Space := inferInstanceAs (LieRing Compact)
instance spaceLieAlgebra : LieAlgebra ℝ Space := inferInstanceAs (LieAlgebra ℝ Compact)
instance spaceFinite : Module.Finite ℝ Space := inferInstanceAs (Module.Finite ℝ Compact)

/-- The copy retains the actual compact algebra, including its Lie bracket. -/
def toCompact : Space ≃ₗ⁅ℝ⁆ Compact := LieEquiv.refl (R := ℝ) (L₁ := Compact)

theorem space_dimension : Module.finrank ℝ Space = 248 := compact_dimension

/-- The previously proved negative Killing form supplies positive definiteness. -/
@[implicit_reducible] def killingCore : InnerProductSpace.Core ℝ Space where
  inner x y := -killingForm ℝ Compact (toCompact x) (toCompact y)
  conj_inner_symm x y := by
    change -killingForm ℝ Compact (toCompact y) (toCompact x) =
      -killingForm ℝ Compact (toCompact x) (toCompact y)
    rw [LieModule.traceForm_comm]
  re_inner_nonneg x := neg_nonneg.mpr (killing_nonpositive (toCompact x))
  add_left x y z := by simp only [map_add, LinearMap.add_apply, neg_add]
  smul_left x y t := by
    simp only [map_smul, LinearMap.smul_apply, smul_eq_mul, conj_trivial]
    ring
  definite x hx := by
    apply toCompact.injective
    rw [map_zero]
    exact (killing_eq_zero_iff (toCompact x)).mp (neg_eq_zero.mp hx)

local instance : InnerProductSpace.Core ℝ Space := killingCore
instance spaceNormedAddCommGroup : NormedAddCommGroup Space :=
  InnerProductSpace.Core.toNormedAddCommGroup (𝕜 := ℝ)
instance spaceInnerProduct : InnerProductSpace ℝ Space :=
  InnerProductSpace.ofCore (inferInstance : PreInnerProductSpace.Core ℝ Space)
instance spaceComplete : CompleteSpace Space := FiniteDimensional.complete ℝ Space

local instance : IsTopologicalAddGroup Compact :=
  inferInstanceAs (IsTopologicalAddGroup compactAlgebra.toSubmodule)
local instance : ContinuousSMul ℝ Compact :=
  inferInstanceAs (ContinuousSMul ℝ compactAlgebra.toSubmodule)

/-- Finite-dimensional continuity identifies the two actual algebra topologies. -/
def toCompactContinuous : Space ≃L[ℝ] Compact := toCompact.toLinearEquiv.toContinuousLinearEquiv

/-- The group consists of actual invertible maps preserving the compact bracket. -/
def automorphismSubgroup : Subgroup (Space →L[ℝ] Space)ˣ where
  carrier := {u | ∀ x y, (u : Space →L[ℝ] Space) ⁅x,y⁆ =
    ⁅(u : Space →L[ℝ] Space) x, (u : Space →L[ℝ] Space) y⁆}
  one_mem' := by intro x y; rfl
  mul_mem' := by
    intro u v hu hv x y
    change u.val (v.val ⁅x,y⁆) = ⁅u.val (v.val x),u.val (v.val y)⁆
    rw [hv, hu]
  inv_mem' := by
    intro u hu x y
    let e := ContinuousLinearEquiv.unitsEquiv ℝ Space u
    apply e.injective
    change e (e.symm ⁅x,y⁆) = e ⁅e.symm x,e.symm y⁆
    have he : ∀ a b, e ⁅a,b⁆ = ⁅e a,e b⁆ := hu
    rw [e.apply_symm_apply, he]
    simp

abbrev Aut := ↥automorphismSubgroup

def equiv (g : Aut) : Space ≃L[ℝ] Space :=
  ContinuousLinearEquiv.unitsEquiv ℝ Space g.val

def lieEquiv (g : Aut) : Space ≃ₗ⁅ℝ⁆ Space where
  __ := (equiv g).toLinearEquiv
  map_lie' := g.property _ _

theorem equiv_inner (g : Aut) (x y : Space) : ⟪equiv g x,equiv g y⟫_ℝ = ⟪x,y⟫_ℝ := by
  change -killingForm ℝ Compact (toCompact (equiv g x)) (toCompact (equiv g y)) =
    -killingForm ℝ Compact (toCompact x) (toCompact y)
  rw [LieAlgebra.killingForm_of_equiv_apply, LieAlgebra.killingForm_of_equiv_apply]
  exact congrArg Neg.neg (LieAlgebra.killingForm_of_equiv_apply (lieEquiv g) x y)

theorem equiv_norm (g : Aut) (x : Space) : ‖equiv g x‖ = ‖x‖ :=
  (LinearMap.norm_map_iff_inner_map_map (equiv g)).mpr (equiv_inner g) x

theorem aut_opNorm_le (g : Aut) : ‖(g.val : Space →L[ℝ] Space)‖ ≤ 1 := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
  intro x
  -- RC2: Lean core `simpa ... using e` now closes against the goal at reducible transparency
  -- (Lean/Elab/Tactic/Simpa.lean:119-121,164-166), where 4.30 used the ambient default; the
  -- coercion `↑↑g x` and `equiv g x` agree only after unfolding `equiv`. `using!` is RC2's
  -- documented opt-in for the 4.30 default-transparency close (Init/Tactics.lean:816).
  simpa only [one_mul] using! (equiv_norm g x).le

/-- Bilinearity and actual finite dimension earn continuity of the Lie bracket. -/
def continuousBracket : Space →L[ℝ] Space →L[ℝ] Space :=
  LinearMap.toContinuousLinearMap
    (LinearMap.toContinuousLinearMap.toLinearMap.comp (LieAlgebra.ad ℝ Space).toLinearMap)

theorem continuous_lie : Continuous (fun p : Space × Space => ⁅p.1,p.2⁆) :=
  continuousBracket.continuous₂

theorem isClosed_automorphismSubgroup :
    IsClosed (automorphismSubgroup : Set (Space →L[ℝ] Space)ˣ) := by
  change IsClosed {u : (Space →L[ℝ] Space)ˣ | ∀ x y,
    (u : Space →L[ℝ] Space) ⁅x,y⁆ = ⁅(u : Space →L[ℝ] Space) x,
      (u : Space →L[ℝ] Space) y⁆}
  -- RC2: `Set.setOf_forall` is a deprecated alias of the identical `Set.ofPred_forall`
  -- (Mathlib/Data/Set/Lattice/Indexed.lean:116,119).
  simp only [Set.ofPred_forall]
  refine isClosed_iInter fun x => isClosed_iInter fun y => ?_
  exact isClosed_eq (Units.continuous_val.clm_apply continuous_const)
    (continuous_lie.comp ((Units.continuous_val.clm_apply continuous_const).prodMk
      (Units.continuous_val.clm_apply continuous_const)))

/-- Both each automorphism and its inverse have operator norm at most one. -/
theorem isCompact_automorphismSubgroup :
    IsCompact (automorphismSubgroup : Set (Space →L[ℝ] Space)ˣ) := by
  let B : Set (Space →L[ℝ] Space) := Metric.closedBall 0 1
  have hB : IsCompact B := isCompact_closedBall _ _
  have hK : IsCompact (B ×ˢ (MulOpposite.op '' B)) :=
    hB.prod (hB.image MulOpposite.continuous_op)
  have hp := Units.isClosedEmbedding_embedProduct.isCompact_preimage hK
  refine hp.of_isClosed_subset isClosed_automorphismSubgroup ?_
  intro u hu
  change (u.val, MulOpposite.op u.inv) ∈ B ×ˢ (MulOpposite.op '' B)
  constructor
  · simpa [B, Metric.mem_closedBall, dist_zero_right] using aut_opNorm_le ⟨u,hu⟩
  · refine ⟨u.inv, ?_, rfl⟩
    simpa [B, Metric.mem_closedBall, dist_zero_right] using aut_opNorm_le ((⟨u,hu⟩ : Aut)⁻¹)

instance autCompactSpace : CompactSpace Aut :=
  isCompact_iff_compactSpace.mp isCompact_automorphismSubgroup
instance autT2Space : T2Space Aut := inferInstance
instance autTopologicalGroup : IsTopologicalGroup Aut := inferInstance

/-- The faithful continuous action transfers the established Banach-algebra NSS theorem. -/
theorem noSmallSubgroups :
    ∃ U ∈ nhds (1 : Aut), ∀ H : Subgroup Aut, (H : Set Aut) ⊆ U → H = ⊥ := by
  let f : Aut →* (Space →L[ℝ] Space) :=
    (Units.coeHom (Space →L[ℝ] Space)).comp automorphismSubgroup.subtype
  have hf : Continuous f := Units.continuous_val.comp continuous_subtype_val
  have hi : Function.Injective f := by
    intro g h he
    exact Subtype.ext (Units.ext he)
  exact RealBanachAlgebra.noSmallSubgroups_of_faithful_hom f hf hi

private theorem realEquivalence_parts (k p : Algebra)
    (hk : k ∈ skewAlgebra) (hp : p ∈ symmetricSpace) :
    realEquivalence (k+p) = element k p hk hp := by
  obtain ⟨hs, ht⟩ := decomposition_unique (k+p) p k hp hk (add_comm k p)
  apply Subtype.ext
  change block (skewPart (k+p)) (symmetricPart (k+p)) = block k p
  rw [← hs, ← ht]

/-- Changing the sign of the actual symmetric summand is initially a linear map. -/
def flipLinear : Compact ≃ₗ[ℝ] Compact :=
  realEquivalence.symm.trans (involution.toLinearEquiv.trans realEquivalence)

theorem flipLinear_element (k p : Algebra)
    (hk : k ∈ skewAlgebra) (hp : p ∈ symmetricSpace) :
    flipLinear (element k p hk hp) = element k (-p) hk (symmetricSpace.neg_mem hp) := by
  change realEquivalence (involution (realEquivalence.symm (element k p hk hp))) = _
  rw [show realEquivalence.symm (element k p hk hp) = k+p from
    realEquivalence.symm_apply_eq.mpr (realEquivalence_parts k p hk hp).symm]
  change realEquivalence (-dagger (k+p)) = _
  change dagger k = -k at hk
  change dagger p = p at hp
  rw [dagger_add, hk, hp, neg_add, neg_neg]
  exact realEquivalence_parts k (-p) hk (symmetricSpace.neg_mem hp)

theorem flipLinear_involutive (x : Compact) : flipLinear (flipLinear x) = x := by
  change realEquivalence (involution (realEquivalence.symm
    (realEquivalence (involution (realEquivalence.symm x))))) = x
  rw [realEquivalence.symm_apply_apply]
  have hi (y : Algebra) : involution (involution y) = y := by
    change -dagger (-dagger y) = y
    rw [dagger_neg, dagger_involutive, neg_neg]
  rw [hi, realEquivalence.apply_symm_apply]

private theorem element_lie (k p l q : Algebra)
    (hk : k ∈ skewAlgebra) (hp : p ∈ symmetricSpace)
    (hl : l ∈ skewAlgebra) (hq : q ∈ symmetricSpace) :
    ⁅element k p hk hp,element l q hl hq⁆ =
      element (⁅k,l⁆ - ⁅p,q⁆) (⁅k,q⁆ + ⁅p,l⁆)
        (skewAlgebra.sub_mem (skewAlgebra.lie_mem hk hl) (symmetric_bracket hp hq))
        (symmetricSpace.add_mem (mixed_bracket hk hq) (by
          rw [← lie_skew]; exact symmetricSpace.neg_mem (mixed_bracket hl hp))) :=
  Subtype.ext (block_lie k p l q)

/-- The actual block bracket earns the sign map's Lie law. -/
theorem flipLinear_lie (x y : Compact) : flipLinear ⁅x,y⁆ = ⁅flipLinear x,flipLinear y⁆ := by
  obtain ⟨k,hk,p,hp,hx⟩ := x.property
  obtain ⟨l,hl,q,hq,hy⟩ := y.property
  have hx' : x = element k p hk hp := Subtype.ext hx
  have hy' : y = element l q hl hq := Subtype.ext hy
  rw [hx', hy', element_lie, flipLinear_element, flipLinear_element, flipLinear_element]
  apply Subtype.ext
  change block (⁅k,l⁆ - ⁅p,q⁆) (-(⁅k,q⁆ + ⁅p,l⁆)) = ⁅block k (-p),block l (-q)⁆
  rw [block_lie]
  simp only [lie_neg, neg_lie, neg_neg, neg_add]

/-- A genuine Lie involution of the normed copy of the actual compact algebra. -/
def flipLieEquiv : Space ≃ₗ⁅ℝ⁆ Space where
  __ := flipLinear
  map_lie' := flipLinear_lie _ _

/-- Every actual Lie equivalence supplies an element of the defined automorphism group. -/
def ofLieEquiv (e : Space ≃ₗ⁅ℝ⁆ Space) : Aut :=
  ⟨(ContinuousLinearEquiv.unitsEquiv ℝ Space).symm
    e.toLinearEquiv.toContinuousLinearEquiv, fun x y => e.map_lie x y⟩

@[simp] theorem equiv_ofLieEquiv (e : Space ≃ₗ⁅ℝ⁆ Space) (x : Space) :
    equiv (ofLieEquiv e) x = e x := rfl

def flipAut : Aut := ofLieEquiv flipLieEquiv

theorem flipAut_square : flipAut * flipAut = 1 := by
  apply Subtype.ext
  apply Units.ext
  ext x
  exact flipLinear_involutive x

/-- The actual compact Cartan direction changes sign. -/
theorem flip_cartan (i : base.support) :
    flipLinear (compactCartanGenerator i) = -compactCartanGenerator i := by
  -- RC2: `compactCartanGenerator` carries `dagger_h i : dagger _ = _` as its membership proof, and
  -- metavariable assignments are now type-checked at `.implicit` (`backward.isDefEq.
  -- respectTransparency.types`, Lean/Meta/ExprDefEq.lean:57-61,666-667), so `rw` cannot
  -- instantiate `flipLinear_element`'s `?hp` with it; restate the unfolded goal with a
  -- membership-typed proof (the same term, re-ascribed).
  have hh : generators.h i ∈ symmetricSpace := dagger_h i
  change flipLinear (element 0 (generators.h i) skewAlgebra.zero_mem hh) =
    -element 0 (generators.h i) skewAlgebra.zero_mem hh
  rw [flipLinear_element]
  apply Subtype.ext
  change block 0 (-generators.h i) = -block 0 (generators.h i)
  simpa only [neg_one_smul, smul_zero] using block_smul (-1) 0 (generators.h i)

/-- The actual compact skew direction is fixed. -/
theorem flip_skew (i : base.support) :
    flipLinear (compactSkewGenerator i) = compactSkewGenerator i := by
  rw [compactSkewGenerator, flipLinear_element]
  apply Subtype.ext
  simp only [element, neg_zero]

theorem flipAut_ne_one : flipAut ≠ 1 := by
  intro h
  have hh := congrArg (fun g : Aut => equiv g (compactCartanGenerator (baseIndex 0))) h
  change flipLinear (compactCartanGenerator (baseIndex 0)) =
    compactCartanGenerator (baseIndex 0) at hh
  rw [flip_cartan] at hh
  have hz : (2 : ℝ) • compactCartanGenerator (baseIndex 0) = 0 := by
    rw [two_smul]
    nth_rw 1 [← hh]
    exact neg_add_cancel _
  exact compactCartanGenerator_ne_zero _ ((smul_eq_zero.mp hz).resolve_left (by norm_num))

/-- Every group element is recovered from its genuine Lie equivalence. -/
theorem ofLieEquiv_lieEquiv (g : Aut) : ofLieEquiv (lieEquiv g) = g := by
  apply Subtype.ext
  apply Units.ext
  ext x
  rfl

theorem lieEquiv_ofLieEquiv (e : Space ≃ₗ⁅ℝ⁆ Space) : lieEquiv (ofLieEquiv e) = e := by
  ext x
  rfl

/-- A concrete nonzero vector has strictly positive Killing norm in the copy. -/
theorem cartan_norm_positive :
    0 < ‖toCompact.symm (compactCartanGenerator (baseIndex 0))‖ := by
  apply norm_pos_iff.mpr
  intro h
  have h' := congrArg toCompact h
  rw [toCompact.apply_symm_apply, map_zero] at h'
  exact compactCartanGenerator_ne_zero _ h'

#check automorphismSubgroup
#check autCompactSpace
#check noSmallSubgroups
#check flipAut_ne_one
#check toCompactContinuous

assert_pure_kernel Space
assert_pure_kernel spaceLieRing
assert_pure_kernel spaceLieAlgebra
assert_pure_kernel spaceFinite
assert_pure_kernel toCompact
assert_pure_kernel space_dimension
assert_pure_kernel killingCore
assert_pure_kernel spaceNormedAddCommGroup
assert_pure_kernel spaceInnerProduct
assert_pure_kernel spaceComplete
assert_pure_kernel toCompactContinuous
assert_pure_kernel automorphismSubgroup
assert_pure_kernel Aut
assert_pure_kernel equiv
assert_pure_kernel lieEquiv
assert_pure_kernel equiv_inner
assert_pure_kernel equiv_norm
assert_pure_kernel aut_opNorm_le
assert_pure_kernel continuousBracket
assert_pure_kernel continuous_lie
assert_pure_kernel isClosed_automorphismSubgroup
assert_pure_kernel isCompact_automorphismSubgroup
assert_pure_kernel autCompactSpace
assert_pure_kernel autT2Space
assert_pure_kernel autTopologicalGroup
assert_pure_kernel noSmallSubgroups
assert_pure_kernel flipLinear
assert_pure_kernel flipLinear_element
assert_pure_kernel flipLinear_involutive
assert_pure_kernel flipLinear_lie
assert_pure_kernel flipLieEquiv
assert_pure_kernel ofLieEquiv
assert_pure_kernel equiv_ofLieEquiv
assert_pure_kernel flipAut
assert_pure_kernel flipAut_square
assert_pure_kernel flip_cartan
assert_pure_kernel flip_skew
assert_pure_kernel flipAut_ne_one
assert_pure_kernel ofLieEquiv_lieEquiv
assert_pure_kernel lieEquiv_ofLieEquiv
assert_pure_kernel cartan_norm_positive
#print axioms toCompactContinuous
#print axioms equiv_inner
#print axioms isCompact_automorphismSubgroup
#print axioms noSmallSubgroups
#print axioms flipLinear_lie
#print axioms flipAut_square
#print axioms flipAut_ne_one
#print axioms ofLieEquiv_lieEquiv
end PhysProof.E8GeckCompactAutomorphism
