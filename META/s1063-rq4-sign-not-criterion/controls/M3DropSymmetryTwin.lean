import «META».«s1063-rq4-sign-not-criterion».TransferSignNotCriterion

set_option autoImplicit false

/-!
TWIN of mutant M3 -- EXPECTED TO PASS (control; not part of the evidence build).

Control M3 on the symmetry clause. The twin keeps the `PairingSymmetric μ5 A` clause and closes by the necessity lemma at the rational test state. The mutant differs only in dropping that clause (the hypothesis it fed to the lemma becomes an open goal).
`FiniteGroupSqrtCriterion.lean` proves the negation of the mutant's claim
(`zmod5_has_linear_nonsymmetric_sqrt`: a ℂ-linear square root exists, necessarily not
pairing-symmetric), so the mutant's failure is the claim's falsity showing up at the one
step that needs symmetry.
-/

namespace PhysProof.S1063RQ4.ControlM3

open PhysProof.S1063RQ4

example : ¬ ∃ A : Slice 2 1 G5 → Slice 2 1 G5,
    PairingSymmetric μ5 A ∧ ∀ ψ, T5 ψ = A (A ψ) := by
  rintro ⟨A, hA, hT⟩
  have h := form_nonneg_of_symmetric_sqrt μ5 T5 A hA hT testState
  · exact absurd h (not_le.mpr form_testState_neg)

end PhysProof.S1063RQ4.ControlM3
