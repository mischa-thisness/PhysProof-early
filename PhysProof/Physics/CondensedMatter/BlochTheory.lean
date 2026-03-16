/- @dashboard
id: bloch_theory
label: Bloch Theory
phase: 1
difficulty: easy
blocks: band_gap
blockedBy: crystal_lattice
desc: Bloch waves, band structure E_n(k), direct and indirect band gaps
relevance: Band structure is the k-space decomposition that reveals spectral gaps in crystals. The band gap in condensed matter is the physical analogue of the mass gap in QFT — proving a spectral gap in a lattice Hamiltonian is a key step toward Yang-Mills.
diffRationale: 1 sorry (hasIndirectBandGap needs sup/inf). Clean mathematical definitions with BandStructure ordering axiomatized.
ref: Ashcroft & Mermin, Solid State Physics, Ch. 8
url: https://en.wikipedia.org/wiki/Bloch%27s_theorem
links:
  - Bloch's theorem | https://en.wikipedia.org/wiki/Bloch%27s_theorem | wiki
  - Brillouin zone | https://en.wikipedia.org/wiki/Brillouin_zone | wiki
  - Electronic band structure | https://en.wikipedia.org/wiki/Electronic_band_structure | wiki
  - Band gap | https://en.wikipedia.org/wiki/Band_gap | wiki
  - Reciprocal lattice | https://en.wikipedia.org/wiki/Reciprocal_lattice | wiki
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Mathlib: EuclideanSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/PiL2.html | mathlib
  - Asbóth et al., A Short Course on Topological Insulators | https://link.springer.com/book/10.1007/978-3-319-25607-8 | paper
  - nLab: Bloch's theorem | https://ncatlab.org/nlab/show/Bloch+theorem | edu
---
# Bloch's Theorem and Band Structure

This file formalizes Bloch's theorem and the band structure of
crystalline solids. Bloch's theorem is the foundational result of
solid-state physics: it shows that electrons in a periodic potential
have wave functions labeled by a crystal momentum **k**, leading to
the band structure E_n(**k**) that determines whether a material is
a conductor, semiconductor, or insulator.

## Main definitions

* `PhysProof.BlochWave` -- a Bloch wave ψ_k(r) = e^{ik·r} u_k(r)
* `PhysProof.BandStructure` -- the energy bands E_n(k)
* `PhysProof.hasDirectBandGap` -- direct gap at a single k-point
* `PhysProof.hasIndirectBandGap` -- indirect gap (min over k)

## Physics context

Bloch's theorem states that the eigenstates of a periodic Hamiltonian
can be written as ψ_{n,k}(r) = e^{ik·r} u_{n,k}(r) where u has the
periodicity of the lattice. The quantum number k lives in the
[Brillouin zone](https://en.wikipedia.org/wiki/Brillouin_zone).
For each k, there are discrete energy levels E_n(k) forming
"bands" as k varies.

A [band gap](https://en.wikipedia.org/wiki/Band_gap) exists when the
maximum of band n (valence band) is strictly below the minimum of
band n+1 (conduction band) for ALL k in the Brillouin zone. This is
the indirect band gap. A direct band gap requires the extrema to occur
at the same k-point (relevant for optical transitions).

## Connection to Yang-Mills

The band gap in condensed matter is the physical analogue of the
[mass gap](https://en.wikipedia.org/wiki/Mass_gap) in quantum field
theory. Proving a spectral gap in a lattice Hamiltonian is a key
step toward the Yang-Mills mass gap — both involve showing the
spectrum of a Hamiltonian has a gap above the ground state.

## References

* [Ashcroft & Mermin, *Solid State Physics*, Ch. 8](https://en.wikipedia.org/wiki/Ashcroft_and_Mermin)
* [Kittel, *Introduction to Solid State Physics*, Ch. 7](https://en.wikipedia.org/wiki/Introduction_to_Solid_State_Physics)
* [Asbóth et al., *A Short Course on Topological Insulators*](https://link.springer.com/book/10.1007/978-3-319-25607-8)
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
  -- DIFFICULTY: easy
  -- STRATEGY: Δ > 0 ∧ inf_k E_{n+1}(k) - sup_k E_n(k) ≥ Δ
  -- REFERENCE: [Asbóth et al., A Short Course on Topological Insulators](https://link.springer.com/book/10.1007/978-3-319-25607-8); Ashcroft & Mermin, Solid State Physics, Ch. 8

end PhysProof
