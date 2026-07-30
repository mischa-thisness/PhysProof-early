/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The position operator and its spectrum: `σ(Q) = ℝ` (s636)

The textbook payoff of the unbounded spectral theorem `σ(M_φ) = essRange φ`
(`UnboundedMultiplicationSpectrum.lean`, s635): the **position operator** of quantum mechanics.

On `L²(ℝ, dx)` the position observable is `(Q ψ)(x) = x · ψ(x)` — multiplication by the coordinate,
i.e. the maximal multiplication operator `M_φ` with the real-embedding symbol `φ(x) = (x : ℂ)`.
Since
the symbol takes *every* real value, on a positive-measure set near each, its essential range is the
whole real axis, and so:

    σ(Q) = essRange (x ↦ (x:ℂ))  =  { z : ℂ | z.im = 0 }  =  ℝ.

The position operator has **purely continuous spectrum equal to all of ℝ** — no eigenvectors (under
Lebesgue measure every level set `{x | x = λ}` is null, so the point spectrum is empty; spectrum
membership is witnessed by approximate eigenvectors, the `essRange` mechanism). The spectrum being
real is consistent with `Q` being self-adjoint (real symbol, `unbdMulOp_isSelfAdjoint`); here it is
computed *exactly*, not merely bounded into ℝ.

The whole result is a direct instantiation of `unbdMulUO_spectrum` at `φ = Complex.ofReal`,
`μ = volume` (Lebesgue, σ-finite), plus `essRange Complex.ofReal volume = {z | z.im = 0}`.

Charter Layer 1 — the unbounded spectral theorem, made concrete on the canonical observable.
No axiom, target no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3 (multiplication operators);
  the position operator `Q` is the model unbounded self-adjoint operator with `σ(Q) = ℝ`.
-/

