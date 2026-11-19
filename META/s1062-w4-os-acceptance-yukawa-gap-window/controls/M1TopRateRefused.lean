import «META».«s1062-w4-os-acceptance-yukawa-gap-window».YukawaGapWindow

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control). Claim the window is open at the top: the
Yukawa input at mass 1 is refused at its own mass rate 1. After rewriting by the window
theorem the goal is `¬ (0 < 1 ∧ 1 ≤ 1)`, which is false. The main file proves the negation
of the strict window (acceptance example "Item 2, mutants", part (b)).
-/

set_option autoImplicit false

open PhysProof.Physics.QFT.Axioms PhysProof.S1062YukawaGapWindow

example : ¬ SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) 1 := by
  rw [yukawa_massGapHypotheses_iff]
  norm_num
