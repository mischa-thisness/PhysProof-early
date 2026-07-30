/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The bounded multiplication operator on `lp E 2` (s605)

`DiagonalOperatorSpectrum.lean` (s601) built `mulℓ2`: multiplication of an
`ℓ²(ℕ, ℂ)` vector by a *bounded scalar sequence* is a bounded operator. That is the
constant-family case `E = fun _ : ℕ => ℂ` of a general fact, which this module
isolates as reusable infrastructure: for *any* family `E : ι → Type` of normed
`ℂ`-spaces, the **sector-scaling** operator

    (mulLp c x) i = c i • x i                       (c : ι → ℂ bounded by M)

on the Hilbert sum `lp E 2` is a `ContinuousLinearMap` with operator norm `≤ M`.

This is the form a general bounded "diagonal" operator on a Hilbert sum takes — the
abstraction underlying both the s588→s604 `ℓ²(ℕ)` arc (`E = fun _ => ℂ`) and the
eventual bosonic Fock number operator (`E i` = the `i`-particle sector, currently
blocked on the sorry'd `Sym[ℂ]^n` sector norms). It depends only on Mathlib's `lp`
machinery — no PhysProof imports — so the diagonal-operator development can later be
refactored to instantiate it.

Charter Layer 1. No axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VII.3 (multiplication
  operators are bounded with `‖M_f‖ = ‖f‖_∞`).
-/

/- @dashboard
id: bounded_multiplication
label: Bounded multiplication on Hilbert sums (BoundedMultiplication)
phase: 1
difficulty: easy
blocks:
blockedBy:
desc: Defines mulLp — sector-wise multiplication of an lp E 2 vector by a scalar sequence bounded by M — as a ContinuousLinearMap with operator norm ≤ M, for any family E of normed ℂ-spaces. Includes the membership lemma mulLp_memℓp and the norm bound mulLp_norm_le.
relevance: Isolated in s605 as the reusable abstraction under the diagonal-operator spectral arc: the ℓ²(ℕ) diagonal operator mulℓ2 (s601) is the constant-family case E = fun _ => ℂ, and the eventual bosonic Fock number operator is the sector-family case. Depends only on Mathlib lp machinery, no PhysProof imports — the entry brick of the charter Layer 1 multiplication-operator road that culminates in the unbounded spectral theorem σ(M_φ) = essRange φ.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean, PhysProof/Analysis/UnboundedOperator/DiagonalOnHilbertBasis.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# Bounded multiplication on Hilbert sums

`mulLp c M hM` scales the `i`-th sector of an `lp E 2` vector by `c i`, packaged
via `LinearMap.mkContinuous` with operator norm `≤ M` — the general form of a
bounded diagonal operator on a Hilbert sum (Reed-Simon I, VII.3). Sorry-free,
no axioms; every declaration is guarded by `assert_no_sorry`.
-/
/- PLAIN
A **mixing desk** with one volume slider per channel: if no slider is set above M, then pushing a whole multi-channel recording through the desk never boosts its overall loudness by more than a factor of M - and this holds no matter what kind of audio lives on each channel.
confidence: 85
breaks: the sliders are complex numbers that rotate phase as well as scale, and loudness is the square-summed l2 norm rather than perceived volume
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="60" x2="72" y2="60" stroke="var(--text3)"/>
  <rect x="14" y="40" width="5" height="20" fill="var(--text2)" stroke="none" opacity="0.7"/>
  <rect x="24" y="32" width="5" height="28" fill="var(--text2)" stroke="none" opacity="0.7"/>
  <rect x="34" y="46" width="5" height="14" fill="var(--text2)" stroke="none" opacity="0.7"/>
  <rect x="44" y="36" width="5" height="24" fill="var(--text2)" stroke="none" opacity="0.7"/>
  <rect x="54" y="50" width="5" height="10" fill="var(--text2)" stroke="none" opacity="0.7"/>
  <rect x="64" y="42" width="5" height="18" fill="var(--text2)" stroke="none" opacity="0.7"/>
  <circle cx="16" cy="30" r="2" fill="var(--green)" stroke="none"/><circle cx="26" cy="24" r="2" fill="var(--green)" stroke="none"/>
  <circle cx="36" cy="34" r="2" fill="var(--green)" stroke="none"/><circle cx="46" cy="28" r="2" fill="var(--green)" stroke="none"/>
  <circle cx="56" cy="36" r="2" fill="var(--green)" stroke="none"/><circle cx="66" cy="32" r="2" fill="var(--green)" stroke="none"/>
  <line x1="10" y1="20" x2="72" y2="20" stroke="var(--amber)" stroke-dasharray="4 3"/>
  <text x="12" y="14" font-size="7" fill="var(--amber)" stroke="none">weights stay under one roof</text>
  <text x="12" y="74" font-size="7" fill="var(--text3)" stroke="none">each term scaled in place</text></svg>
-/


import Mathlib.Analysis.Normed.Lp.lpSpace
import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Analysis.Normed.Operator.Basic
import Mathlib.Util.AssertNoSorry

open scoped ENNReal

namespace PhysProof

namespace UnboundedOperator

variable {ι : Type*} {E : ι → Type*} [∀ i, NormedAddCommGroup (E i)]
  [∀ i, NormedSpace ℂ (E i)] [Nonempty ι]

/-- Pointwise scaling of an `lp E 2` vector by a scalar sequence bounded by `M`
keeps it in `lp E 2` — each sector `x i` is scaled by `c i`, and the result is
dominated by the *uniform* scaling `(M : ℂ) • x`. -/
lemma mulLp_memℓp (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) (x : lp E 2) :
    Memℓp (fun i => c i • (x : ∀ i, E i) i) 2 := by
  have hM0 : 0 ≤ M := le_trans (norm_nonneg _) (hM (Classical.arbitrary ι))
  refine Memℓp.mono' (g := fun i => (M : ℂ) • (x : ∀ i, E i) i) ?_ ?_
  · have h : (fun i => (M : ℂ) • (x : ∀ i, E i) i) = (M : ℂ) • (x : ∀ i, E i) := rfl
    rw [h]; exact (lp.memℓp x).const_smul (M : ℂ)
  · intro i
    rw [norm_smul, norm_smul]
    refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hM0]
    exact hM i

