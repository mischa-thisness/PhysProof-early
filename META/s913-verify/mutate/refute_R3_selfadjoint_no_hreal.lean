import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- m3's mutated statement (`unbOperatorB E f hf` self-adjoint for EVERY measurable `f`)
is FALSE on every nontrivial `H`: at `E = dirac 0`, `f ≡ I` the operator is `I·id`, whose
adjoint value at `x` is `-I x`, so the value clause of `IsSelfAdjoint` forces `x = 0`. -/
theorem m3_mutant_false [Nontrivial H] :
    ¬ (∀ (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f),
        (unbOperatorB E f hf).IsSelfAdjoint) := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  set f : ℝ → ℂ := fun _ => Complex.I with hfdef
  have hf : Measurable f := measurable_const
  have hb : ∀ t, ‖f t‖ ≤ 1 := fun t => by simp [f]
  have hD : ∀ v : H, v ∈ unbDomainB (dirac 0) f := fun v =>
    mem_unbDomainB_of_bounded (dirac 0) hf hb v
  obtain ⟨hdomEq, hval⟩ := h (dirac 0) f hf
  set T : UnboundedOperator H := unbOperatorB (dirac 0) f hf with hT
  have hxdom : x ∈ T.domain := hD x
  have hmem : x ∈ T.adjointDomain := by
    have : x ∈ (T.domain : Set H) := hxdom
    rw [hdomEq] at this
    exact this
  have hspec := (⟨x, hmem⟩ : T.adjointDomain).property.choose_spec
  have hchoose := hval ⟨x, hxdom⟩ hmem
  rw [hchoose] at hspec
  -- hspec : ∀ v : T.domain, ⟪x, T v⟫ = ⟪T x, v⟫
  have h1 := hspec ⟨x, hxdom⟩
  -- Both sides through the defining property at the Dirac PVM.
  have hL : @inner ℂ H _ x (T.toFun ⟨x, hxdom⟩) = Complex.I * @inner ℂ H _ x x := by
    show @inner ℂ H _ x (unbOpB (dirac 0) f hf x) = _
    rw [inner_unbOpB _ _ _ (hD x) (hD x), offDiagIntegralB_dirac]
  have hR : @inner ℂ H _ (T.toFun ⟨x, hxdom⟩) x = -(Complex.I * @inner ℂ H _ x x) := by
    show @inner ℂ H _ (unbOpB (dirac 0) f hf x) x = _
    rw [← inner_conj_symm, inner_unbOpB _ _ _ (hD x) (hD x), offDiagIntegralB_dirac,
      map_mul, Complex.conj_I, inner_conj_symm]
    ring
  rw [hL, hR] at h1
  have h2 : @inner ℂ H _ x x = 0 := by
    apply mul_left_cancel₀ Complex.I_ne_zero
    rw [mul_zero]
    linear_combination h1 / 2
  exact hx0 (inner_self_eq_zero.mp h2)

#print axioms m3_mutant_false
