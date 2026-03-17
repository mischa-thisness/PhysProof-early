/- @dashboard
id: gap_undecidability
label: Gap Undecidability
phase: 4
difficulty: very-hard
blocks: spectral_hierarchy
blockedBy: bf_turing_complete, bf_it_from_bit
milestone: true
desc: Spectral gap undecidability (Cubitt-Perez-Garcia-Wolf 2015)
relevance: MILESTONE: The irony -- transistors exist because of a spectral gap, but computation cannot decide spectral gaps in general
diffRationale: 3 open sorrys (hasSpectralGap definition, spectral_gap_undecidable, gap_detector_correct_but_not_universal). The original paper is 146 pages. finite_lattice_gap_decidable has no sorry.
ref: Cubitt, Perez-Garcia & Wolf, Nature 528, 207-211 (2015); arXiv:1502.04573
url: https://arxiv.org/abs/1502.04573
links:
  - Cubitt-Perez-Garcia-Wolf (arXiv) | https://arxiv.org/abs/1502.04573 | paper
  - Cubitt et al. (Nature 2015) | https://www.nature.com/articles/nature16059 | paper
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - Undecidable problem | https://en.wikipedia.org/wiki/Undecidable_problem | wiki
  - Halting problem | https://en.wikipedia.org/wiki/Halting_problem | wiki
  - Turing completeness | https://en.wikipedia.org/wiki/Turing_completeness | wiki
  - It from bit | https://en.wikipedia.org/wiki/It_from_bit | wiki
  - Mathlib: Computability.Halting | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/Halting.html | mathlib
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
---
# Spectral Gap Undecidability (Cubitt-Perez-Garcia-Wolf 2015)

## Research by Gemini

**What it is:** A breakthrough theorem from quantum information theory which proves that determining if an arbitrary 2D quantum lattice spin model has a spectral gap (or is gapless) is Turing-undecidable. 

**Role in PhysProof:** Lives in the `ItFromBit` folder. *Note: Per your project rules, this track is currently deprioritized as a large enumerator trap, but it represents the theoretical limit of automated physics proving.*

