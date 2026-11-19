import «META».«s1062-cpt-field-silence».FreeFieldPhaseFlip

set_option autoImplicit false
set_option linter.unusedSimpArgs false

/-!
TWIN of mutant M2 -- EXPECTED TO PASS (positive control for the M2 harness).

Identical to `M2FlipKeepsLaw.lean` except for the phase angle `0` in place of `Real.pi`
(`Circle.exp 0 = 1`, the in-tree operator). It shows the M2 failure comes from the phase, not
from the tactic script.
-/

open scoped ComplexConjugate

namespace PhysProof.S1062CPT.ControlM2

open PhysProof.S1062CPT.FreeField

theorem twist_keeps_law (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    (freeTwist m hm (Circle.exp 0)).toFun (onePt m hm f) =
      onePt m hm (PauliJordan.reflect f) := by
  rw [freeTwist_onePt]
  have hc : conj ((Circle.exp 0 : Circle) : ℂ) = 1 := by
    simp [Circle.coe_exp, Complex.exp_pi_mul_I]
  rw [hc, one_smul]

end PhysProof.S1062CPT.ControlM2
