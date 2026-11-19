/- @dashboard
id: cyclic_universe_quantum_recurrence
label: Quantum Cyclic Universe — Quantum Recurrence
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: cyclic_universe_entropy
desc: The approximate-recurrence half of the Carroll-Diachenko-Dulani (2026) dichotomy, proved for the model rather than cited. For every amplitude vector α, every real spectrum E, every ε > 0 and every T₀ there is t ≥ T₀ with ‖psi α E t − psi α E 0‖ < ε (sup norm, and also in the squared ℓ² form), and the Born probabilities and S_QB return ε-close at the same time. Exact return at a nonzero time happens iff the energies of the populated modes are integer multiples of one scale; with an irrational energy ratio between populated modes the state recurs but never returns exactly.
relevance: Periodicity.lean cites "the quantum recurrence theorem" in prose and proves only the exact-periodicity half (commensurable ⟹ periodic, irrational ⟹ no period). This node proves the other half for the paper's finite-dimensional model by a D-dimensional Dirichlet pigeonhole, with an explicit time bound t ≤ M^D·K for per-coordinate accuracy 2π‖α_k‖/M. It also proves that exact return at some nonzero time happens iff the energies of the populated modes (α_k ≠ 0) are integer multiples of one scale ω > 0. Together with psi_periodic and no_period_of_irrational this gives the kernel-checked dichotomy: approximate recurrence for every spectrum; exact return for a commensurable spectrum, and never when two populated modes have an irrational energy ratio. Commensurability of the whole spectrum is sufficient but not necessary for exact return, because Commensurable also constrains modes with zero amplitude (exact_return_without_commensurable).
diffRationale: Easy. One pigeonhole argument (Finset.exists_ne_map_eq_of_card_lt_of_maps_to on M^D+1 multiples and M^D boxes), the bound ‖e^{ix} − 1‖ ≤ |x|, and continuity of S_QB in the state. Zero axioms, zero sorrys.
ref: Carroll, Diachenko, Dulani, arXiv:2605.30405 (2026), §II; Dirichlet simultaneous approximation (pigeonhole)
url: https://arxiv.org/abs/2605.30405
links:
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
-/
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under the Apache 2.0 license.
-/

import PhysProof.Physics.Cosmology.CyclicUniverse.BoltzmannEntropy
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Int.Interval
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.NumberTheory.Real.Irrational
import PhysProof.Util.AssertPureKernel

/-!
# The quantum cyclic universe: quantum recurrence without exact periodicity

`Periodicity.lean` proves one half of the dichotomy in **arXiv:2605.30405v1**
(Carroll-Diachenko-Dulani 2026), §II. A commensurable spectrum gives exact periodicity
(`psi_periodic`), and an irrational energy ratio between two populated modes forbids every
nonzero period (`no_period_of_irrational`). The other half, that a finite-dimensional unitary
evolution always comes back *arbitrarily close* to its start, appears there only as a citation
("by the quantum recurrence theorem"). This file proves it for the model's evolved state
`psi α E t`, `(psi α E t) k = α_k e^{-i E_k t}`.

## Main results

* `simultaneous_dirichlet`: for `θ : Fin D → ℝ` and `M > 0` there are `1 ≤ m ≤ M^D` and
  `p : Fin D → ℤ` with `|m θ_k − p_k| < 1/M` for every `k` (strict inequality). The proof
  places the `M^D + 1` points `(fract (j θ_k))_k`, `j = 0, …, M^D`, into the `M^D` boxes of
  side `1/M` and takes the difference of two indices that share a box. Mathlib has the
  one-dimensional `Real.exists_int_int_abs_mul_sub_le` and, more generally, Dirichlet's
  theorem for compact connected normed groups with a Haar measure,
  `NormedAddCommGroup.exists_norm_nsmul_le` (`Mathlib/NumberTheory/WellApproximable.lean`).
  Applied to the torus `Fin D → AddCircle`, after computing the Haar volume of sup-balls (not
  done here), it would give the non-strict form `≤ 1/M`. So the lemma is new in this tree as a
  stated specialization, not as mathematics; this file proves the elementary pigeonhole form
  directly.
* `phase_recurrence_quantitative`, `phase_recurrence`: all `D` phases `e^{-i E_k t}` are
  simultaneously within `δ` of `1` at some `t ≥ T₀`. Quantitatively, for every `M > 0` and
  real `K`, some `t = m K` with `1 ≤ m ≤ M^D` puts every phase within `2π/M` of `1`.
* `psi_recurrence`: for every `α`, every real `E`, every `ε > 0` and every `T₀` there is
  `t ≥ T₀` with `‖psi α E t − psi α E 0‖ < ε`. The norm is Mathlib's norm on `Fin D → ℂ`,
  which is the sup norm `max_k ‖v_k‖`; `psi_recurrence_coord` states the coordinatewise form
  and `psi_recurrence_l2` the Hilbert-space form `∑_k ‖psi α E t k − α_k‖² < ε²`.
  `psi_recurrence_frequently` is the `∃ᶠ t in atTop` form. No normalisation of `α` and no
  condition on `E` is assumed.
* `psi_recurrence_quantitative`: for `M > 0` and `K ≥ 0` some `t ∈ [K, M^D K]` has
  `‖psi α E t k − α_k‖ ≤ 2π‖α_k‖/M` for every `k`. This is an upper bound on a recurrence time
  only; no lower bound on recurrence times is proved here.
* `observable_recurrence`: any observable `F` of the state that is continuous at `α` returns
  `ε`-close to `F α` at arbitrarily late times. `pa_recurrence` and `SQB_recurrence` are the
  instances for the Born probabilities `p_a` and the quantum Boltzmann entropy `S_QB` of
  `BoltzmannEntropy.lean`, and `quantum_recurrence_simultaneous` gives one late time at which
  the state, every `p_a` and `S_QB` are all `ε`-close to their initial values. These use only
  continuity of the quadratic forms; Hermiticity, completeness and idempotency of the
  coarse-graining play no role.
* `recurrence_without_period`: if two populated modes `j, k` (`α_j, α_k ≠ 0`) have an
  irrational energy ratio `E_k / E_j`, the state recurs `ε`-close at arbitrarily late times for
  every `ε > 0`, and `psi α E T ≠ psi α E 0` for every `T ≠ 0`. The hypothesis `E_j ≠ 0` of
  `no_period_of_irrational` is derived from irrationality (`ne_zero_of_irrational_ratio`), not
  assumed.
  `recurrence_distance_pos_of_irrational` says the distance is positive at every `t ≠ 0`, so
  on any window `t ≥ T₀` with `T₀ > 0` the distances drop below every `ε > 0` and are never `0`.
