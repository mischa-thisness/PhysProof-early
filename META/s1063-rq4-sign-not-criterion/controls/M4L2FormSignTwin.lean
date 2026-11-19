import «META».«s1063-rq4-sign-not-criterion».TransferL2NotPositive

set_option autoImplicit false

/-!
TWIN of mutant M4 -- EXPECTED TO PASS (control; not part of the evidence build).

Control M4 on the L² form. Same operator `T5L2` (the in-tree `transferL2` of the `ℤ/5`
model), same state `toL2 testState`, same proof script. The ONLY difference between the
mutant and its twin is the direction of the inequality in the claim: `< 0` in the twin,
`0 ≤` in the mutant. The mutant's claim is what positivity of `T5L2` would give at this
state, and it is false, so the mutant must fail on the arithmetic.
-/

namespace PhysProof.S1063RQ4.ControlM4

open PhysProof.S1063RQ4
open scoped InnerProductSpace

theorem l2_form_sign : (⟪toL2 testState, T5L2 (toL2 testState)⟫_ℂ).re < 0 := by
  rw [inner_toL2, form_testState]
  norm_num

end PhysProof.S1063RQ4.ControlM4
