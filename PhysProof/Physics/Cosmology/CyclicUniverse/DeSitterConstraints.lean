/- @dashboard
id: cyclic_universe_desitter_constraints
label: Quantum Cyclic Universe — de Sitter Constraints on the Spacetime Map
domain: cosmology_gravity
phase: 10
difficulty: medium
blocks:
blockedBy: cyclic_universe_spectrum
desc: Attacks the paper's open 'de Sitter spacetime map' — without deriving the state-to-spacetime map (which stays open), formalizes the Gibbons-Hawking thermodynamic constraints any valid map MUST reproduce: S = A/4 = π/(G H²) = 3π/(G Λ), T = H/2π, the entropy-temperature product 1/(2GH), entropy strictly antitone in Λ, and the Banks-Fischler dimension D = e^S fixed by the measured cosmological constant (so the Hilbert dimension is NOT a free parameter).
relevance: Carroll-Diachenko-Dulani offer a conjectural de Sitter spacetime interpretation (§V) but state plainly they have no map from the Hilbert-space state to a semiclassical spacetime. This node does not supply that map. Instead it pins the NECESSARY thermodynamic boundary data any successful map must reproduce — the Gibbons-Hawking (1977) de Sitter entropy S = A/4 = 3π/(GΛ) and temperature T = H/2π — and the Banks-Fischler relation D ~ e^{S_dS} that fixes the model's Hilbert dimension from the measured Λ. Two consequences are formal theorems: (1) entropy (hence dimension) is strictly DECREASING in the cosmological constant, so the observed tiny Λ forces an enormous S_dS ~ 10^122 and D ~ e^{10^122}; (2) the dimension is a determined function of (G, Λ), not a tunable input — turning the cosmological-constant problem into Banks-Fischler's "why is dim H what it is?" The map remains open; its target thermodynamics is now kernel-checked.
diffRationale: Medium. de Sitter horizon thermodynamics in natural units: area/entropy/temperature definitions, the A/4 and 3π/(GΛ) identities (field_simp + ring), entropy-temperature product, strict antitonicity in Λ (div monotonicity), and exp-monotonic dimension. Zero axioms, zero sorrys.
ref: Gibbons & Hawking, Phys. Rev. D 15, 2738 (1977); Banks & Fischler (holographic dimension); Carroll-Diachenko-Dulani arXiv:2605.30405 (2026) §V
url: https://doi.org/10.1103/PhysRevD.15.2738
links:
  - Gibbons, Hawking 1977: Cosmological event horizons, thermodynamics, and particle creation | https://doi.org/10.1103/PhysRevD.15.2738 | paper
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
Our universe appears to be hurtling toward an empty de Sitter state whose tiny cosmological constant is one of physics' deepest puzzles, and this module asks what any quantum theory of such a universe must reproduce thermodynamically. It attacks the open "spacetime map" problem of Carroll, Diachenko and Dulani (arXiv:2605.30405, §V), who sketch a conjectural de Sitter interpretation of their cyclic universe but admit they have no map from the Hilbert-space state to a semiclassical spacetime. Rather than supply that map, the file fixes the boundary data the map must hit. In natural units a DeSitterPatch carries Hubble rate H and Newton constant G; entropy_eq_area_div_four and entropy_eq establish the Gibbons-Hawking (1977) horizon law S = A/4 = π/(GH²), entropy_eq_via_Lambda rewrites it as S = 3π/(GΛ), and temperature_eq plus entropy_temperature_product give T = H/2π and S·T = 1/(2GH). Two genuine consequences follow: dS_entropy_strictAnti and dS_dimension_strictAnti prove entropy and the Banks-Fischler Hilbert dimension D = e^S are strictly decreasing in Λ, so the measured Λ ~ 10⁻¹²² forces S_dS ~ 10¹²² and an astronomically large D; dimension_determined_by_Lambda pins D = e^{3π/(GΛ)} as a function of (G, Λ), recasting the cosmological-constant problem. Status: the module is fully proved with zero sorrys and zero axioms, every theorem closed by rfl, field_simp, or monotonicity lemmas, with assert_no_sorry guards; the underlying state-to-spacetime map remains honestly open and is not claimed here.
-/

/- PLAIN
Imagine you cannot yet draw the blueprint for a sealed room, but you have nailed down exactly what temperature it must hold and how much it can store, because both numbers are fixed the moment you measure how slowly the room is expanding. This file does that for an empty, ever-expanding universe: it never builds the **de Sitter** spacetime itself (the inner blueprint stays a dashed outline), but it locks in the required entropy, temperature, and storage capacity that any honest construction would have to match — and proves the slower the expansion, the vastly larger the room.
confidence: 70
breaks: The 'storage capacity' image flattens the quantum-gravity Hilbert dimension D = e^S into ordinary shelf space, and the actual state-to-spacetime map is deliberately left unbuilt.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="50" cy="40" r="22" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="42" y="33" width="16" height="14" rx="1.5" stroke="var(--amber)" stroke-dasharray="3 2.6"/>
  <circle cx="14" cy="58" r="7" stroke="var(--text2)"/>
  <line x1="21" y1="53" x2="30" y2="46" stroke="var(--text2)"/>
  <polyline points="27.5,45 30.5,46 29.5,49" stroke="var(--text2)"/>
  <line x1="74" y1="22" x2="74" y2="42" stroke="var(--text2)"/>
  <line x1="74" y1="41" x2="74" y2="30" stroke="var(--green)" stroke-width="2.6"/>
  <circle cx="74" cy="45" r="3" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under the Apache 2.0 license.