* `exact_return_iff_populated_commensurable`: `psi α E T = psi α E 0` for some `T ≠ 0` iff
  there is `ω > 0` with every *populated* energy (`α_k ≠ 0`) an integer multiple of `ω`.
  `psi_return_of_populated_commensurable` gives the return at every `t = n·2π/ω`, `n : ℤ`, and
  `exact_recurrence_of_populated_commensurable` the late-time form, which generalizes
  `exact_recurrence_of_commensurable`. `exact_return_without_commensurable` (the
  counterexample `α = (1, 0)`, `E = (1, √2)`, found by an independent verifier) shows that the
  full-spectrum predicate `Commensurable` is sufficient but not necessary: it also constrains
  modes with zero amplitude. So the exact statement of the dichotomy is: approximate
  recurrence for every spectrum (`psi_recurrence`); exact return at a nonzero time iff the
  populated part of the spectrum is commensurable; in particular never when two populated
  modes have an irrational energy ratio.
* Controls. `psi_recurrence_eps_zero_false`: the `ε = 0` version (exact return at arbitrarily
  late times, written `‖·‖ ≤ 0`) is false under the same irrationality hypotheses, so
  `ε > 0` is load-bearing. `exact_recurrence_of_commensurable` shows the `ε = 0` version is
  true on a commensurable spectrum, so the irrationality hypothesis is what makes the control
  bite. A kernel example refutes the variant of `exact_return_iff_populated_commensurable`
  with the populated qualifier dropped. Further examples at the end check the `M > 0`
  hypothesis of `simultaneous_dirichlet`, the role of `t ≥ T₀`, and a concrete spectrum
  `(1, √2)`.

## Scope

Finite dimension `D`, the paper's diagonal (energy-eigenbasis) model, real energies. Nothing
here touches the conjectural state-to-spacetime map of the paper (§V), and nothing estimates
the size of physical recurrence times beyond the elementary bound `M^D K` above.

Charter Layer: Physics/Cosmology. No axiom, no sorry.

## References
* S. M. Carroll, N. Diachenko, S. Dulani, arXiv:2605.30405v1 [gr-qc] (2026), §II.
* P. Bocchieri, A. Loinger, "Quantum recurrence theorem," Phys. Rev. 107 (1957) 337-338,
  doi:10.1103/PhysRev.107.337 (the general theorem; cited for context, not used).
-/

-- The @dashboard block carries long prose (desc/relevance) by design.
set_option linter.style.longLine false

namespace PhysProof
namespace CyclicUniverse

open Complex Real Filter

variable {D m : ℕ}

/-! ## Simultaneous Dirichlet approximation -/

/-- **Simultaneous Dirichlet approximation.** For every `θ : Fin D → ℝ` and every `M > 0` there
    are `m` with `1 ≤ m ≤ M^D` and integers `p_k` with `|m θ_k − p_k| < 1/M` for every `k`.

    Pigeonhole: the `M^D + 1` vectors `(⌊fract (j θ_k) · M⌋)_k`, `j = 0, …, M^D`, take values
    in `{0, …, M−1}^D`, which has `M^D` elements, so two indices `x < y` agree; then
    `m = y − x` and `p_k = ⌊y θ_k⌋ − ⌊x θ_k⌋` work. -/
theorem simultaneous_dirichlet (θ : Fin D → ℝ) {M : ℕ} (hM : 0 < M) :
    ∃ m : ℕ, 0 < m ∧ m ≤ M ^ D ∧
      ∃ p : Fin D → ℤ, ∀ k, |(m : ℝ) * θ k - p k| < 1 / M := by
  have hMR : (0 : ℝ) < M := Nat.cast_pos.mpr hM
  let f : ℕ → Fin D → ℤ := fun j k => ⌊Int.fract ((j : ℝ) * θ k) * M⌋
  let S : Finset ℕ := Finset.range (M ^ D + 1)
  let T : Finset (Fin D → ℤ) := Fintype.piFinset fun _ => Finset.Ico (0 : ℤ) M
  have hcard : T.card < S.card := by
    simp [S, T, Fintype.card_piFinset, Int.card_Ico]
  have hmaps : Set.MapsTo f S T := by
    intro j _
    simp only [T, f, Finset.mem_coe, Fintype.mem_piFinset, Finset.mem_Ico]
    intro k
    constructor
    · exact Int.floor_nonneg.mpr (mul_nonneg (Int.fract_nonneg _) hMR.le)
    · rw [Int.floor_lt]
      push_cast
      exact mul_lt_of_lt_one_left hMR (Int.fract_lt_one _)
  have key : ∀ x y : ℕ, x < y → y ≤ M ^ D → f x = f y →
      ∃ m : ℕ, 0 < m ∧ m ≤ M ^ D ∧
        ∃ p : Fin D → ℤ, ∀ k, |(m : ℝ) * θ k - p k| < 1 / M := by
    intro x y hxy hy hf
    refine ⟨y - x, Nat.sub_pos_of_lt hxy, le_trans (Nat.sub_le _ _) hy,
      fun k => ⌊(y : ℝ) * θ k⌋ - ⌊(x : ℝ) * θ k⌋, fun k => ?_⟩
    have hfk : ⌊Int.fract ((y : ℝ) * θ k) * M⌋ = ⌊Int.fract ((x : ℝ) * θ k) * M⌋ :=
      (congrFun hf k).symm
    have h1 := Int.abs_sub_lt_one_of_floor_eq_floor hfk
    have hid : ((y - x : ℕ) : ℝ) * θ k - ((⌊(y : ℝ) * θ k⌋ - ⌊(x : ℝ) * θ k⌋ : ℤ) : ℝ)
        = Int.fract ((y : ℝ) * θ k) - Int.fract ((x : ℝ) * θ k) := by
      rw [Nat.cast_sub hxy.le]
      push_cast
      simp only [Int.fract]
      ring
    rw [hid, lt_div_iff₀ hMR]
    calc |Int.fract ((y : ℝ) * θ k) - Int.fract ((x : ℝ) * θ k)| * M
        = |Int.fract ((y : ℝ) * θ k) * M - Int.fract ((x : ℝ) * θ k) * M| := by
          rw [← sub_mul, abs_mul, abs_of_pos hMR]
      _ < 1 := h1
  obtain ⟨x, hx, y, hy, hne, hfxy⟩ := Finset.exists_ne_map_eq_of_card_lt_of_maps_to hcard hmaps
  have hx' : x ≤ M ^ D := Nat.lt_succ_iff.mp (Finset.mem_range.mp hx)
  have hy' : y ≤ M ^ D := Nat.lt_succ_iff.mp (Finset.mem_range.mp hy)
  rcases lt_or_gt_of_ne hne with h | h
  · exact key x y h hy' hfxy
  · exact key y x h hx' hfxy.symm

