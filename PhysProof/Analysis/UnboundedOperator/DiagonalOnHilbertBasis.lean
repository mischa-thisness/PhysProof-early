/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The abstract diagonal operator on a Hilbert basis (s605)

The s588→s604 arc built a worked self-adjoint operator with a proved spectral gap on
the concrete space `ℓ²(ℕ, ℂ)`. This module lifts the *bounded* part of that picture to
the abstract setting it really lives in: a separable (indeed arbitrary-index) Hilbert
space `H` equipped with a `HilbertBasis ι ℂ H`.

Given a bounded scalar sequence `c : ι → ℂ` (`‖c i‖ ≤ M`), the **abstract diagonal
operator** `diagOnBasis b c M hM : H →L[ℂ] H` is the bounded operator that, read in the
basis coordinates `b.repr`, multiplies the `i`-th coordinate by `c i`:

    b.repr (diagOnBasis b c M hM x) i = c i * b.repr x i.

It is constructed by transporting the `lp`-level multiplication operator `mulLp`
(`BoundedMultiplication.lean`) across the isometric isomorphism `b.repr : H ≃ₗᵢ ℓ²(ι, ℂ)`:

    diagOnBasis b c M hM := b.repr.symm ∘ mulLp c M hM ∘ b.repr.

Because `b.repr` and its inverse are isometries, the operator norm bound `‖·‖ ≤ M`
transports verbatim. This is the coordinate-free shape a general bounded "diagonal"
operator takes — every bounded operator diagonal w.r.t. an orthonormal basis is the
basis-transport of a bounded `mulLp`, and conversely.

Charter Layer 1 (finish the unbounded-operator spectral theorem — bounded layer). No
axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VII.3 (multiplication
  operators; the basis-diagonalised form of a bounded normal operator).
* Conway, *A Course in Functional Analysis*, IX.2 (diagonalisable operators).
-/

