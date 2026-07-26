/- @dashboard
id: cyclic_universe_entropy
label: Quantum Cyclic Universe — Boltzmann Entropy
domain: cosmology_gravity
phase: 10
difficulty: medium
blocks: cyclic_universe_time_symmetry, cyclic_universe_bb_bound
blockedBy: cyclic_universe_periodicity
desc: Quantum Boltzmann entropy S_QB = Σ_a p_a log d_a (Carroll-Diachenko-Dulani 2026 §III) — Born normalisation (Σ p_a = ‖α‖² via completeness), reality of p_a (Hermiticity), nonnegativity, the minimal-entropy Quantum-Past-Hypothesis state, and the exact recurrence of the entropy excursion every period.
relevance: Coarse-graining partitions Hilbert space into macrostate subspaces H=⊕_a H_a with projectors Π_a; the Born probability is p_a=⟨ψ|Π_a|ψ⟩ and the quantum Boltzmann entropy is S_QB=Σ_a p_a log d_a. This node formalises the macrostate quadratic form in the energy basis (paper eqs. 21-22) and proves: Born normalisation (the completeness relation Σ Π_a=1 makes the probabilities sum to ‖α‖²), reality and nonnegativity, the S_QB=0 Quantum-Past-Hypothesis bounce condition, and — the central cosmological claim (paper Fig. 1) — that on a commensurable spectrum the entire low-entropy excursion (the crunch/bounce/bang) repeats EXACTLY once per period, for general non-energy-aligned macrostates.
diffRationale: Medium. The Born-normalisation theorem is a completeness-driven triple-sum collapse; excursion-periodicity follows from psi_periodic; reality from Hermiticity. Zero axioms, zero sorrys.
ref: Carroll, Diachenko, Dulani, arXiv:2605.30405 (2026), §III eqs. (10)-(22)
url: https://arxiv.org/abs/2605.30405
links:
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
This file formalizes the quantum Boltzmann entropy of a cyclic universe and the striking fact that its low-entropy excursion — the crunch, bounce, and bang — repeats exactly once per cosmic period, following section III of Carroll, Diachenko, and Dulani's 2026 paper (arXiv:2605.30405). Coarse-graining splits Hilbert space into macrostate subspaces; the formalization records each orthogonal projector's energy-basis matrix in a Coarsegraining structure carrying Hermiticity (herm) and the completeness relation sum of projectors equals identity (complete). It defines the macrostate quadratic form qform, the Born probability pa as its real part on the evolving state psi, and the entropy SQB as the sum of p_a times log d_a. The central theorem qform_complete collapses the macrostate sum via completeness to the squared norm, yielding pa_sum, Born normalisation that probabilities total the conserved energy-basis populations. qform_isReal gives reality from Hermiticity; SQB_nonneg gives nonnegativity via log_dim_nonneg; SQB_zero_of_concentrated encodes the Quantum Past Hypothesis — a state concentrated in a single one-dimensional macrostate has zero entropy, with the other macrostates free to have dimension greater than one — while SQB_zero_of_minimal records the degenerate fully-fine-grained limit where the entropy functional vanishes identically for every state. The cosmological heart, pa_periodic and SQB_periodic, derives exact period-T_* recurrence directly from psi_periodic on a commensurable spectrum, for general non-energy-aligned macrostates. The empirical hook is the paper's Figure 1: one enormous entropy excursion per cycle as a phenomenological model of cosmic history. Every theorem is genuinely proved with zero sorrys and zero axioms, guarded by eight assert_no_sorry regression checks.
-/

/- PLAIN
Imagine sorting a deck of cards into bins by suit, then measuring how "shuffled" the deck looks; this file proves that if the deck cycles through the exact same sequence of shuffles forever, its "messiness score" traces the very same rising-and-falling curve every cycle and drops back to the very same low floor at the very same moment each time. And a deck collapsed entirely into one **single-card bin** scores the lowest possible messiness of all — the universe's clean starting point, the bounce at the entropy floor.
confidence: 74
breaks: The card bins are disjoint classical piles, but the real macrostates are overlapping quantum subspaces weighted by Born probabilities and log-dimensions log d_a; and "same shuffle every cycle" silently hides the commensurable-spectrum condition that makes the recurrence exact rather than approximate.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="60" x2="74" y2="60" stroke="var(--text2)" />
  <line x1="26" y1="12" x2="55" y2="12" stroke="var(--text2)" />
  <line x1="26" y1="10" x2="26" y2="14" stroke="var(--text2)" />
  <line x1="55" y1="10" x2="55" y2="14" stroke="var(--text2)" />
  <polyline points="12,60 26,20 41,60 55,20 70,60" stroke="var(--green)" stroke-width="2.4" />
  <circle cx="12" cy="60" r="2.6" fill="var(--green)" stroke="var(--green)" />
  <circle cx="41" cy="60" r="2.6" fill="var(--green)" stroke="var(--green)" />
  <circle cx="70" cy="60" r="2.6" fill="var(--green)" stroke="var(--green)" />
