import «META».«s1061-rq4-psd-necessity».TransferSqrtPSDNecessity

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Flip the sign of the action's diagonal preference: claim that the Wilson-like nonnegative
action `twoValued 0 1` (minimised on the diagonal) also has no symmetric square root, by the
same odd-state route as Target 1. Its odd eigenvalue is `(1 - e⁻¹)/2 > 0`, so the final
inequality goal is false and the proof must fail. The same script with the Target 1
action `T2 1 1 0` succeeds (recorded in the receipt), so the failure is the sign, not the
tactic. The main file proves the opposite
(`wilsonLike_action_has_symmetric_sqrt`).
-/

open PhysProof.S1061RQ4

example : ¬ ∃ A : Slice 2 1 G2 → Slice 2 1 G2,
    PairingSymmetric μ2 A ∧ ∀ ψ, T2 1 0 1 ψ = A (A ψ) := by
  apply no_symmetric_sqrt_of_neg_form μ2 (T2 1 0 1) oddState
  rw [form_oddState, Complex.ofReal_re]
  norm_num
  linarith [Real.exp_pos (-1), Real.exp_lt_one_iff.mpr (show (-1 : ℝ) < 0 by norm_num)]
