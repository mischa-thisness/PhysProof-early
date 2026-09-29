
/-! ## SKEPTIC S4 / S6 — statement identity with the axiom, binders, shadowing -/

set_option pp.universes true in
#check @PhysProof.stones_theorem_bijection_nontrivial_axiom
set_option pp.universes true in
#check @PhysProof.stones_theorem_bijection_nontrivial_proved

universe u

namespace PhysProof

/-- The proved theorem inhabits the axiom's exact type (defeq, same universe). -/
theorem proved_has_axiom_type : type_of% @stones_theorem_bijection_nontrivial_axiom.{u} :=
  @stones_theorem_bijection_nontrivial_proved.{u}

/-- The axiom inhabits the proved theorem's exact type. -/
theorem axiom_has_proved_type : type_of% @stones_theorem_bijection_nontrivial_proved.{u} :=
  @stones_theorem_bijection_nontrivial_axiom.{u}

/-- The two constants are equal (proof irrelevance requires their types to agree). -/
example : @stones_theorem_bijection_nontrivial_axiom.{u}
    = @stones_theorem_bijection_nontrivial_proved.{u} := rfl

/-- Axiom's binders copied verbatim, body the proved theorem. -/
theorem axiom_statement_from_proved
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH :=
  stones_theorem_bijection_nontrivial_proved _hH

/-- Proved theorem's binders, body the axiom. -/
theorem proved_statement_from_axiom
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH :=
  stones_theorem_bijection_nontrivial_axiom _hH

/-- The tree's downstream API on the property accepts the proved witness. -/
noncomputable def consumer_equiv_check {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (hH : ¬ Subsingleton H) :
    { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H :=
  (stonesBijectionNontrivialProperty_proved hH).equiv

end PhysProof

#print axioms PhysProof.proved_has_axiom_type
#print axioms PhysProof.axiom_has_proved_type
#print axioms PhysProof.stones_theorem_unconditional

/-! ### S6 — binders of the load-bearing declarations -/
#check @PhysProof.stonesEquivB
#check @PhysProof.stoneSpectralPVMB
#check @PhysProof.BorelPVM.stoneGroupB
#check @PhysProof.BorelPVM.generator_stoneGroupB
#check @PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
#check @PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded
#check @PhysProof.BoundedTransformLift.representsBW_lift
#check @PhysProof.stones_theorem_reverse
#print axioms PhysProof.stones_theorem_reverse
#print axioms PhysProof.BoundedTransformLift.representsBW_lift
#print axioms PhysProof.BorelPVM.eq_unbOperatorB_of_representsBW
#print axioms PhysProof.StronglyContUnitaryGroup.generator_isSymmetric

