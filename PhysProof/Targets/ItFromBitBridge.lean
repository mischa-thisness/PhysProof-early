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

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I (1980)
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  "Chapter VII: The spectral theorem. Projection-valued measures and the spectral representation that connects continuous mass gaps to spectral measures."

PAPER: Wheeler 1990
  url: https://philpapers.org/rec/WHEIFB
  "Information, Physics, Quantum: The Search for Links. The 'It from Bit' thesis: the bridge here makes this thesis rigorous at the level of spectral theory."

OPEN: Jaffe & Witten 2000
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  "Quantum Yang-Mills Theory. Clay Millennium Problem. The continuous HasMassGap definition being bridged to the discrete FiniteSpectrumHasGap."
-/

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

/-- **Forward direction: Continuous gap implies discrete gap.**

If a self-adjoint operator T has a continuous mass gap Δ > 0 (in the
sense of spectral measures), and a finite integer spectrum embeds in σ(T),
then there exists a discrete gap Δ_fin such that the finite spectrum
has a gap of width Δ_fin.

The idea: if the spectral measure vanishes on (0, Δ), then any integer
energy level in σ(T) must be either 0 or ≥ ⌈Δ⌉. This gives a discrete
gap of width at least ⌈Δ⌉ ≥ 2 (since Δ > 0 and we're working with
natural numbers). -/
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
  --   E vanishing on (0, Δ) means no spectral values in (0, Δ),
  --   so e ≥ ⌈Δ⌉. Choose Δ_fin = max(2, ⌈Δ⌉). Then:
  --   - 0 ∈ spec: needs additional hypothesis or follows from embedding
  --   - Δ_fin ≥ 2: by construction
  --   - ∀ e ∈ spec, e = 0 ∨ Δ_fin ≤ e: from spectral gap
  --   - ∃ e ∈ spec, Δ_fin ≤ e: from E(Ici Δ) ≠ 0 and embedding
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
  --   Case 1: For all Δ > 0, E(Ioo 0 Δ) ≠ 0. Then there exist
  --     spectral values in (0, 1/n) for all n. Rounding these to
  --     naturals gives 0, contradicting the gap for the spectrum [0, 0].
  --   Case 2: For some Δ, E(Ici Δ) = 0. Then E is supported on
  --     (-∞, Δ), and we can find the supremum of the support.
  --   The key subtlety is translating between real spectral values
  --   and natural number embeddings — the discretization loses
  --   information, and the proof must carefully handle rounding.
  -- REFERENCE: Spectral theory, contrapositive argument on spectral support

end PhysProof
