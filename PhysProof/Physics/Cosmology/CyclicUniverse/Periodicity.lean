/- @dashboard
id: cyclic_universe_periodicity
label: Quantum Cyclic Universe — Exact Periodicity
domain: cosmology_gravity
phase: 10
difficulty: medium
blocks: cyclic_universe_entropy, cyclic_universe_bb_bound
blockedBy: cyclic_universe_spectrum
desc: The mathematical heart of Carroll-Diachenko-Dulani (2026) — a commensurable spectrum makes unitary evolution exactly periodic (psi α E (t+T)=psi α E t, T=2π/ω), AND the converse necessity (an irrational energy ratio between two populated modes forbids any period).
relevance: A finite-dimensional unitary evolution is recurrent but generically never returns exactly (its orbit is dense on a (D-1)-torus). The paper's single non-generic assumption — commensurable energies, all integer multiples of one fiducial scale ω — collapses the dense torus to a closed one-dimensional loop: every phase advances by an integer multiple of 2π over T_*=2π/ω, so the state returns exactly. This node proves BOTH directions honestly: psi_periodic (commensurable ⟹ exactly periodic, via Complex.exp_int_mul_two_pi_mul_I) and period_forces_rational_ratio / no_period_of_irrational (exact periodicity ⟹ rational energy ratios among populated modes). Commensurability is therefore necessary, not decorative.
diffRationale: Medium. The forward direction is a clean exp-of-integer-multiple-of-2πi argument; the necessity direction extracts integer winding numbers from exp_eq_one_iff and reconstructs a rational ratio, refuting Irrational. Zero axioms, zero sorrys.
ref: Carroll, Diachenko, Dulani, arXiv:2605.30405 (2026), §II eqs. (6)-(7)
url: https://arxiv.org/abs/2605.30405
links:
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
This file formalizes when a quantum universe truly comes back to exactly where it started — the mathematical heart of Carroll, Diachenko, and Dulani's 2026 cyclic-cosmology paper (arXiv:2605.30405, §II, eqs. 6-7). A finite-dimensional unitary evolution always recurs arbitrarily close to its initial state, but generically never returns exactly, since its phases fill a torus densely; the paper's single non-generic assumption is that the energies are commensurable, all integer multiples of one fiducial scale ω, which collapses that dense torus to a closed loop with fundamental period T_* = 2π/ω. The module proves both halves of the resulting dichotomy. The forward direction, psi_periodic and its Function.Periodic repackaging psi_periodic', shows commensurability implies exact periodicity, resting on phase_one_iff (a real-valued repackaging of Complex.exp_eq_one_iff) so each per-mode phase factor e^{-iE_k T_*} equals one; psi_period_eq_initial specializes this to recover the initial state. The converse necessity, period_forces_rational_ratio and no_period_of_irrational, extracts integer winding numbers via phase_one_of_period and reconstructs a rational energy ratio between any two populated modes, so a single irrational ratio forbids any nonzero period. The empirical link is cosmological: exact recurrence of a quantum cyclic universe demands this commensurate-spectrum condition, not a decorative assumption. The formalization is complete and honest — zero sorrys, zero axioms, with assert_no_sorry guards on all seven theorems confirming both directions are genuinely closed.
-/

/- PLAIN
Picture several runners circling one track at different steady speeds, each like an energy mode whose phase is a position on the loop. They all cross the exact starting line together again only if their lap times are whole-number multiples of one shared beat, a property the file calls **Commensurable**. This module proves both sides of that fact for a quantum universe's evolving state: matched rhythms guarantee an exact return after one fundamental lap, and if even two runners' speeds sit in an irrational ratio, the whole group never lines up perfectly on the start line again.
confidence: 80
breaks: Runners-on-a-track captures the phases and the rational-vs-irrational lap ratio, but drops the complex amplitudes (only populated modes count) and the gap between arbitrarily-close recurrence and exact return.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><circle cx="40" cy="42" r="24" stroke="var(--green)" stroke-width="2.4"/><circle cx="40" cy="42" r="1.6" fill="var(--text2)" stroke="var(--text2)"/><line x1="40" y1="9" x2="40" y2="16" stroke="var(--text2)"/><line x1="40" y1="42" x2="35" y2="19" stroke="var(--green)"/><line x1="40" y1="42" x2="45" y2="19" stroke="var(--green)"/><line x1="40" y1="42" x2="60" y2="54" stroke="var(--amber)"/><circle cx="35" cy="19" r="2.6" fill="var(--green)" stroke="var(--green)"/><circle cx="45" cy="19" r="2.6" fill="var(--green)" stroke="var(--green)"/><circle cx="60" cy="54" r="2.6" stroke="var(--amber)"/><path d="M 56 17 A 27 27 0 0 1 64 26" stroke="var(--text2)"/><polyline points="61 24 64 26 62 29" stroke="var(--text2)"/></svg>
-/
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under the Apache 2.0 license.

# The quantum cyclic universe: exact periodicity from a commensurable spectrum

