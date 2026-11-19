import «META».«s1062-cpt-field-silence».CPTPhaseFamily

set_option autoImplicit false

/-!
TWIN of mutant M1 -- EXPECTED TO PASS (positive control for the M1 harness).

Identical to `M1PhaseOffCircle.lean` except for the binder `(u : Circle)`. It shows the M1
failure comes from the phase leaving the unit circle, not from the tactic script.
-/

open scoped ComplexConjugate InnerProductSpace

namespace PhysProof.S1062CPT.ControlM1

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] {Ω : H}

theorem twist_involutive_onCircle (Θ : CPTOperator H) (hΩ : ⟪Ω, Ω⟫_ℂ = 1)
    (hΘΩ : Θ.toFun Ω = Ω) (u : Circle) (x : H) :
    Θ.toFun (vacPhase Ω u (Θ.toFun (vacPhase Ω u x))) = x := by
  have hu : ‖(u : ℂ)‖ = 1 := by try simp
  rw [cpt_conj_vacPhase Θ hΘΩ, vacPhase_comp hΩ, Complex.conj_mul', hu]
  simp [vacPhase_one]

end PhysProof.S1062CPT.ControlM1
