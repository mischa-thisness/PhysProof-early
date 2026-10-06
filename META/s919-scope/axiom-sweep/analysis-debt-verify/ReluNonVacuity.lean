import PhysProof.Foundations.ComputableAnalysis.CybenkoLemma1

set_option autoImplicit false

/-!
# s919 verifier: the hypotheses of `relu_discriminatory_axiom` minus `hμ` do not force `μ = 0`

Non-vacuity / non-degeneracy check: `K = {0}`, `μ = δ₀` (as a signed measure) satisfies
compactness and both support hypotheses yet is nonzero, and the ramp hypothesis `hμ` FAILS for it
(at `w = 0, b = 1`). So the axiom's conclusion is carried by `hμ`, i.e. the statement is a genuine
discriminatory property, not a consequence of degenerate support hypotheses.
-/

open MeasureTheory PhysProof PhysProof.CybenkoLemma1

noncomputable def jDirac : JordanDecomposition (Fin 1 → ℝ) where
  posPart := Measure.dirac 0
  negPart := 0
  mutuallySingular := Measure.MutuallySingular.zero_right

noncomputable def μDirac : SignedMeasure (Fin 1 → ℝ) := jDirac.toSignedMeasure

theorem μDirac_jordan : μDirac.toJordanDecomposition = jDirac :=
  JordanDecomposition.toJordanDecomposition_toSignedMeasure jDirac

theorem μDirac_ne_zero : μDirac ≠ 0 := by
  intro h
  have h1 := congrArg SignedMeasure.toJordanDecomposition h
  rw [μDirac_jordan, SignedMeasure.toJordanDecomposition_zero] at h1
  have h2 := congrArg JordanDecomposition.posPart h1
  simp [jDirac, JordanDecomposition.zero_posPart] at h2

theorem μDirac_support :
    IsCompact ({0} : Set (Fin 1 → ℝ)) ∧
    μDirac.toJordanDecomposition.posPart ({0} : Set (Fin 1 → ℝ))ᶜ = 0 ∧
    μDirac.toJordanDecomposition.negPart ({0} : Set (Fin 1 → ℝ))ᶜ = 0 := by
  refine ⟨isCompact_singleton, ?_, ?_⟩
  · rw [μDirac_jordan]; simp [jDirac]
  · rw [μDirac_jordan]; simp [jDirac]

theorem μDirac_hμ_fails :
    ¬ (∀ w : Fin 1 → ℝ, ∀ b : ℝ,
      ∫ x, reluRamp w b x ∂(μDirac.toJordanDecomposition.posPart)
        - ∫ x, reluRamp w b x ∂(μDirac.toJordanDecomposition.negPart) = 0) := by
  intro h
  have := h 0 1
  rw [μDirac_jordan] at this
  simp [jDirac, reluRamp, relu] at this

#print axioms μDirac_ne_zero
#print axioms μDirac_support
#print axioms μDirac_hμ_fails
