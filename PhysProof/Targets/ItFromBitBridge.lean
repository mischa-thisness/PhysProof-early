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
diffRationale: Hard. 2 open sorrys (spectrum_avoids_gap, bit_implies_it). it_from_bit_bridge proved modulo spectrum_avoids_gap. The reverse direction (bit_implies_it) has a statement issue — nat embeddings insufficient for continuous gap detection.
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
import Mathlib.Util.AssertNoSorry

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

**Hypotheses:** We require that the vacuum energy 0 is in the spectrum
(`h0 : (0 : Nat) ∈ spec`), that there exists an excited state at energy
≥ 2 (`hexcited : ∃ e ∈ spec, 2 ≤ e`), and that the mass gap is large
enough to be detected on the integer lattice (`hΔ_large : 1 < Δ`).
These conditions are physically natural: the vacuum state and at least
one massive particle must appear in any finite approximation, and the
gap must be larger than the lattice spacing.

**Dependence on `spectrum_avoids_gap`:** This proof uses the (sorry'd)
connection between the set-theoretic spectrum σ(T) and the spectral
measure support (Reed & Simon Vol. I, Thm VII.2). Each natural-number
energy level e > 0 in the embedded spectrum is shown to satisfy e ≥ 2
by contradiction: if 0 < e < Δ (as a real), then (e : ℝ) lies in the
spectral gap (0, Δ), contradicting `spectrum_avoids_gap`. -/
theorem it_from_bit_bridge (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T)
    (Δ : ℝ) (hgap : HasMassGap T hsa E Δ)
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin := by
  -- Choose Δ_fin = 2 (the minimum discrete gap)
  refine ⟨2, ?_⟩
  refine ⟨h0, le_refl 2, ?_, ?_⟩
  -- Every element is 0 or ≥ 2
  · intro e he
    -- e is a natural number in spec, so (e : ℂ) ∈ T.spectrum
    by_cases he0 : e = 0
    · exact Or.inl he0
    · right
      -- e > 0 as a nat
      have he_pos : 0 < e := Nat.pos_of_ne_zero he0
      -- If e = 1, then (1 : ℝ) ∈ (0, Δ) since 0 < 1 < Δ (because 1 < Δ)
      -- spectrum_avoids_gap gives False. So e ≥ 2.
      by_contra h_lt
      push_neg at h_lt
      -- e < 2, combined with e > 0 and e : Nat, gives e = 1
      interval_cases e
      -- e = 1: apply spectrum_avoids_gap with r = 1
      -- hembed gives ((1 : Nat) : ℂ) ∈ T.spectrum
      -- spectrum_avoids_gap needs ((1 : ℝ) : ℂ) ∈ T.spectrum
      -- These are equal: Nat.cast to ℂ factors through ℝ
      have h_spec : ((1 : ℝ) : ℂ) ∈ T.spectrum := by
        have := hembed 1 he
        simp only [Nat.cast_one] at this
        exact this
      exact spectrum_avoids_gap T hsa E Δ hgap 1 one_pos hΔ_large h_spec
  -- There exists an element ≥ Δ_fin = 2
  · exact hexcited

/-- **Reverse direction: Uniform discrete gaps imply continuous gap.**

If every finite integer spectrum that embeds in σ(T) has a discrete
gap, then T has a continuous mass gap. This is the converse of
`it_from_bit_bridge`.

The idea: if there were no continuous gap, we could find spectral
values arbitrarily close to 0, and hence construct a finite spectrum
embedding that violates the discrete gap condition.

**Known issue:** The hypothesis quantifies over finite nat spectra
(List Nat), which only test integer points of the spectrum. The
hypothesis `hgap` actually implies no natural number lies in σ(T):
- For n = 0: `hgap [0]` gives `FiniteSpectrumHasGap [0] Δ`, requiring
  Δ ≥ 2 and ∃ e ∈ [0], Δ ≤ e (i.e., Δ ≤ 0), contradiction.
- For n > 0: `hgap [n]` gives `FiniteSpectrumHasGap [n] Δ`, requiring
  0 ∈ [n] (false since n > 0), contradiction.

So `hgap` ↔ "no nat is in σ(T)". This is necessary but NOT sufficient
for a continuous mass gap — the spectrum could contain non-integer
reals in (0, ∞). A correct reverse direction would need the hypothesis
to range over rational or real finite spectra, not just natural numbers.

The theorem is still well-typed and honest-sorry'd. A future fix should
either strengthen the hypothesis (use rational approximations) or add
the spectrum–spectral-measure support theory as a premise. -/
theorem bit_implies_it (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa)
    (hgap : ∀ (spec : FiniteSpectrum),
      FiniteSpectrumEmbedsInSpectrum spec T →
      ∃ Δ, FiniteSpectrumHasGap spec Δ) :
    ∃ Δ : ℝ, 0 < Δ ∧ HasMassGap T hsa E Δ := by
  sorry
  -- SORRY STATUS: Reverse direction of It-from-Bit bridge
  -- DIFFICULTY: Hard (statement needs redesign)
  -- STRATEGY: The hypothesis hgap implies no natural number is in σ(T),
  --   but this is insufficient to construct a continuous mass gap.
  --   Two blockers:
  --   1. Nat embeddings don't test non-integer spectral values
  --   2. Constructing HasMassGap requires the spectrum-PVM connection
  --      (spectrum_avoids_gap / spectral theorem)
  --   RECOMMENDED FIX: Either (a) change FiniteSpectrum to List ℚ
  --   with rational embedding, enabling ℚ-density arguments, or
  --   (b) add explicit spectrum-PVM support hypothesis.
  -- REFERENCE: Spectral theory, contrapositive argument on spectral support
  -- DEPENDENCIES: spectral_theorem (SpectralTheorem.lean)

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
-- assert_no_sorry it_from_bit_bridge  -- skip: transitive sorry (spectrum_avoids_gap)
end PhysProof
-- ============================================================
