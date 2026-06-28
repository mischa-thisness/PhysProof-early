/- @dashboard
id: cyclic_universe_fine_tuning
label: Quantum Cyclic Universe — The Initial Condition, Quantified
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: cyclic_universe_entropy, cyclic_universe_bb_bound
desc: Attacks the paper's open 'fine-tuned low-entropy initial condition' by making it precise — S_QB ≥ 0 always, and a state concentrated in a single one-dimensional macrostate attains S_QB=0 (so the low-entropy condition is the natural Past Hypothesis sitting at the entropy floor, not an arbitrary input; uniqueness of the minimiser is not claimed), and the Boltzmann-Brain margin scales with the period: N_BB = Γ·T·V is strictly increasing in T, and a period below N_OO/(Γ·V) ~ e^(S_BB) guarantees ordinary observers dominate.
relevance: The cyclic universe requires a dramatically low-entropy initial condition (S_QB=0). The paper flags this as a fine-tuning. This node quantifies it honestly. First, S_QB ≥ 0 with equality attained by a state concentrated in a single 1-dimensional macrostate (past_hypothesis_is_entropy_minimum; that ONLY such states attain the minimum is not claimed): the low-entropy condition sits at the GLOBAL minimum of the entropy, i.e. the same Past Hypothesis that standard cosmology already assumes — not an extra independent tuning. Second, the payoff of the short period is made rigorous: the expected Boltzmann-Brain count N_BB = Γ·T·V is strictly increasing in the period T (bbCount_strictMono), and for any period below the threshold N_OO/(Γ·V) — which, with Γ ~ e^(-S_BB), equals N_OO·e^(S_BB)/V ~ e^(10^66) — ordinary observers strictly outnumber Boltzmann Brains (bb_safe_of_period_lt). The fine-tuning that remains is the standard Past Hypothesis plus the (dense, see commensurability_origin) spectrum condition; this node shows the BB problem is defeated by the period, not by extra tuning.
diffRationale: Easy. Entropy-minimum is a repackage of SQB_nonneg + SQB_zero_of_concentrated; the BB-margin is monotonicity and a one-step inequality (mul_lt_mul_of_pos_left) plus the exp(-S) threshold rewrite. Zero axioms, zero sorrys.
ref: Carroll, Diachenko, Dulani, arXiv:2605.30405 (2026), §III-IV; Dyson-Kleban-Susskind (Boltzmann Brains)
url: https://arxiv.org/abs/2605.30405
links:
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
This module confronts one of the three open problems flagged in Carroll, Diachenko, and Dulani's quantum cyclic universe (arXiv:2605.30405, sections III-IV): the dramatically low-entropy initial condition the model demands looks like an awkward fine-tuning. Rather than eliminate the puzzle, the file makes it precise and shows it is not an extra free parameter. The first result, past_hypothesis_is_entropy_minimum, packages two facts about the quantum Boltzmann entropy SQB of a coarse-grained state: it is nonnegative for every admissible state (via SQB_nonneg) and vanishes for a state concentrated in a single one-dimensional macrostate (via SQB_zero_of_concentrated — the witness leaves the other macrostates free to have dimension greater than one, so the vanishing is a property of the state, not of a degenerate coarse-graining; uniqueness of the minimising states is not claimed), so the required low-entropy start sits at the global entropy minimum, the same Past Hypothesis conventional cosmology already assumes. The second strand quantifies the Boltzmann-Brain margin in a de Sitter Hubble volume: bbCount defines N_BB = Gamma*T*V (paper eq. 26), bbCount_strictMono proves it is strictly increasing in the period T, bb_safe_of_period_lt shows any period below the threshold N_OO/(Gamma*V) lets ordinary observers strictly outnumber Boltzmann Brains, and bb_threshold_via_entropy rewrites that threshold using Gamma = exp(-S_BB) into N_OO*exp(S_BB)/V, recovering the paper's roughly exp(10^66) window (eqs. 27-28) tied to the cosmological-constant-driven de Sitter fluctuation rate. The deeper why-the-minimum question is left openly unsolved, as in standard cosmology. Formalization status: all four theorems are fully proved with no sorry and no axiom, each backed by an assert_no_sorry regression guard.
-/

