import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
TWIN of mutant M4 -- EXPECTED TO PASS (positive control for the mutant harness).

Identical to `M4NegativeC.lean` except `C = 1` instead of `C = −1`. It passes, so M4 fails
exactly because of the sign of `C`.
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
    |(floorFamily 4 0).schwingerAtVolume L n f -
        (floorFamily 4 0).schwingerAtVolume (L + 1) n f| ≤ 1 * Real.exp (-1 * ↑L) := by
  intro L n f hL
  rw [family_eq_trivial_of_hrep 4 _ (floorFamily_hrep 4 0) L hL n f,
    family_eq_trivial_of_hrep 4 _ (floorFamily_hrep 4 0) (L + 1) (by omega) n f, sub_self,
    abs_zero]
  nlinarith [Real.exp_pos (-1 * (L : ℝ))]
