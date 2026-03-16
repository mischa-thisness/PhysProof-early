/- @dashboard
id: crystal_lattice
label: Crystal Lattice
phase: 1
difficulty: medium
blocks: tight_binding, bloch_theory
blockedBy:
desc: Bravais lattice, reciprocal lattice, Brillouin zone, periodic potential
relevance: Foundation for all solid-state physics -- periodic structures that produce band gaps
diffRationale: 3 sorrys (position, reciprocalBasis, BrillouinZone). Definitions are standard but need careful Mathlib integration with EuclideanSpace and LinearIndependent.
ref: Ashcroft & Mermin, Solid State Physics, Ch. 4-5
url: https://en.wikipedia.org/wiki/Bravais_lattice
links:
  - Crystal structure | https://en.wikipedia.org/wiki/Crystal_structure | wiki
  - Bravais lattice | https://en.wikipedia.org/wiki/Bravais_lattice | wiki
  - Space group | https://en.wikipedia.org/wiki/Space_group | wiki
  - Reciprocal lattice | https://en.wikipedia.org/wiki/Reciprocal_lattice | wiki
  - Brillouin zone | https://en.wikipedia.org/wiki/Brillouin_zone | wiki
  - Mathlib: EuclideanSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/PiL2.html | mathlib
  - Mathlib: LinearIndependent | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/LinearIndependent.html | mathlib
  - Ashcroft & Mermin, Solid State Physics | https://en.wikipedia.org/wiki/Ashcroft_and_Mermin | edu
---
# Crystal Lattice Foundations

This file defines the mathematical structures underlying
[crystalline solids](https://en.wikipedia.org/wiki/Crystal_structure):
[Bravais lattices](https://en.wikipedia.org/wiki/Bravais_lattice),
[reciprocal lattices](https://en.wikipedia.org/wiki/Reciprocal_lattice),
and [Brillouin zones](https://en.wikipedia.org/wiki/Brillouin_zone).

## Main definitions

* `PhysProof.BravaisLattice` -- a d-dimensional Bravais lattice with linearly independent basis
* `PhysProof.LatticeSiteVec` -- integer coordinates identifying a lattice site
* `PhysProof.ReciprocalLattice` -- the dual lattice in momentum space
* `PhysProof.BrillouinZone` -- the Wigner-Seitz cell of the reciprocal lattice
* `PhysProof.PeriodicPotential` -- a potential invariant under lattice translations

## Physics context

A crystal is a solid whose atoms are arranged in a periodic pattern.
The periodicity is captured by a [Bravais lattice](https://en.wikipedia.org/wiki/Bravais_lattice)
Lambda in R^d: a discrete subgroup of translations that maps the crystal
onto itself. The [reciprocal lattice](https://en.wikipedia.org/wiki/Reciprocal_lattice)
Lambda* lives in momentum space and controls the allowed electron momenta
([Bloch's theorem](https://en.wikipedia.org/wiki/Bloch%27s_theorem)).

In 3D, there are exactly 14 Bravais lattice types (cubic, hexagonal, etc.),
classified by [space group](https://en.wikipedia.org/wiki/Space_group)
symmetries. The [Brillouin zone](https://en.wikipedia.org/wiki/Brillouin_zone)
is the fundamental domain for crystal momentum k -- it determines where
band gaps can appear.

## Connection to Yang-Mills

Crystal lattices are the physical context for
[band gaps](https://en.wikipedia.org/wiki/Band_gap), which are the
condensed-matter analogue of the
[Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/).
Both are spectral gaps of Hamiltonians -- `HasMassGap` applied to different
operators. The lattice structure defined here feeds into `TightBinding.lean`
and `BlochTheory.lean`, which establish band gaps as instances of the
same `HasMassGap` predicate used for Yang-Mills.

## References

* [Ashcroft & Mermin, *Solid State Physics*, Ch. 4-5](https://en.wikipedia.org/wiki/Ashcroft_and_Mermin)
* [Kittel, *Introduction to Solid State Physics*, Ch. 1-2](https://en.wikipedia.org/wiki/Introduction_to_Solid_State_Physics)
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2

set_option autoImplicit false

noncomputable section

namespace PhysProof

open scoped ComplexConjugate

/-- A Bravais lattice in d dimensions, specified by d linearly
independent basis vectors. -/
structure BravaisLattice (d : ℕ) where
  /-- The lattice basis vectors a₁, ..., a_d -/
  basis : Fin d → EuclideanSpace ℝ (Fin d)
  /-- The basis vectors are linearly independent -/
  linearIndependent : LinearIndependent ℝ basis

/-- A lattice site, identified by integer coordinates in the
lattice basis. -/
def LatticeSiteVec (d : ℕ) := Fin d → ℤ

/-- The position of a lattice site in ℝ^d. -/
def BravaisLattice.position {d : ℕ} (_L : BravaisLattice d)
    (_n : LatticeSiteVec d) : EuclideanSpace ℝ (Fin d) :=
  sorry
  -- SORRY STATUS: Lattice site position
  -- DIFFICULTY: Easy
  -- STRATEGY: sum_i n_i * a_i
  -- REFERENCE: [Ashcroft & Mermin, Solid State Physics, Ch. 4](https://en.wikipedia.org/wiki/Ashcroft_and_Mermin)

/-- The reciprocal lattice, defined by b_i · a_j = 2π δ_{ij}. -/
def ReciprocalLattice (d : ℕ) (_L : BravaisLattice d) :=
  Fin d → EuclideanSpace ℝ (Fin d)

/-- Construct the reciprocal basis satisfying b_i · a_j = 2π δ_{ij}. -/
def BravaisLattice.reciprocalBasis {d : ℕ}
    (_L : BravaisLattice d) : ReciprocalLattice d _L :=
  sorry
  -- SORRY STATUS: Reciprocal lattice construction
  -- DIFFICULTY: Medium
  -- STRATEGY: b_i = 2π (A^{-T})_i where A is the matrix of basis vectors
  -- REFERENCE: [Ashcroft & Mermin, Solid State Physics, Ch. 5](https://en.wikipedia.org/wiki/Ashcroft_and_Mermin)

/-- The first Brillouin zone: the Wigner-Seitz cell of the reciprocal lattice.
This is the fundamental domain in momentum space. -/
def BrillouinZone (d : ℕ) (_L : BravaisLattice d) : Set (EuclideanSpace ℝ (Fin d)) :=
  sorry
  -- SORRY STATUS: Brillouin zone definition
  -- DIFFICULTY: Medium
  -- STRATEGY: {k ∈ ℝ^d | |k| ≤ |k - G| for all reciprocal lattice vectors G}
  -- REFERENCE: [Ashcroft & Mermin, Solid State Physics, Ch. 5](https://en.wikipedia.org/wiki/Ashcroft_and_Mermin)

/-- A periodic potential: V(r + R) = V(r) for all lattice vectors R.
This is the potential that electrons feel in a crystal. -/
structure PeriodicPotential (d : ℕ) (L : BravaisLattice d) where
  /-- The potential function -/
  potential : EuclideanSpace ℝ (Fin d) → ℝ
  /-- Periodicity: V(r + R) = V(r) for all lattice translations R -/
  periodic : ∀ (r : EuclideanSpace ℝ (Fin d)) (n : LatticeSiteVec d),
    potential (r + L.position n) = potential r

end PhysProof
