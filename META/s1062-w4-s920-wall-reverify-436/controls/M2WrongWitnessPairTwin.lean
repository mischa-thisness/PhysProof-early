import «META».«s1062-w4-s920-wall-reverify-436».verbatim.latticeGapSurvivesContinuumLimit_unconditional.P1_live_statement
import «META».«s1062-w4-s920-wall-reverify-436».verbatim.uv_stability.uv_wall_check

/-!
# Control M2 twin (must PASS): each witness against its own wall
-/

universe u

example : type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u} :=
  @S920LGSCL.live_provable.{u}

example : type_of% @PhysProof.Constructive.uv_stability :=
  @S920UV.uv_stability_provable_as_stated
