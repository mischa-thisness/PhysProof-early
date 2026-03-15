/- @dashboard
id: corr_decay
label: Correlation Decay
phase: 1
difficulty: hard
blocks: lattice_gap
blockedBy: spectral_measure
desc: Spectral gap <-> exponential correlation decay (Hastings-Koma / Nachtergaele-Sims)
relevance: Unifies lattice gauge theory (confinement) with condensed matter (insulation) via shared spectral infrastructure
diffRationale: 4 sorrys (IsGroundState, exponential clustering, converse, dichotomy). The clustering theorem is ~500 lines in full generality.
ref: Nachtergaele & Sims, Commun. Math. Phys. 265 (2006)
url: https://en.wikipedia.org/wiki/Spectral_gap
links:
  - PhysProof/Analysis/SpectralGap/CorrelationDecay.lean | # | lean
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.Analysis.SpecialFunctions.ExpDeriv

/-!
# Spectral Gap and Correlation Decay

This file proves the fundamental equivalence between spectral gaps
and exponential decay of correlations -- the mathematical theorem
that unifies lattice gauge theory (confinement) with condensed
matter physics (insulating behaviour).

## Main results

* `spectral_gap_implies_exponential_decay` -- if H has a spectral gap
  Delta > 0, then correlations between spatially separated observables
  decay as exp(-Delta * d).
* `exponential_decay_implies_spectral_gap` -- conversely, if ALL
  correlations decay exponentially, the Hamiltonian has a spectral gap.

## Physics context

The spectral gap <-> exponential decay equivalence is used in two
seemingly unrelated domains:

### Lattice gauge theory (QCD confinement)
The Wilson action's transfer matrix T has spectral gap = mass gap.
Exponential decay of correlations means the potential between quarks
grows linearly with distance (Wilson area law = confinement).

### Condensed matter (insulators and semiconductors)
The crystal Hamiltonian's spectral gap = band gap. Exponential
decay of correlations means electrons are localised (insulating
behaviour). No gap = metal (power-law correlations).

The mathematical theorem is identical in both cases. The transfer
matrix in lattice gauge theory plays the same role as the tight-binding
Hamiltonian in solid-state physics. This file provides the shared
infrastructure.

## References

* Hastings, *Lieb-Schultz-Mattis in higher dimensions*, PRB 69 (2004)
* Hastings & Koma, *Spectral gap and exponential decay of correlations*,
  Commun. Math. Phys. 265 (2006)
* Nachtergaele & Sims, *Lieb-Robinson bounds and the exponential
  clustering theorem*, Commun. Math. Phys. 265 (2006)
-/

set_option autoImplicit false

noncomputable section

namespace PhysProof

open Real

