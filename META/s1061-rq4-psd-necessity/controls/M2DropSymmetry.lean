import «META».«s1061-rq4-psd-necessity».TransferSqrtPSDNecessity

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Drop the symmetry clause: claim that the nonnegative action `twoValued 1 0` admits NO square
root at all. The necessity lemma needs `PairingSymmetric μ2 A`; the first bullet (the
negative odd eigenvalue) goes through, and the proof fails exactly at the symmetry goal.
The main file proves the negation of this mutant
(`nonneg_action_has_linear_nonsymmetric_sqrt`: a ℂ-linear, non-symmetric root exists).
-/

open PhysProof.S1061RQ4

example : ¬ ∃ A : Slice 2 1 G2 → Slice 2 1 G2, ∀ ψ, T2 1 1 0 ψ = A (A ψ) := by
  rintro ⟨A, hT⟩
  have h := form_nonneg_of_symmetric_sqrt μ2 (T2 1 1 0) A ?_ hT oddState
  · rw [form_oddState, Complex.ofReal_re] at h
    have hlt : Real.exp (-1 * 1) < Real.exp (-1 * 0) := Real.exp_lt_exp.mpr (by norm_num)
    exact absurd h (not_le.mpr
      ((fun x y (hxy : x < y) => by linarith : ∀ x y : ℝ, x < y → (x - y) / 2 < 0) _ _ hlt))
  · done
