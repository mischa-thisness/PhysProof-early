import PhysProof.Algebra.LieGroup.SOConnectivity
set_option autoImplicit false

/-! s919 axiom-sweep, group lie-gut: the fresh-type axioms G₂ / E₈ (+ 4 instance
    axioms each) in `Algebra/LieGroup/SOConnectivity.lean:3246-3304`.

    Question: is there a model? `CompactSimpleLieGroup` never mentions a dimension,
    rank, Dynkin type or anything else that would separate G₂ / E₈ from SO(3), so
    SO(3) -- whose compact-simple structure is proved in-tree for n = 3 without
    `son_simple_axiom` -- should satisfy every one of the five axioms.

    We (1) build an axiom-free `CompactSimpleLieGroup (SpecialOrthogonalGroup 3)`
    from the in-tree private lemmas (n = 3 branch only), (2) define a bundle
    structure whose fields are EXACTLY the five axiom types, (3) check the bundle is
    inhabited by the original axioms (ties the copy to the originals), and (4)
    inhabit it with SO(3). Also: `instT2SpaceG₂` / `instT2SpaceE₈` are derivable from
    the compact-simple axiom's own `t2` field. -/

noncomputable section

namespace PhysProof.S919LieGutVerifyE8
open PhysProof

open private so_connected so3_no_proper_normal_subgroup matrix_noSmallSubgroups_real
  from PhysProof.Algebra.LieGroup.SOConnectivity

/-- Axiom-free compact-simple structure on SO(3): the n = 3 branch of the in-tree
    `SOSimple` instance, with no `son_simple_axiom` in the term. -/
theorem so3_compactSimple : CompactSimpleLieGroup (SpecialOrthogonalGroup 3) where
  topGroup := instIsTopologicalGroupSO 3
  compact := inferInstance
  t2 := instT2SpaceSubtype
  connected := so_connected 3 (by omega)
  non_abelian := so_non_abelian 3 le_rfl
  simple := by
    intro N hN _ _
    by_cases hbot : N = ⊥
    · exact Or.inl hbot
    · exact Or.inr (so3_no_proper_normal_subgroup N hN hbot)
  noSmallSubgroups := by
    obtain ⟨U_mat, hU_nhds, hU_triv⟩ := matrix_noSmallSubgroups_real 3
    refine ⟨Subtype.val ⁻¹' U_mat,
      continuous_subtype_val.continuousAt.preimage_mem_nhds (by
        convert hU_nhds using 1), ?_⟩
    intro H hH_sub
    ext g
    simp only [Subgroup.mem_bot]
    constructor
    · intro hg_mem
      have hval_pow : ∀ k : ℕ, (g ^ k).val = g.val ^ k := by
        intro k; induction k with
        | zero => rfl
        | succ k ih => rw [pow_succ, pow_succ]; exact congr_arg (· * g.val) ih
      have hpow : ∀ k : ℕ, g.val ^ k ∈ U_mat := by
        intro k
        have hk_sub := hH_sub (H.pow_mem hg_mem k)
        rw [Set.mem_preimage, hval_pow] at hk_sub
        exact hk_sub
      exact Subtype.ext (hU_triv g.val hpow)
    · intro h; rw [h]; exact H.one_mem

/-- The five fresh-type axioms, as one bundle. Field order and binder order mirror
    the axioms: a `Type`, its `TopologicalSpace`, its `Group`, its `T2Space`, and
    `CompactSimpleLieGroup` over those two instances. -/
structure ExceptionalBundle where
  carrier : Type
  top : TopologicalSpace carrier
  grp : Group carrier
  t2 : @T2Space carrier top
  cslg : @CompactSimpleLieGroup carrier top grp

/-- The original G₂ axioms inhabit the bundle (copy checked against originals). -/
def g2_bundle : ExceptionalBundle :=
  ⟨G₂, instTopologicalSpaceG₂, instGroupG₂, instT2SpaceG₂, instCompactSimpleLieGroupG₂⟩

