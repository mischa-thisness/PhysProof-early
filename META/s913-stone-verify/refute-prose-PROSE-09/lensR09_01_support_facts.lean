/- PROSE-09 refuter probe: are BOTH support facts theorems, and which reverse-direction
   spelling still binds `hE_support`?  Read-only; nothing here is imported by the tree. -/
import PhysProof.Targets.ItFromBitBridge

open PhysProof

-- (a) the two support facts the suggested fix names: exist, and are pure kernel?
#check @spectralMeasure_supportsSpectrum
#print axioms spectralMeasure_supportsSpectrum
#check @mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms mathlib_debt_spectralMeasure_vanishes_off_spectrum

-- (b) the reverse direction: the ORIGINAL (named _unconditional since s258) still binds
--     hE_support; the companion that drops it is bit_implies_it_of_uniform_gap.
#check @bit_implies_it_unconditional
#check @bit_implies_it_of_uniform_gap
#print axioms bit_implies_it_of_uniform_gap

-- (c) forward direction: original keeps the binder, the _unconditional companion drops it.
#check @it_from_bit_bridge
#check @it_from_bit_bridge_unconditional
#print axioms it_from_bit_bridge_unconditional

-- (d) kernel witness that the reverse companion needs NO support hypothesis from the caller:
--     rebuild it from the original + the theorem, with the binder discharged inline.
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa)
    (hgap : ∃ Δ₀ : ℚ, 0 < Δ₀ ∧
      ∀ (spec : RationalSpectrum),
        (0 : ℚ) ∈ spec → (∃ e ∈ spec, e ≠ 0) →
        RationalSpectrumEmbedsInSpectrum spec T → RationalSpectrumHasGap spec Δ₀)
    (h0_spec : ((0 : ℝ) : ℂ) ∈ T.spectrum)
    (hq_excited : ∃ q : ℚ, 0 < q ∧ ((↑q : ℝ) : ℂ) ∈ T.spectrum)
    (hrat_in_spec : ∀ r : ℝ, 0 < r → (↑r : ℂ) ∈ T.spectrum →
      ∃ q : ℚ, 0 < q ∧ ((↑q : ℝ) : ℂ) ∈ T.spectrum ∧ (↑q : ℝ) ≤ r) :
    ∃ Δ : ℝ, 0 < Δ ∧ HasMassGap T hsa E Δ :=
  bit_implies_it_unconditional T hsa E hgap h0_spec hq_excited
    (spectralMeasure_supportsSpectrum E) hrat_in_spec
