/- @dashboard
id: cyclic_universe_time_symmetry_fourier
label: Quantum Cyclic Universe — Bounce Symmetry, Fourier Criterion
domain: cosmology_gravity
phase: 10
difficulty: medium
blocks:
blockedBy: cyclic_universe_time_symmetry
desc: The necessity half of the bounce symmetry of Carroll-Diachenko-Dulani (2026) §IV. For every Hermitian coarse-graining, every amplitude vector and every real spectrum, the Born probability p_a is an even function of time iff Im c_a(ω) = 0 at every Bohr frequency ω, where c_a(ω) = Σ_{E_k − E_k' = ω} conj(α_k) α_k' M^{(a)}_{kk'} is the eq. (25) sum. S_QB is even iff Σ_a log d_a · Im c_a(ω) = 0 at every ω, so eq. (25) for all a is sufficient for an even S_QB; a D = 2 witness with S_QB ≡ 0 and p_0 = 1 + sin t shows it is not necessary.
relevance: TimeSymmetry.lean proves the real-gauge sufficiency (p_a and S_QB even when amplitudes and projector entries are real) and leaves the necessity direction as documented physics. This node closes that direction: p_a(t) − p_a(−t) = Σ_ω 2i Im c_a(ω) e^{iωt}, and Dedekind independence of the characters t ↦ e^{iωt} of (ℝ, +) (Mathlib linearIndependent_monoidHom) forces every Im c_a(ω) to vanish. Only Hermiticity of the projectors is used. The S_QB criterion is the log d_a-weighted version of the same identity; the witness that eq. (25) is not necessary for S_QB is degenerate (both macrostates one-dimensional, so S_QB vanishes for every state). The spacetime map of the paper is untouched.
diffRationale: Medium. A finite Fourier expansion of the quadratic form over the image of energy differences (Finset.sum_fiberwise_of_maps_to), the reality of the form from Hermiticity, and Dedekind independence of characters applied to an injective family of phase characters. Zero axioms, zero sorrys.
ref: Carroll, Diachenko, Dulani, arXiv:2605.30405 (2026), §IV eq. (25), as quoted in TimeSymmetry.lean; Dedekind independence of characters (Mathlib linearIndependent_monoidHom)
url: https://arxiv.org/abs/2605.30405
links:
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
-/
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under the Apache 2.0 license.
-/

import PhysProof.Physics.Cosmology.CyclicUniverse.TimeSymmetry
import Mathlib.LinearAlgebra.LinearIndependent.Basic
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import PhysProof.Util.AssertPureKernel

/-!
# The quantum cyclic universe: eq. (25) as an exact criterion for bounce symmetry

`TimeSymmetry.lean` formalizes §IV of **arXiv:2605.30405v1** (Carroll-Diachenko-Dulani 2026)
in the real gauge: with real amplitudes and real-entry projectors, every Born probability
`p_a` and the quantum Boltzmann entropy `S_QB` are even functions of time. Its header quotes
the paper's condition (eq. 25),

  `Im( Σ_{E_k - E_k' = ω} conj(α_k) α_k' M_{kk'}^{(a)} ) = 0`   for all `ω, a`,

and leaves "the general necessity direction" as documented physics because it "requires
Fourier-mode independence". This file proves that direction and sorts out what eq. (25) is
the exact condition for. Eq. (25) is taken from that in-tree quotation; the paper was not
re-read for this file.

## Main results

Write `c_a(ω)` for the eq. (25) sum (`freqCoeff C α E a ω`) and `freqSet E` for the finite
set of Bohr frequencies `E_k - E_k'`.

* `freqCoeff_neg_eq_conj`: `c_a(-ω) = conj c_a(ω)`, from Hermiticity of the projector. So
  eq. (25) at `ω` and at `-ω` is one condition, and `c_a(0)` is always real.
* `qform_psi_eq_sum_freq`, `pa_eq_sum_freq`: the finite Fourier expansion
  `p_a(t) = Σ_{ω ∈ freqSet E} (Re c_a(ω) cos ωt - Im c_a(ω) sin ωt)`. The imaginary parts
  of the eq. (25) sums are exactly the coefficients of the odd (sine) part.
* `fourier_modes_independent`: if `Σ_{ω ∈ s} g_ω e^{iωt} = 0` for every real `t`, where `s`
  is a finite set of real frequencies, then every `g_ω` (`ω ∈ s`) is `0`. This is Mathlib's
  Dedekind independence of characters, `linearIndependent_monoidHom`, applied to the
  characters `t ↦ e^{iωt}` of `(ℝ, +)`, which are pairwise distinct.
* `weighted_pa_even_iff`: for any real weights `w_a`, `t ↦ Σ_a w_a p_a(t)` is even iff
  `Σ_a w_a Im c_a(ω) = 0` for every `ω`.
* `pa_even_iff_eq25`: **`p_a` is even iff `Im c_a(ω) = 0` for every `ω`.** Quantified over
  `a`, every Born probability is even iff eq. (25) holds for all `ω, a`: the condition is
  necessary and sufficient.
* `SQB_even_iff`: `S_QB` is even iff `Σ_a log d_a · Im c_a(ω) = 0` for every `ω`.
  `SQB_even_of_eq25`: eq. (25) for all `a` implies `S_QB` is even.
* `eq25_of_real_gauge`: real amplitudes and a real-entry projector satisfy eq. (25); an
  example re-derives `pa_even` and `SQB_even` of `TimeSymmetry.lean` through the criterion.
* Control, `SQB_even_without_eq25`: eq. (25) is **not necessary** for `S_QB` alone. In
  `D = 2`, `plusMinusCoarsegraining` has two rank-one projectors onto `(|0⟩ ± |1⟩)/√2`
  (outer-product form and idempotency checked in `plusMinus_rankOne`, since `Coarsegraining`
  has no idempotency field). With `α = (1, i)` and `E = (0, 1)`, `p_0(t) = 1 + sin t`
  (`plusMinus_pa_zero`) is not even and `Im c_0(-1) = 1/2`, while `S_QB ≡ 0`. The witness is
  **degenerate**: both macrostates are one-dimensional, so `log d_a = 0` and `S_QB` vanishes
  for every state. It shows that the per-`a` condition is not necessary; it does not exhibit a
  non-constant even entropy curve that violates eq. (25). `SQB_even_iff` is the exact
  condition for the entropy curve.

## Scope

Only the Hermiticity field `Coarsegraining.herm` is used (through `qform_isReal` and
`freqCoeff_neg_eq_conj`); completeness, idempotency, normalization of `α` and
commensurability of `E` play no role. "Even" means symmetric about `t = 0`, as in
`TimeSymmetry.lean`; symmetry about another instant is not treated here. Finite dimension
`D`, the paper's diagonal (energy-eigenbasis) model. The conjectural state-to-spacetime map of
the paper (§V) is untouched.

Charter Layer: Physics/Cosmology. No axiom, no sorry.

## References
* S. M. Carroll, N. Diachenko, S. Dulani, arXiv:2605.30405v1 [gr-qc] (2026), §IV, eq. (25)
  (quoted from `TimeSymmetry.lean`).
* Dedekind's independence of characters: Mathlib `linearIndependent_monoidHom`
  (`Mathlib/LinearAlgebra/LinearIndependent/Basic.lean`).
-/

-- The @dashboard block carries long prose (desc/relevance) by design.
set_option linter.style.longLine false

namespace PhysProof
namespace CyclicUniverse

open Complex Real Matrix

variable {D m : ℕ}

/-! ## The eq. (25) coefficients and the Fourier expansion of `p_a` -/

/-- The finite set of **Bohr frequencies** `E_k - E_k'` of a spectrum `E`, over all ordered
    pairs `(k, k')`. -/
noncomputable def freqSet (E : Fin D → ℝ) : Finset ℝ :=
  Finset.univ.image (fun p : Fin D × Fin D => E p.1 - E p.2)

/-- The **eq. (25) sum** at frequency `ω` for macrostate `a`:
    `c_a(ω) = Σ_{E_k - E_k' = ω} conj(α_k) α_k' M^{(a)}_{kk'}`, the sum running over ordered
    pairs `(k, k')`. Eq. (25), as quoted in `TimeSymmetry.lean`, is `Im c_a(ω) = 0`. If `ω` is
    not a Bohr frequency the sum is empty and `c_a(ω) = 0`. -/
noncomputable def freqCoeff (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (a : Fin m) (ω : ℝ) : ℂ :=
  ∑ p ∈ Finset.univ.filter (fun p : Fin D × Fin D => E p.1 - E p.2 = ω),
    (starRingEnd ℂ) (α p.1) * α p.2 * C.M a p.1 p.2

/-- **The coefficient at `-ω` is the conjugate of the coefficient at `ω`**:
    `c_a(-ω) = conj c_a(ω)`. Swapping `k ↔ k'` maps the pairs with `E_k - E_k' = -ω` onto those
    with difference `ω`, and Hermiticity `conj M_{k'k} = M_{kk'}` (`Coarsegraining.herm`) does
    the rest. Consequently eq. (25) at `-ω` is the same condition as at `ω`, and `c_a(0)` is
    real for every state. -/
theorem freqCoeff_neg_eq_conj (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (a : Fin m) (ω : ℝ) :
    freqCoeff C α E a (-ω) = (starRingEnd ℂ) (freqCoeff C α E a ω) := by
  unfold freqCoeff
  rw [map_sum]
  refine Finset.sum_equiv (Equiv.prodComm (Fin D) (Fin D)) (fun p => ?_) (fun p _ => ?_)
  · simp only [Finset.mem_filter, Finset.mem_univ, true_and, Equiv.prodComm_apply,
      Prod.fst_swap, Prod.snd_swap]
    constructor <;> intro h <;> linarith
  · simp only [Equiv.prodComm_apply, Prod.fst_swap, Prod.snd_swap, map_mul, Complex.conj_conj,
      C.herm]
    ring

/-- **Finite Fourier expansion of the macrostate quadratic form**:
    `⟨ψ(t)|Π_a|ψ(t)⟩ = Σ_{ω ∈ freqSet E} c_a(ω) e^{iωt}`. Each term
    `conj(ψ_k) M_{kk'} ψ_k'` carries the phase `e^{i(E_k - E_k')t}`; grouping the pairs `(k, k')`
    by their Bohr frequency gives the eq. (25) sums as coefficients. -/
theorem qform_psi_eq_sum_freq (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (a : Fin m) (t : ℝ) :
    qform (C.M a) (psi α E t) =
      ∑ ω ∈ freqSet E, freqCoeff C α E a ω * Complex.exp (↑(ω * t) * I) := by
  have hterm : ∀ i j : Fin D, (starRingEnd ℂ) (psi α E t i) * C.M a i j * psi α E t j =
      (starRingEnd ℂ) (α i) * α j * C.M a i j * Complex.exp (↑((E i - E j) * t) * I) := by
    intro i j
    unfold psi
    rw [map_mul, ← Complex.exp_conj, map_mul, Complex.conj_ofReal, Complex.conj_I]
    have hexp : Complex.exp (↑(-E i * t) * -I) * Complex.exp (↑(-E j * t) * I) =
        Complex.exp (↑((E i - E j) * t) * I) := by
      rw [← Complex.exp_add]
      congr 1
      push_cast
      ring
    rw [← hexp]
    ring
  unfold qform freqCoeff
  simp_rw [hterm]
  symm
  calc ∑ ω ∈ freqSet E, (∑ p ∈ Finset.univ.filter
          (fun p : Fin D × Fin D => E p.1 - E p.2 = ω),
          (starRingEnd ℂ) (α p.1) * α p.2 * C.M a p.1 p.2) * Complex.exp (↑(ω * t) * I)
      = ∑ ω ∈ freqSet E, ∑ p ∈ Finset.univ.filter
          (fun p : Fin D × Fin D => E p.1 - E p.2 = ω),
          (starRingEnd ℂ) (α p.1) * α p.2 * C.M a p.1 p.2 *
            Complex.exp (↑((E p.1 - E p.2) * t) * I) := by
        refine Finset.sum_congr rfl fun ω _ => ?_
        rw [Finset.sum_mul]
        refine Finset.sum_congr rfl fun p hp => ?_
        rw [(Finset.mem_filter.mp hp).2]
    _ = ∑ p : Fin D × Fin D, (starRingEnd ℂ) (α p.1) * α p.2 * C.M a p.1 p.2 *
            Complex.exp (↑((E p.1 - E p.2) * t) * I) :=
        Finset.sum_fiberwise_of_maps_to (g := fun p : Fin D × Fin D => E p.1 - E p.2)
          (fun p _ => Finset.mem_image_of_mem _ (Finset.mem_univ p)) _
    _ = _ := Fintype.sum_prod_type _

/-- **Real Fourier expansion of the Born probability**:
    `p_a(t) = Σ_{ω ∈ freqSet E} (Re c_a(ω) cos ωt - Im c_a(ω) sin ωt)`, for every `t`. The
    imaginary parts of the eq. (25) sums are the coefficients of the sine (odd) terms. -/
theorem pa_eq_sum_freq (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (a : Fin m) (t : ℝ) :
    pa C α E a t = ∑ ω ∈ freqSet E, ((freqCoeff C α E a ω).re * Real.cos (ω * t) -
      (freqCoeff C α E a ω).im * Real.sin (ω * t)) := by
  rw [pa, qform_psi_eq_sum_freq, Complex.re_sum]
  refine Finset.sum_congr rfl fun ω _ => ?_
  rw [Complex.mul_re, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im]

/-! ## Independence of the Fourier modes -/

/-- The phase character `t ↦ e^{iωt}` of the additive group `ℝ`, as a monoid hom out of
    `Multiplicative ℝ`, so that Dedekind's theorem applies. -/
private noncomputable def phaseChar (ω : ℝ) : Multiplicative ℝ →* ℂ where
  toFun x := Complex.exp (↑(ω * x.toAdd) * I)
  map_one' := by simp
  map_mul' x y := by
    rw [← Complex.exp_add, toAdd_mul]
    congr 1
    push_cast
    ring

/-- Distinct frequencies give distinct characters: if `ω ≠ ω'`, the two characters differ at
    `t = π/(ω - ω')`, where their ratio is `e^{iπ} = -1`. -/
private theorem phaseChar_injective : Function.Injective phaseChar := by
  intro ω ω' h
  by_contra hne
  have hd : ω - ω' ≠ 0 := sub_ne_zero.mpr hne
  have key := DFunLike.congr_fun h (Multiplicative.ofAdd (π / (ω - ω')))
  simp only [phaseChar, MonoidHom.coe_mk, OneHom.coe_mk, toAdd_ofAdd] at key
  have hsplit : ω * (π / (ω - ω')) = ω' * (π / (ω - ω')) + π := by
    field_simp
    ring
  rw [hsplit, Complex.ofReal_add, add_mul, Complex.exp_add, Complex.exp_pi_mul_I,
    mul_neg_one] at key
  exact Complex.exp_ne_zero _ (by linear_combination (-1 / 2 : ℂ) * key)

/-- **Independence of the Fourier modes `e^{iωt}`.** Let `s` be a finite set of real
    frequencies (so the frequencies in the sum are pairwise distinct) and `g` any complex
    coefficients. If `Σ_{ω ∈ s} g_ω e^{iωt} = 0` for every real `t`, then `g_ω = 0` for every
    `ω ∈ s`. Proof: Dedekind's independence of characters (`linearIndependent_monoidHom`)
    for the characters `t ↦ e^{iωt}` of `(ℝ, +)`, which are pairwise distinct. Distinctness is
    load-bearing: an indexed family with a repeated frequency has the nontrivial relation
    `e^{iωt} - e^{iωt} = 0`. -/
theorem fourier_modes_independent (s : Finset ℝ) (g : ℝ → ℂ)
    (h : ∀ t : ℝ, ∑ ω ∈ s, g ω * Complex.exp (↑(ω * t) * I) = 0) :
    ∀ ω ∈ s, g ω = 0 := by
  have hli :=
    (linearIndependent_monoidHom (Multiplicative ℝ) ℂ).comp phaseChar phaseChar_injective
  refine linearIndependent_iff'.mp hli s g ?_
  funext x
  simpa [Finset.sum_apply, phaseChar] using h x.toAdd

/-! ## The criterion -/

/-- The odd part of `p_a` in Fourier form:
    `p_a(t) - p_a(-t) = Σ_ω 2i Im c_a(ω) e^{iωt}` (as complex numbers). The quadratic form is
    real by Hermiticity (`qform_isReal`), so `p_a(-t)` equals the conjugate of its own Fourier
    sum, `Σ_ω conj c_a(ω) e^{iωt}`, and `c - conj c = 2i Im c`. -/
private theorem pa_sub_pa_neg (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (a : Fin m) (t : ℝ) :
    ((pa C α E a t : ℝ) : ℂ) - ((pa C α E a (-t) : ℝ) : ℂ) =
      ∑ ω ∈ freqSet E, ((2 * (freqCoeff C α E a ω).im : ℝ) : ℂ) * I *
        Complex.exp (↑(ω * t) * I) := by
  have hre : ∀ s, ((pa C α E a s : ℝ) : ℂ) = qform (C.M a) (psi α E s) := fun s =>
    Complex.conj_eq_iff_re.mp (qform_isReal C a _)
  rw [hre, hre, ← qform_isReal C a (psi α E (-t)), qform_psi_eq_sum_freq,
    qform_psi_eq_sum_freq, map_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun ω _ => ?_
  rw [map_mul, ← Complex.exp_conj, map_mul, Complex.conj_ofReal, Complex.conj_I]
  have hphase : (↑(ω * -t) : ℂ) * -I = ↑(ω * t) * I := by push_cast; ring
  rw [hphase, ← sub_mul, Complex.sub_conj]

/-- **Weighted bounce-symmetry criterion.** For any real weights `w_a`, the observable
    `t ↦ Σ_a w_a p_a(t)` (the expectation of `Σ_a w_a Π_a`) is an even function of time iff
    `Σ_a w_a Im c_a(ω) = 0` at every frequency `ω`. Holds for every Hermitian coarse-graining,
    every amplitude vector `α` (not necessarily normalized) and every real spectrum `E`.
    Necessity uses `fourier_modes_independent`; at a non-Bohr frequency both sides are
    trivially `0`. -/
theorem weighted_pa_even_iff (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (w : Fin m → ℝ) :
    (∀ t, ∑ a, w a * pa C α E a (-t) = ∑ a, w a * pa C α E a t) ↔
      ∀ ω, ∑ a, w a * (freqCoeff C α E a ω).im = 0 := by
  have key : ∀ t, ((∑ a, w a * pa C α E a t : ℝ) : ℂ) -
      ((∑ a, w a * pa C α E a (-t) : ℝ) : ℂ) =
      ∑ ω ∈ freqSet E, ((2 * ∑ a, w a * (freqCoeff C α E a ω).im : ℝ) : ℂ) * I *
        Complex.exp (↑(ω * t) * I) := by
    intro t
    calc _ = ∑ a, (w a : ℂ) * (((pa C α E a t : ℝ) : ℂ) - ((pa C α E a (-t) : ℝ) : ℂ)) := by
          push_cast
          rw [← Finset.sum_sub_distrib]
          simp_rw [mul_sub]
      _ = ∑ a, ∑ ω ∈ freqSet E, (w a : ℂ) * (((2 * (freqCoeff C α E a ω).im : ℝ) : ℂ) * I *
            Complex.exp (↑(ω * t) * I)) := by
          simp_rw [pa_sub_pa_neg, Finset.mul_sum]
      _ = _ := by
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun ω _ => ?_
          push_cast
          rw [Finset.mul_sum, Finset.sum_mul, Finset.sum_mul]
          refine Finset.sum_congr rfl fun a _ => ?_
          ring
  constructor
  · intro heven ω
    by_cases hω : ω ∈ freqSet E
    · have hzero := fourier_modes_independent (freqSet E)
        (fun ω => ((2 * ∑ a, w a * (freqCoeff C α E a ω).im : ℝ) : ℂ) * I)
        (fun t => by rw [← key t, heven t, sub_self]) ω hω
      simp only [mul_eq_zero, Complex.I_ne_zero, or_false, Complex.ofReal_eq_zero,
        two_ne_zero, false_or] at hzero
      exact hzero
    · refine Finset.sum_eq_zero fun a _ => ?_
      have hc : freqCoeff C α E a ω = 0 := by
        refine Finset.sum_eq_zero fun p hp => ?_
        exact absurd (Finset.mem_image.mpr ⟨p, Finset.mem_univ _, (Finset.mem_filter.mp hp).2⟩)
          hω
      rw [hc, Complex.zero_im, mul_zero]
  · intro h t
    have hk := key t
    simp only [h, mul_zero, Complex.ofReal_zero, zero_mul, Finset.sum_const_zero] at hk
    exact_mod_cast (sub_eq_zero.mp hk).symm

/-- **Eq. (25) is necessary and sufficient for `p_a` to be even.** For every Hermitian
    coarse-graining `C`, macrostate `a`, amplitude vector `α` and real spectrum `E`:
    `p_a(-t) = p_a(t)` for all `t` iff `Im c_a(ω) = 0` for every `ω`. Quantifying over `a`
    gives the paper's form: every Born probability is even iff eq. (25) holds for all `ω, a`.
    This is the necessity direction that `TimeSymmetry.lean` left as documented physics. -/
theorem pa_even_iff_eq25 (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (a : Fin m) :
    (∀ t, pa C α E a (-t) = pa C α E a t) ↔ ∀ ω, (freqCoeff C α E a ω).im = 0 := by
  simpa [ite_mul] using weighted_pa_even_iff C α E (fun b => if b = a then 1 else 0)

/-- **Exact bounce-symmetry criterion for the entropy.** `S_QB(-t) = S_QB(t)` for all `t` iff
    `Σ_a log d_a · Im c_a(ω) = 0` for every `ω`: eq. (25) for the single operator
    `Σ_a log d_a Π_a`, not for each `Π_a` separately. `SQB_even_without_eq25` shows the two
    conditions differ. -/
theorem SQB_even_iff (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) :
    (∀ t, SQB C α E (-t) = SQB C α E t) ↔
      ∀ ω, ∑ a, Real.log (C.dim a) * (freqCoeff C α E a ω).im = 0 := by
  have h := weighted_pa_even_iff C α E (fun a => Real.log (C.dim a))
  simp only [SQB]
  simp_rw [mul_comm (pa C α E _ _) (Real.log _)]
  exact h

/-- **Eq. (25) for every macrostate makes the entropy even**: if `Im c_a(ω) = 0` for all
    `a, ω`, then `S_QB(-t) = S_QB(t)`. Sufficient, not necessary (`SQB_even_without_eq25`). -/
theorem SQB_even_of_eq25 (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (h : ∀ a ω, (freqCoeff C α E a ω).im = 0) (t : ℝ) :
    SQB C α E (-t) = SQB C α E t :=
  (SQB_even_iff C α E).mpr (fun ω => by simp [h]) t

/-- **The real gauge satisfies eq. (25)**: real amplitudes and a real-entry projector make
    every `c_a(ω)` real, since each summand is real. -/
theorem eq25_of_real_gauge (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ)
    (a : Fin m) (hα : ∀ i, (starRingEnd ℂ) (α i) = α i)
    (hM : ∀ i j, (starRingEnd ℂ) (C.M a i j) = C.M a i j) (ω : ℝ) :
    (freqCoeff C α E a ω).im = 0 := by
  rw [← Complex.conj_eq_iff_im]
  unfold freqCoeff
  rw [map_sum]
  refine Finset.sum_congr rfl fun p _ => ?_
  simp only [map_mul, hα, hM]

/-- The real-gauge results `pa_even` and `SQB_even` of `TimeSymmetry.lean`, re-derived
    through the Fourier criterion (same hypotheses). -/
example (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ)
    (hα : ∀ i, (starRingEnd ℂ) (α i) = α i)
    (hM : ∀ a i j, (starRingEnd ℂ) (C.M a i j) = C.M a i j) :
    (∀ a, pa C α E a (-t) = pa C α E a t) ∧ SQB C α E (-t) = SQB C α E t :=
  ⟨fun a => (pa_even_iff_eq25 C α E a).mpr (eq25_of_real_gauge C α E a hα (hM a)) t,
    SQB_even_of_eq25 C α E (fun a => eq25_of_real_gauge C α E a hα (hM a)) t⟩

/-! ## Control: eq. (25) is not necessary for an even `S_QB` -/

/-- A `D = 2` coarse-graining into the two macrostates spanned by `(|0⟩ + |1⟩)/√2` and
    `(|0⟩ - |1⟩)/√2`: `M 0 = ½ [[1, 1], [1, 1]]`, `M 1 = ½ [[1, -1], [-1, 1]]`, each of
    dimension `1`. The projectors are genuine rank-one orthogonal projectors
    (`plusMinus_rankOne`); the dimension field matches their rank. -/
noncomputable def plusMinusCoarsegraining : Coarsegraining 2 2 where
  M := ![!![1 / 2, 1 / 2; 1 / 2, 1 / 2], !![1 / 2, -1 / 2; -1 / 2, 1 / 2]]
  dim := fun _ => 1
  herm := by
    intro a i j
    fin_cases a <;> fin_cases i <;> fin_cases j <;> simp [map_ofNat]
  complete := by
    rw [Fin.sum_univ_two]
    ext i j
    fin_cases i <;> fin_cases j <;> simp <;> norm_num

/-- The two projectors of `plusMinusCoarsegraining` are the rank-one outer products
    `M a = |v_a⟩⟨v_a| / ⟨v_a|v_a⟩` with `v_0 = (1, 1)`, `v_1 = (1, -1)` (so `⟨v_a|v_a⟩ = 2`),
    and both are idempotent. This supplies the projector property that the `Coarsegraining`
    structure does not record. -/
theorem plusMinus_rankOne :
    (∀ i j, plusMinusCoarsegraining.M 0 i j =
        (1 / 2 : ℂ) * (![1, 1] i * (starRingEnd ℂ) (![1, 1] j))) ∧
    (∀ i j, plusMinusCoarsegraining.M 1 i j =
        (1 / 2 : ℂ) * (![1, -1] i * (starRingEnd ℂ) (![1, -1] j))) ∧
    (∀ a, plusMinusCoarsegraining.M a * plusMinusCoarsegraining.M a =
        plusMinusCoarsegraining.M a) := by
  refine ⟨fun i j => ?_, fun i j => ?_, fun a => ?_⟩
  · fin_cases i <;> fin_cases j <;> simp [plusMinusCoarsegraining]
  · fin_cases i <;> fin_cases j <;> simp [plusMinusCoarsegraining] <;> norm_num
  · ext i j
    fin_cases a <;> fin_cases i <;> fin_cases j <;>
      simp [plusMinusCoarsegraining, Matrix.mul_apply, Fin.sum_univ_two] <;> norm_num

/-- For `α = (1, i)` and `E = (0, 1)`, the Born probability of the `(|0⟩ + |1⟩)/√2`
    macrostate is `p_0(t) = 1 + sin t` (the state has `‖α‖² = 2`; normalized,
    `p_0 = (1 + sin t)/2`). It is not an even function of time. -/
theorem plusMinus_pa_zero (t : ℝ) :
    pa plusMinusCoarsegraining ![1, I] ![0, 1] 0 t = 1 + Real.sin t := by
  have h0 : psi ![1, I] ![0, 1] t 0 = 1 := by simp [psi]
  have h1 : psi ![1, I] ![0, 1] t 1 = ⟨Real.sin t, Real.cos t⟩ := by
    have : psi ![1, I] ![0, 1] t 1 = I * Complex.exp (↑(-t) * I) := by
      simp [psi]
    rw [this]
    apply Complex.ext
    · rw [Complex.mul_re, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im]
      simp
    · rw [Complex.mul_im, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im]
      simp
  simp only [pa, qform, Fin.sum_univ_two, h0, h1]
  simp [plusMinusCoarsegraining, Complex.mul_re, Complex.mul_im]
  nlinarith [Real.sin_sq_add_cos_sq t]

/-- **Eq. (25) is not necessary for an even entropy curve** (a concrete, degenerate witness).
    For `plusMinusCoarsegraining`, `α = (1, i)`, `E = (0, 1)`:
    `S_QB ≡ 0`, hence `S_QB` is even; `p_0` is not even; and eq. (25) fails at `a = 0`,
    `ω = -1`, where `Im c_0(-1) = 1/2` (computed directly from the definition, without the
    criterion). Degenerate: both macrostates have dimension `1`, so `log d_a = 0` and `S_QB`
    vanishes for every state of this coarse-graining. The witness separates eq. (25) from
    evenness of `S_QB`; it says nothing about non-constant entropy curves. -/
theorem SQB_even_without_eq25 :
    (∀ t, SQB plusMinusCoarsegraining ![1, I] ![0, 1] t = 0) ∧
    (∀ t, SQB plusMinusCoarsegraining ![1, I] ![0, 1] (-t) =
      SQB plusMinusCoarsegraining ![1, I] ![0, 1] t) ∧
    ¬ (∀ t, pa plusMinusCoarsegraining ![1, I] ![0, 1] 0 (-t) =
      pa plusMinusCoarsegraining ![1, I] ![0, 1] 0 t) ∧
    (freqCoeff plusMinusCoarsegraining ![1, I] ![0, 1] 0 (-1)).im = 1 / 2 := by
  have hzero : ∀ t, SQB plusMinusCoarsegraining ![1, I] ![0, 1] t = 0 := fun t => by
    simp [SQB, plusMinusCoarsegraining]
  refine ⟨hzero, fun t => by rw [hzero, hzero], fun h => ?_, ?_⟩
  · have h2 := h (π / 2)
    rw [plusMinus_pa_zero, plusMinus_pa_zero, Real.sin_neg, Real.sin_pi_div_two] at h2
    norm_num at h2
  · unfold freqCoeff
    rw [Finset.sum_filter, Fintype.sum_prod_type]
    simp [Fin.sum_univ_two, plusMinusCoarsegraining]
    norm_num

/-- Negative control, kernel-checked: the naive converse "an even `S_QB` forces eq. (25) for
    every macrostate" is **false** in general, refuted by `SQB_even_without_eq25`. -/
example : ¬ ∀ (C : Coarsegraining 2 2) (α : Fin 2 → ℂ) (E : Fin 2 → ℝ),
    (∀ t, SQB C α E (-t) = SQB C α E t) → ∀ a ω, (freqCoeff C α E a ω).im = 0 := by
  intro h
  have h1 := h _ _ _ SQB_even_without_eq25.2.1 0 (-1)
  rw [SQB_even_without_eq25.2.2.2] at h1
  norm_num at h1

/-- Cross-check of the two routes: the criterion `pa_even_iff_eq25`, fed the non-evenness of
    `p_0`, also reports that eq. (25) fails for `a = 0` at some frequency, in agreement with
    the direct computation `Im c_0(-1) = 1/2`. -/
example : ¬ ∀ ω, (freqCoeff plusMinusCoarsegraining ![1, I] ![0, 1] 0 ω).im = 0 :=
  fun h => SQB_even_without_eq25.2.2.1 ((pa_even_iff_eq25 _ _ _ 0).mpr h)

/-! ## Type checks -/

#check @freqCoeff_neg_eq_conj
#check @pa_eq_sum_freq
#check @fourier_modes_independent
#check @pa_even_iff_eq25
#check @SQB_even_iff
#check @SQB_even_without_eq25

end CyclicUniverse
end PhysProof

-- ============================================================
-- Sorry/axiom regression guards: every public declaration rests on propext,
-- Classical.choice and Quot.sound only.
namespace PhysProof
assert_no_sorry CyclicUniverse.freqCoeff_neg_eq_conj
assert_no_sorry CyclicUniverse.qform_psi_eq_sum_freq
assert_no_sorry CyclicUniverse.pa_eq_sum_freq
assert_no_sorry CyclicUniverse.fourier_modes_independent
assert_no_sorry CyclicUniverse.weighted_pa_even_iff
assert_no_sorry CyclicUniverse.pa_even_iff_eq25
assert_no_sorry CyclicUniverse.SQB_even_iff
assert_no_sorry CyclicUniverse.SQB_even_of_eq25
assert_no_sorry CyclicUniverse.eq25_of_real_gauge
assert_no_sorry CyclicUniverse.plusMinusCoarsegraining
assert_no_sorry CyclicUniverse.plusMinus_rankOne
assert_no_sorry CyclicUniverse.plusMinus_pa_zero
assert_no_sorry CyclicUniverse.SQB_even_without_eq25
assert_pure_kernel CyclicUniverse.freqSet
assert_pure_kernel CyclicUniverse.freqCoeff
assert_pure_kernel CyclicUniverse.freqCoeff_neg_eq_conj
assert_pure_kernel CyclicUniverse.qform_psi_eq_sum_freq
assert_pure_kernel CyclicUniverse.pa_eq_sum_freq
assert_pure_kernel CyclicUniverse.fourier_modes_independent
assert_pure_kernel CyclicUniverse.weighted_pa_even_iff
assert_pure_kernel CyclicUniverse.pa_even_iff_eq25
assert_pure_kernel CyclicUniverse.SQB_even_iff
assert_pure_kernel CyclicUniverse.SQB_even_of_eq25
assert_pure_kernel CyclicUniverse.eq25_of_real_gauge
assert_pure_kernel CyclicUniverse.plusMinusCoarsegraining
assert_pure_kernel CyclicUniverse.plusMinus_rankOne
assert_pure_kernel CyclicUniverse.plusMinus_pa_zero
assert_pure_kernel CyclicUniverse.SQB_even_without_eq25
end PhysProof
-- ============================================================
