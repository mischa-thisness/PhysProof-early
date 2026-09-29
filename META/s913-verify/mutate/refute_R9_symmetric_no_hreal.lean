import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- m9's mutated statement (symmetry of `unbOpB` for every measurable symbol) is FALSE:
at `dirac 0`, `f ≡ I`, `x = y ≠ 0` it reads `−I‖x‖² = I‖x‖²`. -/
theorem m9_mutant_false [Nontrivial H] :
    ¬ (∀ (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) (x y : H),
        x ∈ unbDomainB E f → y ∈ unbDomainB E f →
        @inner ℂ H _ (unbOpB E f hf x) y = @inner ℂ H _ x (unbOpB E f hf y)) := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  set f : ℝ → ℂ := fun _ => Complex.I with hfdef
  have hf : Measurable f := measurable_const
  have hb : ∀ t, ‖f t‖ ≤ 1 := fun t => by simp [f]
  have hD : ∀ v : H, v ∈ unbDomainB (dirac 0) f := fun v =>
    mem_unbDomainB_of_bounded (dirac 0) hf hb v
  have h1 := h (dirac 0) f hf x x (hD x) (hD x)
  rw [← inner_conj_symm, inner_unbOpB _ _ _ (hD x) (hD x), offDiagIntegralB_dirac] at h1
  -- h1 : conj (f 0 * ⟪x,x⟫) = f 0 * ⟪x,x⟫  with f 0 = I
  simp only [f, map_mul, Complex.conj_I, inner_conj_symm] at h1
  have h2 : @inner ℂ H _ x x = 0 := by
    apply mul_left_cancel₀ Complex.I_ne_zero
    rw [mul_zero]
    linear_combination -h1 / 2
  exact hx0 (inner_self_eq_zero.mp h2)

#print axioms m9_mutant_false
