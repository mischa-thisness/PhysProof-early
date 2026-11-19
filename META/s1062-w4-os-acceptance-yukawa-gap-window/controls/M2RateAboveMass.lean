import «META».«s1062-w4-os-acceptance-yukawa-gap-window».YukawaGapWindow

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control). "A positive rate suffices": admit the rate
2 for the Yukawa input at mass 1 through the window theorem. The positivity side closes;
the proof fails exactly at the side condition `2 ≤ 1`.
-/

set_option autoImplicit false

open PhysProof.Physics.QFT.Axioms PhysProof.S1062YukawaGapWindow

example : SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) 2 :=
  (yukawa_massGapHypotheses_iff one_pos 2).2 ⟨by norm_num, by norm_num⟩
