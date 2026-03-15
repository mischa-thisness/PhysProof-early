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
diffRationale: Hard. The forward direction discretizes continuous spectral gaps. The reverse requires a limiting argument: finite point-mass approximations of spectral measures.
ref: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I
url: https://en.wikipedia.org/wiki/Spectral_theorem
links:
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
-/

import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure

/-!
# It from Bit Bridge: Discrete ↔ Continuous Mass Gap

This file bridges the discrete `FiniteSpectrumHasGap` predicate from the
"It from Bit" module to the continuous `HasMassGap` definition from the
spectral measure module.

The key insight: a finite integer spectrum can be embedded into the
spectrum σ(T) of a self-adjoint operator T (viewed as a subset of ℂ
via the inclusion ℕ → ℤ → ℂ). When such an embedding exists, a
continuous mass gap implies a discrete gap, and conversely, uniform
discrete gaps imply a continuous gap.

## Main definitions

* `FiniteSpectrumEmbedsInSpectrum` — a finite spectrum embeds in σ(T)

## Main results

* `it_from_bit_bridge` — continuous gap ⟹ discrete gap (forward)
* `bit_implies_it` — uniform discrete gaps ⟹ continuous gap (reverse)

## References

* Wheeler, J. A. (1990), "Information, Physics, Quantum"
* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I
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
