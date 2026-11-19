import «META».«s1062-degenerate-witness-reverify».RQ3ClosedConstControl

set_option autoImplicit false

/-! TWIN of `M2EmptyJointModel.lean` (must pass): the same shape with `closedRel`. -/

open PhysProof.S1062Reverify.RQ3 in
example : S919.TargetsMeta.IsDefEqTheory S919.TargetsMeta.closedRel ∧
    TConstClosedTypes S919.TargetsMeta.closedRel := by
  refine ⟨S919.TargetsMeta.isDefEqTheory_closed, ?_⟩
  exact closedRel_TConstClosedTypes
