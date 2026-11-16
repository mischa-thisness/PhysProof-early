import «META».«s1062-degenerate-witness-reverify».RQ3ClosedConstControl

set_option autoImplicit false

/-! MUTANT (must fail). The joint model `wf_TConst_joint_model` with s919's degenerate
empty relation in place of `closedRel`. Its first conjunct is s919's
`isDefEqTheory_empty`; the second is false (`empty_not_TConstClosedTypes`), so the
restricted T-CONST rule has bite and the RQ-3 control needs a non-empty model. -/

open PhysProof.S1062Reverify.RQ3 in
example : S919.TargetsMeta.IsDefEqTheory (fun _ _ _ _ _ _ => False) ∧
    TConstClosedTypes (fun _ _ _ _ _ _ => False) := by
  refine ⟨S919.TargetsMeta.isDefEqTheory_empty, ?_⟩
  intro env n ctx c ci _ _ _
