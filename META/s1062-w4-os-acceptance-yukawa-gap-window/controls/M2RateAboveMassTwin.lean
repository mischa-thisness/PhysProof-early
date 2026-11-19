import «META».«s1062-w4-os-acceptance-yukawa-gap-window».YukawaGapWindow

/-!
TWIN of M2 -- EXPECTED TO PASS (positive control). The same term at the rate 1/2, inside the
window.
-/

set_option autoImplicit false

open PhysProof.Physics.QFT.Axioms PhysProof.S1062YukawaGapWindow

example : SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) (1 / 2) :=
  (yukawa_massGapHypotheses_iff one_pos (1 / 2)).2 ⟨by norm_num, by norm_num⟩
