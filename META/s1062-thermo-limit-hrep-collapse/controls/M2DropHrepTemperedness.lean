import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

The candidate RQ-7 temperedness form (`HdecRQ7` with the `L¹` weight) with the `_hrep`
binder dropped, attacked with the proof of `candidate_rq7_temperedness`. It fails exactly
at the goal `familyReproducedByOSTheory d family`. The main file proves the mutant
statement false for every nonnegative weight (`candidate_temperedness_without_hrep_false`,
witness `evalFamily 4`).
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m)
    (hC : 0 < C) (hdec : HdecRQ7 family m C l1Weight),
    TemperednessConclusion (schwingerLimitRQ7 d family m C hm hC l1Weight hdec) := by
  intro d family m C hm hC hdec
  suffices hrep : familyReproducedByOSTheory d family by
    rw [schwingerLimitRQ7_eq_trivial_of_hrep d family m C hm hC l1Weight hdec hrep]
    exact trivial_temperednessConclusion
