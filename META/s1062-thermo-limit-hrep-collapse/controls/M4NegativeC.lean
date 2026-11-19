import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
MUTANT M4 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

`hdec_of_hrep` at `C = −1` for the reproduced family `floorFamily 4 0`, with the proof
route of `hdec_of_hrep`. After the pin the goal is `0 ≤ −1 · exp(−L)`, which is false, and
`nlinarith` (given `exp > 0`) fails on it. The main file proves the negation
(`hdec_of_hrep_needs_nonneg_C`).
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
    |(floorFamily 4 0).schwingerAtVolume L n f -
        (floorFamily 4 0).schwingerAtVolume (L + 1) n f| ≤ (-1) * Real.exp (-1 * ↑L) := by
  intro L n f hL
  rw [family_eq_trivial_of_hrep 4 _ (floorFamily_hrep 4 0) L hL n f,
    family_eq_trivial_of_hrep 4 _ (floorFamily_hrep 4 0) (L + 1) (by omega) n f, sub_self,
    abs_zero]
  nlinarith [Real.exp_pos (-1 * (L : ℝ))]
