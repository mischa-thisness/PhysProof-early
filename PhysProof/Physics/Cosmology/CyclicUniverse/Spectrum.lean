/- @dashboard
id: cyclic_universe_spectrum
label: Quantum Cyclic Universe — Spectrum & State
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks: cyclic_universe_periodicity
blockedBy: stones_thm, finite_dim_spectral
desc: Kinematics of the Carroll-Diachenko-Dulani (2026) finite-dimensional quantum cyclic universe — the evolved energy-eigenbasis state psi α E t, the commensurability predicate, the fundamental period 2π/ω, and the static-population invariant ‖psi‖ = ‖α‖.
relevance: The paper specifies the universe by a Hamiltonian diagonal in the energy eigenbasis, Ĥ|k⟩ = E_k|k⟩, with state |ψ(t)⟩ = Σ_k α_k e^{-iE_k t}|k⟩. This is exactly the diagonal-operator picture PhysProof built across sessions 588-609 (diagOnBasis / mulLp): the Hamiltonian IS diagOnBasis. This node carries the kinematic core — the time-evolved coordinate state, the commensurability predicate (all energies integer multiples of one fiducial scale ω), and the fact that energy-eigenbasis populations are time-independent (so nontrivial entropy dynamics require non-energy-aligned macrostates).
diffRationale: Easy. Definitions plus one modulus lemma (norm of a unit phase times an amplitude) discharged by Complex.norm_exp_ofReal_mul_I. Zero axioms, zero sorrys.
ref: Carroll, Diachenko, Dulani, arXiv:2605.30405 (2026), §II
url: https://arxiv.org/abs/2605.30405
links:
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
This file formalizes the kinematic core of a 2026 proposal by Carroll, Diachenko, and Dulani for a quantum cyclic universe — the idea that the entire cosmos can be modeled as a single abstract vector in a finite-dimensional Hilbert space evolving unitarily, so that under the right spectral condition its history repeats exactly rather than merely recurring approximately. Following arXiv:2605.30405v1 §II, the universe's Hamiltonian is diagonal in its energy eigenbasis, and the Schrodinger solution becomes a superposition of energy eigenstates with linearly advancing phases. The formalization works in energy-eigenbasis coordinates: the noncomputable definition psi assigns to amplitudes α and energies E the time-evolved coordinate vector whose k-th component is α_k times exp(-i E_k t), reusing the diagonal-operator picture built across sessions 588-609 where the Hamiltonian is diagOnBasis. It also defines period ω = 2π/ω and the Commensurable predicate, the non-generic assumption (all energies integer multiples of one fiducial scale) that upgrades Poincare recurrence to exact periodicity. The central proved result, norm_psi, shows energy-eigenbasis populations are time-independent (each component's modulus equals ‖α_k‖, via Complex.norm_exp_ofReal_mul_I), which honestly captures the paper's remark that nontrivial coarse-grained entropy dynamics require macrostates not diagonal in the energy basis. Supporting lemmas psi_zero and period_pos round it out. The module is fully proved with zero sorrys and zero axioms, guarded by three assert_no_sorry regression checks.
-/

/- PLAIN
Picture a bundle of clock hands of fixed lengths, all pinned at one center and each spinning at its own steady rate. This file builds that picture for a whole-universe model: each **amplitude** is a hand's length and each energy sets its spin rate, and the one thing proved is that the hands only turn — their lengths never change, so the snapshot of lengths looks the same forever. The dashed loop is the gear-meshing rule (all spin rates being whole-number multiples of one base rate) that would make the entire arrangement eventually snap back to its exact starting pose — written down here, not yet proved.
confidence: 74
breaks: Hands are complex amplitudes (the real observable populations are squared lengths), and the dashed snap-back loop is only defined here, not proved in this file.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="44" r="2" stroke="var(--text2)"/>
  <line x1="40" y1="44" x2="28" y2="30" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="40" y1="44" x2="66" y2="34" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="40" y1="44" x2="32" y2="66" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="28" cy="30" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="66" cy="34" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="32" cy="66" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <path d="M 40 14 A 30 30 0 1 1 13 56" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <polyline points="42,10 47,15 43,19" stroke="var(--amber)"/>
</svg>
-/
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under the Apache 2.0 license.

# The quantum cyclic universe: spectrum and evolved state

Formalizes the kinematic core of **arXiv:2605.30405v1**, *"Toward a Phenomenologically
Acceptable Quantum Cyclic Universe"* (Sean M. Carroll, Nadiia Diachenko, Saakshi Dulani,
28 May 2026), §II.

## The model

The universe is an abstract vector in a *finite*-dimensional Hilbert space, evolving
unitarily under a Hamiltonian specified entirely by its spectrum, diagonal in the energy
eigenbasis `Ĥ|k⟩ = E_k|k⟩` (paper eq. 2). Solving the Schrödinger equation in that basis
gives a superposition of energy eigenstates with linearly-advancing phases (paper eq. 3):

  `|ψ(t)⟩ = Σ_k α_k e^{-i E_k t} |k⟩.`

