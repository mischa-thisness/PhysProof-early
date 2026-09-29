import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- m7c's mutated statement (`integralBoundedB = adjoint (offDiagOpB)`) is FALSE: with the
landed identification it makes `offDiagOpB f` self-adjoint for `f ≡ I`, i.e.
`I‖x‖² = −I‖x‖²`. -/
theorem m7c_mutant_false [Nontrivial H] :
    ¬ (∀ (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C)
        (huc : UniformContinuous f),
        integralBoundedB E f C hC hf huc
          = ContinuousLinearMap.adjoint (offDiagOpB E f huc.continuous.measurable hf)) := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have hf : ∀ t : ℝ, ‖(fun _ : ℝ => Complex.I) t‖ ≤ 1 := fun t => by simp
  have huc : UniformContinuous (fun _ : ℝ => Complex.I) := uniformContinuous_const
  have h1 := (integralBoundedB_eq_offDiagOpB (dirac (H := H) 0) _ 1 zero_le_one hf huc).symm.trans
    (h (dirac (H := H) 0) _ 1 zero_le_one hf huc)
  have h2 := congrArg (fun L : H →L[ℂ] H => @inner ℂ H _ x (L x)) h1
  simp only [ContinuousLinearMap.adjoint_inner_right] at h2
  -- h2 : ⟪x, A x⟫ = ⟪A x, x⟫
  rw [offDiagOpB_inner, ← inner_conj_symm, offDiagOpB_inner, offDiagIntegralB_dirac] at h2
  -- h2 : I * ⟪x,x⟫ = conj (I * ⟪x,x⟫)
  simp only [map_mul, Complex.conj_I, inner_conj_symm] at h2
  have h3 : @inner ℂ H _ x x = 0 := by
    apply mul_left_cancel₀ Complex.I_ne_zero
    rw [mul_zero]
    linear_combination h2 / 2
  exact hx0 (inner_self_eq_zero.mp h3)

#print axioms m7c_mutant_false