/- @dashboard
id: diagonal_on_hb
label: Abstract diagonal operator (DiagonalOnHilbertBasis)
phase: 1
difficulty: easy
blocks:
blockedBy: bounded_multiplication
desc: Defines diagOnBasis b c M hM, the bounded operator on any Hilbert space with a HilbertBasis that multiplies the i-th basis coordinate by c i, built by transporting the ℓ²-level multiplication operator mulLp across the isometry b.repr; proves the coordinate formula diagOnBasis_repr_apply and the norm bound ‖diagOnBasis‖ ≤ M.
relevance: Base module of the s605–s609 coordinate-free diagonal chain — spectrum (s606), adjoint (s607), eigenstates (s608), spectral gap (s609), and the diagonal PVM (s717) all build on diagOnBasis. It lifts the concrete ℓ²(ℕ, ℂ) worked model of the s588–s604 arc to an arbitrary-index Hilbert basis, the shape every bounded diagonal operator takes. Key results: diagOnBasis_repr_apply, diagOnBasis_norm_le.
ref: PhysProof/Analysis/UnboundedOperator/BoundedMultiplication.lean, PhysProof/Analysis/UnboundedOperator/DiagonalSpectrumOnHilbertBasis.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Spectral theory (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theory | wiki
---
# Abstract diagonal operator on a Hilbert basis

`diagOnBasis b c M hM : H →L[ℂ] H` scales the `i`-th basis coordinate by `c i`,
constructed as `b.repr.symm ∘ mulLp c ∘ b.repr` with operator norm `≤ M`. This is
the coordinate-free bounded layer under the whole diagonal spectral arc (s605).
Sorry-free, no axioms; every declaration carries an assert_no_sorry guard.
-/
/- PLAIN
Think of processing a sound through an equalizer: split the signal into its component frequencies, turn each component up or down by that component's own factor, then recombine. This file defines exactly that machine — the **diagonal operator** — on any space that has an orthonormal 'frequency' basis, and proves the whole machine can never amplify a signal beyond the largest factor sitting on any single dial.
confidence: 87
breaks: the per-channel factors are complex numbers, so a dial can rotate phase as well as scale loudness
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="16" y="12" width="48" height="48" stroke="var(--text3)"/>
  <line x1="28" y1="12" x2="28" y2="60" stroke="var(--text3)" opacity="0.4"/>
  <line x1="40" y1="12" x2="40" y2="60" stroke="var(--text3)" opacity="0.4"/>
  <line x1="52" y1="12" x2="52" y2="60" stroke="var(--text3)" opacity="0.4"/>
  <line x1="16" y1="24" x2="64" y2="24" stroke="var(--text3)" opacity="0.4"/>
  <line x1="16" y1="36" x2="64" y2="36" stroke="var(--text3)" opacity="0.4"/>
  <line x1="16" y1="48" x2="64" y2="48" stroke="var(--text3)" opacity="0.4"/>
  <rect x="17" y="13" width="10" height="10" fill="var(--green)" opacity="0.75" stroke="none"/>
  <rect x="29" y="25" width="10" height="10" fill="var(--green)" opacity="0.75" stroke="none"/>
  <rect x="41" y="37" width="10" height="10" fill="var(--green)" opacity="0.75" stroke="none"/>
  <rect x="53" y="49" width="10" height="10" fill="var(--green)" opacity="0.75" stroke="none"/>
  <text x="10" y="72" font-size="7" fill="var(--text3)" stroke="none">all the action on the diagonal</text></svg>
-/


import Mathlib.Analysis.InnerProductSpace.l2Space
import PhysProof.Analysis.UnboundedOperator.BoundedMultiplication
import Mathlib.Util.AssertNoSorry

open scoped ENNReal

namespace PhysProof

namespace UnboundedOperator

variable {ι : Type*} [Nonempty ι] {H : Type*} [NormedAddCommGroup H]
  [InnerProductSpace ℂ H]

/-- **The abstract diagonal operator on a Hilbert basis.**
Transport of the bounded multiplication operator `mulLp` across the isometric
isomorphism `b.repr : H ≃ₗᵢ ℓ²(ι, ℂ)`. In basis coordinates it scales coordinate `i`
by `c i` (see `diagOnBasis_repr_apply`); its operator norm is `≤ M`
(see `diagOnBasis_norm_le`). -/
noncomputable def diagOnBasis (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) : H →L[ℂ] H :=
  b.repr.symm.toContinuousLinearEquiv.toContinuousLinearMap.comp
    ((mulLp (E := fun _ : ι => ℂ) c M hM).comp
      b.repr.toContinuousLinearEquiv.toContinuousLinearMap)

/-- Unfolding lemma: applying `diagOnBasis` is `repr.symm ∘ mulLp ∘ repr`. -/
lemma diagOnBasis_apply (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) (x : H) :
    diagOnBasis b c M hM x
      = b.repr.symm (mulLp (E := fun _ : ι => ℂ) c M hM (b.repr x)) := rfl

/-- **`diagOnBasis` is diagonal in the basis.** Read through `b.repr`, the operator
multiplies the `i`-th coordinate by `c i`. This is the content that makes `diagOnBasis`
genuinely a *diagonal* operator rather than an opaque bounded map. -/
@[simp] lemma diagOnBasis_repr_apply (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) (x : H) (i : ι) :
    (b.repr (diagOnBasis b c M hM x) : ∀ _ : ι, ℂ) i = c i * (b.repr x : ∀ _ : ι, ℂ) i := by
  rw [diagOnBasis_apply, LinearIsometryEquiv.apply_symm_apply, mulLp_apply, smul_eq_mul]

/-- **The abstract diagonal operator is bounded by the sequence bound `M`.**
Transports `mulLp_norm_le` across the isometry `b.repr`. -/
lemma diagOnBasis_norm_le (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) : ‖diagOnBasis b c M hM‖ ≤ M := by
  have hM0 : 0 ≤ M := le_trans (norm_nonneg _) (hM (Classical.arbitrary ι))
  refine ContinuousLinearMap.opNorm_le_bound _ hM0 (fun x => ?_)
  rw [diagOnBasis_apply, LinearIsometryEquiv.norm_map]
  calc ‖mulLp (E := fun _ : ι => ℂ) c M hM (b.repr x)‖
      ≤ ‖mulLp (E := fun _ : ι => ℂ) c M hM‖ * ‖b.repr x‖ :=
        (mulLp (E := fun _ : ι => ℂ) c M hM).le_opNorm _
    _ ≤ M * ‖b.repr x‖ :=
        mul_le_mul_of_nonneg_right (mulLp_norm_le c M hM) (norm_nonneg _)
    _ = M * ‖x‖ := by rw [LinearIsometryEquiv.norm_map]

/-- The zero sequence gives the zero operator (diagonal scaling by `0`). -/
lemma diagOnBasis_repr_apply_zero (b : HilbertBasis ι ℂ H) (x : H) (i : ι) :
    (b.repr (diagOnBasis b (fun _ => 0) 0 (fun _ => by simp) x) : ∀ _ : ι, ℂ) i = 0 := by
  rw [diagOnBasis_repr_apply]; ring

-- Inline tests (CLAUDE.md §Test inline): signatures + a concrete bounded instance.
#check @diagOnBasis
#check @diagOnBasis_norm_le

/-- Concrete instantiation: the constant sequence `1` (bound `M = 1`) yields an
operator of norm `≤ 1` on any Hilbert basis — exercising `diagOnBasis_norm_le`. -/
example (b : HilbertBasis ι ℂ H) :
    ‖diagOnBasis b (fun _ => (1 : ℂ)) 1 (fun _ => by norm_num)‖ ≤ 1 :=
  diagOnBasis_norm_le b _ 1 _

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s605): the abstract diagonal operator is entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.diagOnBasis
assert_no_sorry UnboundedOperator.diagOnBasis_apply
assert_no_sorry UnboundedOperator.diagOnBasis_repr_apply
assert_no_sorry UnboundedOperator.diagOnBasis_norm_le
assert_no_sorry UnboundedOperator.diagOnBasis_repr_apply_zero
end PhysProof
-- ============================================================
