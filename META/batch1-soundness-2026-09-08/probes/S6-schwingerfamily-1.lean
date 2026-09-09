import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit

open PhysProof PhysProof.Constructive

namespace S6Probe

/-! ## 1. The field statement, in hypothesis form, yields False. -/

theorem volume_pos_hypothesis_yields_false (h : ∀ L : ℕ, 0 < L) : False :=
  Nat.lt_irrefl 0 (h 0)

#print axioms volume_pos_hypothesis_yields_false

/-! ## 2. Hence the live structure is empty. -/

theorem family_yields_false (d : ℕ) (family : FiniteVolumeSchwingerFamily d) : False :=
  volume_pos_hypothesis_yields_false family.volume_pos

instance instIsEmptyFamily (d : ℕ) : IsEmpty (FiniteVolumeSchwingerFamily d) :=
  ⟨family_yields_false d⟩

example (d : ℕ) : IsEmpty (FiniteVolumeSchwingerFamily d) := instIsEmptyFamily d

#print axioms family_yields_false
#print axioms instIsEmptyFamily

/-! ## 3. Vacuity demonstration: anything at all follows from a `family`. -/

theorem anything_follows (d : ℕ) (_hd : 2 ≤ d)
    (family : FiniteVolumeSchwingerFamily d) : (0 : ℝ) = 1 :=
  absurd family.volume_pos volume_pos_hypothesis_yields_false

#print axioms anything_follows

/-! ## 4. Check the elaborated type of the field (is `L : ℕ`?). -/

#check @FiniteVolumeSchwingerFamily.volume_pos
#print FiniteVolumeSchwingerFamily

end S6Probe
