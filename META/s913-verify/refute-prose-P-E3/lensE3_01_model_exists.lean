import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! P-E3 refutation attempt: does a value of type
`SpectralMeasure (pvmUnbOperator E idℂ _) hsa` exist, as the finding claims,
contradicting the SpectralTheorem.lean:263-268 docstring "not yet available"? -/

open PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

#check @SpectralMeasure.ofBorelCalculus

-- (1) The value has exactly the type the docstring says is unavailable.
noncomputable example (E : ProjectionValuedMeasure H) :
    SpectralMeasure (E.pvmUnbOperator idℂ idℂ_measurable)
      (ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint E idℂ idℂ_measurable
        BorelPVM.idℂ_real) :=
  SpectralMeasure.ofBorelCalculus E

-- (2) It is a model of the RepresentsBorel predicate the docstring documents.
theorem e3_model_representsBorel (E : ProjectionValuedMeasure H) :
    (SpectralMeasure.ofBorelCalculus E).RepresentsBorel _ _ :=
  SpectralMeasure.representsBorel_of_structure _ _ _

-- (3) And directly, via the twin's unfolding, without the structure lemma.
theorem e3_model_representsBorel_direct (E : ProjectionValuedMeasure H) :
    (SpectralMeasure.ofBorelCalculus E).RepresentsBorel _ _ :=
  (SpectralMeasure.representsBorel_iff _ _ _).mpr (pvmRepresentsBorel_self E)

-- (4) The two prerequisites the docstring names.
#check @ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint
#check @pvmRepresentsC_iff_pvmRepresentsBorel

#print axioms SpectralMeasure.ofBorelCalculus
#print axioms SpectralMeasure.representsBorel_of_structure
#print axioms ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint
#print axioms pvmRepresentsC_iff_pvmRepresentsBorel
#print axioms e3_model_representsBorel
#print axioms e3_model_representsBorel_direct
