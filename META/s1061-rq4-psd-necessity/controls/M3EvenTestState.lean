import «META».«s1061-rq4-psd-necessity».TransferSqrtPSDNecessity

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Use the constant (even) test state instead of the odd one for Target 1. The quadratic form
on constants is the even eigenvalue `(e⁻¹ + 1)/2 > 0`, so this state cannot witness the
failure: the choice of the odd state is load-bearing. The closing tactic is the same as
in M1, which succeeds on the odd state (recorded in the receipt).
-/

open PhysProof.S1061RQ4

example : ¬ ∃ A : Slice 2 1 G2 → Slice 2 1 G2,
    PairingSymmetric μ2 A ∧ ∀ ψ, T2 1 1 0 ψ = A (A ψ) := by
  apply no_symmetric_sqrt_of_neg_form μ2 (T2 1 1 0) (fun _ => 1)
  have hm : mean (fun _ => (1 : ℂ)) = 1 := by
    rw [mean_eq, Finset.sum_const, Finset.card_univ, card_cfg, nsmul_eq_mul]
    norm_num
  have h : ∀ V : Cfg, starRingEnd ℂ ((fun _ => (1 : ℂ)) V) * T2 1 1 0 (fun _ => 1) V =
      (((Real.exp (-1 * 1) + Real.exp (-1 * 0)) / 2 : ℝ) : ℂ) := by
    intro V
    rw [T2_apply, hm]
    show starRingEnd ℂ 1 * _ = _
    rw [map_one, one_mul]
    push_cast
    ring
  have hf : slicePairing μ2 (fun _ => 1) (T2 1 1 0 (fun _ => 1)) =
      (((Real.exp (-1 * 1) + Real.exp (-1 * 0)) / 2 : ℝ) : ℂ) := by
    rw [slicePairing_eq, Finset.sum_congr rfl (fun V _ => h V), Finset.sum_const,
      Finset.card_univ, card_cfg, nsmul_eq_mul]
    push_cast
    ring
  rw [hf, Complex.ofReal_re]
  norm_num
  linarith [Real.exp_pos (-1), Real.exp_lt_one_iff.mpr (show (-1 : ℝ) < 0 by norm_num)]
