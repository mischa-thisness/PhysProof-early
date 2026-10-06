import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! M1 falsity controls on H = ℂ: each mutated statement is kernel-REFUTED. -/
namespace PhysProof
open StronglyContUnitaryGroup

def StonesProp_m1a (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : Prop :=
  ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H),
    (∀ (G : StronglyContUnitaryGroup H), (Φ.symm G).val.IsSelfAdjoint) ∧
    (∀ (A B : { A : UnboundedOperator H // A.IsSelfAdjoint }), Φ A = Φ B)

def StonesProp_m1b (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : Prop :=
  ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H),
    (∀ (G : StronglyContUnitaryGroup H), ¬ (Φ.symm G).val.IsSelfAdjoint) ∧
    (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }), (Φ A).generator = A.val)

def StonesProp_m1c (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : Prop :=
  ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H),
    (∀ (G : StronglyContUnitaryGroup H), (Φ.symm G).val.IsSelfAdjoint) ∧
    (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }), (Φ A).generator.domain = ⊥)

theorem hℂ : ¬ Subsingleton ℂ := not_subsingleton_iff_nontrivial.mpr inferInstance

theorem phase_trivial_generator_ne :
    phaseGroup.generator ≠ trivialGroup.generator :=
  fun h => phaseGroup_ne_trivialGroup (eq_of_generator_eq _ _ h)

theorem m1a_refuted : ¬ StonesProp_m1a ℂ hℂ := by
  rintro ⟨Φ, -, hconst⟩
  have h := hconst ⟨_, stones_theorem_reverse phaseGroup⟩ ⟨_, stones_theorem_reverse trivialGroup⟩
  exact phase_trivial_generator_ne (congrArg Subtype.val (Φ.injective h))

theorem m1b_refuted : ¬ StonesProp_m1b ℂ hℂ := by
  rintro ⟨Φ, h1, -⟩
  exact h1 trivialGroup (Φ.symm trivialGroup).property

/-- M1b is refuted on EVERY H with any inhabitant of the group type: conjunct 1 of the
landed property is a tautology of the subtype. -/
theorem m1b_refuted_general {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (hH : ¬ Subsingleton H) (G : StronglyContUnitaryGroup H) :
    ¬ StonesProp_m1b H hH := by
  rintro ⟨Φ, h1, -⟩
  exact h1 G (Φ.symm G).property

theorem m1c_refuted : ¬ StonesProp_m1c ℂ hℂ := by
  rintro ⟨Φ, -, hbot⟩
  set A : { A : UnboundedOperator ℂ // A.IsSelfAdjoint } :=
    ⟨_, stones_theorem_reverse trivialGroup⟩
  have hd := (Φ A).generator.domain_dense
  rw [hbot A, Submodule.bot_coe] at hd
  have h1 : (1 : ℂ) ∈ closure ({0} : Set ℂ) := by rw [hd.closure_eq]; trivial
  rw [closure_singleton, Set.mem_singleton_iff] at h1
  exact one_ne_zero h1

#print axioms m1a_refuted
#print axioms m1b_refuted
#print axioms m1b_refuted_general
#print axioms m1c_refuted
end PhysProof
