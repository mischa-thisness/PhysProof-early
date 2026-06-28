/- @dashboard
id: cyclic_universe_time_symmetry
label: Quantum Cyclic Universe — Bounce Time-Symmetry
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: cyclic_universe_entropy
desc: The bounce symmetry of Carroll-Diachenko-Dulani (2026) §IV — in the natural real gauge (real amplitudes, real-symmetric macrostate projectors) the quantum Boltzmann entropy is an exactly even function of time about the bounce, S_QB(-t)=S_QB(t).
relevance: The low-entropy minimum of S_QB is read as a crunch/bounce/bang. The paper derives the exact Fourier condition (eq. 25) for the entropy curve to be symmetric about that minimum, and notes the amplitudes can be chosen real by absorbing phases. This node proves the sufficiency half honestly: under a real symbol time reversal conjugates the state (ψ(-t)=conj ψ(t)), a real-entry projector's quadratic form conjugates with its argument, and hence p_a(-t)=p_a(t) and S_QB(-t)=S_QB(t). The general necessity direction needs Fourier-mode independence and is left as documented physics, not over-claimed.
diffRationale: Easy. Three short lemmas (phase conjugation under time reversal, quadratic-form conjugation, even-ness) via map_mul / conj_I / conj_ofReal and Complex.conj_re. Zero axioms, zero sorrys.
ref: Carroll, Diachenko, Dulani, arXiv:2605.30405 (2026), §IV eqs. (21)-(25)
url: https://arxiv.org/abs/2605.30405
links:
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
This file formalizes a striking idea from modern cosmology: that a quantum universe can pass through a bounce — a crunch that becomes a bang — with its entropy curve perfectly mirror-symmetric about the moment of minimum entropy, so observers on either side see an arrow of time pointing away from the bounce. It captures the sufficiency half of the bounce symmetry in section IV of Carroll, Diachenko, and Dulani (arXiv:2605.30405, 2026), eqs. (21)-(25). The strategy works in the paper's natural real gauge, where amplitudes are chosen real by absorbing phases and macrostate projectors have real entries. Three short lemmas carry it: psi_neg shows time reversal conjugates the state, psi(-t) = conj psi(t), since reversing time flips every phase; qform_conj shows a real-entry projector's quadratic form conjugates with its argument; and pa_even then gives p_a(-t) = p_a(t), feeding the capstone SQB_even, which proves S_QB(-t) = S_QB(t). The mechanics are Mathlib-standard: map_mul, Complex.conj_ofReal, conj_I, map_sum, and Complex.conj_re. The empirical hook is real: S_QB models the quantum Boltzmann entropy whose low-entropy minimum is read as the physical bounce. The file is fully proved with zero sorrys and zero axioms, guarded by four assert_no_sorry checks. The general necessity direction, requiring Fourier-mode independence per eq. (25), is honestly left as documented physics and deliberately not claimed here.
-/

/- PLAIN
Imagine filming a marble that rolls down into the bottom of a smooth bowl and back up the other side: play the film backward and it looks identical, because the lowest point is a perfect mirror line. This file proves that a quantum universe's disorder curve (its **Boltzmann entropy**) has exactly that mirror symmetry around the lowest-disorder instant — the bounce — once you write the universe's recipe with plain real numbers instead of spinning ones. Two instants equally far from the bounce sit at the same height on the curve, and whichever side of the bounce you live on, your arrow of time points the same way: away from the bottom of the bowl.
confidence: 70
breaks: The bowl-and-marble picture reads the curve as a physical trajectory, but it is the entropy-vs-time curve; it also hides that the real machinery is complex-conjugation of amplitudes and that only the real-gauge sufficiency half is proved (necessity = the amber open extension).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M 10 20 Q 40 80 70 20" stroke="var(--text2)"/>
  <line x1="40" y1="10" x2="40" y2="54" stroke="var(--green)" stroke-width="1.4" stroke-dasharray="3 3"/>
  <line x1="25" y1="42.5" x2="55" y2="42.5" stroke="var(--green)" stroke-dasharray="2 3"/>
  <circle cx="25" cy="42.5" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="55" cy="42.5" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="50" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <path d="M 17 22 L 10 20 L 14 27" stroke="var(--green)" stroke-width="2"/>
  <path d="M 63 22 L 70 20 L 66 27" stroke="var(--green)" stroke-width="2"/>
  <path d="M 70 20 Q 75 15 78 11" stroke="var(--amber)" stroke-dasharray="2 3"/>
</svg>
-/
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under the Apache 2.0 license.

# The quantum cyclic universe: time symmetry about the bounce

Formalizes the bounce symmetry of §IV of **arXiv:2605.30405v1**
(Carroll-Diachenko-Dulani 2026), eqs. (21)-(25).

