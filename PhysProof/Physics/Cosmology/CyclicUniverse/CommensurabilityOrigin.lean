/- @dashboard
id: cyclic_universe_commensurability_origin
label: Quantum Cyclic Universe — Why Commensurability Is Not Fine-Tuned
domain: cosmology_gravity
phase: 10
difficulty: medium
blocks:
blockedBy: cyclic_universe_periodicity
desc: Attacks the paper's deepest open question ("why should the spectrum be commensurable? we have no idea") — commensurable spectra are DENSE: every finite spectrum is ε-approximable by a commensurable one (commensurable_dense), so the exact-commensurability requirement is an artifact of exact equality, not a physical fine-tuning. Plus the harmonic-oscillator-subset characterization and the rational-ratio direction.
relevance: Carroll-Diachenko-Dulani admit they have no derivation of why the energy spectrum should be commensurable, and the necessity theorem (no_period_of_irrational) shows exact periodicity demands it. This node softens the mystery rigorously: the commensurable spectra are DENSE in spectrum-space. For any spectrum E and any tolerance ε, rounding each E_k to the nearest integer multiple of a fiducial ω = ε yields a commensurable spectrum within ε of E (commensurable_dense, via Mathlib's abs_sub_round). So at any finite energy resolution every spectrum IS commensurable — the fine-tuning lives only in the demand for EXACT rational ratios, which no measurement could ever certify or refute. This is the paper's own remark (eqs. after 6: "given any finite set of reals there exists ω and integers approximating it arbitrarily well") promoted to a kernel-checked theorem. The irreducible open part — a DERIVATION of commensurability from deeper dynamics — remains open and is not claimed.
diffRationale: Medium. The density theorem is a simultaneous-rational-approximation argument (round E_k/ε to nearest integer; error ≤ ε/2 by abs_sub_round). The rational-ratio direction reads p_k/p_j off the definition. Zero axioms, zero sorrys.
ref: Carroll, Diachenko, Dulani, arXiv:2605.30405 (2026), §II (after eq. 6); Dirichlet simultaneous approximation
url: https://arxiv.org/abs/2605.30405
links:
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
Carroll, Diachenko, and Dulani's quantum cyclic universe (arXiv:2605.30405) recurs exactly only when its energy spectrum is commensurable, and the authors candidly confess they have no derivation of why nature should oblige — a puzzle that smells of cosmological fine-tuning, kin to the apparent specialness of a small positive de Sitter cosmological constant. This module argues, rigorously, that the smell is misleading: it does not derive commensurability, but shows the requirement is far softer than it looks. The centerpiece theorem commensurable_dense proves that for any finite spectrum E and any tolerance ε greater than zero, rounding each E_k to the nearest integer multiple of the fiducial scale ω equal to ε yields a genuinely commensurable spectrum within ε of E, the error bounded by ε/2 via Mathlib's abs_sub_round (made explicit in commensurable_approx_error). Two companions frame the dichotomy: commensurable_iff_hoSubset restates commensurability as being a subset of a simple-harmonic-oscillator spectrum (Iff.rfl on the definition), and commensurable_imp_rational_ratios reads rational energy ratios off the definition, complementing the necessity result no_period_of_irrational. Empirically, the upshot is that at any finite measurement resolution every spectrum already counts as commensurable; the fine-tuning lives only in the measure-zero, unfalsifiable demand for exact rational ratios, much as no observation could certify an exactly tuned constant. The file is fully proved: zero sorry proof-terms and zero axiom declarations, with all four theorems guarded by assert_no_sorry. The irreducible open part — a dynamical derivation of commensurability — is explicitly disclaimed, not closed.
-/

/- PLAIN
Imagine tuning a choir so every voice lands on a whole-number multiple of one base note — only then does the whole song loop back perfectly. Picture each pitch as a rung that must sit on an evenly spaced ladder. It looks miraculous that the universe's 'notes' would line up this way, but this file proves you can **nudge** any set of pitches by an unhearably tiny amount onto the nearest rung, so the apparent miracle is really just the difference between 'exactly in tune' and 'in tune as far as anyone could ever measure.'
confidence: 84
breaks: The ladder-and-nudge picture nails the rounding-to-a-common-unit density argument but glosses the quantum energy-spectrum and exact-recurrence physics, and cannot show that the genuinely open part — why the spectrum is commensurable dynamically — stays unproved.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="13" y1="70" x2="13" y2="10" stroke="var(--text2)"/>
  <line x1="17" y1="60" x2="60" y2="60" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="17" y1="46" x2="60" y2="46" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="17" y1="32" x2="60" y2="32" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="17" y1="18" x2="60" y2="18" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="34" cy="55" r="2.6" stroke="var(--text2)"/>
  <line x1="34" y1="55" x2="34" y2="60" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="34" cy="60" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="44" cy="38" r="2.6" stroke="var(--text2)"/>
  <line x1="44" y1="38" x2="44" y2="32" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="44" cy="32" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="52" cy="22" r="2.6" stroke="var(--text2)"/>
  <line x1="52" y1="22" x2="52" y2="18" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="52" cy="18" r="2.4" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under the Apache 2.0 license.

# The quantum cyclic universe: why commensurability is not a fine-tuning

An attack on the deepest open question of **arXiv:2605.30405v1**
(Carroll-Diachenko-Dulani 2026). The paper's exact-periodicity mechanism requires a
*commensurable* spectrum, and the authors candidly admit they have no derivation of why
the spectrum should be commensurable ("we have no idea," §VI). The companion necessity
theorem `no_period_of_irrational` shows the requirement is real: a single irrational energy
ratio between populated modes destroys exact periodicity.

This file does not supply the missing derivation. It does something weaker but rigorous and,
we think, clarifying: it shows the *exact*-commensurability requirement is not the physical
fine-tuning it first appears to be, because **commensurable spectra are dense**.

* `commensurable_dense` — for *any* finite spectrum `E` and any tolerance `ε > 0`, there is a
  commensurable spectrum `E'` with `|E_k - E'_k| < ε` for every mode. Round each `E_k` to the
  nearest integer multiple of `ω = ε`; the error is at most `ε/2` (Mathlib's `abs_sub_round`).
  So at any finite energy resolution, every spectrum *is* commensurable to within that
  resolution. The fine-tuning lives entirely in the demand for *exact* rational ratios — a
  measure-zero condition no measurement could ever certify or refute.
* `commensurable_imp_rational_ratios` — the easy direction completing the dichotomy with
  `no_period_of_irrational`: commensurability forces rational energy ratios.
* `commensurable_iff_hoSubset` — the paper's framing: a commensurable spectrum is exactly a
  subset of a simple-harmonic-oscillator spectrum (integer multiples of `ω`).

What remains open, and is not claimed here: a *dynamical* explanation of why the actual
spectrum is (exactly or approximately) commensurable. Density softens the puzzle; it does
not dissolve it.

Charter Layer: Physics/Cosmology. No axiom, no sorry.

## References
* S. M. Carroll, N. Diachenko, S. Dulani, arXiv:2605.30405v1 [gr-qc] (2026), §II, §VI.
* G. L. Dirichlet, simultaneous Diophantine approximation (the rationals are dense).
-/

import PhysProof.Physics.Cosmology.CyclicUniverse.Periodicity
import Mathlib.Algebra.Order.Round

-- The @dashboard block carries long prose (desc/relevance) by design.
set_option linter.style.longLine false

namespace PhysProof
namespace CyclicUniverse

open Complex Real

variable {D : ℕ}

/-! ## The harmonic-oscillator-subset characterization -/

/-- A spectrum is a **subset of a harmonic-oscillator spectrum**: every energy is an integer
    multiple of a fiducial scale `ω`. This is exactly the spectral content of
    `Commensurable` (paper §II: "the spectrum is just that of some subset of a simple
    harmonic oscillator"). -/
def IsHOSubset (E : Fin D → ℝ) (ω : ℝ) : Prop := ∀ k, ∃ n : ℤ, E k = (n : ℝ) * ω

/-- **Commensurable ⟺ positive-scale harmonic-oscillator subset.** A restatement that makes
    the paper's "subset of a harmonic oscillator" framing literal. -/
theorem commensurable_iff_hoSubset (E : Fin D → ℝ) (ω : ℝ) :
    Commensurable E ω ↔ (0 < ω ∧ IsHOSubset E ω) := Iff.rfl

/-! ## Commensurability forces rational ratios (the easy half of the dichotomy) -/

/-- **Commensurability ⟹ rational energy ratios.** If the spectrum is commensurable and mode
    `j` is populated with nonzero energy, every ratio `E_k / E_j` is rational. Together with
    `no_period_of_irrational` this closes the dichotomy: exact periodicity ⟺ rational ratios. -/
theorem commensurable_imp_rational_ratios {E : Fin D → ℝ} {ω : ℝ}
    (h : Commensurable E ω) (j k : Fin D) (hEj : E j ≠ 0) :
    ∃ q : ℚ, E k / E j = (q : ℝ) := by
  obtain ⟨hω, hp⟩ := h
  obtain ⟨pj, hpj⟩ := hp j
  obtain ⟨pk, hpk⟩ := hp k
  have hpjne : (pj : ℝ) ≠ 0 := fun h0 => hEj (by rw [hpj, h0, zero_mul])
  refine ⟨(pk : ℚ) / (pj : ℚ), ?_⟩
  rw [hpk, hpj]
  push_cast
  field_simp

/-! ## The density theorem: commensurable spectra are everywhere -/

/-- **Commensurable spectra are dense.** For any finite spectrum `E` and any tolerance
    `ε > 0`, there is a commensurable spectrum `E'` (with fiducial scale `ω = ε`) such that
    `|E_k - E'_k| < ε` for every mode `k`.

    Construction: take `ω = ε` and round each `E_k / ε` to the nearest integer `p_k`; set
    `E'_k = p_k · ε`. The error `|E_k - E'_k| = ε · |E_k/ε - p_k| ≤ ε/2 < ε` by Mathlib's
    `abs_sub_round`.

    **Interpretation.** The exact-commensurability requirement of the cyclic-universe model
    is not a physical fine-tuning: at any finite energy resolution every spectrum is
    commensurable to within that resolution. The fine-tuning resides solely in the demand for
    *exact* rational ratios — a measure-zero, empirically unfalsifiable idealisation. -/
theorem commensurable_dense (E : Fin D → ℝ) {ε : ℝ} (hε : 0 < ε) :
    ∃ (E' : Fin D → ℝ) (ω : ℝ), Commensurable E' ω ∧ ∀ k, |E k - E' k| < ε := by
  refine ⟨fun k => (round (E k / ε) : ℝ) * ε, ε,
          ⟨hε, fun k => ⟨round (E k / ε), rfl⟩⟩, ?_⟩
  intro k
  have hround : |E k / ε - (round (E k / ε) : ℝ)| ≤ 1 / 2 := abs_sub_round (E k / ε)
  have hfac : E k - (round (E k / ε) : ℝ) * ε = ε * (E k / ε - (round (E k / ε) : ℝ)) := by
    field_simp
  rw [hfac, abs_mul, abs_of_pos hε]
  have hmul : ε * |E k / ε - (round (E k / ε) : ℝ)| ≤ ε * (1 / 2) :=
    mul_le_mul_of_nonneg_left hround hε.le
  linarith

/-- **Explicit error bound.** The nearest-commensurable approximation at scale `ε` is
    accurate to `ε/2`: `|E_k - round(E_k/ε)·ε| ≤ ε/2`. -/
theorem commensurable_approx_error (E : Fin D → ℝ) {ε : ℝ} (hε : 0 < ε) (k : Fin D) :
    |E k - (round (E k / ε) : ℝ) * ε| ≤ ε / 2 := by
  have hround : |E k / ε - (round (E k / ε) : ℝ)| ≤ 1 / 2 := abs_sub_round (E k / ε)
  have hfac : E k - (round (E k / ε) : ℝ) * ε = ε * (E k / ε - (round (E k / ε) : ℝ)) := by
    field_simp
  rw [hfac, abs_mul, abs_of_pos hε]
  have hmul : ε * |E k / ε - (round (E k / ε) : ℝ)| ≤ ε * (1 / 2) :=
    mul_le_mul_of_nonneg_left hround hε.le
  linarith

/-! ## Type checks -/

#check @commensurable_dense
#check @commensurable_imp_rational_ratios
#check @commensurable_iff_hoSubset

end CyclicUniverse
end PhysProof

-- ============================================================
-- Sorry/axiom regression guards (s611): the commensurability-origin results are clean.
namespace PhysProof
assert_no_sorry CyclicUniverse.commensurable_iff_hoSubset
assert_no_sorry CyclicUniverse.commensurable_imp_rational_ratios
assert_no_sorry CyclicUniverse.commensurable_dense
assert_no_sorry CyclicUniverse.commensurable_approx_error
end PhysProof
-- ============================================================