/-- **Multiplication by a bounded scalar sequence is a bounded operator on `lp E 2`.**
For a family `E` of normed `ℂ`-spaces, the sector-scaling map `(mulLp c x) i = c i • x i`
is a `ContinuousLinearMap` of operator norm `≤ M` when `‖c i‖ ≤ M`. Generalizes `mulℓ2`
(the case `E = fun _ : ℕ => ℂ`, where `•` is `*`) off `ℓ²(ℕ, ℂ)` to any normed family. -/
noncomputable def mulLp (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) : lp E 2 →L[ℂ] lp E 2 :=
  LinearMap.mkContinuous
    { toFun := fun x => ⟨fun i => c i • (x : ∀ i, E i) i, mulLp_memℓp c M hM x⟩
      map_add' := fun x y => by
        apply lp.ext; funext i
        simp only [lp.coeFn_add, Pi.add_apply, smul_add]
      map_smul' := fun a x => by
        apply lp.ext; funext i
        simp only [lp.coeFn_smul, Pi.smul_apply, RingHom.id_apply]
        exact smul_comm (c i) a ((x : ∀ i, E i) i) }
    M (by
      have hM0 : 0 ≤ M := le_trans (norm_nonneg _) (hM (Classical.arbitrary ι))
      intro x
      calc ‖(⟨fun i => c i • (x : ∀ i, E i) i, mulLp_memℓp c M hM x⟩ : lp E 2)‖
          ≤ ‖(M : ℂ) • x‖ := by
            apply lp.norm_mono (by norm_num : (2 : ℝ≥0∞) ≠ 0)
            intro i
            rw [lp.coeFn_smul, Pi.smul_apply]
            change ‖c i • (x : ∀ i, E i) i‖ ≤ ‖(M : ℂ) • (x : ∀ i, E i) i‖
            rw [norm_smul, norm_smul]
            refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
            rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hM0]
            exact hM i
        _ = M * ‖x‖ := by
            rw [lp.norm_const_smul (by norm_num : (2 : ℝ≥0∞) ≠ 0), Complex.norm_real,
              Real.norm_eq_abs, abs_of_nonneg hM0])

@[simp] lemma mulLp_apply (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) (x : lp E 2) (i : ι) :
    ((mulLp c M hM x) : ∀ i, E i) i = c i • (x : ∀ i, E i) i := rfl

/-- The operator norm of `mulLp c M hM` is bounded by the sequence bound `M`.
Direct consequence of the `LinearMap.mkContinuous` packaging — the same bound that
witnesses continuity caps the operator norm. -/
lemma mulLp_norm_le (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) :
    ‖mulLp (E := E) c M hM‖ ≤ M := by
  have hM0 : 0 ≤ M := le_trans (norm_nonneg _) (hM (Classical.arbitrary ι))
  exact LinearMap.mkContinuous_norm_le _ hM0 _

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s605): the abstract bounded multiplication operator is
-- entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.mulLp_memℓp
assert_no_sorry UnboundedOperator.mulLp
assert_no_sorry UnboundedOperator.mulLp_norm_le
end PhysProof
-- ============================================================
