import «META».«s1061-rq4-psd-necessity».TransferSqrtPSDNecessity

/-!
TWIN of mutant M1 -- EXPECTED TO PASS (positive control for the mutant harness).

Identical to `M1WilsonOddState.lean` except that the action is the Target 1 action
`T2 1 1 0` instead of the Wilson-like `T2 1 0 1`. Same route, same closing tactic. It passes,
so M1's failure is caused by the sign of the odd eigenvalue, not by a weak tactic.
-/

open PhysProof.S1061RQ4

example : ¬ ∃ A : Slice 2 1 G2 → Slice 2 1 G2,
    PairingSymmetric μ2 A ∧ ∀ ψ, T2 1 1 0 ψ = A (A ψ) := by
  apply no_symmetric_sqrt_of_neg_form μ2 (T2 1 1 0) oddState
  rw [form_oddState, Complex.ofReal_re]
  norm_num
  linarith [Real.exp_pos (-1), Real.exp_lt_one_iff.mpr (show (-1 : ℝ) < 0 by norm_num)]
