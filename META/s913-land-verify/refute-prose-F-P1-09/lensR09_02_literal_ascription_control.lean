import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-!
refute-prose-F-P1-09, probe 2 (FALSITY CONTROL — expected to FAIL elaboration).

The charter (docs/YANG-MILLS-CONSTRUCTION.md:103) writes, in code font,
  `spectral_correspondenceB : BorelPVM H ≃ {T // T.IsSelfAdjoint}`.
Read as a Lean type ascription of the live declaration, does it hold? If this file
errors with a type mismatch, the charter's ascription is kernel-refuted as a literal
statement of the declaration's type (the finding stands); if it compiles, the finding
is refuted.
-/

namespace PhysProof
open BorelPVM

section
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- The charter's ascription, verbatim modulo the elided subtype carrier.
#check (@spectral_correspondenceB H _ _ _ _ :
  BorelPVM H ≃ {T : UnboundedOperator H // T.IsSelfAdjoint})

-- Same thing as an `example`, so a failure is unambiguous.
example [Nontrivial H] : BorelPVM H ≃ {T : UnboundedOperator H // T.IsSelfAdjoint} :=
  spectral_correspondenceB

end
end PhysProof
