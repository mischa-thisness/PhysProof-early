import «META».«s1061-rq4-psd-necessity».TransferSqrtPSDNecessity

/-!
TWIN of mutant M2 -- EXPECTED TO PASS (positive control for the mutant harness).

Identical to `M2DropSymmetry.lean` except that the symmetry clause `PairingSymmetric μ2 A` is
kept in the existential and used to close the last goal. It passes, so M2 fails exactly
because the symmetry clause was dropped.
-/

open PhysProof.S1061RQ4

example : ¬ ∃ A : Slice 2 1 G2 → Slice 2 1 G2, PairingSymmetric μ2 A ∧ ∀ ψ, T2 1 1 0 ψ = A (A ψ) := by
  rintro ⟨A, hA, hT⟩
  have h := form_nonneg_of_symmetric_sqrt μ2 (T2 1 1 0) A ?_ hT oddState
  · rw [form_oddState, Complex.ofReal_re] at h
    have hlt : Real.exp (-1 * 1) < Real.exp (-1 * 0) := Real.exp_lt_exp.mpr (by norm_num)
    exact absurd h (not_le.mpr
      ((fun x y (hxy : x < y) => by linarith : ∀ x y : ℝ, x < y → (x - y) / 2 < 0) _ _ hlt))
  · exact hA
