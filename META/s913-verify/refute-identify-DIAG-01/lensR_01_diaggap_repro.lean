import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Reproduction of META/s913-verify/identify/lensI_04_diaggap.lean (DIAG-01), plus a
second route to the same identification that goes through the landed
`SpectralMeasure`-generic theorems (§8) instantiated at `diagSpectralMeasure`. If the
second route compiles, the identification of `diagGapOperator` is an INSTANCE of a landed
generic mechanism, not a missing bridge — which bears on the severity, not the truth, of
DIAG-01. -/

open MeasureTheory PhysProof PhysProof.ProjectionValuedMeasure PhysProof.UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {ι : Type*} [Nonempty ι]

#check @diagGapOperator_representsC_raw
#check @diagSpectralMeasure
#check @hasMassGap_exists

/-- Route A (the identify lens's proof, verbatim). -/
theorem diagGapOperator_eq_unbOperatorB_A (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) :
    diagGapOperator b lam M hM
      = BorelPVM.unbOperatorB (diagPVM b lam).toBorelPVM idℂ idℂ_measurable :=
  (eq_of_pvmRepresentsBorel _ _
    ((pvmRepresentsC_iff_pvmRepresentsBorel _ _).mp
      (diagGapOperator_representsC_raw b lam M hM))).trans
    (pvmUnbOperator_eq_unbOperatorB _ _ _)

/-- Route B: the landed generic `SpectralMeasure` mechanism, instantiated at
`diagSpectralMeasure` — the same shape §9 uses for `diagOpMax`. -/
theorem diagGapOperator_eq_unbOperatorB_B (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) :
    diagGapOperator b lam M hM
      = BorelPVM.unbOperatorB (diagPVM b lam).toBorelPVM idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW _ (diagGapOperator_isSelfAdjoint b lam M hM) _
    (SpectralMeasure.representsBW_toBorelPVM _ _ (diagSpectralMeasure b lam M hM))

/-- Route C: the fully generic statement the landing leaves implicit — every operator
carrying a legacy `SpectralMeasure` IS the Borel calculus of that measure's restriction. -/
theorem eq_unbOperatorB_of_spectralMeasure (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) :
    T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW T hsa _
    (SpectralMeasure.representsBW_toBorelPVM T hsa E)

/-- Route B is then a one-word instance of Route C. -/
example (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) :
    diagGapOperator b lam M hM
      = BorelPVM.unbOperatorB (diagPVM b lam).toBorelPVM idℂ idℂ_measurable :=
  eq_unbOperatorB_of_spectralMeasure _ _ (diagSpectralMeasure b lam M hM)

/-- 2. (identify lens, verbatim) bounded diagonal model = `offDiagOpB` of the diagonal PVM. -/
theorem diagOnBasis_eq_offDiagOpB (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) (f : ℝ → ℂ)
    (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (hfc : Continuous f) :
    diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i))
      = BorelPVM.offDiagOpB (diagPVM b lam).toBorelPVM f hfc.measurable hf := by
  rw [← integralBoundedContinuous_diagPVM b lam f C hf hfc,
    ← pvmBorelOp_eq_integralBoundedContinuous (diagPVM b lam) f hC hf hfc ⟨C, hf⟩,
    pvmBorelOp_eq_offDiagOpB]

#print axioms diagGapOperator_eq_unbOperatorB_A
#print axioms diagGapOperator_eq_unbOperatorB_B
#print axioms eq_unbOperatorB_of_spectralMeasure
#print axioms diagOnBasis_eq_offDiagOpB
