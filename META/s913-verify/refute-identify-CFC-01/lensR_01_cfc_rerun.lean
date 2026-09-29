import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! The CFC spelling. `BoundedSelfAdjoint.cfcApply T g` (PVMBridge.lean:296, Mathlib `cfc`)
and the Borel calculus `offDiagOpB (RMKSpectral.spectralBorelPVM T) g` of the RMK-constructed
Borel PVM of `T` are two spellings of `g(T)` at Borel grade, never identified in the tree.
Here: identified on compactly supported continuous real symbols. -/

open MeasureTheory PhysProof PhysProof.BorelPVM PhysProof.RMKSpectral

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

#check @eq_offDiagOpB_of_inner
#check @inner_eq_offDiagIntegralB_of_diag
#check @scalarPVMMeasureB_spectralBorelPVM
#check @diagMeasure_integral
#check @inner_cfc_conj

theorem cfcApply_eq_offDiagOpB_spectralBorelPVM (T : BoundedSelfAdjoint H) [Nontrivial H]
    (g : CompactlySupportedContinuousMap ℝ ℝ) {C : ℝ} (hb : ∀ t, ‖((g t : ℝ) : ℂ)‖ ≤ C) :
    (T.cfcApply ⇑g).toClm
      = offDiagOpB (spectralBorelPVM T) (fun t => ((g t : ℝ) : ℂ))
          (Complex.continuous_ofReal.comp g.continuous).measurable hb := by
  refine eq_offDiagOpB_of_inner _ _ _ hb _
    (inner_eq_offDiagIntegralB_of_diag _ _ _ (fun v => ?_))
  rw [scalarPVMMeasureB_spectralBorelPVM, integral_complex_ofReal, diagMeasure_integral T v g]
  exact (Complex.conj_eq_iff_re.mp (inner_cfc_conj T (⇑g) v v).symm).symm

#print axioms cfcApply_eq_offDiagOpB_spectralBorelPVM
