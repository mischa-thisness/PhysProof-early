import «META».«s1063-rq4-sign-not-criterion».TransferSignNotCriterion

set_option autoImplicit false

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Control M2 on the test state. Same action `S5`, same claim (`Re ⟪ψ, T ψ⟫ < 0`) and the
same proof script as `form_testState` / `form_testState_neg` in
`TransferSignNotCriterion.lean`. The ONLY difference between the mutant and its twin is
the line defining `vals`: the rational test values `(1, -4/5, 3/10, 3/10, -4/5)` in the
twin, the constant `(1, 1, 1, 1, 1)` (the Perron mode) in the mutant, where the form is
`141/250 > 0`. The mutant must fail on the arithmetic.
-/

namespace PhysProof.S1063RQ4.ControlM2

open PhysProof.S1063RQ4

/-- MUTANT: the constant state (twin and main file: `(1, -4/5, 3/10, 3/10, -4/5)`). -/
noncomputable def vals : Fin 5 → ℝ := ![1, 1, 1, 1, 1]

theorem form_neg_at_vals : (slicePairing μ5 (realState vals) (T5 (realState vals))).re < 0 := by
  unfold T5
  rw [form_realState]
  simp only [kernel_cfg]
  simp [Fin.sum_univ_five, distTable, vals, kw]
  norm_num

end PhysProof.S1063RQ4.ControlM2
