-- Negated control for the s912 detector runs: each of these MUST be flagged.
theorem mutant_cf (Δ : ℝ) (hgap : 0 < Δ) : ∃ x : ℝ, 0 < x := ⟨Δ, hgap⟩

theorem mutant_exfalso (h : (1 : ℕ) = 2) : (3 : ℕ) = 4 := by
  -- vacuous: the hypothesis is unsatisfiable
  exfalso
  omega

theorem mutant_vac : True := trivial
