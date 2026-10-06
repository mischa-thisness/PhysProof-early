import PhysProof.Analysis.UnboundedOperator.StonesTheorem
/-! M1: stones_theorem_bijection_nontrivial_axiom — verbatim _m copy + mutants with the
ORIGINAL proof body. Expected: _m compiles; every mutant errors INSIDE its own declaration. -/
namespace PhysProof

/-- verbatim copy of the landed theorem -/
theorem stones_theorem_bijection_nontrivial_axiom_m
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp _hH
  exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property,
    fun A => stonesEquivB_generator A⟩
#print axioms stones_theorem_bijection_nontrivial_axiom_m

/-- M1a: conjunct 2 mutated to "Φ is constant" -/
def StonesProp_m1a (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : Prop :=
  ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H),
    (∀ (G : StronglyContUnitaryGroup H), (Φ.symm G).val.IsSelfAdjoint) ∧
    (∀ (A B : { A : UnboundedOperator H // A.IsSelfAdjoint }), Φ A = Φ B)

theorem m1a_dies {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : StonesProp_m1a H _hH := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp _hH
  exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property,
    fun A => stonesEquivB_generator A⟩

/-- M1b: conjunct 1 negated -/
def StonesProp_m1b (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : Prop :=
  ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H),
    (∀ (G : StronglyContUnitaryGroup H), ¬ (Φ.symm G).val.IsSelfAdjoint) ∧
    (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }), (Φ A).generator = A.val)

theorem m1b_dies {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : StonesProp_m1b H _hH := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp _hH
  exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property,
    fun A => stonesEquivB_generator A⟩

/-- M1c: conjunct 2 mutated to "generator domain is ⊥" -/
def StonesProp_m1c (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : Prop :=
  ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H),
    (∀ (G : StronglyContUnitaryGroup H), (Φ.symm G).val.IsSelfAdjoint) ∧
    (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }), (Φ A).generator.domain = ⊥)

theorem m1c_dies {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : StonesProp_m1c H _hH := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp _hH
  exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property,
    fun A => stonesEquivB_generator A⟩

end PhysProof
