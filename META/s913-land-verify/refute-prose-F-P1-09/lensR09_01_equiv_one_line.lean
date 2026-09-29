import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-!
refute-prose-F-P1-09, probe 1 (expected GREEN).

Question: is the declaration `spectral_correspondenceB` a `Function.Bijective` proposition
(as the finding claims), and is the charter's `BorelPVM H ≃ {T // T.IsSelfAdjoint}` type
inhabited from it in one line (so the finding's "content-equivalent via Equiv.ofBijective"
remark is correct and the defect is wording-only)?
-/

namespace PhysProof
open BorelPVM

section
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- 1. The live type of the declaration.
#check @BorelPVM.spectral_correspondenceB

-- 2. It is a Prop-valued statement: its type lives in `Prop`.
example [Nontrivial H] :
    (Function.Bijective (fun E : BorelPVM H =>
      (⟨unbOperatorB E idℂ idℂ_measurable,
        unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real⟩ :
        {T : UnboundedOperator H // T.IsSelfAdjoint})) : Prop) :=
  spectral_correspondenceB

-- 3. The charter's `≃` type is inhabited from the declaration in ONE line.
/-- The Equiv the charter names, built from the bijection the tree actually has. -/
noncomputable def spectralCorrespondenceB_equiv [Nontrivial H] :
    BorelPVM H ≃ {T : UnboundedOperator H // T.IsSelfAdjoint} :=
  Equiv.ofBijective _ spectral_correspondenceB

#check @spectralCorrespondenceB_equiv

-- 4. Its forward map is definitionally `E ↦ ∫ λ dE`.
example [Nontrivial H] (E : BorelPVM H) :
    (spectralCorrespondenceB_equiv E).1 = unbOperatorB E idℂ idℂ_measurable := rfl

-- 5. Conversely an Equiv of that type yields the Bijective statement (content-equivalence
--    both ways, so the two spellings carry the same mathematics).
example [Nontrivial H]
    (e : BorelPVM H ≃ {T : UnboundedOperator H // T.IsSelfAdjoint})
    (he : ∀ E, (e E).1 = unbOperatorB E idℂ idℂ_measurable) :
    Function.Bijective (fun E : BorelPVM H =>
      (⟨unbOperatorB E idℂ idℂ_measurable,
        unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real⟩ :
        {T : UnboundedOperator H // T.IsSelfAdjoint})) := by
  have : (fun E : BorelPVM H =>
      (⟨unbOperatorB E idℂ idℂ_measurable,
        unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real⟩ :
        {T : UnboundedOperator H // T.IsSelfAdjoint})) = e := by
    funext E; exact Subtype.ext (he E).symm
  rw [this]; exact e.bijective

end
end PhysProof

#print axioms PhysProof.BorelPVM.spectral_correspondenceB
#print axioms PhysProof.spectralCorrespondenceB_equiv