The mathematical heart of **arXiv:2605.30405v1** (Carroll-Diachenko-Dulani 2026), §II.

A finite-dimensional unitary evolution is *recurrent* (it returns arbitrarily close to its
start) by the quantum recurrence theorem, but generically never returns *exactly*: its
orbit is dense on a `(D-1)`-torus of phases. Carroll-Diachenko-Dulani observe that one
non-generic assumption changes this completely. If the (shifted) energies are
**commensurable** — all integer multiples of one fiducial scale `ω` — then every phase
advances by an integer multiple of `2π` after the period `T_* = 2π/ω`, and the state
returns *exactly* to itself. The orbit collapses from a dense torus-fill to a closed
one-dimensional loop.

This file proves both halves of that dichotomy, honestly:

* `psi_periodic` / `psi_periodic'` — **commensurable ⟹ exactly periodic** (paper eqs. 6-7).
  The proof is `Complex.exp_int_mul_two_pi_mul_I`: the per-mode phase factor over one
  period is `e^{-i E_k T_*} = e^{-2π i p_k} = 1`.
* `period_forces_rational_ratio` / `no_period_of_irrational` — **the converse necessity**:
  if the evolution is exactly periodic and two modes are populated, their energy ratio is
  forced to be *rational*. So commensurability is not a decorative hypothesis; it is exactly
  the condition for exact periodicity. A single irrational energy ratio destroys it.

Charter Layer: Physics/Cosmology. No axiom, no sorry.

## References
* S. M. Carroll, N. Diachenko, S. Dulani, arXiv:2605.30405v1 [gr-qc] (2026), §II, eqs. (6)-(7).
-/

import PhysProof.Physics.Cosmology.CyclicUniverse.Spectrum
import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.NumberTheory.Real.Irrational

-- The @dashboard block carries long prose (desc/relevance) by design.
set_option linter.style.longLine false

namespace PhysProof
namespace CyclicUniverse

open Complex Real

variable {D : ℕ}

/-! ## A phase is trivial exactly at integer multiples of `2π` -/

/-- `e^{iθ} = 1` (for real `θ`) iff `θ` is an integer multiple of `2π`. A thin real-valued
    repackaging of `Complex.exp_eq_one_iff`. -/
theorem phase_one_iff {θ : ℝ} :
    Complex.exp ((↑θ : ℂ) * Complex.I) = 1 ↔ ∃ n : ℤ, θ = (n : ℝ) * (2 * Real.pi) := by
  rw [Complex.exp_eq_one_iff]
  constructor
  · rintro ⟨n, hn⟩
    refine ⟨n, ?_⟩
    have hI : (↑θ : ℂ) * Complex.I = (↑((n : ℝ) * (2 * Real.pi)) : ℂ) * Complex.I := by
      rw [hn]; push_cast; ring
    have := mul_right_cancel₀ Complex.I_ne_zero hI
    exact_mod_cast this
  · rintro ⟨n, hn⟩
    exact ⟨n, by rw [hn]; push_cast; ring⟩

/-! ## Commensurable ⟹ exactly periodic (paper eqs. 6-7) -/

/-- **Exact periodicity.** If the spectrum is commensurable with fiducial scale `ω`, the
    evolved state returns to itself after the fundamental period `T_* = 2π/ω`:
    `psi α E (t + T_*) = psi α E t`. (Paper eqs. 6-7.) -/
theorem psi_periodic (α : Fin D → ℂ) {E : Fin D → ℝ} {ω : ℝ}
    (h : Commensurable E ω) (t : ℝ) :
    psi α E (t + period ω) = psi α E t := by
  obtain ⟨hω, hp⟩ := h
  funext k
  obtain ⟨p, hpk⟩ := hp k
  unfold psi
  congr 1
  -- The per-period phase factor is 1.
  have key : Complex.exp ((↑(-(E k) * period ω) : ℂ) * Complex.I) = 1 := by
    have hθ : -(E k) * period ω = ((-p : ℤ) : ℝ) * (2 * Real.pi) := by
      have hωne : ω ≠ 0 := hω.ne'
      rw [hpk]; unfold period; push_cast; field_simp
    rw [phase_one_iff]; exact ⟨-p, hθ⟩
  -- Split the exponent and absorb the trivial factor.
  have hsplit : (↑(-(E k) * (t + period ω)) : ℂ) * Complex.I
      = (↑(-(E k) * t) : ℂ) * Complex.I + (↑(-(E k) * period ω) : ℂ) * Complex.I := by
    push_cast; ring
  rw [hsplit, Complex.exp_add, key, mul_one]

/-- **Exact periodicity, packaged as `Function.Periodic`.** The evolution `t ↦ psi α E t`
    has period `T_* = 2π/ω`. -/
theorem psi_periodic' (α : Fin D → ℂ) {E : Fin D → ℝ} {ω : ℝ}
    (h : Commensurable E ω) :
    Function.Periodic (psi α E) (period ω) :=
  fun t => psi_periodic α h t

