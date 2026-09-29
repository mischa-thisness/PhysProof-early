import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM

/-- m7's mutated statement (polarisation with `x`,`y` swapped on the right) is FALSE:
on `H = ℂ`, `E = dirac 0`, `f ≡ 1`, `A = id`, `x = 1`, `y = I` it reads `I = -I`. -/
theorem m7_mutant_false :
    ¬ (∀ (E : BorelPVM ℂ) (f : ℝ → ℂ) (A : ℂ →L[ℂ] ℂ)
        (_hdiag : ∀ v, @inner ℂ ℂ _ v (A v) = ∫ t, f t ∂(scalarPVMMeasureB E v)) (x y : ℂ),
        @inner ℂ ℂ _ x (A y) = offDiagIntegralB E f y x) := by
  intro h
  have hdiag : ∀ v : ℂ, @inner ℂ ℂ _ v ((ContinuousLinearMap.id ℂ ℂ) v)
      = ∫ t, (fun _ : ℝ => (1 : ℂ)) t ∂(scalarPVMMeasureB (dirac 0) v) := by
    intro v
    rw [integral_scalarPVMMeasureB_dirac, ContinuousLinearMap.id_apply,
      RCLike.inner_apply, Complex.mul_conj', Complex.real_smul, mul_one]
    push_cast; ring
  have h1 := h (dirac 0) (fun _ => (1 : ℂ)) (ContinuousLinearMap.id ℂ ℂ) hdiag 1 Complex.I
  rw [offDiagIntegralB_dirac, ContinuousLinearMap.id_apply, one_mul] at h1
  -- h1 : ⟪1, I⟫ = ⟪I, 1⟫  i.e.  I = -I
  simp only [RCLike.inner_apply, map_one, one_mul, Complex.conj_I, mul_one] at h1
  exact Complex.I_ne_zero (by linear_combination h1 / 2)

#print axioms m7_mutant_false
