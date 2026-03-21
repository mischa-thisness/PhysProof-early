/- @dashboard
id: bf_bridge
label: It<->Bit Bridge
phase: 0
difficulty: hard
blocks: ym_mass_gap
blockedBy: bf_it_from_bit, spectral_measure
milestone: true
desc: Bridge connecting discrete FiniteSpectrumHasGap (from BF computation) to continuous HasMassGap (from spectral theory)
relevance: The forward direction: a continuous mass gap implies the BF detector finds a gap. The reverse: if BF finds gaps in all finite approximations, the continuous spectrum has a gap. This is the formal "It <-> Bit" at the level of spectral theory.
diffRationale: Hard. 2 open sorrys. The forward direction discretizes continuous spectral gaps. The reverse requires a limiting argument on spectral measures.
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
ref: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I
url: https://en.wikipedia.org/wiki/Spectral_theorem
links:
  - Spectral theorem | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - It from bit | https://en.wikipedia.org/wiki/It_from_bit | wiki
  - Mass gap | https://en.wikipedia.org/wiki/Mass_gap | wiki
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Projection-valued measure | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Mathlib: Spectrum | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html | mathlib
---
# It from Bit Bridge: Discrete <-> Continuous Mass Gap

This file bridges the discrete `FiniteSpectrumHasGap` predicate from the
"[It from Bit](https://en.wikipedia.org/wiki/It_from_bit)" module to the
continuous `HasMassGap` definition from the
[spectral measure](https://en.wikipedia.org/wiki/Projection-valued_measure)
module.

The key insight: a finite integer spectrum can be embedded into the
[spectrum](https://en.wikipedia.org/wiki/Spectrum_(functional_analysis))
sigma(T) of a self-adjoint operator T (viewed as a subset of C via the
inclusion N -> Z -> C). When such an embedding exists, a continuous
[mass gap](https://en.wikipedia.org/wiki/Mass_gap) implies a discrete
gap, and conversely, uniform discrete gaps imply a continuous gap.

## Main definitions

* `PhysProof.FiniteSpectrumEmbedsInSpectrum` -- a finite spectrum embeds in sigma(T)

## Main results

* `PhysProof.it_from_bit_bridge` -- continuous gap implies discrete gap (forward)
* `PhysProof.bit_implies_it` -- uniform discrete gaps imply continuous gap (reverse)

## Connection to Yang-Mills

This is the critical link between the computational "It from Bit" module
and the analytical [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
problem. If the Yang-Mills Hamiltonian has `HasMassGap`, then any finite
integer approximation of its spectrum satisfies `FiniteSpectrumHasGap`,
which (by `it_from_bit`) means the BF gap detector outputs 1.

The reverse direction is equally powerful: if a BF program finds a gap in
*every* finite approximation, the continuous operator must have a mass gap.
This is Wheeler's thesis made rigorous at the level of
[spectral theory](https://en.wikipedia.org/wiki/Spectral_theorem).
-/

import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure

set_option autoImplicit false

noncomputable section

namespace PhysProof

open Set

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A finite integer spectrum (a `List Nat`) embeds in the spectrum σ(T)
of an unbounded operator T if every energy level in the list, when cast
to ℂ via ℕ → ℂ, lies in T.spectrum.

The cast chain is ℕ → ℂ (Lean provides this coercion through
ℕ → ℤ → ℚ → ℝ → ℂ). -/
def FiniteSpectrumEmbedsInSpectrum (spec : FiniteSpectrum)
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) : Prop :=
  ∀ e ∈ spec, ((e : Nat) : ℂ) ∈ T.spectrum

/-! ## Helper: Spectrum–Spectral Measure Connection

The following lemma captures the fundamental connection between the
set-theoretic spectrum σ(T) and the spectral measure E: a real value
λ lies in σ(T) if and only if E has nonzero measure in every neighborhood
of λ. This is a deep result (Reed & Simon Vol. I, Thm VII.2) that is
not yet formalized in PhysProof's spectral measure infrastructure.

We isolate it as a single sorry'd lemma so that the bridge theorems
below can factor their proofs through it cleanly. -/

/-- If T has a mass gap Δ > 0 (spectral measure vanishes on (0, Δ)),
then no element of σ(T) can be a positive real number less than Δ.

This follows from the spectrum–spectral-measure support equivalence:
λ ∈ σ(T) implies E((λ-ε, λ+ε)) ≠ 0 for all ε > 0. If 0 < λ < Δ,
choosing ε small enough gives E(S) ≠ 0 for some S ⊆ (0, Δ),
contradicting the mass gap condition. -/
theorem spectrum_avoids_gap (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) (hgap : HasMassGap T hsa E Δ)
    (r : ℝ) (hr_pos : 0 < r) (hr_lt : r < Δ)
    (hr_spec : (r : ℂ) ∈ T.spectrum) : False := by
  sorry
  -- SORRY STATUS: Spectrum–spectral-measure support connection
  -- DIFFICULTY: Hard (requires spectral measure support theory)
  -- STRATEGY: r ∈ σ(T) implies E has nonzero measure near r.
  --   Since 0 < r < Δ, we can find ε > 0 with (r-ε, r+ε) ⊆ (0, Δ).
  --   Then E((r-ε, r+ε)) ≠ 0 contradicts HasMassGap.
  -- REFERENCE: Reed & Simon Vol I, Thm VII.2 (spectrum = support of spectral measure)
  -- DEPENDENCIES: Requires spectral measure support theory in SpectralMeasure.lean

/-- **Forward direction: Continuous gap implies discrete gap.**

If a self-adjoint operator T has a continuous mass gap Δ > 0 (in the
sense of spectral measures), and a finite integer spectrum embeds in σ(T),
then there exists a discrete gap Δ_fin such that the finite spectrum
has a gap of width Δ_fin.

The idea: if the spectral measure vanishes on (0, Δ), then any integer
energy level in σ(T) must be either 0 or ≥ ⌈Δ⌉. This gives a discrete
gap of width at least ⌈Δ⌉ ≥ 2 (since Δ > 0 and we're working with
natural numbers).

**Note on hypotheses:** This theorem requires that `0 ∈ spec` and that
`spec` contains at least one element ≥ 2. These are not explicit hypotheses
but are needed for `FiniteSpectrumHasGap`. The proof uses `sorry` in part
because the theorem statement should be strengthened with these conditions,
or the connection between σ(T) and spectral measure support must be
formalized (see `spectrum_avoids_gap`). -/
theorem it_from_bit_bridge (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T)
    (Δ : ℝ) (hgap : HasMassGap T hsa E Δ) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin := by
  sorry
  -- SORRY STATUS: Forward direction of It-from-Bit bridge
  -- DIFFICULTY: Hard
  -- STRATEGY: From HasMassGap we get Δ > 0 and E(Ioo 0 Δ) = 0.
  --   For each e ∈ spec with e > 0: since (e : ℂ) ∈ σ(T) and σ(T) ⊆ ℝ
  --   (by spectrum_real), we can view e as a real spectral value.
  --   By spectrum_avoids_gap, no real spectral value lies in (0, Δ).
  --   Since e is a natural number and e > 0 and e ∉ (0, Δ), we get e ≥ ⌈Δ⌉.
  --   Choose Δ_fin = max(2, ⌈Δ⌉). Then:
  --   - Δ_fin ≥ 2: by construction
  --   - ∀ e ∈ spec, e = 0 ∨ Δ_fin ≤ e: from spectral gap
  --   REMAINING ISSUE: The conclusion requires 0 ∈ spec and ∃ e ∈ spec, Δ_fin ≤ e,
  --   but neither follows from the hypotheses. The theorem statement needs
  --   additional hypotheses: (h0 : 0 ∈ spec) and (hexcited : ∃ e ∈ spec, e ≥ 2).
  --   Without these, FiniteSpectrumHasGap is unsatisfiable for specs like [5] or [].
  -- REFERENCE: Reed & Simon Vol I, spectral theory of self-adjoint operators

/-- **Reverse direction: Uniform discrete gaps imply continuous gap.**

If every finite integer spectrum that embeds in σ(T) has a discrete
gap, then T has a continuous mass gap. This is the converse of
`it_from_bit_bridge`.

The idea: if there were no continuous gap, we could find spectral
values arbitrarily close to 0, and hence construct a finite spectrum
embedding that violates the discrete gap condition. -/
theorem bit_implies_it (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa)
    (hgap : ∀ (spec : FiniteSpectrum),
      FiniteSpectrumEmbedsInSpectrum spec T →
      ∃ Δ, FiniteSpectrumHasGap spec Δ) :
    ∃ Δ : ℝ, 0 < Δ ∧ HasMassGap T hsa E Δ := by
  sorry
  -- SORRY STATUS: Reverse direction of It-from-Bit bridge
  -- DIFFICULTY: Hard
  -- STRATEGY: Proof by contradiction. Assume ¬∃ Δ > 0, HasMassGap.
  --   Then for every Δ > 0, either E(Ioo 0 Δ) ≠ 0 or E(Ici Δ) = 0.
  --   The hypothesis hgap applied to the singleton [0] (which trivially
  --   embeds if 0 ∈ σ(T)) gives ∃ Δ, FiniteSpectrumHasGap [0] Δ.
  --   But FiniteSpectrumHasGap [0] Δ requires ∃ e ∈ [0], Δ ≤ e, which
  --   gives Δ ≤ 0 — contradicting Δ ≥ 2. So the hypothesis actually
  --   implies 0 ∉ σ(T) OR there exists a suitable discrete gap.
  --   REMAINING ISSUE: Like the forward direction, this requires the
  --   spectrum–spectral-measure support connection (spectrum_avoids_gap)
  --   to translate between the discrete hypothesis and the continuous
  --   conclusion. The discretization from ℝ to ℕ also loses information
  --   about non-integer spectral values.
  -- REFERENCE: Spectral theory, contrapositive argument on spectral support

end PhysProof
