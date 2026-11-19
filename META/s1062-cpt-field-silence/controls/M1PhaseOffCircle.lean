import «META».«s1062-cpt-field-silence».CPTPhaseFamily

set_option autoImplicit false

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control for `twist`).

The involution step of `PhysProof.S1062CPT.twist` with the phase `u` an arbitrary complex number
instead of a point of the unit circle. Same tactic script as the twin
`M1PhaseOffCircleTwin.lean`; the only change is the binder `(u : ℂ)` for `(u : Circle)`. The
script must stop at the unimodularity claim `‖u‖ = 1`, which is false for general `u`
(`no_cpt_with_nonunit_phase` proves that no `CPTOperator` has the map `Θ ∘ V_u` when
`‖u‖ ≠ 1` and some nonzero vector is orthogonal to `Ω`).
-/

open scoped ComplexConjugate InnerProductSpace

namespace PhysProof.S1062CPT.ControlM1

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] {Ω : H}

theorem twist_involutive_offCircle (Θ : CPTOperator H) (hΩ : ⟪Ω, Ω⟫_ℂ = 1)
    (hΘΩ : Θ.toFun Ω = Ω) (u : ℂ) (x : H) :
    Θ.toFun (vacPhase Ω u (Θ.toFun (vacPhase Ω u x))) = x := by
  have hu : ‖(u : ℂ)‖ = 1 := by try simp
  rw [cpt_conj_vacPhase Θ hΘΩ, vacPhase_comp hΩ, Complex.conj_mul', hu]
  simp [vacPhase_one]

end PhysProof.S1062CPT.ControlM1