</svg>
-/
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under the Apache 2.0 license.

# The quantum cyclic universe: quantum Boltzmann entropy and its exact recurrence

Formalizes §III of **arXiv:2605.30405v1** (Carroll-Diachenko-Dulani 2026): the *quantum
Boltzmann entropy* and the fact that, on a commensurable spectrum, its low-entropy
excursion repeats *exactly* once per period (the paper's Fig. 1).

## The coarse-graining

Coarse-graining partitions Hilbert space into a direct sum of macrostate subspaces
`H = ⊕_a H_a` (paper eq. 10). Each `H_a` carries an orthogonal projector `Π_a`; we record
its matrix in the energy eigenbasis, `M a i j = ⟨i|Π_a|j⟩` (paper eq. 21), plus the
macrostate dimension `dim a = dim H_a`. The projectors are Hermitian, idempotent, and
resolve the identity `∑_a Π_a = 1`.

The Born probability of macrostate `a` is `p_a = ⟨ψ|Π_a|ψ⟩` (paper eq. 11), and the
quantum Boltzmann entropy is `S_QB = ∑_a p_a log d_a` (paper eq. 12).

## What is proved here (all genuine, no axiom, no sorry)

* `pa_sum` — **Born normalisation** `∑_a p_a(t) = ∑_i ‖α_i‖²` (= 1 for a unit state). The
  completeness relation `∑_a Π_a = 1` is exactly what makes the probabilities sum correctly.
* `qform_isReal` — the macrostate quadratic form is real (Hermiticity of `Π_a`).
* `pa_periodic`, `SQB_periodic` — **the entropy excursion repeats exactly** with the
  fundamental period `T_* = 2π/ω` on a commensurable spectrum. This is the paper's central
  cosmological claim (one enormous low-entropy excursion per cycle); it follows directly
  from the exact periodicity of the state (`psi_periodic`), and holds for *general*,
  non-energy-aligned macrostates.
* `SQB_nonneg` — `S_QB ≥ 0`, given each `p_a ≥ 0` (true for orthogonal projectors).
* `SQB_zero_of_concentrated` — the **Quantum Past Hypothesis** bounce condition: a state
  concentrated in a single one-dimensional macrostate has `S_QB = 0`, with the other
  macrostates free to have dimension `> 1`. (`SQB_zero_of_minimal` is the degenerate
  fully-fine-grained limit, where the entropy functional vanishes identically.)

Charter Layer: Physics/Cosmology. No axiom, no sorry.

## References
* S. M. Carroll, N. Diachenko, S. Dulani, arXiv:2605.30405v1 [gr-qc] (2026), §III, eqs. (10)-(22).
-/

import PhysProof.Physics.Cosmology.CyclicUniverse.Periodicity
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Matrix.Mul
import Mathlib.Analysis.SpecialFunctions.Log.Basic

-- The @dashboard block carries long prose (desc/relevance) by design.
set_option linter.style.longLine false

namespace PhysProof
namespace CyclicUniverse

open Complex Real Matrix

variable {D m : ℕ}

/-- A **quantum-Boltzmann coarse-graining** of a `D`-dimensional Hilbert space into `m`
    macrostates, recorded in the energy eigenbasis (paper eqs. 10, 21). `M a` is the matrix
    of the orthogonal projector `Π_a` onto macrostate `H_a` (`M a i j = ⟨i|Π_a|j⟩`), and
    `dim a = dim H_a`. The projectors are Hermitian and resolve the identity (idempotency is
    not encoded as a field; nonnegativity of `p_a` is carried as an explicit
    hypothesis where it is needed). -/
structure Coarsegraining (D m : ℕ) where
  /-- Energy-basis matrix of the projector `Π_a` onto macrostate `a`. -/
  M : Fin m → Matrix (Fin D) (Fin D) ℂ
  /-- Dimension `d_a = dim H_a` of macrostate `a`. -/
  dim : Fin m → ℕ
  /-- Each projector is Hermitian: `⟨i|Π_a|j⟩ = conj ⟨j|Π_a|i⟩`. -/
  herm : ∀ a i j, (starRingEnd ℂ) (M a i j) = M a j i
  /-- The projectors resolve the identity (completeness, paper eq. 10). -/
  complete : ∑ a, M a = 1

/-- The macrostate **quadratic form** `⟨v|Π_a|v⟩ = ∑_{i,j} conj(v_i) ⟨i|Π_a|j⟩ v_j`
    (paper eqs. 21-22), as a complex number. -/
noncomputable def qform (M : Matrix (Fin D) (Fin D) ℂ) (v : Fin D → ℂ) : ℂ :=
  ∑ i, ∑ j, (starRingEnd ℂ) (v i) * M i j * v j

/-- The **Born probability** of macrostate `a` at time `t`: `p_a(t) = ⟨ψ(t)|Π_a|ψ(t)⟩`,
    real part of the quadratic form (paper eq. 11). -/
noncomputable def pa (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (a : Fin m) (t : ℝ) : ℝ :=
  (qform (C.M a) (psi α E t)).re

/-- The **quantum Boltzmann entropy** `S_QB(t) = ∑_a p_a(t) log d_a` (paper eq. 12). -/
noncomputable def SQB (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (t : ℝ) : ℝ :=
  ∑ a, pa C α E a t * Real.log (C.dim a)

/-! ## Born normalisation: probabilities sum correctly -/

/-- Summing the macrostate quadratic forms collapses, via completeness, to the squared
    state vector: `∑_a ⟨v|Π_a|v⟩ = ∑_i conj(v_i) v_i`. -/
theorem qform_complete (C : Coarsegraining D m) (v : Fin D → ℂ) :
    ∑ a, qform (C.M a) v = ∑ i, (starRingEnd ℂ) (v i) * v i := by
  unfold qform
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  rw [Finset.sum_comm]
  have step : ∀ j, ∑ a, (starRingEnd ℂ) (v i) * C.M a i j * v j
      = (starRingEnd ℂ) (v i) * ((1 : Matrix (Fin D) (Fin D) ℂ) i j) * v j := by
    intro j
    rw [← Finset.sum_mul]
    congr 1
    rw [← Finset.mul_sum]
    congr 1
    rw [← Matrix.sum_apply, C.complete]
  rw [Finset.sum_congr rfl (fun j _ => step j)]
  rw [Finset.sum_eq_single_of_mem i (Finset.mem_univ i)
      (fun j _ hj => by rw [Matrix.one_apply_ne hj.symm]; ring)]
  rw [Matrix.one_apply_eq]; ring

/-- **Born normalisation** (paper eqs. 11-12). The Born probabilities of the macrostates sum
    to the squared norm of the state: `∑_a p_a(t) = ∑_i ‖α_i‖²`, which is `1` for a unit
    state. The energy-basis populations `‖α_i‖²` are time-independent (cf. `norm_psi`), so the
    total probability is conserved exactly. -/
theorem pa_sum (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ) :
    ∑ a, pa C α E a t = ∑ i, ‖α i‖ ^ 2 := by
  unfold pa
  rw [← Complex.re_sum, qform_complete, Complex.re_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [mul_comm, Complex.mul_conj, Complex.ofReal_re]
  rw [Complex.normSq_eq_norm_sq, norm_psi]

/-! ## Reality of the macrostate probability -/

/-- The macrostate quadratic form is **real** when the projector is Hermitian: its complex
    conjugate equals itself. -/
theorem qform_isReal (C : Coarsegraining D m) (a : Fin m) (v : Fin D → ℂ) :
    (starRingEnd ℂ) (qform (C.M a) v) = qform (C.M a) v := by
  unfold qform
  rw [map_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro j _
  rw [map_mul, map_mul, Complex.conj_conj, C.herm]
  ring

/-! ## Exact recurrence of the entropy excursion (paper Fig. 1) -/

/-- **The Born probability is exactly periodic** on a commensurable spectrum:
    `p_a(t + T_*) = p_a(t)`. Immediate from the exact periodicity of the state. -/
theorem pa_periodic (C : Coarsegraining D m) (α : Fin D → ℂ) {E : Fin D → ℝ} {ω : ℝ}
    (h : Commensurable E ω) (a : Fin m) (t : ℝ) :
    pa C α E a (t + period ω) = pa C α E a t := by
  unfold pa
  rw [psi_periodic α h t]

/-- **The quantum Boltzmann entropy excursion repeats exactly** with period `T_* = 2π/ω`
    (paper Fig. 1): `S_QB(t + T_*) = S_QB(t)`. This is the central cosmological statement —
    one and the same low-entropy excursion (the crunch/bounce/bang) recurs every cycle. -/
theorem SQB_periodic (C : Coarsegraining D m) (α : Fin D → ℂ) {E : Fin D → ℝ} {ω : ℝ}
    (h : Commensurable E ω) (t : ℝ) :
    SQB C α E (t + period ω) = SQB C α E t := by
  unfold SQB
  apply Finset.sum_congr rfl
  intro a _
  rw [pa_periodic C α h a t]

/-! ## Nonnegativity -/

/-- `log d_a ≥ 0` for every macrostate dimension `d_a : ℕ` (`log 0 = 0`, `log n ≥ 0` for
    `n ≥ 1`). -/
theorem log_dim_nonneg (C : Coarsegraining D m) (a : Fin m) :
    0 ≤ Real.log (C.dim a) := by
  rcases Nat.eq_zero_or_pos (C.dim a) with h | h
  · rw [h]; simp
  · exact Real.log_nonneg (by exact_mod_cast h)

/-- **The quantum Boltzmann entropy is nonnegative**, given that each macrostate probability
    is nonnegative (which holds for orthogonal projectors, `p_a = ‖Π_a ψ‖² ≥ 0`). -/
theorem SQB_nonneg (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ)
    (hpa : ∀ a, 0 ≤ pa C α E a t) :
    0 ≤ SQB C α E t := by
  unfold SQB
  apply Finset.sum_nonneg
  intro a _
  exact mul_nonneg (hpa a) (log_dim_nonneg C a)

/-! ## The Quantum Past Hypothesis: a minimal-entropy initial condition -/

/-- Degenerate limiting case: if **every** macrostate is one-dimensional — the fully
    fine-grained coarse-graining, where each macrostate is a single ray — then every
    `log d_a` vanishes and the entropy functional is **identically zero**: `S_QB = 0` for
    every state `α` and every time `t` (neither plays any role in the proof). This is a
    property of the coarse-graining alone, not of a special low-entropy state. For the
    Quantum-Past-Hypothesis reading — a state *concentrated* in one one-dimensional
    macrostate of an otherwise coarse partition — see `SQB_zero_of_concentrated` below. -/
theorem SQB_zero_of_minimal (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ)
    (hdim : ∀ a, C.dim a = 1) :
    SQB C α E t = 0 := by
  unfold SQB
  apply Finset.sum_eq_zero
  intro a _
  rw [hdim a]
  simp

/-- **The Quantum Past Hypothesis state has zero entropy** (paper §III): a state whose
    Born probability is concentrated in a single one-dimensional macrostate `a₀`
    (`p_a = 0` for every other macrostate) has `S_QB = 0` — the bounce sits at the
    entropy floor. Unlike `SQB_zero_of_minimal` above, the hypothesis here is about the
    *state*, not the coarse-graining: macrostates other than `a₀` may have dimension
    `> 1`, so the entropy functional is not identically zero and the vanishing is a
    genuine property of the concentrated state. -/
theorem SQB_zero_of_concentrated (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (t : ℝ) (a₀ : Fin m) (hdim : C.dim a₀ = 1)
    (hconc : ∀ a, a ≠ a₀ → pa C α E a t = 0) :
    SQB C α E t = 0 := by
  unfold SQB
  apply Finset.sum_eq_zero
  intro a _
  by_cases h : a = a₀
  · rw [h, hdim]
    simp
  · rw [hconc a h, zero_mul]

/-! ## Type checks -/

#check @pa_sum
#check @SQB_periodic
#check @qform_isReal
#check @SQB_nonneg
#check @SQB_zero_of_concentrated

end CyclicUniverse
end PhysProof

-- ============================================================
-- Sorry/axiom regression guards (s611): the entropy core is clean.
namespace PhysProof
assert_no_sorry CyclicUniverse.qform_complete
assert_no_sorry CyclicUniverse.pa_sum
assert_no_sorry CyclicUniverse.qform_isReal
assert_no_sorry CyclicUniverse.pa_periodic
assert_no_sorry CyclicUniverse.SQB_periodic
assert_no_sorry CyclicUniverse.SQB_nonneg
assert_no_sorry CyclicUniverse.SQB_zero_of_minimal
assert_no_sorry CyclicUniverse.SQB_zero_of_concentrated
end PhysProof
-- ============================================================