# The quantum cyclic universe: de Sitter constraints on the (open) spacetime map

An attack on the paper's open **spacetime-interpretation** problem
(**arXiv:2605.30405v1**, §V). Carroll-Diachenko-Dulani sketch a conjectural de Sitter
spacetime for the cyclic universe but state plainly that they have no map from the
Hilbert-space state `|ψ⟩` to a semiclassical spacetime.

This file does **not** supply that map; deriving state → spacetime emergence remains open.
What it does is pin down the *necessary thermodynamic boundary data* that any successful map
must reproduce, in natural units `ℏ = c = k_B = 1`:

* `entropy_eq_area_div_four`, `entropy_eq` — the Gibbons-Hawking horizon entropy
  `S = A/4 = π/(G H²)`.
* `entropy_eq_via_Lambda` — in terms of the cosmological constant, `S = 3π/(G Λ)`
  (with `Λ = 3H²`).
* `temperature_eq`, `entropy_temperature_product` — the de Sitter temperature `T = H/(2π)`
  and the product `S · T = 1/(2GH)`.
* `dS_entropy_strictAnti` — entropy is **strictly decreasing in `Λ`**: the observed tiny
  cosmological constant forces an enormous `S_dS ~ 10^122`.
* `dS_dimension_strictAnti`, `dimension_determined_by_Lambda` — via Banks-Fischler
  `D ~ e^{S_dS}`, the Hilbert dimension is a *determined function* of `(G, Λ)`, **not a free
  parameter**. This recasts the cosmological-constant problem as "why is `dim ℋ` what it is?"

The map remains open; its target thermodynamics is now kernel-checked, and the model's
single structural input — the finite dimension — is tied to the measured `Λ`.

Charter Layer: Physics/Cosmology. No axiom, no sorry.

## References
* G. W. Gibbons, S. W. Hawking, "Cosmological event horizons, thermodynamics, and particle
  creation," Phys. Rev. D 15, 2738 (1977).
* T. Banks, W. Fischler, holographic finiteness of de Sitter Hilbert space.
* S. M. Carroll, N. Diachenko, S. Dulani, arXiv:2605.30405v1 [gr-qc] (2026), §V.
-/

import PhysProof.Physics.Cosmology.CyclicUniverse.Spectrum
import Mathlib.Analysis.SpecialFunctions.Exp

set_option linter.style.longLine false

namespace PhysProof
namespace CyclicUniverse

open Real

/-- A **de Sitter static patch** in natural units, parameterised by the Hubble rate `H > 0`
    and Newton's constant `G > 0`. -/
structure DeSitterPatch where
  /-- Hubble rate (inverse horizon radius). -/
  H : ℝ
  /-- Newton's constant. -/
  G : ℝ
  H_pos : 0 < H
  G_pos : 0 < G

namespace DeSitterPatch

variable (P : DeSitterPatch)

/-- Horizon radius `R = 1/H`. -/
noncomputable def horizonRadius : ℝ := 1 / P.H
/-- Horizon area `A = 4π R² = 4π/H²`. -/
noncomputable def horizonArea : ℝ := 4 * Real.pi / P.H ^ 2
/-- Gibbons-Hawking entropy `S = A/(4G)`. -/
noncomputable def entropy : ℝ := P.horizonArea / (4 * P.G)
/-- Gibbons-Hawking temperature `T = H/(2π)`. -/
noncomputable def temperature : ℝ := P.H / (2 * Real.pi)
/-- Cosmological constant `Λ = 3H²`. -/
noncomputable def cosmologicalConstant : ℝ := 3 * P.H ^ 2
/-- Banks-Fischler Hilbert dimension `D ~ e^{S}`. -/
noncomputable def hilbertDim : ℝ := Real.exp P.entropy

/-- **Area law.** The entropy is one quarter of the horizon area (per `G`): `S = A/(4G)`. -/
theorem entropy_eq_area_div_four : P.entropy = P.horizonArea / (4 * P.G) := rfl

/-- **Closed form.** `S = π/(G H²)`. -/
theorem entropy_eq : P.entropy = Real.pi / (P.G * P.H ^ 2) := by
  unfold entropy horizonArea
  have hH : P.H ^ 2 ≠ 0 := pow_ne_zero 2 P.H_pos.ne'
  have hG : P.G ≠ 0 := P.G_pos.ne'
  field_simp

/-- **In terms of the cosmological constant.** `S = 3π/(G Λ)` with `Λ = 3H²`. -/
theorem entropy_eq_via_Lambda : P.entropy = 3 * Real.pi / (P.G * P.cosmologicalConstant) := by
  rw [entropy_eq]
  unfold cosmologicalConstant
  have hH : P.H ^ 2 ≠ 0 := pow_ne_zero 2 P.H_pos.ne'
  have hG : P.G ≠ 0 := P.G_pos.ne'
  field_simp