/-- **Rescaled form.** For every real `K` (no sign condition is needed: this is
    `simultaneous_dirichlet` applied to `K θ`), some `1 ≤ m ≤ M^D` has `|m K θ_k − p_k| < 1/M`
    for every `k`. -/
theorem simultaneous_dirichlet_scaled (θ : Fin D → ℝ) (K : ℝ) {M : ℕ} (hM : 0 < M) :
    ∃ m : ℕ, 0 < m ∧ m ≤ M ^ D ∧
      ∃ p : Fin D → ℤ, ∀ k, |(m : ℝ) * K * θ k - p k| < 1 / M := by
  obtain ⟨m, hm0, hmM, p, hp⟩ := simultaneous_dirichlet (fun k => K * θ k) hM
  exact ⟨m, hm0, hmM, p, fun k => by rw [mul_assoc]; exact hp k⟩

/-! ## Simultaneous return of the phases -/

/-- **Quantitative phase recurrence.** For every real spectrum `E`, every `M > 0` and every
    real `K`, some `m` with `1 ≤ m ≤ M^D` makes every phase `e^{-i E_k m K}` lie within `2π/M`
    of `1`. Apply `simultaneous_dirichlet` to `θ_k = −E_k K / 2π` and use
    `‖e^{ix} − 1‖ ≤ |x|` (`Real.norm_exp_I_mul_ofReal_sub_one_le`). -/
theorem phase_recurrence_quantitative (E : Fin D → ℝ) {M : ℕ} (hM : 0 < M) (K : ℝ) :
    ∃ m : ℕ, 0 < m ∧ m ≤ M ^ D ∧ ∀ k,
      ‖Complex.exp ((↑(-(E k) * ((m : ℝ) * K)) : ℂ) * Complex.I) - 1‖ < 2 * Real.pi / M := by
  obtain ⟨m, hm0, hmM, p, hp⟩ :=
    simultaneous_dirichlet (fun k => -(E k) * K / (2 * Real.pi)) hM
  refine ⟨m, hm0, hmM, fun k => ?_⟩
  have h2pi : (0 : ℝ) < 2 * Real.pi := by positivity
  have hpk : |(m : ℝ) * (-(E k) * K / (2 * Real.pi)) - p k| < 1 / M := hp k
  have hphase : -(E k) * ((m : ℝ) * K)
      = (p k : ℝ) * (2 * Real.pi)
        + 2 * Real.pi * ((m : ℝ) * (-(E k) * K / (2 * Real.pi)) - p k) := by
    field_simp
    ring
  have hexp : Complex.exp ((↑(-(E k) * ((m : ℝ) * K)) : ℂ) * Complex.I)
      = Complex.exp (Complex.I *
          ↑(2 * Real.pi * ((m : ℝ) * (-(E k) * K / (2 * Real.pi)) - p k))) := by
    rw [hphase]
    push_cast
    rw [show (((p k : ℂ) * (2 * π) + 2 * π * ((m : ℂ) * (-(E k : ℂ) * K / (2 * π)) - p k)) * I)
        = (p k : ℂ) * (2 * π * I)
          + I * (2 * π * ((m : ℂ) * (-(E k : ℂ) * K / (2 * π)) - p k)) by ring]
    rw [Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, one_mul]
  rw [hexp]
  calc ‖Complex.exp (Complex.I *
          ↑(2 * Real.pi * ((m : ℝ) * (-(E k) * K / (2 * Real.pi)) - p k))) - 1‖
      ≤ ‖2 * Real.pi * ((m : ℝ) * (-(E k) * K / (2 * Real.pi)) - p k)‖ :=
        Real.norm_exp_I_mul_ofReal_sub_one_le
    _ = 2 * Real.pi * |(m : ℝ) * (-(E k) * K / (2 * Real.pi)) - p k| := by
        rw [Real.norm_eq_abs, abs_mul, abs_of_pos h2pi]
    _ < 2 * Real.pi * (1 / M) := by gcongr
    _ = 2 * Real.pi / M := by ring

/-- **Phase recurrence at late times.** For every real spectrum `E`, every `δ > 0` and every
    `T₀` there is `t ≥ T₀` at which all `D` phases `e^{-i E_k t}` are within `δ` of `1`.
    Take `M > 2π/δ` and `t = m · max T₀ 1` from `phase_recurrence_quantitative`. -/
theorem phase_recurrence (E : Fin D → ℝ) {δ : ℝ} (hδ : 0 < δ) (T₀ : ℝ) :
    ∃ t ≥ T₀, ∀ k, ‖Complex.exp ((↑(-(E k) * t) : ℂ) * Complex.I) - 1‖ < δ := by
  obtain ⟨M, hM⟩ := exists_nat_gt (2 * Real.pi / δ)
  have hMR : (0 : ℝ) < M := lt_trans (by positivity) hM
  have hM0 : 0 < M := by exact_mod_cast hMR
  have hb : 2 * Real.pi / M < δ := by
    rw [div_lt_iff₀ hMR]
    rw [div_lt_iff₀ hδ] at hM
    linarith
  obtain ⟨m, hm0, -, hm⟩ := phase_recurrence_quantitative E hM0 (max T₀ 1)
  refine ⟨(m : ℝ) * max T₀ 1, ?_, fun k => lt_trans (hm k) hb⟩
  have hK : (0 : ℝ) ≤ max T₀ 1 := le_trans zero_le_one (le_max_right _ _)
  have hm1 : (1 : ℝ) ≤ m := by exact_mod_cast hm0
  calc T₀ ≤ max T₀ 1 := le_max_left _ _
    _ = 1 * max T₀ 1 := (one_mul _).symm
    _ ≤ (m : ℝ) * max T₀ 1 := by gcongr

/-! ## Recurrence of the state -/

/-- The distance of one coordinate from its initial value is the amplitude times the distance
    of the phase from `1`: `‖ψ_k(t) − α_k‖ = ‖α_k‖ · ‖e^{-i E_k t} − 1‖`. -/
theorem norm_psi_sub_initial (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ) (k : Fin D) :
    ‖psi α E t k - α k‖ = ‖α k‖ * ‖Complex.exp ((↑(-(E k) * t) : ℂ) * Complex.I) - 1‖ := by
  unfold psi
  rw [← norm_mul, mul_sub, mul_one]

