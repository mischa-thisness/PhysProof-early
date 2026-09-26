import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.UnboundedOperator.DyadicAveragedSampling
import PhysProof.Analysis.SpectralTheory.RMKSpectralConstruction
open PhysProof

-- inhabitation witness for BorelPVM ℂ, with its axiom closure
noncomputable def vkWitness : BorelPVM ℂ := (ProjectionValuedMeasure.pointPVM 0).toBorelPVM
theorem vk_nonempty : Nonempty (BorelPVM ℂ) := ⟨vkWitness⟩
#print axioms vkWitness
#print axioms vk_nonempty

-- the law instantiated at the PVM spectral_theoremB constructs
theorem vk_spectral_instance {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (A : BoundedSelfAdjoint H) [Nontrivial H] (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (BorelPVM.offDiagOpB (RMKSpectral.spectralBorelPVM A) f hmf hbf).comp
        (BorelPVM.offDiagOpB (RMKSpectral.spectralBorelPVM A) g hmg hbg)
      = BorelPVM.offDiagOpB (RMKSpectral.spectralBorelPVM A) (fun t => g t * f t) hmp hbp :=
  BorelPVM.offDiagOpB_mul _ f g hmf hbf hmg hbg hmp hbp
#print axioms vk_spectral_instance
#print axioms RMKSpectral.spectralBorelPVM
