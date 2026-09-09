import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit

open PhysProof PhysProof.Constructive

namespace S6Verify

-- A. Independent restatement of the claim: the field is FALSE at L = 0.
theorem field_yields_false (h : ∀ L : ℕ, 0 < L) : False := Nat.lt_irrefl 0 (h 0)
#print axioms field_yields_false

-- B. Does the LIVE structure's field really have that type? Use it directly.
theorem live_family_empty (d : ℕ) (fam : FiniteVolumeSchwingerFamily d) : False :=
  Nat.lt_irrefl 0 (fam.volume_pos 0)
#print axioms live_family_empty

-- C. Vacuity: derive an arbitrary false conclusion from a family.
theorem two_eq_three (d : ℕ) (fam : FiniteVolumeSchwingerFamily d) : (2:ℕ) = 3 :=
  absurd (fam.volume_pos 0) (by omega)
#print axioms two_eq_three

-- D. Elaborated signature of the field, and the whole structure.
#check @FiniteVolumeSchwingerFamily.volume_pos
#print FiniteVolumeSchwingerFamily

-- E. Is `d` phantom?  If so this typechecks by rfl.
example : FiniteVolumeSchwingerFamily 2 = FiniteVolumeSchwingerFamily 7 := rfl

-- F. Are the three headline theorems really vacuous?  Show a stronger
--    conclusion is derivable with the same hypotheses (would be impossible
--    if the carrier were inhabited).
theorem headline_is_vacuous (d : ℕ) (_hd : 2 ≤ d)
    (family : FiniteVolumeSchwingerFamily d)
    (Δ₀ : ℝ) (_hΔ₀ : 0 < Δ₀)
    (_huniform : ∀ (L : ℕ), 0 < L → ∃ (os_L : OSTheory), os_L.hasMassGap Δ₀) :
    ∀ (os_inf : OSTheory), os_inf.hasMassGap Δ₀ ∧ (0:ℝ) = 1 :=
  absurd (family.volume_pos 0) (by omega)
#print axioms headline_is_vacuous

end S6Verify
