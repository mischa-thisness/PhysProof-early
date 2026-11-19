import «META».«s1062-w4-os-acceptance-yukawa-gap-window».YukawaGapWindow

/-!
TWIN of M3 -- EXPECTED TO PASS (positive control). The same term at the level 2, strictly
above the mass 1.
-/

set_option autoImplicit false

open PhysProof.Physics.QFT.Axioms PhysProof.FreeScalarSchwartzTie

example : 0 < ∫ ξ in {ξ | yukawaDispersion 1 ξ < 2},
    (2 * yukawaDispersion 1 ξ)⁻¹ * ‖yukawaLaplaceMode 1 positiveTimeWitness ξ‖ ^ 2 :=
  witness_setIntegral_pos one_pos (by norm_num)
