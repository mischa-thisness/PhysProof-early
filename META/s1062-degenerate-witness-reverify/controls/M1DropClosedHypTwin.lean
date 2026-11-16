import «META».«s1062-degenerate-witness-reverify».RQ3ClosedConstControl

set_option autoImplicit false

/-! TWIN of `M1DropClosedHyp.lean` (must pass): the same script with the closedness
hypothesis kept and consumed. -/

open PhysProof.S1062Reverify.RQ3 in
example : TConstClosedTypes S919.TargetsMeta.closedRel := by
  intro env n ctx c ci _ _ hcl
  refine ⟨trivial, trivial, ?_⟩
  exact S919.TargetsMeta.VExpr.Closed.mono ci.type (Nat.zero_le _) hcl
