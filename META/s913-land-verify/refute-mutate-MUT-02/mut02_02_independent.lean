/- refute-mutate-MUT-02: independent probe of the m01 "swap" mutant of
   `UnboundedOperator.norm_le_of_mem_resolventSet` (Spectrum.lean:213).

   (a) the DIRECTION-reversed mutant `C * ‖(T−z)x‖ ≤ ‖x‖` (exactly gen_mutants.py's m01 edit)
       is TRUE — and it is TRUE even with NO resolvent hypothesis at all (C := 0);
   (b) the OPERAND-swapped reading `‖(T−z)x‖ ≤ C * ‖x‖` (the other thing "swap the
       inequality" could mean) is FALSE: refuted at the unbounded number operator
       N_max = diagOpMax (n ↦ n) on ℓ², z = i ∈ ρ(N_max), on the basis vectors e_k. -/
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum

namespace PhysProof
open UnboundedOperator

/-- (a) The direction-reversed mutant holds for EVERY `T` and `z`, no hypothesis needed. -/
theorem mut02_swap_TRUE_no_hz {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (T : UnboundedOperator H) (z : ℂ) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, C * ‖T.shiftByScalar z x‖ ≤ ‖(x : H)‖ :=
  ⟨0, le_rfl, fun x => by rw [zero_mul]; exact norm_nonneg _⟩

/-- (a') The exact m01 statement (with `hz`), obtained from (a) — an independent proof of
`R01_swap_is_TRUE` that does not use `simp`. -/
theorem mut02_swap_TRUE {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (T : UnboundedOperator H) (z : ℂ) (_hz : z ∈ T.resolventSet) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, C * ‖T.shiftByScalar z x‖ ≤ ‖(x : H)‖ :=
  mut02_swap_TRUE_no_hz T z

/-! ### (b) the operand-swapped reading is FALSE -/

theorem mut02_I_not_mem_closure_natCast :
    Complex.I ∉ _root_.closure (Set.range (fun n : ℕ => (n : ℂ))) := by
  rw [isClosed_range_natCast_complex.closure_eq]
  rintro ⟨n, hn⟩
  have h := congrArg Complex.im hn
  simp at h

theorem mut02_single_mem_maxDomain (lam : ℕ → ℝ) (k : ℕ) (a : ℂ) :
    lp.single 2 k a ∈ maxDomain lam :=
  finiteSupp_le_maxDomain lam (single_mem_finiteSupp k a)

theorem mut02_diagOpMax_shift_single (lam : ℕ → ℝ) (z : ℂ) (k : ℕ) :
    (diagOpMax lam).shiftByScalar z ⟨lp.single 2 k 1, mut02_single_mem_maxDomain lam k 1⟩
      = lp.single 2 k ((lam k : ℂ) - z) := by
  apply lp.ext
  funext j
  change ((diagOpMax lam).toFun ⟨lp.single 2 k 1, mut02_single_mem_maxDomain lam k 1⟩
      - z • (lp.single 2 k (1 : ℂ) : DiagH)) j = _
  rw [lp.coeFn_sub, Pi.sub_apply, diagOpMax_toFun_apply, lp.coeFn_smul, Pi.smul_apply,
    smul_eq_mul]
  by_cases hjk : j = k
  · subst hjk
    simp only [lp.single_apply_self, mul_one]
  · simp only [lp.single_apply_ne _ _ _ hjk, mul_zero, sub_zero]

/-- (b) `‖(T − z)x‖ ≤ C‖x‖` fails for the unbounded self-adjoint number operator at
`z = i ∈ ρ(N_max)`: on `e_k`, `‖(N − i)e_k‖ = |k − i| ≥ k`, unbounded in `k`. -/
theorem mut02_swap_operands_FALSE :
    ¬ (∀ (T : UnboundedOperator DiagH) (z : ℂ), z ∈ T.resolventSet →
        ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, ‖T.shiftByScalar z x‖ ≤ C * ‖(x : DiagH)‖) := by
  intro h
  have hI' : Complex.I ∉ _root_.closure (Set.range (fun k : ℕ => ((k : ℝ) : ℂ))) := by
    simpa only [Complex.ofReal_natCast] using mut02_I_not_mem_closure_natCast
  have hI : Complex.I ∈ (diagOpMax (fun n : ℕ => (n : ℝ))).resolventSet :=
    diagOpMax_mem_resolventSet _ hI'
  obtain ⟨C, _hC0, hC⟩ := h (diagOpMax (fun n : ℕ => (n : ℝ))) Complex.I hI
  obtain ⟨k, hk⟩ := exists_nat_gt C
  have h1 := hC ⟨lp.single 2 k 1, mut02_single_mem_maxDomain (fun n : ℕ => (n : ℝ)) k 1⟩
  rw [mut02_diagOpMax_shift_single] at h1
  have hcoe : ((⟨lp.single 2 k 1, mut02_single_mem_maxDomain (fun n : ℕ => (n : ℝ)) k 1⟩ :
      (diagOpMax (fun n : ℕ => (n : ℝ))).domain) : DiagH) = lp.single 2 k 1 := rfl
  rw [hcoe, lp.norm_single (by norm_num), lp.norm_single (by norm_num), norm_one, mul_one] at h1
  have hre : (k : ℝ) ≤ ‖(((k : ℝ) : ℂ)) - Complex.I‖ := by
    have h2 := Complex.re_le_norm ((((k : ℝ) : ℂ)) - Complex.I)
    simpa using h2
  linarith

end PhysProof

#print axioms PhysProof.mut02_swap_TRUE_no_hz
#print axioms PhysProof.mut02_swap_TRUE
#print axioms PhysProof.mut02_swap_operands_FALSE
