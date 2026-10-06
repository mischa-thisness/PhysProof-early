import PhysProof.Physics.GUT.Spin10Model
import PhysProof.Algebra.LieGroup.SOConnectivity
set_option autoImplicit false

/-! s919 adversarial verification of the scout's DEGENERATE_TRUE verdict on
    `PhysProof.inclPS_Spin10` (Physics/GUT/Spin10Model.lean:226).

    Part A: the scout's probe (lie-gut/Spin10Model.lean) copied verbatim (namespace renamed).
    Part B: independent checks added by the verifier:
      (B1) verbatim-copy check of the axiom's type, both directions;
      (B2) `1` inhabits the exact elaborated type, written without a helper def;
      (B3) the inhabitant is literally the trivial map;
      (B4) the inhabitant is NOT injective (PatiSalamGroup has a non-identity element),
           so the type does not say "embedding": the degeneracy claim is the right one;
      (B5) pp.explicit print of the elaborated type, to expose instance arguments. -/

noncomputable section

namespace PhysProof.S919LieGutVerify
open PhysProof

open private so_connected so3_no_proper_normal_subgroup matrix_noSmallSubgroups_real
  from PhysProof.Algebra.LieGroup.SOConnectivity

open private baez_huerta_commutative_axiom from PhysProof.Physics.GUT.Spin10Model

/-! ## Part A: scout's probe, verbatim -/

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

example : type_of% @Spin10 = Type := rfl
example : type_of% @Spin10.instGroup = Group Spin10 := rfl
example : type_of% @Spin10.instTopologicalSpace = TopologicalSpace Spin10 := rfl
example : type_of% @Spin10.instCompactSimpleLieGroup = CompactSimpleLieGroup Spin10 := rfl
example : type_of% @inclSU5_Spin10 = (SU5 →* Spin10) := rfl
example : type_of% @inclPS_Spin10 = (PatiSalamGroup →* Spin10) := rfl
example : type_of% @baez_huerta_commutative_axiom =
    (inclSU5_Spin10.comp inclSM = inclPS_Spin10.comp inclSM_PS) := rfl

def inclSU5_trivial : SU5 →* Spin10 := 1
def inclPS_trivial : PatiSalamGroup →* Spin10 := 1
example : type_of% @inclSU5_Spin10 := inclSU5_trivial
example : type_of% @inclPS_Spin10 := inclPS_trivial

structure Spin10Bundle where
  S : Type
  [grp : Group S]
  [top : TopologicalSpace S]
  [cslg : CompactSimpleLieGroup S]
  i : SU5 →* S
  p : PatiSalamGroup →* S
  bh : i.comp inclSM = p.comp inclSM_PS

def original_bundle : Spin10Bundle :=
  @Spin10Bundle.mk Spin10 Spin10.instGroup Spin10.instTopologicalSpace
    Spin10.instCompactSimpleLieGroup inclSU5_Spin10 inclPS_Spin10 baez_huerta_commutative_axiom

def so3_model : Spin10Bundle :=
  @Spin10Bundle.mk (SpecialOrthogonalGroup 3) inferInstance inferInstance so3_compactSimple'
    1 1 (by rw [MonoidHom.one_comp, MonoidHom.one_comp])

/-! ## Part B: verifier's independent checks -/

-- (B1) verbatim copy of the source line `axiom inclPS_Spin10 : PatiSalamGroup →* Spin10`,
-- checked against the original in both directions.
example : PatiSalamGroup →* Spin10 := @PhysProof.inclPS_Spin10
abbrev InclPSStatement : Type := PatiSalamGroup →* Spin10
example : InclPSStatement = type_of% @PhysProof.inclPS_Spin10 := rfl

-- (B2) the exact elaborated type is inhabited by `1`, no helper def in between.
theorem inclPS_type_inhabited : Nonempty (type_of% @PhysProof.inclPS_Spin10) :=
  ⟨(1 : PatiSalamGroup →* Spin10)⟩
example : type_of% @PhysProof.inclPS_Spin10 := (1 : PatiSalamGroup →* Spin10)

-- (B3) the inhabitant is literally the constant-1 map.
theorem inclPS_trivial_apply (x : PatiSalamGroup) : inclPS_trivial x = 1 := rfl

-- (B4) PatiSalamGroup has a non-identity element, so the trivial inhabitant is not injective:
-- the bare `→*` type cannot be what "embedding" means.
def negOneSU2 : Matrix.specialUnitaryGroup (Fin 2) ℂ :=
  ⟨-1, by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    refine ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff, star_neg, star_one, neg_mul_neg, one_mul]
    · rw [Matrix.det_neg]
      simp⟩

def psNontrivialElt : PatiSalamGroup := ((1 : SU4), negOneSU2, (1 : SU2R))

theorem psNontrivialElt_ne_one : psNontrivialElt ≠ 1 := by
  intro h
  have h2 : negOneSU2 = 1 := congrArg (fun p : SU4 × Matrix.specialUnitaryGroup (Fin 2) ℂ × SU2R =>
    p.2.1) h
  have h3 : ((negOneSU2 : Matrix.specialUnitaryGroup (Fin 2) ℂ) : Matrix (Fin 2) (Fin 2) ℂ) 0 0
      = ((1 : Matrix.specialUnitaryGroup (Fin 2) ℂ) : Matrix (Fin 2) (Fin 2) ℂ) 0 0 := by
    rw [h2]
  simp [negOneSU2] at h3
  norm_num at h3

theorem inclPS_trivial_not_injective : ¬ Function.Injective inclPS_trivial := by
  intro hinj
  apply psNontrivialElt_ne_one
  apply hinj
  rw [inclPS_trivial_apply, map_one]

-- (B5) elaborated type with explicit instance arguments.
set_option pp.explicit true in
#check (type_of% @PhysProof.inclPS_Spin10)

end PhysProof.S919LieGutVerify

end

#print axioms PhysProof.S919LieGutVerify.inclSU5_trivial
#print axioms PhysProof.S919LieGutVerify.inclPS_trivial
#print axioms PhysProof.S919LieGutVerify.original_bundle
#print axioms PhysProof.S919LieGutVerify.so3_model
#print axioms PhysProof.S919LieGutVerify.inclPS_type_inhabited
#print axioms PhysProof.S919LieGutVerify.inclPS_trivial_apply
#print axioms PhysProof.S919LieGutVerify.psNontrivialElt_ne_one
#print axioms PhysProof.S919LieGutVerify.inclPS_trivial_not_injective
