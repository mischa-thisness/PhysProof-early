
/-! ## (g) The Stone bijection at Borel grade (unit "bijection")

Assembly of the three s913 units into the retirement target of
`stones_theorem_bijection_nontrivial_axiom`:

* forward map: `A ↦ stoneGroupB (spectralBorelPVMUnbounded A hsa)`, the Borel-grade Stone
  group of THE Borel PVM of `A` (`BoundedTransformLift.representsBW_lift`);
* backward map: `G ↦ ⟨G.generator, stones_theorem_reverse G⟩`;
* `left_inv`: `generator (stoneGroupB E_A) = unbOperatorB E_A idℂ = A`
  (`generator_stoneGroupB` + `eq_unbOperatorB_of_representsBW`);
* `right_inv`: the group `stoneGroupB E_{gen G}` has generator `gen G`, so it IS `G`
  by group-from-generator uniqueness (`StronglyContUnitaryGroup.eq_of_generator_eq`).

`stonesBijectionNontrivialProperty_proved` packages the equivalence as
`StonesBijectionNontrivialProperty H hH`; `stones_theorem_bijection_nontrivial_proved`
restates the axiom's binders and conclusion verbatim. Both are pure kernel — no
`stones_theorem_bijection_nontrivial_axiom` in their axiom lists. -/

namespace PhysProof

section StoneBijectionB

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The Borel PVM of a self-adjoint operator, as produced by the bounded-transform lift. -/
noncomputable abbrev stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) : BorelPVM H :=
  BoundedTransformLift.spectralBorelPVMUnbounded A.val A.property

/-- **`A = ∫ λ dE_A`** for the lifted Borel PVM of a self-adjoint `A`. -/
theorem val_eq_unbOperatorB_stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    A.val = BorelPVM.unbOperatorB (stoneSpectralPVMB A) idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW A.val A.property _
    (BoundedTransformLift.representsBW_lift A.val A.property)

/-- **The generator of the Borel-grade Stone group of `E_A` is `A`.** -/
theorem generator_stoneGroupB_stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (BorelPVM.stoneGroupB (stoneSpectralPVMB A)).generator = A.val := by
  rw [BorelPVM.generator_stoneGroupB]
  exact (val_eq_unbOperatorB_stoneSpectralPVMB A).symm

/-- **The Stone bijection at Borel grade**: self-adjoint operators `≃` strongly continuous
one-parameter unitary groups, `A ↦ e^{itA} := ∫ e^{itλ} dE_A(λ)`, inverse `G ↦ generator G`. -/
noncomputable def stonesEquivB [Nontrivial H] :
    { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H where
  toFun A := BorelPVM.stoneGroupB (stoneSpectralPVMB A)
  invFun G := ⟨G.generator, stones_theorem_reverse G⟩
  left_inv A := Subtype.ext (generator_stoneGroupB_stoneSpectralPVMB A)
  right_inv G := StronglyContUnitaryGroup.eq_of_generator_eq _ G
    (generator_stoneGroupB_stoneSpectralPVMB ⟨G.generator, stones_theorem_reverse G⟩)

theorem stonesEquivB_apply [Nontrivial H] (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    stonesEquivB A = BorelPVM.stoneGroupB (stoneSpectralPVMB A) := rfl

theorem stonesEquivB_symm_apply [Nontrivial H] (G : StronglyContUnitaryGroup H) :
    (stonesEquivB.symm G).val = G.generator := rfl

/-- The generator of `stonesEquivB A` is `A`. -/
theorem stonesEquivB_generator [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (stonesEquivB A).generator = A.val :=
  generator_stoneGroupB_stoneSpectralPVMB A

/-- **Stone's theorem, bijection form, proved** (the retirement target of
`stones_theorem_bijection_nontrivial_axiom`): on a non-subsingleton Hilbert space there is
an equivalence `Φ` between self-adjoint operators and strongly continuous unitary groups
whose inverse lands in self-adjoint operators and whose forward image of `A` has generator
`A`. -/
theorem stonesBijectionNontrivialProperty_proved (hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H hH := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp hH
  exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property, fun A => stonesEquivB_generator A⟩

end StoneBijectionB

/-- **Literal retirement check**: the statement of `stones_theorem_bijection_nontrivial_axiom`
(binders and conclusion copied verbatim from `StonesTheorem.lean`), proved. -/
theorem stones_theorem_bijection_nontrivial_proved
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH :=
  stonesBijectionNontrivialProperty_proved _hH

/-! ### Inline checks for (g) -/

section Checks

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The proved statement has the axiom's type, definitionally. -/
example (hH : ¬ Subsingleton H) : StonesBijectionNontrivialProperty H hH :=
  stones_theorem_bijection_nontrivial_proved hH

/-- The round trip on the group side is the identity. -/
example [Nontrivial H] (G : StronglyContUnitaryGroup H) :
    stonesEquivB (stonesEquivB.symm G) = G := stonesEquivB.apply_symm_apply G

/-- The round trip on the operator side is the identity. -/
example [Nontrivial H] (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    stonesEquivB.symm (stonesEquivB A) = A := stonesEquivB.symm_apply_apply A

/-- Non-degeneracy on `ℂ`: the two distinct groups of the "uniq" unit have distinct
generators, so the operator side of the bijection has at least two inhabitants. -/
example : StronglyContUnitaryGroup.phaseGroup.generator ≠
    StronglyContUnitaryGroup.trivialGroup.generator := fun h =>
  StronglyContUnitaryGroup.phaseGroup_ne_trivialGroup
    (StronglyContUnitaryGroup.eq_of_generator_eq _ _ h)

end Checks

end PhysProof

#print axioms PhysProof.stonesEquivB
#print axioms PhysProof.stonesEquivB_generator
#print axioms PhysProof.stonesBijectionNontrivialProperty_proved
#print axioms PhysProof.stones_theorem_bijection_nontrivial_proved
