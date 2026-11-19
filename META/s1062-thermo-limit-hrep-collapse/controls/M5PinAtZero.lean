import «META».«s1062-thermo-limit-hrep-collapse».ThermoLimitHrepCollapse

/-!
MUTANT M5 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

The pin extended to `L = 0`: for `floorFamily 4 2` (which satisfies `_hrep`) claim
`S_0 0 1 = trivialOSTheory.schwingerFn 0 1`. The proof route of `family_eq_trivial_of_hrep`
asks for `0 < 0`, which `decide` evaluates to false. The main file proves the negation
(`pin_needs_pos_volume`: the value is `2`, the trivial value `1`).
-/

open PhysProof PhysProof.Constructive PhysProof.S1062ThermoHrep

example : (floorFamily 4 2).schwingerAtVolume 0 0 (fun _ => 1) =
    trivialOSTheory.schwingerFn 0 (fun _ => 1) := by
  refine family_eq_trivial_of_hrep 4 _ (floorFamily_hrep 4 2) 0 ?_ 0 (fun _ => 1)
  decide
