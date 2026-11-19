import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
TWIN of mutant M2 -- EXPECTED TO PASS (positive control for the mutant harness).

Identical to `M2DropHrepTemperedness.lean` except that `_hrep` is kept and closes the
`suffices` goal.
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m)
    (hC : 0 < C) (hdec : HdecRQ7 family m C l1Weight),
    familyReproducedByOSTheory d family →
    TemperednessConclusion (schwingerLimitRQ7 d family m C hm hC l1Weight hdec) := by
  intro d family m C hm hC hdec h
  suffices hrep : familyReproducedByOSTheory d family by
    rw [schwingerLimitRQ7_eq_trivial_of_hrep d family m C hm hC l1Weight hdec hrep]
    exact trivial_temperednessConclusion
  exact h
