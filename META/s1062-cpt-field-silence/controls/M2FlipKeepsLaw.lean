import «META».«s1062-cpt-field-silence».FreeFieldPhaseFlip

set_option autoImplicit false
set_option linter.unusedSimpArgs false

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control for the free-field reversal).

The naive reading at the free field: the flipped operator `Θ_π = Θ ∘ V_{e^{iπ}}`, which meets
the CPT conclusion (`freeTwist_conclusion`), keeps the field law on one-particle vectors,
`Θ_π (φ(f) Ω) = φ(reflect f) Ω` for every real test function `f`. Same tactic script as the
twin `M2FlipKeepsLawTwin.lean`; the only change is the phase angle `Real.pi` for `0`. The script
must stop at the claim that the phase `conj (e^{iπ})` equals `1`; it is `-1`
(`flip_onePt`, `flip_ne_of_ne_zero`, `flip_reverses_field`).
-/

open scoped ComplexConjugate

namespace PhysProof.S1062CPT.ControlM2

open PhysProof.S1062CPT.FreeField

theorem twist_keeps_law (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    (freeTwist m hm (Circle.exp Real.pi)).toFun (onePt m hm f) =
      onePt m hm (PauliJordan.reflect f) := by
  rw [freeTwist_onePt]
  have hc : conj ((Circle.exp Real.pi : Circle) : ℂ) = 1 := by
    simp [Circle.coe_exp, Complex.exp_pi_mul_I]
  rw [hc, one_smul]

end PhysProof.S1062CPT.ControlM2
