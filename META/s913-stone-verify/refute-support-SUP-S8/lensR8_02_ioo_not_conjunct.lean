import PhysProof.Targets.ItFromBitBridge
open PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- Type-level check (expected to FAIL to elaborate): the _Ioo theorem's conclusion does not
-- have the type of the gap-below conjunct of BorelPVM.HasGap, so it cannot fill that slot
-- directly. This is a type-mismatch demonstration, not a falsity control.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasureB T hsa) (Δ : ℝ)
    (hΔ : 0 < Δ) (hemp : ∀ r : ℝ, r ∈ Set.Ioo 0 Δ → (↑r : ℂ) ∉ T.spectrum)
    (hexc : E.pvm.proj (Set.Ici Δ) measurableSet_Ici ≠ OrthogonalProjection.zero) :
    HasMassGapB T hsa E Δ :=
  ⟨hΔ, spectralMeasureB_vanishes_off_spectrum_Ioo T hsa E 0 Δ hemp, hexc⟩
