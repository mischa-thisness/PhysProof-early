/-
lensR_03_b12_b16_chains.lean — refute-identify-I1-CHAINS.
(a) B12 Borel half with ONLY StonesTheorem + BorelGradeUnbounded imported (the two modules
    the docstring says the Stone port must sit above); no ItFromBitBridge, no DOS.
(b) B16: is `specProj T S = offDiagOpB (spectralBorelPVM T) 1_S` a 2-rewrite chain (finding)
    or a 1-lemma chain (spectralBorelPVM_proj is `rfl`)?
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I1-CHAINS/lensR_03_b12_b16_chains.lean
-/
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- B12 Borel half. -/
theorem lensR_spectralUnitaryOp_eq_offDiagOpB {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}
    (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryOp E t
      = BorelPVM.offDiagOpB E.pvm.toBorelPVM (expFun t) (expFun_measurable t)
          (expFun_bdd t).choose_spec := by
  rw [spectralUnitaryOp_eq_pvmBorelOp, ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOpB]

#print axioms lensR_spectralUnitaryOp_eq_offDiagOpB

/-- B16 as a ONE-lemma chain: `spectralBorelPVM_proj` is `rfl`, so `.symm` of
`offDiagOpB_indicator` closes it by `exact`. -/
theorem lensR_specProj_eq_offDiagOpB_exact (T : BoundedSelfAdjoint H) [Nontrivial H]
    (S : Set ℝ) (hS : MeasurableSet S) {C : ℝ}
    (hm : Measurable fun t => S.indicator (fun _ => (1 : ℂ)) t)
    (hb : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ C) :
    RMKSpectral.specProj T S
      = BorelPVM.offDiagOpB (RMKSpectral.spectralBorelPVM T)
          (fun t => S.indicator (fun _ => (1 : ℂ)) t) hm hb :=
  (BorelPVM.offDiagOpB_indicator (RMKSpectral.spectralBorelPVM T) hS hm hb).symm

#print axioms lensR_specProj_eq_offDiagOpB_exact

/-- B16, the finding's 2-rewrite form, for comparison. -/
theorem lensR_specProj_eq_offDiagOpB_rw (T : BoundedSelfAdjoint H) [Nontrivial H]
    (S : Set ℝ) (hS : MeasurableSet S) {C : ℝ}
    (hm : Measurable fun t => S.indicator (fun _ => (1 : ℂ)) t)
    (hb : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ C) :
    RMKSpectral.specProj T S
      = BorelPVM.offDiagOpB (RMKSpectral.spectralBorelPVM T)
          (fun t => S.indicator (fun _ => (1 : ℂ)) t) hm hb := by
  rw [BorelPVM.offDiagOpB_indicator _ hS hm hb, RMKSpectral.spectralBorelPVM_proj]

#print axioms lensR_specProj_eq_offDiagOpB_rw

end PhysProof
