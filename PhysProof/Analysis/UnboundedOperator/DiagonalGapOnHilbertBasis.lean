/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The spectral gap of the abstract diagonal operator — the mass-gap shape (s609)

s606 computed `σ(diagOnBasis b c) = closure (Set.range c)`. This module reads the
**mass-gap shape** off that spectrum: if the symbol `c` is *gapped* — every entry is
either `0` or has norm `≥ Δ` — then the spectrum avoids the punctured disk
`0 < ‖z‖ < Δ` entirely:

    z ∈ σ(diagOnBasis b c)  →  z = 0 ∨ Δ ≤ ‖z‖.

This is the coordinate-free, bounded-operator form of the Yang–Mills mass-gap shape the
s588→s608 arc has been building toward (`numberOperatorMax_spectrum_gap`, s604, is the
concrete `ℓ²(ℕ)` instance with `Δ = 1`). The proof is pure closedness: the gapped set
`{z | z = 0 ∨ Δ ≤ ‖z‖}` is closed (a singleton union a closed half-space of the norm),
the symbol range lands in it by hypothesis, so its closure — the spectrum — does too.

Charter Layer 1. No axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VII.3.
* The Clay Millennium "Yang–Mills existence and mass gap" problem statement (the
  `{0} ∪ [Δ,∞)` spectral shape of the Hamiltonian).
-/
import PhysProof.Analysis.UnboundedOperator.DiagonalSpectrumOnHilbertBasis
import Mathlib.Util.AssertNoSorry

namespace PhysProof

namespace UnboundedOperator

variable {ι : Type*} [Nonempty ι]

/-- The **gapped set** `{z | z = 0 ∨ Δ ≤ ‖z‖}` is closed: a singleton (where `z = 0`)
union the closed super-level set of the norm (`Δ ≤ ‖z‖`). Its complement is the open
punctured disk `0 < ‖z‖ < Δ`. -/
theorem isClosed_gap_set (Δ : ℝ) : IsClosed {z : ℂ | z = 0 ∨ Δ ≤ ‖z‖} := by
  rw [Set.setOf_or]
  exact (isClosed_eq continuous_id continuous_const).union
    (isClosed_le continuous_const continuous_norm)

/-- **The spectral gap of `mulLp c` for a gapped symbol.** If every `c i` is `0` or has
norm `≥ Δ`, then every spectral value is `0` or has norm `≥ Δ` — the spectrum has an open
gap `0 < ‖z‖ < Δ` above the ground value `0`. -/
theorem mulLp_spectral_gap (c : ι → ℂ) (M : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) (Δ : ℝ)
    (hgap : ∀ i, c i = 0 ∨ Δ ≤ ‖c i‖) {z : ℂ}
    (hz : z ∈ spectrum ℂ (mulLp (E := fun _ : ι => ℂ) c M hM)) : z = 0 ∨ Δ ≤ ‖z‖ := by
  rw [mulLp_spectrum] at hz
  exact closure_minimal (by rintro _ ⟨i, rfl⟩; exact hgap i) (isClosed_gap_set Δ) hz

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

/-- **The mass-gap shape of the abstract diagonal operator.** For a gapped symbol, the
spectrum of `diagOnBasis b c` is contained in `{0} ∪ {z | Δ ≤ ‖z‖}`: a self-adjoint
realisation (when `c` is real, s607) then has `0` in its spectrum and the punctured disk
`0 < ‖z‖ < Δ` entirely spectrum-free — the coordinate-free Yang–Mills mass-gap shape. -/
theorem diagOnBasis_spectral_gap (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) (Δ : ℝ) (hgap : ∀ i, c i = 0 ∨ Δ ≤ ‖c i‖) {z : ℂ}
    (hz : z ∈ spectrum ℂ (diagOnBasis b c M hM)) : z = 0 ∨ Δ ≤ ‖z‖ := by
  rw [diagOnBasis_spectrum] at hz
  exact closure_minimal (by rintro _ ⟨i, rfl⟩; exact hgap i) (isClosed_gap_set Δ) hz

/-- **The gapped spectrum as a set containment** — `σ(diagOnBasis b c) ⊆ {0} ∪ {Δ ≤ ‖z‖}`.
The open punctured disk `0 < ‖z‖ < Δ` is contained in the resolvent set. -/
theorem diagOnBasis_spectrum_subset_gap (b : HilbertBasis ι ℂ H) (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) (Δ : ℝ) (hgap : ∀ i, c i = 0 ∨ Δ ≤ ‖c i‖) :
    spectrum ℂ (diagOnBasis b c M hM) ⊆ {z : ℂ | z = 0 ∨ Δ ≤ ‖z‖} :=
  fun _ hz => diagOnBasis_spectral_gap b c M hM Δ hgap hz

#check @diagOnBasis_spectral_gap

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s609): the mass-gap shape is sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.isClosed_gap_set
assert_no_sorry UnboundedOperator.mulLp_spectral_gap
assert_no_sorry UnboundedOperator.diagOnBasis_spectral_gap
assert_no_sorry UnboundedOperator.diagOnBasis_spectrum_subset_gap
end PhysProof
-- ============================================================
