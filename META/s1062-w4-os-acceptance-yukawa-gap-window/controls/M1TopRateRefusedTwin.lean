import «META».«s1062-w4-os-acceptance-yukawa-gap-window».YukawaGapWindow

/-!
TWIN of M1 -- EXPECTED TO PASS (positive control). The same script at the rate 2, above the
window: the refusal holds.
-/

set_option autoImplicit false

open PhysProof.Physics.QFT.Axioms PhysProof.S1062YukawaGapWindow

example : ¬ SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) 2 := by
  rw [yukawa_massGapHypotheses_iff]
  norm_num