/-- The de Sitter temperature in closed form: `T = H/(2π)`. -/
theorem temperature_eq : P.temperature = P.H / (2 * Real.pi) := rfl

/-- The entropy is positive. -/
theorem entropy_pos : 0 < P.entropy := by
  rw [entropy_eq]
  have hG := P.G_pos
  have hH : 0 < P.H ^ 2 := pow_pos P.H_pos 2
  positivity

/-- The temperature is positive. -/
theorem temperature_pos : 0 < P.temperature := by
  rw [temperature_eq]; have := P.H_pos; positivity

/-- **Entropy-temperature product** `S · T = 1/(2GH)`. -/
theorem entropy_temperature_product :
    P.entropy * P.temperature = 1 / (2 * P.G * P.H) := by
  rw [entropy_eq, temperature_eq]
  have hH : P.H ≠ 0 := P.H_pos.ne'
  have hG : P.G ≠ 0 := P.G_pos.ne'
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  field_simp

end DeSitterPatch

/-! ## The cosmological constant fixes the entropy and the dimension -/

/-- de Sitter entropy as a function of `(G, Λ)`: `S = 3π/(G Λ)`. -/
noncomputable def dS_entropy (G Λ : ℝ) : ℝ := 3 * Real.pi / (G * Λ)

/-- Banks-Fischler dimension as a function of `(G, Λ)`: `D = e^{S}`. -/
noncomputable def dS_dimension (G Λ : ℝ) : ℝ := Real.exp (dS_entropy G Λ)

/-- **Entropy is strictly decreasing in the cosmological constant.** For fixed `G > 0` and
    positive `Λ₁ < Λ₂`, `S(Λ₂) < S(Λ₁)`: a smaller cosmological constant means a larger de
    Sitter entropy. The observed tiny `Λ` therefore forces an enormous `S_dS ~ 10^122`. -/
theorem dS_entropy_strictAnti {G Λ₁ Λ₂ : ℝ} (hG : 0 < G) (hΛ₁ : 0 < Λ₁) (hlt : Λ₁ < Λ₂) :
    dS_entropy G Λ₂ < dS_entropy G Λ₁ := by
  unfold dS_entropy
  have hpi : 0 < 3 * Real.pi := by positivity
  have hd1 : 0 < G * Λ₁ := mul_pos hG hΛ₁
  have hd2 : G * Λ₁ < G * Λ₂ := by apply mul_lt_mul_of_pos_left hlt hG
  exact div_lt_div_of_pos_left hpi hd1 hd2

/-- **The Hilbert dimension is strictly decreasing in `Λ`** (Banks-Fischler `D = e^S`):
    a smaller cosmological constant means an exponentially larger Hilbert space. -/
theorem dS_dimension_strictAnti {G Λ₁ Λ₂ : ℝ} (hG : 0 < G) (hΛ₁ : 0 < Λ₁) (hlt : Λ₁ < Λ₂) :
    dS_dimension G Λ₂ < dS_dimension G Λ₁ := by
  unfold dS_dimension
  exact Real.exp_lt_exp.mpr (dS_entropy_strictAnti hG hΛ₁ hlt)

/-- **The dimension is determined, not free.** `dim ℋ = e^{3π/(G Λ)}` is a function of the
    measured `(G, Λ)`. Following Banks-Fischler, this recasts the cosmological-constant
    problem: the finite dimensionality of Hilbert space is an *input* fixed by `Λ`, not a
    coupling to be tuned.

    Construction-tautology disclosure: this equation reads back the definition
    of `dS_dimension` verbatim (`rfl`) — it exists as a citable interface
    statement. The Banks–Fischler content lives in the definition's provenance
    and in the monotonicity theorems above, not in this restatement. -/
theorem dimension_determined_by_Lambda (G Λ : ℝ) :
    dS_dimension G Λ = Real.exp (3 * Real.pi / (G * Λ)) := rfl

/-- The de Sitter dimension is always positive (it is an exponential). -/
theorem dS_dimension_pos (G Λ : ℝ) : 0 < dS_dimension G Λ := Real.exp_pos _

/-! ## Type checks -/

#check @DeSitterPatch.entropy_eq_via_Lambda
#check @DeSitterPatch.entropy_temperature_product
#check @dS_entropy_strictAnti
#check @dimension_determined_by_Lambda

end CyclicUniverse
end PhysProof

-- ============================================================
-- Sorry/axiom regression guards (s611): the de Sitter constraints are clean.
namespace PhysProof
assert_no_sorry CyclicUniverse.DeSitterPatch.entropy_eq
assert_no_sorry CyclicUniverse.DeSitterPatch.entropy_eq_via_Lambda
assert_no_sorry CyclicUniverse.DeSitterPatch.entropy_temperature_product
assert_no_sorry CyclicUniverse.dS_entropy_strictAnti
assert_no_sorry CyclicUniverse.dS_dimension_strictAnti
assert_no_sorry CyclicUniverse.dimension_determined_by_Lambda
end PhysProof
-- ============================================================
