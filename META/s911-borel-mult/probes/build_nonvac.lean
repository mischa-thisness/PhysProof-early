import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.UnboundedOperator.DyadicAveragedSampling
import PhysProof.Analysis.SpectralTheory.RMKSpectralConstruction
open PhysProof
-- The mutant-refutation controls quantify over `E : BorelPVM ℂ`; the type is inhabited:
example : Nonempty (BorelPVM ℂ) := ⟨(ProjectionValuedMeasure.pointPVM 0).toBorelPVM⟩
-- The headline law applies to the PVM spectral_theoremB constructs (not a restriction):
#check @RMKSpectral.spectralBorelPVM
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (A : BoundedSelfAdjoint H) [Nontrivial H] (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (BorelPVM.offDiagOpB (RMKSpectral.spectralBorelPVM A) f hmf hbf).comp
        (BorelPVM.offDiagOpB (RMKSpectral.spectralBorelPVM A) g hmg hbg)
      = BorelPVM.offDiagOpB (RMKSpectral.spectralBorelPVM A) (fun t => g t * f t) hmp hbp :=
  BorelPVM.offDiagOpB_mul _ f g hmf hbf hmg hbg hmp hbp