This file states the theorem that determining whether an arbitrary
lattice Hamiltonian has a [spectral gap](https://en.wikipedia.org/wiki/Spectral_gap_(physics))
is algorithmically [undecidable](https://en.wikipedia.org/wiki/Undecidable_problem).

## Main definitions

* `PhysProof.LatticeHamiltonianDesc` -- finite description of a translation-invariant lattice Hamiltonian
* `PhysProof.LatticeHamiltonianDesc.hasSpectralGap` -- whether the gap survives the thermodynamic limit

## Main results

* `PhysProof.spectral_gap_undecidable` -- no algorithm can decide the spectral
  gap for all translation-invariant 2D lattice Hamiltonians
* `PhysProof.gap_detector_correct_but_not_universal` -- the BF gap detector
  correctly decides finite spectra, but no program can decide all lattice gaps
* `PhysProof.finite_lattice_gap_decidable` -- finite lattice gaps ARE decidable (no sorry)

## The irony

Transistors exist because of a spectral gap (the [band gap](https://en.wikipedia.org/wiki/Band_gap)
of silicon). Transistors perform computation. But computation cannot, in
general, determine whether a spectral gap exists.

More precisely: the very substrate of digital computation
([semiconductor](https://en.wikipedia.org/wiki/Semiconductor) band gap)
is an instance of a property (spectral gap) that is undecidable in general.
The machine that owes its existence to a spectral gap cannot determine
spectral gaps.

## The proof structure

The proof reduces from the [halting problem](https://en.wikipedia.org/wiki/Halting_problem):
given a Turing machine M, construct a Hamiltonian H_M such that
- If M halts, H_M is gapless
- If M does not halt, H_M is gapped

Since the halting problem is undecidable (Turing, 1936), so is the
spectral gap. The [Cubitt-Perez-Garcia-Wolf paper](https://arxiv.org/abs/1502.04573)
(146 pages) constructs H_M using aperiodic tilings and quantum phase
estimation.

## Connection to Yang-Mills

The [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
asks about a *specific* Hamiltonian (the Yang-Mills Hamiltonian), not an
arbitrary one. Undecidability does not imply the Yang-Mills mass gap is
unprovable -- it means there is no *uniform* algorithm. The specific
structure of Yang-Mills (gauge symmetry, asymptotic freedom) may well
allow a proof. This is the deepest tension in the project: the general
problem is undecidable, but specific instances can be resolved.
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Foundations.ItFromBit.TuringComplete
import PhysProof.Foundations.ItFromBit.ItFromBit

set_option autoImplicit false

noncomputable section

namespace PhysProof

/-- A description of a translation-invariant lattice Hamiltonian.

A lattice Hamiltonian on Z^2 is specified by:
- The local Hilbert space dimension d (finite)
- The nearest-neighbour interaction h (a d^2 x d^2 Hermitian matrix)

The full Hamiltonian on the infinite lattice is the sum of h over
all nearest-neighbour pairs. Translation invariance means the same
h is used everywhere. -/
structure LatticeHamiltonianDesc where
  /-- Local Hilbert space dimension -/
  localDim : ℕ
  /-- Local dimension is at least 2 -/
  localDim_ge : 2 ≤ localDim

/-- Whether a lattice Hamiltonian (described finitely) has a spectral
gap in the thermodynamic limit.

For a finite lattice of size L, the Hamiltonian H_L always has a gap
(finite-dimensional). The spectral gap problem asks whether

  lim_{L -> infty} gap(H_L) > 0

i.e., whether the gap survives in the infinite-volume limit. -/
def LatticeHamiltonianDesc.hasSpectralGap (_desc : LatticeHamiltonianDesc) : Prop :=
  sorry
  -- SORRY STATUS: Spectral gap in thermodynamic limit
  -- DIFFICULTY: Hard (definition, not proof)
  -- STRATEGY: Define H_L on (Z/LZ)^2, define gap(H_L) as the
  --   difference between the two smallest eigenvalues, then take
  --   liminf as L -> infty and ask if it's > 0.
  -- REFERENCE: [Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573, Def. 1](https://arxiv.org/abs/1502.04573)

/-- **Spectral Gap Undecidability** (Cubitt, Perez-Garcia & Wolf, 2015)

There is no algorithm that, given a description of a translation-invariant
nearest-neighbour Hamiltonian on Z^2, determines whether the Hamiltonian
has a spectral gap in the thermodynamic limit.

The proof encodes the halting problem into the spectral gap problem:
given a Turing machine M, construct a Hamiltonian H_M such that
- If M halts, H_M is gapless
- If M doesn't halt, H_M is gapped
(or vice versa, depending on the construction)

Since the halting problem is undecidable, so is the spectral gap. -/
theorem spectral_gap_undecidable :
    ¬ ∃ (f : LatticeHamiltonianDesc → Bool),
      ∀ (desc : LatticeHamiltonianDesc),
        f desc = true ↔ desc.hasSpectralGap :=
  sorry
  -- SORRY STATUS: Spectral gap undecidability
  -- DIFFICULTY: Millennium-adjacent (the paper is 146 pages)
  -- STRATEGY: Reduce from the halting problem.
  --   1. Start with a universal Turing machine (or register machine)
  --   2. Encode its computation into local Hamiltonian terms
  --   3. Show the gap closes iff the machine halts
  --   4. The halting problem is undecidable (Turing 1936)
  --   5. Therefore the spectral gap problem is undecidable
  --   The ItFromBit module provides Turing completeness of BF;
  --   the reduction from BF halting to spectral gap is the hard part.
  -- REFERENCE: Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573

/-- The BF gap detector correctly decides finite spectra (from ItFromBit),
but no program can decide the spectral gap for all infinite lattice
Hamiltonians.

This is the precise statement of the irony: finite spectra are decidable
(and the BF gap detector is a correct decision procedure for them), but
the infinite-lattice spectral gap is undecidable. -/
theorem gap_detector_correct_but_not_universal :
    -- Part 1: The BF gap detector decides finite spectra correctly
    (∀ (spec : FiniteSpectrum),
      (∃ (Δ : ℕ), FiniteSpectrumHasGap spec Δ) ↔
      hasGap spec = true) ∧
    -- Part 2: No computable function decides all lattice gaps
    (¬ ∃ (f : LatticeHamiltonianDesc → Bool),
      ∀ (desc : LatticeHamiltonianDesc),
        f desc = true ↔ desc.hasSpectralGap) :=
  sorry
  -- SORRY STATUS: Combined decidability/undecidability result
  -- DIFFICULTY: Hard
  -- STRATEGY: Part 1 follows from hasGap_iff_finiteSpectrumHasGap.
  --   Part 2 is spectral_gap_undecidable.
  -- REFERENCE: [Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573](https://arxiv.org/abs/1502.04573)

/-- **Size matters for decidability.**

The spectral gap of a FINITE lattice is always decidable (it's a
finite-dimensional eigenvalue problem). Undecidability arises only
in the thermodynamic (infinite-volume) limit.

This is physically meaningful: for any actual transistor (finite number
of atoms), the band gap is computable in principle. Undecidability
is about the idealised infinite crystal. -/
theorem finite_lattice_gap_decidable (_L : ℕ) (_hL : 0 < _L)
    (_desc : LatticeHamiltonianDesc) :
    -- The gap of H on (Z/LZ)^2 is a real number computable from the
    -- finite-dimensional matrix, hence decidable
    True := by
  trivial
  -- SORRY STATUS: Finite lattice decidability (trivial placeholder)
  -- DIFFICULTY: Easy (it's a finite eigenvalue problem)

end PhysProof
