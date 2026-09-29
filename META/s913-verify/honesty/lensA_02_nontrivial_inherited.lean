/-
Honesty lens, s913 verify. Task item 1: is `[Nontrivial H]` on `spectral_theoremB_operator`
and `spectral_correspondenceB` needed, or merely inherited from `spectral_theoremB`?
Answer: merely inherited. On a subsingleton `H` both `BorelPVM H` and `UnboundedOperator H`
are subsingletons, so both statements hold there trivially; a case split removes the binder.
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory PhysProof PhysProof.BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem orthogonalProjection_subsingleton [Subsingleton H] :
    Subsingleton (OrthogonalProjection H) :=
  ⟨fun P Q => by
    cases P; cases Q
    congr 1
    ext x
    exact Subsingleton.elim _ _⟩

theorem borelPVM_subsingleton [Subsingleton H] : Subsingleton (BorelPVM H) :=
  ⟨fun E₁ E₂ => by
    haveI := orthogonalProjection_subsingleton (H := H)
    cases E₁; cases E₂
    congr 1
    funext S hS
    exact Subsingleton.elim _ _⟩

theorem unboundedOperator_subsingleton [Subsingleton H] :
    Subsingleton (UnboundedOperator H) :=
  ⟨fun S T => UnboundedOperator.ext (by
    ext p
    have hp : p = 0 := Subsingleton.elim p 0
    subst hp
    exact iff_of_true (Submodule.zero_mem _) (Submodule.zero_mem _))⟩

/-- `spectral_correspondenceB` with the `[Nontrivial H]` binder removed. -/
theorem spectral_correspondenceB_noNontrivial :
    Function.Bijective (fun E : BorelPVM H =>
      (⟨unbOperatorB E idℂ idℂ_measurable,
        unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real⟩ :
        {T : UnboundedOperator H // T.IsSelfAdjoint})) := by
  rcases subsingleton_or_nontrivial H with hs | hn
  · haveI := borelPVM_subsingleton (H := H)
    haveI := unboundedOperator_subsingleton (H := H)
    exact ⟨fun E₁ E₂ _ => Subsingleton.elim _ _,
      fun T => ⟨dirac 1, Subtype.ext (Subsingleton.elim _ _)⟩⟩
  · exact spectral_correspondenceB

/-- `spectral_theoremB_operator` with the `[Nontrivial H]` binder removed. -/
theorem spectral_theoremB_operator_noNontrivial (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) :
    ∃! E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧
      T = unbOperatorB E idℂ idℂ_measurable := by
  rcases subsingleton_or_nontrivial H with hs | hn
  · haveI := borelPVM_subsingleton (H := H)
    haveI := unboundedOperator_subsingleton (H := H)
    refine ⟨dirac 1, ⟨?_, Subsingleton.elim _ _⟩, fun E' _ => Subsingleton.elim _ _⟩
    exact representsBW_of_eq_unbOperatorB T hsa _ (Subsingleton.elim _ _)
  · exact spectral_theoremB_operator T hsa

/-- And the negative control `idOp_ne_unbOperatorB_dirac_neg` genuinely NEEDS its
`[Nontrivial H]`: on a subsingleton `H` the two operators are equal. So that binder is
not inherited noise — it is a true hypothesis. -/
theorem idOp_eq_unbOperatorB_dirac_neg_of_subsingleton [Subsingleton H] :
    UnboundedOperator.idOp (H := H) = unbOperatorB (dirac (-1)) idℂ idℂ_measurable := by
  haveI := unboundedOperator_subsingleton (H := H)
  exact Subsingleton.elim _ _

#print axioms spectral_correspondenceB_noNontrivial
#print axioms spectral_theoremB_operator_noNontrivial
#print axioms idOp_eq_unbOperatorB_dirac_neg_of_subsingleton
