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

#check @essRange_ofReal_volume
#check @positionOperator
#check @positionOperator_spectrum

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s636): the position operator's spectrum `σ(Q) = ℝ` is sorry-free,
-- a concrete instantiation of the s635 unbounded spectral theorem. Axiom-clean
-- (`[propext, Classical.choice, Quot.sound]`, verified by `#print axioms`).
namespace PhysProof
assert_no_sorry UnboundedOperator.essRange_ofReal_volume
assert_no_sorry UnboundedOperator.positionOperator_spectrum
end PhysProof
-- ============================================================
