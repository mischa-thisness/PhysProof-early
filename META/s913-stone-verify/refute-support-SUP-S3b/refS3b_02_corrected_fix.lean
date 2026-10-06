-- Refuter probe 2: a CORRECTED fix for SUP-S3b that compiles in the target file's context,
-- plus a kernel-refuted mutant (band around 1/2 is NOT nonzero) as a falsity control showing the
-- statement is centre-sensitive, not vacuous.
import PhysProof.Targets.ItFromBitBridge

set_option autoImplicit false

namespace PhysProof

open Set

open UnboundedOperator in
/-- The support half applied to `N_max`: `1 ∈ σ(N_max)`, so every band `(1 − ε, 1 + ε)` has
nonzero legacy spectral projection. -/
theorem numberOperatorMax_spectralMeasure_band_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj (Set.Ioo (1 - ε) (1 + ε))
      ≠ OrthogonalProjection.zero :=
  spectralMeasure_supportsSpectrum (T := numberOperatorMax) (diagOpMaxSpectralMeasure _ _) 1
    (by rw [numberOperatorMax_spectrum_eq]; exact ⟨1, by norm_num⟩) ε hε

open UnboundedOperator in
/-- Falsity control: the same shape centred at `1/2` with `ε = 1/4` is FALSE (the band lies in
`(0, 1)`, where the projection vanishes). -/
theorem mutant_band_half_ne_zero_is_false :
    ¬ ((diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj (Set.Ioo (1/2 - 1/4) (1/2 + 1/4))
      ≠ OrthogonalProjection.zero) := by
  intro h
  exact h (numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one _
    (fun x hx => ⟨by linarith [hx.1], by linarith [hx.2]⟩))

end PhysProof

#print axioms PhysProof.numberOperatorMax_spectralMeasure_band_one_ne_zero
#print axioms PhysProof.mutant_band_half_ne_zero_is_false
