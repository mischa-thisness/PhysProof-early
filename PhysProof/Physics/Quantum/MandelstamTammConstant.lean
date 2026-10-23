/- @dashboard
id: mandelstam_tamm_constant
label: Quantum Speed Limit Coefficients pi/2, 2/pi (derived)
domain: quantum
phase: 10
difficulty: easy
blockedBy:
blocks:
desc: Closed-form derivation of the dimensionless quantum-speed-limit saturation coefficients -- the Mandelstam-Tamm / Margolus-Levitin minimum tau*DeltaE/hbar = pi/2 and the Lloyd computation ceiling 2/pi -- each enclosed in a kernel-checked rational band from Mathlib's pi bounds, replacing the hand-typed 1.5708 / 0.6366 literals in QuantumSpeedLimitTest.
relevance: The QSL prefactor pi/2 (Mandelstam-Tamm 1945, Margolus-Levitin 1998) and its inverse 2/pi (Lloyd's ultimate-laptop ceiling, 2000) are universal constants of unitary quantum dynamics. Previously the validation node asserted 1.5708 and 0.6366 as hand-entered decimals; this module DEFINES the closed forms pi/2 and 2/pi and proves each lies in a rational band derived from Mathlib's pi_gt_d4 / pi_lt_d4. A witness-depth upgrade (docs/WITNESS-DEPTH.md): the saturation CONSTANT is now a theorem. HONEST SCOPE (prose corrected s797 -- 2026-08-06 audit: code had outrun the documentation): this module derives the constant only; the physical inequality tau*DeltaE >= pi*hbar/2 is not proved HERE, but it is no longer open -- since s700 HilbertSpaceQM.lean proves the cos^2 survival bound (survivalProbability_ge_cosSq) and the orthogonalization speed limit pi/2 <= DeltaE*tau (orthogonalization_time_bound), both sorry-free via the arccos geodesic bound arccos_survivalProbability_le. The energy-MEAN Margolus-Levitin form remains the asserted axiom margolus_levitin_action_lower_bound_axiom.
ref: Mandelstam & Tamm, J. Phys. USSR 9, 249 (1945); Margolus & Levitin, Physica D 120, 188 (1998); Lloyd, Nature 406, 1047 (2000)
url: https://en.wikipedia.org/wiki/Margolus%E2%80%93Levitin_theorem
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
There is a universal speed limit on how fast any quantum system can morph into a completely different state, and the limit carries a fixed dimensionless number, pi/2 — like every car in a class sharing the same redline on the dial. This file pins that number, and its flip-side 2/pi (the ultimate ceiling on computing speed), as the **exact constants** pi/2 and 2/pi caught inside tight guaranteed brackets, the two meeting at a shared unit pivot since their product is exactly 1. It is candid that it captures only the number on the gauge; the physical speed-limit law itself — the road past the sign — is proved in the neighbouring HilbertSpaceQM module (orthogonalization_time_bound), not here.
confidence: 72
breaks: A dial and redline suggest a measured speed and an upper cap, but the module derives only the dimensionless constant (a minimum-time saturation bound), not any dynamics or the physical inequality tau*DeltaE >= pi*hbar/2; the dashed road stands in for that law, which lives in HilbertSpaceQM (proved s700) rather than in this module.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M 14 52 A 26 26 0 0 1 66 52" stroke="var(--text2)"/>
  <circle cx="40" cy="52" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="40" y1="52" x2="55" y2="34" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="56.7" y1="34.7" x2="59.5" y2="31.9" stroke="var(--green)"/>
  <line x1="54.1" y1="32.6" x2="56.5" y2="29.3" stroke="var(--green)"/>
  <line x1="40" y1="52" x2="24" y2="36" stroke="var(--green)"/>
  <circle cx="21.6" cy="33.6" r="2.6" stroke="var(--green)"/>
  <path d="M 22 68 L 56 68" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <polyline points="52,64 58,68 52,72" stroke="var(--amber)"/>
</svg>
-/
/-
# Quantum-speed-limit saturation coefficients, derived

Unitary evolution between orthogonal quantum states obeys two universal speed
limits with the same dimensionless prefactor:

* **Mandelstam–Tamm (1945)** — `τ · ΔE / ℏ ≥ π/2`, saturated by a two-level
  system on a great circle; the minimum coefficient is `π/2 ≈ 1.5708`.
* **Margolus–Levitin (1998)** — `τ · ⟨E⟩ / ℏ ≥ π/2`, same prefactor via mean
  energy above the ground state.
* **Lloyd (2000)** — the inverse, `ops / (⟨E⟩ τ / ℏ) ≤ 2/π ≈ 0.6366`, the
  dimensionless ultimate-laptop computation ceiling.

This file pins the closed forms `mtSaturationCoefficient := π/2` and
`lloydCeilingCoefficient := 2/π` as Lean definitions and *derives* rational
enclosures of each from Mathlib's `π` bounds, rather than asserting `1.5708` and
`0.6366`. The exact inverse relation `(π/2)·(2/π) = 1` is proved as a closed-form
identity (`mt_lloyd_product_eq_one`).

## What is derived here vs. proved in HilbertSpaceQM

(Prose corrected s797 — 2026-08-06 audit: code had outrun the documentation.
This section previously said steps (iv)–(v) "remain open" / were "multi-session
new mathematics"; they were closed in s700.)

The **dimensionless saturation constant** `π/2` is derived here. The **physical
inequality** `τ·ΔE ≥ πℏ/2` is *not proved in this module* — but it is no longer
open. The full chain lives in `PhysProof/Physics/Quantum/HilbertSpaceQM.lean`:
(i) the general Ehrenfest bridge `d⟨A⟩/dt = i⟨[H,A]⟩` is `ehrenfest_general`
(s696); (ii) the survival amplitude `A(t) = ⟪ψ, U(t)ψ⟫`, its evolution law
`A'(t) = -i⟪ψ, H U(t)ψ⟫`, and the phase-inclusive constant-speed identity
`‖d/dt(U(t)ψ)‖ = ‖Hψ‖` are `survivalAmplitude_hasDerivAt` and
`timeEvolution_speed` (s697); (iii) the **projective** constant speed
`‖(H−⟨H⟩)U(t)ψ‖ = ΔE` is `timeEvolution_projective_speed`, and the
survival-probability object is `survivalProbability` +
`survivalProbability_{zero,nonneg,le_one}` (s698); (iv) the survival-probability
cos-lower-bound `P(t) ≥ cos²(ΔE·t)` for `ΔE·t ≤ π/2` is
`survivalProbability_ge_cosSq` (s700); and (v) the closing speed limit
`π/2 ≤ ΔE·τ` at orthogonalization is `orthogonalization_time_bound` (s700) —
(iv) and (v) proved via the Fubini–Study geodesic bound
`arccos_survivalProbability_le` (a fencing argument), not the `arcsin`
integration this section once anticipated. All are sorry-free (the Robertson
root is the sorry-free `uncertainty_principle`). The energy-*mean*
Margolus–Levitin form is, since 2026-10-22, the theorem
`margolus_levitin_action_lower_bound_axiom` (`MathLibDebt.lean`; historical name
retained, proved from the spectral construction). This module
remains the witness-depth upgrade of the *constant*, mirroring `BCSGapRatio`.

## References
* L. Mandelstam, I. Tamm, *The uncertainty relation between energy and time in
  non-relativistic quantum mechanics*, J. Phys. USSR 9, 249 (1945).
* N. Margolus, L. B. Levitin, *The maximum speed of dynamical evolution*,
  Physica D 120, 188 (1998).
* S. Lloyd, *Ultimate physical limits to computation*, Nature 406, 1047 (2000).
-/

import Mathlib.Analysis.Real.Pi.Bounds

set_option autoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false

namespace PhysProof

/-- The Mandelstam–Tamm / Margolus–Levitin dimensionless saturation coefficient:
    the minimum of `τ·ΔE/ℏ` over orthogonalizing unitary evolutions, in closed
    form `π/2` (saturated by a two-level great-circle). This is a genuine closed
    form built from `Real.pi`, not a hand-entered number. -/
noncomputable def mtSaturationCoefficient : ℝ := Real.pi / 2

/-- The Lloyd computation-ceiling coefficient: the maximum of `ops/(⟨E⟩τ/ℏ)`,
    in closed form `2/π` — the exact inverse of the MT/ML coefficient. -/
noncomputable def lloydCeilingCoefficient : ℝ := 2 / Real.pi

/-- **The MT/ML coefficient lies in the kernel-checked band `[1.5707, 1.5709]`.**
    Derived from `Real.pi_gt_d4` (3.1415 < π) and `Real.pi_lt_d4` (π < 3.1416):
    `1.57075 < π/2 < 1.5708`. Contains the measured central value `1.5708`. -/
theorem mtSaturationCoefficient_mem_band :
    mtSaturationCoefficient ∈ Set.Icc ((15707 : ℝ) / 10000) ((15709 : ℝ) / 10000) := by
  unfold mtSaturationCoefficient
  constructor
  · linarith [Real.pi_gt_d4]
  · linarith [Real.pi_lt_d4]

/-- The MT/ML coefficient exceeds 1 (`π/2 > 1`). -/
theorem mtSaturationCoefficient_gt_one : (1 : ℝ) < mtSaturationCoefficient := by
  unfold mtSaturationCoefficient; linarith [Real.pi_gt_three]

/-- **The Lloyd ceiling coefficient lies in the band `[0.63661, 0.63664]`.**
    Derived from the same `π` bounds via `2/π`: `0.6366183 < 2/π < 0.6366386`.
    Contains the measured central value `0.6366`. -/
theorem lloydCeilingCoefficient_mem_band :
    lloydCeilingCoefficient ∈ Set.Icc ((63661 : ℝ) / 100000) ((63664 : ℝ) / 100000) := by
  unfold lloydCeilingCoefficient
  have hpi : (0 : ℝ) < Real.pi := Real.pi_pos
  constructor
  · rw [le_div_iff₀ hpi]; nlinarith [Real.pi_lt_d4]
  · rw [div_le_iff₀ hpi]; nlinarith [Real.pi_gt_d4]

/-- The Lloyd coefficient is below 1 (`2/π < 1`). -/
theorem lloydCeilingCoefficient_lt_one : lloydCeilingCoefficient < 1 := by
  unfold lloydCeilingCoefficient
  rw [div_lt_one Real.pi_pos]; linarith [Real.pi_gt_three]

/-- **The MT/ML and Lloyd coefficients are exact inverses: `(π/2)·(2/π) = 1`.**
    A closed-form identity (the node's `mt_lloyd_product_near_unity` is the
    rational shadow of this exact fact). -/
theorem mt_lloyd_product_eq_one :
    mtSaturationCoefficient * lloydCeilingCoefficient = 1 := by
  unfold mtSaturationCoefficient lloydCeilingCoefficient
  field_simp

/-! ### Type checks -/

#check mtSaturationCoefficient_mem_band
#check lloydCeilingCoefficient_mem_band
#check mt_lloyd_product_eq_one

-- Axiom-cleanliness: only the standard `propext`/`Classical.choice`/`Quot.sound`.
#print axioms mtSaturationCoefficient_mem_band
#print axioms lloydCeilingCoefficient_mem_band
#print axioms mt_lloyd_product_eq_one

end PhysProof