/-- **Quantitative recurrence of the state.** For every `α`, every real `E`, every `M > 0`
    and every `K ≥ 0` there is a time `t` with `K ≤ t ≤ M^D K` at which every coordinate is
    within `2π‖α_k‖/M` of its initial value. Only an upper bound on a recurrence time; no
    lower bound is claimed. -/
theorem psi_recurrence_quantitative (α : Fin D → ℂ) (E : Fin D → ℝ) {M : ℕ} (hM : 0 < M)
    {K : ℝ} (hK : 0 ≤ K) :
    ∃ t, K ≤ t ∧ t ≤ (M : ℝ) ^ D * K ∧ ∀ k,
      ‖psi α E t k - α k‖ ≤ 2 * Real.pi * ‖α k‖ / M := by
  obtain ⟨m, hm0, hmM, hm⟩ := phase_recurrence_quantitative E hM K
  have hm1 : (1 : ℝ) ≤ m := by exact_mod_cast hm0
  have hmM' : (m : ℝ) ≤ (M : ℝ) ^ D := by exact_mod_cast hmM
  refine ⟨(m : ℝ) * K, ?_, by gcongr, fun k => ?_⟩
  · calc K = 1 * K := (one_mul K).symm
      _ ≤ (m : ℝ) * K := by gcongr
  · rw [norm_psi_sub_initial]
    calc ‖α k‖ * ‖Complex.exp ((↑(-(E k) * ((m : ℝ) * K)) : ℂ) * Complex.I) - 1‖
        ≤ ‖α k‖ * (2 * Real.pi / M) := mul_le_mul_of_nonneg_left (hm k).le (norm_nonneg _)
      _ = 2 * Real.pi * ‖α k‖ / M := by ring

/-- **Quantum recurrence, coordinatewise.** For every `α`, every real `E`, every `ε > 0` and
    every `T₀` there is `t ≥ T₀` with `‖ψ_k(t) − α_k‖ < ε` for every `k`. -/
