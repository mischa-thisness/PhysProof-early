import PhysProof.Targets.ItFromBitBridge

/-!
PROSE-10 refuter probe: pin the LOGICAL SHAPE of the two directions so the prose dispute
is settled against kernel-checked statements rather than against readings of English.

Claim under test: the parenthetical "(zero measure near l forces l out of sigma(T))" in the
docstring of `SpectralMeasureSupportsSpectrum` (ItFromBitBridge.lean:180) describes the
CONTRAPOSITIVE OF THE PREDICATE ITSELF, not the content of
`mathlib_debt_spectralMeasure_vanishes_off_spectrum`.

Two kernel facts below:
  (1) `SpectralMeasureSupportsSpectrum E` is propositionally EQUIVALENT to
      "zero band around l  ⟹  l ∉ σ(T)"           (measure-hypothesis, spectrum-conclusion)
  (2) the vanishing theorem, in contrapositive band form, is
      "nonzero band (a,b)  ⟹  some r ∈ (a,b) is in σ(T)"  (measure-hypothesis, spectrum-conclusion
      BUT with the roles of "zero" and "nonzero" swapped relative to (1): (1) says zero measure
      ⟹ NOT in spectrum; (2) says nonzero measure ⟹ IN spectrum). Equivalently, in its landed
      form the vanishing theorem is spectrum-hypothesis ⟹ measure-conclusion.
  (3) the Borel-grade lemma `BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero` has exactly the
      shape of (1) for `∫ λ dE`: zero band ⟹ l ∈ resolventSet, i.e. l ∉ spectrum.
-/

open PhysProof Set

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- (1) The predicate IS "zero measure near l forces l out of σ(T)" (contrapositive form). -/
theorem lensP10_pred_iff_zero_band_forces_out {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) :
    SpectralMeasureSupportsSpectrum E ↔
      ∀ l : ℝ, ∀ ε : ℝ, 0 < ε →
        E.pvm.proj (Ioo (l - ε) (l + ε)) = OrthogonalProjection.zero →
        (↑l : ℂ) ∉ T.spectrum := by
  constructor
  · intro h l ε hε h0 hl
    exact h l hl ε hε h0
  · intro h l hl ε hε h0
    exact h l ε hε h0 hl

/-- (2) The vanishing theorem in contrapositive band form: NONZERO measure on a band forces a
spectral point INTO the band. This is the reverse arrow of (1). -/
theorem lensP10_vanishes_contrapositive (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (hab : a < b)
    (hne : E.pvm.proj (Ioo a b) ≠ OrthogonalProjection.zero) :
    ∃ r ∈ Ioo a b, (↑r : ℂ) ∈ T.spectrum := by
  by_contra hcon
  push_neg at hcon
  exact hne (mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E a b hab hcon
    (Ioo a b) subset_rfl)

/-- (3) The Borel-grade resolvent lemma has the shape of (1) for `∫ λ dE`: zero band ⟹ out of
the spectrum. (Spelled with `∉ spectrum` rather than `∈ resolventSet` to match the gloss.) -/
theorem lensP10_borel_zero_band_forces_out (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    ((l : ℝ) : ℂ) ∉ (BorelPVM.unbOperatorB E idℂ idℂ_measurable).spectrum := by
  intro hl
  exact hl (BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E l ε hε h0)

/-- And the legacy-grade instance of (1) is the landed theorem `spectralMeasure_supportsSpectrum`
itself, i.e. the "zero band forces l out" gloss names the PREDICATE's theorem, not the vanishing
theorem. -/
theorem lensP10_legacy_zero_band_forces_out {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.pvm.proj (Ioo (l - ε) (l + ε)) = OrthogonalProjection.zero) :
    (↑l : ℂ) ∉ T.spectrum :=
  (lensP10_pred_iff_zero_band_forces_out E).1 (spectralMeasure_supportsSpectrum E) l ε hε h0

end PhysProof

#print axioms PhysProof.lensP10_pred_iff_zero_band_forces_out
#print axioms PhysProof.lensP10_vanishes_contrapositive
#print axioms PhysProof.lensP10_borel_zero_band_forces_out
#print axioms PhysProof.lensP10_legacy_zero_band_forces_out
