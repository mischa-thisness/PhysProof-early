import PhysProof.Targets.ItFromBitBridge

/-! PROSE-11 fix, literal shape: `spectralMeasure_supportsSpectrum _ 1 h1 ε hε` with `h1` a
    standalone lemma `(1:ℂ) ∈ numberOperatorMax.spectrum` (no such lemma exists in
    DiagonalOperatorSpectrum; derived here from `numberOperatorMax_spectrum_eq`). -/

namespace PhysProof
open UnboundedOperator

theorem lensX2_one_mem : (1 : ℂ) ∈ numberOperatorMax.spectrum := by
  rw [numberOperatorMax_spectrum_eq]; exact ⟨1, by norm_num⟩

-- Shape A: E := _, h1 passed bare (needs ((1:ℝ):ℂ) ≡ (1:ℂ) by defeq and numberOperatorMax unfolding)
theorem lensX2_shapeA (ε : ℝ) (hε : 0 < ε) :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj (Set.Ioo (1 - ε) (1 + ε))
      ≠ OrthogonalProjection.zero :=
  spectralMeasure_supportsSpectrum _ 1 lensX2_one_mem ε hε

#print axioms lensX2_shapeA
end PhysProof