/-- The original E₈ axioms inhabit the bundle. -/
def e8_bundle : ExceptionalBundle :=
  ⟨E₈, instTopologicalSpaceE₈, instGroupE₈, instT2SpaceE₈, instCompactSimpleLieGroupE₈⟩

/-- The model: SO(3) with its in-tree instances, no project axiom. -/
def so3_bundle : ExceptionalBundle :=
  ⟨SpecialOrthogonalGroup 3, inferInstance, inferInstance, instT2SpaceSubtype,
    so3_compactSimple⟩

/-- Exact axiom types, each inhabited by the SO(3) model (so the five G₂ axioms --
    and, identically, the five E₈ axioms -- hold simultaneously when G₂ := SO(3)). -/
theorem g2_axioms_have_model :
    ∃ (T : Type) (top : TopologicalSpace T) (grp : Group T),
      @T2Space T top ∧ @CompactSimpleLieGroup T top grp :=
  ⟨SpecialOrthogonalGroup 3, inferInstance, inferInstance, instT2SpaceSubtype,
    so3_compactSimple⟩

/-- `instT2SpaceG₂` is redundant: it is the `t2` field of `instCompactSimpleLieGroupG₂`
    (whose type does not mention any `T2Space` instance). -/
theorem instT2SpaceG₂_from_cslg : T2Space G₂ :=
  (instCompactSimpleLieGroupG₂ : CompactSimpleLieGroup G₂).t2

theorem instT2SpaceE₈_from_cslg : T2Space E₈ :=
  (instCompactSimpleLieGroupE₈ : CompactSimpleLieGroup E₈).t2

-- exact-type checks
example : type_of% @instT2SpaceG₂ := instT2SpaceG₂_from_cslg
example : type_of% @instT2SpaceE₈ := instT2SpaceE₈_from_cslg

/-- The SO(3) model is not distinguishable from G₂ / E₈ by anything in the class:
    `lieDim` is literally the same number for SO(3), G₂ and E₈ (s918 lieDim). -/
theorem lieDim_g2_eq_so3 :
    @lieDim G₂ _ _ instCompactSimpleLieGroupG₂ =
      @lieDim (SpecialOrthogonalGroup 3) _ _ so3_compactSimple := rfl

/-- Retirement warning: the instance axioms cannot be retired one at a time. E.g.
    `TopologicalSpace G₂` alone is inhabited (by `⊥`), but no group with the discrete
    topology is compact-simple (connected + discrete forces a subsingleton, hence
    abelian). So replacing `instTopologicalSpaceG₂` by `⊥` while keeping
    `instCompactSimpleLieGroupG₂` would make the axiom set inconsistent. -/
theorem not_cslg_of_discrete (T : Type) [Group T] :
    ¬ @CompactSimpleLieGroup T ⊥ _ := by
  intro h
  letI : TopologicalSpace T := ⊥
  haveI : DiscreteTopology T := ⟨rfl⟩
  haveI : ConnectedSpace T := h.connected
  apply h.non_abelian
  intro g k
  have hsub : Subsingleton T := by
    constructor
    intro a b
    exact PreconnectedSpace.trivial_of_discrete.elim a b
  exact Subsingleton.elim _ _

end PhysProof.S919LieGutVerifyE8

end

#print axioms PhysProof.S919LieGutVerifyE8.so3_compactSimple
#print axioms PhysProof.S919LieGutVerifyE8.so3_bundle
#print axioms PhysProof.S919LieGutVerifyE8.g2_axioms_have_model
#print axioms PhysProof.S919LieGutVerifyE8.g2_bundle
#print axioms PhysProof.S919LieGutVerifyE8.e8_bundle
#print axioms PhysProof.S919LieGutVerifyE8.instT2SpaceG₂_from_cslg
#print axioms PhysProof.S919LieGutVerifyE8.instT2SpaceE₈_from_cslg
#print axioms PhysProof.S919LieGutVerifyE8.lieDim_g2_eq_so3
#print axioms PhysProof.S919LieGutVerifyE8.not_cslg_of_discrete
