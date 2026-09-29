import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- m4's mutated statement (`⟪x, T_f x⟫ = -∫ f dμ_x` on the domain) is FALSE on every
nontrivial `H`: at `dirac 1`, `idℂ`, `x ≠ 0` it forces `‖x‖² = -‖x‖²`. -/
theorem m4_mutant_false [Nontrivial H] :
    ¬ (∀ (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) (x : H),
        x ∈ unbDomainB E f →
        @inner ℂ H _ x (unbOpB E f hf x) = -∫ t, f t ∂(scalarPVMMeasureB E x)) := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have hD : x ∈ unbDomainB (dirac 1) idℂ := by
    rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
    exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top
  have h1 := h (dirac 1) idℂ idℂ_measurable x hD
  rw [inner_unbOpB_self _ _ _ hD, integral_scalarPVMMeasureB_dirac] at h1
  -- h1 : (‖x‖*‖x‖) • idℂ 1 = -((‖x‖*‖x‖) • idℂ 1)
  have h2 : ((‖x‖ * ‖x‖ : ℝ) : ℂ) = 0 := by
    have hm : idℂ 1 = 1 := by simp [idℂ]
    rw [hm, Complex.real_smul, mul_one] at h1
    linear_combination h1 / 2
  have h3 : ‖x‖ * ‖x‖ = 0 := by exact_mod_cast h2
  exact hx0 (norm_eq_zero.mp (mul_self_eq_zero.mp h3))

#print axioms m4_mutant_false
