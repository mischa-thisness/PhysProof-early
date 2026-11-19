import «META».«s1063-rq4-sign-not-criterion».TransferSignNotCriterion

set_option autoImplicit false

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Control M3 on the symmetry clause. Drop the `PairingSymmetric μ5 A` clause and claim the `ℤ/5` transfer matrix has NO square root at all, by the same route as the twin. The negative form at the test state goes through; the proof must fail exactly at the remaining goal `⊢ PairingSymmetric μ5 A`.
`FiniteGroupSqrtCriterion.lean` proves the negation of the mutant's claim
(`zmod5_has_linear_nonsymmetric_sqrt`: a ℂ-linear square root exists, necessarily not
pairing-symmetric), so the mutant's failure is the claim's falsity showing up at the one
step that needs symmetry.
-/

namespace PhysProof.S1063RQ4.ControlM3

open PhysProof.S1063RQ4

example : ¬ ∃ A : Slice 2 1 G5 → Slice 2 1 G5,
    ∀ ψ, T5 ψ = A (A ψ) := by
  rintro ⟨A, hT⟩
  have h := form_nonneg_of_symmetric_sqrt μ5 T5 A ?_ hT testState
  · exact absurd h (not_le.mpr form_testState_neg)
  · done

end PhysProof.S1063RQ4.ControlM3
