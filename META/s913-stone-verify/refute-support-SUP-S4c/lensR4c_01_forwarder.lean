import PhysProof.Targets.ItFromBitBridge

/-! Refuter probe for SUP-S4c.
    (1) reproduce: the original still takes hE_support; the discharged forwarder is pure kernel;
    (2) test the SUGGESTED FIX verbatim: the proposed name compiles inside `namespace PhysProof`
        (no collision) with the exact binder set of the original minus hE_support;
    (3) bonus: strict case Δ < r needs neither hE_support nor hgap_below. -/

namespace PhysProof

-- (1) the original's binder set, as landed
#check @mathlib_debt_spectralMeasure_Ici_nonzero_of_excited
#print axioms mathlib_debt_spectralMeasure_Ici_nonzero_of_excited
#print axioms spectralMeasure_supportsSpectrum

-- (2) the suggested fix, verbatim name, in the landing namespace
theorem spectralMeasure_Ici_nonzero_of_excited_unconditional
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ r : ℝ) (hΔ_pos : 0 < Δ) (hr_ge : Δ ≤ r)
    (hr_spec : (↑r : ℂ) ∈ T.spectrum)
    (hgap_below : ∀ S : Set ℝ, S ⊆ Set.Ioo 0 Δ →
      E.pvm.proj S = OrthogonalProjection.zero)
    (hzero : E.pvm.proj (Set.Ici Δ) = OrthogonalProjection.zero) : False :=
  mathlib_debt_spectralMeasure_Ici_nonzero_of_excited T hsa E Δ r hΔ_pos hr_ge hr_spec
    (spectralMeasure_supportsSpectrum E) hgap_below hzero
#print axioms spectralMeasure_Ici_nonzero_of_excited_unconditional

-- (3) strict case: no hE_support, no hgap_below, no hΔ_pos
theorem R4c_Ici_nonzero_strict
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ r : ℝ) (hr_gt : Δ < r)
    (hr_spec : (↑r : ℂ) ∈ T.spectrum)
    (hzero : E.pvm.proj (Set.Ici Δ) = OrthogonalProjection.zero) : False := by
  have hε : 0 < (r - Δ) / 2 := by linarith
  have hsub : Set.Ioo (r - (r - Δ) / 2) (r + (r - Δ) / 2) ⊆ Set.Ici Δ := by
    intro x hx; simp only [Set.mem_Ioo] at hx; simp only [Set.mem_Ici]; linarith [hx.1]
  exact spectralMeasure_supportsSpectrum E r hr_spec _ hε (E.pvm.proj_subset_zero _ _ hsub hzero)
#print axioms R4c_Ici_nonzero_strict

end PhysProof
