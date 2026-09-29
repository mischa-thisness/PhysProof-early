import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- m7b's mutated statement (`⟪x, integralBoundedB f x⟫ = −∫ f dμ_x`) is FALSE: with the
landed diagonal read at `dirac 0`, `f ≡ 1`, `x ≠ 0` it forces `‖x‖² = −‖x‖²`. -/
theorem m7b_mutant_false [Nontrivial H] :
    ¬ (∀ (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C)
        (huc : UniformContinuous f) (x : H),
        @inner ℂ H _ x (integralBoundedB E f C hC hf huc x)
          = -∫ t, f t ∂(scalarPVMMeasureB E x)) := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have hf : ∀ t : ℝ, ‖(fun _ : ℝ => (1 : ℂ)) t‖ ≤ 1 := fun t => by simp
  have huc : UniformContinuous (fun _ : ℝ => (1 : ℂ)) := uniformContinuous_const
  have h1 := h (dirac 0) _ 1 zero_le_one hf huc x
  rw [inner_integralBoundedB_self, integral_scalarPVMMeasureB_dirac] at h1
  have h2 : ((‖x‖ * ‖x‖ : ℝ) : ℂ) = 0 := by
    rw [Complex.real_smul, mul_one] at h1
    linear_combination h1 / 2
  have h3 : ‖x‖ * ‖x‖ = 0 := by exact_mod_cast h2
  exact hx0 (norm_eq_zero.mp (mul_self_eq_zero.mp h3))

#print axioms m7b_mutant_false
