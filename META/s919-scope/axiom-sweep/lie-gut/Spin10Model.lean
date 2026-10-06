import PhysProof.Physics.GUT.Spin10Model
import PhysProof.Algebra.LieGroup.SOConnectivity
set_option autoImplicit false

/-! s919 axiom-sweep, group lie-gut: the Spin(10) block of
    `Physics/GUT/Spin10Model.lean` -- `Spin10` (:130), `Spin10.instGroup` (:132),
    `Spin10.instTopologicalSpace` (:133), `Spin10.instCompactSimpleLieGroup` (:138),
    `inclSU5_Spin10` (:214), `inclPS_Spin10` (:226), `baez_huerta_commutative_axiom` (:268).

    (1) the two inclusion axioms are bare `→*` -- no injectivity -- so their types are
        inhabited by the trivial homomorphism `1` (given only the Spin10 group axioms);
    (2) all seven axioms hold simultaneously in the model Spin10 := SO(3),
        inclSU5 := 1, inclPS := 1 (both composites are the trivial hom). -/

noncomputable section

namespace PhysProof.S919LieGut
open PhysProof

open private so_connected so3_no_proper_normal_subgroup matrix_noSmallSubgroups_real
  from PhysProof.Algebra.LieGroup.SOConnectivity

open private baez_huerta_commutative_axiom from PhysProof.Physics.GUT.Spin10Model

/-- Axiom-free compact-simple structure on SO(3) (n = 3 branch of `SOSimple`). -/
theorem so3_compactSimple' : CompactSimpleLieGroup (SpecialOrthogonalGroup 3) where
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

/-! ### (0) exact types of the seven axioms -/
example : type_of% @Spin10 = Type := rfl
example : type_of% @Spin10.instGroup = Group Spin10 := rfl
example : type_of% @Spin10.instTopologicalSpace = TopologicalSpace Spin10 := rfl
example : type_of% @Spin10.instCompactSimpleLieGroup = CompactSimpleLieGroup Spin10 := rfl
example : type_of% @inclSU5_Spin10 = (SU5 →* Spin10) := rfl
example : type_of% @inclPS_Spin10 = (PatiSalamGroup →* Spin10) := rfl
example : type_of% @baez_huerta_commutative_axiom =
    (inclSU5_Spin10.comp inclSM = inclPS_Spin10.comp inclSM_PS) := rfl

/-! ### (1) the inclusion axioms' types are inhabited by the trivial hom -/
def inclSU5_trivial : SU5 →* Spin10 := 1
def inclPS_trivial : PatiSalamGroup →* Spin10 := 1
example : type_of% @inclSU5_Spin10 := inclSU5_trivial
example : type_of% @inclPS_Spin10 := inclPS_trivial

/-! ### (2) joint model of all seven axioms -/

/-- The seven Spin(10) axioms as one bundle; field types mirror the axioms. -/
structure Spin10Bundle where
  S : Type
  [grp : Group S]
  [top : TopologicalSpace S]
  [cslg : CompactSimpleLieGroup S]
  i : SU5 →* S
  p : PatiSalamGroup →* S
  bh : i.comp inclSM = p.comp inclSM_PS

/-- The original axioms inhabit the bundle (copy checked against the originals). -/
def original_bundle : Spin10Bundle :=
  @Spin10Bundle.mk Spin10 Spin10.instGroup Spin10.instTopologicalSpace
    Spin10.instCompactSimpleLieGroup inclSU5_Spin10 inclPS_Spin10 baez_huerta_commutative_axiom

/-- The model: SO(3), both inclusions trivial. No project axiom. -/
def so3_model : Spin10Bundle :=
  @Spin10Bundle.mk (SpecialOrthogonalGroup 3) inferInstance inferInstance so3_compactSimple'
    1 1 (by rw [MonoidHom.one_comp, MonoidHom.one_comp])

end PhysProof.S919LieGut

end

#print axioms PhysProof.S919LieGut.inclSU5_trivial
#print axioms PhysProof.S919LieGut.inclPS_trivial
#print axioms PhysProof.S919LieGut.original_bundle
#print axioms PhysProof.S919LieGut.so3_model
