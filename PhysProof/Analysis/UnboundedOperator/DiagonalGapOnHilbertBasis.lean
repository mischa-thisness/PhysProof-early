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

/- @dashboard
id: diagonal_gap_hb
label: Diagonal spectral gap — mass-gap shape (DiagonalGapOnHilbertBasis)
phase: 1
difficulty: easy
blocks:
blockedBy: diagonal_spectrum_hb
desc: Proves that a gapped symbol (every c i is 0 or has norm ≥ Δ) forces the spectrum of diagOnBasis b c into {0} ∪ {Δ ≤ ‖z‖} — the punctured disk 0 < ‖z‖ < Δ is entirely spectrum-free (diagOnBasis_spectral_gap, diagOnBasis_spectrum_subset_gap).
relevance: This is the coordinate-free bounded-operator form of the Yang–Mills mass-gap spectral shape ({0} ∪ [Δ,∞) for the Hamiltonian) that the s588–s609 diagonal arc built toward; the concrete ℓ²(ℕ) number-operator instance (s604) has Δ = 1. Stated for the diagonal model only — it does not touch the general self-adjoint case. Proof is pure closedness: the gapped set is closed and contains the symbol range, hence its closure, which is the spectrum by diagOnBasis_spectrum.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalSpectrumOnHilbertBasis.lean, PhysProof/Analysis/UnboundedOperator/DiagonalMassGap.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Spectral gap (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_gap | wiki
  - PhysProof Yang-Mills Construction Charter | docs/YANG-MILLS-CONSTRUCTION.md | doc
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# The mass-gap shape on the diagonal model

For a gapped symbol the spectrum of `diagOnBasis b c` avoids the punctured disk
`0 < ‖z‖ < Δ`: every spectral value is `0` or has norm `≥ Δ`. This is the
Yang–Mills mass-gap spectral shape realized on the bounded diagonal model — an
honest toy instance, not the general self-adjoint case. Built in s609;
sorry-free, no axioms.
-/
/- PLAIN
Suppose every item in a shop is priced either free or at five dollars and up; then no bill — and no limiting price you can home in on by browsing forever — ever comes out at three dollars. This file proves the same for the diagonal operator: when each dial value is either zero or at least **Delta**, the operator's entire spectrum, limit values included, avoids the band in between — precisely the mass-gap shape the Yang-Mills problem asks about, here established only on the toy diagonal model.
confidence: 84
breaks: spectral values are complex numbers measured by norm rather than prices on a line, and 'browsing forever' compresses topological closure
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="60" x2="70" y2="60" stroke="var(--text3)"/>
  <circle cx="16" cy="60" r="2.4" fill="var(--green)" stroke="none"/>
  <rect x="20" y="52" width="22" height="16" fill="var(--amber)" opacity="0.22" stroke="none"/>
  <text x="23" y="48" font-size="7" fill="var(--amber)" stroke="none">forbidden</text>
  <circle cx="46" cy="60" r="2.4" fill="var(--green)" stroke="none"/>
  <circle cx="54" cy="60" r="2.4" fill="var(--green)" stroke="none"/>
  <circle cx="62" cy="60" r="2.4" fill="var(--green)" stroke="none"/>
  <text x="12" y="74" font-size="7" fill="var(--text3)" stroke="none">0</text><text x="42" y="74" font-size="7" fill="var(--text3)" stroke="none">Delta</text>
  <text x="12" y="20" font-size="7" fill="var(--green)" stroke="none">a gap you can point at</text></svg>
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
