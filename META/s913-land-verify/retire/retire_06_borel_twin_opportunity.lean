import PhysProof.Targets.ItFromBitBridge

/-! R6 — OPPORTUNITY (kernel-checked sketch): the retired theorem's Borel-grade twin, for the flagship
    `SpectralMeasureB` / `HasMassGapB` grade that `it_from_bit_bridgeB` and `yang_mills_it_from_bit`
    consume. Falls out of the landed §10 support lemma in four lines. Not in the tree at 460a785f1. -/

namespace PhysProof

open Set

theorem retire_spectralMeasureB_vanishes_off_spectrum_Ioo
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasureB T hsa) (a b : ℝ)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    E.pvm.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  have hT : T = BorelPVM.unbOperatorB E.pvm idℂ idℂ_measurable :=
    BorelPVM.eq_unbOperatorB_of_representsBW T hsa E.pvm E.represents
  have hres : ∀ r ∈ Set.Ioo a b,
      (r : ℂ) ∈ (BorelPVM.unbOperatorB E.pvm idℂ idℂ_measurable).resolventSet := by
    intro r hr
    have hnot := hspec_empty r hr
    rw [hT] at hnot
    simpa [UnboundedOperator.spectrum] using hnot
  exact BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet E.pvm a b hres

/-- The subset form, matching the retired theorem's shape at Borel grade (measurable subsets). -/
theorem retire_spectralMeasureB_vanishes_off_spectrum
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasureB T hsa) (a b : ℝ)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Set.Ioo a b →
      E.pvm.proj S hS = OrthogonalProjection.zero :=
  fun S hS hsub => BorelPVM.proj_subset_zero E.pvm hS measurableSet_Ioo hsub
    (retire_spectralMeasureB_vanishes_off_spectrum_Ioo T hsa E a b hspec_empty)

end PhysProof

#print axioms PhysProof.retire_spectralMeasureB_vanishes_off_spectrum_Ioo
#print axioms PhysProof.retire_spectralMeasureB_vanishes_off_spectrum
