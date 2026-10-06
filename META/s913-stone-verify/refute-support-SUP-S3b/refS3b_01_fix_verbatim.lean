-- Refuter probe 1: the SUGGESTED FIX of SUP-S3b, verbatim, in the target file's context
-- (namespace PhysProof, open Set, `open UnboundedOperator in`, import = the file's own imports
-- are already in ItFromBitBridge; we import the file itself so its lemmas are visible).
import PhysProof.Targets.ItFromBitBridge

set_option autoImplicit false

namespace PhysProof

open Set

open UnboundedOperator in
theorem numberOperatorMax_spectralMeasure_band_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj (Set.Ioo (1 - ε) (1 + ε))
      ≠ OrthogonalProjection.zero :=
  spectralMeasure_supportsSpectrum _ 1
    (by rw [numberOperatorMax_spectrum_eq]; exact ⟨1, by norm_num⟩) ε hε

end PhysProof

#print axioms PhysProof.numberOperatorMax_spectralMeasure_band_one_ne_zero
