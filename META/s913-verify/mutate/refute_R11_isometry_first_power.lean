import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- m11's mutated statement (`‖T_f x‖² = ∫ ‖f‖ dμ_x`) is FALSE: at `dirac 2`, `idℂ`,
`x ≠ 0` the landed isometry gives `4‖x‖²` while the mutant gives `2‖x‖²`. -/
theorem m11_mutant_false [Nontrivial H] :
    ¬ (∀ (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) (x : H), x ∈ unbDomainB E f →
        ‖unbOpB E f hf x‖ ^ 2 = ∫ t, ‖f t‖ ∂(scalarPVMMeasureB E x)) := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have hD : x ∈ unbDomainB (dirac 2) idℂ := by
    rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
    exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top
  have h1 := h (dirac 2) idℂ idℂ_measurable x hD
  rw [norm_unbOpB_sq _ _ _ hD] at h1
  -- both sides are real integrals against ‖x‖² • δ₂
  rw [scalarPVMMeasureB_dirac, integral_smul_measure, integral_smul_measure,
    integral_dirac, integral_dirac, ENNReal.toReal_ofReal (mul_self_nonneg _)] at h1
  have h2 : ‖idℂ 2‖ = 2 := by simp [idℂ]
  rw [h2] at h1
  norm_num at h1
  exact hx0 h1

#print axioms m11_mutant_false
