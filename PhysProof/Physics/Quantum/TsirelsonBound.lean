/- @dashboard
id: tsirelson_operator_bound
label: Tsirelson Bound (operator core)
domain: quantum_info
phase: 10
difficulty: medium
blockedBy:
blocks:
desc: The operator-theoretic core of Tsirelson's bound — a genuine C*-algebra norm bound, strengthening the existing arithmetic stub (2*sqrt 2 = sqrt 8) in BellTheorem.
relevance: The quantum CHSH ceiling S <= 2*sqrt(2) (Tsirelson 1980) is the maximum quantum violation of the Bell/CHSH inequality. BellTheorem.tsirelson_bound proves only the arithmetic identity 2*sqrt 2 = sqrt 8; this module supplies the genuine operator content via the C*-identity: a self-adjoint operator whose square has norm at most 8 has norm at most 2*sqrt(2). For the CHSH operator C = A0B0+A0B1+A1B0-A1B1 built from +-1 observables on commuting subsystems, the sum-of-squares identity C^2 = 4 - [A0,A1][B0,B1] bounds the commutator product by 4 and hence ||C^2|| <= 8, so ||C|| <= 2*sqrt(2). A witness-depth upgrade for the Bell/CHSH cluster.
ref: Tsirelson (Cirel'son), Lett. Math. Phys. 4, 93 (1980); Landau, Phys. Lett. A 120, 54 (1987)
url: https://en.wikipedia.org/wiki/Tsirelson%27s_bound
integrity: 100
findings: 0
contagion: 0
-/
/-
# Tsirelson's bound: the operator-theoretic core

`PhysProof/Physics/Quantum/BellTheorem.lean` proves `tsirelson_bound`, but that is
only the *arithmetic* identity `2·√2 = √8` together with `2 < 2·√2`. The genuine
content of Tsirelson's bound is operator-theoretic: in a C\*-algebra, a
self-adjoint element `C` whose square has norm at most `8` satisfies
`‖C‖ ≤ 2·√2`. This file proves exactly that, using the C\*-identity
`‖C·C‖ = ‖C‖²` (Mathlib's `IsSelfAdjoint.norm_mul_self`).

## The connection to CHSH

For the CHSH operator `C = A₀B₀ + A₀B₁ + A₁B₀ − A₁B₁` built from ±1-valued
observables (self-adjoint involutions `Aᵢ² = Bⱼ² = 1`) on two commuting
subsystems, the sum-of-squares identity

    C² = 4·1 − [A₀,A₁]·[B₀,B₁]

holds (Landau 1987), and `‖[A₀,A₁]‖ ≤ 2`, `‖[B₀,B₁]‖ ≤ 2`, so
`‖C²‖ ≤ 4 + 2·2 = 8`. The lemma below then yields the Tsirelson ceiling
`‖C‖ ≤ 2·√2`. The SOS identity and commutator bound are the remaining
(textbook, in-house) bricks; the norm step — the part the existing stub lacks —
is proved here.
-/

import Mathlib.Analysis.CStarAlgebra.Basic
import Mathlib.Data.Real.Sqrt

set_option autoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false

namespace PhysProof.Tsirelson

variable {E : Type*} [NormedRing E] [StarRing E] [CStarRing E]

/-- `√8 = 2·√2`. -/
theorem sqrt_eight_eq : Real.sqrt 8 = 2 * Real.sqrt 2 := by
  rw [show (8 : ℝ) = 2 ^ 2 * 2 by norm_num, Real.sqrt_mul (by positivity) 2,
      Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 2)]

/-- **The operator-theoretic core of Tsirelson's bound.** In a C\*-algebra, any
    self-adjoint element `C` whose square has norm at most `8` satisfies
    `‖C‖ ≤ 2·√2`.

    This is the genuine quantitative content of Tsirelson's bound, beyond the
    arithmetic identity `2·√2 = √8`: it converts the sum-of-squares bound
    `‖C²‖ ≤ 8` (which for the CHSH operator follows from
    `C² = 4 − [A₀,A₁][B₀,B₁]`) into the norm ceiling, via the C\*-identity
    `‖C·C‖ = ‖C‖²`. -/
theorem norm_le_two_sqrt_two_of_normSq_le_eight
    (C : E) (hC : IsSelfAdjoint C) (h : ‖C * C‖ ≤ 8) :
    ‖C‖ ≤ 2 * Real.sqrt 2 := by
  have hsq : ‖C‖ ^ 2 ≤ 8 := by
    rw [hC.norm_mul_self] at h; exact h
  have hnn : (0 : ℝ) ≤ ‖C‖ := norm_nonneg C
  calc ‖C‖ = Real.sqrt (‖C‖ ^ 2) := (Real.sqrt_sq hnn).symm
    _ ≤ Real.sqrt 8 := Real.sqrt_le_sqrt hsq
    _ = 2 * Real.sqrt 2 := sqrt_eight_eq

/-! ### Type checks -/

#check @norm_le_two_sqrt_two_of_normSq_le_eight
#check sqrt_eight_eq

end PhysProof.Tsirelson
