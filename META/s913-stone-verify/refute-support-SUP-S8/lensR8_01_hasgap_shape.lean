import PhysProof.Targets.ItFromBitBridge
open PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- (1) Reproduce lensS_07: the gap-below conjunct of BorelPVM.HasGap is filled by the
--     SUBSET theorem.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasureB T hsa) (Δ : ℝ)
    (hΔ : 0 < Δ) (hemp : ∀ r : ℝ, r ∈ Set.Ioo 0 Δ → (↑r : ℂ) ∉ T.spectrum)
    (hexc : E.pvm.proj (Set.Ici Δ) measurableSet_Ici ≠ OrthogonalProjection.zero) :
    HasMassGapB T hsa E Δ :=
  ⟨hΔ, spectralMeasureB_vanishes_off_spectrum T hsa E 0 Δ hemp, hexc⟩

-- (2) The two statements at a = 0, b = Δ are EQUIVALENT (so the docstring's "this is" is
--     mathematically defensible even though it is not a type identity).
theorem lensR8_conjunct_iff_Ioo (E : BorelPVM H) (Δ : ℝ) :
    (∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Set.Ioo 0 Δ →
        E.proj S hS = OrthogonalProjection.zero) ↔
    E.proj (Set.Ioo 0 Δ) measurableSet_Ioo = OrthogonalProjection.zero :=
  ⟨fun h => h _ measurableSet_Ioo (subset_refl _),
   fun h S hS hsub => BorelPVM.proj_subset_zero E hS measurableSet_Ioo hsub h⟩

-- (3) The _Ioo theorem's conclusion is the single instance, not the conjunct.
#check @spectralMeasureB_vanishes_off_spectrum_Ioo
#check @spectralMeasureB_vanishes_off_spectrum
#print PhysProof.BorelPVM.HasGap
#check @BorelPVM.proj_subset_zero
#print axioms lensR8_conjunct_iff_Ioo
