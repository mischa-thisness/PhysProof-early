import «META».«s1062-degenerate-witness-reverify».RQ3ClosedConstControl

set_option autoImplicit false

/-! MUTANT (must fail). `closedRel_TConstClosedTypes` with its closedness hypothesis
`ci.type.Closed 0` dropped, i.e. the unrestricted T-CONST for `closedRel`. The main file
proves this statement false (`closedRel_not_TConstUnrestricted`, at `openConstEnv`). The
script is the original's, minus the step that consumed the dropped hypothesis, so the
failure is the missing obligation itself. -/

open PhysProof.S1062Reverify.RQ3 in
example : TConstUnrestricted S919.TargetsMeta.closedRel := by
  intro env n ctx c ci _ _
  refine ⟨trivial, trivial, ?_⟩
