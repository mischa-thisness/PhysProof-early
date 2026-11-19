import «META».«s1063-rq4-sign-not-criterion».TransferSignNotCriterion

set_option autoImplicit false

/-!
VALUE WITNESS for mutant M1 -- EXPECTED TO PASS (control; not part of the evidence build).

This file repeats the mutant's definitions (weight `1 / 2`) and proves the exact value of
the form there, `+1213/62500`, so the mutant's failure is shown to be the arithmetic.
Control M1 on the weight. Same action shape `s(dist)` on `ℤ/5`, same rational test state,
same claim (`Re ⟪ψ, T ψ⟫ < 0`) and the same proof script as `form_testState_neg` in
`TransferSignNotCriterion.lean`. The ONLY difference between the mutant and its twin is
the line defining `w1`, the kernel weight at distance one: `9 / 10` in the twin, `1 / 2`
in the mutant. With `1/2` the test-state form is `+1213/62500 > 0`, so the claim is false
and the mutant must fail on the arithmetic, not on a type.
-/

namespace PhysProof.S1063RQ4.ControlM1Value

open PhysProof.S1063RQ4

/-- The kernel weight at distance one. MUTANT: `1 / 2` (twin and main file: `9 / 10`). -/
noncomputable def w1 : ℝ := 1 / 2

noncomputable def sActW (n : ℕ) : ℝ :=
  if n = 0 then 0 else if n = 1 then -Real.log w1 else -Real.log (1 / 100)

noncomputable def SW (U V : Cfg5) : ℝ := sActW (cdist U V)

lemma kernelW (i j : Fin 5) : Real.exp (-1 * SW (cfg i) (cfg j)) =
    if distTable i j = 0 then 1 else if distTable i j = 1 then w1 else 1 / 100 := by
  unfold SW sActW cdist
  rw [pos_cfg, pos_cfg, zdist_table]
  split_ifs
  · simp
  · rw [neg_one_mul, neg_neg, Real.exp_log (by norm_num [w1])]
  · rw [neg_one_mul, neg_neg, Real.exp_log (by norm_num)]

theorem form_testStateW : (slicePairing μ5 testState (TT 1 SW testState)).re = 1213 / 62500 := by
  unfold testState
  rw [form_realState]
  simp only [kernelW]
  simp [Fin.sum_univ_five, distTable, testVals, w1]
  norm_num

end PhysProof.S1063RQ4.ControlM1Value
