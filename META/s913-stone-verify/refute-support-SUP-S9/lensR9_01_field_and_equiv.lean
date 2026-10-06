import PhysProof.Targets.ItFromBitBridge
open PhysProof

/-! refute-support-SUP-S9: independent reproduction.
(1) the `represents` field EXISTS on the legacy `SpectralMeasure` (so the CorrelationDecay
    docstring's "carries NO compatibility field" is false in the current tree);
(2) the suggested fix's cross-reference: hcalc's consequent (all-sets projection vanishing on
    (0,b)) is equivalent to spectral emptiness of (0,b), from the two s913 support theorems. -/

namespace R9
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- (1) the field exists and is the clamp-grade tie
#check @SpectralMeasure.represents
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) :
    PVMRepresentsC T E.pvm := E.represents

-- (2) the equivalence the fix cites (re-derived, not copied blind: own ε choice)
theorem consequent_iff (Ham : UnboundedOperator H) (hsa : Ham.IsSelfAdjoint)
    (E : SpectralMeasure Ham hsa) (b : ℝ) (hb : 0 < b) :
    (∀ (S : Set ℝ), S ⊆ Set.Ioo 0 b → E.pvm.proj S = OrthogonalProjection.zero)
      ↔ (∀ r : ℝ, r ∈ Set.Ioo 0 b → (↑r : ℂ) ∉ Ham.spectrum) := by
  constructor
  · intro hvan r ⟨hr0, hrb⟩ hspec
    -- band (r - ε, r + ε) with ε = min r (b - r) / 2 sits inside (0, b)
    have hε : 0 < min r (b - r) / 2 := by
      have : 0 < b - r := by linarith
      positivity
    have hsub : Set.Ioo (r - min r (b - r) / 2) (r + min r (b - r) / 2) ⊆ Set.Ioo 0 b := by
      intro x ⟨h1, h2⟩
      have hm1 : min r (b - r) ≤ r := min_le_left _ _
      have hm2 : min r (b - r) ≤ b - r := min_le_right _ _
      exact ⟨by linarith, by linarith⟩
    exact spectralMeasure_supportsSpectrum E r hspec _ hε (hvan _ hsub)
  · intro hemp
    exact mathlib_debt_spectralMeasure_vanishes_off_spectrum Ham hsa E 0 b hb hemp

end R9

#print axioms R9.consequent_iff
#print axioms PhysProof.spectralMeasure_supportsSpectrum
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
