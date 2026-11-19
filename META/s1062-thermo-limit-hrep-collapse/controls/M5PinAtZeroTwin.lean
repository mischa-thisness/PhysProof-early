import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
TWIN of mutant M5 -- EXPECTED TO PASS (positive control for the mutant harness).

Identical to `M5PinAtZero.lean` except at volume `L = 1` instead of `L = 0`.
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : (floorFamily 4 2).schwingerAtVolume 1 0 (fun _ => 1) =
    trivialOSTheory.schwingerFn 0 (fun _ => 1) := by
  refine family_eq_trivial_of_hrep 4 _ (floorFamily_hrep 4 2) 1 ?_ 0 (fun _ => 1)
  decide
