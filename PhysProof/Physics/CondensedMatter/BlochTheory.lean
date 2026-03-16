/- @dashboard
id: bloch_theory
label: Bloch Theory
phase: 1
difficulty: medium
blocks: band_gap
blockedBy: crystal_lattice
desc: Bloch waves, band structure E_n(k), direct and indirect band gaps
relevance: Band structure is the k-space decomposition that reveals spectral gaps in crystals
diffRationale: 2 sorrys (BandStructure energy ordering is axiomatized, hasIndirectBandGap needs sup/inf). Clean mathematical definitions.
ref: Ashcroft & Mermin, Solid State Physics, Ch. 8
url: https://en.wikipedia.org/wiki/Bloch%27s_theorem
links:
  - InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Brillouin zone (Wikipedia) | https://en.wikipedia.org/wiki/Brillouin_zone | wiki
  - Electronic band structure (Wikipedia) | https://en.wikipedia.org/wiki/Electronic_band_structure | wiki
---
# Bloch's Theorem and Band Structure

This file formalizes Bloch's theorem and the band structure of
crystalline solids.

## Main definitions

* `PhysProof.BlochWave` -- a Bloch wave ψ_k(r) = e^{ik·r} u_k(r)
* `PhysProof.BandStructure` -- the energy bands E_n(k)
* `PhysProof.hasDirectBandGap` -- direct gap at a single k-point
* `PhysProof.hasIndirectBandGap` -- indirect gap (min over k)

## Physics context

Bloch's theorem states that the eigenstates of a periodic Hamiltonian
can be written as ψ_{n,k}(r) = e^{ik·r} u_{n,k}(r) where u has the
periodicity of the lattice. The quantum number k lives in the Brillouin
zone. For each k, there are discrete energy levels E_n(k) forming
"bands" as k varies.

A band gap exists when the maximum of band n (valence band) is strictly
below the minimum of band n+1 (conduction band) for ALL k in the
Brillouin zone. This is the indirect band gap.

## References

* Ashcroft & Mermin, *Solid State Physics*, Ch. 8
* Kittel, *Introduction to Solid State Physics*, Ch. 7
-/

import PhysProof.Physics.CondensedMatter.CrystalLattice
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2

set_option autoImplicit false

noncomputable section

namespace PhysProof

/-- A Bloch wave in d dimensions: ψ_k(r) = e^{ik·r} u_k(r)
where u_k has the lattice periodicity. -/
structure BlochWave (d : ℕ) (L : BravaisLattice d) where
  /-- Crystal momentum k in the Brillouin zone -/
  crystalMomentum : EuclideanSpace ℝ (Fin d)
  /-- The periodic part u_k -/
  periodicPart : EuclideanSpace ℝ (Fin d) → ℂ
  /-- u_k is periodic: u_k(r + R) = u_k(r) -/
  periodic : ∀ (r : EuclideanSpace ℝ (Fin d)) (n : LatticeSiteVec d),
    periodicPart (r + L.position n) = periodicPart r

/-- Band structure: energy as a function of band index and crystal momentum.

For a crystal with a periodic potential, the electronic energy levels
form bands E_n(k) indexed by:
- n : ℕ (the band index, starting from 0 = lowest band)
- k : BZ (the crystal momentum in the Brillouin zone) -/
structure BandStructure (d : ℕ) (L : BravaisLattice d) where
  /-- Energy of band n at crystal momentum k -/
  energy : ℕ → EuclideanSpace ℝ (Fin d) → ℝ
  /-- Bands are ordered: E_n(k) ≤ E_{n+1}(k) for all k -/
  ordered : ∀ (n : ℕ) (k : EuclideanSpace ℝ (Fin d)),
    energy n k ≤ energy (n + 1) k

/-- A direct band gap at crystal momentum k between bands n and n+1. -/
def hasDirectBandGap {d : ℕ} {L : BravaisLattice d}
    (bs : BandStructure d L) (n : ℕ)
    (k : EuclideanSpace ℝ (Fin d)) (Δ : ℝ) : Prop :=
  0 < Δ ∧ bs.energy (n + 1) k - bs.energy n k ≥ Δ

/-- An indirect band gap between bands n and n+1: the minimum over
all k-points of the gap between the top of band n and the bottom
of band n+1. -/
def hasIndirectBandGap {d : ℕ} {L : BravaisLattice d}
    (bs : BandStructure d L) (n : ℕ) (Δ : ℝ) : Prop :=
  sorry
  -- SORRY STATUS: Indirect band gap definition
  -- DIFFICULTY: Easy
  -- STRATEGY: Δ > 0 ∧ inf_k E_{n+1}(k) - sup_k E_n(k) ≥ Δ

end PhysProof