/- @dashboard
id: position_operator_spectrum
label: Position operator spectrum (PositionOperatorSpectrum)
phase: 1
difficulty: medium
blocks:
blockedBy: unbounded_multiplication_spectrum
desc: The position operator Q on L²(ℝ) — multiplication by the coordinate — with its spectrum computed exactly: σ(Q) = ℝ, purely continuous, empty point spectrum, self-adjoint and closed. Includes the general lemma unbdMulUO_pointSpectrum_subset (eigenvalues of a multiplication operator are atoms of the symbol's distribution).
relevance: The first concrete payoff of the s635 unbounded spectral theorem σ(M_φ) = essRange φ: instantiated at the real-embedding symbol under Lebesgue measure, essRange_ofReal_volume gives the whole real axis. Base of the arc — momentum (s646) transports from it by Fourier conjugation, and the mass-gap toy model (s637) reuses its point-spectrum lemma. The empty point spectrum is the rigorous form of "no position eigenstates in L²": the physicist's |x⟩ ket lives in the continuous spectrum, witnessed by approximate eigenvectors only.
ref: PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSpectrum.lean, PhysProof/Analysis/UnboundedOperator/MomentumOperatorSpectrum.lean, PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
  - Spectrum — functional analysis (Wikipedia) | https://en.wikipedia.org/wiki/Spectrum_(functional_analysis) | wiki
---
# The position operator: σ(Q) = ℝ

The canonical unbounded self-adjoint observable of quantum mechanics, machine-checked:
Q is the maximal multiplication operator at the coordinate symbol, its essential range is
exactly the real axis, and its spectrum decomposes as pure continuous spectrum with no
eigenvectors (every Lebesgue level set is null). Sorry-free and axiom-clean (propext,
Classical.choice, Quot.sound only, verified by #print axioms). Charter Layer 1: the
unbounded spectral theorem made concrete.
-/
/- PLAIN
A particle's position detector can in principle read out any real number, but no physical finite-energy wave is concentrated at a single exact point: you can sharpen a wave packet toward a point forever without ever arriving. This file machine-checks both halves for the **position operator** — its spectrum is the whole real line, and its set of exact eigenstates is empty.
confidence: 84
breaks: the measure-zero level-set mechanism doing the real work stays offstage, and detector readings gloss spectrum membership
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="40" x2="72" y2="40" stroke="var(--green)" stroke-width="2.6"/>
  <path d="M12 37 L8 40 L12 43" stroke="var(--green)"/>
  <path d="M68 37 L72 40 L68 43" stroke="var(--green)"/>
  <line x1="44" y1="40" x2="44" y2="20" stroke="var(--amber)" stroke-width="2"/>
  <circle cx="44" cy="18" r="2.4" stroke="var(--amber)"/>
  <text x="50" y="24" font-size="7" fill="var(--amber)" stroke="none">here?</text>
  <path d="M30 52 q4 8 14 8" stroke="var(--text3)" stroke-dasharray="2 2"/>
  <text x="14" y="66" font-size="7" fill="var(--text3)" stroke="none">no exact-position state exists,</text>
  <text x="14" y="75" font-size="7" fill="var(--text3)" stroke="none">yet every position is in the spectrum</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.UnboundedMultiplicationSpectrum
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic

open MeasureTheory Complex Set

namespace PhysProof

namespace UnboundedOperator

/-! ### The essential range of the coordinate symbol -/

/-- **`essRange (x ↦ (x:ℂ)) = ℝ`** under Lebesgue measure. The essential range of the real-embedding
symbol is exactly the real axis `{z | z.im = 0}`:

* a non-real `z` (`z.im ≠ 0`) is excluded — the near-level-set `{x | dist (x:ℂ) z < |z.im|}` is
  *empty* (`‖(x:ℂ) − z‖ ≥ |z.im|` always), so it has measure `0`;
* every real `z` (`z.im = 0`) is included — `{x | dist (x:ℂ) z < ε}` is the interval
  `(z.re − ε, z.re + ε)` of length `2ε > 0`. -/
theorem essRange_ofReal_volume :
    essRange (Complex.ofReal) (volume : Measure ℝ) = {z : ℂ | z.im = 0} := by
  ext z
  simp only [Set.mem_setOf_eq]
  constructor
  · -- `z ∈ essRange ⟹ z.im = 0`, contrapositive: a non-real `z` has an empty near-level-set.
    intro hz
    by_contra him
    have hε : (0 : ℝ) < |z.im| := abs_pos.mpr him
    have hempty : {x : ℝ | dist (Complex.ofReal x) z < |z.im|} = (∅ : Set ℝ) := by
      ext x
      simp only [Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false, not_lt]
      rw [Complex.dist_eq]
      calc |z.im| = |((Complex.ofReal x) - z).im| := by
              rw [Complex.sub_im, Complex.ofReal_im, zero_sub, abs_neg]
        _ ≤ ‖(Complex.ofReal x) - z‖ := abs_im_le_norm _
    exact hz |z.im| hε (by rw [hempty, measure_empty])
  · -- `z.im = 0 ⟹ z ∈ essRange`: each near-level-set is a positive-length interval.
    intro hz ε hε
    have hset : {x : ℝ | dist (Complex.ofReal x) z < ε} = Set.Ioo (z.re - ε) (z.re + ε) := by
      ext x
      have hsub : (Complex.ofReal x) - z = Complex.ofReal (x - z.re) := by
        apply Complex.ext <;> simp [hz]
      simp only [Set.mem_setOf_eq, Set.mem_Ioo]
      rw [Complex.dist_eq, hsub, Complex.norm_real, Real.norm_eq_abs, abs_lt]
      constructor
      · rintro ⟨h1, h2⟩; exact ⟨by linarith, by linarith⟩
      · rintro ⟨h1, h2⟩; exact ⟨by linarith, by linarith⟩
    rw [hset, Real.volume_Ioo]
    simp only [ne_eq, ENNReal.ofReal_eq_zero, not_le]
    linarith

/-! ### The position operator -/

/-- **The position operator `Q` on `L²(ℝ)`** — multiplication by the coordinate `x ↦ (x:ℂ)`, the
canonical unbounded self-adjoint observable of quantum mechanics, as an `UnboundedOperator`.
The maximal multiplication operator `M_φ` at the real-embedding symbol `φ = Complex.ofReal`. -/
noncomputable def positionOperator : UnboundedOperator (Lp ℂ 2 (volume : Measure ℝ)) :=
  unbdMulUO (μ := (volume : Measure ℝ)) Complex.measurable_ofReal

/-- **The spectrum of the position operator is the whole real line** — `σ(Q) = {z | z.im = 0}`.
The direct instantiation of `unbdMulUO_spectrum` (`σ(M_φ) = essRange φ`) at the coordinate symbol
under Lebesgue measure (σ-finite), combined with `essRange_ofReal_volume`. The position operator's
spectrum is *exactly* ℝ — continuous, with empty point spectrum (no eigenvectors under a non-atomic
measure). The canonical textbook fact, machine-checked. -/
theorem positionOperator_spectrum :
    positionOperator.spectrum = {z : ℂ | z.im = 0} := by
  rw [positionOperator, unbdMulUO_spectrum, essRange_ofReal_volume]

/-! ### No eigenvectors — the point spectrum -/

/-- **Eigenvalues of `M_φ` are atoms of the symbol's distribution.** Any point eigenvalue `z` forces
its level set `{x | φ x = z}` to have positive measure: an eigenvector vanishes a.e. off `{φ = z}`
(there `φ − z ≠ 0`), so a *nonzero* eigenvector cannot exist when that set is null. (The ⊇ converse
needs σ-finiteness; this ⊆ half is what the no-eigenvector result below uses.) -/
theorem unbdMulUO_pointSpectrum_subset {α : Type*} [MeasurableSpace α] {μ : Measure α}
    {φ : α → ℂ} (hφ : Measurable φ) :
    (unbdMulUO (μ := μ) hφ).pointSpectrum ⊆ {z : ℂ | μ {x | φ x = z} ≠ 0} := by
  intro z hz
  obtain ⟨x, hx0, hshift⟩ := hz
  simp only [Set.mem_setOf_eq]
  intro hnull
  apply hx0
  have hxae : ((x : Lp ℂ 2 μ) : α → ℂ) =ᵐ[μ] 0 := by
    have hsh := unbdMulUO_shiftByScalar_coeFn hφ z x
    rw [hshift] at hsh
    have hz_ne : ∀ᵐ a ∂μ, φ a - z ≠ 0 := by
      rw [ae_iff]; simp only [not_not, sub_eq_zero]; exact hnull
    filter_upwards [hsh, Lp.coeFn_zero ℂ 2 μ, hz_ne] with a hsa h0a hne
    rw [h0a] at hsa
    rcases mul_eq_zero.mp hsa.symm with h | h
    · exact absurd h hne
    · simpa using h
  exact Subtype.ext ((Lp.eq_zero_iff_ae_eq_zero).mpr hxae)

/-- **The position operator has no eigenvectors** — `pointSpectrum Q = ∅`. Every level set
`{x | (x:ℂ) = z}` is a null singleton (real `z`) or empty (non-real `z`) under Lebesgue measure, so
by `unbdMulUO_pointSpectrum_subset` no `z` is an eigenvalue. The rigorous form of "there are no
eigenstates of position in `L²`": the physicist's `|x⟩` is a distribution, not an `L²` vector — the
continuum spectrum `σ(Q) = ℝ` is witnessed by approximate, never exact, eigenvectors. -/
theorem positionOperator_pointSpectrum_empty :
    positionOperator.pointSpectrum = ∅ := by
  rw [Set.eq_empty_iff_forall_notMem]
  intro z hz
  have hmem := unbdMulUO_pointSpectrum_subset Complex.measurable_ofReal hz
  simp only [Set.mem_setOf_eq] at hmem
  apply hmem
  by_cases hzim : z.im = 0
  · have hset : {x : ℝ | (Complex.ofReal x) = z} = {z.re} := by
      ext x
      simp only [Set.mem_setOf_eq, Set.mem_singleton_iff]
      constructor
      · intro h; rw [← h]; simp
      · intro h; rw [h]; apply Complex.ext <;> simp [hzim]
    rw [hset, Real.volume_singleton]
  · have hset : {x : ℝ | (Complex.ofReal x) = z} = (∅ : Set ℝ) := by
      ext x
      simp only [Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false]
      intro h; apply hzim; rw [← h]; simp
    rw [hset, measure_empty]

/-- **The position operator is closed.** `Q` has a real symbol, hence is self-adjoint, hence closed
(`unbdMulUO_isClosed`). Closedness is the hypothesis the spectral decomposition needs. -/
theorem positionOperator_isClosed : positionOperator.IsClosed :=
  unbdMulUO_isClosed Complex.measurable_ofReal (Filter.Eventually.of_forall (fun x => by simp))

/-! ### Self-adjointness and the purely-continuous spectrum -/

/-- **The position operator is self-adjoint** in the in-house
`PhysProof.UnboundedOperator.IsSelfAdjoint` sense. The coordinate symbol `φ = Complex.ofReal` is
real (`conj (x:ℂ) = (x:ℂ)` everywhere), so `unbdMulUO_isSelfAdjoint` applies. `Q = Q†`: the
canonical unbounded self-adjoint observable. -/
theorem positionOperator_isSelfAdjoint : positionOperator.IsSelfAdjoint :=
  unbdMulUO_isSelfAdjoint Complex.measurable_ofReal
    (Filter.Eventually.of_forall (fun x => by simp))

/-- **The position operator has purely continuous spectrum, equal to all of ℝ** —
`σ_c(Q) = {z | z.im = 0}`. The spectrum decomposes (`spectrum_eq_union`, on the closed `Q`) as
`σ = σₚ ∪ σ_c ∪ σ_r`; the point spectrum is empty (`positionOperator_pointSpectrum_empty`, no
eigenvectors under Lebesgue measure) and the residual spectrum is empty
(`residualSpectrum_empty_of_isSelfAdjoint`, `Q` self-adjoint), so the *entire* spectrum
`σ(Q) = ℝ` (`positionOperator_spectrum`) is continuous. This is the precise sense of "the position
operator has continuous spectrum": every real number is a spectral value, witnessed by approximate
(never exact) eigenvectors — the physicist's `|x⟩` lives in the continuous spectrum, not the point
spectrum. -/
theorem positionOperator_continuousSpectrum :
    positionOperator.continuousSpectrum = {z : ℂ | z.im = 0} := by
  have hres : positionOperator.residualSpectrum = ∅ :=
    residualSpectrum_empty_of_isSelfAdjoint positionOperator_isSelfAdjoint
  have hunion := spectrum_eq_union (T := positionOperator) positionOperator_isClosed
  rw [positionOperator_pointSpectrum_empty, hres, positionOperator_spectrum] at hunion
  simp only [Set.union_empty, Set.empty_union] at hunion
  exact hunion.symm

#check @essRange_ofReal_volume
#check @positionOperator
#check @positionOperator_spectrum
#check @unbdMulUO_pointSpectrum_subset
#check @positionOperator_pointSpectrum_empty
#check @positionOperator_isClosed
#check @positionOperator_isSelfAdjoint
#check @positionOperator_continuousSpectrum

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s636): the position operator's spectrum `σ(Q) = ℝ` is sorry-free,
-- a concrete instantiation of the s635 unbounded spectral theorem. Axiom-clean
-- (`[propext, Classical.choice, Quot.sound]`, verified by `#print axioms`).
namespace PhysProof
assert_no_sorry UnboundedOperator.essRange_ofReal_volume
assert_no_sorry UnboundedOperator.positionOperator_spectrum
assert_no_sorry UnboundedOperator.unbdMulUO_pointSpectrum_subset
assert_no_sorry UnboundedOperator.positionOperator_pointSpectrum_empty
assert_no_sorry UnboundedOperator.positionOperator_isClosed
assert_no_sorry UnboundedOperator.positionOperator_isSelfAdjoint
assert_no_sorry UnboundedOperator.positionOperator_continuousSpectrum
end PhysProof
-- ============================================================