We work in energy-eigenbasis coordinates: the state at time `t` is the coordinate vector
`psi α E t : Fin D → ℂ`, with `(psi α E t) k = α_k · e^{-i E_k t}`. This is precisely the
diagonal-operator picture built across sessions 588-609
(`PhysProof/Analysis/UnboundedOperator/Diagonal*`): the Hamiltonian *is* `diagOnBasis b E`
acting on the Hilbert basis `b`, and the eigenphase `e^{-i E_k t}` is the action of
`exp(-i t Ĥ)` on the `k`-th basis vector.

This file gives the kinematics: the evolved state `psi`, the fundamental `period`, the
`Commensurable` spectrum predicate (paper eqs. 4-6), and the basic invariant that
*energy-eigenbasis populations are constant in time* (`norm_psi`). The last fact is the
honest counterpart to the paper's remark that macrostates aligned with the energy basis
give a time-*independent* coarse-grained entropy; genuine entropy dynamics therefore
require macrostates that are *not* diagonal in the energy basis (see `BoltzmannEntropy`).

Charter Layer: Physics/Cosmology. No axiom, no sorry.

## References
* S. M. Carroll, N. Diachenko, S. Dulani, "Toward a Phenomenologically Acceptable Quantum
  Cyclic Universe," arXiv:2605.30405v1 [gr-qc] (2026), §II, eqs. (1)-(7).
* L. Dyson, M. Kleban, L. Susskind, "Disturbing implications of a cosmological constant,"
  JHEP 0210 (2002) 011 (the finite-D recurrence backdrop).
-/

import Mathlib.Analysis.SpecialFunctions.Complex.Circle
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Util.AssertNoSorry

-- The @dashboard block carries long prose (desc/relevance) by design.
set_option linter.style.longLine false

namespace PhysProof
namespace CyclicUniverse

open Complex Real

variable {D : ℕ}

/-- The **evolved state** in energy-eigenbasis coordinates (paper eq. 3):
    `(psi α E t) k = α_k · e^{-i E_k t}`.

    `α : Fin D → ℂ` are the (constant) amplitudes; `E : Fin D → ℝ` are the energy
    eigenvalues. We write the phase as `exp(θ · I)` with the real phase `θ = -(E_k · t)`,
    which makes its unit modulus manifest. -/
noncomputable def psi (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ) : Fin D → ℂ :=
  fun k => α k * Complex.exp ((↑(-(E k) * t) : ℂ) * Complex.I)

/-- The **fundamental period** `T_* = 2π/ω` set by the fiducial energy scale `ω`
    (paper eq. 7). -/
noncomputable def period (ω : ℝ) : ℝ := 2 * Real.pi / ω

/-- A (shifted) spectrum is **commensurable** (paper eqs. 4-6): there is a fiducial energy
    scale `ω > 0` for which every energy is an *integer* multiple of `ω`. Equivalently, all
    energy ratios are rational. This is the single non-generic assumption that turns mere
    Poincaré recurrence into *exact* periodicity. -/
def Commensurable (E : Fin D → ℝ) (ω : ℝ) : Prop :=
  0 < ω ∧ ∀ k, ∃ p : ℤ, E k = (p : ℝ) * ω

/-! ## Basic kinematics -/

/-- At every time the state is just a phase rotation of the amplitudes, so the
    **energy-eigenbasis populations are constant**: `‖(psi α E t) k‖ = ‖α_k‖`.

    Physically: a coarse-graining whose macrostate projectors are diagonal in the energy
    basis sees a time-independent probability distribution (paper §III remark). Nontrivial
    quantum-Boltzmann-entropy dynamics therefore live in macrostates that mix energy
    eigenstates. -/
theorem norm_psi (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ) (k : Fin D) :
    ‖psi α E t k‖ = ‖α k‖ := by
  unfold psi
  rw [norm_mul, Complex.norm_exp_ofReal_mul_I, mul_one]

/-- The initial state is the amplitude vector: `psi α E 0 = α`. -/
@[simp] theorem psi_zero (α : Fin D → ℂ) (E : Fin D → ℝ) :
    psi α E 0 = α := by
  funext k
  unfold psi
  simp

/-- The fundamental period is positive when the fiducial scale is. -/
theorem period_pos {ω : ℝ} (hω : 0 < ω) : 0 < period ω := by
  unfold period
  positivity

/-! ## Type checks -/

#check @psi
#check @Commensurable
#check @norm_psi

end CyclicUniverse
end PhysProof

-- ============================================================
-- Sorry/axiom regression guards (s611): the cyclic-universe kinematics are clean.
namespace PhysProof
assert_no_sorry CyclicUniverse.norm_psi
assert_no_sorry CyclicUniverse.psi_zero
assert_no_sorry CyclicUniverse.period_pos
end PhysProof
-- ============================================================
