import PhysProof.Targets.ItFromBitBridge

/-! refute-prose-F-P1-07, probe 01.
Kernel-checks the two facts the verdict rests on:
(a) `mathlib_debt_spectralMeasure_vanishes_off_spectrum` is a theorem whose
    hypothesis `_hspec_empty` quantifies over ALL reals in `Ioo a b` — it consumes
    all-real emptiness, it does not produce it from rationals;
(b) `bit_implies_it_unconditional` carries the binder `hrat_in_spec` that
    supplies the rational witness below every positive real in σ(T). -/

namespace PhysProof

#check @mathlib_debt_spectralMeasure_vanishes_off_spectrum
#check @bit_implies_it_unconditional

#print axioms mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms bit_implies_it_unconditional

/-- The vanishing theorem applied with an all-real hypothesis: the rational-only
version does NOT typecheck as its argument (statement-shape confirmation that the
theorem takes ∀ r : ℝ, not ∀ q : ℚ). -/
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa)
    (a b : ℝ) (hab : a < b)
    (hall : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero :=
  mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E a b hab hall

end PhysProof
