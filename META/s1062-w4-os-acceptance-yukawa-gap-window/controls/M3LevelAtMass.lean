import «META».«s1062-w4-os-acceptance-yukawa-gap-window».YukawaGapWindow

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control). The upper half of the window proof needs a
level M' strictly above the mass: the witness's spectral weight on the momenta with
`ω_M(ξ) < M'` is positive. Ask for that weight at the level M' = M = 1 itself, where the set
is empty because `ω_M ≥ M` (in-tree `le_yukawaDispersion`). The in-tree lemma's hypothesis
`1 < 1` is false, so the proof fails there. This is why the proof refuses only rates strictly
above M; the main file proves that the rate M itself is admitted.
-/

set_option autoImplicit false

open PhysProof.Physics.QFT.Axioms PhysProof.FreeScalarSchwartzTie

example : 0 < ∫ ξ in {ξ | yukawaDispersion 1 ξ < 1},
    (2 * yukawaDispersion 1 ξ)⁻¹ * ‖yukawaLaplaceMode 1 positiveTimeWitness ξ‖ ^ 2 :=
  witness_setIntegral_pos one_pos (by norm_num)