/-- The state returns to its initial condition after the period: `psi α E T_* = α`. -/
theorem psi_period_eq_initial (α : Fin D → ℂ) {E : Fin D → ℝ} {ω : ℝ}
    (h : Commensurable E ω) :
    psi α E (period ω) = α := by
  have := psi_periodic α h 0
  rwa [zero_add, psi_zero] at this

/-! ## Necessity: exact periodicity forces commensurate energy ratios -/

/-- If the evolution returns to its start at time `T` and mode `i` is populated, then the
    mode's phase has completed an integer number of turns: `e^{-i E_i T} = 1`. -/
theorem phase_one_of_period (α : Fin D → ℂ) (E : Fin D → ℝ) (i : Fin D)
    (hi : α i ≠ 0) {T : ℝ} (hper : psi α E T = psi α E 0) :
    Complex.exp ((↑(-(E i) * T) : ℂ) * Complex.I) = 1 := by
  have h := congrFun hper i
  rw [psi_zero] at h
  unfold psi at h
  have h2 : α i * Complex.exp ((↑(-(E i) * T) : ℂ) * Complex.I) = α i * 1 := by
    rw [mul_one]; exact h
  exact mul_left_cancel₀ hi h2

/-- **Necessity of commensurability.** If the evolution is exactly periodic with a nonzero
    period `T`, and two modes `j, k` are populated (`α_j, α_k ≠ 0`) with `E_j ≠ 0`, then the
    energy ratio `E_k / E_j` is *rational*. Exact periodicity is impossible with irrational
    energy ratios among populated modes. -/
theorem period_forces_rational_ratio (α : Fin D → ℂ) (E : Fin D → ℝ) (j k : Fin D)
    (hj : α j ≠ 0) (hk : α k ≠ 0) (hEj : E j ≠ 0) {T : ℝ} (hT : T ≠ 0)
    (hper : psi α E T = psi α E 0) :
    ∃ q : ℚ, E k / E j = (q : ℝ) := by
  have hjp := phase_one_of_period α E j hj hper
  have hkp := phase_one_of_period α E k hk hper
  rw [phase_one_iff] at hjp hkp
  obtain ⟨m, hm⟩ := hjp
  obtain ⟨n, hn⟩ := hkp
  have h2pi : (0 : ℝ) < 2 * Real.pi := by positivity
  -- Cross relation E_k · m = E_j · n.
  have hcross : E k * (m : ℝ) = E j * (n : ℝ) := by
    have e : E k * (m : ℝ) * (2 * Real.pi) = E j * (n : ℝ) * (2 * Real.pi) := by
      calc E k * (m : ℝ) * (2 * Real.pi)
          = E k * ((m : ℝ) * (2 * Real.pi)) := by ring
        _ = E k * (-(E j) * T) := by rw [← hm]
        _ = E j * (-(E k) * T) := by ring
        _ = E j * ((n : ℝ) * (2 * Real.pi)) := by rw [← hn]
        _ = E j * (n : ℝ) * (2 * Real.pi) := by ring
    exact mul_right_cancel₀ h2pi.ne' e
  -- m ≠ 0, since -(E_j)·T ≠ 0.
  have hm0 : (m : ℝ) ≠ 0 := by
    intro h0
    rw [h0, zero_mul] at hm
    exact (mul_ne_zero (neg_ne_zero.mpr hEj) hT) hm
  refine ⟨(n : ℚ) / (m : ℚ), ?_⟩
  push_cast
  rw [div_eq_div_iff hEj hm0, hcross]; ring

/-- **No exact period with an irrational energy ratio.** If two populated modes have an
    irrational energy ratio, the evolution admits no nonzero period. This is the formal
    statement that generic spectra give recurrence, never exact periodicity. -/
theorem no_period_of_irrational (α : Fin D → ℂ) (E : Fin D → ℝ) (j k : Fin D)
    (hj : α j ≠ 0) (hk : α k ≠ 0) (hEj : E j ≠ 0)
    (hirr : Irrational (E k / E j)) {T : ℝ} (hT : T ≠ 0)
    (hper : psi α E T = psi α E 0) : False := by
  obtain ⟨q, hq⟩ := period_forces_rational_ratio α E j k hj hk hEj hT hper
  exact hirr ⟨q, hq.symm⟩

/-! ## Type checks -/

#check @psi_periodic
#check @psi_periodic'
#check @period_forces_rational_ratio
#check @no_period_of_irrational

end CyclicUniverse
end PhysProof

-- ============================================================
-- Sorry/axiom regression guards (s611): both halves of the periodicity dichotomy are clean.
namespace PhysProof
assert_no_sorry CyclicUniverse.phase_one_iff
assert_no_sorry CyclicUniverse.psi_periodic
assert_no_sorry CyclicUniverse.psi_periodic'
assert_no_sorry CyclicUniverse.psi_period_eq_initial
assert_no_sorry CyclicUniverse.phase_one_of_period
assert_no_sorry CyclicUniverse.period_forces_rational_ratio
assert_no_sorry CyclicUniverse.no_period_of_irrational
end PhysProof
-- ============================================================
