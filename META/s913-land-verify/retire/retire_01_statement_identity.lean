import PhysProof.Targets.ItFromBitBridge

/-! R1 — statement identity between the OLD axiom (45a20ce86) and the LANDED theorem (460a785f1).
    Old text copied verbatim from `git show 45a20ce86:PhysProof/Targets/ItFromBitBridge.lean` lines 467-472. -/

namespace PhysProof

open Set

/-- Direction 1: OLD statement (verbatim) proved from the landed theorem. -/
theorem retire_old_statement_from_landed
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero :=
  mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E a b _hab _hspec_empty

/-- Direction 2: the OLD statement as a fresh axiom; landed statement derived from it. -/
axiom oldVanishesCopy
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero

theorem retire_landed_statement_from_old
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero :=
  oldVanishesCopy T hsa E a b _hab _hspec_empty

-- Direction 3: the two TYPES (as Pi-types over all binders) are definitionally equal.
universe u
example : (type_of% @oldVanishesCopy.{u}) = (type_of% @mathlib_debt_spectralMeasure_vanishes_off_spectrum.{u}) := rfl

/-- Direction 4: the landed theorem, as a term, inhabits the old axiom's type exactly (no eta / unfolding). -/
example : type_of% @oldVanishesCopy.{u} := @mathlib_debt_spectralMeasure_vanishes_off_spectrum.{u}

/-- And conversely: the old axiom inhabits the landed theorem's type. -/
example : type_of% @mathlib_debt_spectralMeasure_vanishes_off_spectrum.{u} := @oldVanishesCopy.{u}

#print axioms retire_old_statement_from_landed
#print axioms retire_landed_statement_from_old
#print axioms mathlib_debt_spectralMeasure_vanishes_off_spectrum

end PhysProof
