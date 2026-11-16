import PhysProof.Physics.QFT.Constructive.WilsonTransferL2Real
import PhysProof.Physics.QFT.Constructive.WilsonTransferL2Compact
import PhysProof.Analysis.JentzschSimplicity
import PhysProof.Util.AssertPureKernel

/-!
# One positive ground state for the Wilson link-reflection Gram operator

Session 1061 landed three independent pieces in parallel: `WilsonTransferL2Real` builds the
raw Wilson glued-kernel operator on real `L²(halfMeasure N ν)` and proves it self-adjoint,
positive and positivity-improving; `ContinuousKernelCompact` with its bridge
`WilsonTransferL2Compact` proves the integral operator of a continuous kernel on a compact space
compact, and builds the same Wilson operator a second time (`realKernelOperator`); and
`JentzschSimplicity` derives, for a compact self-adjoint positive positivity-improving operator,
a simple top eigenvalue `‖T‖` with an almost-everywhere positive eigenvector and a strict gap to
every other eigenvalue (`perronFrobenius_gap_of_positivityImproving`).

This module joins them. `realTransfer_eq_realKernelOperator` shows the two constructions are
the same operator (both act by `f ↦ ∫ kernel ν β X Y * f Y`), so compactness transfers, and
`wilsonGram_groundState` instantiates Jentzsch's theorem.

## What is proved

For every `N`, every reflection direction `ν : Fin 4` and every coupling `β ≥ 0`, the real
link-reflection Gram operator `T = realTransfer ν hβ` of the side-four four-dimensional torus has
a unit eigenvector `v₀` with `T v₀ = ‖T‖ • v₀` that is strictly positive almost everywhere, the
`‖T‖`-eigenspace is the line through `v₀`, and every eigenvalue of a unit eigenvector orthogonal
to `v₀` is strictly below `‖T‖`. All declarations are pure kernel.

## What is not proved

* This is the link-reflection (Osterwalder–Seiler) Gram operator of the raw Wilson weight on one
  finite volume. It is not `Constructive.transferMatrix`, not a slice-to-slice transfer operator
  and not `exp (-H)` for any Hamiltonian; no spectral gap of Yang–Mills theory follows.
* "Strict gap" means each other eigenvalue is strictly smaller than `‖T‖`. No bound on the size of
  the gap is given here, and nothing is uniform in the volume, the coupling or `N`.
* For `N ≤ 1` the gauge group is a point, real `L²` is one-dimensional, and the statement is a
  fact about a positive scalar. The content is at `N ≥ 2`; the example below instantiates `N = 2`.

Integrator composition, session 1061 (Claude Code loop integrator).
-/

noncomputable section

namespace PhysProof.WilsonGramPerronFrobenius

open MeasureTheory WilsonLinkHaar PhysProof.Analysis
open scoped InnerProductSpace

variable {N : ℕ} (ν : Fin 4)

/-- The real Wilson Gram operator built from kernel rows (`WilsonTransferL2Real.realTransfer`)
and the one built from the continuous-kernel integral operator
(`WilsonTransferL2.realKernelOperator`) are the same operator: both act by
`f ↦ (X ↦ ∫ kernel ν β X Y * f Y)`. -/
theorem realTransfer_eq_realKernelOperator {β : ℝ} (hβ : 0 ≤ β) :
    WilsonTransferL2Real.realTransfer (N := N) ν hβ = WilsonTransferL2.realKernelOperator ν β := by
  ext1 f
  refine Lp.ext ?_
  filter_upwards [WilsonTransferL2Real.realTransfer_coeFn ν hβ f,
    WilsonTransferL2.realKernelOperator_coeFn ν β f] with X h1 h2
  rw [h1, h2, WilsonTransferL2Real.realApply_eq_integral]

/-- The real Wilson Gram operator is compact. -/
theorem realTransfer_isCompactOperator {β : ℝ} (hβ : 0 ≤ β) :
    IsCompactOperator (WilsonTransferL2Real.realTransfer (N := N) ν hβ) := by
  rw [realTransfer_eq_realKernelOperator]
  exact WilsonTransferL2.realKernelOperator_isCompactOperator ν β

/-- **One positive ground state.** The real Wilson link-reflection Gram operator
`T = realTransfer ν hβ` has a unit eigenvector `v₀` for the eigenvalue `‖T‖` that is strictly
positive almost everywhere; the `‖T‖`-eigenspace is the line through `v₀`; and every eigenvalue of
a unit eigenvector orthogonal to `v₀` is strictly below `‖T‖`. Jentzsch's theorem
(`perronFrobenius_gap_of_positivityImproving`) applied to the operator's proved compactness,
self-adjointness, positivity, non-vanishing and positivity improvement. -/
theorem wilsonGram_groundState {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : Lp ℝ 2 (halfMeasure N ν), ‖v₀‖ = 1 ∧
      WilsonTransferL2Real.realTransfer ν hβ v₀ =
        ‖WilsonTransferL2Real.realTransfer (N := N) ν hβ‖ • v₀ ∧
      (∀ᵐ X ∂halfMeasure N ν, 0 < v₀ X) ∧
      (∀ w : Lp ℝ 2 (halfMeasure N ν),
        WilsonTransferL2Real.realTransfer ν hβ w =
          ‖WilsonTransferL2Real.realTransfer (N := N) ν hβ‖ • w → ∃ c : ℝ, w = c • v₀) ∧
      ∀ v₁ : Lp ℝ 2 (halfMeasure N ν), ‖v₁‖ = 1 → ⟪v₀, v₁⟫_ℝ = 0 →
        ∀ ev₁ : ℝ, WilsonTransferL2Real.realTransfer ν hβ v₁ = ev₁ • v₁ →
          ev₁ < ‖WilsonTransferL2Real.realTransfer (N := N) ν hβ‖ :=
  perronFrobenius_gap_of_positivityImproving _ (realTransfer_isCompactOperator ν hβ)
    (fun f g => WilsonTransferL2Real.realTransfer_isSymmetric ν hβ f g)
    (WilsonTransferL2Real.realTransfer_ne_zero ν hβ)
    (fun x => by
      rw [real_inner_comm]
      exact WilsonTransferL2Real.inner_realTransfer_self_nonneg ν hβ x)
    (WilsonTransferL2Real.realTransfer_isPositivityImproving ν hβ)

/-! ### Checks -/

#check @realTransfer_eq_realKernelOperator
#check @wilsonGram_groundState

/-- The ground state exists for `SU(2)` at coupling `β = 1`, reflection direction `0`. -/
example : ∃ v₀ : Lp ℝ 2 (halfMeasure 2 (0 : Fin 4)), ‖v₀‖ = 1 ∧
    (∀ᵐ X ∂halfMeasure 2 (0 : Fin 4), 0 < v₀ X) := by
  obtain ⟨v₀, h1, -, hpos, -⟩ := wilsonGram_groundState (N := 2) (0 : Fin 4) zero_le_one
  exact ⟨v₀, h1, hpos⟩

end PhysProof.WilsonGramPerronFrobenius

namespace PhysProof.WilsonGramPerronFrobenius
assert_pure_kernel realTransfer_eq_realKernelOperator
assert_pure_kernel realTransfer_isCompactOperator
assert_pure_kernel wilsonGram_groundState
end PhysProof.WilsonGramPerronFrobenius
