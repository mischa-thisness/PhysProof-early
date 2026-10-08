import PhysProof.Algebra.LieGroup.Representations
set_option autoImplicit false

/-! P1 (s920 structure census, `LieGroupRep`):
(a) the `smooth` field is content-free: the placeholder axiom proves it for EVERY
    monoid hom, so `LieGroupRep G V ≃ (G →* (V →ₗ[ℂ] V))`;
(b) two reps with the same `ρ` are equal (the smooth field carries no data);
(c) HEALTHY on the `ρ` field: the fundamental rep of SU(2) differs from the trivial rep
    on C^2, and `IsIrreducible` separates them (fundamental irreducible, trivial not). -/

open PhysProof

open private PhysProof.fundamentalRepSU_apply from PhysProof.Algebra.LieGroup.Representations

noncomputable section

namespace S920LieGroupRep

universe u v

/-- (a1) the field's Prop is satisfied by every value of `ρ`. -/
theorem smooth_holds_for_every_hom (G : Type u) (V : Type v) [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V] (ρ : G →* (V →ₗ[ℂ] V)) : LieGroupRepIsSmooth G V ρ :=
  LieGroupRepIsSmooth.placeholder ρ

/-- (b) extensionality on `ρ` alone. -/
theorem ext_of_rho {G : Type u} {V : Type v} [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V] (r s : LieGroupRep G V) (h : r.ρ = s.ρ) : r = s := by
  cases r; cases s; cases h; rfl

/-- (a2) the structure is exactly the type of abstract monoid homs `G →* End V`. -/
def equivHom (G : Type u) (V : Type v) [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V] : LieGroupRep G V ≃ (G →* (V →ₗ[ℂ] V)) where
  toFun r := r.ρ
  invFun ρ := ⟨ρ, LieGroupRepIsSmooth.placeholder ρ⟩
  left_inv r := ext_of_rho _ _ rfl
  right_inv _ := rfl

/-- (a3) the topology on `G` is irrelevant: the same hom is a `LieGroupRep` for the
discrete and for the indiscrete topology alike (one witness, two instances). -/
example (G : Type u) (V : Type v) [Group G] [AddCommGroup V] [Module ℂ V]
    (ρ : G →* (V →ₗ[ℂ] V)) :
    Nonempty (@LieGroupRep G V _ ⊥ _ _) ∧ Nonempty (@LieGroupRep G V _ ⊤ _ _) :=
  ⟨⟨@LieGroupRep.mk G V _ ⊥ _ _ ρ (@LieGroupRepIsSmooth.placeholder G V _ ⊥ _ _ ρ)⟩,
   ⟨@LieGroupRep.mk G V _ ⊤ _ _ ρ (@LieGroupRepIsSmooth.placeholder G V _ ⊤ _ _ ρ)⟩⟩

/-! (c) HEALTHY on `ρ`: two physically distinct inhabitants. -/

/-- `-1 ∈ SU(2)`. -/
def negOne : SpecialUnitaryGroup 2 :=
  ⟨-1, by
    constructor
    · rw [Matrix.conjTranspose_neg, Matrix.conjTranspose_one, neg_mul_neg, one_mul]
    · simp [Matrix.det_neg]⟩

abbrev C2 := EuclideanSpace ℂ (Fin 2)

def e0 : C2 := EuclideanSpace.single 0 (1 : ℂ)

theorem fund_negOne_e0 : (fundamentalRepSU 2).ρ negOne e0 = -e0 := by
  ext i
  rw [PhysProof.fundamentalRepSU_apply]
  fin_cases i <;> simp [e0, negOne, Fin.sum_univ_two, Matrix.one_apply]

theorem e0_ne_zero : e0 ≠ 0 := by
  intro h
  have := congrArg (fun v : C2 => v 0) h
  simp [e0, PiLp.single_apply] at this

theorem fund_ne_trivial :
    fundamentalRepSU 2 ≠ LieGroupRep.trivial (SpecialUnitaryGroup 2) C2 := by
  intro h
  have h1 := fund_negOne_e0
  rw [h] at h1
  -- trivial acts as identity: e0 = -e0 forces e0 = 0
  have h2 : e0 = -e0 := h1
  have : (2 : ℂ) • e0 = 0 := by
    rw [two_smul]; nth_rewrite 2 [h2]; simp
  exact e0_ne_zero ((smul_eq_zero.mp this).resolve_left (by norm_num))

/-- `C2` is not (literally) `PUnit`: it has two distinct elements. -/
theorem C2_ne_PUnit : (C2 : Type) ≠ PUnit := by
  intro h
  have : Subsingleton C2 := h ▸ instSubsingletonPUnit
  exact e0_ne_zero (Subsingleton.elim _ _)

/-- the trivial rep on C^2 is reducible: span{e0} is a proper nonzero invariant subspace. -/
theorem trivial_not_irreducible :
    ¬ (LieGroupRep.trivial (SpecialUnitaryGroup 2) C2).IsIrreducible := by
  intro hirr
  have hinv : ∀ g : SpecialUnitaryGroup 2, ∀ w ∈ Submodule.span ℂ {e0},
      (LieGroupRep.trivial (SpecialUnitaryGroup 2) C2).ρ g w ∈ Submodule.span ℂ {e0} :=
    fun _ w hw => hw
  rcases hirr C2_ne_PUnit _ hinv with hbot | htop
  · have : e0 ∈ Submodule.span ℂ {e0} := Submodule.subset_span rfl
    rw [hbot, Submodule.mem_bot] at this
    exact e0_ne_zero this
  · have hmem : (EuclideanSpace.single 1 (1 : ℂ) : C2) ∈ Submodule.span ℂ {e0} := by
      rw [htop]; trivial
    rcases (Submodule.mem_span_singleton).mp hmem with ⟨a, ha⟩
    have := congrArg (fun v : C2 => v 1) ha
    simp [e0, PiLp.single_apply] at this

/-- The two inhabitants are separated by the advertised `IsIrreducible` predicate. -/
theorem irreducible_separates :
    (fundamentalRepSU 2).IsIrreducible ∧
      ¬ (LieGroupRep.trivial (SpecialUnitaryGroup 2) C2).IsIrreducible :=
  ⟨fundamentalRepSU_irreducible 2 (by norm_num), trivial_not_irreducible⟩

end S920LieGroupRep

end

#print axioms S920LieGroupRep.smooth_holds_for_every_hom
#print axioms S920LieGroupRep.ext_of_rho
#print axioms S920LieGroupRep.equivHom
#print axioms S920LieGroupRep.fund_negOne_e0
#print axioms S920LieGroupRep.fund_ne_trivial
#print axioms S920LieGroupRep.trivial_not_irreducible
#print axioms S920LieGroupRep.irreducible_separates
