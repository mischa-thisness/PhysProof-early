
/-! ## MUTATION CONTROL for unit "bijection"

The headline `stonesBijectionNontrivialProperty_proved` unfolded, with its third conjunct
mutated from `∀ A, (Φ A).generator = A.val` to `∀ A B, (Φ A).generator = B.val`
("the generator of Φ A is every self-adjoint operator"). Expected: the deliverable's
proof script FAILS on the mutant, and the mutant is KERNEL-REFUTED on `H = ℂ` via the two
distinct groups of the "uniq" unit. -/

namespace PhysProof

section StoneBijectionB

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

noncomputable abbrev stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) : BorelPVM H :=
  BoundedTransformLift.spectralBorelPVMUnbounded A.val A.property

theorem val_eq_unbOperatorB_stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    A.val = BorelPVM.unbOperatorB (stoneSpectralPVMB A) idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW A.val A.property _
    (BoundedTransformLift.representsBW_lift A.val A.property)

theorem generator_stoneGroupB_stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (BorelPVM.stoneGroupB (stoneSpectralPVMB A)).generator = A.val := by
  rw [BorelPVM.generator_stoneGroupB]
  exact (val_eq_unbOperatorB_stoneSpectralPVMB A).symm

noncomputable def stonesEquivB [Nontrivial H] :
    { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H where
  toFun A := BorelPVM.stoneGroupB (stoneSpectralPVMB A)
  invFun G := ⟨G.generator, stones_theorem_reverse G⟩
  left_inv A := Subtype.ext (generator_stoneGroupB_stoneSpectralPVMB A)
  right_inv G := StronglyContUnitaryGroup.eq_of_generator_eq _ G
    (generator_stoneGroupB_stoneSpectralPVMB ⟨G.generator, stones_theorem_reverse G⟩)

theorem stonesEquivB_generator [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (stonesEquivB A).generator = A.val :=
  generator_stoneGroupB_stoneSpectralPVMB A

/-- MUTANT of the headline: third conjunct `∀ A B, (Φ A).generator = B.val`.
Same proof script as the deliverable. EXPECTED TO FAIL. -/
theorem stonesBijectionNontrivialProperty_MUTANT (hH : ¬ Subsingleton H) :
    ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H),
      (∀ (G : StronglyContUnitaryGroup H), (Φ.symm G).val.IsSelfAdjoint) ∧
      (∀ (A B : { A : UnboundedOperator H // A.IsSelfAdjoint }), (Φ A).generator = B.val) := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp hH
  exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property,
    fun A B => stonesEquivB_generator A⟩

end StoneBijectionB

/-- KERNEL REFUTATION of the mutated statement on `H = ℂ`: the phase group and the
trivial group have distinct generators (else they would be equal by
`eq_of_generator_eq`), but the mutant forces `(Φ A₁).generator` to equal both. -/
theorem stonesBijectionNontrivialProperty_MUTANT_refuted :
    ¬ ∃ (Φ : { A : UnboundedOperator ℂ // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup ℂ),
      (∀ (G : StronglyContUnitaryGroup ℂ), (Φ.symm G).val.IsSelfAdjoint) ∧
      (∀ (A B : { A : UnboundedOperator ℂ // A.IsSelfAdjoint }), (Φ A).generator = B.val) := by
  rintro ⟨Φ, -, hΦ⟩
  let A₁ : { A : UnboundedOperator ℂ // A.IsSelfAdjoint } :=
    ⟨StronglyContUnitaryGroup.phaseGroup.generator, stones_theorem_reverse _⟩
  let A₂ : { A : UnboundedOperator ℂ // A.IsSelfAdjoint } :=
    ⟨StronglyContUnitaryGroup.trivialGroup.generator, stones_theorem_reverse _⟩
  have h1 : (Φ A₁).generator = A₁.val := hΦ A₁ A₁
  have h2 : (Φ A₁).generator = A₂.val := hΦ A₁ A₂
  have hgen : StronglyContUnitaryGroup.phaseGroup.generator =
      StronglyContUnitaryGroup.trivialGroup.generator := h1.symm.trans h2
  exact StronglyContUnitaryGroup.phaseGroup_ne_trivialGroup
    (StronglyContUnitaryGroup.eq_of_generator_eq _ _ hgen)

end PhysProof

#print axioms PhysProof.stonesBijectionNontrivialProperty_MUTANT
#print axioms PhysProof.stonesBijectionNontrivialProperty_MUTANT_refuted