The low-entropy minimum of `S_QB` is interpreted as a crunch/bounce/bang. The paper asks
when the entropy curve is *symmetric* about that minimum, `S_QB(t) = S_QB(-t)`, and derives
the exact Fourier condition (eq. 25):

  `Im( Σ_{E_k - E_k' = ω} conj(α_k) α_k' M_{kk'}^{(a)} ) = 0`   for all `ω, a`.

The paper notes immediately after eq. (25) that "we can choose the `α_k`'s to be real by
absorbing phases into the definitions of the energy eigenstates." In that natural gauge —
real amplitudes and real-symmetric macrostate projectors — the condition is satisfied
identically, and the entropy is *exactly even* about the bounce. That is what we prove here:

* `psi_neg` — under a real symbol, time reversal conjugates the state: `ψ(-t) = conj ψ(t)`.
* `qform_conj` — a real-entry projector's quadratic form conjugates with its argument.
* `pa_even`, `SQB_even` — **`p_a(-t) = p_a(t)` and `S_QB(-t) = S_QB(t)`**: the entropy is an
  even function of time about the bounce, in the real gauge.

This is the honest sufficiency half of the paper's eq. (25); the general necessity direction
requires Fourier-mode independence and is left as documented physics, not over-claimed here.

Charter Layer: Physics/Cosmology. No axiom, no sorry.

## References
* S. M. Carroll, N. Diachenko, S. Dulani, arXiv:2605.30405v1 [gr-qc] (2026), §IV, eqs. (21)-(25).
-/

import PhysProof.Physics.Cosmology.CyclicUniverse.BoltzmannEntropy

-- The @dashboard block carries long prose (desc/relevance) by design.
set_option linter.style.longLine false

namespace PhysProof
namespace CyclicUniverse

open Complex Real Matrix

variable {D m : ℕ}

/-- **Time reversal conjugates the state** when the symbol `α` is real:
    `ψ(-t)_i = conj(ψ(t)_i)`. Reversing time flips every phase, which is exactly complex
    conjugation once the amplitudes are real. -/
theorem psi_neg (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ) (i : Fin D)
    (hα : ∀ i, (starRingEnd ℂ) (α i) = α i) :
    psi α E (-t) i = (starRingEnd ℂ) (psi α E t i) := by
  unfold psi
  rw [map_mul, hα]
  congr 1
  rw [← Complex.exp_conj]
  congr 1
  rw [map_mul, Complex.conj_ofReal, Complex.conj_I]
  push_cast; ring

/-- **A real-entry projector's quadratic form conjugates with its argument**:
    `qform M (conj v) = conj (qform M v)` when `M` has real entries. -/
theorem qform_conj (M : Matrix (Fin D) (Fin D) ℂ) (v : Fin D → ℂ)
    (hM : ∀ i j, (starRingEnd ℂ) (M i j) = M i j) :
    qform M (fun i => (starRingEnd ℂ) (v i)) = (starRingEnd ℂ) (qform M v) := by
  unfold qform
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro j _
  rw [map_mul, map_mul, hM]

/-- **The Born probability is even about the bounce** in the real gauge: `p_a(-t) = p_a(t)`,
    for a real symbol `α` and a real-entry (hence real-symmetric, by Hermiticity) macrostate
    projector. (Paper eqs. 21-25 sufficiency.) -/
theorem pa_even (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) (a : Fin m) (t : ℝ)
    (hα : ∀ i, (starRingEnd ℂ) (α i) = α i)
    (hM : ∀ i j, (starRingEnd ℂ) (C.M a i j) = C.M a i j) :
    pa C α E a (-t) = pa C α E a t := by
  unfold pa
  have hψ : psi α E (-t) = (fun i => (starRingEnd ℂ) (psi α E t i)) := by
    funext i; exact psi_neg α E t i hα
  rw [hψ, qform_conj (C.M a) (psi α E t) hM, Complex.conj_re]

/-- **The quantum Boltzmann entropy is even about the bounce** in the real gauge:
    `S_QB(-t) = S_QB(t)`. The crunch/bounce/bang excursion is symmetric in time; observers on
    either side experience an arrow of time pointing away from the bounce. (Paper §IV.) -/
theorem SQB_even (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ)
    (hα : ∀ i, (starRingEnd ℂ) (α i) = α i)
    (hM : ∀ a i j, (starRingEnd ℂ) (C.M a i j) = C.M a i j) :
    SQB C α E (-t) = SQB C α E t := by
  unfold SQB
  apply Finset.sum_congr rfl
  intro a _
  rw [pa_even C α E a t hα (hM a)]

/-! ## Type checks -/

#check @psi_neg
#check @pa_even
#check @SQB_even

end CyclicUniverse
end PhysProof

-- ============================================================
-- Sorry/axiom regression guards (s611): bounce time-symmetry is clean.
namespace PhysProof
assert_no_sorry CyclicUniverse.psi_neg
assert_no_sorry CyclicUniverse.qform_conj
assert_no_sorry CyclicUniverse.pa_even
assert_no_sorry CyclicUniverse.SQB_even
end PhysProof
-- ============================================================
