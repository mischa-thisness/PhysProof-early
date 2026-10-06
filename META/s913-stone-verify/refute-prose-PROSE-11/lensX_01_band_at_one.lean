import PhysProof.Targets.ItFromBitBridge

/-! Refuter probe for PROSE-11: does the suggested fix compile?
    (a) `1 ∈ σ(N_max)` from `numberOperatorMax_spectrum_eq`;
    (b) every band around 1 carries spectral mass, via `spectralMeasure_supportsSpectrum`
        applied to `diagOpMaxSpectralMeasure`. -/

namespace PhysProof
open UnboundedOperator

theorem lensX_numberOperatorMax_one_mem_spectrum : (1 : ℂ) ∈ numberOperatorMax.spectrum := by
  rw [numberOperatorMax_spectrum_eq]
  exact ⟨1, by norm_num⟩

theorem lensX_numberOperatorMax_band_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj (Set.Ioo (1 - ε) (1 + ε))
      ≠ OrthogonalProjection.zero :=
  spectralMeasure_supportsSpectrum (diagOpMaxSpectralMeasure _ _) 1
    (by rw [Complex.ofReal_one]; exact lensX_numberOperatorMax_one_mem_spectrum) ε hε

#print axioms lensX_numberOperatorMax_one_mem_spectrum
#print axioms lensX_numberOperatorMax_band_one_ne_zero

end PhysProof
