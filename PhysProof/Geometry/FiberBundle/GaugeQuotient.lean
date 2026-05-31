/- @dashboard
id: gauge_quotient
label: Gauge Quotient Space
phase: 2
difficulty: hard
blocks:
blockedBy: gauge_transform
desc: Configuration space A/G as quotient of connections by gauge transformations.
relevance: The physical configuration space of Yang-Mills theory is A/G — connections
  modulo gauge transformations. Observables defined on this quotient are gauge-invariant
  by construction. This file lifts the gauge equivalence relation from GaugeTransformation.lean
  into a Lean Quotient type, enabling type-safe gauge-invariant definitions.
links:
  - Mitter & Viallet 1981: On the bundle of connections and the gauge orbit manifold in Yang-Mills theory | https://doi.org/10.1007/BF01209307 | paper
  - Singer 1978: Some remarks on the Gribov ambiguity | https://doi.org/10.1007/BF01609119 | paper
  - Rudolph-Schmidt-Volobuev 2002: On a certain stratification of the gauge orbit space | https://arxiv.org/abs/math-ph/0104026 | paper
---
# Gauge Quotient Space

This module constructs the true physical configuration space of Yang-Mills theory
as a quotient type `A / G` (connections modulo gauge transformations).

## Main definitions

- `GaugeQuotientSpace` : the quotient `ConnectionForm / GaugeEquivalent`
- `gaugeSetoid` : the gauge equivalence as a `Setoid`

## Physics context

Any physical observable (Hamiltonian, Wilson loops, etc.) defined on `GaugeQuotientSpace`
is automatically gauge-invariant — the Lean type system enforces this. An observable
that accidentally depends on the gauge choice simply won't typecheck as a function
on the quotient.

## Design decisions

This file builds on the existing gauge infrastructure in `GaugeTransformation.lean`,
which already defines `GaugeEquivalent`, `GaugeOrbit`, and proves the equivalence
relation properties (`gaugeEquivalent_equiv`). We use `Quotient` to construct the
type-theoretic quotient.

-- FUTURE WORK: The quotient type is well-defined but downstream usage (lifting
-- the Yang-Mills action to the quotient, showing the quotient is a smooth manifold)
-- requires significant work on infinite-dimensional manifold theory.
-- DIFFICULTY: Very hard (the moduli space A/G has singularities at reducible connections)
-- REFERENCE: Donaldson & Kronheimer, "The Geometry of 4-Manifolds", Ch. 4
-/

/- NARRATIVE
The gauge quotient space A/G is the true physical configuration space of Yang-Mills
theory -- the space of connections modulo gauge transformations. Two connections
related by a gauge transformation describe identical physics, so physical observables
must be functions on A/G, not on the space of connections A itself. This file
constructs A/G as a Lean Quotient type using the gauge equivalence relation from
GaugeTransformation.lean. The type-theoretic quotient enforces gauge invariance at
the type level: any function defined on GaugeQuotientSpace is automatically gauge-
invariant, and a function that accidentally depends on gauge choice will fail to
typecheck. The moduli space A/G has rich geometric structure (singularities at
reducible connections, Donaldson invariants) but this file focuses on the algebraic
quotient construction.
-/

/- REFERENCES
PAPER: Donaldson & Kronheimer, The Geometry of 4-Manifolds, Ch. 4
  url: https://doi.org/10.1093/oso/9780198535539.001.0001
  doi: 10.1093/oso/9780198535539.001.0001
  cited_by: 1800
  "Moduli space of anti-self-dual connections, singularities at reducible connections"

PAPER: Atiyah & Singer, "The Index of Elliptic Operators IV", Ann. Math. 93 (1971)
  url: https://doi.org/10.2307/1970756
  doi: 10.2307/1970756
  cited_by: 1200
  "Index theory for gauge-theoretic moduli spaces"

PAPER: Freed & Uhlenbeck, Instantons and Four-Manifolds, Springer 1991
  url: https://doi.org/10.1007/978-1-4613-9703-8
  doi: 10.1007/978-1-4613-9703-8
  cited_by: 800
  "Rigorous construction of the moduli space A/G for Yang-Mills instantons"
-/

import PhysProof.Geometry.FiberBundle.GaugeTransformation

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
variable {PB : PrincipalBundle G P M}

/-- The gauge equivalence as a `Setoid` on connections.

This wraps the `GaugeEquivalent` relation from `GaugeTransformation.lean` as a
`Setoid`, enabling Lean's `Quotient` type. The equivalence properties (reflexivity,
symmetry, transitivity) are proved in `gaugeEquivalent_equiv`. -/
noncomputable def gaugeSetoid (PB : PrincipalBundle G P M) :
    Setoid (ConnectionForm G P M PB) :=
  ⟨GaugeEquivalent, gaugeEquivalent_equiv⟩

/-- The gauge quotient space: connections modulo gauge transformations.

This is the true physical configuration space `A/G` of Yang-Mills theory.
Any function `GaugeQuotientSpace → X` is automatically gauge-invariant
by the universal property of quotient types. -/
noncomputable def GaugeQuotientSpace (PB : PrincipalBundle G P M) :=
  @Quotient (ConnectionForm G P M PB) (gaugeSetoid PB)

-- Smoke tests (CLAUDE.md principle 6): pin the two def signatures.
#check (gaugeSetoid PB : Setoid (ConnectionForm G P M PB))
#check (GaugeQuotientSpace PB : Type _)
#check (Quotient.mk (gaugeSetoid PB) : ConnectionForm G P M PB → GaugeQuotientSpace PB)

end PhysProof
