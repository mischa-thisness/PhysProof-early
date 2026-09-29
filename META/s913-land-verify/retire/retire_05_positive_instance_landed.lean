import PhysProof.Targets.ItFromBitBridge
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum

/-! R5 — POSITIVE INSTANCE against the LANDED theorem: the number operator `N_max` on ℓ².
    Uses only landed names (no redeclared lemmas): `mathlib_debt_spectralMeasure_vanishes_off_spectrum`
    (ItFromBitBridge), `numberOperatorMax` + `numberOperatorMax_spectrum_gap` (DiagonalOperatorSpectrum),
    `diagOpMaxSpectralMeasure` (DiagonalRepresents), `diagOpMax_isSelfAdjoint_direct` (DiagonalOperatorMaximal). -/

namespace PhysProof
open UnboundedOperator

/-- `N_max` has no spectrum in `(0, 1)`. -/
theorem retire_numberOperatorMax_spectrum_empty_Ioo_zero_one :
    ∀ r : ℝ, r ∈ Set.Ioo (0 : ℝ) 1 → (↑r : ℂ) ∉ numberOperatorMax.spectrum := by
  intro r hr hz
  rcases numberOperatorMax_spectrum_gap hz with h | ⟨_, h⟩
  · have : r = 0 := by exact_mod_cast h
    linarith [hr.1]
  · rw [Complex.ofReal_re] at h
    linarith [hr.2]

/-- The LANDED theorem applied to `N_max`: its legacy spectral measure vanishes on every subset of `(0, 1)`. -/
theorem retire_numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one :
    ∀ S : Set ℝ, S ⊆ Set.Ioo 0 1 →
      (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
        (diagOpMax_isSelfAdjoint_direct _)).pvm.proj S = OrthogonalProjection.zero :=
  mathlib_debt_spectralMeasure_vanishes_off_spectrum numberOperatorMax
    (diagOpMax_isSelfAdjoint_direct _) (diagOpMaxSpectralMeasure _ _) 0 1 one_pos
    retire_numberOperatorMax_spectrum_empty_Ioo_zero_one

/-- Non-vacuity: that spectral measure is not the zero PVM (`E(univ) = id ≠ 0` on ℓ²). -/
theorem retire_numberOperatorMax_spectralMeasure_univ_ne_zero :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj Set.univ ≠ OrthogonalProjection.zero := by
  intro h0
  rw [(diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj_univ] at h0
  have h1 := congrArg (fun P : OrthogonalProjection DiagH => P.toClm (stdHilbertBasis 0)) h0
  simp [OrthogonalProjection.id, OrthogonalProjection.zero] at h1
  exact stdHilbertBasis.orthonormal.ne_zero 0 h1

end PhysProof

#print axioms PhysProof.retire_numberOperatorMax_spectrum_empty_Ioo_zero_one
#print axioms PhysProof.retire_numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one
#print axioms PhysProof.retire_numberOperatorMax_spectralMeasure_univ_ne_zero