/- PLAIN
Think of clutter in a room: it can never drop below zero, and a room with everything piled in exactly one spot is as tidy as a room can be — so demanding that the universe begin perfectly tidy is not a strange extra rule, it is just starting at the very bottom of the clutter scale (the **quantum Past Hypothesis** as the entropy floor, shown as the green dot resting on the baseline). The file also shows that the longer each cosmic cycle runs, the more random flukes — fleeting Boltzmann Brains, observers that assemble by sheer chance — pile up (the amber line climbing with more open circles); keep each cycle short enough — left of the green threshold — and the genuine, ordinary observers always outnumber the flukes.
confidence: 73
breaks: The clutter image hides that the entropy is a quantum coarse-grained Boltzmann functional with uniqueness of the tidiest state not claimed, and that Boltzmann Brains are thermal vacuum fluctuations in a de Sitter horizon volume, not stray household mess.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="60" x2="70" y2="60" stroke="var(--text2)"/>
  <circle cx="20" cy="60" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <line x1="14" y1="44" x2="62" y2="44" stroke="var(--green)"/>
  <line x1="38" y1="44" x2="38" y2="60" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="14,60 38,44 60,22" stroke="var(--amber)" stroke-width="2"/>
  <circle cx="44" cy="38" r="2" stroke="var(--amber)"/>
  <circle cx="52" cy="30" r="2" stroke="var(--amber)"/>
  <circle cx="60" cy="22" r="2" stroke="var(--amber)"/>
</svg>
-/
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under the Apache 2.0 license.

# The quantum cyclic universe: the low-entropy initial condition, quantified

An attack on the paper's open **fine-tuned initial condition**
(**arXiv:2605.30405v1**). The cyclic universe needs a dramatically low-entropy initial
state (`S_QB = 0`), which the authors flag as a fine-tuning. This file does not eliminate
the fine-tuning; it makes it precise and shows it is *not extra*.

* `past_hypothesis_is_entropy_minimum` — `S_QB ≥ 0` always, with equality attained by a
  state concentrated in a single one-dimensional macrostate (uniqueness of the minimiser
  is not claimed). The low-entropy initial condition sits at the **global entropy
  minimum** — the natural Past Hypothesis that standard cosmology already assumes, not an
  independent free parameter.
* `bbCount_strictMono`, `bb_safe_of_period_lt`, `bb_threshold_via_entropy` — the
  **Boltzmann-Brain margin** scales with the period: `N_BB = Γ · T · V` is strictly
  increasing in `T`, and for any period below the threshold `N_OO/(Γ·V)` — which with
  `Γ ~ e^{-S_BB}` is `N_OO · e^{S_BB}/V ~ e^{10^66}` — ordinary observers strictly outnumber
  Boltzmann Brains. The short period, not extra tuning, is what defeats the BB problem.

Taken with `commensurability_origin` (commensurability is dense, hence not a physical
fine-tuning), the residual fine-tuning of the model reduces to the *standard* Past
Hypothesis. The deeper question — *why* the universe starts at its entropy minimum —
remains exactly as open as it is in conventional cosmology, and is not claimed solved here.

Charter Layer: Physics/Cosmology. No axiom, no sorry.

## References
* S. M. Carroll, N. Diachenko, S. Dulani, arXiv:2605.30405v1 [gr-qc] (2026), §III-IV.
* L. Dyson, M. Kleban, L. Susskind, "Disturbing Implications of a Cosmological Constant"
  (the Boltzmann-Brain problem).
-/

import PhysProof.Physics.Cosmology.CyclicUniverse.BoltzmannBrainBound

set_option linter.style.longLine false

namespace PhysProof
namespace CyclicUniverse

open Real

variable {D m : ℕ}

/-! ## The low-entropy initial condition is the global entropy minimum -/

/-- **The Quantum Past Hypothesis is a global entropy minimum.** The quantum Boltzmann
    entropy is nonnegative for every admissible state, and a state whose Born probability
    is concentrated in a single one-dimensional macrostate `a₀` (zero probability in every
    other macrostate) achieves `S_QB = 0`. So the model's low-entropy initial condition
    sits at the *minimum* of the entropy — the same Past Hypothesis standard cosmology
    assumes — not an extra free fine-tuning.

    The witness is non-degenerate: only `a₀` is required to be one-dimensional, so the
    coarse-graining may carry macrostates of dimension `> 1` and the entropy functional is
    *not* identically zero — the vanishing is a property of the concentrated state `α`
    (cf. `SQB_zero_of_concentrated`). What is proved is that the minimum value `0` is
    attained; *uniqueness* of the minimising states is not claimed. -/
