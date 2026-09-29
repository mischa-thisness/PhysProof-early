import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- m16's mutated statement (`unbOpB = 2 • offDiagOpB` for bounded symbols) is FALSE:
with the landed `unbOpB_eq_offDiagOpB` it forces `offDiagOpB E f x = 0`, but at
`dirac 0`, `f ≡ 1`, `⟪x, offDiagOpB x⟫ = ‖x‖²`. -/
theorem m16_mutant_false [Nontrivial H] :
    ¬ (∀ (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ) (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
        (x : H), unbOpB E f hf x = (2 : ℂ) • (offDiagOpB E f hf hb) x) := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have hf : Measurable (fun _ : ℝ => (1 : ℂ)) := measurable_const
  have hb : ∀ t : ℝ, ‖(fun _ : ℝ => (1 : ℂ)) t‖ ≤ 1 := fun t => by simp
  have h1 := h (dirac 0) _ 1 hf hb x
  rw [unbOpB_eq_offDiagOpB (dirac 0) _ hf hb x] at h1
  have hzero : (offDiagOpB (dirac 0) _ hf hb) x = 0 := by
    have h2 : (1 : ℂ) • (offDiagOpB (dirac 0) _ hf hb) x = (2 : ℂ) • (offDiagOpB (dirac 0) _ hf hb) x := by
      rw [one_smul]; exact h1
    have h3 : ((1 : ℂ) - 2) • (offDiagOpB (dirac 0) _ hf hb) x = 0 := by
      rw [sub_smul, h2, sub_self]
    have h4 : ((1 : ℂ) - 2) ≠ 0 := by norm_num
    exact (smul_eq_zero.mp h3).resolve_left h4
  have hin := offDiagOpB_inner (dirac 0) _ hf hb x x
  rw [hzero, inner_zero_right, offDiagIntegralB_dirac, one_mul] at hin
  exact hx0 (inner_self_eq_zero.mp hin.symm)

#print axioms m16_mutant_false
