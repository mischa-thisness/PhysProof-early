/- lensR_05_cfc_composition.lean — refute-I4-HEADER: the header's :8 says the Mathlib CFC spelling is
"proved to be this same calculus" (the UNBOUNDED calculus unbOperatorB). The identify lens notes the
landed §11 theorem identifies CFC with the BOUNDED offDiagOpB only, "not composed with
unbOperatorB_eq_ofContinuousLinearMap (not needed)". This probe checks whether the composition is a
two-rewrite one-liner (then the nuance is correctly info) or blocked (then :8 overclaims). -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- `∫ g dE_T` (unbounded calculus, RMK PVM of a bounded self-adjoint `T`) IS Mathlib's `g(T)`
lifted to an unbounded operator, for every bounded continuous real `g`. -/
theorem lensR_unbOperatorB_spectralBorelPVM_eq_cfcApply (T : BoundedSelfAdjoint H) [Nontrivial H]
    (g : C(ℝ, ℝ)) {C : ℝ} (hb : ∀ t, ‖((g t : ℝ) : ℂ)‖ ≤ C) :
    BorelPVM.unbOperatorB (RMKSpectral.spectralBorelPVM T) (fun t => ((g t : ℝ) : ℂ))
        (Complex.continuous_ofReal.comp g.continuous).measurable
      = UnboundedOperator.ofContinuousLinearMap (T.cfcApply ⇑g).toClm := by
  rw [BorelPVM.unbOperatorB_eq_ofContinuousLinearMap _ _ _ hb,
      BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM T g hb]

#print axioms lensR_unbOperatorB_spectralBorelPVM_eq_cfcApply
