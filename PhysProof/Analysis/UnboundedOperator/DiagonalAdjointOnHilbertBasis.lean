/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The adjoint and self-adjointness of the abstract diagonal operator (s607)

s606 (`DiagonalSpectrumOnHilbertBasis.lean`) computed the spectrum of the bounded
diagonal operator `mulLp c` / `diagOnBasis b c` as the closure of the symbol range.
This module adds the **adjoint** and the **self-adjointness criterion**:

* `mulLp_adjoint` — `(mulLp c)† = mulLp (star ∘ c)`: the Hilbert-space adjoint of a
  bounded multiplication operator multiplies by the *conjugate* symbol. The defining
  identity `⟪mulLp c x, y⟫ = ⟪x, mulLp (star c) y⟫` is the coordinatewise
  `inner_smul_left/right` collapse summed over the basis (`inner_eq_tsum`).
* `mulLp_isSelfAdjoint` / `diagOnBasis_isSelfAdjoint` — when the symbol `c` is
  **real-valued** (`star (c i) = c i`), the diagonal operator is self-adjoint. For
  `diagOnBasis` this is the s606 transport-by-isometry again: `IsSelfAdjoint.adjoint_conj`
  carries self-adjointness across the unitary `b.repr` (whose CLM adjoint is its
  inverse, `repr_toContinuousLinearMap_adjoint`).
* `diagOnBasis_spectrum_real` — the spectral hallmark: a real-symbol diagonal operator
  has *real spectrum* (`σ ⊆ ℝ ⊂ ℂ`), read straight off `diagOnBasis_spectrum`.

Charter Layer 1 (bounded-operator spectral theory). No axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VII.3 (multiplication
  operators; `Mφ` self-adjoint ⟺ `φ` real a.e.).
-/

/- @dashboard
id: diagonal_adjoint_hb
label: Diagonal adjoint + self-adjointness (DiagonalAdjointOnHilbertBasis)
phase: 1
difficulty: easy
blocks:
blockedBy: diagonal_spectrum_hb
desc: Proves mulLp_adjoint — the adjoint of a bounded multiplication operator multiplies by the conjugate symbol — and diagOnBasis_isSelfAdjoint: a real-valued symbol makes the abstract diagonal operator self-adjoint, carried across the unitary b.repr.
relevance: Supplies the self-adjointness half of the diagonal spectral picture: diagOnBasis_spectrum_real reads real spectrum straight off the s606 spectrum computation, the spectral hallmark of a self-adjoint operator. The transport lemma repr_toContinuousLinearMap_adjoint (adjoint of a HilbertBasis repr is its inverse) is the reusable unitary-conjugation lever, and diagOnBasis_isSelfAdjoint is what the diagonal PVM (s717) uses to make its spectral projections honest orthogonal projections.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalSpectrumOnHilbertBasis.lean, PhysProof/Analysis/UnboundedOperator/DiagonalPVMOnHilbertBasis.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# Adjoint and self-adjointness of the diagonal operator

`(mulLp c)† = mulLp (star ∘ c)`, so a real-valued symbol gives a self-adjoint
operator (`diagOnBasis_isSelfAdjoint`, transported across the unitary `b.repr`),
and its spectrum lies on the real line (`diagOnBasis_spectrum_real`). Built in
s607; sorry-free, no axioms.
-/
/- PLAIN
Every quantum operation has a mirror twin, called its adjoint, and only an operation that equals its own twin can play the role of a physical measurement. This file shows that for a **diagonal** operator — one that just rescales each independent axis by its own number — taking the mirror twin simply conjugates each number, so when all the numbers are real the operator is exactly its own twin, and every value it can ever yield lies on the real number line.
confidence: 84
breaks: the file works over infinitely many axes and transports the result across a change of basis, which the finite mirror picture omits
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="14" y="14" width="44" height="44" stroke="var(--text3)"/>
  <line x1="14" y1="14" x2="58" y2="58" stroke="var(--text3)" stroke-dasharray="2 3"/>
  <circle cx="21" cy="21" r="3" stroke="var(--green)"/>
  <circle cx="32" cy="32" r="3" stroke="var(--green)"/>
  <circle cx="43" cy="43" r="3" stroke="var(--green)"/>
  <circle cx="54" cy="54" r="3" stroke="var(--green)"/>
  <path d="M64 20 a6 6 0 1 1 -1 8" stroke="var(--amber)"/>
  <text x="58" y="40" font-size="8" fill="var(--amber)" stroke="none">z to z-bar</text>
  <text x="8" y="72" font-size="7" fill="var(--text3)" stroke="none">adjoint: same diagonal, weights conjugated</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalSpectrumOnHilbertBasis
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Util.AssertNoSorry

open scoped ComplexConjugate

namespace PhysProof

namespace UnboundedOperator

variable {ι : Type*} [Nonempty ι]

/-- Abbreviation: the `ℓ²` Hilbert sum over the constant `ℂ` family. -/
local notation "ℂℓ²" => lp (fun _ : ι => ℂ) 2

/-! ### The adjoint of the bounded multiplication operator -/

