import PhysProof.Targets.ItFromBitBridge
/-!
refute-support-SUP-S7 — direction check for the gloss at ItFromBitBridge.lean:180-181.

Gloss (landed b17079352): "The converse (zero measure near l forces l out of sigma(T))
is the theorem `mathlib_debt_spectralMeasure_vanishes_off_spectrum` below."

Claim under test: the parenthetical describes the contrapositive of the predicate
`SpectralMeasureSupportsSpectrum` (i.e. `spectralMeasure_supportsSpectrum` /
`BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero`), NOT the named theorem, whose
direction is spectrum-empty ⇒ measure-zero.
-/
open PhysProof Set
set_option pp.proofs false

#check @PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#check @PhysProof.spectralMeasure_supportsSpectrum
#check @PhysProof.SpectralMeasureSupportsSpectrum
#check @PhysProof.BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero

/-- The GLOSS proposition, "zero measure near l forces l out of σ(T)", follows from
`spectralMeasure_supportsSpectrum` ALONE (it is that predicate's contrapositive).
`mathlib_debt_spectralMeasure_vanishes_off_spectrum` is never invoked. -/
theorem lensR7_gloss_prop_from_supports
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa)
    (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.pvm.proj (Ioo (l - ε) (l + ε)) = OrthogonalProjection.zero) :
    (↑l : ℂ) ∉ T.spectrum :=
  fun hl => spectralMeasure_supportsSpectrum E l hl ε hε h0

/-- The SUGGESTED-FIX proposition, "no spectrum near l forces zero measure near l",
is what `mathlib_debt_spectralMeasure_vanishes_off_spectrum` states, specialised to the
band `(l − ε, l + ε)` and `S = ` that band. -/
theorem lensR7_fix_prop_from_vanishes
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa)
    (l ε : ℝ) (hε : 0 < ε)
    (hno : ∀ r : ℝ, r ∈ Ioo (l - ε) (l + ε) → (↑r : ℂ) ∉ T.spectrum) :
    E.pvm.proj (Ioo (l - ε) (l + ε)) = OrthogonalProjection.zero :=
  mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E (l - ε) (l + ε)
    (by linarith) hno _ subset_rfl

#print axioms lensR7_gloss_prop_from_supports
#print axioms lensR7_fix_prop_from_vanishes
