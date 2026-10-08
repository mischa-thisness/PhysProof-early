import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Foundations.Awareness.Rich
import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

noncomputable section
open PhysProof
namespace PhysProof.FrozenCapstones

theorem it_from_bit (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
    bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [1] := PhysProof.it_from_bit spec fuel hfuel

theorem rich_awareness : Awareness.IsAwareRich Awareness.physproofRichSystem := Awareness.physproof_isAwareRich

theorem nelson {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsym : T.IsSymmetric)
    (hdense : UnboundedOperator.HasDenseAnalyticVectors T) : T.IsEssSelfAdjoint := UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom T hsym hdense

theorem stone {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] :
    ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H),
      (∀ G : StronglyContUnitaryGroup H, (Φ.symm G).val.IsSelfAdjoint) ∧
      (∀ A : { A : UnboundedOperator H // A.IsSelfAdjoint }, (Φ A).generator = A.val) := PhysProof.stones_theorem_unconditional

end PhysProof.FrozenCapstones