/-- **The adjoint of `mulLp c` multiplies by the conjugate symbol** —
`(mulLp c)† = mulLp (star ∘ c)`. Both `⟪mulLp c x, y⟫` and `⟪x, mulLp (star c) y⟫`
collapse coordinatewise to `∑' i, c i · ⟪xᵢ, yᵢ⟫` (`inner_smul_left/right`, `star_star`),
summed over the basis by `lp.inner_eq_tsum`. -/
theorem mulLp_adjoint (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) :
    (mulLp (E := fun _ : ι => ℂ) c M hM).adjoint
      = mulLp (E := fun _ : ι => ℂ) (fun i => star (c i)) M
          (fun i => by rw [norm_star]; exact hM i) := by
  symm
  rw [ContinuousLinearMap.eq_adjoint_iff]
  intro x y
  rw [lp.inner_eq_tsum, lp.inner_eq_tsum]
  refine tsum_congr (fun i => ?_)
  simp only [mulLp_apply, inner_smul_left, inner_smul_right, starRingEnd_apply, star_star]

/-- **A real-symbol multiplication operator is self-adjoint.** When `star (c i) = c i`
for every `i` (the symbol is real-valued), `(mulLp c)† = mulLp c`. -/
theorem mulLp_isSelfAdjoint (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M)
    (hreal : ∀ i, star (c i) = c i) : IsSelfAdjoint (mulLp (E := fun _ : ι => ℂ) c M hM) := by
  rw [ContinuousLinearMap.isSelfAdjoint_iff', mulLp_adjoint]
  apply ContinuousLinearMap.ext; intro x
  apply lp.ext; funext i
  simp only [mulLp_apply, hreal i]

/-! ### Transport to the abstract diagonal operator -/

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

omit [Nonempty ι] in
/-- **The adjoint of an isometric isomorphism's operator is its inverse.**
`(b.repr.toCLM)† = b.repr.symm.toCLM`: a `HilbertBasis.repr` is unitary, so its adjoint
is the inverse map. Proved from `inner_map_map` (the isometry preserves inner products). -/
theorem repr_toContinuousLinearMap_adjoint (b : HilbertBasis ι ℂ H) :
    (b.repr.toContinuousLinearEquiv : H →L[ℂ] ℂℓ²).adjoint
      = (b.repr.toContinuousLinearEquiv.symm : ℂℓ² →L[ℂ] H) := by
  symm
  rw [ContinuousLinearMap.eq_adjoint_iff]
  intro x y
  simp only [ContinuousLinearEquiv.coe_coe, LinearIsometryEquiv.coe_toContinuousLinearEquiv,
    LinearIsometryEquiv.coe_symm_toContinuousLinearEquiv]
  rw [← b.repr.inner_map_map (b.repr.symm x) y, LinearIsometryEquiv.apply_symm_apply]

/-- **A real-symbol abstract diagonal operator is self-adjoint.** Self-adjointness of
`mulLp c` is carried across the unitary `b.repr` by `IsSelfAdjoint.adjoint_conj` — the
same transport-by-isometry that moved the spectrum in s606. -/
theorem diagOnBasis_isSelfAdjoint (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) (hreal : ∀ i, star (c i) = c i) :
    IsSelfAdjoint (diagOnBasis b c M hM) := by
  have hconj : diagOnBasis b c M hM
      = (b.repr.toContinuousLinearEquiv : H →L[ℂ] ℂℓ²).adjoint
          ∘L (mulLp (E := fun _ : ι => ℂ) c M hM)
          ∘L (b.repr.toContinuousLinearEquiv : H →L[ℂ] ℂℓ²) := by
    rw [repr_toContinuousLinearMap_adjoint]
    apply ContinuousLinearMap.ext; intro x
    rw [diagOnBasis_apply]
    simp only [ContinuousLinearMap.comp_apply, ContinuousLinearEquiv.coe_coe,
      LinearIsometryEquiv.coe_toContinuousLinearEquiv,
      LinearIsometryEquiv.coe_symm_toContinuousLinearEquiv]
  rw [hconj]
  exact (mulLp_isSelfAdjoint c M hM hreal).adjoint_conj _

/-! ### The spectral hallmark: real symbol ⇒ real spectrum -/

omit [CompleteSpace H] in
/-- **A real-symbol diagonal operator has real spectrum** — `σ(diagOnBasis b c) ⊆ ℝ ⊂ ℂ`.
Read straight off `diagOnBasis_spectrum`: the spectrum is `closure (range c)`, and if
every `c i` is real the range lies in the closed real line, so its closure does too.
The spectral signature of self-adjointness (`diagOnBasis_isSelfAdjoint`). -/
theorem diagOnBasis_spectrum_real (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) (hreal : ∀ i, star (c i) = c i) :
    spectrum ℂ (diagOnBasis b c M hM) ⊆ {z : ℂ | z.im = 0} := by
  rw [diagOnBasis_spectrum]
  refine closure_minimal ?_ (isClosed_eq Complex.continuous_im continuous_const)
  rintro _ ⟨i, rfl⟩
  exact Complex.conj_eq_iff_im.mp (hreal i)

#check @mulLp_adjoint
#check @diagOnBasis_isSelfAdjoint

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s607): adjoint + self-adjointness are entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.mulLp_adjoint
assert_no_sorry UnboundedOperator.mulLp_isSelfAdjoint
assert_no_sorry UnboundedOperator.repr_toContinuousLinearMap_adjoint
assert_no_sorry UnboundedOperator.diagOnBasis_isSelfAdjoint
assert_no_sorry UnboundedOperator.diagOnBasis_spectrum_real
end PhysProof
-- ============================================================
