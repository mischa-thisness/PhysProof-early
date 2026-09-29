import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Targets.ItFromBitBridge

open PhysProof

-- The two declarations the suggested fix cites, and the axiom the docstring belongs to.
#check @SpectralMeasure.toBorelPVM_eq_lift
#check @BorelPVM.spectral_theoremB_operator
#check @mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms SpectralMeasure.toBorelPVM_eq_lift
#print axioms BorelPVM.spectral_theoremB_operator
#print axioms mathlib_debt_spectralMeasure_vanishes_off_spectrum

-- The restriction step the fix relies on: toBorelPVM agrees with the all-sets proj on a
-- measurable set, definitionally.
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (E : ProjectionValuedMeasure H) (a b : ℝ) :
    E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = E.proj (Set.Ioo a b) := rfl

-- The all-sets proj_inter takes arbitrary subsets (no measurability binder).
#check @ProjectionValuedMeasure.proj_inter