/-- A Hamiltonian has a ground state if there exists a normalised
eigenvector with eigenvalue 0. -/
def UnboundedOperator.IsGroundState {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (_Ham : UnboundedOperator H) (_Omega : H) : Prop :=
  sorry
  -- SORRY STATUS: Ground state definition
  -- DIFFICULTY: Easy
  -- STRATEGY: Omega in domain(Ham), Ham Omega = 0, ‖Omega‖ = 1

/-- The connected correlation function between two observables A, B
in a state Omega:

  C(A, B) = <Omega, A B Omega> - <Omega, A Omega><Omega, B Omega>

This measures the non-trivial correlations between A and B beyond
what would be expected from their individual expectation values. -/
def connectedCorrelation {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (A B : H →L[ℂ] H) (Omega : H) : ℂ :=
  @inner ℂ H _ Omega (B.comp A Omega) -
  @inner ℂ H _ Omega (A Omega) * @inner ℂ H _ Omega (B Omega)

/-- Two observables are "separated by distance d" on a lattice.
This is a placeholder for the proper notion of spatial separation
in a lattice system -- A acts on sites near x, B acts on sites
near y, and dist(x, y) >= d. -/
class SpatialSeparation {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (_A _B : H →L[ℂ] H) (_d : ℝ) : Prop where
  /-- The distance between the supports of A and B is at least d -/
  separated : 0 < _d

/-- **Spectral gap implies exponential decay of correlations.**

If the Hamiltonian H has a spectral gap Delta > 0 (i.e., the spectrum
consists of {0} ∪ [Delta, infty)), then the connected correlation
function between spatially separated observables A, B decays
exponentially in their separation distance:

  |C(A, B)| <= ‖A‖ ‖B‖ exp(-Delta * d)

This is the exponential clustering theorem.

### Physics meaning
- In QCD: gap -> quark confinement (area law for Wilson loops)
- In solids: gap -> insulator (exponential localisation)
- No gap -> long-range correlations (metals, critical points) -/
theorem spectral_gap_implies_exponential_decay
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (Ham : UnboundedOperator H) (hsa : Ham.IsSelfAdjoint)
    (E : SpectralMeasure Ham hsa) (Δ : ℝ)
    (hgap : HasMassGap Ham hsa E Δ)
    (Omega : H) (_hOmega : Ham.IsGroundState Omega)
    (A B : H →L[ℂ] H) (d : ℝ) [_sep : SpatialSeparation A B d] :
    ‖connectedCorrelation A B Omega‖ ≤
      ContinuousLinearMap.opNorm A * ContinuousLinearMap.opNorm B *
      exp (-Δ * d) :=
  sorry
  -- SORRY STATUS: Exponential clustering theorem
  -- DIFFICULTY: Very hard (~500 lines in full generality)
  -- STRATEGY: Use the spectral decomposition of H. The connected
  --   correlation can be written as:
  --   C(A,B) = integral_{Delta}^{infty} e^{-lambda*d} d<Omega, A E(lambda) B Omega>
  --   The exponential suppression comes from the gap: the integral
  --   starts at lambda = Delta, not lambda = 0.
  --   For lattice systems, this is the Hastings-Koma / Nachtergaele-Sims
  --   bound using Lieb-Robinson bounds.
  -- REFERENCE: Nachtergaele & Sims, Commun. Math. Phys. 265 (2006)
  -- DEPENDENCIES: SpectralTheorem.lean, SpectralMeasure.lean

/-- **Exponential decay implies spectral gap** (converse direction).

If every pair of spatially separated local observables has exponentially
decaying connected correlations with rate xi, then the Hamiltonian
has a spectral gap Delta >= c/xi for some universal constant c.

This is the converse of the clustering theorem and is harder to prove.
It was established by Hastings & Koma (2006). -/
theorem exponential_decay_implies_spectral_gap
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (Ham : UnboundedOperator H) (hsa : Ham.IsSelfAdjoint)
    (E : SpectralMeasure Ham hsa)
    (xi : ℝ) (_hxi : 0 < xi)
    (Omega : H) (_hOmega : Ham.IsGroundState Omega)
    (_hdecay : ∀ (A B : H →L[ℂ] H) (d : ℝ),
      SpatialSeparation A B d →
      ‖connectedCorrelation A B Omega‖ ≤
        ContinuousLinearMap.opNorm A * ContinuousLinearMap.opNorm B *
        exp (-d / xi)) :
    ∃ (Δ : ℝ), HasMassGap Ham hsa E Δ :=
  sorry
  -- SORRY STATUS: Converse clustering theorem
  -- DIFFICULTY: Very hard
  -- STRATEGY: Proof by contradiction. If no gap, then for every
  --   epsilon > 0 there exist states with energy in (0, epsilon).
  --   These low-energy states create long-range correlations
  --   (power-law, not exponential), contradicting hdecay.
  -- REFERENCE: Hastings & Koma, Commun. Math. Phys. 265 (2006)

/-- **Spectral gap dichotomy for lattice systems.**

A lattice Hamiltonian either:
1. Has a spectral gap (-> exponential correlation decay, "gapped phase")
2. Is gapless (-> at least power-law correlation decay, "critical" or "gapless phase")

There is no middle ground. This is a phase classification theorem. -/
theorem spectral_gap_dichotomy
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (Ham : UnboundedOperator H) (hsa : Ham.IsSelfAdjoint)
    (E : SpectralMeasure Ham hsa) :
    (∃ (Δ : ℝ), HasMassGap Ham hsa E Δ) ∨
    (∀ (Δ : ℝ), 0 < Δ → ¬ HasMassGap Ham hsa E Δ) :=
  sorry
  -- SORRY STATUS: Gap dichotomy (essentially law of excluded middle)
  -- DIFFICULTY: Easy (it's a tautology for decidable predicates)
  -- STRATEGY: Classical logic: either exists or not

end PhysProof
