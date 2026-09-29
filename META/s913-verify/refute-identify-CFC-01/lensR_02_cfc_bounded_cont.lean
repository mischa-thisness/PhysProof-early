import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! Refutation lens for CFC-01: does the identification extend past C_c to every
globally bounded continuous real symbol, using only RMK cutoff bookkeeping? -/

open MeasureTheory PhysProof PhysProof.BorelPVM PhysProof.RMKSpectral

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

#check @cutoff
#check @cutoff_eqOn_ball
#check @spectrum_subset_closedBall
#check @BoundedSelfAdjoint.cfcApply_congr

theorem cfcApply_eq_offDiagOpB_spectralBorelPVM_bddCont (T : BoundedSelfAdjoint H)
    [Nontrivial H] (g : C(ℝ, ℝ)) {C : ℝ} (hb : ∀ t, ‖((g t : ℝ) : ℂ)‖ ≤ C) :
    (T.cfcApply ⇑g).toClm
      = offDiagOpB (spectralBorelPVM T) (fun t => ((g t : ℝ) : ℂ))
          (Complex.continuous_ofReal.comp g.continuous).measurable hb := by
  refine eq_offDiagOpB_of_inner _ _ _ hb _
    (inner_eq_offDiagIntegralB_of_diag _ _ _ (fun v => ?_))
  rw [scalarPVMMeasureB_spectralBorelPVM, integral_complex_ofReal]
  have hcut : ∀ t ∈ Metric.closedBall (0:ℝ) (specRadius T), g t = (g • cutoff T) t := by
    intro t ht
    simp [cutoff_eqOn_ball T ht]
  rw [diagMeasure_integral_congr_ball T v hcut, diagMeasure_integral T v (g • cutoff T)]
  have hop : (T.cfcApply ⇑g).toClm = (T.cfcApply ⇑(g • cutoff T)).toClm := by
    rw [T.cfcApply_congr (g := ⇑(g • cutoff T))
      (fun t ht => hcut t (spectrum_subset_closedBall T ht))]
  rw [hop]
  exact (Complex.conj_eq_iff_re.mp (inner_cfc_conj T _ v v).symm).symm

#print axioms cfcApply_eq_offDiagOpB_spectralBorelPVM_bddCont
