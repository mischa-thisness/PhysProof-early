import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Targets.ItFromBitBridge

open PhysProof

-- The fix's prose drops the [Nontrivial H] binder of toBorelPVM_eq_lift. The axiom has no such
-- binder. Is the axiom's conclusion free in the subsingleton case, so the binder costs nothing?
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    [Subsingleton H] (P : OrthogonalProjection H) : P = OrthogonalProjection.zero := by
  cases P; cases (OrthogonalProjection.zero : OrthogonalProjection H)
  congr 1
  ext x
  exact Subsingleton.elim _ _
