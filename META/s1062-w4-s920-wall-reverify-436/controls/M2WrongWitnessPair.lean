import «META».«s1062-w4-s920-wall-reverify-436».verbatim.latticeGapSurvivesContinuumLimit_unconditional.P1_live_statement
import «META».«s1062-w4-s920-wall-reverify-436».verbatim.uv_stability.uv_wall_check

/-!
# Control M2 (must FAIL): the term-level exact-type check can fail

`ExactTypeBothWays.lean` checks `example : type_of% @W := @D` for each wall `W` and its s920
witness `D`. This mutant offers the uv-stability witness for the lattice-gap wall. Both are
degenerate witnesses of open walls; their types differ, so the check must reject the pair with
a type mismatch. A type error is exactly what this control tests.
-/

universe u

example : type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u} :=
  @S920UV.uv_stability_provable_as_stated
