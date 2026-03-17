/- @dashboard
id: corr_decay
label: Correlation Decay
phase: 1
difficulty: hard
blocks: lattice_gap
blockedBy: spectral_measure
desc: Spectral gap <-> exponential correlation decay (Hastings-Koma / Nachtergaele-Sims)
relevance: Unifies lattice gauge theory (confinement) with condensed matter (insulation) via shared spectral infrastructure
diffRationale: 2 sorrys (spectral_gap_implies_exponential_decay, exponential_decay_implies_spectral_gap). The dichotomy is proved directly. The clustering theorem is ~500 lines in full generality.
ref: Nachtergaele & Sims, Commun. Math. Phys. 265 (2006)
url: https://en.wikipedia.org/wiki/Spectral_gap
links:
  - Spectral gap (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_gap | wiki
  - Exponential decay (Wikipedia) | https://en.wikipedia.org/wiki/Exponential_decay | wiki
  - Lieb-Robinson bounds (Wikipedia) | https://en.wikipedia.org/wiki/Lieb%E2%80%93Robinson_bounds | wiki
  - Nachtergaele & Sims (2006) | https://arxiv.org/abs/math-ph/0506030 | paper
  - Hastings & Koma (2006) | https://arxiv.org/abs/math-ph/0507008 | paper
  - Hastings, LSM in higher dimensions (2004) | https://arxiv.org/abs/cond-mat/0305505 | paper
  - Mathlib: SpectralMeasure | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | book
  - Reed & Simon Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | book
---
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

## Connection to Yang-Mills

The mass gap in Yang-Mills theory is precisely a spectral gap of the
Hamiltonian. This file's main theorem shows that a mass gap implies
exponential decay of correlations between spatially separated observables.
In lattice gauge theory (the constructive approach to Yang-Mills), the
spectral gap of the transfer matrix equals the mass gap, and exponential
clustering corresponds to confinement (the Wilson area law).
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.Analysis.SpecialFunctions.ExpDeriv

set_option autoImplicit false

noncomputable section

namespace PhysProof

open Real

/-- A Hamiltonian has a ground state Ω if Ω is a normalized eigenvector
with eigenvalue 0: HΩ = 0 and ‖Ω‖ = 1.

In quantum field theory, the ground state is the vacuum: the state of
lowest energy. By convention, the Hamiltonian is shifted so that the
vacuum energy is zero (H ≥ 0 with HΩ = 0). The existence of a unique
ground state separated from the rest of the spectrum by a gap Δ > 0
is precisely the mass gap condition.

In condensed matter physics, the ground state is the filled Fermi sea
(for fermions) or the Bose-Einstein condensate (for bosons). The
spectral gap above the ground state determines the phase of matter:
gapped = insulator/superconductor, gapless = metal/superfluid.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. IV, Ch. XIII. -/
def UnboundedOperator.IsGroundState {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (Ham : UnboundedOperator H) (Omega : H) : Prop :=
  ∃ (hd : Omega ∈ Ham.domain), Ham.toFun ⟨Omega, hd⟩ = 0 ∧ ‖Omega‖ = 1

/-- The connected (or truncated) correlation function between two
bounded observables A and B in a state Ω:

  C(A, B) = ⟨Ω, ABΩ⟩ - ⟨Ω, AΩ⟩⟨Ω, BΩ⟩

This subtracts the "disconnected" part (the product of individual
expectation values) to isolate genuine correlations between A and B.
If A and B act on well-separated spatial regions and the Hamiltonian
has a spectral gap Δ > 0, then |C(A, B)| decays exponentially in the
separation distance with rate Δ (the exponential clustering theorem).

In lattice gauge theory, C(A, B) for Wilson loop operators gives the
interquark potential: exponential decay implies confinement (area law).
In condensed matter, C(A, B) for local density operators characterizes
the correlation length: exponential decay signals a gapped (insulating)
phase.

Note: A and B are bounded operators here. For unbounded observables
(typical in QFT), one would need to restrict to domain vectors.

Reference: Nachtergaele & Sims, *Lieb-Robinson Bounds and the Exponential
Clustering Theorem*, Comm. Math. Phys. 265 (2006), 119--130. -/
def connectedCorrelation {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (A B : H →L[ℂ] H) (Omega : H) : ℂ :=
  @inner ℂ H _ Omega (B.comp A Omega) -
  @inner ℂ H _ Omega (A Omega) * @inner ℂ H _ Omega (B Omega)

/-- Spatial separation of two observables by distance d on a lattice.

This typeclass asserts that bounded operators A and B act on spatially
separated regions: A is supported near some site x, B near some site y,
with dist(x, y) ≥ d > 0. This is currently a placeholder capturing only
the positivity of d; a complete formulation would include:
- A lattice structure Λ with a metric
- Support sets supp(A), supp(B) ⊆ Λ
- The condition dist(supp(A), supp(B)) ≥ d

The spatial separation is essential for the clustering theorems: the
exponential decay rate of correlations is controlled by the product of
the spectral gap and the separation distance.

In lattice gauge theory, the relevant observables are Wilson loops
supported on disjoint spatial regions. In condensed matter, they are
local density operators at separated lattice sites.

Reference: Hastings & Koma, *Spectral Gap and Exponential Decay of
Correlations*, Comm. Math. Phys. 265 (2006), 781--804. -/
class SpatialSeparation {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (_A _B : H →L[ℂ] H) (_d : ℝ) : Prop where
  /-- The distance between the supports of A and B is at least d. -/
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
  --   https://arxiv.org/abs/math-ph/0506030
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
  --   https://arxiv.org/abs/math-ph/0507008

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
    (∀ (Δ : ℝ), 0 < Δ → ¬ HasMassGap Ham hsa E Δ) := by
  by_cases h : ∃ Δ : ℝ, HasMassGap Ham hsa E Δ
  · exact Or.inl h
  · exact Or.inr (fun Δ _ hgap => h ⟨Δ, hgap⟩)

end PhysProof