theorem past_hypothesis_is_entropy_minimum
    (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ)
    (a₀ : Fin m) (hdim : C.dim a₀ = 1)
    (hconc : ∀ a, a ≠ a₀ → pa C α E a t = 0) :
    SQB C α E t = 0 ∧
      ∀ (β : Fin D → ℂ) (s : ℝ), (∀ a, 0 ≤ pa C β E a s) → 0 ≤ SQB C β E s :=
  ⟨SQB_zero_of_concentrated C α E t a₀ hdim hconc, fun β s hβ => SQB_nonneg C β E s hβ⟩

/-! ## The Boltzmann-Brain margin scales with the period -/

/-- Expected number of Boltzmann Brains in a de Sitter Hubble volume `V` over a time `T`
    (paper eq. 26): `N_BB = Γ_BB · T · V`. -/
def bbCount (Γ T V : ℝ) : ℝ := Γ * T * V

/-- **More time, more Boltzmann Brains.** For positive fluctuation rate `Γ` and volume `V`,
    the expected Boltzmann-Brain count is strictly increasing in the period `T`. -/
theorem bbCount_strictMono {Γ V : ℝ} (hΓ : 0 < Γ) (hV : 0 < V) :
    StrictMono (fun T => bbCount Γ T V) := by
  intro a b hab
  have hΓV : 0 < Γ * V := mul_pos hΓ hV
  show Γ * a * V < Γ * b * V
  calc Γ * a * V = (Γ * V) * a := by ring
    _ < (Γ * V) * b := mul_lt_mul_of_pos_left hab hΓV
    _ = Γ * b * V := by ring

/-- **A short period defeats Boltzmann-Brain domination.** If the period `T` is below the
    threshold `N_OO/(Γ·V)`, then the expected Boltzmann-Brain count is strictly less than the
    number `N_OO` of ordinary observers: ordinary observers win. -/
theorem bb_safe_of_period_lt {Γ V Noo T : ℝ} (hΓ : 0 < Γ) (hV : 0 < V)
    (h : T < Noo / (Γ * V)) :
    bbCount Γ T V < Noo := by
  have hΓV : 0 < Γ * V := mul_pos hΓ hV
  show Γ * T * V < Noo
  calc Γ * T * V = (Γ * V) * T := by ring
    _ < (Γ * V) * (Noo / (Γ * V)) := mul_lt_mul_of_pos_left h hΓV
    _ = Noo := by field_simp

/-- **The threshold is exponentially large in the Boltzmann-Brain entropy.** With the
    fluctuation rate `Γ = e^{-S_BB}`, the safe-period threshold is `N_OO · e^{S_BB}/V`. For
    `S_BB ~ 10^66` this is `~ e^{10^66}`, recovering the paper's window (eqs. 27-28). -/
theorem bb_threshold_via_entropy {S V Noo : ℝ} (hV : 0 < V) :
    Noo / (Real.exp (-S) * V) = Noo * Real.exp S / V := by
  rw [Real.exp_neg]
  have hexp : Real.exp S ≠ 0 := (Real.exp_pos S).ne'
  have hVne : V ≠ 0 := hV.ne'
  field_simp

/-! ## Type checks -/

#check @past_hypothesis_is_entropy_minimum
#check @bbCount_strictMono
#check @bb_safe_of_period_lt
#check @bb_threshold_via_entropy

end CyclicUniverse
end PhysProof

-- ============================================================
-- Sorry/axiom regression guards (s611): the fine-tuning quantification is clean.
namespace PhysProof
assert_no_sorry CyclicUniverse.past_hypothesis_is_entropy_minimum
assert_no_sorry CyclicUniverse.bbCount_strictMono
assert_no_sorry CyclicUniverse.bb_safe_of_period_lt
assert_no_sorry CyclicUniverse.bb_threshold_via_entropy
end PhysProof
-- ============================================================
