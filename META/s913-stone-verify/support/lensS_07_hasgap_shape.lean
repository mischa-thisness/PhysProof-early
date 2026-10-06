import PhysProof.Targets.ItFromBitBridge
open PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- The gap-below conjunct of BorelPVM.HasGap is the SUBSET form: it is filled by
-- spectralMeasureB_vanishes_off_spectrum (subset form), not by the _Ioo theorem.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasureB T hsa) (Δ : ℝ)
    (hΔ : 0 < Δ) (hemp : ∀ r : ℝ, r ∈ Set.Ioo 0 Δ → (↑r : ℂ) ∉ T.spectrum)
    (hexc : E.pvm.proj (Set.Ici Δ) measurableSet_Ici ≠ OrthogonalProjection.zero) :
    HasMassGapB T hsa E Δ :=
  ⟨hΔ, spectralMeasureB_vanishes_off_spectrum T hsa E 0 Δ hemp, hexc⟩

-- The _Ioo form alone does not have the conjunct's type (it is the single instance S = Ioo 0 Δ).
#check @spectralMeasureB_vanishes_off_spectrum_Ioo
#print PhysProof.BorelPVM.HasGap