theorem psi_recurrence_coord (α : Fin D → ℂ) (E : Fin D → ℝ) {ε : ℝ} (hε : 0 < ε)
    (T₀ : ℝ) : ∃ t ≥ T₀, ∀ k, ‖psi α E t k - α k‖ < ε := by
  have hA : 0 < ‖α‖ + 1 := by positivity
  obtain ⟨t, ht, hph⟩ := phase_recurrence E (div_pos hε hA) T₀
  refine ⟨t, ht, fun k => ?_⟩
  rw [norm_psi_sub_initial]
  calc ‖α k‖ * ‖Complex.exp ((↑(-(E k) * t) : ℂ) * Complex.I) - 1‖
      ≤ ‖α‖ * (ε / (‖α‖ + 1)) :=
        mul_le_mul (norm_le_pi_norm α k) (hph k).le (norm_nonneg _) (norm_nonneg _)
    _ < ε := by
        rw [mul_div_assoc', div_lt_iff₀ hA]
        nlinarith [norm_nonneg α]

/-- **Quantum recurrence of the cyclic-universe state.** For every amplitude vector `α`
    (normalised or not), every real spectrum `E`, every `ε > 0` and every `T₀` there is a time
    `t ≥ T₀` with `‖psi α E t − psi α E 0‖ < ε`. The norm on `Fin D → ℂ` is Mathlib's product
    norm, the sup norm `‖v‖ = max_k ‖v_k‖` (`pi_norm_lt_iff`); the coordinatewise statement is
    `psi_recurrence_coord`. -/
theorem psi_recurrence (α : Fin D → ℂ) (E : Fin D → ℝ) {ε : ℝ} (hε : 0 < ε) (T₀ : ℝ) :
    ∃ t ≥ T₀, ‖psi α E t - psi α E 0‖ < ε := by
  obtain ⟨t, ht, h⟩ := psi_recurrence_coord α E hε T₀
  refine ⟨t, ht, ?_⟩
  rw [psi_zero, pi_norm_lt_iff hε]
  intro k
  simpa only [Pi.sub_apply] using h k

/-- **Quantum recurrence, filter form.** For every `ε > 0` the set of times at which the state
    is `ε`-close to its initial value is frequently hit as `t → ∞`. -/
theorem psi_recurrence_frequently (α : Fin D → ℂ) (E : Fin D → ℝ) {ε : ℝ} (hε : 0 < ε) :
    ∃ᶠ t in atTop, ‖psi α E t - psi α E 0‖ < ε :=
  Filter.frequently_atTop.mpr fun T₀ => psi_recurrence α E hε T₀

/-- **Quantum recurrence in the Hilbert-space norm.** For every `α`, every real `E`, every
    `ε > 0` and every `T₀` there is `t ≥ T₀` with `∑_k ‖ψ_k(t) − α_k‖² < ε²`, the squared
    `ℓ²` distance of the energy-basis coordinates. -/
theorem psi_recurrence_l2 (α : Fin D → ℂ) (E : Fin D → ℝ) {ε : ℝ} (hε : 0 < ε) (T₀ : ℝ) :
    ∃ t ≥ T₀, ∑ k, ‖psi α E t k - α k‖ ^ 2 < ε ^ 2 := by
  have hS0 : 0 ≤ ∑ k, ‖α k‖ ^ 2 := Finset.sum_nonneg fun k _ => by positivity
  have hS1 : 0 < ∑ k, ‖α k‖ ^ 2 + 1 := by linarith
  obtain ⟨t, ht, hph⟩ := phase_recurrence E (div_pos hε hS1) T₀
  refine ⟨t, ht, ?_⟩
  have hδ0 : 0 < ε / (∑ k, ‖α k‖ ^ 2 + 1) := div_pos hε hS1
  calc ∑ k, ‖psi α E t k - α k‖ ^ 2
      ≤ ∑ k, ‖α k‖ ^ 2 * (ε / (∑ k, ‖α k‖ ^ 2 + 1)) ^ 2 := by
        apply Finset.sum_le_sum
        intro k _
        rw [norm_psi_sub_initial, mul_pow]
        gcongr
        exact (hph k).le
    _ = (∑ k, ‖α k‖ ^ 2) * (ε / (∑ k, ‖α k‖ ^ 2 + 1)) ^ 2 := by rw [← Finset.sum_mul]
    _ < ε ^ 2 := by
        set S := ∑ k, ‖α k‖ ^ 2
        rw [div_pow, mul_div_assoc', div_lt_iff₀ (by positivity)]
        have hε2 : 0 < ε ^ 2 := by positivity
        nlinarith [mul_pos hε2 (by positivity : (0 : ℝ) < S ^ 2 + S + 1)]

/-! ## Recurrence of observables: Born probabilities and `S_QB` -/

/-- **Recurrence of continuous observables.** If `F` is continuous at the initial state `α`
    (with values in any pseudometric space), then for every `ε > 0` and every `T₀` there is
    `t ≥ T₀` with `dist (F (psi α E t)) (F (psi α E 0)) < ε`. -/
theorem observable_recurrence {X : Type*} [PseudoMetricSpace X] (α : Fin D → ℂ)
    (E : Fin D → ℝ) {F : (Fin D → ℂ) → X} (hF : ContinuousAt F α) {ε : ℝ} (hε : 0 < ε)
    (T₀ : ℝ) : ∃ t ≥ T₀, dist (F (psi α E t)) (F (psi α E 0)) < ε := by
  obtain ⟨δ, hδ, hFδ⟩ := Metric.continuousAt_iff.mp hF ε hε
  obtain ⟨t, ht, hclose⟩ := psi_recurrence α E hδ T₀
  refine ⟨t, ht, ?_⟩
  rw [psi_zero] at hclose ⊢
  exact hFδ (by rwa [dist_eq_norm])

/-- The vector of macrostate probabilities `v ↦ (Re ⟨v|Π_a|v⟩)_a` is continuous in the state.
    Only the form of `qform` is used, not Hermiticity or completeness. -/
theorem continuous_pa_vec (C : Coarsegraining D m) :
    Continuous (fun v : Fin D → ℂ => fun a => (qform (C.M a) v).re) := by
  unfold qform
  fun_prop

/-- The quantum Boltzmann entropy as a function of the state,
    `v ↦ ∑_a Re ⟨v|Π_a|v⟩ log d_a`, is continuous. `SQB C α E t` is this function at
    `psi α E t` by definition. -/
theorem continuous_sqb_state (C : Coarsegraining D m) :
    Continuous (fun v : Fin D → ℂ => ∑ a, (qform (C.M a) v).re * Real.log (C.dim a)) := by
  unfold qform
  fun_prop

/-- **Recurrence of the Born probabilities.** For every coarse-graining, every `α`, every real
    `E`, every `ε > 0` and every `T₀` there is `t ≥ T₀` at which every macrostate probability
    satisfies `|p_a(t) − p_a(0)| < ε` (one time for all `a`). -/
theorem pa_recurrence (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) {ε : ℝ}
    (hε : 0 < ε) (T₀ : ℝ) : ∃ t ≥ T₀, ∀ a, |pa C α E a t - pa C α E a 0| < ε := by
  obtain ⟨t, ht, h⟩ := observable_recurrence α E (continuous_pa_vec C).continuousAt hε T₀
  refine ⟨t, ht, fun a => ?_⟩
  have := (dist_pi_lt_iff hε).mp h a
  rw [Real.dist_eq] at this
  exact this

/-- **Recurrence of the quantum Boltzmann entropy.** For every coarse-graining, every `α`,
    every real `E`, every `ε > 0` and every `T₀` there is `t ≥ T₀` with
    `|S_QB(t) − S_QB(0)| < ε`. On a commensurable spectrum `SQB_periodic` gives exact
    recurrence; this statement needs no condition on the spectrum. -/
theorem SQB_recurrence (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) {ε : ℝ}
    (hε : 0 < ε) (T₀ : ℝ) : ∃ t ≥ T₀, |SQB C α E t - SQB C α E 0| < ε := by
  obtain ⟨t, ht, h⟩ := observable_recurrence α E (continuous_sqb_state C).continuousAt hε T₀
  refine ⟨t, ht, ?_⟩
  rw [Real.dist_eq] at h
  exact h

/-- **Recurrence of `S_QB`, filter form.** -/
theorem SQB_recurrence_frequently (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    {ε : ℝ} (hε : 0 < ε) : ∃ᶠ t in atTop, |SQB C α E t - SQB C α E 0| < ε :=
  Filter.frequently_atTop.mpr fun T₀ => SQB_recurrence C α E hε T₀

/-- **Simultaneous recurrence of the state and its macro-history.** For every coarse-graining,
    every `α`, every real `E`, every `ε > 0` and every `T₀` there is one time `t ≥ T₀` at which
    the state (sup norm), every Born probability `p_a` and `S_QB` are all `ε`-close to their
    initial values. -/
theorem quantum_recurrence_simultaneous (C : Coarsegraining D m) (α : Fin D → ℂ)
    (E : Fin D → ℝ) {ε : ℝ} (hε : 0 < ε) (T₀ : ℝ) :
    ∃ t ≥ T₀, ‖psi α E t - psi α E 0‖ < ε ∧ (∀ a, |pa C α E a t - pa C α E a 0| < ε) ∧
      |SQB C α E t - SQB C α E 0| < ε := by
  have hF : Continuous (fun v : Fin D → ℂ =>
      (v, ((fun a => (qform (C.M a) v).re),
        ∑ a, (qform (C.M a) v).re * Real.log (C.dim a)))) :=
    continuous_id.prodMk ((continuous_pa_vec C).prodMk (continuous_sqb_state C))
  obtain ⟨t, ht, h⟩ := observable_recurrence α E hF.continuousAt hε T₀
  refine ⟨t, ht, ?_⟩
  rw [Prod.dist_eq, max_lt_iff, Prod.dist_eq, max_lt_iff] at h
  obtain ⟨h1, h2, h3⟩ := h
  refine ⟨by rwa [dist_eq_norm] at h1, fun a => ?_, by rwa [Real.dist_eq] at h3⟩
  have := (dist_pi_lt_iff hε).mp h2 a
  rwa [Real.dist_eq] at this

/-! ## The dichotomy: recurrence always; exact return iff the populated spectrum is commensurable,
    ruled out by an irrational ratio between populated modes -/

/-- **Exact recurrence on a commensurable spectrum.** If `E` is commensurable with scale `ω`,
    the state returns *exactly* to `psi α E 0` at arbitrarily late times (at integer multiples
    of the period `2π/ω`). -/
theorem exact_recurrence_of_commensurable (α : Fin D → ℂ) {E : Fin D → ℝ} {ω : ℝ}
    (h : Commensurable E ω) (T₀ : ℝ) : ∃ t ≥ T₀, psi α E t = psi α E 0 := by
  have hT : 0 < period ω := period_pos h.1
  obtain ⟨n, hn⟩ := exists_nat_ge (T₀ / period ω)
  refine ⟨n * period ω, ?_, (psi_periodic' α h).nat_mul_eq n⟩
  rwa [div_le_iff₀ hT] at hn

/-- **Exact return from a commensurable populated spectrum.** If every populated energy
    (`α_k ≠ 0`) is an integer multiple of one scale `ω > 0`, the state is back at `psi α E 0`
    at every time `t = n · 2π/ω`, `n : ℤ`. Modes with `α_k = 0` carry no condition: their
    coordinate is `0` at all times. -/
theorem psi_return_of_populated_commensurable (α : Fin D → ℂ) (E : Fin D → ℝ) {ω : ℝ}
    (hω : 0 < ω) (h : ∀ k, α k ≠ 0 → ∃ p : ℤ, E k = (p : ℝ) * ω) (n : ℤ) :
    psi α E ((n : ℝ) * (2 * π / ω)) = psi α E 0 := by
  funext k
  rw [psi_zero]
  by_cases hk : α k = 0
  · simp [psi, hk]
  obtain ⟨p, hp⟩ := h k hk
  have key : Complex.exp ((↑(-(E k) * ((n : ℝ) * (2 * π / ω))) : ℂ) * Complex.I) = 1 :=
    phase_one_iff.mpr ⟨-(p * n), by rw [hp]; push_cast; field_simp⟩
  unfold psi
  rw [key, mul_one]

/-- **Exact recurrence at arbitrarily late times from a commensurable populated spectrum.**
    Under the hypotheses of `psi_return_of_populated_commensurable`, for every `T₀` there is
    `t ≥ T₀` with `psi α E t = psi α E 0`. This generalizes `exact_recurrence_of_commensurable`,
    whose `Commensurable E ω` constrains every mode, populated or not. -/
theorem exact_recurrence_of_populated_commensurable (α : Fin D → ℂ) (E : Fin D → ℝ) {ω : ℝ}
    (hω : 0 < ω) (h : ∀ k, α k ≠ 0 → ∃ p : ℤ, E k = (p : ℝ) * ω) (T₀ : ℝ) :
    ∃ t ≥ T₀, psi α E t = psi α E 0 := by
  have hP : 0 < 2 * π / ω := by positivity
  obtain ⟨n, hn⟩ := exists_nat_ge (T₀ / (2 * π / ω))
  refine ⟨((n : ℤ) : ℝ) * (2 * π / ω), ?_, psi_return_of_populated_commensurable α E hω h n⟩
  rw [div_le_iff₀ hP] at hn
  push_cast
  exact hn

/-- **Exact return is characterised by the populated spectrum.** The state returns exactly to
    its start at some nonzero time iff there is a scale `ω > 0` of which every populated
    energy (`α_k ≠ 0`) is an integer multiple. For `→`, a return at `T ≠ 0` puts every
    populated phase `E_k T` in `2πℤ` (`phase_one_of_period`), so `ω = 2π/|T|` works. For `←`,
    `T = 2π/ω` works (`psi_return_of_populated_commensurable`). Energies of modes with zero
    amplitude are unconstrained in both directions. -/
theorem exact_return_iff_populated_commensurable (α : Fin D → ℂ) (E : Fin D → ℝ) :
    (∃ T : ℝ, T ≠ 0 ∧ psi α E T = psi α E 0) ↔
      ∃ ω : ℝ, 0 < ω ∧ ∀ k, α k ≠ 0 → ∃ p : ℤ, E k = (p : ℝ) * ω := by
  constructor
  · rintro ⟨T, hT, hper⟩
    refine ⟨2 * π / |T|, div_pos (by positivity) (abs_pos.mpr hT), fun k hk => ?_⟩
    obtain ⟨n, hn⟩ := phase_one_iff.mp (phase_one_of_period α E k hk hper)
    rcases lt_or_gt_of_ne hT with hneg | hpos
    · refine ⟨n, ?_⟩
      rw [abs_of_neg hneg]
      field_simp
      linarith
    · refine ⟨-n, ?_⟩
      rw [abs_of_pos hpos]
      field_simp
      push_cast
      linarith
  · rintro ⟨ω, hω, h⟩
    refine ⟨2 * π / ω, (div_pos (by positivity) hω).ne', ?_⟩
    simpa using psi_return_of_populated_commensurable α E hω h 1

/-- **Commensurability of the whole spectrum is not necessary for exact return.** With
    `α = (1, 0)` and `E = (1, √2)` the state returns exactly at arbitrarily late times (its only
    populated energy is `1`), yet no scale `ω` makes `E` commensurable, because
    `Commensurable E ω` also constrains the empty mode with energy `√2`. So the converse of
    `exact_recurrence_of_commensurable` is false as stated, and the necessary-and-sufficient
    condition is the populated one of `exact_return_iff_populated_commensurable`.
    (Counterexample found by an independent verifier of this module.) -/
theorem exact_return_without_commensurable :
    (∀ T₀ : ℝ, ∃ t ≥ T₀,
        psi ![(1 : ℂ), 0] ![1, Real.sqrt 2] t = psi ![(1 : ℂ), 0] ![1, Real.sqrt 2] 0) ∧
      ¬ ∃ ω, Commensurable ![(1 : ℝ), Real.sqrt 2] ω := by
  refine ⟨exact_recurrence_of_populated_commensurable _ _ (ω := 1) one_pos ?_, ?_⟩
  · intro k hk
    fin_cases k
    · exact ⟨1, by simp⟩
    · simp at hk
  · rintro ⟨ω, hc⟩
    exact no_period_of_irrational ![(1 : ℂ), 1] ![1, Real.sqrt 2] 0 1 (by simp) (by simp)
      (by simp) (by simpa using irrational_sqrt_two) (period_pos hc.1).ne'
      (by rw [psi_period_eq_initial _ hc, psi_zero])

/-- An irrational ratio `E_k / E_j` forces `E_j ≠ 0`: in Lean `x / 0 = 0`, which is rational.
    So the `E_j ≠ 0` hypothesis of `no_period_of_irrational` is not carried separately below. -/
theorem ne_zero_of_irrational_ratio {E : Fin D → ℝ} {j k : Fin D}
    (hirr : Irrational (E k / E j)) : E j ≠ 0 :=
  (div_ne_zero_iff.mp hirr.ne_zero).2

/-- **Recurrence without periodicity.** If two populated modes `j, k` (`α_j ≠ 0`, `α_k ≠ 0`)
    have an irrational energy ratio `E_k / E_j` (which forces `E_j ≠ 0`,
    `ne_zero_of_irrational_ratio`), then (i) for every `ε > 0` the state comes back `ε`-close to
    its initial value at arbitrarily late times, and (ii) it never returns exactly:
    `psi α E T ≠ psi α E 0` for every `T ≠ 0`. Part (i) holds for every spectrum
    (`psi_recurrence`); the hypotheses are used in part (ii) (`no_period_of_irrational`). -/
theorem recurrence_without_period (α : Fin D → ℂ) (E : Fin D → ℝ) (j k : Fin D)
    (hj : α j ≠ 0) (hk : α k ≠ 0) (hirr : Irrational (E k / E j)) :
    (∀ ε > 0, ∀ T₀ : ℝ, ∃ t ≥ T₀, ‖psi α E t - psi α E 0‖ < ε) ∧
      ∀ T : ℝ, T ≠ 0 → psi α E T ≠ psi α E 0 :=
  ⟨fun _ hε T₀ => psi_recurrence α E hε T₀,
    fun _ hT hper => no_period_of_irrational α E j k hj hk
      (ne_zero_of_irrational_ratio hirr) hirr hT hper⟩

/-- Under the hypotheses of `recurrence_without_period`, every nonzero time has a strictly
    positive distance from the initial state. With `psi_recurrence`: on any window `t ≥ T₀`
    with `T₀ > 0` the distances drop below every `ε > 0` and are never `0`. -/
theorem recurrence_distance_pos_of_irrational (α : Fin D → ℂ) (E : Fin D → ℝ) (j k : Fin D)
    (hj : α j ≠ 0) (hk : α k ≠ 0) (hirr : Irrational (E k / E j))
    {t : ℝ} (ht : t ≠ 0) : 0 < ‖psi α E t - psi α E 0‖ :=
  norm_pos_iff.mpr (sub_ne_zero.mpr
    (fun hper => no_period_of_irrational α E j k hj hk (ne_zero_of_irrational_ratio hirr)
      hirr ht hper))

/-- **Control: `ε > 0` is load-bearing.** The `ε = 0` version of `psi_recurrence`, exact
    return at arbitrarily late times (written `‖·‖ ≤ 0`, since `‖·‖ < 0` is false for a
    trivial reason), is false whenever two populated modes have an irrational energy ratio.
    `exact_recurrence_of_commensurable` shows the same `ε = 0` statement is true on a
    commensurable spectrum, so the irrationality hypothesis is what makes this control bite. -/
theorem psi_recurrence_eps_zero_false (α : Fin D → ℂ) (E : Fin D → ℝ) (j k : Fin D)
    (hj : α j ≠ 0) (hk : α k ≠ 0) (hirr : Irrational (E k / E j)) :
    ¬ ∀ T₀ : ℝ, ∃ t ≥ T₀, ‖psi α E t - psi α E 0‖ ≤ 0 := by
  intro h
  obtain ⟨t, ht, h0⟩ := h 1
  have hpos := recurrence_distance_pos_of_irrational α E j k hj hk hirr
    (lt_of_lt_of_le one_pos ht).ne'
  linarith

/-! ## Type checks, concrete instances and controls -/

#check @simultaneous_dirichlet
#check @phase_recurrence
#check @psi_recurrence
#check @psi_recurrence_l2
#check @psi_recurrence_quantitative
#check @observable_recurrence
#check @SQB_recurrence
#check @quantum_recurrence_simultaneous
#check @recurrence_without_period
#check @exact_return_iff_populated_commensurable
#check @exact_return_without_commensurable
#check @psi_recurrence_eps_zero_false

/-- Concrete instance: the two-mode spectrum `(1, √2)` with amplitudes `(1, 1)` recurs
    `ε`-close at arbitrarily late times and has no exact period. -/
example : (∀ ε > 0, ∀ T₀ : ℝ, ∃ t ≥ T₀,
      ‖psi ![(1 : ℂ), 1] ![1, Real.sqrt 2] t - psi ![(1 : ℂ), 1] ![1, Real.sqrt 2] 0‖ < ε) ∧
    ∀ T : ℝ, T ≠ 0 →
      psi ![(1 : ℂ), 1] ![1, Real.sqrt 2] T ≠ psi ![(1 : ℂ), 1] ![1, Real.sqrt 2] 0 :=
  recurrence_without_period _ _ 0 1 (by simp) (by simp) (by simpa using irrational_sqrt_two)

/-- Concrete instance of the `ε = 0` control: on `(1, √2)` exact return at arbitrarily late
    times fails. -/
example : ¬ ∀ T₀ : ℝ, ∃ t ≥ T₀,
    ‖psi ![(1 : ℂ), 1] ![1, Real.sqrt 2] t - psi ![(1 : ℂ), 1] ![1, Real.sqrt 2] 0‖ ≤ 0 :=
  psi_recurrence_eps_zero_false _ _ 0 1 (by simp) (by simp)
    (by simpa using irrational_sqrt_two)

/-- Contrast: on the commensurable spectrum `(1, 2)` (scale `ω = 1`) the `ε = 0` statement is
    true, so the control above needs its irrationality hypothesis. -/
example (T₀ : ℝ) : ∃ t ≥ T₀, psi ![(1 : ℂ), 1] ![1, 2] t = psi ![(1 : ℂ), 1] ![1, 2] 0 :=
  exact_recurrence_of_commensurable _ (ω := 1)
    ⟨one_pos, fun k => by fin_cases k <;> [exact ⟨1, by simp⟩; exact ⟨2, by simp⟩]⟩ T₀

/-- Control for `psi_recurrence_eps_zero_false`: the mutant with the irrationality hypothesis
    dropped ("no spectrum returns exactly at arbitrarily late times") is refuted by the
    commensurable spectrum `(1, 2)`. -/
example : ¬ ∀ (α : Fin 2 → ℂ) (E : Fin 2 → ℝ),
    ¬ ∀ T₀ : ℝ, ∃ t ≥ T₀, ‖psi α E t - psi α E 0‖ ≤ 0 := by
  intro h
  apply h ![1, 1] ![1, 2]
  intro T₀
  obtain ⟨t, ht, he⟩ := exact_recurrence_of_commensurable ![(1 : ℂ), 1] (E := ![1, 2]) (ω := 1)
    ⟨one_pos, fun k => by fin_cases k <;> [exact ⟨1, by simp⟩; exact ⟨2, by simp⟩]⟩ T₀
  exact ⟨t, ht, by rw [he, sub_self, norm_zero]⟩

/-- Control for `exact_return_iff_populated_commensurable`: the mutant with the populated
    qualifier dropped ("an exact return at a nonzero time forces the whole spectrum to be
    commensurable") is false, refuted by `exact_return_without_commensurable`. -/
example : ¬ ∀ (α : Fin 2 → ℂ) (E : Fin 2 → ℝ),
    (∃ T : ℝ, T ≠ 0 ∧ psi α E T = psi α E 0) → ∃ ω, Commensurable E ω := by
  intro h
  obtain ⟨hret, hnot⟩ := exact_return_without_commensurable
  obtain ⟨t, ht, he⟩ := hret 1
  exact hnot (h _ _ ⟨t, (lt_of_lt_of_le one_pos ht).ne', he⟩)

/-- Concrete instance of `exact_return_iff_populated_commensurable`, `←` direction: the
    spectrum `(1, 2)` with amplitudes `(1, 1)` (scale `ω = 1`) returns exactly at `T = 2π`. -/
example : ∃ T : ℝ, T ≠ 0 ∧ psi ![(1 : ℂ), 1] ![1, 2] T = psi ![(1 : ℂ), 1] ![1, 2] 0 :=
  (exact_return_iff_populated_commensurable _ _).mpr
    ⟨1, one_pos, fun k _ => by fin_cases k <;> [exact ⟨1, by simp⟩; exact ⟨2, by simp⟩]⟩

/-- Control for `simultaneous_dirichlet`: without `0 < M` the statement fails at `M = 0`,
    `D = 1` (then `M^D = 0` leaves no `m ≥ 1`). -/
example : ¬ ∃ m : ℕ, 0 < m ∧ m ≤ (0 : ℕ) ^ 1 ∧
    ∃ p : Fin 1 → ℤ, ∀ k, |(m : ℝ) * (fun _ => (0 : ℝ)) k - p k| < 1 / ((0 : ℕ) : ℝ) := by
  rintro ⟨m, hm, hm0, -⟩
  simp at hm0
  omega

/-- Control for `simultaneous_dirichlet`: the bound `1/M` cannot be replaced by exact
    approximation. For `θ = √2` no `m ≥ 1` and integer `p` give `m θ − p = 0`. -/
example (m : ℕ) (hm : 0 < m) (p : ℤ) : (m : ℝ) * Real.sqrt 2 - p ≠ 0 :=
  sub_ne_zero.mpr ((irrational_sqrt_two.natCast_mul hm.ne').ne_int p)

/-- Control for `psi_recurrence`: without `t ≥ T₀` the statement is trivial (take `t = 0`),
    so the late-time clause carries the content. -/
example (α : Fin D → ℂ) (E : Fin D → ℝ) {ε : ℝ} (hε : 0 < ε) :
    ∃ t, ‖psi α E t - psi α E 0‖ < ε :=
  ⟨0, by simpa using hε⟩

end CyclicUniverse
end PhysProof

-- ============================================================
-- Sorry/axiom regression guards: every public theorem rests on propext, Classical.choice
-- and Quot.sound only.
namespace PhysProof
assert_no_sorry CyclicUniverse.simultaneous_dirichlet
assert_no_sorry CyclicUniverse.simultaneous_dirichlet_scaled
assert_no_sorry CyclicUniverse.phase_recurrence_quantitative
assert_no_sorry CyclicUniverse.phase_recurrence
assert_no_sorry CyclicUniverse.norm_psi_sub_initial
assert_no_sorry CyclicUniverse.psi_recurrence_quantitative
assert_no_sorry CyclicUniverse.psi_recurrence_coord
assert_no_sorry CyclicUniverse.psi_recurrence
assert_no_sorry CyclicUniverse.psi_recurrence_frequently
assert_no_sorry CyclicUniverse.psi_recurrence_l2
assert_no_sorry CyclicUniverse.observable_recurrence
assert_no_sorry CyclicUniverse.continuous_pa_vec
assert_no_sorry CyclicUniverse.continuous_sqb_state
assert_no_sorry CyclicUniverse.pa_recurrence
assert_no_sorry CyclicUniverse.SQB_recurrence
assert_no_sorry CyclicUniverse.SQB_recurrence_frequently
assert_no_sorry CyclicUniverse.quantum_recurrence_simultaneous
assert_no_sorry CyclicUniverse.exact_recurrence_of_commensurable
assert_no_sorry CyclicUniverse.psi_return_of_populated_commensurable
assert_no_sorry CyclicUniverse.exact_recurrence_of_populated_commensurable
assert_no_sorry CyclicUniverse.exact_return_iff_populated_commensurable
assert_no_sorry CyclicUniverse.exact_return_without_commensurable
assert_no_sorry CyclicUniverse.ne_zero_of_irrational_ratio
assert_no_sorry CyclicUniverse.recurrence_without_period
assert_no_sorry CyclicUniverse.recurrence_distance_pos_of_irrational
assert_no_sorry CyclicUniverse.psi_recurrence_eps_zero_false
assert_pure_kernel CyclicUniverse.simultaneous_dirichlet
assert_pure_kernel CyclicUniverse.simultaneous_dirichlet_scaled
assert_pure_kernel CyclicUniverse.phase_recurrence_quantitative
assert_pure_kernel CyclicUniverse.phase_recurrence
assert_pure_kernel CyclicUniverse.norm_psi_sub_initial
assert_pure_kernel CyclicUniverse.psi_recurrence_quantitative
assert_pure_kernel CyclicUniverse.psi_recurrence_coord
assert_pure_kernel CyclicUniverse.psi_recurrence
assert_pure_kernel CyclicUniverse.psi_recurrence_frequently
assert_pure_kernel CyclicUniverse.psi_recurrence_l2
assert_pure_kernel CyclicUniverse.observable_recurrence
assert_pure_kernel CyclicUniverse.continuous_pa_vec
assert_pure_kernel CyclicUniverse.continuous_sqb_state
assert_pure_kernel CyclicUniverse.pa_recurrence
assert_pure_kernel CyclicUniverse.SQB_recurrence
assert_pure_kernel CyclicUniverse.SQB_recurrence_frequently
assert_pure_kernel CyclicUniverse.quantum_recurrence_simultaneous
assert_pure_kernel CyclicUniverse.exact_recurrence_of_commensurable
assert_pure_kernel CyclicUniverse.psi_return_of_populated_commensurable
assert_pure_kernel CyclicUniverse.exact_recurrence_of_populated_commensurable
assert_pure_kernel CyclicUniverse.exact_return_iff_populated_commensurable
assert_pure_kernel CyclicUniverse.exact_return_without_commensurable
assert_pure_kernel CyclicUniverse.ne_zero_of_irrational_ratio
assert_pure_kernel CyclicUniverse.recurrence_without_period
assert_pure_kernel CyclicUniverse.recurrence_distance_pos_of_irrational
assert_pure_kernel CyclicUniverse.psi_recurrence_eps_zero_false
end PhysProof
-- ============================================================
